import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class SubscriptionPaymentWebViewScreen extends StatefulWidget {
  final String paymentUrl;
  final bool logoutOnSuccess;
  final VoidCallback? onPaymentSuccess;

  const SubscriptionPaymentWebViewScreen({
    super.key,
    required this.paymentUrl,
    this.logoutOnSuccess = true,
    this.onPaymentSuccess,
  });

  @override
  State<SubscriptionPaymentWebViewScreen> createState() =>
      _SubscriptionPaymentWebViewScreenState();
}

class _SubscriptionPaymentWebViewScreenState
    extends State<SubscriptionPaymentWebViewScreen> {
  late final WebViewController _controller;
  var _progress = 0;
  var _hasError = false;
  var _completed = false;

  @override
  void initState() {
    super.initState();
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(AppColors.white)
          ..setNavigationDelegate(
            NavigationDelegate(
              onProgress: (progress) {
                if (!mounted) return;
                setState(() => _progress = progress);
              },
              onPageStarted: (url) {
                if (!mounted) return;
                setState(() => _hasError = false);
                _handlePaymentUrl(url);
              },
              onPageFinished: _handlePaymentUrl,
              onWebResourceError: (error) {
                debugPrint(
                  'Payment WebView error: ${error.errorCode} '
                  '${error.errorType} mainFrame=${error.isForMainFrame} '
                  '${error.url} ${error.description}',
                );
                // Failures of sub-resources (trackers, ads, images) on the
                // gateway page must not hide a page that loaded fine.
                if (error.isForMainFrame == false) return;
                // Navigation cancelled by a redirect (iOS -999, Android -3).
                if (error.errorCode == -999 || error.errorCode == -3) return;
                if (!mounted) return;
                setState(() => _hasError = true);
              },
              onNavigationRequest: (request) {
                if (_isPaymentSuccessUrl(request.url)) {
                  _finishPayment();
                  return NavigationDecision.prevent;
                }
                return NavigationDecision.navigate;
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) await _goBack();
      },
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 0),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 18),
              arrowLift(context, AppStrings.payment, onBack: _goBack),
              const Divider(color: AppColors.border, thickness: 1),
              if (_progress < 100)
                LinearProgressIndicator(
                  value: _progress / 100,
                  color: AppColors.primary,
                  backgroundColor: AppColors.border,
                ),
              Expanded(
                child:
                    _hasError
                        ? _PaymentError(onRetry: _reload)
                        : WebViewWidget(controller: _controller),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _goBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  void _reload() {
    setState(() => _hasError = false);
    _controller.reload();
  }

  void _handlePaymentUrl(String url) {
    if (_isPaymentSuccessUrl(url)) {
      _finishPayment();
    }
  }

  void _finishPayment() {
    if (_completed) return;
    _completed = true;
    widget.onPaymentSuccess?.call();
    if (widget.logoutOnSuccess) {
      HelperAuth().logoutUser();
      toRemoveAll(LoginScreen());
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  bool _isPaymentSuccessUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;

    final values = [
      ...uri.queryParametersAll.entries.expand((entry) => entry.value),
      ...uri.queryParameters.keys,
      uri.path,
      uri.fragment,
    ].map((value) => value.toLowerCase());

    return values.any(
      (value) =>
          value.contains('success') ||
          value.contains('succeeded') ||
          value.contains('paid') ||
          value.contains('captured') ||
          value.contains('completed'),
    );
  }
}

class _PaymentError extends StatelessWidget {
  final VoidCallback onRetry;

  const _PaymentError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: AppColors.error,
              size: 44,
            ),
            const SizedBox(height: 14),
            const CustomText(
              text: AppStrings.failedLoadingSfhhPayment,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 28),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Center(
                  child: CustomText(
                    text: AppStrings.retryTryAgain,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
