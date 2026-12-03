import 'package:camel_market/core/data/response/category/category_response.dart';
import 'package:camel_market/util/enum.dart';

class StoreCategoriesState {
  final RequestStatus status;
  final List<Category> categories;
  final bool hasMore;
  final bool isLoadingMore;
  final String? error;

  const StoreCategoriesState({
    required this.status,
    required this.categories,
    required this.hasMore,
    required this.isLoadingMore,
    required this.error,
  });

  factory StoreCategoriesState.initial() {
    return const StoreCategoriesState(
      status: RequestStatus.initial,
      categories: [],
      hasMore: true,
      isLoadingMore: false,
      error: null,
    );
  }

  StoreCategoriesState copyWith({
    RequestStatus? status,
    List<Category>? categories,
    bool? hasMore,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
  }) {
    return StoreCategoriesState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : error ?? this.error,
    );
  }
}
