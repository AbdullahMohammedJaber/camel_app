import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/managment/seller/packages/my_packages_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';

class MyPackagesCubit extends Cubit<MyPackagesState> {
  /// true → `GetMyActivePackages`, false → `GetMyPackages` (all packages).
  final bool activeOnly;

  MyPackagesCubit({this.activeOnly = false})
    : super(MyPackagesState.initial());

  bool _loading = false;

  Future<void> fetchPackages() async {
    if (_loading) return;
    _loading = true;

    if (state.packages.isEmpty) {
      emit(state.copyWith(status: RequestStatus.loading, clearError: true));
    }

    final result = await UserCaseState().authUserCase.callGetMyPackages(
      activeOnly: activeOnly,
    );

    result.handle(
      onSuccess: (data) {
        // Active packages first, then the most recently ending.
        final packages = [...data.data]..sort((a, b) {
          if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
          final aEnd = a.endDate ?? DateTime(0);
          final bEnd = b.endDate ?? DateTime(0);
          return bEnd.compareTo(aEnd);
        });
        emit(
          state.copyWith(
            status: RequestStatus.success,
            packages: packages,
            clearError: true,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            status: RequestStatus.failure,
            error: message.isNotEmpty ? message : AppStrings.error_try,
          ),
        );
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            status: RequestStatus.failure,
            error: AppStrings.noInternet,
          ),
        );
      },
    );

    _loading = false;
  }
}
