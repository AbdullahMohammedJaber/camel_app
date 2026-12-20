import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/product/product_customer_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/managment/customer/product/filter_customer_product_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class ProductFilterCustomerCubit extends Cubit<ProductFilterCustomerState> {
  ProductFilterCustomerCubit() : super(const ProductFilterCustomerState());

  int _page = 1;
  bool _loading = false;

  /// Bumped by [resetSilently]: a request started before it is dropped.
  int _generation = 0;
  Timer? _debounce;

  final List<ProductCustomer> _products = [];

  /// ================= FETCH =================
  Future<void> fetchProducts({bool refresh = false}) async {
    if (_loading) return;

    /// ================= REFRESH =================
    if (refresh) {
      _page = 1;
      _products.clear();

      emit(
        state.copyWith(
          isLoading: true,
          isLoadingMore: false,
          hasMore: true,
          error: null,
        ),
      );
    } else {
      if (!state.hasMore) return;

      emit(state.copyWith(isLoadingMore: true));
    }

    _loading = true;

    /// ================= FILTER PARAM =================
    final filter = {
      "PageNumber": _page,

      if (state.search.isNotEmpty) "Search": state.search,
      if (state.categoryId != null) "Category_Id": state.categoryId,
      if (state.minPrice != null) "MinPrice": state.minPrice,
      if (state.maxPrice != null) "MaxPrice": state.maxPrice,
    };

    final generation = _generation;
    final result = await UserCaseState()
        .productCustomerUsercase
        .productCustomerRepoImpl
        .getProducts(quary: filter);

    if (generation != _generation || isClosed) return;

    result.handle(
      onSuccess: (data) {
        final items = data.data?.items ?? [];

        _products.addAll(items);

        final currentPage = data.data?.pageNumber ?? _page;
        final totalPages = data.data?.totalPages ?? _page;

        final hasMore = currentPage < totalPages;

        if (hasMore) _page++;

        emit(
          state.copyWith(
            isLoading: false,
            isLoadingMore: false,
            products: List.from(_products),
            hasMore: hasMore,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            isLoading: false,
            isLoadingMore: false,
            error: message,
          ),
        );
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            isLoading: false,
            isLoadingMore: false,
            error: AppStrings.noExistsAtsalBalantrnt,
          ),
        );
      },
    );

    _loading = false;
  }

  /// ================= SEARCH =================
  void onSearch(String value) {
    emit(state.copyWith(search: value));

    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      fetchProducts(refresh: true);
    });
  }

  /// ================= APPLY FILTER =================
  void applyFilter({int? categoryId, double? minPrice, double? maxPrice}) {
    emit(
      state.copyWith(
        categoryId: categoryId,
        minPrice: minPrice,
        maxPrice: maxPrice,
      ),
    );

    fetchProducts(refresh: true);
  }

  /// ================= ONE CATEGORY =================
  /// Starts over with only [categoryId] as the filter (a category tapped on
  /// the home screen).
  void applyCategoryFilter(int categoryId) {
    _debounce?.cancel();
    emit(ProductFilterCustomerState(categoryId: categoryId));
    fetchProducts(refresh: true);
  }

  /// Drops every filter and the list without fetching, so a category opened
  /// from the home screen doesn't stay applied on the next visit.
  void resetSilently() {
    _debounce?.cancel();
    _generation++;
    _loading = false;
    _page = 1;
    _products.clear();
    emit(const ProductFilterCustomerState());
  }

  /// ================= CLEAR FILTER =================
  void clearFilter() {
    emit(state.deleteFilter());

    fetchProducts(refresh: true);
  }

  /// ================= RESET ALL =================
  void resetAll() {
    _debounce?.cancel();
    _page = 1;
    _products.clear();

    emit(const ProductFilterCustomerState());

    fetchProducts(refresh: true);
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
