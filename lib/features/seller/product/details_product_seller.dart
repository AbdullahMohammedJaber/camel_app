// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/features/seller/product/widget/menue_widget.dart';
import 'package:camel_market/features/seller/product/widget/shimmer_details_product.dart';
import 'package:camel_market/features/seller/product/widget/show_image_list.dart';
import 'package:camel_market/managment/seller/home/home_seller_cubit.dart';
import 'package:camel_market/managment/seller/home/home_seller_state.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/features/customer/auction/widget/description_section.dart';
import 'package:camel_market/features/customer/auction/widget/title_section.dart';
import 'package:camel_market/features/customer/store/product/widget/analyze_product.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/widgets/error_screen.dart';

class DetailsProductSeller extends StatefulWidget {
  final dynamic id;
  const DetailsProductSeller({super.key, required this.id});

  @override
  State<DetailsProductSeller> createState() => _DetailsProductSellerState();
}

class _DetailsProductSellerState extends State<DetailsProductSeller> {
  final GlobalKey menuKey = GlobalKey();
  @override
  void initState() {
    context.read<HomeSellerCubit>().detailsProduct(widget.id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeSellerCubit, HomeSellerState>(
      builder: (context, state) {
        if (state.detailsProductStatus == RequestStatus.loading) {
          return ProductDetailsShimmer();
        } else if (state.detailsProductStatus == RequestStatus.failure) {
          return AppErrorWidget(
            onRetry: () {
              context.read<HomeSellerCubit>().detailsProduct(widget.id);
            },
            title: state.error,
          );
        }
        return Scaffold(
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: hi * 0.3,
                pinned: true,
                stretch: true,
                backgroundColor: Colors.white,
                elevation: 0,
                automaticallyImplyLeading: false,
                leadingWidth: 64,
                leading: _buildAppBarIcon(
                  onTap: () => Navigator.pop(context),
                  child: SvgPicture.asset(
                    AppAssets.arrowLeft,
                    color: AppColors.white,
                  ),
                ),

                title: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: 0.0,
                  child: CustomText(
                    text: state.detailsProduct!.data!.name!,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),

                actions: [
                  _buildAppBarIcon(
                    key: menuKey,
                    onTap:
                        () => showProductMenu(
                          context,
                          menuKey,
                          state.detailsProduct!.data!,
                        ),
                    child: SvgPicture.asset(
                      AppAssets.more,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [
                    StretchMode.zoomBackground,
                    StretchMode.blurBackground,
                  ],
                  background: ProductImagesSlider(
                    images:
                        state.detailsProduct!.data!.images!
                            .map(
                              (element) =>
                                  AppAssets.parseImageUrl(element.imageName!),
                            )
                            .toList(),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _buildContent(state)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBarIcon({
    required VoidCallback onTap,
    required Widget child,
    Key? key,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: AppColors.black.withOpacity(0.45),
            shape: BoxShape.circle,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }

  Widget _buildContent(HomeSellerState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: hi * 0.02),
          buildTitleRow(
            address: state.detailsProduct!.data!.address!,
            name: state.detailsProduct!.data!.name!,
          ),
          SizedBox(height: hi * 0.02),
          buildDescription(des: state.detailsProduct!.data!.description!),
          SizedBox(height: hi * 0.02),
          anlayzeProductSeller(state),
          SizedBox(height: hi * 0.05),
        ],
      ),
    );
  }
}
