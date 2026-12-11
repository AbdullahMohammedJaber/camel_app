import 'package:flutter/material.dart';
import 'package:camel_market/core/data/response/auth/current_subscription_response.dart';
import 'package:camel_market/core/data/response/auth/verification_data_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/features/auth/verification/account_verification_wizard_screen.dart';
import 'package:camel_market/features/customer/profile/profile_menue_item.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';

/// Profile item "ملفات التوثيق".
///
/// Shown only when the user has a subscription
/// (Subscription/GetCurrentSubscription returns `data`). Opens the
/// verification form in edit mode with the files from
/// Auth/GetMyVerificationData; changes are saved via
/// Auth/UpdateVerificationFiles.
class VerificationFilesMenuItem extends StatefulWidget {
  const VerificationFilesMenuItem({super.key});

  @override
  State<VerificationFilesMenuItem> createState() =>
      _VerificationFilesMenuItemState();
}

class _VerificationFilesMenuItemState extends State<VerificationFilesMenuItem> {
  CurrentSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    if (HelperAuth().getLogin()) _loadSubscription();
  }

  Future<void> _loadSubscription() async {
    try {
      final result =
          await UserCaseState().authUserCase.callGetCurrentSubscription();
      if (!mounted) return;
      // `data: null` ("لا يوجد اشتراك") → the item stays hidden.
      setState(() => _subscription = result.isSuccess ? result.data?.data : null);
    } catch (_) {
      // Keep the item hidden on failure.
    }
  }

  Future<void> _openFiles() async {
    showBoatToast();
    try {
      final result =
          await UserCaseState().authUserCase.callGetMyVerificationData();
      closeAllLoading();
      if (!mounted) return;

      if (result.isNoInternet) {
        showMessage(AppStrings.noInternet, value: false);
        return;
      }
      final raw = result.data?['data'];
      if (!result.isSuccess || raw is! Map) {
        showMessage(
          result.messageAsString.isNotEmpty
              ? result.messageAsString
              : AppStrings.noInternet,
          value: false,
        );
        return;
      }

      ToWithFade(
        context,
        AccountVerificationWizardScreen.edit(
          existing: VerificationData.fromJson(Map<String, dynamic>.from(raw)),
          subscription: _subscription,
        ),
      );
    } catch (_) {
      closeAllLoading();
      showMessage(AppStrings.noInternet, value: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      child:
          _subscription == null
              ? const SizedBox(width: double.infinity)
              : ProfileMenuItem(
                icon: AppAssets.lockk,
                title: AppStrings.verificationFiles,
                onTap: _openFiles,
              ),
    );
  }
}
