import 'dart:io';

import 'package:camel_market/core/data/response/auth/current_subscription_response.dart';
import 'package:camel_market/core/data/response/auth/my_packages_response.dart';
import 'package:camel_market/core/data/response/auth/subscription_plan_response.dart';
import 'package:camel_market/core/data/response/country/country_response.dart';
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
  }) async {
    return await authRepoImpl.signup(data: data);
  }

  Future<ApiResult<Map<String, dynamic>>> callUpdateVerificationFiles({
    required Map<String, File> files,
    Map<String, dynamic>? fields,
  }) async {
    return await authRepoImpl.updateVerificationFiles(
      files: files,
      fields: fields,
    );
  }

  Future<ApiResult<Map<String, dynamic>>> callGetMyVerificationData() async {
    return await authRepoImpl.getMyVerificationData();
  }

  Future<ApiResult<Map<String, dynamic>>> callSubmitVerification({
    required Map<String, dynamic> fields,
    required Map<String, File> files,
  }) async {
    return await authRepoImpl.submitVerification(fields: fields, files: files);
  }

  Future<ApiResult<List<SubscriptionPlan>>> callGetMyPlans() async {
    return await authRepoImpl.getMyPlans();
  }

  Future<ApiResult<Map<String, dynamic>>> calllogout({
    required String refreshToken,
  }) async {
    return await authRepoImpl.logout(refreshToken: refreshToken);
  }

  Future<ApiResult<Map<String, dynamic>>> callDeleteMyAccount() async {
    return await authRepoImpl.deleteMyAccount();
  }

  Future<ApiResult<List<Country>>> callGetCountries() async {
    return await authRepoImpl.getCountries();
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
    dynamic subscriptionId,
  }) async {
    return await authRepoImpl.createSubscriptionPayment(
      couponCode: couponCode,
      subscriptionId: subscriptionId,
    );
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

  Future<ApiResult<MyPackagesResponse>> callGetMyPackages({
    bool activeOnly = false,
  }) async {
    return await authRepoImpl.getMyPackages(activeOnly: activeOnly);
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
