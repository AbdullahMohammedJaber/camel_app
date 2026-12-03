import 'dart:io';

import 'package:camel_market/core/data/response/auth/current_subscription_response.dart';
import 'package:camel_market/core/data/response/auth/subscription_plan_response.dart';
import 'package:camel_market/core/domain/repo/auth/auth_repo.dart';
import 'package:camel_market/core/server/result.dart';

class AuthUseCase {
  AuthRepoImpl authRepoImpl;
  AuthUseCase(this.authRepoImpl);

  Future<ApiResult<Map<String, dynamic>>> callLogin({
    required Map<String, dynamic> data,
  }) async {
    return await authRepoImpl.login(data: data);
  }

  Future<ApiResult<Map<String, dynamic>>> callsignup({
    required Map<String, dynamic> data,
    Map<String, dynamic>? queryParameters,
    Map<String, File>? files,
  }) async {
    return await authRepoImpl.signup(
      data: data,
      queryParameters: queryParameters,
      files: files,
    );
  }

  Future<ApiResult<Map<String, dynamic>>> callUpdateVerificationFiles({
    required Map<String, File> files,
  }) async {
    return await authRepoImpl.updateVerificationFiles(files: files);
  }

  Future<ApiResult<Map<String, dynamic>>> calllogout({
    required String refreshToken,
  }) async {
    return await authRepoImpl.logout(refreshToken: refreshToken);
  }

  Future<ApiResult<Map<String, dynamic>>> callDeleteMyAccount() async {
    return await authRepoImpl.deleteMyAccount();
  }

  Future<ApiResult<Map<String, dynamic>>> callVotp({
    required String phone,
    required String code,
  }) async {
    return await authRepoImpl.vOtp(code: code, phone: phone);
  }

  Future<ApiResult<Map<String, dynamic>>> callResendCode({
    required String phone,
  }) async {
    return await authRepoImpl.resendCode(phone: phone);
  }

  Future<ApiResult<SubscriptionPlanResponse>> callGetMyPlan() async {
    return await authRepoImpl.getMyPlan();
  }

  Future<ApiResult<CurrentSubscriptionResponse>>
  callGetCurrentSubscription() async {
    return await authRepoImpl.getCurrentSubscription();
  }

  Future<ApiResult<Map<String, dynamic>>> callCreateSubscriptionPayment({
    required String couponCode,
  }) async {
    return await authRepoImpl.createSubscriptionPayment(couponCode: couponCode);
  }

  Future<ApiResult<Map<String, dynamic>>> callCreateWalletTopupPayment({
    required num amount,
  }) async {
    return await authRepoImpl.createWalletTopupPayment(amount: amount);
  }

  Future<ApiResult<Map<String, dynamic>>> callCheckPaymentStatusTester({
    required dynamic paymentId,
  }) async {
    return await authRepoImpl.checkPaymentStatusTester(paymentId: paymentId);
  }

  Future<ApiResult<Map<String, dynamic>>> callGetFeaturePlans({
    required int featureType,
  }) async {
    return await authRepoImpl.getFeaturePlans(featureType: featureType);
  }

  Future<ApiResult<Map<String, dynamic>>> callPurchaseProductPackage({
    required int planId,
    required int categoryId,
  }) async {
    return await authRepoImpl.purchaseProductPackage(
      planId: planId,
      categoryId: categoryId,
    );
  }

  Future<ApiResult<Map<String, dynamic>>> callForgetPassword({
    required String phone,
  }) async {
    return await authRepoImpl.forgetPassword(phone: phone);
  }

  Future<ApiResult<Map<String, dynamic>>> callResetPassword({
    required String phone,
    required String otpCode,
    required String newPassword,
  }) async {
    return await authRepoImpl.resetPassword(
      phone: phone,
      otpCode: otpCode,
      newPassword: newPassword,
    );
  }
}
