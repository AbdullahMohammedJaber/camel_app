import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/core/data/response/home/data_seller_response.dart';
import 'package:camel_market/features/seller/sections/store_categories_screen.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

class StoreOwnerProfile extends StatelessWidget {
  final Data data;

  const StoreOwnerProfile({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _StoreInfoSection(data: data),
        SizedBox(height: hi * 0.02),
        Row(
          children: [
            Expanded(
              child: _StoreCategoryShortcut(
                title: AppStrings.openCategories,
                icon: "assets/icons/unlock.svg",
                color: const Color(0xffEAF2EB),
                margin: const EdgeInsetsDirectional.only(start: 12, end: 5),
                onTap:
                    () =>
                        ToWithFade(context, const OpenStoreCategoriesScreen()),
              ),
            ),
            Expanded(
              child: _StoreCategoryShortcut(
                title: AppStrings.closedCategories,
                icon: "assets/icons/lockk.svg",
                color: const Color(0xffFFF9EA),
                margin: const EdgeInsetsDirectional.only(start: 0, end: 12),
                onTap:
                    () => ToWithFade(
                      context,
                      const ClosedStoreCategoriesScreen(),
                    ),
              ),
            ),
          ],
        ),
        // ProfileStatsGrid(
        //   stats: [
        //     ProfileStatData(
        //       title: AppStrings.myProducts,
        //       value: data.productsCount ?? 0,
        //       icon: AppAssets.product,
        //       backgroundColor: const Color(0xffE5EDF4),
        //       iconColor: const Color(0xff2B6CB0),
        //       textColor: Colors.black,
        //     ),
        //   ],
        // ),
      ],
    );
  }
}

class _StoreInfoSection extends StatelessWidget {
  final Data data;

  const _StoreInfoSection({required this.data});

  @override
  Widget build(BuildContext context) {
    final joiningDate = data.joiningDate ?? data.createdAt;
    final phone = _value(data.phone);
    final email = _value(data.email);
    final address = _addressValue;
    final description = _value(data.description);

    final topItems = [
      if (joiningDate != null)
        _StoreInfoItem(
          title: AppStrings.joiningDate,
          value: _formatDate(joiningDate),
          icon: AppAssets.timer,
        ),
    ];

    final details = [
      if (phone != null)
        _StoreInfoItem(
          title: AppStrings.phone,
          value: phone,
          icon: AppAssets.phone,
        ),
      if (email != null)
        _StoreInfoItem(
          title: AppStrings.email,
          value: email,
          icon: AppAssets.bell,
        ),
      if (address != null)
        _StoreInfoItem(
          title: AppStrings.location2,
          value: address,
          icon: AppAssets.location,
        ),
    ];

    if (topItems.isEmpty && details.isEmpty && description == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: CustomText(
              text: AppStrings.infoStore,
              color: AppColors.black,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (topItems.isNotEmpty) ...[
            _StoreInfoGrid(items: topItems),
            const SizedBox(height: 10),
          ],
          if (details.isNotEmpty) ...[
            _StoreInfoGrid(items: details),
            const SizedBox(height: 10),
          ],
          if (description != null)
            _WideStoreInfoCard(
              title: AppStrings.storeDescription,
              value: description,
              icon: AppAssets.store,
            ),
        ],
      ),
    );
  }

  String? get _addressValue {
    final address = _value(data.storeAddress);
    final city = _value(data.storeCity);
    if (address == null) return city;
    if (city == null || address.contains(city)) return address;
    return '$city${AppStrings.arabicCommaSpace}$address';
  }

  static String? _value(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _StoreInfoGrid extends StatelessWidget {
  final List<_StoreInfoItem> items;

  const _StoreInfoGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth =
            items.length == 1
                ? constraints.maxWidth
                : (constraints.maxWidth - 8) / 2;

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              items
                  .map(
                    (item) => SizedBox(
                      width: itemWidth,
                      child: _StoreInfoCard(item: item),
                    ),
                  )
                  .toList(),
        );
      },
    );
  }
}

class _StoreInfoItem {
  final String title;
  final String value;
  final String icon;

  const _StoreInfoItem({
    required this.title,
    required this.value,
    required this.icon,
  });
}

class _StoreInfoCard extends StatelessWidget {
  final _StoreInfoItem item;

  const _StoreInfoCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 90),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: _cardDecoration,
      child: Row(
        children: [
          _StoreInfoIcon(icon: item.icon),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CustomText(
                  text: item.title,
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 5),
                CustomText(
                  text: item.value,
                  color: AppColors.black,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WideStoreInfoCard extends StatelessWidget {
  final String title;
  final String value;
  final String icon;

  const _WideStoreInfoCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: _cardDecoration,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StoreInfoIcon(icon: icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CustomText(
                  text: title,
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 8),
                CustomText(
                  text: value,
                  color: AppColors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreInfoIcon extends StatelessWidget {
  final String icon;

  const _StoreInfoIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xffF8EFD6),
      ),
      child: Center(
        child: SvgPicture.asset(
          icon,
          height: 25,
          colorFilter: const ColorFilter.mode(
            Color(0xffDCB331),
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}

BoxDecoration get _cardDecoration {
  return BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: AppColors.border),
    boxShadow: [
      BoxShadow(
        color: AppColors.black.withValues(alpha: 0.04),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

class _StoreCategoryShortcut extends StatelessWidget {
  final String title;
  final Color color;
  final EdgeInsetsGeometry margin;
  final VoidCallback onTap;
  final String icon;
  const _StoreCategoryShortcut({
    required this.title,
    required this.color,
    required this.margin,
    required this.onTap,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: color,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(child: SvgPicture.asset(icon)),
              const SizedBox(height: 10),
              CustomText(text: title),
            ],
          ),
        ),
      ),
    );
  }
}
