import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/result.dart';
import 'package:camel_market/core/server/servise.dart';

abstract class NotificationDataSource {
  Future<ApiResult<Map<String, dynamic>>> getNotifications();
  Future<ApiResult<Map<String, dynamic>>> markAsRead({required int id});
}

class NotificationDataSourceImpl extends NotificationDataSource {
  DioClient dioClient;
  NotificationDataSourceImpl(this.dioClient);

  @override
  Future<ApiResult<Map<String, dynamic>>> getNotifications() async {
    return dioClient.request(path: ApiService.notifications, method: 'GET');
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> markAsRead({required int id}) async {
    return dioClient.request(
      path: ApiService.markNotificationAsRead,
      method: 'POST',
      queryParameters: {'id': id},
    );
  }
}
