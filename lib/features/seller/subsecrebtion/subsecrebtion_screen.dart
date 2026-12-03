import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/auth/current_subscription_response.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/managment/auth/auth_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/widgets/error_screen.dart';

class SubsecrebtionScreen extends StatefulWidget {
  const SubsecrebtionScreen({super.key});

  @override
  State<SubsecrebtionScreen> createState() => _SubsecrebtionScreenState();
}

class _SubsecrebtionScreenState extends State<SubsecrebtionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthCubit>().getCurrentSubscription();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 0),
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                arrowLift(context, AppStrings.mySubsecribtion),
                const Divider(color: AppColors.border, thickness: 1),
                Expanded(child: _buildBody(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AuthState state) {
    if (state.currentSubscriptionStatus == AuthStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.currentSubscriptionStatus == AuthStatus.error) {
      return AppErrorWidget(
        message: state.errorMessage,
        onRetry: context.read<AuthCubit>().getCurrentSubscription,
      );
    }

    final subscription = state.currentSubscription;
    if (subscription == null) {
      return AppErrorWidget(
        message: AppStrings.noExistsSubscriptionCurrent,
        onRetry: context.read<AuthCubit>().getCurrentSubscription,
      );
    }

    return RefreshIndicator(
      onRefresh: context.read<AuthCubit>().getCurrentSubscription,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
        children: [_SubscriptionCard(subscription: subscription)],
      ),
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  final CurrentSubscription subscription;

  const _SubscriptionCard({required this.subscription});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: subscription.planName ?? AppStrings.planAlashtrak,
                      color: AppColors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    const SizedBox(height: 4),
                    CustomText(
                      text: subscription.statusText,
                      color: AppColors.success,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _SubscriptionInfoTile(
            title: AppStrings.amountAlashtrak,
            value: subscription.amountText,
            icon: Icons.payments_rounded,
            highlighted: true,
          ),
          const SizedBox(height: 12),
          _SubscriptionInfoTile(
            title: AppStrings.dateStart,
            value: _formatDate(subscription.startDate),
            icon: Icons.calendar_month_rounded,
          ),
          if (subscription.endDate != null) ...[
            const SizedBox(height: 12),
            _SubscriptionInfoTile(
              title: AppStrings.dateEnd,
              value: _formatDate(subscription.endDate),
              icon: Icons.event_available_rounded,
            ),
          ] else if (subscription.isLifetime == true) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xffEAF2EB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.all_inclusive_rounded,
                    color: AppColors.success,
                    size: 22,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: CustomText(
                      text: AppStrings.subscriptionLifetimeLife,
                      color: AppColors.success,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '--';
    return DateFormat('d MMMM yyyy', 'ar').format(date);
  }
}

class _SubscriptionInfoTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool highlighted;

  const _SubscriptionInfoTile({
    required this.title,
    required this.value,
    required this.icon,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color:
            highlighted
                ? AppColors.primary.withValues(alpha: 0.10)
                : const Color(0xffF8F9FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: highlighted ? AppColors.primary : AppColors.secondary,
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: CustomText(
              text: title,
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          CustomText(
            text: value,
            color: highlighted ? AppColors.primary : AppColors.black,
            fontSize: highlighted ? 18 : 15,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }
}
