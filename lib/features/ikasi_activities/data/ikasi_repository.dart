import 'dart:typed_data';

import 'package:fp_tekber_kel5/features/ikasi_activities/models/activity_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class IkasiRepository {
  IkasiRepository(this._client);
  final SupabaseClient _client;
  final _pendingPhotos = <String, Map<String, dynamic>>{};

  Future<Map<String, dynamic>> getMyAccountSummary() async {
    final result = await _client.rpc('get_my_account_summary');
    return Map<String, dynamic>.from(result as Map);
  }

  Future<List<ActivityItem>> fetchActivities({
    String? category,
    String? status,
  }) async {
    var query = _client
        .from('activities')
        .select(
          'id, title, description, category, status, location, activity_photos(storage_path), activity_links(url), starts_at, ends_at, created_by, created_at',
        );
    if (category != null && category.isNotEmpty) {
      query = query.eq('category', category);
    }
    if (status != null && status.isNotEmpty) {
      query = query.eq('status', status);
    }
    final rows = await query.order('starts_at', ascending: false);
    return (rows as List)
        .map((e) => ActivityItem.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<ActivityItem> fetchActivityDetail(String activityId) async {
    final row = await _client
        .from('activities')
        .select(
          'id, title, description, category, status, location, activity_photos(storage_path), activity_links(url), starts_at, ends_at, created_by, created_at',
        )
        .eq('id', activityId)
        .single();
    return ActivityItem.fromMap(Map<String, dynamic>.from(row as Map));
  }

  Future<List<ActivityLinkItem>> fetchActivityLinks(String activityId) async {
    final rows = await _client
        .from('activity_links')
        .select('id, activity_id, title, url, position')
        .eq('activity_id', activityId)
        .order('position', ascending: true);
    return (rows as List)
        .map(
          (e) => ActivityLinkItem.fromMap(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  Future<List<ActivityPhotoItem>> fetchActivityPhotos(String activityId) async {
    final rows = await _client
        .from('activity_photos')
        .select('id, activity_id, storage_path, position')
        .eq('activity_id', activityId)
        .order('position', ascending: true);
    return (rows as List)
        .map(
          (e) => ActivityPhotoItem.fromMap(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  Future<String> createSignedPhotoUrl(String storagePath) async {
    // activity-photos is a private bucket; signed URL is needed to display.
    final url = await _client.storage
        .from('activity-photos')
        .createSignedUrl(storagePath, 60 * 60);
    return url;
  }

  Future<ActivityItem> createActivity({
    required String title,
    String? description,
    required String category,
    required String status,
    String? locationName,
    DateTime? startsAt,
    DateTime? endsAt,
    String? registrationUrl,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Sesi login tidak ditemukan.');
    }
    final payload = <String, dynamic>{
      'title': title,
      'description': description,
      'category': category,
      'status': status,
      'location': locationName ?? 'Online',
      'starts_at': startsAt?.toUtc().toIso8601String(),
      'ends_at': endsAt?.toUtc().toIso8601String(),
      'created_by': userId,
    };
    final row = await _client
        .from('activities')
        .insert(payload)
        .select(
          'id, title, description, category, status, location, activity_photos(storage_path), activity_links(url), starts_at, ends_at, created_by, created_at',
        )
        .single();
    if (registrationUrl != null && registrationUrl.trim().isNotEmpty) {
      await addActivityLink(
        activityId: row['id'],
        title: 'Link terkait',
        url: registrationUrl,
        position: 1,
      );
    }
    return ActivityItem.fromMap(Map<String, dynamic>.from(row as Map));
  }

  Future<void> updateActivity({
    required String activityId,
    required String title,
    String? description,
    required String category,
    required String status,
    String? locationName,
    DateTime? startsAt,
    DateTime? endsAt,
    String? registrationUrl,
  }) async {
    await _client
        .from('activities')
        .update({
          'title': title,
          'description': description,
          'category': category,
          'status': status,
          'location': locationName ?? 'Online',
          'starts_at': startsAt?.toUtc().toIso8601String(),
          'ends_at': endsAt?.toUtc().toIso8601String(),
        })
        .eq('id', activityId);
    if (registrationUrl != null && registrationUrl.trim().isNotEmpty) {
      final links = await fetchActivityLinks(activityId);
      if (links.isEmpty) {
        await addActivityLink(
          activityId: activityId,
          title: 'Link terkait',
          url: registrationUrl,
          position: 1,
        );
      } else {
        await _client
            .from('activity_links')
            .update({'url': registrationUrl})
            .eq('id', links.first.id);
      }
    }
  }

  Future<void> addActivityLink({
    required String activityId,
    required String title,
    required String url,
    required int position,
  }) async {
    await _client.from('activity_links').insert({
      'activity_id': activityId,
      'title': title,
      'url': url,
      'position': position,
    });
  }

  Future<void> deleteActivityLink(String linkId) async {
    await _client.from('activity_links').delete().eq('id', linkId);
  }

  Future<void> addActivityPhotoRecord({
    required String activityId,
    required String storagePath,
    required int position,
  }) async {
    await _client.from('activity_photos').insert({
      'activity_id': activityId,
      'storage_path': storagePath,
      'position': position,
      ...?_pendingPhotos[storagePath],
    });
  }

  Future<String> uploadActivityPhoto({
    required String activityId,
    required String fileName,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Sesi login tidak ditemukan.');
    }
    if (bytes.isEmpty ||
        bytes.length > 5242880 ||
        !['image/jpeg', 'image/png'].contains(contentType)) {
      throw StateError('Pilih JPG/PNG maksimal 5 MB.');
    }
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path = '$userId/$activityId/$safeName';
    await _client.storage
        .from('activity-photos')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: false),
        );
    _pendingPhotos[path] = {
      'file_size': bytes.length,
      'mime_type': contentType,
    };
    return path;
  }

  Future<void> deleteActivity(String activityId) async {
    final files = await _client
        .from('activity_photos')
        .select('storage_path')
        .eq('activity_id', activityId);
    if (files.isNotEmpty) {
      await _client.storage
          .from('activity-photos')
          .remove(files.map((r) => r['storage_path'] as String).toList());
    }
    await _client.from('activities').delete().eq('id', activityId);
  }
}
