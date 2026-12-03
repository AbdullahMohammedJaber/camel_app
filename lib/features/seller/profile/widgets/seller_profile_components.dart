import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/features/auth/privacy_policy_screen.dart';
import 'package:camel_market/features/auth/widget/dialog_auth.dart';
import 'package:camel_market/features/customer/profile/profile_menue_item.dart';
import 'package:camel_market/features/seller/home/analyze_data_widget.dart';
import 'package:camel_market/features/seller/subsecrebtion/subsecrebtion_screen.dart';
import 'package:camel_market/features/seller/wallet/bills_screen.dart';
import 'package:camel_market/features/seller/wallet/wallet_screen.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

class SellerInfoSection extends StatelessWidget {
  final String title;
  final List<SellerInfoRowData> rows;

  const SellerInfoSection({super.key, required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    final visibleRows = rows.where((row) => row.hasValue).toList();

    if (visibleRows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(text: title, color: AppColors.secondary, fontSize: 12),
            const SizedBox(height: 5),
            ...visibleRows.map((row) => SellerInfoRow(data: row)),
          ],
        ),
      ),
    );
  }
}

class SellerInfoRow extends StatelessWidget {
  final SellerInfoRowData data;

  const SellerInfoRow({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            data.icon,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
            height: 20,
          ),
          const SizedBox(width: 3),
          CustomText(
            text: data.title,
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
          Expanded(
            child: CustomText(
              text: data.value.toString(),
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class SellerInfoRowData {
  final String icon;
  final String title;
  final dynamic value;

  const SellerInfoRowData({
    required this.icon,
    required this.title,
    required this.value,
  });

  bool get hasValue => value != null && value.toString().trim().isNotEmpty;
}

class ProfileStatsGrid extends StatelessWidget {
  final List<ProfileStatData> stats;

  const ProfileStatsGrid({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = (constraints.maxWidth - 12) / 2;

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children:
                stats
                    .map(
                      (stat) => SizedBox(
                        width: itemWidth,
                        child: DashboardStatCard(
                          title: stat.title,
                          value: stat.value.toString(),
                          icon: stat.icon,
                          backgroundColor: stat.backgroundColor,
                          iconColor: stat.iconColor,
                          textColor: stat.textColor,
                        ),
                      ),
                    )
                    .toList(),
          );
        },
      ),
    );
  }
}

class ProfileStatData {
  final String title;
  final num value;
  final String icon;
  final Color backgroundColor;
  final Color iconColor;
  final Color textColor;

  const ProfileStatData({
    required this.title,
    required this.value,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.textColor,
  });
}

class SellerProfileMenuSection extends StatelessWidget {
  const SellerProfileMenuSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          ProfileMenuItem(
            icon: AppAssets.wallet,
            title: AppStrings.wallet,
            onTap: () {
              ToWithFade(context, const WalletScreen());
            },
          ),
          ProfileMenuItem(
            icon: AppAssets.bills,
            title: AppStrings.bills,
            onTap: () {
              ToWithFade(context, const BillsScreen());
            },
          ),
          ProfileMenuItem(
            icon: AppAssets.medal,
            title: AppStrings.mySubsecribtion,
            onTap: () {
              ToWithFade(context, const SubsecrebtionScreen());
            },
          ),
          ProfileMenuItem(
            icon: AppAssets.privacy,
            title: AppStrings.policyPrivacy,
            onTap: () {
              ToWithFade(context, const PrivacyPolicyScreen());
            },
          ),
          ProfileMenuItem(
            icon: AppAssets.aboutApp,
            title: AppStrings.termsService,
            onTap: () {
              ToWithFade(context, const TermsOfServiceScreen());
            },
          ),
          ProfileMenuItem(
            icon: AppAssets.logout,
            title: AppStrings.loginLogout,
            onTap: () {
              showLogoutDialog(
                context: context,
                onConfirm: () async {
                  await context.read<AuthCubit>().logoutUser();
                },
              );
            },
          ),
          ProfileMenuItem(
            icon: AppAssets.delete,
            iconColor: const Color(0xffFF4B4B),
            colotTitle: const Color(0xffFF4B4B),
            title: AppStrings.deleteAccount,
            onTap: () {
              showLogoutDialog(
                context: context,
                title: AppStrings.deleteAccount,
                message: AppStrings.isYouSureFromDeleteAccount,
                warning:
                    AppStrings
                        .sytmDeleteYourAccountWlaYmknAltrajaAboutHthhAlamlyh,
                confirmText: AppStrings.deleteAccount,
                icon: Icons.delete_forever_rounded,
                onConfirm: () async {
                  await context.read<AuthCubit>().deleteMyAccount();
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
