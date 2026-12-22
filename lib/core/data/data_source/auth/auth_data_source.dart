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
  });
  Future<ApiResult<Map<String, dynamic>>> updateVerificationFiles({
    required Map<String, File> files,
    Map<String, dynamic>? fields,
  });
  Future<ApiResult<Map<String, dynamic>>> getMyVerificationData();
  Future<ApiResult<Map<String, dynamic>>> submitVerification({
    required Map<String, dynamic> fields,
    required Map<String, File> files,
  });
  Future<ApiResult<Map<String, dynamic>>> logout({
    required String refreshToken,
  });
  Future<ApiResult<Map<String, dynamic>>> deleteMyAccount();
  Future<ApiResult<Map<String, dynamic>>> getCountries();
  Future<ApiResult<Map<String, dynamic>>> vOtp({
    required String phone,
    required String code,
  });
  Future<ApiResult<Map<String, dynamic>>> resendCode({required String phone});
  Future<ApiResult<Map<String, dynamic>>> getMyPlan();
  Future<ApiResult<Map<String, dynamic>>> getCurrentSubscription();
  Future<ApiResult<Map<String, dynamic>>> createSubscriptionPayment({
    required String couponCode,
    dynamic subscriptionId,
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
  Future<ApiResult<Map<String, dynamic>>> getMyPackages({bool activeOnly});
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
  }) async {
    // JSON body: { fullName, phoneNumber, password, roleName }.
    return await dioClient.request(
      path: ApiService.signup,
      method: 'POST',
      data: data,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> updateVerificationFiles({
    required Map<String, File> files,
    Map<String, dynamic>? fields,
  }) async {
    // multipart/form-data: PlanId, CompanyName (text) + the changed files
    // (FrontIdentityImage, BackIdentityImage, SelfieWithIdentityImage,
    // CommercialLicense, ArticlesOfAssociation, BeneficialOwnersDocument).
    final hasFields = fields != null && fields.isNotEmpty;
    return await dioClient.request(
      path: ApiService.updateVerificationFiles,
      method: 'POST',
      data: fields ?? const {},
      isMultipart: files.isNotEmpty || hasFields,
      namedFiles: files,
      timeout: const Duration(seconds: 120),
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> getMyVerificationData() async {
    return await dioClient.request(
      path: ApiService.getMyVerificationData,
      method: 'GET',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> submitVerification({
    required Map<String, dynamic> fields,
    required Map<String, File> files,
  }) async {
    // multipart/form-data: PlanId, FrontIdentityImage, BackIdentityImage,
    // SelfieWithIdentityImage (+ CompanyName, CommercialLicense,
    // ArticlesOfAssociation, BeneficialOwnersDocument for business accounts).
    return await dioClient.request(
      path: ApiService.submitVerification,
      method: 'POST',
      isMultipart: true,
      data: fields,
      namedFiles: files,
      timeout: const Duration(seconds: 120),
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
      method: 'POST',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> getCountries() async {
    return await dioClient.request(
      path: ApiService.getCountries,
      method: 'GET',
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
    dynamic subscriptionId,
  }) async {
    // Body: { "subscriptionId": <SubmitVerification data>, "coupon_Code": optional }
    return await dioClient.request(
      path: ApiService.createSubscriptionPayment,
      method: 'POST',
      data: {
        if (subscriptionId != null) "subscriptionId": subscriptionId,
        if (couponCode.isNotEmpty) "coupon_Code": couponCode,
      },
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
  Future<ApiResult<Map<String, dynamic>>> getMyPackages({
    bool activeOnly = false,
  }) async {
    return await dioClient.request(
      path:
          activeOnly
              ? ApiService.getMyActivePackages
              : ApiService.getMyPackages,
      method: 'GET',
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
