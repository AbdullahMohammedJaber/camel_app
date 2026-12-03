import 'package:camel_market/core/data/data_source/live/live_seller_data_source.dart';
import 'package:camel_market/core/data/response/live/all_live_response.dart';
import 'package:camel_market/core/server/result.dart';
import 'package:camel_market/util/constants/app_strings.dart';

abstract class LiveSellerRepo {
  Future<ApiResult<Map<String, dynamic>>> startLive({
    required String title,
    required String describtion,
    required int featurePlanId,
  });
  Future<ApiResult<Map<String, dynamic>>> getToken({
    required String channleName,
  });
  Future<ApiResult<Map<String, dynamic>>> endLive({required int id});
  Future<ApiResult<LiveResponse>> getMyLives({
    required Map<String, dynamic> query,
  });
}

class LiveSellerRepoImpl extends LiveSellerRepo {
  LiveSellerDataSourceImpl liveSellerDataSourceImpl;
  LiveSellerRepoImpl(this.liveSellerDataSourceImpl);
  @override
  Future<ApiResult<Map<String, dynamic>>> getToken({
    required String channleName,
  }) async {
    final result = await liveSellerDataSourceImpl.getToken(
      channleName: channleName,
    );
    if (result.isFailed) {
      return ApiResult.failed(
        data: result.data,
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.success(result.data!);
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> startLive({
    required String title,
    required String describtion,
    required int featurePlanId,
  }) async {
    final result = await liveSellerDataSourceImpl.startLive(
      title: title,
      describtion: describtion,
      featurePlanId: featurePlanId,
    );
    if (result.isFailed) {
      return ApiResult.failed(
        data: result.data,
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.success(result.data!);
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> endLive({required int id}) async {
    final result = await liveSellerDataSourceImpl.endLive(id: id);
    if (result.isFailed) {
      return ApiResult.failed(
        data: result.data,
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.success(result.data!);
    }
  }

  @override
  Future<ApiResult<LiveResponse>> getMyLives({
    required Map<String, dynamic> query,
  }) async {
    final result = await liveSellerDataSourceImpl.getMyLives(query: query);
    if (result.isFailed) {
      return ApiResult.failed(
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.success(LiveResponse.fromJson(result.data!));
    }
  }
}
