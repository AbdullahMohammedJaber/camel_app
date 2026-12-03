import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/servise.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';

import 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  WalletCubit() : super(WalletState.initial());

  Future<void> getMyWallet() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await DioClient().request<Map<String, dynamic>>(
      path: ApiService.getMyWallet,
      method: 'GET',
    );

    result.handle(
      onSuccess: (data) {
        emit(
          state.copyWith(
            isLoading: false,
            balance: _toDouble(data['data']) ?? 0,
          ),
        );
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

  void updateChargeAmount(String value) {
    emit(state.copyWith(chargeAmount: value, clearTopupPaymentUrl: true));
  }

  void selectPaymentMethod(WalletPaymentMethod method) {
    emit(state.copyWith(selectedPaymentMethod: method));
  }

  Future<void> createWalletTopupPayment() async {
    final amount = double.tryParse(state.chargeAmount);
    if (amount == null || amount <= 0) {
      showMessage(AppStrings.alrjaAdkhalValueBalanceWantedCharge, value: false);
      return;
    }

    emit(
      state.copyWith(
        isTopupLoading: true,
        clearError: true,
        clearTopupPaymentUrl: true,
      ),
    );

    final result = await UserCaseState().authUserCase
        .callCreateWalletTopupPayment(amount: amount);

    result.handle(
      onSuccess: (data) {
        final paymentUrl = _extractPaymentUrl(data);
        if (paymentUrl == null) {
          _checkPaymentStatusTester(data);
          return;
        }

        emit(
          state.copyWith(isTopupLoading: false, topupPaymentUrl: paymentUrl),
        );
      },
      onFailed: (message, code) {
        emit(state.copyWith(isTopupLoading: false, error: message));
        showMessage(message, value: false);
      },
      onNoInternet: () {
        emit(
          state.copyWith(isTopupLoading: false, error: AppStrings.noInternet),
        );
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }

  void clearTopupPaymentUrl() {
    emit(state.copyWith(clearTopupPaymentUrl: true));
  }

  void completeWalletTopupSuccess() {
    emit(
      state.copyWith(
        chargeAmount: '',
        isTopupLoading: false,
        clearTopupPaymentUrl: true,
      ),
    );
    getMyWallet();
  }

  double? _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  String? _extractPaymentUrl(Map<String, dynamic> payload) {
    final candidates = <dynamic>[
      payload['data'],
      payload['paymentUrl'],
      payload['paymentURL'],
      payload['url'],
      payload['redirectUrl'],
      payload['checkoutUrl'],
    ];

    final data = payload['data'];
    if (data is Map<String, dynamic>) {
      candidates.addAll([
        data['paymentUrl'],
        data['paymentURL'],
        data['url'],
        data['redirectUrl'],
        data['checkoutUrl'],
      ]);
    }

    for (final value in candidates) {
      if (value == null) continue;
      final text = value.toString().trim();
      final uri = Uri.tryParse(text);
      if (uri != null && uri.hasScheme && uri.host.isNotEmpty) {
        return text;
      }
    }

    return null;
  }

  Future<void> _checkPaymentStatusTester(Map<String, dynamic> payload) async {
    final paymentId = _extractPaymentId(payload);
    if (paymentId == null) {
      const message = AppStrings.failedAlhswlOnRabtPayment;
      emit(state.copyWith(isTopupLoading: false, error: message));
      showMessage(message, value: false);
      return;
    }

    final result = await UserCaseState().authUserCase
        .callCheckPaymentStatusTester(paymentId: paymentId);

    result.handle(
      onSuccess: (data) {
        final message = result.messageAsString;
        if (message.isNotEmpty) showMessage(message, value: true);
        completeWalletTopupSuccess();
      },
      onFailed: (message, code) {
        emit(state.copyWith(isTopupLoading: false, error: message));
        showMessage(message, value: false);
      },
      onNoInternet: () {
        emit(
          state.copyWith(isTopupLoading: false, error: AppStrings.noInternet),
        );
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }

  dynamic _extractPaymentId(Map<String, dynamic> payload) {
    final data = payload['data'];
    if (data is Map<String, dynamic>) {
      return data['paymentId'] ?? data['id'];
    }
    return payload['paymentId'] ?? payload['id'];
  }
}
