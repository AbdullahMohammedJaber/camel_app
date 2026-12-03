import 'dart:io';

import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/result.dart';
import 'package:camel_market/core/server/servise.dart';

abstract class CustomerProfileDataSource {
  Future<ApiResult<Map<String, dynamic>>> getMyCustomerProfile();
  Future<ApiResult<Map<String, dynamic>>> updateMyProfile({
    required Map<String, dynamic> data,
    Map<String, File>? files,
  });
}

class CustomerProfileDataSourceImpl extends CustomerProfileDataSource {
  DioClient dioClient;
  CustomerProfileDataSourceImpl(this.dioClient);

  @override
  Future<ApiResult<Map<String, dynamic>>> getMyCustomerProfile() async {
    return dioClient.request(path: ApiService.customerProfile, method: 'GET');
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> updateMyProfile({
    required Map<String, dynamic> data,
    Map<String, File>? files,
  }) async {
    return dioClient.request(
      path: ApiService.updateMyProfile,
      method: 'POST',
      data: data,
      isMultipart: true,
      namedFiles: files,
    );
  }
}
