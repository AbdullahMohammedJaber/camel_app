import 'dart:io';

import 'package:camel_market/core/data/data_source/customer/customer_profile_data_source.dart';
import 'package:camel_market/core/data/response/customer/customer_profile_response.dart';
import 'package:camel_market/core/server/result.dart';
import 'package:camel_market/util/constants/app_strings.dart';

abstract class CustomerProfileRepo {
  Future<ApiResult<CustomerProfileResponse>> getMyCustomerProfile();
  Future<ApiResult<Map<String, dynamic>>> updateMyProfile({
    required Map<String, dynamic> data,
    Map<String, File>? files,
  });
}

class CustomerProfileRepoImpl extends CustomerProfileRepo {
  CustomerProfileDataSourceImpl customerProfileDataSourceImpl;
  CustomerProfileRepoImpl(this.customerProfileDataSourceImpl);

  @override
  Future<ApiResult<CustomerProfileResponse>> getMyCustomerProfile() async {
    final result = await customerProfileDataSourceImpl.getMyCustomerProfile();

    if (result.isSuccess) {
      return ApiResult.success(CustomerProfileResponse.fromJson(result.data!));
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

  @override
  Future<ApiResult<Map<String, dynamic>>> updateMyProfile({
    required Map<String, dynamic> data,
    Map<String, File>? files,
  }) async {
    final result = await customerProfileDataSourceImpl.updateMyProfile(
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
