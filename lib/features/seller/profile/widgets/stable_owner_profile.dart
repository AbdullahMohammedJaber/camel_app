import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:camel_market/core/data/response/home/data_seller_response.dart';
import 'package:camel_market/features/seller/sections/store_categories_screen.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';

class StableOwnerProfile extends StatelessWidget {
  final Data data;

  const StableOwnerProfile({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                AppStrings.infoStore,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: hi * 0.025),
              ..._profileRows(),
              SizedBox(height: hi * 0.035),
              Row(
                children: [
                  Expanded(
                    child: _CategoryShortcutCard(
                      title: AppStrings.openCategories,
                      icon: AppAssets.unlock,
                      iconColor: const Color(0xff287A38),
                      backgroundColor: const Color(0xffEAF4ED),
                      onTap:
                          () => ToWithFade(
                            context,
                            const OpenStoreCategoriesScreen(),
                          ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CategoryShortcutCard(
                      title: AppStrings.closedCategories,
                      icon: AppAssets.lockk,
                      iconColor: const Color(0xffD8AB22),
                      backgroundColor: const Color(0xffFFF7E8),
                      onTap:
                          () => ToWithFade(
                            context,
                            const ClosedStoreCategoriesScreen(),
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _profileRows() {
    final rows =
        [
          _StableProfileRowData(
            icon: AppAssets.store,
            label: AppStrings.nameStore,
            value: _value(data.storeName),
          ),
          _StableProfileRowData(
            icon: AppAssets.report,
            label: AppStrings.storeDescription,
            value: _value(data.description),
          ),
          _StableProfileRowData(
            icon: AppAssets.phone,
            label: AppStrings.numberPhone,
            value: _value(data.phone),
          ),
          _StableProfileRowData(
            iconData: Icons.mail_outline_rounded,
            label: AppStrings.email,
            value: _value(data.email),
          ),
          _StableProfileRowData(
            icon: AppAssets.location,
            label: AppStrings.location,
            value: _locationValue(),
          ),
        ].where((row) => row.value != null).toList();

    return [
      for (final row in rows) ...[
        _StableProfileRow(data: row),
        if (row != rows.last) const SizedBox(height: 20),
      ],
    ];
  }

  String? _locationValue() {
    final parts =
        [
          _value(data.storeAddress),
          _value(data.storeCity),
        ].whereType<String>().toList();

    if (parts.isEmpty) return null;
    return parts.join('، ');
  }

  String? _value(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }
}

class _StableProfileRowData {
  final String? icon;
  final IconData? iconData;
  final String label;
  final String? value;

  const _StableProfileRowData({
    this.icon,
    this.iconData,
    required this.label,
    required this.value,
  });
}

class _StableProfileRow extends StatelessWidget {
  final _StableProfileRowData data;

  const _StableProfileRow({required this.data});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      textDirection: TextDirection.rtl,
      children: [
        _RowIcon(data: data),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            text: TextSpan(
              style: const TextStyle(
                color: AppColors.black,
                fontSize: 17,
                height: 1.45,
                fontWeight: FontWeight.w400,
              ),
              children: [
                TextSpan(
                  text: '${data.label} : ',
                  style: const TextStyle(color: Color(0xff777777)),
                ),
                TextSpan(text: data.value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RowIcon extends StatelessWidget {
  final _StableProfileRowData data;

  const _RowIcon({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.iconData != null) {
      return Icon(data.iconData, color: const Color(0xff777777), size: 28);
    }

    return SvgPicture.asset(
      data.icon!,
      height: 28,
      width: 28,
      colorFilter: const ColorFilter.mode(Color(0xff777777), BlendMode.srcIn),
    );
  }
}

class _CategoryShortcutCard extends StatelessWidget {
  final String title;
  final String icon;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _CategoryShortcutCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 146,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              icon,
              height: 34,
              width: 34,
              colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                color: Color(0xff777777),
                fontSize: 18,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
