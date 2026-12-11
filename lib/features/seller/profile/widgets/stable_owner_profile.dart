import 'package:flutter/material.dart';
import 'package:camel_market/core/data/response/home/data_seller_response.dart';
import 'package:camel_market/features/seller/profile/widgets/seller_profile_components.dart';
import 'package:camel_market/features/seller/profile/widgets/store_owner_profile.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class StableOwnerProfile extends StatelessWidget {
  final Data data;

  const StableOwnerProfile({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SellerInfoSection(
          title: AppStrings.infoStore,
          rows: [
            SellerInfoRowData(
              icon: AppAssets.store,
              title: AppStrings.nameStore,
              value: profileValue(data.storeName),
            ),
            SellerInfoRowData(
              icon: AppAssets.phone,
              title: AppStrings.numberPhone,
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
              title: AppStrings.location,
              value: _location,
            ),
            SellerInfoRowData(
              icon: AppAssets.report,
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

  String? get _location {
    final parts =
        [
          profileValue(data.storeAddress),
          profileValue(data.storeCity),
        ].whereType<String>().toList();
    if (parts.isEmpty) return null;
    return parts.join(AppStrings.arabicCommaSpace);
  }
}
