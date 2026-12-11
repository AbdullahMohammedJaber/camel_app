import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/auth/subscription_payment_webview_screen.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/managment/customer/wallet/wallet_cubit.dart';
import 'package:camel_market/managment/customer/wallet/wallet_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WalletCubit>().getMyWallet();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 0),
      body: SafeArea(
        child: BlocConsumer<WalletCubit, WalletState>(
          listenWhen:
              (previous, current) =>
                  previous.topupPaymentUrl != current.topupPaymentUrl &&
                  current.topupPaymentUrl != null,
          listener: (context, state) {
            final paymentUrl = state.topupPaymentUrl;
            if (paymentUrl == null) return;

            final cubit = context.read<WalletCubit>();
            cubit.clearTopupPaymentUrl();
            ToWithFade(
              context,
              SubscriptionPaymentWebViewScreen(
                paymentUrl: paymentUrl,
                logoutOnSuccess: false,
                onPaymentSuccess: cubit.completeWalletTopupSuccess,
              ),
            );
          },
          builder: (context, state) {
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => context.read<WalletCubit>().getMyWallet(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 10),
                    arrowLift(context, AppStrings.wallet),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 26),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _WalletBalanceCard(state: state),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.textSecondary,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: CustomText(
                              text: AppStrings.pointValueNote,
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // TODO: قسم شحن المحفظة مخفي مؤقتًا
                    // const SizedBox(height: 28),
                    // Padding(
                    //   padding: const EdgeInsets.symmetric(horizontal: 24),
                    //   child: _ChargeSection(state: state),
                    // ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WalletBalanceCard extends StatelessWidget {
  final WalletState state;

  const _WalletBalanceCard({required this.state});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final scale = (width / 327).clamp(0.82, 1.18);
        final radius = 24.0 * scale;

        return AspectRatio(
          aspectRatio: 1.80,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFFDCC9AA), Color(0xFF3A2F23)],
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _WalletCardPatternPainter()),
                ),
                Positioned(
                  right: 10 * scale,
                  top: 20 * scale,
                  child: _WalletCardIcon(size: 84 * scale),
                ),
                Positioned(
                  right: 10 * scale,
                  bottom: 10 * scale,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: width * 0.64),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: AppStrings.points,
                          color: AppColors.white,
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w400,
                        ),
                        SizedBox(height: 2 * scale),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child:
                              state.isLoading
                                  ? SizedBox(
                                    width: 26 * scale,
                                    height: 26 * scale,
                                    child: const CircularProgressIndicator(
                                      color: AppColors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                  : CustomText(
                                    text: AppStrings.walletBalance(
                                      state.balance.toStringAsFixed(3),
                                    ),
                                    color: AppColors.white,
                                    fontSize: 34 * scale,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                      ],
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
}

// ignore: unused_element
class _ChargeSection extends StatefulWidget {
  final WalletState state;

  const _ChargeSection({required this.state});

  @override
  State<_ChargeSection> createState() => _ChargeSectionState();
}

class _ChargeSectionState extends State<_ChargeSection> {
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.state.chargeAmount);
  }

  @override
  void didUpdateWidget(covariant _ChargeSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.chargeAmount != widget.state.chargeAmount &&
        _amountController.text != widget.state.chargeAmount) {
      _amountController.value = TextEditingValue(
        text: widget.state.chargeAmount,
        selection: TextSelection.collapsed(
          offset: widget.state.chargeAmount.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WalletCubit>();
    final state = widget.state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: AppStrings.chargeBalance,
          color: AppColors.black,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(height: 10),
        CustomText(
          text: AppStrings.enterChargeAmount,
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _amountController,
          textAlign: TextAlign.right,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          onChanged: cubit.updateChargeAmount,
          decoration: InputDecoration(
            hintText: AppStrings.amountValue,
            hintStyle: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: CustomButton(
            title: state.isTopupLoading ? true : AppStrings.continueChargePoints,
            sizeTitle: 16,
            radius: 8,
            colorButton: AppColors.primary,
            onTap: () {
              FocusScope.of(context).unfocus();
              cubit.createWalletTopupPayment();
            },
          ),
        ),
      ],
    );
  }
}

class _WalletCardIcon extends StatelessWidget {
  final double size;

  const _WalletCardIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _WalletCardIconPainter()),
    );
  }
}

class _WalletCardIconPainter extends CustomPainter {
  const _WalletCardIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const cutoutColor = Color(0xFF3A2F23);

    final bodyPaint =
        Paint()
          ..color = AppColors.white
          ..style = PaintingStyle.fill;
    final strokePaint =
        Paint()
          ..color = AppColors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.08,
        size.height * 0.36,
        size.width * 0.86,
        size.height * 0.45,
      ),
      Radius.circular(size.width * 0.17),
    );
    canvas.drawRRect(body, bodyPaint);

    final flap =
        Path()
          ..moveTo(size.width * 0.12, size.height * 0.41)
          ..lineTo(size.width * 0.12, size.height * 0.28)
          ..quadraticBezierTo(
            size.width * 0.13,
            size.height * 0.23,
            size.width * 0.19,
            size.height * 0.21,
          )
          ..lineTo(size.width * 0.58, size.height * 0.08)
          ..lineTo(size.width * 0.60, size.height * 0.35);
    canvas.drawPath(flap, strokePaint);

    final cutoutPaint =
        Paint()
          ..color = cutoutColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.27, size.height * 0.56),
      Offset(size.width * 0.58, size.height * 0.56),
      cutoutPaint,
    );

    final claspPaint =
        Paint()
          ..color = cutoutColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round;

    final clasp =
        Path()
          ..moveTo(size.width * 0.96, size.height * 0.61)
          ..quadraticBezierTo(
            size.width * 0.82,
            size.height * 0.61,
            size.width * 0.82,
            size.height * 0.68,
          )
          ..quadraticBezierTo(
            size.width * 0.82,
            size.height * 0.75,
            size.width * 0.95,
            size.height * 0.75,
          );
    canvas.drawPath(clasp, claspPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WalletCardPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.09)
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * 0.22
          ..strokeCap = StrokeCap.round;

    final path =
        Path()
          ..moveTo(size.width * -0.03, size.height * 0.00)
          ..cubicTo(
            size.width * 0.34,
            size.height * -0.05,
            size.width * 0.28,
            size.height * 0.72,
            size.width * 0.62,
            size.height * 0.74,
          )
          ..cubicTo(
            size.width * 0.82,
            size.height * 0.76,
            size.width * 0.93,
            size.height * 0.67,
            size.width * 1.06,
            size.height * 0.89,
          );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
