import 'package:flutter/material.dart';
import 'package:camel_market/core/data/response/auth/user_response.dart';
import 'package:camel_market/core/server/account_verification_check.dart';
import 'package:camel_market/features/auth/account_rejected_screen.dart';
import 'package:camel_market/features/auth/account_update_verification_files_screen.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/NavigatorObserver/Navigator_observe.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';

/// ACCOUNT_NOT_VERIFIED (HTTP 403): the account is not verified or its
/// verification request is still under review.
///
/// - Rejected / needs modification → the matching screen.
/// - Under review → a message only (no "account under review" screen).
/// - Not verified yet → the verification check (wizard or payment).
class AccountNotVerifiedHandler {
  AccountNotVerifiedHandler._();

  static bool _isOpen = false;
  static bool _isChecking = false;
  static DateTime? _lastPendingMessage;

  /// Pass [user] to use fresh verification data
  /// (e.g. from Auth/GetMyVerificationData); otherwise the stored user is used.
  static Future<void> open({Data? user}) async {
    if (_isOpen) return;
    if (NavigationService.navigatorKey.currentContext == null) return;

    final target = user ?? HelperAuth().getUser()?.data;
    final screen = _screenFor(target);

    if (screen == null) {
      if (target?.isVerificationPending ?? false) {
        _showPendingMessage();
        return;
      }
      if (_isChecking) return;
      _isChecking = true;
      try {
        await AccountVerificationCheck.ensureVerified();
      } finally {
        _isChecking = false;
      }
      return;
    }

    _isOpen = true;
    try {
      await ToWithFade(NavigationService.navigatorKey.currentContext!, screen);
    } finally {
      _isOpen = false;
    }
  }

  static Widget? _screenFor(Data? user) {
    if (user != null && user.isVerificationRejected) {
      return AccountRejectedScreen(reason: user.verificationRejectionReason);
    }
    if (user != null && user.isVerificationNeedModification) {
      return AccountUpdateVerificationFilesScreen(
        rejectionReason: user.verificationRejectionReason,
      );
    }
    return null;
  }

  /// Several requests can fail with 403 at once: show the message only once.
  static void _showPendingMessage() {
    final now = DateTime.now();
    final last = _lastPendingMessage;
    if (last != null && now.difference(last) < const Duration(seconds: 3)) {
      return;
    }
    _lastPendingMessage = now;
    showMessage(AppStrings.verificationUnderReview, value: false);
  }
}
