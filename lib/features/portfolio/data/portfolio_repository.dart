import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/portfolio.dart';
import '../models/portfolio_draft.dart';

/// Error yang pesannya aman ditampilkan langsung ke pengguna.
class PortfolioException implements Exception {
  final String message;

  const PortfolioException(this.message);

  @override
  String toString() => message;
}

/// Akses data portofolio ke Supabase (tabel `public.portfolios` dan
/// `public.portfolio_files`, bucket privat `portfolios`).
/// Screen tidak boleh memanggil Supabase langsung, cukup lewat repository ini.
class PortfolioRepository {
  static const String _portfolioColumns =
      'id, user_id, title, description, project_role, project_url, '
      'started_on, finished_on, category, team, tools, technologies, '
      'is_published, is_featured, created_at';

  static const String _storageBucket = 'portfolios';
  static const List<String> _imageMimeTypes = ['image/jpeg', 'image/png'];

  /// Masa berlaku signed URL gambar, dalam detik.
  static const int _signedUrlSeconds = 3600;

  final SupabaseClient _client;

  PortfolioRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  /// Mengambil portofolio milik pengguna yang sedang login, terbaru dulu.
  /// Akses dibatasi RLS di database, filter user_id hanya untuk memastikan
  /// yang tampil hanya milik sendiri.
  Future<List<Portfolio>> fetchMyPortfolios() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const PortfolioException('Silakan masuk terlebih dahulu.');
    }

    try {
      final rows = await _client
          .from('portfolios')
          .select(_portfolioColumns)
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return rows.map<Portfolio>(Portfolio.fromMap).toList();
    } on PostgrestException catch (error) {
      throw PortfolioException(error.message);
    } catch (_) {
      throw const PortfolioException(
        'Portofolio belum dapat dimuat. Periksa koneksi internetmu.',
      );
    }
  }

  /// Mengambil satu portofolio berdasarkan id.
  /// Mengembalikan null jika tidak ditemukan (misalnya sudah dihapus).
  Future<Portfolio?> fetchPortfolioById(String portfolioId) async {
    try {
      final row = await _client
          .from('portfolios')
          .select(_portfolioColumns)
          .eq('id', portfolioId)
          .maybeSingle();

      return row == null ? null : Portfolio.fromMap(row);
    } on PostgrestException catch (error) {
      throw PortfolioException(error.message);
    } catch (_) {
      throw const PortfolioException(
        'Portofolio belum dapat dimuat. Periksa koneksi internetmu.',
      );
    }
  }

  /// Mengambil gambar portofolio (JPEG/PNG) sebagai signed URL berumur pendek,
  /// berurutan sesuai kolom `position`. Bucket `portfolios` bersifat privat,
  /// jadi URL publik tidak dipakai.
  Future<List<String>> fetchPortfolioImageUrls(String portfolioId) async {
    try {
      final rows = await _client
          .from('portfolio_files')
          .select('storage_path, position')
          .eq('portfolio_id', portfolioId)
          .inFilter('mime_type', _imageMimeTypes)
          .order('position', ascending: true);

      final urls = await Future.wait(
        rows.map((row) => _createSignedUrl(row['storage_path'] as String)),
      );
      return urls.whereType<String>().toList();
    } on PostgrestException catch (error) {
      throw PortfolioException(error.message);
    } catch (_) {
      throw const PortfolioException('Gambar portofolio belum dapat dimuat.');
    }
  }

  /// Menyimpan portofolio baru beserta gambarnya.
  ///
  /// Urutan: (1) insert baris `portfolios`, (2) unggah tiap gambar ke bucket
  /// `portfolios` dengan path `{user_id}/{portfolio_id}/{nama_file}`, (3) insert
  /// metadata ke `portfolio_files`. Jika ada langkah gagal, file yang sudah
  /// terunggah dan baris portofolio dibersihkan kembali.
  /// Mengembalikan id portofolio yang baru dibuat.
  Future<String> createPortfolio({
    required PortfolioDraft draft,
    List<PortfolioImageUpload> images = const [],
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const PortfolioException('Silakan masuk terlebih dahulu.');
    }

    String? portfolioId;
    final uploadedPaths = <String>[];

    try {
      final row = await _client
          .from('portfolios')
          .insert({
            'title': draft.title,
            'description': draft.description,
            'project_role': draft.projectRole,
            'project_url': draft.projectUrl,
            'started_on': _toDateString(draft.startedOn),
            'finished_on': _toDateString(draft.finishedOn),
            'category': draft.category,
            'team': draft.team,
            'tools': draft.tools ?? const <String>[],
            'technologies': draft.technologies,
            // Sesuai teks di desain: proyek yang ditambahkan tampil di profil
            // dan Talent Pool.
            'is_published': true,
          })
          .select('id')
          .single();
      final createdId = row['id'] as String;
      portfolioId = createdId;

      for (var index = 0; index < images.length; index++) {
        final image = images[index];
        final position = index + 1;
        final stamp = DateTime.now().millisecondsSinceEpoch;
        final path = '$userId/$createdId/${position}_$stamp.${image.extension}';

        await _client.storage
            .from(_storageBucket)
            .uploadBinary(
              path,
              image.bytes,
              fileOptions: FileOptions(
                contentType: image.mimeType,
                upsert: false,
              ),
            );
        uploadedPaths.add(path);

        await _client.from('portfolio_files').insert({
          'portfolio_id': createdId,
          'file_name': _safeFileName(image.fileName, position, image.extension),
          'storage_path': path,
          'mime_type': image.mimeType,
          'file_size': image.sizeInBytes,
          'position': position,
        });
      }

      return createdId;
    } on PostgrestException catch (error) {
      await _rollbackCreate(portfolioId, uploadedPaths);
      throw PortfolioException(_friendlyDatabaseMessage(error));
    } on StorageException catch (error) {
      await _rollbackCreate(portfolioId, uploadedPaths);
      throw PortfolioException('Gambar belum dapat diunggah: ${error.message}');
    } catch (_) {
      await _rollbackCreate(portfolioId, uploadedPaths);
      throw const PortfolioException(
        'Portofolio belum dapat disimpan. Periksa koneksi internetmu.',
      );
    }
  }

  /// Memperbarui portofolio yang sudah ada. Jika [newCover] diisi, gambar
  /// sampul (gambar pertama pada `portfolio_files`) diganti.
  ///
  /// Kolom `is_published` dan `is_featured` tidak diubah di sini.
  Future<void> updatePortfolio({
    required String portfolioId,
    required PortfolioDraft draft,
    PortfolioImageUpload? newCover,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const PortfolioException('Silakan masuk terlebih dahulu.');
    }

    try {
      final updatedRows = await _client
          .from('portfolios')
          .update({
            'title': draft.title,
            'description': draft.description,
            'project_role': draft.projectRole,
            'project_url': draft.projectUrl,
            'started_on': _toDateString(draft.startedOn),
            'finished_on': _toDateString(draft.finishedOn),
            'category': draft.category,
            if (draft.team != null) 'team': draft.team,
            if (draft.tools != null) 'tools': draft.tools,
            'technologies': draft.technologies,
          })
          .eq('id', portfolioId)
          .eq('user_id', userId)
          .select('id');

      if (updatedRows.isEmpty) {
        throw const PortfolioException(
          'Portofolio tidak ditemukan atau bukan milikmu.',
        );
      }
    } on PortfolioException {
      rethrow;
    } on PostgrestException catch (error) {
      throw PortfolioException(_friendlyDatabaseMessage(error));
    } catch (_) {
      throw const PortfolioException(
        'Perubahan belum dapat disimpan. Periksa koneksi internetmu.',
      );
    }

    if (newCover != null) {
      try {
        await _replaceCover(
          userId: userId,
          portfolioId: portfolioId,
          image: newCover,
        );
      } catch (_) {
        throw const PortfolioException(
          'Data portofolio tersimpan, tetapi gambar sampul belum dapat diganti.',
        );
      }
    }
  }

  /// Menghapus satu portofolio milik pengguna yang sedang login.
  ///
  /// Baris `portfolio_files` ikut terhapus otomatis (on delete cascade),
  /// sedangkan file di bucket `portfolios` dihapus saat baris induk
  /// masih ada agar lolos kebijakan Storage. Hanya portofolio dengan [portfolioId] ini
  /// yang terhapus.
  Future<void> deletePortfolio(String portfolioId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const PortfolioException('Silakan masuk terlebih dahulu.');
    }

    var storagePaths = <String>[];

    try {
      // Path file dicatat dulu, karena barisnya hilang bersama portofolio.
      final fileRows = await _client
          .from('portfolio_files')
          .select('storage_path')
          .eq('portfolio_id', portfolioId);
      storagePaths = fileRows
          .map((row) => row['storage_path'] as String)
          .toList();

      // Delete while the parent still exists: Storage policy checks portfolio ownership.
      if (storagePaths.isNotEmpty) {
        await _client.storage.from(_storageBucket).remove(storagePaths);
      }
      final deletedRows = await _client
          .from('portfolios')
          .delete()
          .eq('id', portfolioId)
          .eq('user_id', userId)
          .select('id');

      if (deletedRows.isEmpty) {
        throw const PortfolioException(
          'Portofolio tidak ditemukan atau bukan milikmu.',
        );
      }
    } on PortfolioException {
      rethrow;
    } on PostgrestException catch (error) {
      throw PortfolioException(error.message);
    } catch (_) {
      throw const PortfolioException(
        'Portofolio belum dapat dihapus. Periksa koneksi internetmu.',
      );
    }
  }

  /// Mengganti gambar sampul: unggah file baru, perbarui baris
  /// `portfolio_files` pertama (atau buat baru jika belum ada), lalu hapus
  /// file lama dari Storage.
  Future<void> _replaceCover({
    required String userId,
    required String portfolioId,
    required PortfolioImageUpload image,
  }) async {
    final rows = await _client
        .from('portfolio_files')
        .select('id, storage_path')
        .eq('portfolio_id', portfolioId)
        .inFilter('mime_type', _imageMimeTypes)
        .order('position', ascending: true)
        .limit(1);

    final existing = rows.isEmpty ? null : rows.first;
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final newPath = '$userId/$portfolioId/1_$stamp.${image.extension}';

    await _client.storage
        .from(_storageBucket)
        .uploadBinary(
          newPath,
          image.bytes,
          fileOptions: FileOptions(contentType: image.mimeType, upsert: false),
        );

    try {
      final fileName = _safeFileName(image.fileName, 1, image.extension);
      if (existing == null) {
        await _client.from('portfolio_files').insert({
          'portfolio_id': portfolioId,
          'file_name': fileName,
          'storage_path': newPath,
          'mime_type': image.mimeType,
          'file_size': image.sizeInBytes,
          'position': 1,
        });
      } else {
        await _client
            .from('portfolio_files')
            .update({
              'file_name': fileName,
              'storage_path': newPath,
              'mime_type': image.mimeType,
              'file_size': image.sizeInBytes,
            })
            .eq('id', existing['id'] as String);
      }
    } catch (_) {
      // Metadata gagal disimpan: hapus file baru agar tidak jadi file yatim.
      await _removeStorageObjects([newPath]);
      rethrow;
    }

    if (existing != null) {
      await _removeStorageObjects([existing['storage_path'] as String]);
    }
  }

  Future<void> _removeStorageObjects(List<String> paths) async {
    try {
      await _client.storage.from(_storageBucket).remove(paths);
    } catch (_) {
      // Penghapusan file gagal: tidak memengaruhi hasil yang dilihat pengguna.
    }
  }

  /// Membersihkan data setengah jadi jika penyimpanan gagal di tengah jalan.
  /// Menghapus baris `portfolios` otomatis menghapus baris `portfolio_files`
  /// (on delete cascade), sedangkan objek Storage dihapus manual.
  Future<void> _rollbackCreate(
    String? portfolioId,
    List<String> uploadedPaths,
  ) async {
    try {
      if (uploadedPaths.isNotEmpty) {
        await _client.storage.from(_storageBucket).remove(uploadedPaths);
      }
      if (portfolioId != null) {
        await _client.from('portfolios').delete().eq('id', portfolioId);
      }
    } catch (_) {
      // Pembersihan gagal: abaikan, error utama tetap dilaporkan ke pengguna.
    }
  }

  String _friendlyDatabaseMessage(PostgrestException error) {
    // 23514 = check constraint (tautan harus http/https, tanggal selesai
    // tidak boleh sebelum tanggal mulai, judul 1-200 karakter).
    if (error.code == '23514') {
      return 'Data portofolio belum valid. Periksa kembali isianmu.';
    }
    return error.message;
  }

  /// Format tanggal untuk kolom `date`, misalnya 2025-02-01.
  String? _toDateString(DateTime? date) {
    if (date == null) return null;
    return date.toIso8601String().split('T').first;
  }

  /// Nama file untuk kolom `file_name` (1-255 karakter).
  String _safeFileName(String name, int position, String extension) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'gambar_$position.$extension';
    return trimmed.length > 255 ? trimmed.substring(0, 255) : trimmed;
  }

  Future<String?> _createSignedUrl(String storagePath) async {
    try {
      return await _client.storage
          .from(_storageBucket)
          .createSignedUrl(storagePath, _signedUrlSeconds);
    } catch (_) {
      return null;
    }
  }
}
