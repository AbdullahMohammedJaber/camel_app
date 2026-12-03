import 'package:camel_market/core/data/response/notification/notification_response.dart';
import 'package:camel_market/core/domain/repo/notification/notification_repo.dart';
import 'package:camel_market/core/server/result.dart';

class NotificationUsecase {
  NotificationRepoImpl notificationRepoImpl;
  NotificationUsecase(this.notificationRepoImpl);

  Future<ApiResult<NotificationResponse>> callGetNotifications() async {
    return await notificationRepoImpl.getNotifications();
  }

  Future<ApiResult<Map<String, dynamic>>> callMarkAsRead({
    required int id,
  }) async {
    return await notificationRepoImpl.markAsRead(id: id);
  }
}
