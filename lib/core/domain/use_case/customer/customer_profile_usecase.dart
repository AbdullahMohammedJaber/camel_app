import 'dart:io';

import 'package:camel_market/core/data/response/customer/customer_profile_response.dart';
import 'package:camel_market/core/domain/repo/customer/customer_profile_repo.dart';
import 'package:camel_market/core/server/result.dart';

class CustomerProfileUsecase {
  CustomerProfileRepoImpl customerProfileRepoImpl;
  CustomerProfileUsecase(this.customerProfileRepoImpl);

  Future<ApiResult<CustomerProfileResponse>> getMyCustomerProfile() async {
    return customerProfileRepoImpl.getMyCustomerProfile();
  }

  Future<ApiResult<Map<String, dynamic>>> updateMyProfile({
    required Map<String, dynamic> data,
    Map<String, File>? files,
  }) async {
    return customerProfileRepoImpl.updateMyProfile(data: data, files: files);
  }
}
