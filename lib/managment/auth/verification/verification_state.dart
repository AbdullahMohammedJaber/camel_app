import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:camel_market/core/data/response/auth/subscription_plan_response.dart';

enum VerificationStep { plan, identity, business }

enum VerificationFileType {
  frontIdentity('FrontIdentityImage'),
  backIdentity('BackIdentityImage'),
  selfieWithIdentity('SelfieWithIdentityImage'),
  commercialLicense('CommercialLicense'),
  articlesOfAssociation('ArticlesOfAssociation'),
  beneficialOwners('BeneficialOwnersDocument');

  /// Multipart field name expected by Auth/SubmitVerification.
  final String apiKey;
  const VerificationFileType(this.apiKey);

  bool get isIdentity =>
      this == frontIdentity ||
      this == backIdentity ||
      this == selfieWithIdentity;
}

enum VerificationLoad { initial, loading, success, error }

class VerificationState extends Equatable {
  /// Store / stable owners (business) must also upload company documents.
  final bool isBusiness;

  /// Edit mode (from the profile): view the submitted files and replace them
  /// via Auth/UpdateVerificationFiles. No plan step and no payment.
  final bool isEditMode;

  /// Edit mode with `canEdit != true` (Auth/GetMyVerificationData): the
  /// files are shown but cannot be replaced or saved.
  final bool isReadOnly;

  /// Company name loaded from the server (to detect changes in edit mode).
  final String initialCompanyName;
  final int currentStep;

  /// +1 when moving forward, -1 when going back (drives the slide direction).
  final int direction;

  final VerificationLoad plansStatus;
  final List<SubscriptionPlan> plans;
  final SubscriptionPlan? selectedPlan;

  /// Files picked on the device (sent with the request).
  final Map<VerificationFileType, File> files;

  /// Files already uploaded on the server (full urls) — shown as previews and
  /// accepted as complete unless the user replaces them.
  final Map<VerificationFileType, String> remoteFiles;
  final String companyName;

  final VerificationLoad submitStatus;

  /// `data` of Auth/SubmitVerification → subscriptionId for the payment.
  final dynamic subscriptionId;

  /// Plan shown on the payment screen when resuming an existing request
  /// (from GetCurrentSubscription). Falls back to [selectedPlan].
  final SubscriptionPlan? paymentPlan;
  final String? errorMessage;

  const VerificationState({
    required this.isBusiness,
    this.isEditMode = false,
    this.isReadOnly = false,
    this.initialCompanyName = '',
    this.currentStep = 0,
    this.direction = 1,
    this.plansStatus = VerificationLoad.initial,
    this.plans = const [],
    this.selectedPlan,
    this.files = const {},
    this.remoteFiles = const {},
    this.companyName = '',
    this.submitStatus = VerificationLoad.initial,
    this.subscriptionId,
    this.paymentPlan,
    this.errorMessage,
  });

  List<VerificationStep> get steps => [
    if (!isEditMode) VerificationStep.plan,
    VerificationStep.identity,
    if (isBusiness) VerificationStep.business,
  ];

  /// Edit mode: something to save (a replaced file or a new company name).
  bool get hasChanges =>
      files.isNotEmpty ||
      (isBusiness && companyName.trim() != initialCompanyName.trim());

  VerificationStep get step => steps[currentStep];
  bool get isLastStep => currentStep == steps.length - 1;
  bool get isSubmitting => submitStatus == VerificationLoad.loading;

  /// Picked locally or already uploaded.
  bool hasFile(VerificationFileType type) =>
      files.containsKey(type) || remoteFiles.containsKey(type);

  bool get hasIdentityFiles =>
      hasFile(VerificationFileType.frontIdentity) &&
      hasFile(VerificationFileType.backIdentity) &&
      hasFile(VerificationFileType.selfieWithIdentity);

  bool get hasBusinessData =>
      companyName.trim().isNotEmpty &&
      hasFile(VerificationFileType.commercialLicense) &&
      hasFile(VerificationFileType.articlesOfAssociation) &&
      hasFile(VerificationFileType.beneficialOwners);

  VerificationState copyWith({
    int? currentStep,
    int? direction,
    VerificationLoad? plansStatus,
    List<SubscriptionPlan>? plans,
    SubscriptionPlan? selectedPlan,
    Map<VerificationFileType, File>? files,
    Map<VerificationFileType, String>? remoteFiles,
    String? companyName,
    VerificationLoad? submitStatus,
    dynamic subscriptionId,
    bool clearSubscriptionId = false,
    SubscriptionPlan? paymentPlan,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VerificationState(
      isBusiness: isBusiness,
      isEditMode: isEditMode,
      isReadOnly: isReadOnly,
      initialCompanyName: initialCompanyName,
      currentStep: currentStep ?? this.currentStep,
      direction: direction ?? this.direction,
      plansStatus: plansStatus ?? this.plansStatus,
      plans: plans ?? this.plans,
      selectedPlan: selectedPlan ?? this.selectedPlan,
      files: files ?? this.files,
      remoteFiles: remoteFiles ?? this.remoteFiles,
      companyName: companyName ?? this.companyName,
      submitStatus: submitStatus ?? this.submitStatus,
      subscriptionId:
          clearSubscriptionId ? null : subscriptionId ?? this.subscriptionId,
      paymentPlan: paymentPlan ?? this.paymentPlan,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isBusiness,
    isEditMode,
    isReadOnly,
    initialCompanyName,
    currentStep,
    direction,
    plansStatus,
    plans,
    selectedPlan,
    files,
    remoteFiles,
    companyName,
    submitStatus,
    subscriptionId,
    paymentPlan,
    errorMessage,
  ];
}
