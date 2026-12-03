import 'package:camel_market/core/data/response/customer/customer_profile_response.dart';
import 'package:camel_market/util/enum.dart';

class CustomerProfileState {
  final RequestStatus profileStatus;
  final RequestStatus updateStatus;
  final CustomerProfileResponse? profileResponse;
  final String? error;

  const CustomerProfileState({
    this.profileStatus = RequestStatus.initial,
    this.updateStatus = RequestStatus.initial,
    this.profileResponse,
    this.error,
  });

  CustomerProfileState copyWith({
    RequestStatus? profileStatus,
    RequestStatus? updateStatus,
    CustomerProfileResponse? profileResponse,
    String? error,
    bool clearError = false,
  }) {
    return CustomerProfileState(
      profileStatus: profileStatus ?? this.profileStatus,
      updateStatus: updateStatus ?? this.updateStatus,
      profileResponse: profileResponse ?? this.profileResponse,
      error: clearError ? null : error ?? this.error,
    );
  }
}
