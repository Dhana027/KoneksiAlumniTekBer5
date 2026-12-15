import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../config/app_config.dart';
import '../config/academic_options.dart';
import '../../features/account/data/account_repository.dart';
import '../../features/directory/data/directory_repository.dart';
import '../../features/portfolio/data/portfolio_repository.dart';
import '../../features/mentoring/data/mentoring_repository.dart';
part '../../features/authentication/data/figma_authentication_data.dart';
part '../../features/account/data/figma_account_data.dart';
part '../../features/directory/data/figma_directory_data.dart';
part '../../features/portfolio/data/figma_portfolio_data.dart';
part '../../features/mentoring/data/figma_mentoring_data.dart';
part '../../features/job_referral/data/figma_job_referral_data.dart';
part '../../features/home_notifications/data/figma_home_notifications_data.dart';
part '../../features/ikasi_activities/data/figma_ikasi_activities_data.dart';

typedef JsonRow = Map<String, dynamic>;

/// Shared transport/demo state. Each owner implements the feature's data API.
class KoneksiRepository {
  final SupabaseClient? client;
  final Map<String, List<JsonRow>> local;
  JsonRow accountSummary = {};
  Future<JsonRow>? pendingAccountSummary;
  bool accountSummaryAvailable = true;
  final conversationRecipients = <String, String>{};
  final memoryFiles = <String, Uint8List>{};
  bool demoSignedIn = false;
  KoneksiRepository({this.client, required this.local});
  bool get demo => client == null;
  String get uid => demo
      ? '00000000-0000-4000-8000-000000000001'
      : client!.auth.currentUser!.id;
  bool get signedIn =>
      demo ? demoSignedIn : client!.auth.currentSession != null;
  JsonRow get authenticatedIdentity {
    final user = client?.auth.currentUser;
    if (user == null) return {};
    final metadata = user.userMetadata ?? {};
    return {
      'id': user.id,
      'email': user.email,
      '_email_verified': user.emailConfirmedAt != null,
      for (final key in [
        'full_name',
        'account_type',
        'nrp',
        'department_code',
        'entry_year',
        'graduation_year',
      ])
        if (metadata[key] != null) key: metadata[key],
      if ((metadata['full_name']?.toString().trim() ?? '').isEmpty &&
          metadata['name'] != null)
        'full_name': metadata['name'],
    };
  }

  static Future<KoneksiRepository> create() async {
    final raw = AppConfig.demo
        ? jsonDecode(
            await rootBundle.loadString('assets/design/demo-data.json'),
          ) as Map<String, dynamic>
        : <String, dynamic>{};
    return KoneksiRepository(
      client: AppConfig.demo ? null : Supabase.instance.client,
      local: raw.map(
        (k, v) => MapEntry(
          k,
          (v as List).map((r) => Map<String, dynamic>.from(r)).toList(),
        ),
      ),
    );
  }

  List<JsonRow> rows(dynamic value) =>
      (value as List).map((r) => Map<String, dynamic>.from(r)).toList();
  Future<List<JsonRow>> load(String key) async {
    if (key == 'departments') {
      return AcademicOptions.departments
          .map((row) => <String, dynamic>{...row})
          .toList();
    }
    if (demo) {
      if (key == 'notifications') return notificationPage();
      return (local[key] ?? []).map((r) {
        final row = Map<String, dynamic>.from(r);
        if (key == 'portfolios' || key == 'activities') {
          final child = key == 'portfolios'
              ? 'portfolio_files'
              : 'activity_photos';
          final fk = key == 'portfolios' ? 'portfolio_id' : 'activity_id';
          row[child] = [
            ...(row[child] as List? ?? []),
            ...(local[child] ?? []).where((f) => f[fk] == row['id']),
          ];
          if (key == 'activities') {
            row['activity_links'] = [
              ...(row['activity_links'] as List? ?? []),
              ...(local['activity_links'] ?? []).where(
                (f) => f['activity_id'] == row['id'],
              ),
            ];
          }
        }
        return row;
      }).toList();
    }
    switch (key) {
      case 'departments':
        return authDepartments();
      case 'profiles':
      case 'profile_settings':
      case 'cv_documents':
      case 'education_history':
      case 'experience_history':
      case 'skills':
        return accountLoad(key);
      case 'directory':
      case 'search_history':
        return directoryLoad(key);
      case 'portfolios':
        return portfolioLoad();
      case 'mentors':
      case 'mentoring_requests':
        return mentoringLoad(key);
      case 'jobs':
      case 'referral_requests':
        return jobLoad(key);
      case 'notifications':
        return notificationLoad();
      case 'activities':
        return activityLoad();
      default:
        throw ArgumentError('Dataset tidak dikenal: $key');
    }
  }

