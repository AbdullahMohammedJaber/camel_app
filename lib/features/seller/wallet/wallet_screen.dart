import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/managment/customer/wallet/wallet_cubit.dart';
import 'package:camel_market/managment/customer/wallet/wallet_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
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
        child: BlocBuilder<WalletCubit, WalletState>(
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
                    const SizedBox(height: 28),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: const _AdminTopupNotice(),
                    ),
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

class _AdminTopupNotice extends StatelessWidget {
  const _AdminTopupNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: CustomText(
              text: AppStrings.walletTopupByAdmin,
              color: AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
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
