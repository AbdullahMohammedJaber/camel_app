import 'dart:io';

import 'package:camel_market/core/data/data_source/auth/auth_data_source.dart';
import 'package:camel_market/core/data/response/auth/current_subscription_response.dart';
import 'package:camel_market/core/data/response/auth/my_packages_response.dart';
import 'package:camel_market/core/data/response/auth/subscription_plan_response.dart';
import 'package:camel_market/core/data/response/country/country_response.dart';
import 'package:camel_market/core/server/result.dart';
import 'package:camel_market/util/storge/feature_plans_storage.dart';

import 'package:camel_market/util/constants/app_strings.dart';

abstract class AuthRepo {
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
  Future<ApiResult<List<SubscriptionPlan>>> getMyPlans();
  Future<ApiResult<Map<String, dynamic>>> logout({
    required String refreshToken,
  });
  Future<ApiResult<Map<String, dynamic>>> deleteMyAccount();
  Future<ApiResult<List<Country>>> getCountries();
  Future<ApiResult<Map<String, dynamic>>> vOtp({
    required String phone,
    required String code,
  });
  Future<ApiResult<Map<String, dynamic>>> resendCode({required String phone});
  Future<ApiResult<SubscriptionPlanResponse>> getMyPlan();
  Future<ApiResult<CurrentSubscriptionResponse>> getCurrentSubscription();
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
  Future<ApiResult<MyPackagesResponse>> getMyPackages({bool activeOnly});
  Future<ApiResult<Map<String, dynamic>>> forgetPassword({
    required String phone,
  });
  Future<ApiResult<Map<String, dynamic>>> resetPassword({
    required String phone,
    required String otpCode,
    required String newPassword,
  });
}

