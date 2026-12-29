// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:camel_market/features/auth/account_rejected_screen.dart';
import 'package:camel_market/features/auth/account_update_verification_files_screen.dart';
import 'package:camel_market/features/country/choose_country_screen.dart';
import 'package:camel_market/features/customer/root/root_customer_screen.dart';
import 'package:camel_market/features/seller/root/root_seller_screen.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/country/country_service.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/markets.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/theme/font_manager.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/features/splash/walking_camel.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _contentController;
  late AnimationController _loadingController;
  late AnimationController _bottomController;
  late AnimationController _pulseController;

  late Animation<double> _logoFadeAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<Offset> _logoSlideAnimation;

  late Animation<double> _contentFadeAnimation;
  late Animation<Offset> _contentSlideAnimation;

  late Animation<double> _loadingFadeAnimation;
  late Animation<double> _loadingScaleAnimation;

  late Animation<double> _bottomFadeAnimation;
  late Animation<Offset> _bottomSlideAnimation;

  late Animation<double> _pulseAnimation;

  /// How long the splash stays; the loading bar fills over the same time.
  static const Duration _splashDuration = Duration(seconds: 8);

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();
    Future.delayed(_splashDuration, () {
      if (!mounted) return;
      if (HelperAuth().getLogin()) {
        final user = HelperAuth().getUser()?.data;
        if (user == null) {
          toRemoveAll(RootCustomerScreen());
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
        } else if (user.role.isCustomerRole) {
          toRemoveAll(RootCustomerScreen());
        } else {
          toRemoveAll(RootSellerScreen());
        }
      } else if (!CountryService.instance.hasGuestCountry) {
        // First launch as a guest: pick the country to browse.
        toRemoveAll(const ChooseCountryScreen());
      } else {
        // Guest mode: browsing never requires an account.
        toRemoveAll(RootCustomerScreen());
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

    // Content animations
    _contentController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _contentFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeIn),
    );

    _contentSlideAnimation = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOutCubic),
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

    // Bottom animations
    _bottomController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _bottomFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _bottomController, curve: Curves.easeIn));

    _bottomSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _bottomController, curve: Curves.easeOutCubic),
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

    Future.delayed(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _contentController.forward();
    });

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      _loadingController.forward();
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      _bottomController.forward();
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _contentController.dispose();
    _loadingController.dispose();
    _bottomController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    hi = MediaQuery.of(context).size.height;
    wi = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(toolbarHeight: 0),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            // Ivory, not white: it is the background baked into logo.png.
            colors: [AppColors.ivory, AppColors.ivory],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              SlideTransition(
                position: _logoSlideAnimation,
                child: FadeTransition(
                  opacity: _logoFadeAnimation,
                  child: ScaleTransition(
                    scale: _logoScaleAnimation,
                    child: Column(
                      children: [
                        // No glow around the logo: its circle is the same
                        // ivory as the page, so it doesn't show.
                        Padding(
                          padding: const EdgeInsets.all(20),
                          // logo.png has a flat ivory background with a faint
                          // frame line: clip it round to hide the frame.
                          child: ClipOval(
                            child: Image.asset(
                              AppAssets.logo,
                              width: 114,
                              height: 114,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(height: hi * 0.02),
                        SlideTransition(
                          position: _contentSlideAnimation,
                          child: FadeTransition(
                            opacity: _contentFadeAnimation,
                            child: Column(
                              children: [
                                CustomText(
                                  text: AppStrings.camelMarketTitle,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.black,
                                ),
                                SizedBox(height: hi * 0.008),
                                // The link mixes Arabic and Latin: lay it out
                                // left to right so it reads
                                // www.الابل.com | www.camel.market. Tapping it
                                // opens the market's website in the browser.
                                Semantics(
                                  link: true,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: Market.current.open,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      child: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: CustomText(
                                          text: AppStrings.wwwCamelMarket,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.secondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Loading Section with animations
              FadeTransition(
                opacity: _loadingFadeAnimation,
                child: ScaleTransition(
                  scale: _loadingScaleAnimation,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withOpacity(0.1),
                        ),
                        // Drawn in code so the legs can walk.
                        child: const WalkingCamel(),
                      ),
                      SizedBox(height: hi * 0.02),
                      CustomText(
                        text: AppStrings.loadingAlthmyl,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(height: hi * 0.01),
                      // Loading indicator
                      SizedBox(
                        width: wi * 0.3,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: _splashDuration,
                          builder: (context, value, child) {
                            return LinearProgressIndicator(
                              value: value,
                              backgroundColor: AppColors.primary.withOpacity(
                                0.1,
                              ),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Section with animations
              SlideTransition(
                position: _bottomSlideAnimation,
                child: FadeTransition(
                  opacity: _bottomFadeAnimation,
                  child: Column(
                    children: [
                      CustomText(
                        text: AppStrings.camelsAreBlessing,
                        textAlign: TextAlign.center,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.black,
                      ),
                      SizedBox(height: hi * 0.01),
                      CustomText(
                        text: AppStrings.sydnaMhmd,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(height: hi * 0.03),
                      // Animated commission container
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _pulseAnimation.value,
                            child: Container(
                              height: hi * 0.07,
                              width: wi * 0.5,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary.withOpacity(0.2),
                                    AppColors.primary.withOpacity(0.3),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(50),
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              // "٠٪ عمولة البيع" in black, with the Arabic
                              // zero drawn as a dot.
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text.rich(
                                    TextSpan(
                                      style: const TextStyle(
                                        fontFamily: FontConstants.fontFamily,
                                        color: AppColors.black,
                                        fontWeight: FontWeight.w900,
                                        height: 1.1,
                                      ),
                                      children: [
                                        // Zain draws ٠ as a full-size ring;
                                        // the Arabic zero here is a dot.
                                        WidgetSpan(
                                          alignment: PlaceholderAlignment.middle,
                                          child: Semantics(
                                            label: AppStrings.commissionZero,
                                            child: Container(
                                              width: 8,
                                              height: 8,
                                              margin: const EdgeInsets.symmetric(
                                                horizontal: 3,
                                              ),
                                              decoration: const BoxDecoration(
                                                color: AppColors.black,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const TextSpan(
                                          text: AppStrings.commissionPercent,
                                          style: TextStyle(fontSize: 20),
                                        ),
                                        const TextSpan(
                                          text: ' ${AppStrings.commissionLabel}',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                    textDirection: TextDirection.rtl,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
