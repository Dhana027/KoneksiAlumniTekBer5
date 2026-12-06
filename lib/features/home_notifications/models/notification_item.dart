class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.category,
    required this.eventType,
    required this.title,
    required this.body,
    this.resourceType,
    this.resourceId,
    this.readAt,
    required this.createdAt,
  });

  final String id;
  final String category;
  final String eventType;
  final String title;
  final String body;
  final String? resourceType;
  final String? resourceId;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get isRead => readAt != null;

  factory NotificationItem.fromMap(Map<String, dynamic> map) {
    return NotificationItem(
      id: map['id'] as String,
      category: (map['category'] ?? '') as String,
      eventType: (map['event_type'] ?? '') as String,
      title: (map['title'] ?? '') as String,
      body: (map['body'] ?? '') as String,
      resourceType: map['resource_type'] as String?,
      resourceId: map['resource_id']?.toString(),
      readAt: map['read_at'] == null
          ? null
          : DateTime.tryParse(map['read_at'].toString()),
      createdAt:
          DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
