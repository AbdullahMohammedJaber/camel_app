import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/request/auth/signup_request.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camel_market/core/data/response/auth/user_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/features/auth/account_rejected_screen.dart';
import 'package:camel_market/features/auth/account_update_verification_files_screen.dart';
import 'package:camel_market/features/auth/close_account.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/features/auth/v_otp.dart';
import 'package:camel_market/features/customer/root/root_customer_screen.dart';
import 'package:camel_market/features/seller/root/root_seller_screen.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/NavigatorObserver/Navigator_observe.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/fcm/fcm.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthState());

  final ImagePicker _picker = ImagePicker();
  Timer? _otpTimer;

  void selectVendorType(UserRole type) {
    emit(state.copyWith(userRole: type));
  }

  void selectSignupAccountType(SignupAccountType type) {
    emit(state.copyWith(selectedSignupAccountType: type, userRole: type.role));
  }

  Future<void> pickSignupIdentityImage({
    required SignupIdentityImageType type,
    required SignupImageSource source,
  }) async {
    final imageSource =
        source == SignupImageSource.camera
            ? ImageSource.camera
            : ImageSource.gallery;
    final pickedFile = await _picker.pickImage(source: imageSource);

    if (pickedFile == null) return;

    final file = File(pickedFile.path);
    switch (type) {
      case SignupIdentityImageType.front:
        emit(
          state.copyWith(
            frontIdentityImage: file,
            selectedSignupImageSource: source,
            errorMessage: null,
          ),
        );
        break;
      case SignupIdentityImageType.back:
        emit(
          state.copyWith(
            backIdentityImage: file,
            selectedSignupImageSource: source,
            errorMessage: null,
          ),
        );
        break;
      case SignupIdentityImageType.personalWithIdentity:
        emit(
          state.copyWith(
            personalIdentityImage: file,
            selectedSignupImageSource: source,
            errorMessage: null,
          ),
        );
        break;
    }
  }

  void removeSignupIdentityImage(SignupIdentityImageType type) {
    switch (type) {
      case SignupIdentityImageType.front:
        emit(state.copyWith(clearFrontIdentityImage: true));
        break;
      case SignupIdentityImageType.back:
        emit(state.copyWith(clearBackIdentityImage: true));
        break;
      case SignupIdentityImageType.personalWithIdentity:
        emit(state.copyWith(clearPersonalIdentityImage: true));
        break;
    }
  }

  void clearVerificationImages() {
    emit(
      state.copyWith(
        updateVerificationFilesStatus: AuthStatus.initial,
        clearFrontIdentityImage: true,
        clearBackIdentityImage: true,
        clearPersonalIdentityImage: true,
      ),
    );
  }

  Future<void> loginFunction({
    required String phone,
    required String password,
  }) async {
    emit(state.copyWith(loginStatus: AuthStatus.loading, errorMessage: null));

    try {
      final result = await UserCaseState().authUserCase.callLogin(
        data: {"phone_Number": phone, "password": password},
      );

      result.handle(
        onSuccess: (data) {
          UserResponse user = UserResponse.fromJson(result.data!);
          HelperAuth().loginUser(user);
          emit(state.copyWith(loginStatus: AuthStatus.success));
          _routeAfterLogin(user.data);
        },
        onFailed: (message, code) {
          emit(
            state.copyWith(
              loginStatus: AuthStatus.error,
              errorMessage: message,
            ),
          );
          showMessage(message, value: false);
          if (code == 401) {
            resendCodeOtp(phone: phone, goLogin: true);
          } else if (code == 402) {
            // _cacheUserFromFailedLogin(result.data);
            // ToWithFade(
            //   NavigationService.navigatorKey.currentContext!,
            //   const AccountVerificationSubscriptionScreen(),
            // );
          }
        },
        onNoInternet: () {
          showMessage(AppStrings.noInternet, value: false);
          emit(
            state.copyWith(
              loginStatus: AuthStatus.error,
              errorMessage: AppStrings.noInternet,
            ),
          );
        },
      );
    } catch (e) {
      showMessage(AppStrings.noInternet, value: false);
      emit(
        state.copyWith(
          loginStatus: AuthStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _routeAfterLogin(Data? user) {
    if (user == null) {
      toRemoveAll(LoginScreen());
      return;
    }

    if (user.isVerificationRejected) {
      ToWithFade(
        NavigationService.navigatorKey.currentContext!,
        AccountRejectedScreen(reason: user.verificationRejectionReason),
      );
      return;
    }

    if (user.isVerificationNeedModification) {
      ToWithFade(
        NavigationService.navigatorKey.currentContext!,
        AccountUpdateVerificationFilesScreen(
          rejectionReason: user.verificationRejectionReason,
        ),
      );
      return;
    }

    if (user.isVerificationPending) {
      ToWithFade(
        NavigationService.navigatorKey.currentContext!,
        CloseAccountScreen(),
      );
      return;
    }

    if (user.isVerificationActive) {
      showMessage(AppStrings.doneLoginLoginBnjah, value: true);
      if (user.role.isCustomerRole) {
        toRemoveAll(RootCustomerScreen());
      } else {
        toRemoveAll(RootSellerScreen());
      }
      updateFcmToken();
      return;
    }

    ToWithFade(
      NavigationService.navigatorKey.currentContext!,
      CloseAccountScreen(),
    );
  }

  Future<void> updateVerificationFiles() async {
    if (!state.hasRequiredSignupImages) {
      const message = AppStrings.alrjaIrfaqImagesIdAlmtlwbh;
      showMessage(message, value: false);
      emit(
        state.copyWith(
          updateVerificationFilesStatus: AuthStatus.error,
          errorMessage: message,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        updateVerificationFilesStatus: AuthStatus.loading,
        errorMessage: null,
      ),
    );

    final requestFiles = <String, File>{
      'FrontIdentityImage': state.frontIdentityImage!,
      'BackIdentityImage': state.backIdentityImage!,
      'SelfieWithIdentityImage': state.personalIdentityImage!,
    };

    final result = await UserCaseState().authUserCase
        .callUpdateVerificationFiles(files: requestFiles);

    result.handle(
      onSuccess: (data) {
        final message =
            result.messageAsString.isNotEmpty
                ? result.messageAsString
                : AppStrings.doneHfzChangesBnjah;
        showMessage(message, value: true);
        emit(
          state.copyWith(
            updateVerificationFilesStatus: AuthStatus.success,
            errorMessage: null,
          ),
        );
        HelperAuth().logoutUser();
        _openLoginBackedScreen(const CloseAccountScreen());
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            updateVerificationFilesStatus: AuthStatus.error,
            errorMessage: message,
          ),
        );
        showMessage(message, value: false);
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            updateVerificationFilesStatus: AuthStatus.error,
            errorMessage: AppStrings.noInternet,
          ),
        );
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }

  void _openLoginBackedScreen(Widget screen) {
    final navigator = NavigationService.navigatorKey.currentState;
    if (navigator == null) return;

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (_) => false,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NavigationService.navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => screen),
      );
    });
  }

  Future<void> signupFunction({
    required String phone,
    required String password,
    required String name,
  }) async {
    if (!state.hasRequiredSignupImages) {
      const message = AppStrings.alrjaIrfaqImagesIdAlmtlwbh;
      showMessage(message, value: false);
      emit(
        state.copyWith(registerStatus: AuthStatus.error, errorMessage: message),
      );
      return;
    }

    final accountType = state.selectedSignupAccountType;
    final request = SignupRequestModel(
      fullName: name,
      phoneNumber: phone,
      password: password,
      roleName: accountType.roleName,
      frontIdentityImage: state.frontIdentityImage!,
      backIdentityImage: state.backIdentityImage!,
      selfieWithIdentityImage: state.personalIdentityImage!,
    );

    emit(
      state.copyWith(registerStatus: AuthStatus.loading, errorMessage: null),
    );

    final result = await UserCaseState().authUserCase.callsignup(
      data: const {},
      queryParameters: request.toQueryParameters(),
      files: request.toFiles(),
    );

    result.handle(
      onSuccess: (data) {
        showMessage(data['data'], value: true);
        startOtpTimer();
        emit(
          state.copyWith(
            registerStatus: AuthStatus.success,
            errorMessage: data['message'],
            registeredPhone: phone,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            registerStatus: AuthStatus.error,
            errorMessage: message,
          ),
        );
        showMessage(message, value: false);
      },
      onNoInternet: () {
        showMessage(AppStrings.noInternet, value: false);

        emit(
          state.copyWith(
            registerStatus: AuthStatus.error,
            errorMessage: AppStrings.noInternet,
          ),
        );
      },
    );
  }

  Future<void> logoutUser() async {
    try {
      showBoatToast();
      final result = await UserCaseState().authUserCase.calllogout(
        refreshToken: HelperAuth().getUser()!.data!.refreshToken!,
      );
      closeAllLoading();
      result.handle(
        onSuccess: (data) {
          showMessage(data['data'], value: true);
          HelperAuth().logoutUser();
          toRemoveAll(LoginScreen());
        },
        onFailed: (message, code) {
          showMessage(message, value: false);
        },
        onNoInternet: () {
          showMessage(result.messageAsString, value: false);
        },
      );
    } catch (e) {
      closeAllLoading();
    }
  }

  Future<void> deleteMyAccount() async {
    try {
      showBoatToast();
      final result = await UserCaseState().authUserCase.callDeleteMyAccount();
      closeAllLoading();

      result.handle(
        onSuccess: (data) {
          final message = result.messageAsString;
          if (message.isNotEmpty) showMessage(message, value: true);
          HelperAuth().logoutUser();
          toRemoveAll(LoginScreen());
        },
        onFailed: (message, code) {
          showMessage(message, value: false);
        },
        onNoInternet: () {
          showMessage(AppStrings.noInternet, value: false);
        },
      );
    } catch (_) {
      closeAllLoading();
      showMessage(AppStrings.noInternet, value: false);
    }
  }

  Future<void> vOtp({required String phone, required String code}) async {
    emit(
      state.copyWith(verifyCodeStatus: AuthStatus.loading, errorMessage: null),
    );
    final result = await UserCaseState().authUserCase.callVotp(
      code: code,
      phone: phone,
    );
    result.handle(
      onSuccess: (data) {
        _otpTimer?.cancel();
        _cacheUserFromFailedLogin(data);
        showMessage(AppStrings.doneTakydAccountAlrjaLoginLogin, value: true);
        emit(state.copyWith(verifyCodeStatus: AuthStatus.success));
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            verifyCodeStatus: AuthStatus.error,
            errorMessage: message,
          ),
        );
        showMessage(message, value: false);
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            verifyCodeStatus: AuthStatus.error,
            errorMessage: AppStrings.noInternet,
          ),
        );
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }

  Future<void> resendCodeOtp({
    required String phone,
    bool goLogin = false,
  }) async {
    showBoatToast();
    final result = await UserCaseState().authUserCase.callResendCode(
      phone: phone,
    );
    closeAllLoading();
    result.handle(
      onSuccess: (data) {
        showMessage(data['data'], value: true);
        startOtpTimer();
        if (goLogin) {
          ToWithFade(
            NavigationService.navigatorKey.currentContext!,
            VOtpScreen(phone: phone),
          );
        }
      },
      onFailed: (message, code) {
        showMessage(message, value: false);
      },
      onNoInternet: () {
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }

  Future<void> forgetPassword({required String phone}) async {
    emit(
      state.copyWith(
        forgotPasswordStatus: AuthStatus.loading,
        errorMessage: null,
      ),
    );

    final result = await UserCaseState().authUserCase.callForgetPassword(
      phone: phone,
    );
    result.handle(
      onSuccess: (data) {
        final message =
            (data['message'] ?? data['data'] ?? 'تم إرسال رمز التحقق')
                .toString();
        showMessage(message, value: true);
        emit(
          state.copyWith(
            forgotPasswordStatus: AuthStatus.success,
            registeredPhone: phone,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            forgotPasswordStatus: AuthStatus.error,
            errorMessage: message,
          ),
        );
        showMessage(message, value: false);
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            forgotPasswordStatus: AuthStatus.error,
            errorMessage: AppStrings.noInternet,
          ),
        );
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }

  Future<void> resetPassword({
    required String phone,
    required String otpCode,
    required String newPassword,
  }) async {
    emit(
      state.copyWith(
        resetPasswordStatus: AuthStatus.loading,
        errorMessage: null,
      ),
    );

    final result = await UserCaseState().authUserCase.callResetPassword(
      phone: phone,
      otpCode: otpCode,
      newPassword: newPassword,
    );
    result.handle(
      onSuccess: (data) {
        final message =
            (data['message'] ?? data['data'] ?? AppStrings.doneHfzChangesBnjah)
                .toString();
        showMessage(message, value: true);
        emit(state.copyWith(resetPasswordStatus: AuthStatus.success));
        toRemoveAll(LoginScreen());
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            resetPasswordStatus: AuthStatus.error,
            errorMessage: message,
          ),
        );
        showMessage(message, value: false);
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            resetPasswordStatus: AuthStatus.error,
            errorMessage: AppStrings.noInternet,
          ),
        );
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }

  Future<void> getMySubscriptionPlan() async {
    emit(
      state.copyWith(
        subscriptionPlanStatus: AuthStatus.loading,
        errorMessage: null,
      ),
    );

    final result = await UserCaseState().authUserCase.callGetMyPlan();
    result.handle(
      onSuccess: (data) {
        emit(
          state.copyWith(
            subscriptionPlanStatus: AuthStatus.success,
            subscriptionPlan: data.data,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            subscriptionPlanStatus: AuthStatus.error,
            errorMessage: message,
          ),
        );
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            subscriptionPlanStatus: AuthStatus.error,
            errorMessage: AppStrings.noInternet,
          ),
        );
      },
    );
  }

  Future<void> getCurrentSubscription() async {
    emit(
      state.copyWith(
        currentSubscriptionStatus: AuthStatus.loading,
        errorMessage: null,
      ),
    );

    final result =
        await UserCaseState().authUserCase.callGetCurrentSubscription();
    result.handle(
      onSuccess: (data) {
        emit(
          state.copyWith(
            currentSubscriptionStatus: AuthStatus.success,
            currentSubscription: data.data,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            currentSubscriptionStatus: AuthStatus.error,
            errorMessage: message,
          ),
        );
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            currentSubscriptionStatus: AuthStatus.error,
            errorMessage: AppStrings.noInternet,
          ),
        );
      },
    );
  }

  Future<void> createSubscriptionPayment({
    required String couponCode,
    bool logoutOnSuccess = true,
  }) async {
    emit(
      state.copyWith(
        subscriptionPaymentStatus: AuthStatus.loading,
        subscriptionPaymentUrl: null,
        errorMessage: null,
      ),
    );

    final result = await UserCaseState().authUserCase
        .callCreateSubscriptionPayment(couponCode: couponCode);
    result.handle(
      onSuccess: (data) {
        final paymentUrl = _extractPaymentUrl(data);
        if (paymentUrl == null) {
          _checkPaymentStatusTester(data, logoutOnSuccess: logoutOnSuccess);
          return;
        }

        emit(
          state.copyWith(
            subscriptionPaymentStatus: AuthStatus.success,
            subscriptionPaymentUrl: paymentUrl,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            subscriptionPaymentStatus: AuthStatus.error,
            errorMessage: message,
          ),
        );
        showMessage(message, value: false);
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            subscriptionPaymentStatus: AuthStatus.error,
            errorMessage: AppStrings.noInternet,
          ),
        );
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }

  String? _extractPaymentUrl(Map<String, dynamic> payload) {
    final candidates = <dynamic>[
      payload['data'],
      payload['paymentUrl'],
      payload['paymentURL'],
      payload['url'],
      payload['redirectUrl'],
      payload['checkoutUrl'],
    ];

    final data = payload['data'];
    if (data is Map<String, dynamic>) {
      candidates.addAll([
        data['paymentUrl'],
        data['paymentURL'],
        data['url'],
        data['redirectUrl'],
        data['checkoutUrl'],
      ]);
    }

    for (final value in candidates) {
      if (value == null) continue;
      final text = value.toString().trim();
      final uri = Uri.tryParse(text);
      if (uri != null && uri.hasScheme && uri.host.isNotEmpty) {
        return text;
      }
    }
    return null;
  }

  Future<void> _checkPaymentStatusTester(
    Map<String, dynamic> payload, {
    required bool logoutOnSuccess,
  }) async {
    final paymentId = _extractPaymentId(payload);
    if (paymentId == null) {
      const message = AppStrings.failedAlhswlOnRabtPayment;
      emit(
        state.copyWith(
          subscriptionPaymentStatus: AuthStatus.error,
          errorMessage: message,
        ),
      );
      showMessage(message, value: false);
      return;
    }

    final result = await UserCaseState().authUserCase
        .callCheckPaymentStatusTester(paymentId: paymentId);
    result.handle(
      onSuccess: (data) {
        final message = result.messageAsString;
        if (message.isNotEmpty) showMessage(message, value: true);
        emit(
          state.copyWith(
            subscriptionPaymentStatus: AuthStatus.success,
            subscriptionPaymentUrl: null,
          ),
        );
        if (logoutOnSuccess) {
          HelperAuth().logoutUser();
          toRemoveAll(LoginScreen());
          return;
        }
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.isFirst,
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            subscriptionPaymentStatus: AuthStatus.error,
            errorMessage: message,
          ),
        );
        showMessage(message, value: false);
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            subscriptionPaymentStatus: AuthStatus.error,
            errorMessage: AppStrings.noInternet,
          ),
        );
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }

  dynamic _extractPaymentId(Map<String, dynamic> payload) {
    final data = payload['data'];
    if (data is Map<String, dynamic>) {
      return data['paymentId'] ?? data['id'];
    }
    return payload['paymentId'] ?? payload['id'];
  }

  void _cacheUserFromFailedLogin(Map<String, dynamic>? data) {
    if (data == null || data['data'] == null) return;
    try {
      final user = UserResponse.fromJson(data);
      if (user.data?.accessToken != null &&
          user.data!.accessToken!.isNotEmpty) {
        HelperAuth().setUser(user);
      }
    } catch (_) {}
  }

  void startOtpTimer() {
    _otpTimer?.cancel();
    emit(state.copyWith(otpRemainingSeconds: 60));
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.otpRemainingSeconds <= 1) {
        timer.cancel();
        if (!isClosed) {
          emit(state.copyWith(otpRemainingSeconds: 0));
        }
        return;
      }

      if (!isClosed) {
        emit(
          state.copyWith(otpRemainingSeconds: state.otpRemainingSeconds - 1),
        );
      }
    });
  }

  updateFcmToken() async {
    await NotificationService().syncTokenWithServer();
  }

  void resetAll() {
    _otpTimer?.cancel();
    emit(const AuthState());
  }

  @override
  Future<void> close() {
    _otpTimer?.cancel();
    return super.close();
  }
}
