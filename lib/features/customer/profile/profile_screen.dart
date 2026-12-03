import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/features/auth/privacy_policy_screen.dart';
import 'package:camel_market/features/auth/widget/dialog_auth.dart';
import 'package:camel_market/features/seller/home/analyze_data_widget.dart';
import 'package:camel_market/features/seller/profile/widgets/seller_profile_components.dart';

import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_cubit.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_state.dart';
import 'package:camel_market/util/constants/app_assets.dart';

import 'package:camel_market/util/constants/app_colors.dart';

import 'package:camel_market/features/customer/profile/profile_menue_item.dart';

import 'package:camel_market/features/customer/profile/section_image.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/widgets/error_screen.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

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
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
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

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = HelperAuth().getLogin();

    return Scaffold(
      appBar: AppBar(toolbarHeight: 1),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: hi * 0.04),

                if (isLoggedIn) ...[
                  SectionImage(),

                  SizedBox(height: hi * 0.02),

                  const _CustomerProfileDataSection(),
                ] else
                  const _GuestProfileCard(),

                SizedBox(height: hi * 0.03),

                Container(
                  margin: EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      if (isLoggedIn)
                        ProfileMenuItem(
                          icon: AppAssets.lock,
                          title: AppStrings.changePasswordPassword,
                          onTap: () {},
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

                        title: AppStrings.alshrwtWalahkam,
                        onTap: () {
                          ToWithFade(context, const TermsOfServiceScreen());
                        },
                      ),

                      ProfileMenuItem(
                        icon: AppAssets.shareApp,

                        title: AppStrings.shareApp,
                        onTap: () {},
                      ),

                      ProfileMenuItem(
                        icon: AppAssets.logout,

                        title:
                            HelperAuth().getLogin()
                                ? AppStrings.loginLogout
                                : AppStrings.loginLogin,
                        onTap: () {
                          if (HelperAuth().getLogin()) {
                            showLogoutDialog(
                              context: context,
                              onConfirm: () async {
                                await context.read<AuthCubit>().logoutUser();
                              },
                            );
                          } else {
                            toRemoveAll(LoginScreen());
                          }
                        },
                      ),
                      HelperAuth().getLogin()
                          ? ProfileMenuItem(
                            icon: AppAssets.delete,
                            iconColor: Color(0xffFF4B4B),
                            colotTitle: Color(0xffFF4B4B),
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
                                  await context
                                      .read<AuthCubit>()
                                      .deleteMyAccount();
                                },
                              );
                            },
                          )
                          : SizedBox(),
                    ],
                  ),
                ),

                SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuestProfileCard extends StatelessWidget {
  const _GuestProfileCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.person_outline_rounded, size: 56, color: AppColors.primary),
          const SizedBox(height: 12),
          const CustomText(
            text: AppStrings.guestProfileTitle,
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
          const SizedBox(height: 8),
          const CustomText(
            text: AppStrings.guestProfileMessage,
            fontSize: 13,
            color: Colors.black87,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => toRemoveAll(const LoginScreen()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const CustomText(
                text: AppStrings.loginLogin,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerProfileDataSection extends StatelessWidget {
  const _CustomerProfileDataSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerProfileCubit, CustomerProfileState>(
      builder: (context, state) {
        if (state.profileStatus == RequestStatus.loading) {
          return const DashboardStatCardShimmer();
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
          children: [
            SellerInfoSection(
              title: 'بيانات المشتري',
              rows: [
                SellerInfoRowData(
                  icon: AppAssets.phone,
                  title: AppStrings.phoneNumber,
                  value: data.phoneNumber,
                ),
              ],
            ),
            SizedBox(height: hi * 0.02),
            ProfileStatsGrid(
              stats: [
                ProfileStatData(
                  title: 'المزادات الفائزة',
                  value: data.wonAuctionsCount ?? 0,
                  icon: AppAssets.auction,
                  backgroundColor: const Color(0xffF3EDE2),
                  iconColor: const Color(0xffC8A33D),
                  textColor: const Color(0xffC8A33D),
                ),
                ProfileStatData(
                  title: 'المزادات المشارك بها',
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
