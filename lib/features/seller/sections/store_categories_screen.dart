import 'package:flutter/material.dart';
import 'package:camel_market/features/shared/widgets/empty_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/auth/feature_plan_response.dart';
import 'package:camel_market/core/data/response/category/category_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/seller/product/manage_product_screen.dart';
import 'package:camel_market/features/seller/product/widget/feature_plan_bottom_sheet.dart';
import 'package:camel_market/features/seller/wallet/wallet_screen.dart';
import 'package:camel_market/managment/seller/categories/store_categories_cubit.dart';
import 'package:camel_market/managment/seller/categories/store_categories_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/feature_plan_type.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/storge/feature_plans_storage.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

class OpenStoreCategoriesScreen extends StatelessWidget {
  const OpenStoreCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) =>
              StoreCategoriesCubit(hasActivePackage: true)
                ..fetchCategories(refresh: true),
      child: const _StoreCategoriesView(
        title: AppStrings.openCategories,
        isClosed: false,
      ),
    );
  }
}

class ClosedStoreCategoriesScreen extends StatelessWidget {
  const ClosedStoreCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) =>
              StoreCategoriesCubit(hasActivePackage: false)
                ..fetchCategories(refresh: true),
      child: const _StoreCategoriesView(
        title: AppStrings.closedCategories,
        isClosed: true,
      ),
    );
  }
}

class _StoreCategoriesView extends StatefulWidget {
  final String title;
  final bool isClosed;

  const _StoreCategoriesView({required this.title, required this.isClosed});

  @override
  State<_StoreCategoriesView> createState() => _StoreCategoriesViewState();
}

class _StoreCategoriesViewState extends State<_StoreCategoriesView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        context.read<StoreCategoriesCubit>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoreCategoriesCubit, StoreCategoriesState>(
      builder: (context, state) {
        final cubit = context.read<StoreCategoriesCubit>();

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 60,
            automaticallyImplyLeading: false,
            titleSpacing: 0,
            title: arrowLift(context, widget.title),
          ),
          body: RefreshIndicator(
            onRefresh: cubit.refresh,
            child: _buildBody(state),
          ),
        );
      },
    );
  }

  Widget _buildBody(StoreCategoriesState state) {
    if (state.status == RequestStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == RequestStatus.failure && state.categories.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 160),
          Center(
            child: CustomText(
              text: state.error ?? AppStrings.error_try,
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    if (state.categories.isEmpty) {
      return const EmptyState(
        icon: Icons.category_outlined,
        title: AppStrings.noNoAqsamCurrently,
        message: AppStrings.emptyListHint,
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 700 ? 3 : 2;

    return CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          sliver: SliverGrid.builder(
            itemCount: state.categories.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, index) {
              return _StoreCategoryItem(
                category: state.categories[index],
                index: index,
                isClosed: widget.isClosed,
              );
            },
          ),
        ),
        if (state.isLoadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}

class _StoreCategoryItem extends StatefulWidget {
  final Category category;
  final int index;
  final bool isClosed;

  const _StoreCategoryItem({
    required this.category,
    required this.index,
    required this.isClosed,
  });

  @override
  State<_StoreCategoryItem> createState() => _StoreCategoryItemState();
}

class _StoreCategoryItemState extends State<_StoreCategoryItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    final curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(curvedAnimation);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(curvedAnimation);

    Future.delayed(Duration(milliseconds: (widget.index % 8) * 55), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoryName = widget.category.categoryName?.trim() ?? '';

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: GestureDetector(
          onTap: widget.isClosed ? _openCategoryPackagePlans : _openProducts,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  PositionedDirectional(
                    top: -22,
                    end: -22,
                    child: Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.10),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: [
                              AppColors.primary,
                              AppColors.primary.withValues(alpha: 0.72),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.26),
                              blurRadius: 14,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.category_rounded,
                          color: AppColors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 14),
                      CustomText(
                        text:
                            categoryName.isEmpty
                                ? AppStrings.categoryWithoutName
                                : categoryName,
                        color: AppColors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  if (widget.isClosed) const _ClosedCategoryOverlay(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openProducts() {
    final categoryId = widget.category.id;
    if (categoryId == null) return;

    ToWithFade(context, ManageProductScreen(initialCategoryId: categoryId));
  }

  Future<void> _openCategoryPackagePlans() async {
    showBoatToast();
    try {
      final result = await UserCaseState().authUserCase.callGetFeaturePlans(
        featureType: FeaturePlanType.productPackage,
      );
      closeAllLoading();
      if (!mounted) return;

      result.handle(
        onSuccess: (_) async {
          final plans =
              FeaturePlansStorage.read(
                featureType: FeaturePlanType.productPackage,
              ).where((plan) => plan.isActive && plan.id != null).toList();

          if (plans.isEmpty) {
            showMessage(AppStrings.noCategoryPackagesAvailable, value: false);
            return;
          }

          final selectedPlan = await showModalBottomSheet<FeaturePlan>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder:
                (_) => FeaturePlanBottomSheet(
                  plans: plans,
                  costTitle: AppStrings.categoryPackageCost,
                ),
          );

          if (selectedPlan == null || !mounted) return;
          await _purchaseCategoryPackage(selectedPlan);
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
      if (!mounted) return;
      showMessage(AppStrings.noInternet, value: false);
    }
  }

  Future<void> _purchaseCategoryPackage(FeaturePlan selectedPlan) async {
    final planId = selectedPlan.id;
    final categoryId = widget.category.id;
    if (planId == null || categoryId == null) return;

    showBoatToast();
    try {
      final result = await UserCaseState().authUserCase
          .callPurchaseProductPackage(planId: planId, categoryId: categoryId);
      closeAllLoading();
      if (!mounted) return;

      result.handle(
        onSuccess: (data) {
          final message = data['message']?.toString();
          showMessage(
            message == null || message.isEmpty
                ? AppStrings.categoryPackagePurchased
                : message,
            value: true,
          );
          context.read<StoreCategoriesCubit>().refresh();
        },
        onFailed: (message, code) {
          showMessage(message, value: false);
          if (code == 400 ||
              code == 407 ||
              message.contains(AppStrings.balanceNotKafy)) {
            ToWithFade(context, const WalletScreen());
          }
        },
        onNoInternet: () {
          showMessage(AppStrings.noInternet, value: false);
        },
      );
    } catch (_) {
      closeAllLoading();
      if (!mounted) return;
      showMessage(AppStrings.noInternet, value: false);
    }
  }
}

class _ClosedCategoryOverlay extends StatelessWidget {
  const _ClosedCategoryOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: AppColors.black.withValues(alpha: 0.34),
        child: const Center(
          child: Icon(Icons.lock_rounded, color: AppColors.white, size: 42),
        ),
      ),
    );
  }
}
