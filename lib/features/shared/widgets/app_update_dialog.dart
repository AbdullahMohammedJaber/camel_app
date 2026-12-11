import 'package:flutter/material.dart';
import 'package:camel_market/managment/app_update/app_update.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:url_launcher/url_launcher.dart';

/// The update dialog shown by [AppUpdate]. It follows [AppUpdate.current]
/// live: its texts change with the config, it turns forced (no "later", no
/// back) when the installed version falls below the minimum, and it closes
/// itself once there's nothing left to offer.
class AppUpdateDialog extends StatelessWidget {
  const AppUpdateDialog._();

  static Future<void> show(BuildContext context) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder:
          (_, __, ___) => const _OnDispose(
            onDispose: AppUpdate.dialogClosed,
            child: AppUpdateDialog._(),
          ),
      transitionBuilder: (_, animation, __, child) {
        final scale = Curves.easeOutBack.transform(animation.value);
        return Transform.scale(
          scale: scale,
          child: Opacity(opacity: animation.value, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppUpdateInfo?>(
      valueListenable: AppUpdate.current,
      builder: (context, info, _) {
        if (info == null) {
          // Nothing to offer any more (config changed): close.
          // Only while this dialog is the top route: never pop the page below.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted && ModalRoute.of(context)?.isCurrent == true) {
              Navigator.of(context).pop();
            }
          });
          return const SizedBox.shrink();
        }
        // Back never closes it by itself: on the optional dialog it acts as
        // "later", on the forced one it does nothing.
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop || info.force) return;
            _later(context, info);
          },
          child: Center(child: _content(context, info)),
        );
      },
    );
  }

  Widget _content(BuildContext context, AppUpdateInfo info) {
    final language = Localizations.localeOf(context).languageCode;
    final title =
        info.title(language) ??
        (info.force
            ? AppStrings.appUpdateForceTitle
            : AppStrings.appUpdateTitle);
    final message =
        info.message(language) ??
        (info.force
            ? AppStrings.appUpdateForceMessage
            : AppStrings.appUpdateMessage);
    final color = info.force ? AppColors.error : AppColors.primary;

    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.4),
                      color.withValues(alpha: 0.7),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  info.force
                      ? Icons.gpp_maybe_rounded
                      : Icons.system_update_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ),
            const SizedBox(height: 18),
            CustomText(
              text: title,
              textAlign: TextAlign.center,
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
            const SizedBox(height: 12),
            CustomText(
              text: message,
              textAlign: TextAlign.center,
              fontSize: 14,
              color: Colors.black87,
            ),
            const SizedBox(height: 10),
            CustomText(
              text: AppStrings.appUpdateVersions(
                info.installedVersion,
                info.latestVersion,
              ),
              textAlign: TextAlign.center,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 22),
            CustomButton(
              title: AppStrings.appUpdateNow,
              colorButton: color,
              colorTitle: AppColors.white,
              onTap: () => _openStore(info.storeUrl),
            ),
            if (!info.force) ...[
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => _later(context, info),
                child: CustomText(
                  text: AppStrings.lahqA,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Saves the snooze and closes. [AppUpdate.current] is left as it is, so
  /// the self-close above doesn't pop a second time.
  void _later(BuildContext context, AppUpdateInfo info) {
    AppUpdate.snooze(info);
    Navigator.of(context).pop();
  }

  /// A forced dialog stays open: coming back from the store without
  /// updating shows it again.
  Future<void> _openStore(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('AppUpdate: cannot open $url: $error');
    }
  }
}

/// Reports when the dialog's route is disposed, which also happens when a
/// navigation removes it without completing its future.
class _OnDispose extends StatefulWidget {
  const _OnDispose({required this.onDispose, required this.child});

  final VoidCallback onDispose;
  final Widget child;

  @override
  State<_OnDispose> createState() => _OnDisposeState();
}

class _OnDisposeState extends State<_OnDispose> {
  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
