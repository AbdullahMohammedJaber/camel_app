import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/core/data/response/home/data_seller_response.dart';
import 'package:camel_market/features/seller/profile/widgets/seller_profile_components.dart';
import 'package:camel_market/features/seller/sections/advertiser_categories_screen.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class AdvertiserProfile extends StatelessWidget {
  final Data data;

  const AdvertiserProfile({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AdvertiserInfoCard(
          rows: [
            SellerInfoRowData(
              icon: AppAssets.phone,
              title: AppStrings.numberPhone,
              value: data.phone,
            ),
            SellerInfoRowData(
              icon: AppAssets.person,
              title: AppStrings.alasm,
              value: data.fullName ?? HelperAuth().getUser()?.data?.fullname,
            ),
            SellerInfoRowData(
              icon: AppAssets.hashtag,
              title: AppStrings.aliymyl,
              value: data.email,
            ),
            SellerInfoRowData(
              icon: AppAssets.timer,
              title: AppStrings.dateAlandmam,
              value: _formatDate(data.createdAt),
            ),
          ],
        ),
        GestureDetector(
          onTap: () {
            ToWithFade(context, const AdvertiserCategoriesScreen());
          },
          child: Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xffEAF2EB),
              borderRadius: BorderRadius.circular(16),
            ),
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(child: SvgPicture.asset(AppAssets.layer)),
                const SizedBox(height: 10),
                const CustomText(text: AppStrings.klCategories),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.day}/${date.month}/${date.year}';
  }
}

class AdvertiserInfoCard extends StatelessWidget {
  final List<SellerInfoRowData> rows;

  const AdvertiserInfoCard({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    final visibleRows = rows.where((row) => row.hasValue).toList();
    if (visibleRows.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CustomText(
            text: AppStrings.infoAlmaln,
            color: AppColors.secondary,
            fontSize: 12,
          ),
          const SizedBox(height: 10),
          ...visibleRows.map((row) => SellerInfoRow(data: row)),
        ],
      ),
    );
  }
}
