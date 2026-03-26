class NotificationResponse {
  final bool successful;
  final String message;
  final NotificationData data;

  NotificationResponse({
    required this.successful,
    required this.message,
    required this.data,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      successful: json['successful'] ?? false,
      message: json['message'] ?? '',
      data: NotificationData.fromJson(json['data'] ?? {}),
    );
  }
}

class NotificationData {
  final List<NotificationItem> notifications;
  final int? totalPages;
  final int? currentPage;
  final bool? hasMorePages;

  NotificationData({
    required this.notifications,
    this.totalPages,
    this.currentPage,
    this.hasMorePages,
  });

  factory NotificationData.fromJson(Map<String, dynamic> json) {
    return NotificationData(
      notifications: (json['Notifications'] as List<dynamic>?)
              ?.map((e) => NotificationItem.fromJson(e))
              .toList() ??
          [],
      totalPages: json['total_pages'],
      currentPage: json['current_page'],
      hasMorePages: json['hasMorePages'],
    );
  }
}

class NotificationItem {
  final int id;
  final String title;
  final String body;
  final int isRead;
  final String user;
  final String createdAt;

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    required this.user,
    required this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      isRead: json['is_read'] ?? 0,
      user: json['user'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}
