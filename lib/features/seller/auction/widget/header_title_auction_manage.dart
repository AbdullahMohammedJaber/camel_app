// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/core/server/account_verification_check.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/feature_plan_type.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/features/seller/auction/auction_form_screen.dart';
import 'package:camel_market/util/constants/app_strings.dart';

Widget headerTitleAuctionManage(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomText(
          text: AppStrings.manageAuctions,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xff363D4E),
        ),
        GestureDetector(
          onTap: () {
            _openAuctionFormAfterFeaturePlansCheck(context);
          },
          child: Container(
            height: 40,

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: AppColors.primary.withOpacity(0.2),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  SvgPicture.asset(AppAssets.add, color: AppColors.primary),
                  SizedBox(width: 5),
                  CustomText(
                    text: AppStrings.addMzad,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Future<void> _openAuctionFormAfterFeaturePlansCheck(
  BuildContext context,
) async {
  showBoatToast();
  try {
    // 1) Account verification check (Auth/GetMyVerificationData).
    if (!await AccountVerificationCheck.ensureVerified()) return;

    // 2) Feature plans check.
    final result = await UserCaseState().authUserCase.callGetFeaturePlans(
      featureType: FeaturePlanType.auction,
    );
    closeAllLoading();
    if (!context.mounted) return;

    result.handle(
      onSuccess: (data) {
        ToWithFade(context, AuctionFormScreen());
      },
      onFailed: (message, code) {
        showMessage(message, value: false);
      },
      onNoInternet: () {
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  } catch (_) {
    closeAllLoading();
    showMessage(AppStrings.noInternet, value: false);
  }
}
