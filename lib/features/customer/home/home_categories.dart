import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';

import 'package:camel_market/core/data/response/category/category_response.dart';
import 'package:camel_market/features/customer/home/all_categories_screen.dart';
import 'package:camel_market/features/customer/store/product/all_product_screen.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/features/seller/product/widget/category_circle_tile.dart';
import 'package:camel_market/managment/category/category_cubit.dart';
import 'package:camel_market/managment/category/category_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

/// The categories at the top of the customer home: two rows of
/// [CategoryCircleTile] (the same tile as the publish-product picker) that
/// scroll sideways. Tapping one opens the products of that category.
///
/// Reads the [CategoryCubit] above it, which the home screen creates for this
/// section alone: the app-wide one is reloaded by [CategoryDialog].
class HomeCategories extends StatefulWidget {
  const HomeCategories({super.key});

  /// Opens the products of [category] (here and in [AllCategoriesScreen]).
  static void openProducts(BuildContext context, Category category) {
    final id = category.id;
    if (id == null) return;
    ToWithFade(
      context,
      AllProductScreen(initialCategoryId: id, title: category.categoryName),
    );
  }

  @override
  State<HomeCategories> createState() => _HomeCategoriesState();
}

class _HomeCategoriesState extends State<HomeCategories> {
  final ScrollController _controller = ScrollController();

  static const double _spacing = 10;
  static const double _sidePadding = 12;

  /// Columns visible at once; the fraction hints that the rows scroll.
  static const double _visibleColumns = 4.4;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (_controller.position.pixels >=
          _controller.position.maxScrollExtent - 200) {
        context.read<CategoryCubit>().fetchCategories();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(Category category) =>
      HomeCategories.openProducts(context, category);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cellWidth =
        (width - _sidePadding - _spacing * (_visibleColumns - 1)) /
        _visibleColumns;
    final cellHeight = CategoryCircleTile.cellHeight(cellWidth);
    final height = cellHeight * 2 + _spacing;

    return BlocBuilder<CategoryCubit, CategoryState>(
      builder: (context, state) {
        final loading =
            state.categoryStatus == RequestStatus.loading ||
            state.categoryStatus == RequestStatus.initial;

        // Nothing to show: keep the home clean rather than an empty block.
        if (!loading && state.categories.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CustomText(
                    text: AppStrings.homeCategories,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff363D4E),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap:
                        () => ToWithFade(context, const AllCategoriesScreen()),
                    child: Row(
                      children: [
                        const CustomText(
                          text: AppStrings.showAll,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: Center(child: SvgPicture.asset(AppAssets.go)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: height,
              child: loading ? _shimmer(cellWidth) : _grid(state, cellWidth),
            ),
          ],
        );
      },
    );
  }

  Widget _grid(CategoryState state, double cellWidth) {
    final count = state.categories.length + (state.categoryHasMore ? 1 : 0);
    return GridView.builder(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsetsDirectional.only(
        start: _sidePadding,
        end: _sidePadding,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: _spacing,
        crossAxisSpacing: _spacing,
        mainAxisExtent: cellWidth,
      ),
      itemCount: count,
      itemBuilder: (context, index) {
        if (index >= state.categories.length) {
          return const Center(
            child: SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        final category = state.categories[index];
        return CategoryCircleTile(
          title: category.categoryName ?? '',
          image: category.image,
          onTap: () => _open(category),
        );
      },
    );
  }

  Widget _shimmer(double cellWidth) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: GridView.builder(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.only(start: _sidePadding),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: _spacing,
          crossAxisSpacing: _spacing,
          mainAxisExtent: cellWidth,
        ),
        itemCount: 10,
        itemBuilder: (_, __) => CategoryTilePlaceholder(cellWidth: cellWidth),
      ),
    );
  }
}

/// The shape of a [CategoryCircleTile] while the categories load. Put it
/// inside a [Shimmer].
class CategoryTilePlaceholder extends StatelessWidget {
  const CategoryTilePlaceholder({super.key, required this.cellWidth});

  final double cellWidth;

  @override
  Widget build(BuildContext context) {
    final diameter = cellWidth * 0.86;
    return Column(
      children: [
        Container(
          width: diameter,
          height: diameter,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: cellWidth * 0.7,
          height: 10,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}
