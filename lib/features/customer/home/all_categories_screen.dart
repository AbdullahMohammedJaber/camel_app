import 'package:flutter/material.dart';
import 'package:camel_market/features/shared/widgets/empty_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/customer/home/home_categories.dart';
import 'package:camel_market/features/seller/product/widget/category_circle_tile.dart';
import 'package:camel_market/managment/category/category_cubit.dart';
import 'package:camel_market/managment/category/category_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/widgets/error_screen.dart';

/// Every category, in a vertical 3-column grid of [CategoryCircleTile]
/// ("show all" of the home categories). Tapping one opens its products.
///
/// Has its own [CategoryCubit]: the app-wide one is reloaded and filtered by
/// the category dialogs.
class AllCategoriesScreen extends StatelessWidget {
  const AllCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CategoryCubit()..fetchCategories(refresh: true),
      child: const _AllCategoriesView(),
    );
  }
}

class _AllCategoriesView extends StatefulWidget {
  const _AllCategoriesView();

  @override
  State<_AllCategoriesView> createState() => _AllCategoriesViewState();
}

class _AllCategoriesViewState extends State<_AllCategoriesView> {
  final ScrollController _controller = ScrollController();

  static const int _columns = 3;
  static const double _spacing = 14;
  static const double _sidePadding = 16;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (_controller.position.pixels >=
          _controller.position.maxScrollExtent - 300) {
        context.read<CategoryCubit>().fetchCategories();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cellWidth =
        (width - _sidePadding * 2 - _spacing * (_columns - 1)) / _columns;
    final delegate = SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: _columns,
      mainAxisSpacing: _spacing,
      crossAxisSpacing: _spacing,
      mainAxisExtent: CategoryCircleTile.cellHeight(cellWidth),
    );

    return Scaffold(
      appBar: AppBar(toolbarHeight: 1),
      body: Column(
        children: [
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.01),
          arrowLift(context, AppStrings.homeCategories),
          const SizedBox(height: 16),
          Expanded(
            child: BlocBuilder<CategoryCubit, CategoryState>(
              builder: (context, state) {
                final cubit = context.read<CategoryCubit>();
                final status = state.categoryStatus;

                if (status == RequestStatus.loading ||
                    status == RequestStatus.initial) {
                  return Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(_sidePadding),
                      gridDelegate: delegate,
                      itemCount: 15,
                      itemBuilder:
                          (_, __) =>
                              CategoryTilePlaceholder(cellWidth: cellWidth),
                    ),
                  );
                }

                if (status == RequestStatus.failure &&
                    state.categories.isEmpty) {
                  return AppErrorWidget(
                    onRetry: () => cubit.fetchCategories(refresh: true),
                    title: AppStrings.error_try,
                  );
                }

                if (state.categories.isEmpty) {
                  return const EmptyState(
                    icon: Icons.category_outlined,
                    title: AppStrings.noDataCategories,
                    message: AppStrings.emptyListHint,
                  );
                }

                final count =
                    state.categories.length + (state.categoryHasMore ? 1 : 0);
                return RefreshIndicator(
                  onRefresh: () => cubit.fetchCategories(refresh: true),
                  child: GridView.builder(
                    controller: _controller,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      _sidePadding,
                      4,
                      _sidePadding,
                      24,
                    ),
                    gridDelegate: delegate,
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
                        onTap:
                            () =>
                                HomeCategories.openProducts(context, category),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
