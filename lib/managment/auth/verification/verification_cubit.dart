import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/auth/current_subscription_response.dart';
import 'package:camel_market/core/data/response/auth/subscription_plan_response.dart';
import 'package:camel_market/core/data/response/auth/user_response.dart';
import 'package:camel_market/core/data/response/auth/verification_data_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/auth/verification/verification_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:image_picker/image_picker.dart';

/// Account verification wizard:
/// 1) choose a plan (Subscription/GetMyPlan)
/// 2) identity images
/// 3) company documents (store / stable owners only)
/// → Auth/SubmitVerification returns a payment url.
class VerificationCubit extends Cubit<VerificationState> {
  /// [existing] = Auth/GetMyVerificationData result: any data already
  /// completed (company name, uploaded files) is prefilled.
  ///
  /// [subscription] (edit mode) = Subscription/GetCurrentSubscription result,
  /// its plan is sent as PlanId to Auth/UpdateVerificationFiles.
  VerificationCubit({
    VerificationData? existing,
    CurrentSubscription? subscription,
    bool editMode = false,
  }) : _subscription = subscription,
       super(
         VerificationState(
           isBusiness: _isBusinessRole(),
           isEditMode: editMode,
           // The server decides whether the files can be changed.
           isReadOnly: editMode && existing?.canEdit != true,
           companyName: existing?.companyName ?? '',
           initialCompanyName: existing?.companyName ?? '',
           remoteFiles: _remoteFilesOf(existing),
         ),
       ) {
    if (editMode) {
      _resolveEditPlanId();
    } else {
      loadPlans();
    }
  }

  final CurrentSubscription? _subscription;

  /// PlanId sent with Auth/UpdateVerificationFiles.
  dynamic _editPlanId;

  /// Edit mode: PlanId = the current subscription's plan. When the API does
  /// not return it, match the plan by name from Subscription/GetMyPlan.
  Future<void> _resolveEditPlanId() async {
    _editPlanId = _subscription?.planId;
    if (_editPlanId != null) return;

    final result = await UserCaseState().authUserCase.callGetMyPlans();
    if (isClosed || !result.isSuccess) return;
    final plans = result.data ?? const <SubscriptionPlan>[];
    final name = _subscription?.planName?.trim();
    final match =
        plans.where((p) => name != null && p.title.trim() == name).firstOrNull ??
        (plans.length == 1 ? plans.first : null);
    _editPlanId = match?.id;
  }

  static Map<VerificationFileType, String> _remoteFilesOf(
    VerificationData? data,
  ) {
    if (data == null) return const {};
    final paths = <VerificationFileType, String?>{
      VerificationFileType.frontIdentity: data.frontIdentityImage,
      VerificationFileType.backIdentity: data.backIdentityImage,
      VerificationFileType.selfieWithIdentity: data.selfieWithIdentityImage,
      VerificationFileType.commercialLicense: data.commercialLicense,
      VerificationFileType.articlesOfAssociation: data.articlesOfAssociation,
      VerificationFileType.beneficialOwners: data.beneficialOwnersDocument,
    };
    return {
      for (final entry in paths.entries)
        if (VerificationData.fileUrl(entry.value) != null)
          entry.key: VerificationData.fileUrl(entry.value)!,
    };
  }

  final ImagePicker _imagePicker = ImagePicker();

  /// Customers / guests upload identity images only. Store owners and stable
  /// owners also upload the company documents.
  static bool _isBusinessRole() {
    final role = HelperAuth().getUser()?.data?.role;
    return role.isStoreOwnerRole || role.isStableOwnerRole;
  }

  // ───────────────────────── Plans ─────────────────────────

