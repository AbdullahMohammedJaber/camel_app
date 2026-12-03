import 'package:flutter/material.dart';
import 'package:camel_market/features/auth/account_verification_subscription_screen.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/managment/auth/auth_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class AccountVerifiedSuccessScreen extends StatelessWidget {
  final SignupAccountType accountType;

  const AccountVerifiedSuccessScreen({super.key, required this.accountType});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          toRemoveAll(LoginScreen());
        }
      },
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 0),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 22),
                arrowLift(context, AppStrings.verifyAccount),
                const Spacer(flex: 2),
                Center(
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF7F7F7),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: AppColors.primary,
                          size: 34,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                const CustomText(
                  text: AppStrings.doneAlthqqBnjah,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18),
                  child: CustomText(
                    text:
                        AppStrings
                            .doneVerifiedFromNumberPhoneYouCanBrowsePlatformBenefitFromServicesMustVerify,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 34),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _OutlineButton(
                    title: AppStrings.verifyAccount,
                    onTap: () {
                      ToRemove(
                        context,
                        AccountVerificationSubscriptionScreen(
                          accountType: accountType,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _FilledButton(
                    title: AppStrings.continueText,
                    onTap: () => toRemoveAll(LoginScreen()),
                  ),
                ),
                const Spacer(flex: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _OutlineButton({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: AppColors.primary),
        ),
        child: Center(
          child: CustomText(
            text: title,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _FilledButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _FilledButton({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Center(
          child: CustomText(
            text: title,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}
