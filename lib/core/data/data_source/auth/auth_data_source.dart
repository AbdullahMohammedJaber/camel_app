import 'dart:io';

import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/result.dart';
import 'package:camel_market/core/server/servise.dart';

abstract class AuthDataSource {
  Future<ApiResult<Map<String, dynamic>>> login({
    required Map<String, dynamic> data,
  });
  Future<ApiResult<Map<String, dynamic>>> signup({
    required Map<String, dynamic> data,
    Map<String, dynamic>? queryParameters,
    Map<String, File>? files,
  });
  Future<ApiResult<Map<String, dynamic>>> updateVerificationFiles({
    required Map<String, File> files,
  });
  Future<ApiResult<Map<String, dynamic>>> logout({
    required String refreshToken,
  });
  Future<ApiResult<Map<String, dynamic>>> deleteMyAccount();
  Future<ApiResult<Map<String, dynamic>>> vOtp({
    required String phone,
    required String code,
  });
  Future<ApiResult<Map<String, dynamic>>> resendCode({required String phone});
  Future<ApiResult<Map<String, dynamic>>> getMyPlan();
  Future<ApiResult<Map<String, dynamic>>> getCurrentSubscription();
  Future<ApiResult<Map<String, dynamic>>> createSubscriptionPayment({
    required String couponCode,
  });
  Future<ApiResult<Map<String, dynamic>>> createWalletTopupPayment({
    required num amount,
  });
  Future<ApiResult<Map<String, dynamic>>> checkPaymentStatusTester({
    required dynamic paymentId,
  });
  Future<ApiResult<Map<String, dynamic>>> getFeaturePlans({
    required int featureType,
  });
  Future<ApiResult<Map<String, dynamic>>> purchaseProductPackage({
    required int planId,
    required int categoryId,
  });
  Future<ApiResult<Map<String, dynamic>>> forgetPassword({
    required String phone,
  });
  Future<ApiResult<Map<String, dynamic>>> resetPassword({
    required String phone,
    required String otpCode,
    required String newPassword,
  });
}

class AuthDataSourceImpl extends AuthDataSource {
  DioClient dioClient;
  AuthDataSourceImpl(this.dioClient);
  @override
  Future<ApiResult<Map<String, dynamic>>> login({
    required Map<String, dynamic> data,
  }) async {
    return await dioClient.request(
      path: ApiService.login,
      method: 'POST',
      data: data,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> signup({
    required Map<String, dynamic> data,
    Map<String, dynamic>? queryParameters,
    Map<String, File>? files,
  }) async {
    return await dioClient.request(
      path: ApiService.signup,
      method: 'POST',
      data: data,
      queryParameters: queryParameters,
      isMultipart: files != null && files.isNotEmpty,
      namedFiles: files,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> updateVerificationFiles({
    required Map<String, File> files,
  }) async {
    return await dioClient.request(
      path: ApiService.updateVerificationFiles,
      method: 'POST',
      data: const {},
      isMultipart: files.isNotEmpty,
      namedFiles: files,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> logout({
    required String refreshToken,
  }) async {
    return await dioClient.request(
      path: "${ApiService.logout}?RefreshToken=$refreshToken",
      method: 'POST',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> deleteMyAccount() async {
    return await dioClient.request(
      path: ApiService.deleteMyAccount,
      method: 'DELETE',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> vOtp({
    required String phone,
    required String code,
  }) async {
    return await dioClient.request(
      path: ApiService.vOtp,
      method: 'POST',
      data: {"phone": phone, "code": code},
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> resendCode({
    required String phone,
  }) async {
    return await dioClient.request(
      path: ApiService.resendCode,
      method: 'POST',
      data: {"phoneNumber": phone},
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> getMyPlan() async {
    return await dioClient.request(path: ApiService.getMyPlan, method: 'GET');
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> getCurrentSubscription() async {
    return await dioClient.request(
      path: ApiService.getCurrentSubscription,
      method: 'GET',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> createSubscriptionPayment({
    required String couponCode,
  }) async {
    return await dioClient.request(
      path: ApiService.createSubscriptionPayment,
      method: 'POST',
      data: couponCode.isEmpty ? {} : {"coupon_Code": couponCode},
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> createWalletTopupPayment({
    required num amount,
  }) async {
    return await dioClient.request(
      path: ApiService.createWalletTopupPayment,
      method: 'POST',
      data: {'amount': amount},
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> checkPaymentStatusTester({
    required dynamic paymentId,
  }) async {
    return await dioClient.request(
      path: "${ApiService.checkPaymentStatusTester}?paymentId=$paymentId",
      method: 'GET',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> getFeaturePlans({
    required int featureType,
  }) async {
    return await dioClient.request(
      path: ApiService.getFeaturePlans,
      method: 'GET',
      queryParameters: {'featureType': featureType},
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> purchaseProductPackage({
    required int planId,
    required int categoryId,
  }) async {
    return await dioClient.request(
      path: ApiService.purchaseProductPackage,
      method: 'POST',
      queryParameters: {'planId': planId, 'categoryId': categoryId},
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> forgetPassword({
    required String phone,
  }) async {
    return await dioClient.request(
      path: ApiService.forgotPassword,
      method: 'POST',
      queryParameters: {"PhoneNumber": phone},
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> resetPassword({
    required String phone,
    required String otpCode,
    required String newPassword,
  }) async {
    return await dioClient.request(
      path: ApiService.resetPassword,
      method: 'POST',
      data: {
        "phoneNumber": phone,
        "otpCode": otpCode,
        "newPassword": newPassword,
      },
    );
  }
}
