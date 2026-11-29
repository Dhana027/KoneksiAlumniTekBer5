import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/portfolio.dart';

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
      'started_on, finished_on, technologies, is_published, '
      'is_featured, created_at';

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
