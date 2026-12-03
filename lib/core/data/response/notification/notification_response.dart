class NotificationResponse {
  final List<NotificationModel> data;
  final bool? success;
  final dynamic message;
  final num? statusCode;
  final dynamic errors;

  NotificationResponse({
    required this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final List<dynamic> items;

    if (rawData is Map && rawData['items'] is List) {
      items = rawData['items'] as List;
    } else if (rawData is List) {
      items = rawData;
    } else {
      items = const [];
    }

    return NotificationResponse(
      data:
          items
              .whereType<Map>()
              .map(
                (item) =>
                    NotificationModel.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList(),
      success: json['success'],
      message: json['message'],
      statusCode: json['statusCode'],
      errors: json['errors'],
    );
  }
}

class NotificationModel {
  final int id;
  final String title;
  final String body;
  final String createdAt;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: _readInt(json['id']),
      title: (json['title'] ?? json['name'] ?? '').toString(),
      body:
          (json['body'] ??
                  json['message'] ??
                  json['description'] ??
                  json['content'] ??
                  '')
              .toString(),
      createdAt:
          (json['createdAt'] ??
                  json['created_At'] ??
                  json['createdOn'] ??
                  json['date'] ??
                  '')
              .toString(),
      isRead: _readBool(json['isRead'] ?? json['is_Read'] ?? json['read']),
    );
  }

  NotificationModel copyWith({
    int? id,
    String? title,
    String? body,
    String? createdAt,
    bool? isRead,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  static int _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _readBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;
    final text = value?.toString().toLowerCase();
    return text == 'true' || text == '1';
  }
}
