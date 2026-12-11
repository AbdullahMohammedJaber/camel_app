import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/auth/subscription_plan_response.dart';
import 'package:camel_market/features/auth/subscription_payment_webview_screen.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/managment/auth/auth_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_form_faild.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class SubscriptionPaymentConfirmScreen extends StatefulWidget {
  final SubscriptionPlan plan;
  final bool logoutOnSuccess;

  /// Reference returned by Auth/SubmitVerification (`data`), sent as
  /// `subscriptionId` to Payments/CreateSubscriptionPayment.
  final dynamic subscriptionId;

  /// Called after the payment completes successfully.
  final VoidCallback? onPaymentSuccess;

  const SubscriptionPaymentConfirmScreen({
    super.key,
    required this.plan,
    this.logoutOnSuccess = true,
    this.subscriptionId,
    this.onPaymentSuccess,
  });

  @override
  State<SubscriptionPaymentConfirmScreen> createState() =>
      _SubscriptionPaymentConfirmScreenState();
}

class _SubscriptionPaymentConfirmScreenState
    extends State<SubscriptionPaymentConfirmScreen> {
  final _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen:
          (previous, current) =>
              previous.subscriptionPaymentStatus !=
              current.subscriptionPaymentStatus,
      listener: (context, state) {
        if (state.subscriptionPaymentStatus == AuthStatus.success &&
            state.subscriptionPaymentUrl != null) {
          ToWithFade(
            context,
            SubscriptionPaymentWebViewScreen(
              paymentUrl: state.subscriptionPaymentUrl!,
              logoutOnSuccess: widget.logoutOnSuccess,
              onPaymentSuccess: widget.onPaymentSuccess,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.subscriptionPaymentStatus == AuthStatus.loading;

        return Scaffold(
          appBar: AppBar(toolbarHeight: 0),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                arrowLift(context, AppStrings.takydPayment),
                const Divider(color: AppColors.border, thickness: 1),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _PaymentSummary(plan: widget.plan),
                        const SizedBox(height: 24),
                        CustomTextFormField(
                          controller: _couponController,
                          label: AppStrings.couponDiscount,
                          hint: AppStrings.enterAlkwbwnInWjd,
                          textInputAction: TextInputAction.done,
                          prefixIcon: const Icon(
                            Icons.local_offer_outlined,
                            color: AppColors.primary,
                          ),
                          borderRadius: 8,
                        ),
                        const SizedBox(height: 34),
                        CustomButton(
                          title: isLoading ? true : AppStrings.continuePayment,
                          sizeTitle: 16,
                          radius: 8,
                          colorButton: AppColors.primary,
                          onTap: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().createSubscriptionPayment(
      couponCode: _couponController.text.trim(),
      logoutOnSuccess: widget.logoutOnSuccess,
      subscriptionId: widget.subscriptionId,
    );
  }
}

class _PaymentSummary extends StatelessWidget {
  final SubscriptionPlan plan;

  const _PaymentSummary({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F2),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.workspace_premium_outlined,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: plan.title,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 8),
                CustomText(
                  text: plan.priceText.isEmpty ? '-' : plan.priceText,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  textAlign: TextAlign.start,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
