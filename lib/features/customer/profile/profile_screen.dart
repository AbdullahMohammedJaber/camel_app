import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/features/auth/privacy_policy_screen.dart';
import 'package:camel_market/features/auth/verification/verification_files_menu_item.dart';
import 'package:camel_market/features/customer/profile/profile_menue_item.dart';
import 'package:camel_market/features/customer/profile/section_image.dart';
import 'package:camel_market/features/seller/product/manage_product_screen.dart';
import 'package:camel_market/features/shared/widgets/other_markets_section.dart';
import 'package:camel_market/features/seller/profile/widgets/seller_profile_components.dart';
import 'package:camel_market/features/seller/wallet/wallet_screen.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_cubit.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_state.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/widgets/error_screen.dart';
import 'package:shimmer/shimmer.dart';

const Color _dangerColor = Color(0xffFF4B4B);

/// Width at which the page splits into two columns (tablets / landscape).
const double _twoColumnBreakpoint = 840;

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    if (HelperAuth().getLogin()) {
      context.read<CustomerProfileCubit>().getMyCustomerProfile();
    }
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (!HelperAuth().getLogin()) return;
    await context.read<CustomerProfileCubit>().getMyCustomerProfile();
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = HelperAuth().getLogin();

    final summary = <Widget>[
      if (isLoggedIn) ...[
        const SectionImage(),
        const SizedBox(height: 20),
        const _CustomerStatsSection(),
      ] else
        const _GuestProfileCard(),
    ];
    final menu = _ProfileMenu(isLoggedIn: isLoggedIn);

    return Scaffold(
      appBar: AppBar(toolbarHeight: 1),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= _twoColumnBreakpoint;
              final gutter = constraints.maxWidth < 360 ? 12.0 : 16.0;

              final content =
                  wide
                      ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: summary,
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(flex: 6, child: menu),
                        ],
                      )
                      : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...summary,
                          const SizedBox(height: 24),
                          menu,
                        ],
                      );

              return RefreshIndicator(
                onRefresh: _refresh,
                color: AppColors.primary,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(gutter, 20, gutter, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: wide ? 1100 : 640),
                      child: content,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProfileMenu extends StatelessWidget {
  final bool isLoggedIn;

  const _ProfileMenu({required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isLoggedIn) ...[
          ProfileMenuGroup(
            title: AppStrings.profileSectionAccount,
            children: [
              ProfileMenuItem(
                icon: AppAssets.wallet,
                title: AppStrings.wallet,
                onTap: () => ToWithFade(context, const WalletScreen()),
              ),
              ProfileMenuItem(
                icon: AppAssets.product,
                title: AppStrings.myProducts,
                onTap:
                    () => ToWithFade(
                      context,
                      const ManageProductScreen(showBackButton: true),
                    ),
              ),
              ProfileMenuItem(
                icon: AppAssets.lock,
                title: AppStrings.changePasswordPassword,
                onTap: () {},
              ),
              // Shown only when subscribed (GetCurrentSubscription).
              const VerificationFilesMenuItem(),
            ],
          ),
          const SizedBox(height: 20),
        ],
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
              title: AppStrings.alshrwtWalahkam,
              onTap: () => ToWithFade(context, const TermsOfServiceScreen()),
            ),
            ProfileMenuItem(
              icon: AppAssets.shareApp,
              title: AppStrings.shareApp,
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 20),
        ProfileMenuGroup(
          title: AppStrings.profileSectionSession,
          children: [
            if (isLoggedIn) ...[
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
            ] else
              ProfileMenuItem(
                icon: AppAssets.logout,
                title: AppStrings.loginLogin,
                onTap: () => toRemoveAll(const LoginScreen()),
              ),
          ],
        ),
        const SizedBox(height: 20),
        const OtherMarketsSection(),
      ],
    );
  }
}

class _GuestProfileCard extends StatelessWidget {
  const _GuestProfileCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: profileCardDecoration,
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              size: 44,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const CustomText(
            text: AppStrings.guestProfileTitle,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const CustomText(
            text: AppStrings.guestProfileMessage,
            fontSize: 14,
            color: AppColors.secondary,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => toRemoveAll(const LoginScreen()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const CustomText(
                text: AppStrings.loginLogin,
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerStatsSection extends StatelessWidget {
  const _CustomerStatsSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerProfileCubit, CustomerProfileState>(
      builder: (context, state) {
        if (state.profileStatus == RequestStatus.loading) {
          return const _StatsShimmer();
        }

        if (state.profileStatus == RequestStatus.failure) {
          return AppErrorWidget(
            title: state.error ?? AppStrings.error_try,
            onRetry: () {
              context.read<CustomerProfileCubit>().getMyCustomerProfile();
            },
          );
        }

        final data = state.profileResponse?.data;
        if (data == null) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsetsDirectional.only(start: 4, bottom: 8),
              child: CustomText(
                text: AppStrings.profileSectionActivity,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            ProfileStatsGrid(
              stats: [
                ProfileStatData(
                  title: AppStrings.wonAuctions,
                  value: data.wonAuctionsCount ?? 0,
                  icon: AppAssets.auction,
                  backgroundColor: const Color(0xffF3EDE2),
                  iconColor: const Color(0xffC8A33D),
                  textColor: const Color(0xffA6842A),
                ),
                ProfileStatData(
                  title: AppStrings.participatedAuctions,
                  value: data.auctionsParticipated ?? 0,
                  icon: AppAssets.auction,
                  backgroundColor: const Color(0xffE5EDF4),
                  iconColor: const Color(0xff2B6CB0),
                  textColor: const Color(0xff2B6CB0),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _StatsShimmer extends StatelessWidget {
  const _StatsShimmer();

  @override
  Widget build(BuildContext context) {
    Widget box() => Expanded(
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );

    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Row(children: [box(), const SizedBox(width: 12), box()]),
    );
  }
}
