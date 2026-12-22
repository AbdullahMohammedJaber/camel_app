import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:camel_market/features/shared/widgets/country_widgets.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/country/country_service.dart';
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
          // The seller's own country (fixed at signup).
          ListenableBuilder(
            listenable: CountryService.instance.countries,
            builder:
                (context, _) =>
                    CountryChip(country: CountryService.instance.current),
          ),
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
