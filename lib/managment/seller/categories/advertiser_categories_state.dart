import 'package:camel_market/core/data/response/category/category_response.dart';
import 'package:camel_market/util/enum.dart';

class AdvertiserCategoriesState {
  final RequestStatus status;
  final List<Category> categories;
  final bool hasMore;
  final bool isLoadingMore;
  final String? error;

  const AdvertiserCategoriesState({
    required this.status,
    required this.categories,
    required this.hasMore,
    required this.isLoadingMore,
    required this.error,
  });

  factory AdvertiserCategoriesState.initial() {
    return const AdvertiserCategoriesState(
      status: RequestStatus.initial,
      categories: [],
      hasMore: true,
      isLoadingMore: false,
      error: null,
    );
  }

  AdvertiserCategoriesState copyWith({
    RequestStatus? status,
    List<Category>? categories,
    bool? hasMore,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
  }) {
    return AdvertiserCategoriesState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : error ?? this.error,
    );
  }
}
