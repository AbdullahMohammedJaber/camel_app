import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/auth/subscription_plan_response.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/features/auth/subscription_payment_confirm_screen.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/managment/auth/auth_state.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/widgets/error_screen.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class AccountVerificationSubscriptionScreen extends StatefulWidget {
  final SignupAccountType? accountType;
  final bool logoutOnBack;

  const AccountVerificationSubscriptionScreen({
    super.key,
    this.accountType,
    this.logoutOnBack = true,
  });

  @override
  State<AccountVerificationSubscriptionScreen> createState() =>
      _AccountVerificationSubscriptionScreenState();
}

class _AccountVerificationSubscriptionScreenState
    extends State<AccountVerificationSubscriptionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthCubit>().getMySubscriptionPlan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 0),
        body: SafeArea(
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 18),
                  arrowLift(context, AppStrings.planAlashtrak, onBack: _goBack),
                  const Divider(color: AppColors.border, thickness: 1),
                  Expanded(child: _buildBody(context, state)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AuthState state) {
    if (state.subscriptionPlanStatus == AuthStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.subscriptionPlanStatus == AuthStatus.error) {
      return AppErrorWidget(
        message: state.errorMessage,
        onRetry: context.read<AuthCubit>().getMySubscriptionPlan,
      );
    }

    final plan = state.subscriptionPlan;
    if (plan == null) {
      return AppErrorWidget(
        message: AppStrings.lmIsAlathwrOnPlanMtahhLhthaAccount,
        onRetry: context.read<AuthCubit>().getMySubscriptionPlan,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PlanCard(plan: plan),
          const SizedBox(height: 34),
          CustomButton(
            title: AppStrings.continueText,
            sizeTitle: 16,
            radius: 8,
            colorButton: AppColors.primary,
            onTap:
                () => ToWithFade(
                  context,
                  SubscriptionPaymentConfirmScreen(
                    plan: plan,
                    logoutOnSuccess: widget.logoutOnBack,
                  ),
                ),
          ),
        ],
      ),
    );
  }

  void _goBack() {
    if (widget.logoutOnBack) {
      HelperAuth().logoutUser();
      toRemoveAll(LoginScreen());
      return;
    }

    Navigator.pop(context);
  }
}

class _PlanCard extends StatelessWidget {
  final SubscriptionPlan plan;

  const _PlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F2),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.workspace_premium_outlined,
            color: AppColors.primary,
            size: 32,
          ),
          const SizedBox(height: 12),
          CustomText(
            text: plan.title,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            textAlign: TextAlign.center,
          ),
          if (plan.description != null && plan.description!.isNotEmpty) ...[
            const SizedBox(height: 10),
            CustomText(
              text: plan.description!,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              textAlign: TextAlign.center,
            ),
          ],
          if (plan.priceText.isNotEmpty) ...[
            const SizedBox(height: 14),
            CustomText(
              text: plan.priceText,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
