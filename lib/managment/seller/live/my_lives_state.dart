import 'package:equatable/equatable.dart';
import 'package:camel_market/core/data/response/live/all_live_response.dart';

enum MyLiveStatusFilter { all, active, ended }

extension MyLiveStatusFilterX on MyLiveStatusFilter {
  bool? get queryValue {
    switch (this) {
      case MyLiveStatusFilter.all:
        return null;
      case MyLiveStatusFilter.active:
        return true;
      case MyLiveStatusFilter.ended:
        return false;
    }
  }
}

class MyLivesState extends Equatable {
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final List<LiveResponseItem> lives;
  final String search;
  final MyLiveStatusFilter status;
  final String? error;

  const MyLivesState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.lives = const [],
    this.search = '',
    this.status = MyLiveStatusFilter.all,
    this.error,
  });

  MyLivesState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    List<LiveResponseItem>? lives,
    String? search,
    MyLiveStatusFilter? status,
    String? error,
    bool clearError = false,
  }) {
    return MyLivesState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      lives: lives ?? this.lives,
      search: search ?? this.search,
      status: status ?? this.status,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isLoadingMore,
    hasMore,
    lives,
    search,
    status,
    error,
  ];
}
