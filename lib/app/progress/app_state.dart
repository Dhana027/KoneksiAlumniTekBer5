import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/services/progress_repository.dart';
import '../../core/figma/design_node.dart';
import '../../core/config/app_config.dart';
import '../../core/config/academic_options.dart';
import 'form_bindings.dart';
import 'data_binding.dart';

class AppState extends ChangeNotifier {
  final KoneksiRepository repo;
  final DesignCatalog catalog;
  String screen;
  final history = <String>[];
  final forms = <String, Map<String, String>>{};
  final data = <String, List<JsonRow>>{};
  final dataErrors = <String, String>{};
  final selected = <String, JsonRow>{};
  final dirty = <String>{};
  final filters = <String, String>{};
  final chosenSkills = <String>{};
  final filterSkills = <String>{};
  String directoryType = 'alumni';
  final settings = <String, bool>{};
  String role = 'mahasiswa';
  String? error;
  bool busy = false, terms = false, recovery = false;
  String category = 'Semua';
  int page = 1;
  bool notificationHasMore = true;
  final draftUploads = <String, List<JsonRow>>{};
  final filterCategories = <String, String>{};
  Timer? _searchTimer;
  int _request = 0;
  AppState(this.repo, this.catalog, {String? initial})
    : screen = initial ?? AppConfig.initialScreen {
    if (['DIR-01', 'DIR-02'].contains(screen)) directoryType = 'mahasiswa';
  }
  String value(String key, {String? on}) => forms[on ?? screen]?[key] ?? '';
  String get verificationEmail {
    final pending = value('email', on: 'AUTH-11');
    return (pending.isEmpty ? value('email', on: 'AUTH-10') : pending).trim();
  }

  void field(String key, String value, {String? on}) {
    forms.putIfAbsent(on ?? screen, () => {})[key] = value;
  }

  JsonRow get me {
    final identity = repo.authenticatedIdentity;
    final profile = (data['profiles'] ?? []).firstOrNull ?? {};
    return {
      ...identity,
      ...profile,
      for (final key in identity.keys)
        if (profile[key] == null || profile[key].toString().trim().isEmpty)
          key: identity[key],
    };
  }

  String get displayName {
    final name = me['full_name']?.toString().trim() ?? '';
    return name.isEmpty ? 'Lengkapi nama profil' : name;
  }

  String get academicDescription {
    final profile = me;
    final alumni = profile['account_type'] == 'alumni';
    final role = alumni
        ? 'Alumni'
        : profile['account_type'] == 'mahasiswa'
        ? 'Mahasiswa'
        : 'Anggota KonekSI';
    final year = profile[alumni ? 'graduation_year' : 'entry_year'];
    return year == null || year.toString().isEmpty
        ? role
        : '$role · ${alumni ? 'Lulusan' : 'Angkatan'} $year';
  }

  bool get emailVerified => repo.demo
      ? me['_email_verified'] == true
      : repo.client?.auth.currentUser?.emailConfirmedAt != null;
  int get profileCompletion {
    final profile = me;
    if (profile['_completion'] is num) {
      return (profile['_completion'] as num).round().clamp(0, 100);
    }
    bool has(String key) => (profile[key]?.toString().trim() ?? '').isNotEmpty;
    final complete = [
      has('full_name'),
      has('avatar_path'),
      has('department_code'),
      has('entry_year') || has('graduation_year'),
      has('bio'),
      has('city'),
      (profile['skills'] as List? ?? []).isNotEmpty,
      (data['cv_documents'] ?? []).isNotEmpty,
    ].where((value) => value).length;
    return (100 * complete / 8).round();
  }

  JsonRow get settingsRow => (data['profile_settings'] ?? []).firstOrNull ?? {};
  bool setting(String key) => settings[key] ?? settingsRow[key] ?? false;
  Future<void> initialize() async {
    if (recovery) return;
    if (['AUTH-08', 'AUTH-09'].contains(screen)) prepareForm();
    if (repo.signedIn && screen.startsWith('AUTH-') && !recovery) {
      await go('HOME-01', root: true);
      return;
    }
    if (repo.signedIn) {
      await refresh('profiles');
      await refresh('profile_settings');
    }
    if (screen == 'AUTH-01') {
      notifyListeners();
      return;
    }
    await loadScreen();
    notifyListeners();
  }

