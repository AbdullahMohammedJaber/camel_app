import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/core/server/account_verification_check.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/feature_plan_type.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/features/seller/product/root_form_product_screen.dart';
import 'package:camel_market/util/constants/app_strings.dart';

Widget headerTitleManage(BuildContext context, {bool showBackButton = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (showBackButton) ...[
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Center(child: SvgPicture.asset(AppAssets.arrowLeft)),
                ),
              ),
              const SizedBox(width: 10),
            ],
            const CustomText(
              text: AppStrings.manageProducts,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xff363D4E),
            ),
          ],
        ),
        GestureDetector(
          onTap: () => _openProductFormAfterFeaturePlansCheck(context),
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
                    text: AppStrings.addProduct,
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

Future<void> _openProductFormAfterFeaturePlansCheck(
  BuildContext context,
) async {
  // Load the product-advertisement plans (saved to FeaturePlansStorage), then
  // open the form; the plan is chosen on publish. Customers (buyers) must have
  // a verified account first, like sellers creating an auction: the check opens
  // the verification wizard, the payment or the status screen as needed.
  final isCustomer = HelperAuth().getUser()?.data?.role.isCustomerRole ?? false;
  showBoatToast();
  try {
    if (isCustomer && !await AccountVerificationCheck.ensureVerified()) {
      // ensureVerified closes the loading itself when it returns false.
      return;
    }

    final result = await UserCaseState().authUserCase.callGetFeaturePlans(
      featureType: FeaturePlanType.productAdvertisement,
    );
    closeAllLoading();
    if (!context.mounted) return;

    result.handle(
      onSuccess: (data) {
        ToWithFade(context, ProductFormScreen.create());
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
