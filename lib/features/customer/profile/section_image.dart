import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/features/customer/profile/edit_customer_profile_screen.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_cubit.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_state.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class SectionImage extends StatelessWidget {
  const SectionImage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerProfileCubit, CustomerProfileState>(
      builder: (context, state) {
        if (state.profileStatus == RequestStatus.loading) {
          return const _SectionImageLoading();
        }

        final data = state.profileResponse?.data;
        final name = _value(data?.fullName) ?? '';
        final imageUrl = _profileImageUrl(data?.profileImage);

        return _CustomerProfileHeader(name: name, imageUrl: imageUrl);
      },
    );
  }

  static String? _value(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }

  static String? _profileImageUrl(dynamic value) {
    final image = _value(value);
    if (image == null) return null;
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }
    return AppAssets.parseImageUrl(image);
  }
}

class _CustomerProfileHeader extends StatelessWidget {
  final String name;
  final String? imageUrl;

  const _CustomerProfileHeader({required this.name, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.sizeOf(context).width;
        final availableWidth =
            constraints.maxWidth.isFinite ? constraints.maxWidth : screenWidth;
        final horizontalMargin = availableWidth < 360 ? 12.0 : 16.0;
        final avatarSize = (availableWidth * 0.26).clamp(78.0, 112.0);
        final cardHeight = (avatarSize * 2).clamp(96.0, 124.0);
        final topSpace = avatarSize * 0.1;
        final sectionHeight = topSpace + avatarSize + (cardHeight * 0.70);
        final editButtonSize = (avatarSize * 0.3).clamp(28.0, 34.0);

        return Container(
          margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
          height: sectionHeight,
          width: double.infinity,
          color: Colors.transparent,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: cardHeight,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.transparent,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: 14,
                      end: 14,
                      top: avatarSize * 0.34,
                      bottom: (cardHeight * 0.12).clamp(8.0, 12.0),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Flexible(
                              child: CustomText(
                                text: AppStrings.helloValue(name),
                                fontSize: availableWidth < 360 ? 15 : 18,
                                fontWeight: FontWeight.w400,
                                color: AppColors.black,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                final data =
                                    context
                                        .read<CustomerProfileCubit>()
                                        .state
                                        .profileResponse
                                        ?.data;
                                if (data == null) return;
                                ToWithFade(
                                  context,
                                  EditCustomerProfileScreen(data: data),
                                );
                              },
                              child: SizedBox(
                                height: editButtonSize,
                                width: editButtonSize,
                                child: Center(
                                  child: SvgPicture.asset(
                                    AppAssets.edit,
                                    width: editButtonSize * 0.58,
                                    height: editButtonSize * 0.58,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: topSpace,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    width: avatarSize,
                    height: avatarSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          spreadRadius: 2,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child:
                          imageUrl == null
                              ? _ProfilePlaceholder(size: avatarSize)
                              : Image.network(
                                imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (context, error, stackTrace) =>
                                        _ProfilePlaceholder(size: avatarSize),
                              ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfilePlaceholder extends StatelessWidget {
  final double size;

  const _ProfilePlaceholder({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[200],
      child: Icon(Icons.person, size: size * 0.58, color: Colors.grey[400]),
    );
  }
}

class _SectionImageLoading extends StatelessWidget {
  const _SectionImageLoading();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.sizeOf(context).width;
        final availableWidth =
            constraints.maxWidth.isFinite ? constraints.maxWidth : screenWidth;
        final horizontalMargin = availableWidth < 360 ? 12.0 : 16.0;
        final avatarSize = (availableWidth * 0.26).clamp(78.0, 112.0);
        final cardHeight = (avatarSize * 2).clamp(96.0, 124.0);
        final topSpace = avatarSize * 0.1;
        final sectionHeight = topSpace + avatarSize + (cardHeight * 0.70);

        return Container(
          margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
          height: sectionHeight,
          width: double.infinity,
          color: Colors.transparent,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: cardHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.transparent,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(top: avatarSize * 0.42),
                    child: const Center(
                      child: SizedBox(
                        width: 150,
                        height: 18,
                        child: _LoadingBox(),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: topSpace,
                child: Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white,
                    border: Border.all(color: AppColors.white, width: 3),
                  ),
                  child: const ClipOval(child: _LoadingBox()),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LoadingBox extends StatelessWidget {
  const _LoadingBox();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFE9E9E9),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