  Future<void> refresh(String key) async {
    data[key] = await hydrate(key, await repo.load(key));
    if (key == 'notifications') notificationHasMore = data[key]!.length == 20;
  }

  Future<void> go(
    String next, {
    bool root = false,
    bool replace = false,
  }) async {
    _searchTimer?.cancel();
    if (!catalog.screens.containsKey(next)) return;
    if (!repo.demo &&
        !repo.signedIn &&
        (!next.startsWith('AUTH-') || next == 'AUTH-12')) {
      next = 'AUTH-03';
    }
    if (root) {
      history.clear();
    } else if (!replace && next != screen) {
      history.add(screen);
    }
    if (next == 'DIR-01') directoryType = 'mahasiswa';
    if (next == 'DIR-03') directoryType = 'alumni';
    if (['HOME-01', 'AUTH-12', 'ACC-01'].contains(next) && repo.signedIn) {
      for (final form in forms.values) {
        form.removeWhere((k, v) => k.contains('password'));
      }
    }
    screen = next;
    if (next == 'JOB-03') terms = false;
    error = null;
    category = filterCategories[next] ?? 'Semua';
    page = 1;
    prepareForm();
    notifyListeners();
    await loadScreen();
    notifyListeners();
  }

  Future<void> back() async {
    if (history.isNotEmpty) {
      final next = history.removeLast();
      await go(next, replace: true);
    } else {
      await go(screen.startsWith('AUTH-') ? 'AUTH-02' : 'HOME-01', root: true);
    }
  }

  void prepareForm() {
    if (['AUTH-08', 'AUTH-09'].contains(screen)) {
      forms
          .putIfAbsent(screen, () => {})
          .putIfAbsent('department_code', () => AcademicOptions.departmentCode);
    }
    if (screen.startsWith('ACC-')) {
      for (final key in settingFields[screen] ?? <String>[]) {
        settings.remove(key);
      }
      forms[screen] = {
        for (final key in formFields[screen] ?? <String>[])
          key: me[key] is List
              ? (me[key] as List).join(', ')
              : me[key]?.toString() ?? '',
      };
      if (screen == 'ACC-11') forms[screen] = {};
    }
    if (screen == 'PRT-04') {
      forms[screen] = {
        for (final key in formFields[screen] ?? <String>[])
          key: selected['portfolio']?[key] is List
              ? (selected['portfolio']![key] as List).join(', ')
              : selected['portfolio']?[key]?.toString() ?? '',
      };
    }
    if (['DIR-07', 'DIR-08'].contains(screen)) {
      forms[screen] = {...filters};
      filterSkills
        ..clear()
        ..addAll(chosenSkills);
    }
  }

