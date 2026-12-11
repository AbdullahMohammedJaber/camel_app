import 'package:flutter/material.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/features/auth/account_verification_subscription_screen.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/fcm/fcm.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/error_screen.dart';

class SubscriptionAccessGate extends StatefulWidget {
  final Widget child;
  final Future<void> Function()? onAllowed;

  const SubscriptionAccessGate({
    super.key,
    required this.child,
    this.onAllowed,
  });

  @override
  State<SubscriptionAccessGate> createState() => _SubscriptionAccessGateState();
}

// TODO: أعد تفعيل فحص الاشتراك بجعل القيمة true
const bool _subscriptionCheckEnabled = false;

class _SubscriptionAccessGateState extends State<SubscriptionAccessGate> {
  late Future<_SubscriptionAccessCheck> _accessCheckFuture;
  bool _openingSubscriptionFlow = false;
  bool _didNotifyAllowed = false;

  @override
  void initState() {
    super.initState();
    _accessCheckFuture = _checkSubscriptionAccess();
  }

  Future<_SubscriptionAccessCheck> _checkSubscriptionAccess() async {
    final role = HelperAuth().getUser()?.data?.role;
    if (!_subscriptionCheckEnabled || !_requiresSubscriptionCheck(role)) {
      return const _SubscriptionAccessCheck.allowed();
    }

    final result =
        await UserCaseState().authUserCase.callGetCurrentSubscription();

    if (result.isSuccess) {
      return const _SubscriptionAccessCheck.allowed();
    }

    if (result.isNoInternet) {
      return const _SubscriptionAccessCheck.error(AppStrings.noInternet);
    }

    if (_shouldOpenSubscriptionFlow(
      result.statusCode,
      result.messageAsString,
    )) {
      return const _SubscriptionAccessCheck.requiresSubscription();
    }

    final message =
        result.messageAsString.isNotEmpty
            ? result.messageAsString
            : AppStrings.error_try;

    return _SubscriptionAccessCheck.error(message);
  }

  bool _requiresSubscriptionCheck(String? role) {
    return role.isCustomerRole ||
        role.isStoreOwnerRole ||
        role.isStableOwnerRole;
  }

  bool _shouldOpenSubscriptionFlow(int? statusCode, String message) {
    final normalizedMessage = message.replaceAll(RegExp(r'\s+'), '');
    final noSubscription = AppStrings.noExistsSubscription.replaceAll(
      RegExp(r'\s+'),
      '',
    );
    final noCurrentSubscription = AppStrings.noExistsSubscriptionCurrent
        .replaceAll(RegExp(r'\s+'), '');

    return statusCode == 400 &&
        (normalizedMessage.contains(noSubscription) ||
            normalizedMessage.contains(noCurrentSubscription));
  }

  Future<void> _retryAccessCheck() async {
    setState(() {
      _didNotifyAllowed = false;
      _accessCheckFuture = _checkSubscriptionAccess();
    });
    await _accessCheckFuture;
  }

  Future<void> _openSubscriptionFlow() async {
    if (_openingSubscriptionFlow) return;
    _openingSubscriptionFlow = true;

    await ToWithFade(
      context,
      const AccountVerificationSubscriptionScreen(logoutOnBack: false),
    );

    _openingSubscriptionFlow = false;
    if (!mounted) return;
    await _retryAccessCheck();
  }

  void _notifyAllowedOnce() {
    if (_didNotifyAllowed) return;
    _didNotifyAllowed = true;
    Future.microtask(() async {
      await widget.onAllowed?.call();
      await NotificationService().syncTokenWithServer();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_SubscriptionAccessCheck>(
      future: _accessCheckFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        final accessCheck = snapshot.data;
        if (accessCheck == null) {
          return AppErrorWidget(
            message: AppStrings.error_try,
            onRetry: _retryAccessCheck,
          );
        }

        if (!accessCheck.isAllowed) {
          if (accessCheck.requiresSubscription) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _openSubscriptionFlow();
            });

            return const Center(child: CircularProgressIndicator());
          }

          return AppErrorWidget(
            message: accessCheck.message,
            onRetry: _retryAccessCheck,
          );
        }

        _notifyAllowedOnce();
        return widget.child;
      },
    );
  }
}

class _SubscriptionAccessCheck {
  final bool isAllowed;
  final bool requiresSubscription;
  final String? message;

  const _SubscriptionAccessCheck.allowed()
    : isAllowed = true,
      requiresSubscription = false,
      message = null;

  const _SubscriptionAccessCheck.requiresSubscription()
    : isAllowed = false,
      requiresSubscription = true,
      message = null;

  const _SubscriptionAccessCheck.error(this.message)
    : isAllowed = false,
      requiresSubscription = false;
}
