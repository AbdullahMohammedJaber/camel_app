import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/message_flash.dart';

class CustomerProfileCubit extends Cubit<CustomerProfileState> {
  CustomerProfileCubit() : super(const CustomerProfileState());

  Future<void> getMyCustomerProfile() async {
    emit(
      state.copyWith(profileStatus: RequestStatus.loading, clearError: true),
    );

    final result =
        await UserCaseState().customerProfileUsecase.getMyCustomerProfile();

    result.handle(
      onSuccess: (data) {
        emit(
          state.copyWith(
            profileStatus: RequestStatus.success,
            profileResponse: data,
            clearError: true,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            profileStatus: RequestStatus.failure,
            error: message.isNotEmpty ? message : AppStrings.error_try,
          ),
        );
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            profileStatus: RequestStatus.failure,
            error: AppStrings.noInternet,
          ),
        );
      },
    );
  }

  Future<void> updateMyProfile({
    required BuildContext context,
    required Map<String, dynamic> data,
    Map<String, File>? files,
  }) async {
    emit(state.copyWith(updateStatus: RequestStatus.loading, clearError: true));
    showBoatToast();

    final result = await UserCaseState().customerProfileUsecase.updateMyProfile(
      data: data,
      files: files,
    );

    closeAllLoading();
    if (!context.mounted) return;

    result.handle(
      onSuccess: (_) async {
        showMessage(AppStrings.doneHfzChangesBnjah, value: true);
        emit(
          state.copyWith(updateStatus: RequestStatus.success, clearError: true),
        );
        await getMyCustomerProfile();
        if (context.mounted) Navigator.pop(context);
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            updateStatus: RequestStatus.failure,
            error: message.isNotEmpty ? message : AppStrings.error_try,
          ),
        );
        showMessage(message, value: false);
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            updateStatus: RequestStatus.failure,
            error: AppStrings.noInternet,
          ),
        );
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }
}
