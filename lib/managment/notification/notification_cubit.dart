import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/notification/notification_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/managment/notification/notification_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit() : super(const NotificationsState());

  bool _loading = false;

  Future<void> fetchNotifications({bool refresh = false}) async {
    if (_loading) return;

    if (refresh) {
      emit(
        state.copyWith(
          status: RequestStatus.loading,
          notifications: [],
          page: 1,
          hasMore: true,
          error: null,
        ),
      );
    }

    if (!state.hasMore) return;

    _loading = true;

    final result =
        await UserCaseState().notificationUsecase.callGetNotifications();

    result.handle(
      onSuccess: (data) {
        final List<NotificationModel> newItems = data.data;

        emit(
          state.copyWith(
            status: RequestStatus.success,
            notifications:
                refresh ? newItems : [...state.notifications, ...newItems],
            page: state.page + 1,
            hasMore: false,
            error: null,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            status: RequestStatus.failure,
            error: message.isNotEmpty ? message : AppStrings.happenedError,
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

  Future<void> markAsRead(int notificationId) async {
    final index = state.notifications.indexWhere(
      (item) => item.id == notificationId,
    );
    if (index == -1 || state.notifications[index].isRead) return;

    final oldNotifications = List<NotificationModel>.from(state.notifications);
    final updatedNotifications = List<NotificationModel>.from(
      state.notifications,
    );

    updatedNotifications[index] = updatedNotifications[index].copyWith(
      isRead: true,
    );

    emit(
      state.copyWith(
        notifications: updatedNotifications,
        markAsReadStatus: RequestStatus.loading,
        error: null,
      ),
    );

    final result = await UserCaseState().notificationUsecase.callMarkAsRead(
      id: notificationId,
    );

    result.handle(
      onSuccess: (_) {
        emit(
          state.copyWith(
            markAsReadStatus: RequestStatus.success,
            notifications: updatedNotifications,
            error: null,
          ),
        );
      },
      onFailed: (message, code) {
        emit(
          state.copyWith(
            markAsReadStatus: RequestStatus.failure,
            notifications: oldNotifications,
            error: message.isNotEmpty ? message : AppStrings.happenedError,
          ),
        );
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            markAsReadStatus: RequestStatus.failure,
            notifications: oldNotifications,
            error: AppStrings.noInternet,
          ),
        );
      },
    );
  }
}
