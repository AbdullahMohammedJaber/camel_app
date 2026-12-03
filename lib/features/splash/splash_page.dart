// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:camel_market/features/auth/account_rejected_screen.dart';
import 'package:camel_market/features/auth/account_update_verification_files_screen.dart';
import 'package:camel_market/features/auth/close_account.dart';
import 'package:camel_market/features/customer/root/root_customer_screen.dart';
import 'package:camel_market/features/seller/root/root_seller_screen.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/main.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _loadingController;
  late AnimationController _pulseController;

  late Animation<double> _logoFadeAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<Offset> _logoSlideAnimation;

  late Animation<double> _loadingFadeAnimation;
  late Animation<double> _loadingScaleAnimation;

  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      if (HelperAuth().getLogin()) {
        final user = HelperAuth().getUser()?.data;
        if (user == null) {
          toRemoveAll(LoginScreen());
        } else if (user.isVerificationRejected) {
          _openLoginBackedScreen(
            AccountRejectedScreen(reason: user.verificationRejectionReason),
          );
        } else if (user.isVerificationNeedModification) {
          _openLoginBackedScreen(
            AccountUpdateVerificationFilesScreen(
              rejectionReason: user.verificationRejectionReason,
            ),
          );
        } else if (user.isVerificationPending) {
          _openLoginBackedScreen(const CloseAccountScreen());
        } else if (user.role.isCustomerRole) {
          toRemoveAll(RootCustomerScreen());
        } else {
          toRemoveAll(RootSellerScreen());
        }
      } else {
        toRemoveAll(LoginScreen());
      }
    });
  }

  void _openLoginBackedScreen(Widget screen) {
    if (!mounted) return;
    final navigator = Navigator.of(context, rootNavigator: true);

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (_) => false,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigator.push(MaterialPageRoute(builder: (_) => screen));
    });
  }

  void _initializeAnimations() {
    // Logo animations
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _logoScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
      ),
    );

    _logoSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    // Loading animations
    _loadingController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _loadingFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _loadingController, curve: Curves.easeIn),
    );

    _loadingScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _loadingController, curve: Curves.easeOut),
    );

    // Pulse animation for commission container
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _startAnimations() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      _logoController.forward();
    });

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      _loadingController.forward();
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _loadingController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    hi = MediaQuery.of(context).size.height;
    wi = MediaQuery.of(context).size.width;
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    final logoSize = (shortestSide * 0.45).clamp(130.0, 190.0);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColors.ivory,
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SlideTransition(
                  position: _logoSlideAnimation,
                  child: FadeTransition(
                    opacity: _logoFadeAnimation,
                    child: ScaleTransition(
                      scale: _logoScaleAnimation,
                      child: Image.asset(
                        AppAssets.logo,
                        width: logoSize,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: hi * 0.045),
                FadeTransition(
                  opacity: _loadingFadeAnimation,
                  child: ScaleTransition(
                    scale: _loadingScaleAnimation,
                    child: _SplashLoader(pulseAnimation: _pulseAnimation),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashLoader extends StatelessWidget {
  const _SplashLoader({required this.pulseAnimation});

  final Animation<double> pulseAnimation;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: pulseAnimation,
          builder: (context, child) {
            return Transform.scale(scale: pulseAnimation.value, child: child);
          },
          child: Container(
            width: 54,
            height: 54,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.72),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.22),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: CircularProgressIndicator(
              strokeWidth: 3.2,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              backgroundColor: AppColors.sand.withOpacity(0.34),
            ),
          ),
        ),
      ],
    );
  }
}
