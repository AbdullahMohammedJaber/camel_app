// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:camel_market/util/NavigatorObserver/Navigator_observe.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:permission_handler/permission_handler.dart';

/// Asks for device permissions the way App Review expects (guideline 5.1.1):
/// - Only call it from a feature the user just tapped.
/// - First time: an explainer with a single "متابعة" button, then the system prompt.
/// - Previously refused: a calm dialog with "فتح الإعدادات" and "إلغاء".
///   Settings are never opened automatically.
class PermissionGate {
  PermissionGate._();

  /// Camera only, for taking a photo. Never asks for the microphone.
  static Future<bool> camera(
    BuildContext? context, {
    required String message,
  }) {
    return request(
      context,
      permissions: const [Permission.camera],
      title: AppStrings.cameraPermissionTitle,
      message: message,
      disabledMessage: AppStrings.cameraPermissionDisabledMessage,
      icon: Icons.photo_camera_outlined,
    );
  }

  /// Camera and microphone, for recording/broadcasting video.
  static Future<bool> liveVideo(BuildContext? context) {
    return request(
      context,
      permissions: const [Permission.camera, Permission.microphone],
      title: AppStrings.livePermissionTitle,
      message: AppStrings.livePermissionMessage,
      disabledMessage: AppStrings.livePermissionDisabledMessage,
      icon: Icons.videocam_outlined,
    );
  }

  /// Checks without prompting or showing any UI.
  static Future<bool> isGranted(List<Permission> permissions) async {
    if (!_isMobile) return true;
    for (final permission in permissions) {
      if (!_isUsable(await permission.status)) return false;
    }
    return true;
  }

  static Future<bool> request(
    BuildContext? context, {
    required List<Permission> permissions,
    required String title,
    required String message,
    required String disabledMessage,
    required IconData icon,
  }) async {
    if (!_isMobile) return true;

    final pending = <Permission>[];
    var blocked = false;
    for (final permission in permissions) {
      final status = await permission.status;
      if (_isUsable(status)) continue;
      pending.add(permission);
      if (status.isPermanentlyDenied || status.isRestricted) blocked = true;
    }
    if (pending.isEmpty) return true;

    final dialogContext = _resolveContext(context);
    if (dialogContext == null) return false;

    if (blocked) {
      await _showDisabledDialog(dialogContext, message: disabledMessage);
      return false;
    }

    await _showExplainer(
      dialogContext,
      title: title,
      message: message,
      icon: icon,
    );

    final results = await pending.request();
    return pending.every((p) => _isUsable(results[p] ?? PermissionStatus.denied));
  }

  static bool get _isMobile => Platform.isIOS || Platform.isAndroid;

  static bool _isUsable(PermissionStatus status) =>
      status.isGranted || status.isLimited;

  static BuildContext? _resolveContext(BuildContext? context) {
    if (context != null && context.mounted) return context;
    return NavigationService.navigatorKey.currentContext;
  }

  static Future<void> _showExplainer(
    BuildContext context, {
    required String title,
    required String message,
    required IconData icon,
  }) {
    return showGeneralDialog(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.6),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (dialogContext, _, __) {
        return PopScope(
          canPop: false,
          child: Center(
            child: _PermissionCard(
              icon: icon,
              title: title,
              message: message,
              actions: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: const CustomText(
                      text: AppStrings.continueText,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> _showDisabledDialog(
    BuildContext context, {
    required String message,
  }) {
    return showGeneralDialog(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.6),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (dialogContext, _, __) {
        return Center(
          child: _PermissionCard(
            icon: Icons.info_outline,
            title: AppStrings.permissionDisabledTitle,
            message: message,
            actions: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const CustomText(
                    text: AppStrings.cancel,
                    color: AppColors.black,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    openAppSettings();
                  },
                  child: const CustomText(
                    text: AppStrings.openSettings,
                    color: AppColors.primary,
                    style: TextStyle(
                      color: AppColors.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PermissionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;

  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 34),
            ),
            const SizedBox(height: 18),
            CustomText(
              text: title,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            CustomText(
              text: message,
              fontSize: 14,
              color: Colors.black87,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            Row(children: actions),
          ],
        ),
      ),
    );
  }
}
