class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    required this.status,
    this.coverImagePath,
    this.locationName,
    this.startsAt,
    this.endsAt,
    this.registrationUrl,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String? description;
  final String category;
  final String status;
  final String? coverImagePath;
  final String? locationName;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? registrationUrl;
  final String createdBy;
  final DateTime createdAt;

  bool get isPublished => status == 'published';
  bool get isDraft => status == 'draft';

  String get categoryLabel {
    switch (category) {
      case 'seminar':
        return 'Seminar';
      case 'workshop':
        return 'Workshop';
      case 'career':
        return 'Career';
      default:
        return category;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'published':
        return 'Published';
      case 'draft':
        return 'Draft';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  factory ActivityItem.fromMap(Map<String, dynamic> map) {
    return ActivityItem(
      id: map['id'] as String,
      title: (map['title'] ?? '') as String,
      description: map['description'] as String?,
      category: (map['category'] ?? '') as String,
      status: (map['status'] ?? '') as String,
      coverImagePath:
          (map['activity_photos'] as List?)?.firstOrNull?['storage_path']
              as String?,
      locationName: map['location'] as String?,
      startsAt: map['starts_at'] == null
          ? null
          : DateTime.tryParse(map['starts_at'].toString()),
      endsAt: map['ends_at'] == null
          ? null
          : DateTime.tryParse(map['ends_at'].toString()),
      registrationUrl:
          (map['activity_links'] as List?)?.firstOrNull?['url'] as String?,
      createdBy: (map['created_by'] ?? '') as String,
      createdAt:
          DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class ActivityLinkItem {
  const ActivityLinkItem({
    required this.id,
    required this.activityId,
    required this.title,
    required this.url,
    required this.position,
  });

  final String id;
  final String activityId;
  final String title;
  final String url;
  final int position;

  factory ActivityLinkItem.fromMap(Map<String, dynamic> map) {
    return ActivityLinkItem(
      id: map['id'] as String,
      activityId: (map['activity_id'] ?? '') as String,
      title: (map['title'] ?? '') as String,
      url: (map['url'] ?? '') as String,
      position: (map['position'] as num?)?.toInt() ?? 1,
    );
  }
}

class ActivityPhotoItem {
  const ActivityPhotoItem({
    required this.id,
    required this.activityId,
    required this.storagePath,
    required this.position,
  });

  final String id;
  final String activityId;
  final String storagePath;
  final int position;

  factory ActivityPhotoItem.fromMap(Map<String, dynamic> map) {
    return ActivityPhotoItem(
      id: map['id'] as String,
      activityId: (map['activity_id'] ?? '') as String,
      storagePath: (map['storage_path'] ?? '') as String,
      position: (map['position'] as num?)?.toInt() ?? 1,
    );
  }
}
