import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class EmptySearchScreen extends StatelessWidget {
  const EmptySearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          AppAssets.searchNormal,
          color: AppColors.primary,
          height: 50,
        ),
        SizedBox(height: hi * 0.02),
        CustomText(
          text: AppStrings.noNoResultsHalyA,
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
        SizedBox(height: hi * 0.02),
        SizedBox(
          width: wi * 0.8,
          child: Center(
            child: CustomText(
              text:
                  AppStrings
                      .lmNtmknFromAlathwrOnResultsMtabqhLbhthkAwLlflatrAlmhddhYouCanTadylAlbhthAwTwsyaNtaqAlfltrhFindOnMoreFromAlntayj,
              fontSize: 14,
              textAlign: TextAlign.center,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
