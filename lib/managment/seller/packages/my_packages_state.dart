import 'package:camel_market/core/data/response/auth/my_packages_response.dart';
import 'package:camel_market/util/enum.dart';

class MyPackagesState {
  final RequestStatus status;
  final List<MyPackage> packages;
  final String? error;

  const MyPackagesState({
    required this.status,
    required this.packages,
    required this.error,
  });

  factory MyPackagesState.initial() {
    return const MyPackagesState(
      status: RequestStatus.initial,
      packages: [],
      error: null,
    );
  }

  MyPackagesState copyWith({
    RequestStatus? status,
    List<MyPackage>? packages,
    String? error,
    bool clearError = false,
  }) {
    return MyPackagesState(
      status: status ?? this.status,
      packages: packages ?? this.packages,
      error: clearError ? null : error ?? this.error,
    );
  }
}