class AuthRepoImpl extends AuthRepo {
  AuthDataSourceImpl authDataSourceImpl;
  AuthRepoImpl(this.authDataSourceImpl);
  @override
  Future<ApiResult<Map<String, dynamic>>> login({
    required Map<String, dynamic> data,
  }) async {
    final result = await authDataSourceImpl.login(data: data);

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
        message: result.messageAsString,
        statusCode: result.data!['statusCode'],
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> signup({
    required Map<String, dynamic> data,
  }) async {
    final result = await authDataSourceImpl.signup(data: data);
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> updateVerificationFiles({
    required Map<String, File> files,
    Map<String, dynamic>? fields,
  }) async {
    final result = await authDataSourceImpl.updateVerificationFiles(
      files: files,
      fields: fields,
    );
    if (result.isSuccess) {
      final payload = result.data!;
      if (payload['success'] == false) {
        return ApiResult.failed(
          message: payload['message'] ?? result.messageAsString,
          statusCode: payload['statusCode'] ?? result.statusCode,
          data: payload,
        );
      }
      return ApiResult.success(
        result.data!,
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.failed(
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> getMyVerificationData() async {
    final result = await authDataSourceImpl.getMyVerificationData();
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> submitVerification({
    required Map<String, dynamic> fields,
    required Map<String, File> files,
  }) async {
    final result = await authDataSourceImpl.submitVerification(
      fields: fields,
      files: files,
    );
    if (result.isSuccess) {
      final payload = result.data!;
      if (payload['success'] == false) {
        return ApiResult.failed(
          message: payload['message'] ?? result.messageAsString,
          statusCode: payload['statusCode'] ?? result.statusCode,
          data: payload,
        );
      }
      return ApiResult.success(
        payload,
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.failed(
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  /// Subscription/GetMyPlan → list of plans (accepts a list or a single plan).
  @override
  Future<ApiResult<List<SubscriptionPlan>>> getMyPlans() async {
    final result = await authDataSourceImpl.getMyPlan();
    if (result.isSuccess) {
      final payload = result.data!;
      if (payload['success'] == false) {
        return ApiResult.failed(
          message: payload['message'] ?? result.messageAsString,
          statusCode: payload['statusCode'] ?? result.statusCode,
        );
      }
      return ApiResult.success(SubscriptionPlan.listFromPayload(payload));
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.failed(
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> logout({
    required String refreshToken,
  }) async {
    final result = await authDataSourceImpl.logout(refreshToken: refreshToken);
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> deleteMyAccount() async {
    final result = await authDataSourceImpl.deleteMyAccount();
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<List<Country>>> getCountries() async {
    final result = await authDataSourceImpl.getCountries();
    if (result.isSuccess) {
      final countries = Country.listFromPayload(result.data);
      if (countries.isEmpty) {
        return ApiResult.failed(
          message: result.messageAsString,
          statusCode: result.statusCode,
        );
      }
      return ApiResult.success(countries);
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.failed(
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> vOtp({
    required String phone,
    required String code,
  }) async {
    final result = await authDataSourceImpl.vOtp(code: code, phone: phone);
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> resendCode({
    required String phone,
  }) async {
    final result = await authDataSourceImpl.resendCode(phone: phone);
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<SubscriptionPlanResponse>> getMyPlan() async {
    final result = await authDataSourceImpl.getMyPlan();
    if (result.isSuccess) {
      final payload = result.data!;
      if (payload['success'] == false || payload['data'] == null) {
        return ApiResult.failed(
          message: payload['message'] ?? result.messageAsString,
          statusCode: payload['statusCode'] ?? result.statusCode,
          data: SubscriptionPlanResponse.fromJson(payload),
        );
      }

      return ApiResult.success(SubscriptionPlanResponse.fromJson(result.data!));
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.failed(
        message: result.messageAsString,
        statusCode: result.statusCode,
        data:
            result.data is Map<String, dynamic>
                ? SubscriptionPlanResponse.fromJson(result.data!)
                : null,
      );
    }
  }

  @override
  Future<ApiResult<CurrentSubscriptionResponse>>
  getCurrentSubscription() async {
    final result = await authDataSourceImpl.getCurrentSubscription();
    if (result.isSuccess) {
      final payload = result.data!;
      if (payload['success'] == false || payload['data'] == null) {
        return ApiResult.failed(
          message: payload['message'] ?? result.messageAsString,
          statusCode: payload['statusCode'] ?? result.statusCode,
          data: CurrentSubscriptionResponse.fromJson(payload),
        );
      }

      return ApiResult.success(
        CurrentSubscriptionResponse.fromJson(result.data!),
      );
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.failed(
        message: result.messageAsString,
        statusCode: result.statusCode,
        data:
            result.data is Map<String, dynamic>
                ? CurrentSubscriptionResponse.fromJson(result.data!)
                : null,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> createSubscriptionPayment({
    required String couponCode,
    dynamic subscriptionId,
  }) async {
    final result = await authDataSourceImpl.createSubscriptionPayment(
      couponCode: couponCode,
      subscriptionId: subscriptionId,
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> createWalletTopupPayment({
    required num amount,
  }) async {
    final result = await authDataSourceImpl.createWalletTopupPayment(
      amount: amount,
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> checkPaymentStatusTester({
    required dynamic paymentId,
  }) async {
    final result = await authDataSourceImpl.checkPaymentStatusTester(
      paymentId: paymentId,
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> getFeaturePlans({
    required int featureType,
  }) async {
    final result = await authDataSourceImpl.getFeaturePlans(
      featureType: featureType,
    );
    if (result.isSuccess) {
      await FeaturePlansStorage.save(
        featureType: featureType,
        response: result.data!,
      );
      return ApiResult.success(
        result.data!,
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.failed(
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> purchaseProductPackage({
    required int planId,
    required int categoryId,
  }) async {
    final result = await authDataSourceImpl.purchaseProductPackage(
      planId: planId,
      categoryId: categoryId,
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<MyPackagesResponse>> getMyPackages({
    bool activeOnly = false,
  }) async {
    final result = await authDataSourceImpl.getMyPackages(
      activeOnly: activeOnly,
    );
    if (result.isSuccess) {
      return ApiResult.success(
        MyPackagesResponse.fromJson(result.data ?? const {}),
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    } else if (result.isNoInternet) {
      return ApiResult.noInternet(message: AppStrings.noInternet);
    } else {
      return ApiResult.failed(
        message: result.messageAsString,
        statusCode: result.statusCode,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> forgetPassword({
    required String phone,
  }) async {
    final result = await authDataSourceImpl.forgetPassword(phone: phone);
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> resetPassword({
    required String phone,
    required String otpCode,
    required String newPassword,
  }) async {
    final result = await authDataSourceImpl.resetPassword(
      phone: phone,
      otpCode: otpCode,
      newPassword: newPassword,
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
        message: result.messageAsString,
        statusCode: result.statusCode,
        data: result.data,
      );
    }
  }
}
