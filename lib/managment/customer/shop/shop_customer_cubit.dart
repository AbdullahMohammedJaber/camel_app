import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/auction/auction_customer_response.dart';
import 'package:camel_market/core/data/response/product/product_customer_response.dart';
import 'package:camel_market/core/data/response/shop/details_shop_response.dart';
import 'package:camel_market/core/data/response/shop/shop_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/managment/customer/shop/shop_customer_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';

class ShopCustomerCubit extends Cubit<ShopCustomerState> {
  ShopCustomerCubit() : super(ShopCustomerState());

  static const int _pageSize = 10;

  int _page = 1;
  final List<ShopItemRes> _shops = [];
  bool _hasMore = true;
  bool _loading = false;

  int _storeProductsPage = 1;
  final List<ProductCustomer> _storeProducts = [];
  bool _storeProductsHasMore = true;
  bool _storeProductsLoading = false;

  int _storeAuctionsPage = 1;
  final List<AuctionCustomer> _storeAuctions = [];
  bool _storeAuctionsHasMore = true;
  bool _storeAuctionsLoading = false;

  Future<void> fetchShops({bool refresh = false}) async {
    if (_loading) return;

    if (refresh) {
      _page = 1;
      _shops.clear();
      _hasMore = true;

      emit(
        state.copyWith(
          status: RequestStatus.loading,
          error: null,
          hasMore: true,
        ),
      );
    } else {
      if (!_hasMore) return;

      emit(state.copyWith(isLoadingMore: true));
    }

    _loading = true;

    final result = await UserCaseState().shopUseCase.getShops(
      query: {'PageNumber': _page, 'PageSize': _pageSize},
    );

    result.handle(
      onSuccess: (data) {
        final items = data.items ?? [];

        _shops.addAll(items);

        final current = data.pageNumber ?? _page;
        final totalPages = data.totalPages;
        final totalCount = data.totalCount;

        if (totalPages != null) {
          _hasMore = current < totalPages;
        } else if (totalCount != null) {
          _hasMore = _shops.length < totalCount;
        } else {
          _hasMore = items.length >= _pageSize;
        }

        _page = current + 1;

        emit(
          state.copyWith(
            status: RequestStatus.success,
            shops: List.from(_shops),
            hasMore: _hasMore,
            isLoadingMore: false,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            status: RequestStatus.failure,
            error: AppStrings.error_try,
            isLoadingMore: false,
          ),
        );
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            status: RequestStatus.failure,
            error: AppStrings.noInternet,
            isLoadingMore: false,
          ),
        );
      },
    );

    _loading = false;
  }

  void loadMore() {
    fetchShops();
  }

  Future<void> fetchShopDetails(String userId) async {
    emit(
      state.copyWith(
        detailsStatus: RequestStatus.loading,
        clearDetailsError: true,
      ),
    );

    final result = await UserCaseState().shopUseCase.getShopDetails(
      sellerId: userId,
    );

    result.handle(
      onSuccess: (data) {
        emit(
          state.copyWith(
            detailsStatus: RequestStatus.success,
            shopDetails: ShopDetailsResponse.fromJson(data),
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            detailsStatus: RequestStatus.failure,
            detailsError: AppStrings.error_try,
          ),
        );
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            detailsStatus: RequestStatus.failure,
            detailsError: AppStrings.noInternet,
          ),
        );
      },
    );
  }

  Future<void> fetchStoreProducts({
    required String userId,
    bool refresh = false,
  }) async {
    if (_storeProductsLoading) return;

    if (refresh) {
      _storeProductsPage = 1;
      _storeProducts.clear();
      _storeProductsHasMore = true;

      emit(
        state.copyWith(
          storeProductsStatus: RequestStatus.loading,
          storeProductsHasMore: true,
          clearStoreProductsError: true,
        ),
      );
    } else {
      if (!_storeProductsHasMore) return;

      emit(
        state.copyWith(
          storeProductsLoadingMore: true,
          clearStoreProductsError: true,
        ),
      );
    }

    _storeProductsLoading = true;

    final result = await UserCaseState().productCustomerUsercase
        .callGetProducts(
          query: {
            'UserId': userId,
            'PageNumber': _storeProductsPage,
            'PageSize': _pageSize,
          },
        );

    result.handle(
      onSuccess: (data) {
        final items = data.data?.items ?? <ProductCustomer>[];
        _storeProducts.addAll(items);

        final current = (data.data?.pageNumber ?? _storeProductsPage).toInt();
        final totalPages = data.data?.totalPages?.toInt();
        final totalCount = data.data?.totalCount?.toInt();

        if (totalPages != null) {
          _storeProductsHasMore = current < totalPages;
        } else if (totalCount != null) {
          _storeProductsHasMore = _storeProducts.length < totalCount;
        } else {
          _storeProductsHasMore = items.length >= _pageSize;
        }

        _storeProductsPage = current + 1;

        emit(
          state.copyWith(
            storeProductsStatus: RequestStatus.success,
            storeProducts: List<ProductCustomer>.from(_storeProducts),
            storeProductsHasMore: _storeProductsHasMore,
            storeProductsLoadingMore: false,
            clearStoreProductsError: true,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            storeProductsStatus: RequestStatus.failure,
            storeProductsError:
                message.isNotEmpty ? message : AppStrings.error_try,
            storeProductsLoadingMore: false,
          ),
        );
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            storeProductsStatus: RequestStatus.failure,
            storeProductsError: AppStrings.noInternet,
            storeProductsLoadingMore: false,
          ),
        );
      },
    );

    _storeProductsLoading = false;
  }

  Future<void> fetchStoreAuctions({
    required String userId,
    bool refresh = false,
  }) async {
    if (_storeAuctionsLoading) return;

    if (refresh) {
      _storeAuctionsPage = 1;
      _storeAuctions.clear();
      _storeAuctionsHasMore = true;

      emit(
        state.copyWith(
          storeAuctionsStatus: RequestStatus.loading,
          storeAuctionsHasMore: true,
          clearStoreAuctionsError: true,
        ),
      );
    } else {
      if (!_storeAuctionsHasMore) return;

      emit(
        state.copyWith(
          storeAuctionsLoadingMore: true,
          clearStoreAuctionsError: true,
        ),
      );
    }

    _storeAuctionsLoading = true;

    final result = await UserCaseState().auctionCustomerUserCase
        .callGetAuctions(
          query: {
            'UserId': userId,
            'PageNumber': _storeAuctionsPage,
            'PageSize': _pageSize,
          },
        );

    result.handle(
      onSuccess: (data) {
        final items = data.data?.items ?? <AuctionCustomer>[];
        _storeAuctions.addAll(items);

        final current = (data.data?.pageNumber ?? _storeAuctionsPage).toInt();
        final totalPages = data.data?.totalPages?.toInt();
        final totalCount = data.data?.totalCount?.toInt();

        if (totalPages != null) {
          _storeAuctionsHasMore = current < totalPages;
        } else if (totalCount != null) {
          _storeAuctionsHasMore = _storeAuctions.length < totalCount;
        } else {
          _storeAuctionsHasMore = items.length >= _pageSize;
        }

        _storeAuctionsPage = current + 1;

        emit(
          state.copyWith(
            storeAuctionsStatus: RequestStatus.success,
            storeAuctions: List<AuctionCustomer>.from(_storeAuctions),
            storeAuctionsHasMore: _storeAuctionsHasMore,
            storeAuctionsLoadingMore: false,
            clearStoreAuctionsError: true,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            storeAuctionsStatus: RequestStatus.failure,
            storeAuctionsError:
                message.isNotEmpty ? message : AppStrings.error_try,
            storeAuctionsLoadingMore: false,
          ),
        );
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            storeAuctionsStatus: RequestStatus.failure,
            storeAuctionsError: AppStrings.noInternet,
            storeAuctionsLoadingMore: false,
          ),
        );
      },
    );

    _storeAuctionsLoading = false;
  }

  Future<void> refresh() async {
    await fetchShops(refresh: true);
  }
}