  Future<JsonRow> save(String table, JsonRow row, {String? conflict}) async {
    final clean = {...row}..removeWhere((k, v) => k.startsWith('_'));
    if (demo) {
      final list = local.putIfAbsent(table, () => []);
      final key =
          [
            'profile_settings',
            'cv_documents',
            'mentor_profiles',
          ].contains(table)
          ? 'user_id'
          : 'id';
      clean[key] ??= key == 'user_id' ? uid : const Uuid().v4();
      final index = list.indexWhere((r) => r[key] == clean[key]);
      if (index < 0) {
        clean.putIfAbsent(
          'created_at',
          () => DateTime.now().toUtc().toIso8601String(),
        );
        list.insert(0, clean);
      } else {
        list[index] = {...list[index], ...clean};
      }
      return Map<String, dynamic>.from(index < 0 ? clean : list[index]);
    }
    switch (table) {
      case 'profiles':
      case 'profile_settings':
      case 'cv_documents':
      case 'education_history':
      case 'experience_history':
        return accountSave(table, clean);
      case 'portfolios':
      case 'portfolio_files':
        return portfolioSave(table, clean);
      case 'mentor_profiles':
      case 'mentor_slots':
        return mentoringSave(table, clean);
      case 'jobs':
        return jobSave(clean);
      case 'activities':
      case 'activity_photos':
      case 'activity_links':
        return activitySave(table, clean);
      case 'search_history':
        return rememberSearch(clean['keyword']);
      default:
        throw ArgumentError('Write tidak diizinkan: $table');
    }
  }

  Future<JsonRow> insert(String table, JsonRow row) async {
    if (demo) return save(table, row);
    switch (table) {
      case 'mentoring_requests':
        return requestMentoringRow(row);
      case 'referral_requests':
        return requestReferralRow(row);
      case 'messages':
        return sendMessageRow(row);
      case 'connection_requests':
        throw StateError('Gunakan request_connection.');
      default:
        return save(table, row);
    }
  }

  Future<void> update(String table, String id, JsonRow values) async {
    if (demo) {
      local[table]?.where((r) => r['id'] == id).firstOrNull?.addAll(values);
      return;
    }
    switch (table) {
      case 'mentoring_requests':
        await respondMentoringRow(id, values);
        return;
      case 'referral_requests':
        await respondReferralRow(id, values);
        return;
      case 'connection_requests':
        await respondConnectionRow(id, values['status']);
        return;
      default:
        await save(table, {'id': id, ...values});
        return;
    }
  }

  Future<void> remove(String table, String id) async {
    if (demo) {
      local[table]?.removeWhere((r) => r['id'] == id);
      return;
    }
    if (table == 'portfolios') {
      await PortfolioRepository(client: client).deletePortfolio(id);
      return;
    }
    final allowed = {
      'education_history',
      'experience_history',
      'search_history',
      'portfolio_files',
      'mentor_profiles',
      'mentor_slots',
      'jobs',
      'activities',
      'activity_photos',
      'activity_links',
    };
    if (!allowed.contains(table)) {
      throw ArgumentError('Delete tidak diizinkan: $table');
    }
    await client!.from(table).delete().eq('id', id);
  }

