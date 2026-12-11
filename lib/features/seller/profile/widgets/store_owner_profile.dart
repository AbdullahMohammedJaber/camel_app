import 'package:flutter/material.dart';
import 'package:camel_market/core/data/response/home/data_seller_response.dart';
import 'package:camel_market/features/seller/packages/my_packages_screen.dart';
import 'package:camel_market/features/seller/profile/widgets/seller_profile_components.dart';
import 'package:camel_market/features/seller/sections/store_categories_screen.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';

class StoreOwnerProfile extends StatelessWidget {
  final Data data;

  const StoreOwnerProfile({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SellerInfoSection(
          title: AppStrings.infoStore,
          rows: [
            SellerInfoRowData(
              icon: AppAssets.timer,
              title: AppStrings.joiningDate,
              value: profileDate(data.joiningDate ?? data.createdAt),
            ),
            SellerInfoRowData(
              icon: AppAssets.phone,
              title: AppStrings.phone,
              value: profileValue(data.phone),
              ltr: true,
            ),
            SellerInfoRowData(
              iconData: Icons.mail_outline_rounded,
              title: AppStrings.email,
              value: profileValue(data.email),
              ltr: true,
            ),
            SellerInfoRowData(
              icon: AppAssets.location,
              title: AppStrings.location2,
              value: _address,
            ),
            SellerInfoRowData(
              icon: AppAssets.store,
              title: AppStrings.storeDescription,
              value: profileValue(data.description),
              maxLines: 6,
            ),
          ],
        ),
        const SizedBox(height: 20),
        const ProfileSectionLabel(AppStrings.profileSectionCategories),
        storeCategoryShortcuts(context),
      ],
    );
  }

  String? get _address {
    final address = profileValue(data.storeAddress);
    final city = profileValue(data.storeCity);
    if (address == null) return city;
    if (city == null || address.contains(city)) return address;
    return '$city${AppStrings.arabicCommaSpace}$address';
  }
}

/// Open / closed categories shortcuts plus "my packages", shared by store and
/// stable owners.
Widget storeCategoryShortcuts(BuildContext context) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _categoryShortcuts(context),
      const SizedBox(height: 20),
      const ProfileSectionLabel(AppStrings.myPackages),
      ProfileShortcutGrid(
        items: [
          ProfileShortcutData(
            title: AppStrings.myPackages,
            icon: AppAssets.medal,
            color: const Color(0xffE5EDF4),
            iconColor: const Color(0xff2B6CB0),
            onTap: () => ToWithFade(context, const MyPackagesScreen()),
          ),
        ],
      ),
    ],
  );
}

Widget _categoryShortcuts(BuildContext context) {
  return ProfileShortcutGrid(
    items: [
      ProfileShortcutData(
        title: AppStrings.openCategories,
        icon: AppAssets.unlock,
        color: const Color(0xffEAF4ED),
        iconColor: const Color(0xff287A38),
        onTap: () => ToWithFade(context, const OpenStoreCategoriesScreen()),
      ),
      ProfileShortcutData(
        title: AppStrings.closedCategories,
        icon: AppAssets.lockk,
        color: const Color(0xffFFF7E8),
        iconColor: const Color(0xffC8981C),
        onTap: () => ToWithFade(context, const ClosedStoreCategoriesScreen()),
      ),
    ],
  );
}
