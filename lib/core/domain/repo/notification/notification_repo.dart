import 'package:camel_market/core/data/data_source/notification/notification_data_source.dart';
import 'package:camel_market/core/data/response/notification/notification_response.dart';
import 'package:camel_market/core/server/result.dart';
import 'package:camel_market/util/constants/app_strings.dart';

abstract class NotificationRepo {
  Future<ApiResult<NotificationResponse>> getNotifications();
  Future<ApiResult<Map<String, dynamic>>> markAsRead({required int id});
}

class NotificationRepoImpl extends NotificationRepo {
  NotificationDataSourceImpl notificationDataSourceImpl;
  NotificationRepoImpl(this.notificationDataSourceImpl);

  @override
  Future<ApiResult<NotificationResponse>> getNotifications() async {
    final result = await notificationDataSourceImpl.getNotifications();

    if (result.isFailed) {
      return ApiResult.failed(
        data: result.data,
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isSuccess) {
      return ApiResult.success(NotificationResponse.fromJson(result.data!));
    } else {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> markAsRead({required int id}) async {
    final result = await notificationDataSourceImpl.markAsRead(id: id);

    if (result.isFailed) {
      return ApiResult.failed(
        data: result.data,
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isSuccess) {
      return ApiResult.success(result.data!);
    } else {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    }
  }
}