  Future<void> removePortfolioFiles(List<String> ids) async {
    if (ids.isEmpty) return;
    if (demo) {
      local['portfolio_files']?.removeWhere((r) => ids.contains(r['id']));
      return;
    }
    await client!
        .from('portfolio_files')
        .delete()
        .inFilter('id', ids)
        .eq('user_id', uid);
  }

  Future<List<JsonRow>> profileDetails(String id, String table) async {
    if (demo) {
      return (local[table] ?? []).where((r) => r['user_id'] == id).toList();
    }
    if (![
      'education_history',
      'experience_history',
      'portfolios',
      'cv_documents',
    ].contains(table)) {
      throw ArgumentError(table);
    }
    return rows(
      await client!
          .from(table)
          .select(table == 'portfolios' ? '*,portfolio_files(*)' : '*')
          .eq('user_id', id),
    );
  }

  static const buckets = {
    'cv-documents': 'cv',
    'portfolio-files': 'portfolios',
    'avatars': 'avatars',
    'activity-photos': 'activity-photos',
  };
  String actualBucket(String bucket) => buckets[bucket] ?? bucket;
  Future<String> signedUrl(String bucket, String path) async => demo
      ? memoryFiles.containsKey(path)
            ? 'data:${path.endsWith('.png')
                  ? 'image/png'
                  : path.endsWith('.pdf')
                  ? 'application/pdf'
                  : 'image/jpeg'};base64,${base64Encode(memoryFiles[path]!)}'
            : path
      : await client!.storage
            .from(actualBucket(bucket))
            .createSignedUrl(path, 3600);
  Future<Map<String, String>> signedUrls(
    String bucket,
    Iterable<String> paths,
  ) async {
    final unique = paths.toSet().toList();
    if (unique.isEmpty) return {};
    if (demo) {
      return {for (final path in unique) path: await signedUrl(bucket, path)};
    }
    final urls = <String, String>{};
    for (var offset = 0; offset < unique.length; offset += 50) {
      final results = await client!.storage
          .from(actualBucket(bucket))
          .createSignedUrlsResult(unique.skip(offset).take(50).toList(), 3600);
      for (final result in results) {
        if (result is SignedUrlSuccess) urls[result.path] = result.signedUrl;
      }
    }
    return urls;
  }

  Future<String> upload(
    String bucket,
    String name,
    Uint8List bytes, {
    int maxMB = 10,
    String? parentId,
  }) async {
    if (bytes.isEmpty || bytes.length > maxMB * 1048576) {
      throw StateError('Ukuran file harus 1 byte hingga $maxMB MB.');
    }
    final actual = actualBucket(bucket),
        ext = name.split('.').last.toLowerCase();
    const mime = {
      'pdf': 'application/pdf',
      'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'png': 'image/png',
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
    };
    if (!mime.containsKey(ext)) throw StateError('Jenis file tidak didukung.');
    if (actual == 'cv' && !['pdf', 'docx'].contains(ext)) {
      throw StateError('CV mendukung PDF/DOCX.');
    }
    if (['avatars', 'activity-photos'].contains(actual) &&
        !['png', 'jpg', 'jpeg'].contains(ext)) {
      throw StateError('Pilih JPG/PNG.');
    }
    if (actual == 'portfolios' && !['png', 'jpg', 'jpeg'].contains(ext)) {
      throw StateError('Gambar portofolio harus berformat JPG atau PNG.');
    }
    if (['portfolios', 'activity-photos'].contains(actual) &&
        parentId == null) {
      throw StateError('ID item wajib untuk path Storage.');
    }
    final path =
        '$uid/${parentId == null ? '' : '$parentId/'}${const Uuid().v4()}.$ext';
    if (!demo) {
      await client!.storage
          .from(actual)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: mime[ext]!, upsert: false),
          );
    } else {
      memoryFiles[path] = bytes;
    }
    return path;
  }

  Future<void> deleteFiles(String bucket, List<String> paths) async {
    if (!demo && paths.isNotEmpty) {
      await client!.storage.from(actualBucket(bucket)).remove(paths);
    } else {
      for (final path in paths) {
        memoryFiles.remove(path);
      }
    }
  }
}
