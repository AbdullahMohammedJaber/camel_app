import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/request/auth/signup_request.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camel_market/core/data/response/auth/user_response.dart';
import 'package:camel_market/core/server/account_verification_check.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/features/auth/account_rejected_screen.dart';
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
          if (code == 403) {
            // 403: يجب تأكيد رقم الهاتف أولاً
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

    showMessage(AppStrings.doneLoginLoginBnjah, value: true);
    if (user.role.isCustomerRole) {
      toRemoveAll(RootCustomerScreen());
    } else {
      toRemoveAll(RootSellerScreen());
    }
    updateFcmToken();
  }

  Future<void> updateVerificationFiles({bool logoutOnSuccess = true}) async {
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
        // Files submitted → request is now pending review.
        final stored = HelperAuth().getUser();
        if (stored?.data != null) {
          stored!.data!
            ..verificationStatus = UserVerificationStatus.pending.value
            ..isverify = false;
          HelperAuth().setUser(stored);
        }
        if (!logoutOnSuccess) {
          NavigationService.navigatorKey.currentState?.maybePop();
          return;
        }
        // Opened from the splash / 403 handler: no "under review" screen,
        // the user goes back into the app.
        if (stored?.data?.role.isCustomerRole ?? true) {
          toRemoveAll(RootCustomerScreen());
        } else {
          toRemoveAll(RootSellerScreen());
        }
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

  Future<void> signupFunction({
    required String phone,
    required String password,
    required String name,
    required int countryId,
  }) async {
    final request = SignupRequestModel(
      fullName: name,
      phoneNumber: phone,
      password: password,
      roleName: state.selectedSignupAccountType.roleName,
      countryId: countryId,
    );

    emit(
      state.copyWith(registerStatus: AuthStatus.loading, errorMessage: null),
    );

    final result = await UserCaseState().authUserCase.callsignup(
      data: request.toJson(),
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
          // The success text comes in the response's "data" key
          // (message is null); fall back to "message" if data is empty.
          final dataText = data['data']?.toString().trim() ?? '';
          final message =
              dataText.isNotEmpty ? dataText : result.messageAsString;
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
    dynamic subscriptionId,
  }) async {
    emit(
      state.copyWith(
        subscriptionPaymentStatus: AuthStatus.loading,
        subscriptionPaymentUrl: null,
        errorMessage: null,
      ),
    );

    final result = await UserCaseState().authUserCase
        .callCreateSubscriptionPayment(
          couponCode: couponCode,
          subscriptionId: subscriptionId,
        );
    result.handle(
      onSuccess: (data) {
        final paymentUrl = _extractPaymentUrl(data);
        if (paymentUrl == null) {
          _onVerifiedWithoutPayment(
            result.messageAsString,
            logoutOnSuccess: logoutOnSuccess,
          );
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

  /// Payments/CreateSubscriptionPayment succeeded without a payment url:
  /// nothing is left to pay (the fee was covered by the wallet points, if
  /// any). No webview is opened. The verification state is read again from
  /// Auth/GetMyVerificationData (and saved to the stored user) instead of
  /// being assumed, so the message matches what the server says.
  Future<void> _onVerifiedWithoutPayment(
    String serverMessage, {
    required bool logoutOnSuccess,
  }) async {
    // Signup flow: the user is logged out right after, nothing to sync.
    final verification =
        logoutOnSuccess
            ? null
            : await AccountVerificationCheck.refreshStoredVerification();
    if (isClosed) return;

    emit(
      state.copyWith(
        subscriptionPaymentStatus: AuthStatus.success,
        subscriptionPaymentUrl: null,
      ),
    );

    final String message;
    if (verification?.isActive ?? false) {
      message =
          serverMessage.isNotEmpty
              ? serverMessage
              : AppStrings.accountVerifiedSuccessfully;
    } else if (verification != null) {
      // Paid, but the server still has the request under review.
      message = AppStrings.verificationSubmitted;
    } else {
      // State could not be read: the next protected action checks it again.
      message =
          serverMessage.isNotEmpty
              ? serverMessage
              : AppStrings.verificationSubmitted;
    }
    showMessage(message, value: true);

    if (logoutOnSuccess) {
      HelperAuth().logoutUser();
      toRemoveAll(LoginScreen());
      return;
    }
    NavigationService.navigatorKey.currentState?.popUntil(
      (route) => route.isFirst,
    );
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
