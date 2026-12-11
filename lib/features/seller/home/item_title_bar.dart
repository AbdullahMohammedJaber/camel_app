import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:camel_market/features/customer/home/item_title_bar.dart'
    show KuwaitFlag;
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/seller/home/home_seller_cubit.dart';
import 'package:camel_market/util/constants/app_colors.dart' show AppColors;
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class ItemTitleBarSeller extends StatelessWidget {
  const ItemTitleBarSeller({super.key});

  @override
  Widget build(BuildContext context) {
    final profile =
        context.watch<HomeSellerCubit>().state.dataSellerResponse?.data;
    final name =
        _value(profile?.fullName) ??
        _value(HelperAuth().getUser()?.data?.fullname) ??
        _value(profile?.storeName);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const _CountryChip(),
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
        ],
      ),
    );
  }

  static String? _value(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }
}

/// Kuwait flag + country name (same look as the customer home bar).
class _CountryChip extends StatelessWidget {
  const _CountryChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const KuwaitFlag(width: 26),
          const SizedBox(width: 8),
          CustomText(
            text: AppStrings.kuwait,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
