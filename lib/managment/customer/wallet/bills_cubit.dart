import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/servise.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';

import 'bills_state.dart';

class BillsCubit extends Cubit<BillsState> {
  BillsCubit() : super(BillsState.initial());

  Future<void> loadBills() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await DioClient().request<Map<String, dynamic>>(
      path: ApiService.getMyTransaction,
      method: 'GET',
    );

    result.handle(
      onSuccess: (data) {
        final rawTransactions = data['data'];
        final bills =
            rawTransactions is List
                ? rawTransactions
                    .whereType<Map>()
                    .map((item) => BillModel.fromJson(item))
                    .toList()
                : <BillModel>[];

        emit(state.copyWith(isLoading: false, bills: bills));
      },
      onFailed: (message, code) {
        emit(state.copyWith(isLoading: false, error: message));
        showMessage(message, value: false);
      },
      onNoInternet: () {
        emit(state.copyWith(isLoading: false, error: AppStrings.noInternet));
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }
}
