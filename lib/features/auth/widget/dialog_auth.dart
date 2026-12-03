// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

Future<void> showLogoutDialog({
  required BuildContext context,
  required VoidCallback onConfirm,
  String? title,
  String? message,
  String? warning,
  String? confirmText,
  IconData icon = Icons.logout_rounded,
}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "",
    barrierColor: Colors.black.withOpacity(0.6),
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, __, ___) {
      return Center(
        child: _LogoutDialogContent(
          onConfirm: onConfirm,
          title: title ?? AppStrings.loginLogout,
          message:
              message ?? AppStrings.isYouSureYouWantLoginLogoutFromYourAccount,
          warning: warning ?? AppStrings.youCanLoginLoginAgainAgainInAnyTime,
          confirmText: confirmText ?? AppStrings.loginLogout,
          icon: icon,
        ),
      );
    },
    transitionBuilder: (_, animation, __, child) {
      final scale = Curves.easeOutBack.transform(animation.value);

      return Transform.scale(
        scale: scale,
        child: Opacity(opacity: animation.value, child: child),
      );
    },
  );
}

class _LogoutDialogContent extends StatelessWidget {
  final VoidCallback onConfirm;
  final String title;
  final String message;
  final String warning;
  final String confirmText;
  final IconData icon;

  const _LogoutDialogContent({
    required this.onConfirm,
    required this.title,
    required this.message,
    required this.warning,
    required this.confirmText,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.error.withOpacity(0.4),
                    AppColors.error.withOpacity(0.6),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 34),
            ),

            const SizedBox(height: 18),

            /// Title
            CustomText(
              text: title,
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),

            const SizedBox(height: 14),

            /// Message
            CustomText(
              text: message,
              textAlign: TextAlign.center,
              fontSize: 14,

              color: Colors.black87,
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.error, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomText(
                      text: warning,
                      fontSize: 11.5,
                      color: AppColors.error,

                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: CustomText(
                      text: AppStrings.cancel,
                      color: AppColors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                    ),
                    child: CustomText(
                      text: confirmText,
                      color: AppColors.white,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showLoginRequiredDialog({
  required BuildContext context,
  required VoidCallback onLogin,
}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "",
    barrierColor: Colors.black.withOpacity(0.6),
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, __, ___) {
      return Center(child: _LoginRequiredDialogContent(onLogin: onLogin));
    },
    transitionBuilder: (_, animation, __, child) {
      final scale = Curves.easeOutBack.transform(animation.value);

      return Transform.scale(
        scale: scale,
        child: Opacity(opacity: animation.value, child: child),
      );
    },
  );
}

class _LoginRequiredDialogContent extends StatelessWidget {
  final VoidCallback onLogin;

  const _LoginRequiredDialogContent({required this.onLogin});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.4),
                    AppColors.primary.withOpacity(0.7),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                color: Colors.white,
                size: 34,
              ),
            ),

            const SizedBox(height: 18),

            CustomText(
              text: AppStrings.loginLoginRequired,
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),

            const SizedBox(height: 14),

            CustomText(
              text:
                  AppStrings
                      .hthhFeatureNeedsToLoginLoginAndVerificationBeforeContinue,
              textAlign: TextAlign.center,
              fontSize: 14,
              color: Colors.black87,
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomText(
                      text:
                          AppStrings
                              .youCanBrowseAuctionsAsGuestButBiddingAndLiveLiveRequiresHsabA,
                      fontSize: 11.5,
                      color: AppColors.primary,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: CustomText(
                      text: AppStrings.lahqA,
                      color: AppColors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onLogin();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: CustomText(
                      text: AppStrings.loginLogin,
                      color: AppColors.white,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
