import 'dart:io';

import 'package:camel_market/core/data/response/home/data_seller_response.dart';
import 'package:camel_market/core/domain/repo/home/seller/home_seller_repo.dart';
import 'package:camel_market/core/server/result.dart';

class HomeSellerUsecase {
  HomeSellerRepoImpl homeSellerRepoImpl;
  HomeSellerUsecase(this.homeSellerRepoImpl);
  Future<ApiResult<DataSellerResponse>> getDataSeller() async {
    return await homeSellerRepoImpl.getDataSeller();
  }

  Future<ApiResult<Map<String, dynamic>>> updateBusinessProfile({
    required String userId,
    required Map<String, dynamic> data,
    Map<String, File>? files,
  }) async {
    return await homeSellerRepoImpl.updateBusinessProfile(
      userId: userId,
      data: data,
      files: files,
    );
  }
}
