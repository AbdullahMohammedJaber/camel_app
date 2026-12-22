import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/features/notification/notification_screen.dart';
import 'package:camel_market/features/shared/widgets/country_widgets.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_cubit.dart';
import 'package:camel_market/util/enum.dart' show RequestStatus;
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart' show AppColors;
import 'package:camel_market/util/guest_guard.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class ItemTitleBar extends StatefulWidget {
  const ItemTitleBar({super.key});

  @override
  State<ItemTitleBar> createState() => _ItemTitleBarState();
}

class _ItemTitleBarState extends State<ItemTitleBar> {
  @override
  void initState() {
    super.initState();
    // The profile is otherwise only loaded on the profile tab; load it once so
    // the header can show the latest name.
    if (HelperAuth().getLogin()) {
      final cubit = context.read<CustomerProfileCubit>();
      if (cubit.state.profileResponse == null &&
          cubit.state.profileStatus != RequestStatus.loading) {
        cubit.getMyCustomerProfile();
      }
    }
  }

  static String? _value(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }

  @override
  Widget build(BuildContext context) {
    if (!HelperAuth().getLogin()) {
      // Guests pick the country they browse here (it becomes theirs).
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: BrowsingCountryChip(),
          ),
          SizedBox(height: 10),
          _GuestLoginCard(),
        ],
      );
    }

    final profile =
        context.watch<CustomerProfileCubit>().state.profileResponse?.data;
    final name =
        _value(profile?.fullName) ??
        _value(HelperAuth().getUser()?.data?.fullname);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const BrowsingCountryChip(),
          const SizedBox(width: 10),
          Expanded(
            child: CustomText(
              text:
                  name == null
                      ? AppStrings.mrhbAYou
                      : AppStrings.helloValue2(name),
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: () {
              if (!requireLogin(context)) return;
              ToWithFade(context, NotificationsScreen());
            },
            child: Container(
              height: 40,
              width: 40,
              color: Colors.transparent,
              child: Center(child: SvgPicture.asset(AppAssets.bell)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card shown in place of the top bar for guests; opens the login screen.
class _GuestLoginCard extends StatelessWidget {
  const _GuestLoginCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => toRemoveAll(const LoginScreen()),
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: AppColors.primary,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        text: AppStrings.guestLoginCardTitle,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 4),
                      CustomText(
                        text: AppStrings.guestLoginCardSubtitle,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.75),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        text: AppStrings.login,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 12,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
