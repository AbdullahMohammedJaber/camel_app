import 'package:camel_market/features/shared/widgets/other_markets_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/features/auth/privacy_policy_screen.dart';
import 'package:camel_market/features/auth/verification/verification_files_menu_item.dart';
import 'package:camel_market/features/auth/widget/dialog_auth.dart';
import 'package:camel_market/features/customer/profile/profile_menue_item.dart';
import 'package:camel_market/features/seller/subsecrebtion/subsecrebtion_screen.dart';
import 'package:camel_market/features/seller/wallet/bills_screen.dart';
import 'package:camel_market/features/seller/wallet/wallet_screen.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

const Color _dangerColor = Color(0xffFF4B4B);

/// Card listing labelled values (phone, email, ...). Empty rows are hidden.
class SellerInfoSection extends StatelessWidget {
  final String title;
  final List<SellerInfoRowData> rows;

  const SellerInfoSection({super.key, required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    final visibleRows = rows.where((row) => row.hasValue).toList();
    if (visibleRows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: CustomText(
            text: title,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        DecoratedBox(
          decoration: profileCardDecoration,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                for (var i = 0; i < visibleRows.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      color: AppColors.border.withValues(alpha: 0.6),
                    ),
                  SellerInfoRow(data: visibleRows[i]),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SellerInfoRow extends StatelessWidget {
  final SellerInfoRowData data;

  const SellerInfoRow({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final value = Text(
      data.value.toString(),
      maxLines: data.maxLines,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.black,
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child:
                  data.iconData != null
                      ? Icon(data.iconData, size: 20, color: AppColors.primary)
                      : SvgPicture.asset(
                        data.icon!,
                        height: 20,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primary,
                          BlendMode.srcIn,
                        ),
                      ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: data.title,
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
                const SizedBox(height: 2),
                // Phone numbers / emails keep LTR order inside the RTL layout.
                data.ltr
                    ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: value,
                      ),
                    )
                    : value,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SellerInfoRowData {
  /// SVG asset path. Use [iconData] instead for a Material icon.
  final String? icon;
  final IconData? iconData;
  final String title;
  final dynamic value;

  /// Keep left-to-right order (phone numbers, emails).
  final bool ltr;
  final int maxLines;

  const SellerInfoRowData({
    this.icon,
    this.iconData,
    required this.title,
    required this.value,
    this.ltr = false,
    this.maxLines = 2,
  }) : assert(icon != null || iconData != null);

  bool get hasValue => value != null && value.toString().trim().isNotEmpty;
}

/// Small section label used above every profile card.
class ProfileSectionLabel extends StatelessWidget {
  final String text;

  const ProfileSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
      child: CustomText(
        text: text,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class ProfileShortcutData {
  final String title;
  final String icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const ProfileShortcutData({
    required this.title,
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });
}

/// Tappable shortcut tiles (e.g. open / closed categories).
/// One item fills the width; several items share a row (1 col when very narrow).
class ProfileShortcutGrid extends StatelessWidget {
  final List<ProfileShortcutData> items;

  const ProfileShortcutGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final width = constraints.maxWidth;
        final maxColumns = width < 300 ? 1 : 4;
        final columns = items.length < maxColumns ? items.length : maxColumns;
        final itemWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(width: itemWidth, child: _ProfileShortcutTile(item)),
          ],
        );
      },
    );
  }
}

class _ProfileShortcutTile extends StatelessWidget {
  final ProfileShortcutData item;

  const _ProfileShortcutTile(this.item);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    item.icon,
                    width: 22,
                    height: 22,
                    colorFilter: ColorFilter.mode(
                      item.iconColor,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CustomText(
                  text: item.title,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholder card shown while seller data loads.
class ProfileCardSkeleton extends StatelessWidget {
  final int rows;

  const ProfileCardSkeleton({super.key, this.rows = 3});

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE9E9E9),
        borderRadius: BorderRadius.circular(8),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: profileCardDecoration,
      child: Column(
        children: [
          for (var i = 0; i < rows; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  bar(40, 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(70, 10),
                        const SizedBox(height: 8),
                        bar(140, 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String? profileValue(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

String? profileDate(DateTime? date) {
  if (date == null) return null;
  return '${date.day}/${date.month}/${date.year}';
}

/// Responsive grid of stat tiles: 1 column on very narrow screens,
/// 2 on phones, up to 4 on tablets.
class ProfileStatsGrid extends StatelessWidget {
  final List<ProfileStatData> stats;

  const ProfileStatsGrid({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final width = constraints.maxWidth;
        final maxColumns =
            width < 320
                ? 1
                : width < 560
                ? 2
                : 4;
        final columns = stats.length < maxColumns ? stats.length : maxColumns;
        final itemWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final stat in stats)
              SizedBox(width: itemWidth, child: _ProfileStatTile(stat: stat)),
          ],
        );
      },
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  final ProfileStatData stat;

  const _ProfileStatTile({required this.stat});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: stat.backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: SvgPicture.asset(
                stat.icon,
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(stat.iconColor, BlendMode.srcIn),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: CustomText(
              text: stat.value.toString(),
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: stat.textColor,
            ),
          ),
          const SizedBox(height: 2),
          CustomText(
            text: stat.title,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.secondary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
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
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileMenuGroup(
            title: AppStrings.profileSectionAccount,
            children: [
              ProfileMenuItem(
                icon: AppAssets.wallet,
                title: AppStrings.wallet,
                onTap: () => ToWithFade(context, const WalletScreen()),
              ),
              ProfileMenuItem(
                icon: AppAssets.bills,
                title: AppStrings.bills,
                onTap: () => ToWithFade(context, const BillsScreen()),
              ),
              ProfileMenuItem(
                icon: AppAssets.medal,
                title: AppStrings.mySubsecribtion,
                onTap: () => ToWithFade(context, const SubsecrebtionScreen()),
              ),
              // Shown only when subscribed (GetCurrentSubscription).
              const VerificationFilesMenuItem(),
            ],
          ),
          const SizedBox(height: 20),
          ProfileMenuGroup(
            title: AppStrings.profileSectionGeneral,
            children: [
              ProfileMenuItem(
                icon: AppAssets.privacy,
                title: AppStrings.policyPrivacy,
                onTap: () => ToWithFade(context, const PrivacyPolicyScreen()),
              ),
              ProfileMenuItem(
                icon: AppAssets.aboutApp,
                title: AppStrings.termsService,
                onTap: () => ToWithFade(context, const TermsOfServiceScreen()),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ProfileMenuGroup(
            title: AppStrings.profileSectionSession,
            children: [
              ProfileMenuItem(
                icon: AppAssets.logout,
                title: AppStrings.loginLogout,
                showChevron: false,
                onTap: () => confirmLogout(context),
              ),
              ProfileMenuItem(
                icon: AppAssets.delete,
                iconColor: _dangerColor,
                colotTitle: _dangerColor,
                title: AppStrings.deleteAccount,
                showChevron: false,
                onTap: () => confirmDeleteAccount(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const OtherMarketsSection(),
        ],
      ),
    );
  }
}

/// Shared confirm dialogs, used by both customer and seller profiles.
void confirmLogout(BuildContext context) {
  showLogoutDialog(
    context: context,
    onConfirm: () async {
      await context.read<AuthCubit>().logoutUser();
    },
  );
}

void confirmDeleteAccount(BuildContext context) {
  showLogoutDialog(
    context: context,
    title: AppStrings.deleteAccount,
    message: AppStrings.isYouSureFromDeleteAccount,
    warning: AppStrings.sytmDeleteYourAccountWlaYmknAltrajaAboutHthhAlamlyh,
    confirmText: AppStrings.deleteAccount,
    icon: Icons.delete_forever_rounded,
    onConfirm: () async {
      await context.read<AuthCubit>().deleteMyAccount();
    },
  );
}
