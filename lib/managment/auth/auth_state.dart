import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:camel_market/core/data/response/auth/current_subscription_response.dart';
import 'package:camel_market/core/data/response/auth/subscription_plan_response.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/constants/app_strings.dart';

enum AuthStatus { initial, loading, success, error }

enum SignupIdentityImageType { front, back, personalWithIdentity }

enum SignupImageSource { camera, gallery }

enum SignupAccountType {
  customer(AppStrings.amyl, UserRole.Customer, 'Customer'),
  storeOwner(AppStrings.ownerMtjr, UserRole.StoreOwner, 'StoreOwner'),
  stableOwner(AppStrings.ownerIstbl, UserRole.StableOwner, 'StableOwner');

  final String title;
  final UserRole role;
  final String roleName;

  const SignupAccountType(this.title, this.role, this.roleName);

  /// Customers sign up without identity images.
  bool get requiresIdentityImages => this != SignupAccountType.customer;
}

class AuthState extends Equatable {
  final AuthStatus loginStatus;
  final AuthStatus registerStatus;
  final AuthStatus forgotPasswordStatus;
  final AuthStatus resetPasswordStatus;
  final AuthStatus verifyCodeStatus;
  final AuthStatus subscriptionPlanStatus;
  final AuthStatus currentSubscriptionStatus;
  final AuthStatus subscriptionPaymentStatus;
  final AuthStatus updateVerificationFilesStatus;
  final String? errorMessage;
  final String? token;
  final String? subscriptionPaymentUrl;
  final SubscriptionPlan? subscriptionPlan;
  final CurrentSubscription? currentSubscription;
  final UserRole? userRole;
  final SignupAccountType selectedSignupAccountType;
  final File? frontIdentityImage;
  final File? backIdentityImage;
  final File? personalIdentityImage;
  final SignupImageSource? selectedSignupImageSource;
  final String? registeredPhone;
  final int otpRemainingSeconds;

  const AuthState({
    this.loginStatus = AuthStatus.initial,
    this.registerStatus = AuthStatus.initial,
    this.forgotPasswordStatus = AuthStatus.initial,
    this.resetPasswordStatus = AuthStatus.initial,
    this.verifyCodeStatus = AuthStatus.initial,
    this.subscriptionPlanStatus = AuthStatus.initial,
    this.currentSubscriptionStatus = AuthStatus.initial,
    this.subscriptionPaymentStatus = AuthStatus.initial,
    this.updateVerificationFilesStatus = AuthStatus.initial,
    this.errorMessage,
    this.token,
    this.subscriptionPaymentUrl,
    this.subscriptionPlan,
    this.currentSubscription,
    this.userRole,
    this.selectedSignupAccountType = SignupAccountType.customer,
    this.frontIdentityImage,
    this.backIdentityImage,
    this.personalIdentityImage,
    this.selectedSignupImageSource,
    this.registeredPhone,
    this.otpRemainingSeconds = 60,
  });

  bool get canResendOtp => otpRemainingSeconds == 0;

  bool get hasRequiredSignupImages =>
      frontIdentityImage != null &&
      backIdentityImage != null &&
      personalIdentityImage != null;

  AuthState copyWith({
    AuthStatus? loginStatus,
    AuthStatus? registerStatus,
    AuthStatus? forgotPasswordStatus,
    AuthStatus? resetPasswordStatus,
    AuthStatus? verifyCodeStatus,
    AuthStatus? subscriptionPlanStatus,
    AuthStatus? currentSubscriptionStatus,
    AuthStatus? subscriptionPaymentStatus,
    AuthStatus? updateVerificationFilesStatus,
    String? errorMessage,
    String? token,
    String? subscriptionPaymentUrl,
    SubscriptionPlan? subscriptionPlan,
    CurrentSubscription? currentSubscription,
    UserRole? userRole,
    SignupAccountType? selectedSignupAccountType,
    File? frontIdentityImage,
    File? backIdentityImage,
    File? personalIdentityImage,
    SignupImageSource? selectedSignupImageSource,
    String? registeredPhone,
    int? otpRemainingSeconds,
    bool clearFrontIdentityImage = false,
    bool clearBackIdentityImage = false,
    bool clearPersonalIdentityImage = false,
  }) {
    return AuthState(
      loginStatus: loginStatus ?? this.loginStatus,
      registerStatus: registerStatus ?? this.registerStatus,
      forgotPasswordStatus: forgotPasswordStatus ?? this.forgotPasswordStatus,
      resetPasswordStatus: resetPasswordStatus ?? this.resetPasswordStatus,
      verifyCodeStatus: verifyCodeStatus ?? this.verifyCodeStatus,
      subscriptionPlanStatus:
          subscriptionPlanStatus ?? this.subscriptionPlanStatus,
      currentSubscriptionStatus:
          currentSubscriptionStatus ?? this.currentSubscriptionStatus,
      subscriptionPaymentStatus:
          subscriptionPaymentStatus ?? this.subscriptionPaymentStatus,
      updateVerificationFilesStatus:
          updateVerificationFilesStatus ?? this.updateVerificationFilesStatus,
      errorMessage: errorMessage,
      token: token ?? this.token,
      subscriptionPaymentUrl: subscriptionPaymentUrl,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      currentSubscription: currentSubscription ?? this.currentSubscription,
      userRole: userRole ?? this.userRole,
      selectedSignupAccountType:
          selectedSignupAccountType ?? this.selectedSignupAccountType,
      frontIdentityImage:
          clearFrontIdentityImage
              ? null
              : (frontIdentityImage ?? this.frontIdentityImage),
      backIdentityImage:
          clearBackIdentityImage
              ? null
              : (backIdentityImage ?? this.backIdentityImage),
      personalIdentityImage:
          clearPersonalIdentityImage
              ? null
              : (personalIdentityImage ?? this.personalIdentityImage),
      selectedSignupImageSource:
          selectedSignupImageSource ?? this.selectedSignupImageSource,
      registeredPhone: registeredPhone ?? this.registeredPhone,
      otpRemainingSeconds: otpRemainingSeconds ?? this.otpRemainingSeconds,
    );
  }

  @override
  List<Object?> get props => [
    loginStatus,
    registerStatus,
    forgotPasswordStatus,
    resetPasswordStatus,
    verifyCodeStatus,
    subscriptionPlanStatus,
    currentSubscriptionStatus,
    subscriptionPaymentStatus,
    updateVerificationFilesStatus,
    errorMessage,
    token,
    subscriptionPaymentUrl,
    subscriptionPlan,
    currentSubscription,
    userRole,
    selectedSignupAccountType,
    frontIdentityImage,
    backIdentityImage,
    personalIdentityImage,
    selectedSignupImageSource,
    registeredPhone,
    otpRemainingSeconds,
  ];
}
