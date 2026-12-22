import 'dart:developer';
import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:camel_market/firebase_options.dart';
import 'package:camel_market/managment/app_update/app_update.dart';
import 'package:camel_market/util/fcm/fcm.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_storage/get_storage.dart';
import 'package:camel_market/managment/customer/auction/auction_hub_service.dart';
import 'package:camel_market/managment/customer/auction/auction_customer_cubit.dart';
import 'package:camel_market/managment/seller/auction/filter_seller_auction_cubit.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/managment/country/country_service.dart';
import 'package:camel_market/managment/category/category_cubit.dart';
import 'package:camel_market/managment/conversation/chat_cubit.dart';
import 'package:camel_market/managment/conversation/chat_hub_service.dart';
import 'package:camel_market/managment/seller/home/home_seller_cubit.dart';
import 'package:camel_market/managment/notification/notification_cubit.dart';
import 'package:camel_market/managment/customer/product/filter_customer_product_cubit.dart';
import 'package:camel_market/managment/customer/product/product_customer_cubit.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_cubit.dart';
import 'package:camel_market/managment/customer/wallet/wallet_cubit.dart';
import 'package:camel_market/managment/seller/product/filter_seller_product_cubit.dart';
import 'package:camel_market/managment/customer/shop/shop_customer_cubit.dart';
import 'package:camel_market/util/NavigatorObserver/Navigator_observe.dart';
import 'package:camel_market/managment/root/root_cubit.dart';

import 'util/constants/app_strings.dart';
import 'util/theme/app_theme.dart';
import 'features/splash/splash_page.dart';
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = MyHttpOverrides();

  bool firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    firebaseReady = true;
  } catch (e) {
    // debugPrint, not log(): log() never reaches logcat / the device console.
    debugPrint('Firebase init failed: $e');
  }

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await GetStorage.init();

  // Not awaited: the cached list (or Kuwait) is used until it answers.
  CountryService.instance.load();

  runApp(
    DevicePreview(
      builder: (context) {
        return MyApp();
      },
      enabled: !kReleaseMode,
    ),
  );

  // Not awaited: the permission prompt must not block the first frame.
  if (firebaseReady) {
    NotificationService().init().catchError((e) {
      log('Notification init failed: $e');
    });
    // Not awaited either: the dialog appears whenever Remote Config answers.
    AppUpdate.init();
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  var botToastBuilder = BotToastInit();
  @override
  void initState() {
    super.initState();

    botToastBuilder = BotToastInit();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RootCubit()),
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => AuctionCustomerCubit(AuctionHubService())),
        BlocProvider(create: (_) => ProductCustomerCubit()),
        BlocProvider(create: (_) => CustomerProfileCubit()),
        BlocProvider(create: (_) => WalletCubit()),
        BlocProvider(create: (_) => ShopCustomerCubit()),
        BlocProvider(create: (_) => NotificationsCubit()),
        BlocProvider(create: (_) => CategoryCubit()),
        BlocProvider(create: (_) => HomeSellerCubit()),
        BlocProvider(create: (_) => ProductFilterSellerCubit()),
        BlocProvider(create: (_) => ProductFilterCustomerCubit()),
        BlocProvider<ChatCubit>(create: (_) => ChatCubit(ChatHubService())),
        BlocProvider(create: (_) => AuctionFilterSellerCubit()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        navigatorKey: NavigationService.navigatorKey,
        theme: AppTheme.lightTheme,
        navigatorObservers: [BotToastNavigatorObserver()],
        home: const SplashPage(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) {
          child = botToastBuilder(context, child);
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(1.0)),
            child: Scaffold(body: Stack(children: [child])),
          );
        },
      ),
    );
  }
}

double hi = 0.0;
double wi = 0.0;
