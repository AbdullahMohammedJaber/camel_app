// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/features/seller/live/my_lives_screen.dart';
import 'package:camel_market/features/seller/live/root_live_seller.dart';
import 'package:camel_market/managment/root/root_cubit.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/feature_plan_type.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/features/seller/auction/auction_form_screen.dart';
import 'package:camel_market/features/seller/product/root_form_product_screen.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';

class QuickActionModel {
  final String title;
  final String icon;
  final VoidCallback onTap;

  QuickActionModel({
    required this.title,
    required this.icon,
    required this.onTap,
  });
}

class QuickActionButton extends StatelessWidget {
  final String title;
  final String icon;
  final VoidCallback onTap;

  const QuickActionButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(5),
        onTap: onTap,
        child: Ink(
          height: hi * 0.075,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(icon),
              SizedBox(width: 5),
              Flexible(
                child: CustomText(
                  text: title,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF3A2F23),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuickActionsSection extends StatelessWidget {
  const QuickActionsSection({super.key});

  Future<void> _openAfterFeaturePlansCheck(
    BuildContext context,
    Widget screen,
    int featureType,
  ) async {
    showBoatToast();
    try {
      final result = await UserCaseState().authUserCase.callGetFeaturePlans(
        featureType: featureType,
      );
      closeAllLoading();
      if (!context.mounted) return;

      result.handle(
        onSuccess: (data) {
          ToWithFade(context, screen);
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

  @override
  Widget build(BuildContext context) {
    final role = HelperAuth().getUser()!.data!.role;
    final isAdvertiser = role.isAdvertiserRole;
    final canManageLives = role.isStoreOwnerRole || role.isStableOwnerRole;
    final actions = [
      QuickActionModel(
        title: AppStrings.addProduct,
        icon: AppAssets.add,
        onTap: () {
          if (isAdvertiser) {
            _openAfterFeaturePlansCheck(
              context,
              ProductFormScreen.create(),
              FeaturePlanType.productAdvertisement,
            );
            return;
          }

          ToWithFade(context, ProductFormScreen.create());
        },
      ),
      if (isAdvertiser)
        QuickActionModel(
          title: AppStrings.manageMyProducts,
          icon: AppAssets.product,
          onTap: () {
            context.read<RootCubit>().onClickBottomIconSeller(1);
          },
        ),
      if (!isAdvertiser)
        QuickActionModel(
          title: AppStrings.liveLive,
          icon: AppAssets.live,
          onTap: () {
            _openAfterFeaturePlansCheck(
              context,
              SellerLiveFlowPage(),
              FeaturePlanType.liveStream,
            );
          },
        ),
      if (canManageLives)
        QuickActionModel(
          title: 'بثوثي المباشرة',
          icon: AppAssets.live,
          onTap: () {
            ToWithFade(context, const MyLivesScreen());
          },
        ),
      if (!isAdvertiser)
        QuickActionModel(
          title: AppStrings.inshaMzad,
          icon: AppAssets.auction,
          onTap: () {
            _openAfterFeaturePlansCheck(
              context,
              AuctionFormScreen(),
              FeaturePlanType.auction,
            );
          },
        ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: AppStrings.actionsQuick,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.black,
          ),

          const SizedBox(height: 16),

          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 10.0;
              final itemWidth = (constraints.maxWidth - spacing) / 2;

              return Wrap(
                spacing: spacing,
                runSpacing: 10,
                children:
                    actions.map((action) {
                      return SizedBox(
                        width: itemWidth,
                        child: QuickActionButton(
                          title: action.title,
                          icon: action.icon,
                          onTap: action.onTap,
                        ),
                      );
                    }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
