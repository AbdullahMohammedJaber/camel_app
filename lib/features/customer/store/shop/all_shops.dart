import 'package:flutter/material.dart';
import 'package:camel_market/features/shared/widgets/country_widgets.dart';
import 'package:camel_market/features/shared/widgets/empty_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/customer/store/shop/widget/shop_item.dart';
import 'package:camel_market/managment/customer/shop/shop_customer_cubit.dart';
import 'package:camel_market/managment/customer/shop/shop_customer_state.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/widgets/error_screen.dart';
import 'package:camel_market/util/widgets/grid_view_custom.dart';

class AllShopsScreen extends StatelessWidget {
  const AllShopsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ShopCustomerCubit()..fetchShops(refresh: true),
      child: const _AllShopsView(),
    );
  }
}

class _AllShopsView extends StatefulWidget {
  const _AllShopsView();

  @override
  State<_AllShopsView> createState() => _AllShopsViewState();
}

class _AllShopsViewState extends State<_AllShopsView> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_controller.hasClients) return;

    final position = _controller.position;
    if (position.pixels >= position.maxScrollExtent - 250) {
      context.read<ShopCustomerCubit>().loadMore();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  Future<void> _refresh() {
    return context.read<ShopCustomerCubit>().fetchShops(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 1),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          controller: _controller,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  SizedBox(height: hi * 0.01, width: double.infinity),
                  arrowLift(context, 'كل الأسواق'),
                  SizedBox(height: hi * 0.02),
                  const Divider(thickness: 2, color: AppColors.border),
                  const BrowsingCountryBanner(),
                  SizedBox(height: hi * 0.02),
                ],
              ),
            ),
            BlocBuilder<ShopCustomerCubit, ShopCustomerState>(
              builder: (context, state) {
                if (state.status == RequestStatus.loading &&
                    state.shops.isEmpty) {
                  return const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (state.status == RequestStatus.failure &&
                    state.shops.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppErrorWidget(
                      title: AppStrings.error_try,
                      message: state.error,
                      onRetry:
                          () => context.read<ShopCustomerCubit>().fetchShops(
                            refresh: true,
                          ),
                    ),
                  );
                }

                if (state.shops.isEmpty) {
                  return const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.storefront_outlined,
                      title: AppStrings.noDataShops,
                      message: AppStrings.emptyListHint,
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return ShopItem(
                        shop: state.shops[index],
                        width: double.infinity,
                      );
                    }, childCount: state.shops.length),
                    gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCountAndFixedHeight(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 10,
                          height: hi * 0.43,
                        ),
                  ),
                );
              },
            ),
            BlocBuilder<ShopCustomerCubit, ShopCustomerState>(
              buildWhen:
                  (previous, current) =>
                      previous.isLoadingMore != current.isLoadingMore ||
                      previous.hasMore != current.hasMore,
              builder: (context, state) {
                if (!state.isLoadingMore) {
                  return const SliverToBoxAdapter(child: SizedBox(height: 24));
                }

                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
