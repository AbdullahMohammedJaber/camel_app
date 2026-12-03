import 'dart:io';

import 'package:camel_market/core/data/data_source/home/seller/home_seller_data_source.dart';
import 'package:camel_market/core/data/response/home/data_seller_response.dart';
import 'package:camel_market/core/server/result.dart';
import 'package:camel_market/util/constants/app_strings.dart';

abstract class HomeSellerRepo {
  Future<ApiResult<DataSellerResponse>> getDataSeller();
  Future<ApiResult<Map<String, dynamic>>> updateBusinessProfile({
    required String userId,
    required Map<String, dynamic> data,
    Map<String, File>? files,
  });
}

class HomeSellerRepoImpl extends HomeSellerRepo {
  HomeSellerDataSourceImpl homeSellerDataSourceImpl;
  HomeSellerRepoImpl(this.homeSellerDataSourceImpl);
  @override
  Future<ApiResult<DataSellerResponse>> getDataSeller() async {
    final result = await homeSellerDataSourceImpl.getDataSeller();
    if (result.isFailed) {
      return ApiResult.failed(
        data: result.data,
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.success(DataSellerResponse.fromJson(result.data!));
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> updateBusinessProfile({
    required String userId,
    required Map<String, dynamic> data,
    Map<String, File>? files,
  }) async {
    final result = await homeSellerDataSourceImpl.updateBusinessProfile(
      userId: userId,
      data: data,
      files: files,
    );
    if (result.isSuccess) {
      return ApiResult.success(
        result.data!,
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.failed(
        data: result.data,
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    }
  }
}
