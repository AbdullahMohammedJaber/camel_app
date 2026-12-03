import 'package:camel_market/core/data/response/notification/notification_response.dart';
import 'package:camel_market/util/enum.dart';

class NotificationsState {
  final RequestStatus status;
  final List<NotificationModel> notifications;
  final String? error;
  final bool hasMore;
  final int page;
  final RequestStatus markAsReadStatus;

  const NotificationsState({
    this.status = RequestStatus.initial,
    this.notifications = const [],
    this.error,
    this.hasMore = true,
    this.page = 1,
    this.markAsReadStatus = RequestStatus.initial,
  });

  NotificationsState copyWith({
    RequestStatus? status,
    List<NotificationModel>? notifications,
    String? error,
    bool? hasMore,
    int? page,
    RequestStatus? markAsReadStatus,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      markAsReadStatus: markAsReadStatus ?? this.markAsReadStatus,
    );
  }
}
