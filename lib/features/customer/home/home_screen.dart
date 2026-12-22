import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/servise.dart';
import 'package:camel_market/managment/customer/auction/auction_customer_cubit.dart';
import 'package:camel_market/managment/customer/auction/auction_customer_state.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/country/country_service.dart';
import 'package:camel_market/managment/customer/product/product_customer_cubit.dart';
import 'package:camel_market/managment/customer/shop/shop_customer_cubit.dart';

import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/features/customer/home/best_shops.dart';
import 'package:camel_market/features/customer/home/home_categories.dart';
import 'package:camel_market/managment/category/category_cubit.dart';
import 'package:camel_market/features/customer/home/item_title_bar.dart';
import 'package:camel_market/features/customer/home/last_auctions.dart';
import 'package:camel_market/features/customer/home/last_live_auction.dart';
import 'package:camel_market/features/customer/home/new_product.dart';
import 'package:camel_market/features/customer/home/random_ad_popup.dart';
import 'package:camel_market/features/shared/widgets/country_widgets.dart';
import 'package:camel_market/features/shared/widgets/subscription_access_gate.dart';
import 'package:camel_market/main.dart';

class HomeScreenCustomer extends StatefulWidget {
  const HomeScreenCustomer({super.key});

  @override
  State<HomeScreenCustomer> createState() => _HomeScreenCustomerState();
}

class _HomeScreenCustomerState extends State<HomeScreenCustomer> {
  bool _initialized = false;
  bool _randomAdRequested = false;
  bool _isShowingRandomAd = false;

  /// For the categories section only: the app-wide [CategoryCubit] is
  /// reloaded (and filtered) by the category dialogs.
  final CategoryCubit _categoryCubit = CategoryCubit();

  @override
  void initState() {
    super.initState();
    CountryService.instance.browsingRevision.addListener(_onCountryChanged);
  }

  @override
  void dispose() {
    CountryService.instance.browsingRevision.removeListener(_onCountryChanged);
    _categoryCubit.close();
    super.dispose();
  }

  /// Another country picked on the chip (or back to the user's own):
  /// every row is reloaded for it.
  void _onCountryChanged() {
    if (!mounted || !_initialized) return;
    _loadData(refresh: true);
  }

  Future<void> _loadData({bool refresh = false}) async {
    if (_initialized && !refresh) return;
    _initialized = true;

    await Future.wait([
      _categoryCubit.fetchCategories(refresh: true),
      // Same filter as LastAuctions: the home row lists active auctions only.
      context.read<AuctionCustomerCubit>().fetchAuctions(
        refresh: true,
        overrideStatus: AuctionStatus.active,
      ),
      context.read<ProductCustomerCubit>().fetchProducts(refresh: true),
      context.read<ShopCustomerCubit>().fetchShops(refresh: true),
      context.read<AuctionCustomerCubit>().fetchLiveAuctions(refresh: true),
      if (!_randomAdRequested && !refresh) _fetchAndShowRandomAd(),
    ]);
  }

  Future<void> _onRefresh() async {
    await _loadData(refresh: true);
  }

  Future<void> _fetchAndShowRandomAd() async {
    _randomAdRequested = true;

    final result = await DioClient().request<Map<String, dynamic>>(
      path: ApiService.randomAd,
      method: 'GET',
    );

    if (!mounted ||
        !result.isSuccess ||
        result.data == null ||
        result.data!['success'] != true) {
      return;
    }

    final ad = _CustomerHomeRandomAd.fromJson(result.data!['data']);
    if (!ad.canShow || _isShowingRandomAd) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isShowingRandomAd) return;
      unawaited(_showRandomAdPopup(ad));
    });
  }

  Future<void> _showRandomAdPopup(_CustomerHomeRandomAd ad) async {
    _isShowingRandomAd = true;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder:
          (_) => RandomAdPopup(
            imageUrl: AppAssets.parseImageUrl(ad.image),
            timeShow: ad.timeShow,
            title: ad.title,
          ),
    );

    _isShowingRandomAd = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 1),
      body: SubscriptionAccessGate(
        onAllowed: _loadData,
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                SizedBox(height: hi * 0.02),

                ItemTitleBar(),

                if (HelperAuth().getLogin())
                  Divider(color: AppColors.border, thickness: 1),

                const BrowsingCountryBanner(),

                SizedBox(height: hi * 0.03),

                BlocProvider.value(
                  value: _categoryCubit,
                  child: const HomeCategories(),
                ),

                SizedBox(height: hi * 0.03),

                LastAuctions(),

                if (HelperAuth().getLogin())
                  Column(
                    children: [SizedBox(height: hi * 0.03), LastLiveAuctions()],
                  ),
                SizedBox(height: hi * 0.03),
                BestShops(),

                SizedBox(height: hi * 0.03),

                NewProduct(),

                SizedBox(height: hi * 0.03),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomerHomeRandomAd {
  final int? id;
  final String title;
  final String image;
  final int status;
  final int type;
  final int timeShow;

  const _CustomerHomeRandomAd({
    required this.id,
    required this.title,
    required this.image,
    required this.status,
    required this.type,
    required this.timeShow,
  });

  bool get canShow => image.trim().isNotEmpty && timeShow > 0;

  factory _CustomerHomeRandomAd.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const _CustomerHomeRandomAd(
        id: null,
        title: '',
        image: '',
        status: 0,
        type: 0,
        timeShow: 0,
      );
    }

    return _CustomerHomeRandomAd(
      id: _toInt(json['id']),
      title: json['title']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      status: _toInt(json['status']) ?? 0,
      type: _toInt(json['type']) ?? 0,
      timeShow: _toInt(json['time_Show'] ?? json['timeShow']) ?? 0,
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
