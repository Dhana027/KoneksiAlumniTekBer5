part of '../../../app/progress/app_view.dart';

mixin PortfolioActions on FigmaActionHost {
  @override
  Future<void> savePortfolio() async {
    await run(() async {
      require(s.value('title'), 'Isi judul proyek.');
      final start = DateTime.tryParse(s.value('started_on'));
      final end = DateTime.tryParse(s.value('finished_on'));
      if (start != null && end != null && end.isBefore(start)) {
        throw StateError('Tanggal selesai harus setelah tanggal mulai.');
      }
      final editing = s.screen == 'PRT-04';
      final old = editing ? s.selected['portfolio'] : null;
      if (editing && (old == null || old['user_id'] != s.repo.uid)) {
        throw StateError('Pilih portofolio milikmu terlebih dahulu.');
      }
      final team = emptyNull(s.value('team'))?.trim();
      if (team != null && team.length > 120) {
        throw StateError('Nama tim maksimal 120 karakter.');
      }
      final tools = _limitedList('Tools', s.value('tools'));
      final skills = _limitedList('Keahlian', s.value('technologies'));
      final changes = <String, dynamic>{
        'user_id': s.repo.uid,
        'title': s.value('title').trim(),
        'description': s.value('description').trim(),
        'project_role': emptyNull(s.value('project_role')),
        'project_url': s.value('project_url').isEmpty
            ? null
            : normalizeUrl(s.value('project_url')),
        'started_on': emptyNull(s.value('started_on')),
        'finished_on': emptyNull(s.value('finished_on')),
        'category': s.value('category').isEmpty
            ? 'Lainnya'
            : s.value('category'),
        'team': team,
        'tools': tools,
        // Kolom `technologies` hanya berisi keahlian; kategori disimpan di
        // kolom `category` sendiri.
        'technologies': skills,
        'is_published': old?['is_published'] ?? false,
      };
      JsonRow? row;
      var attached = <JsonRow>[];
      try {
        row = await s.repo.save('portfolios', {
          if (old != null) 'id': old['id'],
          ...changes,
        });
        attached = await attachFiles('portfolio-files', row['id']);
        if (attached.isNotEmpty && old != null) {
          final oldFiles = (old['portfolio_files'] as List? ?? [])
              .map((f) => Map<String, dynamic>.from(f))
              .toList();
          await s.repo.removePortfolioFiles(
            oldFiles.map((f) => f['id'] as String).toList(),
          );
          try {
            await s.repo.deleteFiles(
              'portfolio-files',
              oldFiles.map((f) => f['storage_path'] as String).toList(),
            );
          } catch (_) {
            /* Gambar baru sudah tersimpan dan aktif. */
          }
        }
        if (old == null) {
          await s.repo.save('portfolios', {
            'id': row['id'],
            'is_published': true,
          });
        }
      } catch (_) {
        if (row != null && old != null) {
          await s.repo.removePortfolioFiles(
            attached.map((f) => f['id'] as String).toList(),
          );
          await s.repo.deleteFiles(
            'portfolio-files',
            attached.map((f) => f['storage_path'] as String).toList(),
          );
          await s.repo.save('portfolios', {
            'id': old['id'],
            for (final key in changes.keys)
              if (old.containsKey(key)) key: old[key],
          });
        }
        if (row != null && old == null) {
          await s.repo.remove('portfolios', row['id']);
        }
        rethrow;
      }
      pendingFiles.remove('portfolio-files');
      s.draftUploads.remove('portfolio-files');
      s.forms.remove(s.screen);
      s.selected.remove('portfolio');
      s.changed('portfolios');
      await s.go('PRT-01', root: true);
      toast('Portofolio tersimpan.');
    });
  }

  List<String> commaValues(String value) => value
      .split(RegExp(r'[,\n]'))
      .map((v) => v.trim())
      .where((v) => v.isNotEmpty)
      .toSet()
      .toList();

  /// Memecah isian berpemisah koma dan membatasi jumlah serta panjang item
  /// agar sesuai constraint database.
  List<String> _limitedList(String label, String value) {
    final items = commaValues(value);
    if (items.length > 20) {
      throw StateError('$label maksimal 20 item.');
    }
    if (items.any((v) => v.length > 40)) {
      throw StateError('Tiap item $label maksimal 40 karakter.');
    }
    return items;
  }

  /// Membuang gambar yang belum disimpan agar tidak terbawa ke portofolio lain.
  void clearPortfolioDraft() {
    pendingFiles.remove('portfolio-files');
    s.draftUploads.remove('portfolio-files');
  }

  /// Ikon (+) / tombol "Tambah portofolio": selalu form kosong.
  Future<void> openCreatePortfolio() async {
    clearPortfolioDraft();
    s.selected.remove('portfolio');
    s.forms.remove('PRT-03');
    await s.go('PRT-03');
  }

  /// Membuka Edit (PRT-04) atau Konfirmasi Hapus (PRT-05) untuk portofolio
  /// yang sedang dipilih di Detail Portofolio.
  Future<void> openPortfolioAction(String target) async {
    final row = s.selected['portfolio'];
    if (row == null || row['id'] == null) {
      toast('Pilih portofolio terlebih dahulu.');
      return;
    }
    if (row['user_id'] != s.repo.uid) {
      toast('Hanya pemilik yang dapat mengubah atau menghapus portofolio ini.');
      return;
    }
    clearPortfolioDraft();
    await s.go(target);
  }

  /// Menghapus portofolio yang dipilih beserta file Storage-nya.
  Future<void> deleteSelectedPortfolio() async {
    await run(() async {
      final row = s.selected['portfolio'];
      if (row == null || row['id'] == null || row['user_id'] != s.repo.uid) {
        throw StateError('Pilih portofolio milikmu terlebih dahulu.');
      }
      await s.repo.remove('portfolios', row['id'] as String);
      clearPortfolioDraft();
      s.selected.remove('portfolio');
      s.changed('portfolios');
      await s.go('PRT-01', root: true);
      toast('Portofolio dihapus.');
    });
  }
}
