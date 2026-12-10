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
  final selected = <String, JsonRow>{};
  final dirty = <String>{};
  final filters = <String, String>{};
  final chosenSkills = <String>{};
  final settings = <String, bool>{};
  String role = 'mahasiswa';
  String? error;
  bool busy = false, terms = false, recovery = false;
  String category = 'Semua';
  int page = 1;
  Timer? _searchTimer;
  int _request = 0;
  AppState(this.repo, this.catalog, {String? initial})
    : screen = initial ?? AppConfig.initialScreen;
  String value(String key, {String? on}) => forms[on ?? screen]?[key] ?? '';
  String get verificationEmail {
    final pending = value('email', on: 'AUTH-11');
    return (pending.isEmpty ? value('email', on: 'AUTH-10') : pending).trim();
  }
  void field(String key, String value, {String? on}) {
    forms.putIfAbsent(on ?? screen, () => {})[key] = value;
  }

  JsonRow get me => (data['profiles'] ?? []).firstOrNull ?? {};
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
    data[key] = await repo.load(key);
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
    if (['HOME-01', 'AUTH-12', 'ACC-01'].contains(next) && repo.signedIn) {
      for (final form in forms.values) {
        form.removeWhere((k, v) => k.contains('password'));
      }
    }
    screen = next;
    if (next == 'JOB-03') terms = false;
    error = null;
    category = 'Semua';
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
      forms[screen] = {
        for (final key in formFields[screen] ?? <String>[])
          key: me[key]?.toString() ?? '',
      };
      if (screen == 'ACC-11') forms[screen] = {};
    }
    if (screen == 'PRT-04') {
      forms[screen] = {
        for (final key in formFields[screen] ?? <String>[])
          key: selected['portfolio']?[key]?.toString() ?? '',
      };
    }
    if (['DIR-07', 'DIR-08'].contains(screen)) forms[screen] = {...filters};
  }

  Future<void> loadScreen() async {
    final request = ++_request;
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
    if (screen == 'HOME-01') keys.addAll(['profiles', 'jobs', 'activities']);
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
      final entries = await Future.wait(
        keys.map(
          (k) async => MapEntry(
            k,
            k == 'portfolios' &&
                    selected['portfolio_owner']?['id'] != null &&
                    selected['portfolio_owner']!['id'] != repo.uid
                ? await repo.profileDetails(
                    selected['portfolio_owner']!['id'],
                    'portfolios',
                  )
                : await repo.load(k),
          ),
        ),
      );
      if (request != _request) return;
      data.addEntries(entries);
      if (keys.contains('directory') && !repo.demo) await refreshDirectory();
      if (!repo.demo) {
        for (final key in keys) {
          for (final row in data[key] ?? <JsonRow>[]) {
            String? bucket, path;
            if (row['avatar_path'] != null) {
              bucket = 'avatars';
              path = row['avatar_path'];
            } else if (key == 'portfolios') {
              final files = (row['portfolio_files'] as List? ?? []).where(
                (f) => f['mime_type'] != 'application/pdf',
              );
              if (files.isNotEmpty) {
                bucket = 'portfolio-files';
                path = files.first['storage_path'];
              }
            } else if (key == 'activities') {
              final photos = row['activity_photos'] as List? ?? [];
              if (photos.isNotEmpty) {
                bucket = 'activity-photos';
                path = photos.first['storage_path'];
              }
            }
            if (bucket != null && path != null) {
              try {
                row['_image'] = await repo.signedUrl(bucket, path);
              } catch (_) {
                row['_image'] = null;
              }
            }
          }
        }
      }
    } catch (e) {
      if (request != _request) return;
      error = readableError(e);
      if (screen.startsWith('DIR-') && !repo.demo) screen = 'DIR-12';
    } finally {
      if (request == _request) {
        busy = false;
        notifyListeners();
      }
    }
  }

  void clearSession() {
    data.clear();
    selected.clear();
    forms.clear();
    settings.clear();
    filters.clear();
    chosenSkills.clear();
    dirty.clear();
    terms = false;
    recovery = false;
    role = 'mahasiswa';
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
        accountType: screen == 'DIR-01' ? 'mahasiswa' : 'alumni',
        year: int.tryParse(filters['year'] ?? ''),
        company: filters['company']?.isEmpty == true
            ? null
            : filters['company'],
        jobTitle: filters['job_title']?.isEmpty == true
            ? null
            : filters['job_title'],
        skillIds: skillIds,
      );
      if (revision == searchRevision) data['directory'] = rows;
    } catch (e) {
      if (revision == searchRevision) error = readableError(e);
    }
  }

  List<JsonRow> directoryResults([String? keyword]) {
    final q = (keyword ?? value('keyword')).trim().toLowerCase();
    return (data['directory'] ?? []).where((r) {
      if (screen == 'DIR-01' && r['account_type'] != 'mahasiswa') return false;
      if (screen != 'DIR-01' && r['account_type'] != 'alumni') return false;
      final hay = [
        r['full_name'],
        r['job_title'],
        r['company'],
        ...(r['skills'] as List? ?? []),
      ].join(' ').toLowerCase();
      if (q.isNotEmpty && !hay.contains(q)) return false;
      final y = filters['year'];
      if (y != null && y.isNotEmpty && r['entry_year']?.toString() != y) {
        return false;
      }
      for (final f in ['company', 'job_title']) {
        final v = filters[f];
        if (v != null && v.isNotEmpty && r[f]?.toString() != v) return false;
      }
      final skills = (r['skills'] as List? ?? [])
          .map((s) => s.toString().toLowerCase())
          .toSet();
      return chosenSkills.every((s) => skills.contains(s.toLowerCase()));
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
    if (t.contains('Invalid login')) {
      return 'Email atau kata sandi tidak sesuai.';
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

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }
}
