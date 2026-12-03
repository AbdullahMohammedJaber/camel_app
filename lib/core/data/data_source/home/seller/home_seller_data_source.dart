import 'dart:io';

import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/result.dart';
import 'package:camel_market/core/server/servise.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/enum.dart';

abstract class HomeSellerDataSource {
  Future<ApiResult<Map<String, dynamic>>> getDataSeller();
  Future<ApiResult<Map<String, dynamic>>> updateBusinessProfile({
    required String userId,
    required Map<String, dynamic> data,
    Map<String, File>? files,
  });
}

class HomeSellerDataSourceImpl extends HomeSellerDataSource {
  DioClient dioClient;
  HomeSellerDataSourceImpl(this.dioClient);
  @override
  Future<ApiResult<Map<String, dynamic>>> getDataSeller() async {
    return await dioClient.request(
      path:
          HelperAuth().getUser()?.data?.role.isAdvertiserRole == true
              ? ApiService.advertiserProfile
              : ApiService.sellerDetails,
      method: 'GET',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> updateBusinessProfile({
    required String userId,
    required Map<String, dynamic> data,
    Map<String, File>? files,
  }) async {
    final result = await dioClient.request<Map<String, dynamic>>(
      path: ApiService.updateBusinessProfile,
      method: 'POST',

      data: data,
      isMultipart: true,
      namedFiles: files,
    );

    return result;
  }
}
