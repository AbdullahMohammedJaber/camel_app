import 'package:flutter/material.dart';
import 'package:camel_market/core/server/account_verification_check.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/features/auth/widget/dialog_auth.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';

/// Guests can browse everything; only actions (posting, messaging, bidding,
/// reporting, notifications) need an account. Returns true when logged in,
/// otherwise shows the login prompt and returns false.
bool requireLogin(BuildContext context) {
  if (HelperAuth().getLogin()) return true;
  showLoginRequiredDialog(
    context: context,
    onLogin: () => toRemoveAll(const LoginScreen()),
  );
  return false;
}

/// Actions that need a verified account (bidding, live comments, starting a
/// live stream, adding an auction).
///
/// - Guest → login prompt, returns false.
/// - Account already verified (stored state) → true immediately, no request,
///   so frequent actions like bidding stay fast. If the server later says the
///   account is not verified (403), DioClient opens the status screen.
/// - Otherwise → the full check (GetMyVerificationData /
///   GetCurrentSubscription): opens the wizard, the payment or the status
///   screen as needed and returns false.
Future<bool> requireVerifiedAccount(BuildContext context) async {
  if (!requireLogin(context)) return false;

  final user = HelperAuth().getUser()?.data;
  if (user != null && user.isVerificationActive) return true;

  showBoatToast();
  final verified = await AccountVerificationCheck.ensureVerified();
  // ensureVerified closes the loading itself when it returns false.
  if (verified) closeAllLoading();
  return verified;
}