  Future<void> loadPlans() async {
    emit(
      state.copyWith(plansStatus: VerificationLoad.loading, clearError: true),
    );
    final result = await UserCaseState().authUserCase.callGetMyPlans();
    if (isClosed) return;

    if (result.isSuccess) {
      final plans = result.data ?? const <SubscriptionPlan>[];
      emit(
        state.copyWith(
          plansStatus: VerificationLoad.success,
          plans: plans,
          // Preselect when there is only one plan.
          selectedPlan: plans.length == 1 ? plans.first : null,
        ),
      );
    } else {
      emit(
        state.copyWith(
          plansStatus: VerificationLoad.error,
          errorMessage:
              result.isNoInternet || result.messageAsString.isEmpty
                  ? AppStrings.noInternet
                  : result.messageAsString,
        ),
      );
    }
  }

  void selectPlan(SubscriptionPlan plan) {
    emit(state.copyWith(selectedPlan: plan, clearError: true));
  }

  // ───────────────────────── Files ─────────────────────────

  Future<void> pickImage(VerificationFileType type, ImageSource source) async {
    if (state.isReadOnly) return;
    final picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 80,
    );
    if (picked == null) return;
    _setFile(type, File(picked.path));
  }

  /// Documents can be a PDF or an image.
  Future<void> pickDocument(VerificationFileType type) async {
    if (state.isReadOnly) return;
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    final path = result?.files.single.path;
    if (path == null) return;
    _setFile(type, File(path));
  }

  /// Removes a locally picked file (the uploaded one, if any, shows again).
  void removeFile(VerificationFileType type) {
    final files = Map<VerificationFileType, File>.from(state.files)
      ..remove(type);
    emit(state.copyWith(files: files));
  }

  void _setFile(VerificationFileType type, File file) {
    if (isClosed) return;
    final files = Map<VerificationFileType, File>.from(state.files)
      ..[type] = file;
    emit(state.copyWith(files: files, clearError: true));
  }

  void setCompanyName(String value) {
    if (state.isReadOnly) return;
    emit(state.copyWith(companyName: value));
  }

  // ───────────────────────── Steps ─────────────────────────

  /// Validates the current step. Returns an error message or null.
  String? validateCurrentStep() {
    switch (state.step) {
      case VerificationStep.plan:
        return state.selectedPlan == null ? AppStrings.selectPlanFirst : null;
      case VerificationStep.identity:
        return state.hasIdentityFiles
            ? null
            : AppStrings.alrjaIrfaqImagesIdAlmtlwbh;
      case VerificationStep.business:
        return state.hasBusinessData ? null : AppStrings.completeBusinessData;
    }
  }

  /// Moves to the next step, or submits on the last one.
  /// Returns an error message when the current step is not complete.
  Future<String?> next() async {
    // View only: just move between the steps, nothing is validated or saved
    // (the screen closes itself on the last step).
    if (state.isReadOnly) {
      if (!state.isLastStep) {
        emit(state.copyWith(currentStep: state.currentStep + 1, direction: 1));
      }
      return null;
    }

    final error = validateCurrentStep();
    if (error != null) return error;

    if (state.isLastStep) {
      if (state.isEditMode) {
        if (!state.hasChanges) return AppStrings.noChangesToSave;
        await updateFiles();
        return null;
      }
      await submit();
      return null;
    }
    emit(state.copyWith(currentStep: state.currentStep + 1, direction: 1));
    return null;
  }

  /// Returns false when already on the first step.
  bool back() {
    if (state.currentStep == 0 || state.isSubmitting) return false;
    emit(state.copyWith(currentStep: state.currentStep - 1, direction: -1));
    return true;
  }

  // ───────────────────────── Submit ─────────────────────────

  /// Edit mode → Auth/UpdateVerificationFiles (multipart):
  /// PlanId, CompanyName + only the replaced files.
  Future<void> updateFiles() async {
    emit(
      state.copyWith(submitStatus: VerificationLoad.loading, clearError: true),
    );

    final fields = <String, dynamic>{
      if (_editPlanId != null) 'PlanId': _editPlanId,
      if (state.isBusiness && state.companyName.trim().isNotEmpty)
        'CompanyName': state.companyName.trim(),
    };
    final files = <String, File>{
      for (final entry in state.files.entries)
        if (state.isBusiness || entry.key.isIdentity)
          entry.key.apiKey: entry.value,
    };

    final result = await UserCaseState().authUserCase
        .callUpdateVerificationFiles(files: files, fields: fields);
    if (isClosed) return;

    if (result.isSuccess) {
      emit(state.copyWith(submitStatus: VerificationLoad.success));
    } else {
      emit(
        state.copyWith(
          submitStatus: VerificationLoad.error,
          errorMessage:
              result.isNoInternet || result.messageAsString.isEmpty
                  ? AppStrings.noInternet
                  : result.messageAsString,
        ),
      );
    }
  }

  Future<void> submit() async {
    final plan = state.selectedPlan;
    if (plan == null) return;

    emit(
      state.copyWith(
        submitStatus: VerificationLoad.loading,
        clearSubscriptionId: true,
        clearError: true,
      ),
    );

    final fields = <String, dynamic>{
      'PlanId': plan.id,
      if (state.isBusiness) 'CompanyName': state.companyName.trim(),
    };
    final files = <String, File>{
      for (final entry in state.files.entries)
        if (state.isBusiness || entry.key.isIdentity)
          entry.key.apiKey: entry.value,
    };

    final result = await UserCaseState().authUserCase.callSubmitVerification(
      fields: fields,
      files: files,
    );
    if (isClosed) return;

    if (result.isSuccess) {
      markVerificationPending();
      emit(
        state.copyWith(
          submitStatus: VerificationLoad.success,
          subscriptionId: _extractSubscriptionId(result.data!),
        ),
      );
      return;
    }

    // 409: "يوجد طلب توثيق سابق. استخدم مسار تعديل الطلب أو استكمال الدفع"
    // → resume the payment of the existing request.
    if (_isExistingRequest(result.statusCode, result.data)) {
      if (await _resumeExistingSubscription()) return;
      if (isClosed) return;
    }

    emit(
      state.copyWith(
        submitStatus: VerificationLoad.error,
        errorMessage:
            result.isNoInternet || result.messageAsString.isEmpty
                ? AppStrings.noInternet
                : result.messageAsString,
      ),
    );
  }

  static bool _isExistingRequest(int? statusCode, dynamic data) {
    if (statusCode == 409) return true;
    return data is Map && data['statusCode'] == 409;
  }

  /// Subscription/GetCurrentSubscription → subscriptionId of the pending
  /// request, used to continue the payment. Returns false when unavailable.
  Future<bool> _resumeExistingSubscription() async {
    final result =
        await UserCaseState().authUserCase.callGetCurrentSubscription();
    if (isClosed) return true;

    final current = result.isSuccess ? result.data?.data : null;
    final subscriptionId = current?.subscriptionId;
    if (current == null || subscriptionId == null || subscriptionId == 0) {
      return false;
    }

    // Show the existing subscription's plan / amount on the payment screen.
    final plan = SubscriptionPlan.fromCurrentSubscription(
      current,
      fallback: state.selectedPlan,
    );

    markVerificationPending();
    emit(
      state.copyWith(
        submitStatus: VerificationLoad.success,
        subscriptionId: subscriptionId,
        paymentPlan: plan,
      ),
    );
    return true;
  }

  /// Files were submitted → the request is now pending review.
  static void markVerificationPending() {
    final stored = HelperAuth().getUser();
    final data = stored?.data;
    if (stored == null || data == null) return;
    data
      ..verificationStatus = UserVerificationStatus.pending.value
      ..isverify = false;
    HelperAuth().setUser(stored);
  }

  /// SubmitVerification → `{ "data": 21 }`: the reference used as
  /// `subscriptionId` in Payments/CreateSubscriptionPayment.
  dynamic _extractSubscriptionId(Map<String, dynamic> payload) {
    final data = payload['data'];
    if (data is Map) {
      return data['subscriptionId'] ?? data['id'];
    }
    if (data is num) return data;
    if (data is String) return int.tryParse(data) ?? data;
    return null;
  }
}
