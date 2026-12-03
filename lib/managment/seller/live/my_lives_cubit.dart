import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/live/all_live_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/managment/seller/live/my_lives_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class MyLivesCubit extends Cubit<MyLivesState> {
  MyLivesCubit() : super(const MyLivesState());

  int _page = 1;
  bool _loading = false;
  Timer? _debounce;
  final List<LiveResponseItem> _lives = [];

  Future<void> fetchLives({bool refresh = false}) async {
    if (_loading) return;

    if (refresh) {
      _page = 1;
      _lives.clear();
      emit(state.copyWith(isLoading: true, hasMore: true, clearError: true));
    } else {
      if (!state.hasMore) return;
      emit(state.copyWith(isLoadingMore: true, clearError: true));
    }

    _loading = true;

    final query = {
      'PageNumber': _page,
      if (state.search.isNotEmpty) 'Search': state.search,
      if (state.status.queryValue != null) 'IsActive': state.status.queryValue,
    };

    final result = await UserCaseState().liveSellerUserCase.getMyLives(
      query: query,
    );

    result.handle(
      onSuccess: (data) {
        final items = data.data?.items ?? <LiveResponseItem>[];
        _lives.addAll(items);

        final current = data.data?.pageNumber ?? _page;
        final total = data.data?.totalPages ?? _page;
        final hasMore = current < total;
        if (hasMore) _page++;

        emit(
          state.copyWith(
            isLoading: false,
            isLoadingMore: false,
            lives: List<LiveResponseItem>.from(_lives),
            hasMore: hasMore,
            clearError: true,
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
            error: AppStrings.noInternet,
          ),
        );
      },
    );

    _loading = false;
  }

  void onSearch(String value) {
    emit(state.copyWith(search: value, clearError: true));

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      fetchLives(refresh: true);
    });
  }

  void changeStatus(MyLiveStatusFilter status) {
    emit(state.copyWith(status: status, clearError: true));
    fetchLives(refresh: true);
  }

  Future<void> refresh() async {
    await fetchLives(refresh: true);
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
