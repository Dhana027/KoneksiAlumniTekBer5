part of '../../../app/progress/app_view.dart';

mixin AccountActions on FigmaActionHost {
  @override
  Future<void> saveAccount() async {
    await run(() async {
      if (s.screen == 'ACC-11') {
        validatePassword(s.value('password'));
        if (s.value('password') != s.value('confirm_password')) {
          throw StateError('Konfirmasi kata sandi tidak sama.');
        }
        await s.repo.password(s.value('current_password'), s.value('password'));
        toast('Kata sandi diperbarui.');
        await s.go('ACC-01');
        return;
      }
      if (['ACC-09', 'ACC-10'].contains(s.screen)) {
        final settingsScreen = s.screen;
        await s.repo.save('profile_settings', {
          'user_id': s.repo.uid,
          ...{for (final k in settingFields[settingsScreen]!) k: s.setting(k)},
        }, conflict: 'user_id');
        await s.refresh('profile_settings');
        toast('Pengaturan tersimpan.');

        // Samakan tujuan tombol Simpan dengan prototype Figma:
        // ACC-09 kembali ke ACC-01, sedangkan ACC-10 kembali ke ACC-09.
        await s.go(
          settingsScreen == 'ACC-09' ? 'ACC-01' : 'ACC-09',
          root: true,
        );
        return;
      }
      final row = <String, dynamic>{'id': s.repo.uid};
      for (final k in formFields[s.screen] ?? <String>[]) {
        final value = s.value(k).trim();
        if (k == 'full_name') require(value, 'Nama tidak boleh kosong.');
        row[k] = k.endsWith('_year')
            ? value.isEmpty
                  ? null
                  : year(value)
            : k == 'interests'
            ? value
                  .split(',')
                  .map((v) => v.trim())
                  .where((v) => v.isNotEmpty)
                  .toList()
            : value.isEmpty
            ? null
            : k.endsWith('_url')
            ? normalizeUrl(value)
            : value;
      }
      final skills = row.remove('skills');
      await s.repo.save('profiles', row, conflict: 'id');
      if (s.screen == 'ACC-03') {
        await s.repo.saveMySkills(
          (skills ?? '')
              .toString()
              .split(',')
              .map((v) => v.trim())
              .where((v) => v.isNotEmpty)
              .toList(),
        );
      }
      await s.refresh('profiles');
      s.changed('profiles');
      toast('Perubahan tersimpan.');
      await s.go('ACC-01', root: true);
    });
  }

  @override
  Future<void> upload(DesignNode node) async {
    final bucket = s.screen.startsWith('PRT-')
        ? 'portfolio-files'
        : s.screen == 'IKS-03'
        ? 'activity-photos'
        : node.plainText == 'Ubah foto'
        ? 'avatars'
        : 'cv-documents';
    final maxCount = bucket == 'activity-photos'
        ? 5
        : bucket == 'portfolio-files'
        ? 3
        : 1;
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: maxCount > 1,
      withData: true,
      type: FileType.custom,
      allowedExtensions: bucket == 'cv-documents'
          ? ['pdf', 'docx']
          : ['jpg', 'jpeg', 'png'],
    );
    if (result == null) return;
    if (result.files.length > maxCount) {
      toast('Maksimal $maxCount file.');
      return;
    }
    final maxMB = bucket == 'avatars'
        ? 2
        : bucket == 'cv-documents' && !s.screen.startsWith('MEN-')
        ? 10
        : 5;
    if (bucket == 'portfolio-files' &&
        result.files.any(
          (f) => !['jpg', 'jpeg', 'png'].contains(f.extension?.toLowerCase()),
        )) {
      toast('Gambar proyek harus berformat JPG atau PNG.');
      return;
    }
    for (final f in result.files) {
      if (f.bytes == null || f.size == 0 || f.size > maxMB * 1024 * 1024) {
        toast('Setiap file harus berukuran 1 byte hingga $maxMB MB.');
        return;
      }
    }
    if (['portfolio-files', 'activity-photos'].contains(bucket)) {
      pendingFiles[bucket] = result.files;
      // Pratinjau gambar yang dipilih ditampilkan pada area unggah form.
      s.draftUploads[bucket] = result.files
          .map(
            (f) => <String, dynamic>{
              'name': f.name,
              'bytes': f.bytes,
              'extension': f.extension,
            },
          )
          .toList();
      s.update();
      toast(
        '${result.files.length} gambar dipilih. Gambar disimpan saat form dikirim.',
      );
      return;
    }
    await run(() async {
      final f = result.files.single;
      final path = await s.repo.upload(bucket, f.name, f.bytes!, maxMB: maxMB);
      var saved = false;
      try {
        if (bucket == 'avatars') {
          final oldAvatar = s.me['avatar_path'];
          await s.repo.save('profiles', {
            'id': s.repo.uid,
            'avatar_path': path,
          }, conflict: 'id');
          saved = true;
          await s.refresh('profiles');
          s.changed('profiles');
          if (oldAvatar != null) {
            try {
              await s.repo.deleteFiles('avatars', [oldAvatar]);
            } catch (_) {
              /* Foto baru sudah tersimpan. */
            }
          }
          toast('Foto diperbarui.');
        } else {
          final old = (await s.repo.load('cv_documents')).firstOrNull;
          await s.repo.save('cv_documents', {
            'user_id': s.repo.uid,
            'file_name': f.name,
            'storage_path': path,
            'file_size': f.bytes!.length,
            'created_at': DateTime.now().toUtc().toIso8601String(),
          }, conflict: 'user_id');
          saved = true;
          if (old != null) {
            try {
              if (!await s.repo.cvReferenced(old['storage_path'])) {
                await s.repo.deleteFiles(bucket, [old['storage_path']]);
              }
            } catch (_) {
              /* Dokumen baru sudah tersimpan; dokumen lama bisa dibersihkan kemudian. */
            }
          }
          await s.refresh('cv_documents');
          uploadedCvName = f.name;
          if (s.screen == 'MEN-02') {
            s.field('cv_storage_path', path);
            s.field('cv_file_name', f.name);
          }
          s.changed('cv_documents');
          if (s.screen.startsWith('ACC-')) await s.go('ACC-07');
          toast('CV tersimpan.');
        }
      } catch (e) {
        if (!saved) await s.repo.deleteFiles(bucket, [path]);
        rethrow;
      }
    });
  }

  @override
  Future<List<JsonRow>> attachFiles(String bucket, String parent) async {
    final files = pendingFiles[bucket] ?? [];
    final uploaded = <String>[];
    final records = <JsonRow>[];
    final table = bucket == 'portfolio-files'
        ? 'portfolio_files'
        : 'activity_photos';
    try {
      for (var i = 0; i < files.length; i++) {
        final f = files[i];
        final path = await s.repo.upload(
          bucket,
          f.name,
          f.bytes!,
          maxMB: 5,
          parentId: parent,
        );
        uploaded.add(path);
        final ext = f.extension?.toLowerCase();
        final mime = ext == 'pdf'
            ? 'application/pdf'
            : ext == 'png'
            ? 'image/png'
            : 'image/jpeg';
        final row = await s.repo.insert(table, {
          if (bucket == 'portfolio-files') 'portfolio_id': parent,
          if (bucket == 'activity-photos') 'activity_id': parent,
          if (bucket == 'portfolio-files') 'user_id': s.repo.uid,
          if (bucket == 'activity-photos') 'uploaded_by': s.repo.uid,
          if (bucket == 'portfolio-files') 'file_name': f.name,
          'storage_path': path,
          'file_size': f.size,
          'mime_type': mime,
          'position': i + 1,
        });
        records.add(row);
      }
    } catch (e) {
      await s.repo.deleteFiles(bucket, uploaded);
      for (final row in records) {
        await s.repo.remove(table, row['id']);
      }
      rethrow;
    }
    return records;
  }

  @override
  Future<void> openCv({String? userId}) async {
    await run(() async {
      final person = s.selected['person'];
      if (userId != null &&
          person?['id'] == userId &&
          person?['_sample'] != null) {
        await showAttachment(await s.repo.sampleCv(person!));
        return;
      }
      final rows = userId == null
          ? await s.repo.load('cv_documents')
          : await s.repo.profileDetails(userId, 'cv_documents');
      if (rows.isEmpty) {
        throw StateError(
          'CV belum tersedia atau pemilik belum mengizinkan akses.',
        );
      }
      final file = await s.repo.storedAttachment(
        'cv-documents',
        rows.first['storage_path'],
        rows.first['file_name'],
      );
      await showAttachment(file);
    });
  }

  @override
  Future<void> deleteCv() async {
    final ok = await showDialog<bool>(
      context: ui,
      builder: (c) => AlertDialog(
        title: const Text('Hapus CV?'),
        content: const Text(
          'CV tidak lagi ditampilkan pada profilmu. Lampiran pengajuan yang sudah dikirim tetap tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await run(() async {
      final rows = await s.repo.load('cv_documents');
      if (rows.isEmpty) return;
      if (!s.repo.demo) {
        await s.repo.client!
            .from('cv_documents')
            .delete()
            .eq('user_id', s.repo.uid);
      } else {
        s.repo.local['cv_documents'] = [];
      }
      if (!await s.repo.cvReferenced(rows.first['storage_path'])) {
        await s.repo.deleteFiles('cv-documents', [rows.first['storage_path']]);
      }
      s.changed('cv_documents');
      await s.go('ACC-06');
    });
  }
}
