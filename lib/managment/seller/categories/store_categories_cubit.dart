import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/category/category_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/managment/seller/categories/store_categories_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';

class StoreCategoriesCubit extends Cubit<StoreCategoriesState> {
  final bool hasActivePackage;

  StoreCategoriesCubit({required this.hasActivePackage})
    : super(StoreCategoriesState.initial());

  int _page = 1;
  final List<Category> _categories = [];
  bool _hasMore = true;
  bool _isLoading = false;

  Future<void> fetchCategories({bool refresh = false}) async {
    if (_isLoading) return;

    if (refresh) {
      _page = 1;
      _hasMore = true;
      _categories.clear();
      emit(
        state.copyWith(
          status: RequestStatus.loading,
          hasMore: true,
          isLoadingMore: false,
          clearError: true,
        ),
      );
    }

    if (!_hasMore) return;

    _isLoading = true;

    if (!refresh && _categories.isNotEmpty) {
      emit(state.copyWith(isLoadingMore: true, clearError: true));
    }

    final result = await UserCaseState().categoryUserCase
        .getOpeningClosingCategories(
          hasActivePackage: hasActivePackage,
          page: _page,
        );

    result.handle(
      onSuccess: (data) {
        final items = data.data?.items ?? [];
        _categories.addAll(items);

        final currentPage = data.data?.pageNumber ?? _page;
        final totalPages = data.data?.totalPages ?? _page;

        _hasMore = currentPage < totalPages;
        if (_hasMore) _page++;

        emit(
          state.copyWith(
            status: RequestStatus.success,
            categories: List.from(_categories),
            hasMore: _hasMore,
            isLoadingMore: false,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            status: RequestStatus.failure,
            error: message.isNotEmpty ? message : AppStrings.error_try,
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

    _isLoading = false;
  }

  Future<void> refresh() {
    return fetchCategories(refresh: true);
  }

  void loadMore() {
    fetchCategories();
  }
}