  Future<void> loadScreen() async {
    final request = ++_request;
    final requestedScreen = screen;
    final keys = <String>{};
    if (screen.startsWith('DIR-')) keys.addAll(['directory', 'skills']);
    if (screen == 'DIR-04') keys.add('search_history');
    if (screen.startsWith('MEN-')) {
      keys.add('mentors');
      if (['MEN-04', 'MEN-05'].contains(screen)) keys.add('mentoring_requests');
    }
    if (screen.startsWith('JOB-')) {
      keys.add('jobs');
      if (['JOB-05', 'JOB-06'].contains(screen)) keys.add('referral_requests');
      if (screen == 'JOB-03') keys.add('cv_documents');
    }
    if (screen.startsWith('IKS-')) keys.addAll(['activities', 'profiles']);
    if (screen.startsWith('PRT-')) keys.add('portfolios');
    if (screen.startsWith('ACC-')) {
      keys.addAll(['profiles', 'profile_settings', 'cv_documents']);
    }
    if (screen == 'HOME-01') {
      keys.addAll([
        'profiles',
        'profile_settings',
        'jobs',
        'activities',
        'notifications',
      ]);
    }
    if (screen.startsWith('HOME-0') && screen != 'HOME-01') {
      keys.add('notifications');
    }
    if (screen.startsWith('AUTH-0') &&
        ['AUTH-08', 'AUTH-09'].contains(screen)) {
      keys.add('departments');
    }
    if (keys.isEmpty) return;
    busy = true;
    notifyListeners();
    try {
      final failures = <String, Object>{};
      final entries = await Future.wait(
        keys.map((k) async {
          try {
            final loaded =
                k == 'portfolios' &&
                    selected['portfolio_owner']?['id'] != null &&
                    selected['portfolio_owner']!['id'] != repo.uid
                ? await repo.profileDetails(
                    selected['portfolio_owner']!['id'],
                    'portfolios',
                  )
                : await repo.load(k);
            return MapEntry(k, loaded);
          } catch (e) {
            failures[k] = e;
            return MapEntry(k, data[k] ?? <JsonRow>[]);
          }
        }),
      );
      if (request != _request || screen != requestedScreen) return;
      data.addEntries(entries);
      for (final key in keys) {
        dataErrors.remove(key);
      }
      if (keys.contains('directory') &&
          !failures.containsKey('directory') &&
          !repo.demo &&
          !['DIR-02', 'DIR-10', 'DIR-07', 'DIR-08'].contains(screen)) {
        await refreshDirectory();
      }
      for (final key in keys) {
        if (failures.containsKey(key)) continue;
        try {
          data[key] = await hydrate(key, data[key] ?? []);
        } catch (e) {
          failures[key] = e;
        }
        if (key == 'notifications') {
          notificationHasMore = data[key]!.length == 20;
        }
      }
      if (screen == 'MEN-02' && selected['mentor'] != null) {
        final mentor = selected['mentor']!;
        data['mentor_slots'] = await repo.slots(
          mentor['user_id'] ?? mentor['id'],
        );
        // Perubahan 15 Des: jangan hapus pilihan "usulan" (waktu dari mahasiswa).
        if (value('slot_id') != 'usulan' &&
            !data['mentor_slots']!.any((r) => r['id'] == value('slot_id'))) {
          field('slot_id', '');
        }
      }
      prepareLoadedForm();
      refreshSelection();
      if (failures.isNotEmpty) {
        for (final entry in failures.entries) {
          dataErrors[entry.key] = readableError(entry.value);
          debugPrint('KonekSI: ${entry.key}: ${entry.value}');
        }
        final first = failures.entries.first;
        error = '${datasetLabel(first.key)}: ${readableError(first.value)}';
        if (failures.containsKey('directory') && screen.startsWith('DIR-')) {
          screen = 'DIR-12';
        }
      }
    } catch (e) {
      if (request != _request || screen != requestedScreen) return;
      error = readableError(e);
      if (screen.startsWith('DIR-') && !repo.demo) screen = 'DIR-12';
    } finally {
      if (request == _request) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<List<JsonRow>> hydrate(String key, List<JsonRow> rows) async {
    final avatars = await repo.signedUrls(
      'avatars',
      rows.map((r) => r['avatar_path']).whereType<String>(),
    );
    final child = key == 'portfolios'
        ? 'portfolio_files'
        : key == 'activities'
        ? 'activity_photos'
        : null;
    final bucket = key == 'portfolios' ? 'portfolio-files' : 'activity-photos';
    final paths = <String>[];
    if (child != null) {
      for (final row in rows) {
        for (final file in row[child] as List? ?? []) {
          if (file['storage_path'] is String) {
            paths.add(file['storage_path']);
          }
        }
      }
    }
    final urls = child == null
        ? <String, String>{}
        : await repo.signedUrls(bucket, paths);
    for (final row in rows) {
      if (row['avatar_path'] != null) {
        row['_image'] = avatars[row['avatar_path']];
      }
      if (key == 'portfolios') normalizePortfolio(row);
      if (child == null) continue;
      final files =
          (row[child] as List? ?? [])
              .map((f) => Map<String, dynamic>.from(f))
              .toList()
            ..sort(
              (a, b) => (a['position'] as num? ?? 0).compareTo(
                b['position'] as num? ?? 0,
              ),
            );
      final images = <String>[];
      for (final file in files) {
        file['_url'] = urls[file['storage_path']];
        if (file['mime_type'] != 'application/pdf') {
          images.add(file['_url'] ?? '');
        }
      }
      row[child] = files;
      row['_images'] = images;
      row['_image'] = images.firstOrNull;
    }
    return rows;
  }

  void prepareLoadedForm() {
    if (screen.startsWith('ACC-') &&
        (forms[screen] == null ||
            forms[screen]!.values.every((v) => v.isEmpty))) {
      prepareForm();
    }
  }

  void refreshSelection() {
    for (final entry in {
      'portfolio': 'portfolios',
      'activity': 'activities',
      'mentoring': 'mentoring_requests',
      'referral': 'referral_requests',
      'notification': 'notifications',
    }.entries) {
      final old = selected[entry.key];
      if (old == null) continue;
      final fresh = data[entry.value]
          ?.where((r) => r['id'] == old['id'])
          .firstOrNull;
      if (fresh != null) selected[entry.key] = fresh;
    }
  }

  Future<void> moreNotifications() async {
    if (busy || !notificationHasMore) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final old = data['notifications'] ?? [];
      final more = await repo.notificationPage(
        offset: old.length,
        unread: category == 'Belum dibaca',
      );
      final ids = old.map((r) => r['id']).toSet();
      data['notifications'] = [
        ...old,
        ...more.where((r) => !ids.contains(r['id'])),
      ];
      notificationHasMore = more.length == 20;
    } catch (e) {
      error = readableError(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> chooseCategory(String value) async {
    value = value.replaceAll(RegExp(r'\s*\(\d+\)$'), '');
    category = value;
    filterCategories[screen] = value;
    if (screen == 'HOME-02') {
      busy = true;
      error = null;
      notifyListeners();
      try {
        data['notifications'] = await repo.notificationPage(
          unread: value == 'Belum dibaca',
        );
        notificationHasMore = data['notifications']!.length == 20;
      } catch (e) {
        error = readableError(e);
      } finally {
        busy = false;
      }
    }
    notifyListeners();
  }

  void clearSession() {
    data.clear();
    dataErrors.clear();
    selected.clear();
    forms.clear();
    settings.clear();
    filters.clear();
    chosenSkills.clear();
    filterSkills.clear();
    dirty.clear();
    draftUploads.clear();
    filterCategories.clear();
    terms = false;
    recovery = false;
    role = 'mahasiswa';
  }

  /// Bersihkan kriteria filter direktori sekaligus state form filter.
  void resetDirectoryFilters() {
    filters.clear();
    chosenSkills.clear();
    filterSkills.clear();
    forms['DIR-07']?.clear();
    forms['DIR-08']?.clear();
    dirty.add('directory');
  }

  void search(String keyword) {
    field('keyword', keyword);
    page = 1;
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 300), () async {
      if (screen.startsWith('DIR-')) await refreshDirectory();
      dirty.add('directory');
      dirty.add('jobs');
      dirty.add('mentors');
      dirty.add('activities');
      notifyListeners();
    });
  }

  Future<void> submitSearch() async {
    final keyword = value('keyword').trim();
    if (keyword.isNotEmpty && repo.signedIn) {
      try {
        await repo.save('search_history', {
          'user_id': repo.uid,
          'keyword': keyword,
          'last_used_at': DateTime.now().toUtc().toIso8601String(),
        }, conflict: 'user_id,keyword');
        dirty.add('search_history');
      } catch (_) {
        /* Pencarian tetap tersedia jika riwayat tidak tersimpan. */
      }
    }
    if (screen.startsWith('DIR-')) {
      await refreshDirectory(keyword: keyword);
      dirty.add('directory');
      final results = directoryResults(keyword);
      final target = results.isEmpty
          ? 'DIR-11'
          : results.length == 1
          ? 'DIR-05'
          : 'DIR-06';
      forms[target] = {'keyword': keyword};
      if (error != null) {
        notifyListeners();
        return;
      }
      await go(target);
    } else {
      notifyListeners();
    }
  }

  int searchRevision = 0;
  Future<void> refreshDirectory({String? keyword}) async {
    if (repo.demo) return;
    final revision = ++searchRevision;
    final skillIds = (data['skills'] ?? <JsonRow>[])
        .where((r) => chosenSkills.contains(r['name']))
        .map((r) => r['id'].toString())
        .toList();
    try {
      final rows = await repo.searchDirectory(
        query: keyword ?? value('keyword'),
        accountType: directoryType,
        year: int.tryParse(filters['year'] ?? ''),
        company: filters['company']?.isEmpty == true
            ? null
            : filters['company'],
        jobTitle: filters['job_title']?.isEmpty == true
            ? null
            : filters['job_title'],
        skillIds: skillIds,
      );
      if (revision == searchRevision) {
        data['directory'] = await hydrate('directory', rows);
        error = null;
      }
    } catch (e) {
      if (revision == searchRevision) error = readableError(e);
    }
  }

  List<JsonRow> directoryResults([String? keyword]) {
    final q = (keyword ?? value('keyword')).trim().toLowerCase();
    final editingFilters = ['DIR-07', 'DIR-08'].contains(screen);
    final activeFilters = editingFilters ? forms[screen] ?? filters : filters;
    final activeSkills = editingFilters ? filterSkills : chosenSkills;
    return (data['directory'] ?? []).where((r) {
      if (r['account_type'] != directoryType) return false;
      final hay = [
        r['full_name'],
        r['job_title'],
        r['company'],
        ...(r['skills'] as List? ?? []),
      ].join(' ').toLowerCase();
      if (q.isNotEmpty && !hay.contains(q)) return false;
      final y = activeFilters['year'];
      if (y != null && y.isNotEmpty && r['entry_year']?.toString() != y) {
        return false;
      }
      for (final f in ['company', 'job_title']) {
        final v = activeFilters[f];
        if (v != null && v.isNotEmpty && r[f]?.toString() != v) return false;
      }
      final skills = (r['skills'] as List? ?? [])
          .map((s) => s.toString().toLowerCase())
          .toSet();
      return activeSkills.every((s) => skills.contains(s.toLowerCase()));
    }).toList();
  }

  JsonRow? record(String kind, String? id) {
    if (id == null) return null;
    final key = {
      'person': 'directory',
      'mentor': 'mentors',
      'job': 'jobs',
      'activity': 'activities',
      'portfolio': 'portfolios',
      'mentoring': 'mentoring_requests',
      'referral': 'referral_requests',
      'notification': 'notifications',
    }[kind];
    return data[key]
        ?.where((r) => r['id'] == id || r['user_id'] == id)
        .firstOrNull;
  }

  DesignNode get view => bindScreen(this, catalog[screen]);
  void changed(String key) {
    dirty.add(key);
    notifyListeners();
  }

  void update() {
    notifyListeners();
  }

  static String readableError(Object e) {
    final t = e.toString();
    if (t.contains('row-level security') || t.contains('42501')) {
      return 'Akun ini belum memiliki izin untuk tindakan tersebut. Periksa peran dan pengaturan privasi.';
    }
    if (t.contains('Invalid login') ||
        t.contains('invalid_credentials') ||
        t.contains('user_not_found')) {
      return 'Email atau kata sandi tidak sesuai. Jika belum punya akun, silakan daftar.';
    }
    if (t.contains('Email not confirmed')) {
      return 'Email belum diverifikasi. Klik tautan pada email verifikasi terlebih dahulu.';
    }
    if (t.contains('otp_expired') ||
        t.contains('expired or is invalid') ||
        t.contains('Email link is invalid') ||
        t.contains('No code detected') ||
        t.contains('Code verifier could not be found')) {
      return 'Tautan verifikasi sudah tidak berlaku. Kirim ulang email dan buka tautan terbaru.';
    }
    if (t.contains('SocketException') || t.contains('ClientException')) {
      return 'Tidak dapat terhubung. Periksa koneksi internet lalu coba lagi.';
    }
    if (t.contains('23505')) return 'Data tersebut sudah terdaftar.';
    if (t.contains('PGRST205') || t.contains('PGRST202')) {
      return 'Layanan data belum siap. Hubungi pengelola aplikasi.';
    }
    return t.replaceFirst(RegExp(r'^(Exception|Bad state|StateError):\s*'), '');
  }

  static String datasetLabel(String key) =>
      const {
        'profiles': 'Profil',
        'profile_settings': 'Pengaturan akun',
        'cv_documents': 'Dokumen CV',
        'directory': 'Direktori',
        'skills': 'Keahlian',
        'portfolios': 'Portofolio',
        'mentors': 'Mentor',
        'mentoring_requests': 'Pengajuan mentoring',
        'jobs': 'Lowongan',
        'referral_requests': 'Pengajuan referral',
        'notifications': 'Notifikasi',
        'activities': 'Aktivitas IKASI',
      }[key] ??
      'Data';

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }
}
