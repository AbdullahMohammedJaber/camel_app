import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/category/category_response.dart';
import 'package:camel_market/features/seller/product/widget/category_circle_tile.dart';
import 'package:camel_market/features/seller/product/widget/category_option_tile.dart';
import 'package:camel_market/managment/category/category_cubit.dart';
import 'package:camel_market/managment/category/category_state.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class CategoryDialog extends StatefulWidget {
  final Function(Category category) onSelected;
  final bool? hasActivePackage;

  /// Shows the categories as a grid of icons in black-bordered circles (the
  /// publish-product screen) instead of a list of names.
  final bool circleGrid;

  /// The category already chosen, marked in the circle grid.
  final int? selectedId;

  const CategoryDialog({
    super.key,
    required this.onSelected,
    this.hasActivePackage,
    this.circleGrid = false,
    this.selectedId,
  });

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  late final CategoryCubit cubit;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    cubit = context.read<CategoryCubit>();

    cubit.fetchCategories(
      refresh: true,
      hasActivePackage: widget.hasActivePackage,
    );

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      cubit.fetchCategories(hasActivePackage: widget.hasActivePackage);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(context),

            const SizedBox(height: 20),

            BlocBuilder<CategoryCubit, CategoryState>(
              builder: (context, state) {
                if (state.categoryStatus == RequestStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (widget.hasActivePackage == true &&
                    state.categoryStatus == RequestStatus.success &&
                    state.categories.isEmpty &&
                    !state.categoryHasMore) {
                  return _emptyOpenCategories();
                }

                if (widget.circleGrid) return _circleGrid(state);

                return SizedBox(
                  height: 300,
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount:
                        state.categories.length +
                        (state.categoryHasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < state.categories.length) {
                        final category = state.categories[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: CategoryOptionTile(
                            title: category.categoryName ?? '',
                            isSelected: false,
                            onTap: () {
                              widget.onSelected(category);
                              Navigator.pop(context);
                            },
                          ),
                        );
                      }

                      return const Padding(
                        padding: EdgeInsets.all(10),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleGrid(CategoryState state) {
    const columns = 3;
    const spacing = 12.0;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.58;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: GridView.builder(
            controller: _scrollController,
            shrinkWrap: true,
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 10,
              crossAxisSpacing: spacing,
              mainAxisExtent: CategoryCircleTile.cellHeight(cellWidth),
            ),
            itemCount:
                state.categories.length + (state.categoryHasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= state.categories.length) {
                return const Center(child: CircularProgressIndicator());
              }
              final category = state.categories[index];
              return CategoryCircleTile(
                title: category.categoryName ?? '',
                image: category.image,
                isSelected:
                    widget.selectedId != null &&
                    category.id == widget.selectedId,
                onTap: () {
                  widget.onSelected(category);
                  Navigator.pop(context);
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _emptyOpenCategories() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFD58A)),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline_rounded, size: 40, color: Color(0xFFE29B00)),
          SizedBox(height: 12),
          Text(
            AppStrings.noOpenCategoriesTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF232323),
            ),
          ),
          SizedBox(height: 8),
          Text(
            AppStrings.noOpenCategoriesMessage,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Color(0xFF7C7C7C)),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.selectCategory,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF232323),
                ),
              ),
              SizedBox(height: 4),
              Text(
                AppStrings.chooseCategorySuitableLmntjk,
                style: TextStyle(fontSize: 14, color: Color(0xFF7C7C7C)),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    );
  }
}
