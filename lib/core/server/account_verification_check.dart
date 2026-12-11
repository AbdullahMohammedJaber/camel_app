import 'package:camel_market/core/data/response/auth/current_subscription_response.dart';
import 'package:camel_market/core/data/response/auth/subscription_plan_response.dart';
import 'package:camel_market/core/data/response/auth/user_response.dart';
import 'package:camel_market/core/data/response/auth/verification_data_response.dart';
import 'package:camel_market/core/server/account_not_verified_handler.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/features/auth/subscription_payment_confirm_screen.dart';
import 'package:camel_market/features/auth/verification/account_verification_wizard_screen.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/auth/verification/verification_cubit.dart';
import 'package:camel_market/util/NavigatorObserver/Navigator_observe.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';

/// Checks the account state via Auth/GetMyVerificationData before a
/// protected action (e.g. adding an auction).
class AccountVerificationCheck {
  AccountVerificationCheck._();

  /// Returns true when the account is verified (active).
  ///
  /// Otherwise it closes the loading and:
  /// - rejected / needs modification → opens the matching screen.
  /// - GetCurrentSubscription `data: null` (documents not submitted)
  ///   → opens the verification wizard.
  /// - previous request waiting for payment (status 1)
  ///   → opens the payment directly (no wizard).
  /// - otherwise (submitted / paid) → "under review" screen.
  /// - request failed → shows an error.
  /// The caller is expected to have shown the loading (showBoatToast) already.
  static Future<bool> ensureVerified() async {
    try {
      final result =
          await UserCaseState().authUserCase.callGetMyVerificationData();

      if (result.isNoInternet) {
        closeAllLoading();
        showMessage(AppStrings.noInternet, value: false);
        return false;
      }
      if (!result.isSuccess || result.data == null) {
        closeAllLoading();
        showMessage(
          result.messageAsString.isNotEmpty
              ? result.messageAsString
              : AppStrings.noInternet,
          value: false,
        );
        return false;
      }

      final raw = result.data!['data'];
      final verification = VerificationData.fromJson(
        raw is Map ? Map<String, dynamic>.from(raw) : const {},
      );

      _syncStoredUser(verification);

      if (verification.isActive) return true;

      // Rejected / needs modification → their own screens (unchanged).
      final state = verification.verificationState;
      if (state == UserVerificationStatus.rejected ||
          state == UserVerificationStatus.needModification) {
        closeAllLoading();
        await AccountNotVerifiedHandler.open(user: verification.toUserData());
        return false;
      }

      // Did the user submit the documents? (still inside the loading)
      // GetCurrentSubscription → `data: null` ("لا يوجد اشتراك") = nothing
      // submitted yet.
      final subscriptionResult =
          await UserCaseState().authUserCase.callGetCurrentSubscription();
      closeAllLoading();

      // A network problem must not be read as "no subscription".
      if (subscriptionResult.isNoInternet) {
        showMessage(AppStrings.noInternet, value: false);
        return false;
      }
      final current =
          subscriptionResult.isSuccess ? subscriptionResult.data?.data : null;

      // No subscription → documents not submitted → the wizard
      // (plan → identity → business → pay), prefilled with any saved data.
      if (current == null) {
        await _openUploadForm(verification);
        return false;
      }

      // Previous request waiting for payment → straight to the payment.
      final subscriptionId = current.subscriptionId;
      if (subscriptionId != null &&
          subscriptionId != 0 &&
          current.status == _subscriptionPendingPayment) {
        await _openPayment(current);
        return false;
      }

      // Documents submitted (and paid) → under review.
      await AccountNotVerifiedHandler.open(
        user:
            verification.toUserData()
              ..verificationStatus = UserVerificationStatus.pending.value,
      );
      return false;
    } catch (_) {
      closeAllLoading();
      showMessage(AppStrings.noInternet, value: false);
      return false;
    }
  }

  /// Subscription status waiting for payment (CurrentSubscription.statusText).
  static const int _subscriptionPendingPayment = 1; // قيد الانتظار

  /// Payment confirmation (optional coupon) →
  /// Payments/CreateSubscriptionPayment { subscriptionId, coupon_Code? } →
  /// payment url.
  static Future<void> _openPayment(CurrentSubscription current) async {
    final context = NavigationService.navigatorKey.currentContext;
    if (context == null) return;
    showMessage(AppStrings.completePreviousVerificationPayment, value: true);
    await ToWithFade(
      context,
      SubscriptionPaymentConfirmScreen(
        plan: SubscriptionPlan.fromCurrentSubscription(current),
        subscriptionId: current.subscriptionId,
        logoutOnSuccess: false,
        onPaymentSuccess: () {
          VerificationCubit.markVerificationPending();
          showMessage(AppStrings.verificationSubmitted, value: true);
        },
      ),
    );
  }

  static Future<void> _openUploadForm(VerificationData existing) async {
    final context = NavigationService.navigatorKey.currentContext;
    if (context == null) return;
    // Plan → identity images → (business documents) → payment.
    // Any data already completed on the server is prefilled.
    await ToWithFade(
      context,
      AccountVerificationWizardScreen(existing: existing),
    );
  }

  /// Reads Auth/GetMyVerificationData and syncs the stored user with it,
  /// without opening any screen. Returns null when the request fails.
  static Future<VerificationData?> refreshStoredVerification() async {
    try {
      final result =
          await UserCaseState().authUserCase.callGetMyVerificationData();
      if (!result.isSuccess || result.data == null) return null;

      final raw = result.data!['data'];
      final verification = VerificationData.fromJson(
        raw is Map ? Map<String, dynamic>.from(raw) : const {},
      );
      _syncStoredUser(verification);
      return verification;
    } catch (_) {
      return null;
    }
  }

  /// Keep the stored user in sync with the latest verification state.
  static void _syncStoredUser(VerificationData verification) {
    final stored = HelperAuth().getUser();
    final data = stored?.data;
    if (stored == null || data == null) return;

    data
      ..verificationStatus = verification.status ?? data.verificationStatus
      ..isverify = verification.isActive
      ..canEditVerification = verification.canEdit ?? data.canEditVerification
      ..verificationRejectionReason = verification.rejectReason;
    HelperAuth().setUser(stored);
  }
}
