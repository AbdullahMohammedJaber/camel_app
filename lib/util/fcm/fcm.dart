// ignore_for_file: unused_local_variable, empty_catches

import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/servise.dart';
import 'package:camel_market/managment/auth/helper.dart';

dynamic token;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final String _channelId = "camel_market";
  bool _tokenRefreshListenerStarted = false;

  Future<void> init() async {
    await _initLocalNotifications();
    final FirebaseMessaging messaging = FirebaseMessaging.instance;
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
    await messaging.setAutoInitEnabled(true);

    try {
      final fcmToken = await getFcmToken();
      if (fcmToken != null && fcmToken.isNotEmpty) {
        token = fcmToken;
      }

      _listenTokenRefresh();

      _listenFCM();
    } catch (e) {}
  }

  Future<String?> getFcmToken() async {
    try {
      if (Platform.isIOS) {
        final apnsToken = await _waitForApnsToken();
        if (apnsToken == null || apnsToken.isEmpty) return null;
      }

      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null || fcmToken.isEmpty) return null;

      token = fcmToken;

      if (Platform.isAndroid) {
        await FirebaseMessaging.instance.subscribeToTopic("camel_market");
      }

      return fcmToken;
    } catch (e) {
      log("Failed to get FCM token: $e");
      return null;
    }
  }

  Future<String?> _waitForApnsToken() async {
    for (var attempt = 0; attempt < 10; attempt++) {
      final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
      if (apnsToken != null && apnsToken.isNotEmpty) return apnsToken;
      await Future.delayed(const Duration(milliseconds: 500));
    }

    return null;
  }

  Future<void> syncTokenWithServer() async {
    if (!HelperAuth().getLogin()) return;

    final fcmToken = await getFcmToken();
    if (fcmToken == null || fcmToken.isEmpty) return;

    final result = await DioClient().request<Map<String, dynamic>>(
      method: 'POST',
      path: ApiService.saveNotificationToken,
      data: {
        "deviceToken": fcmToken,
        "platform": Platform.isAndroid ? "Android" : "Ios",
      },
    );

    result.handle(onSuccess: (_) {}, onFailed: (_, __) {}, onNoInternet: () {});
  }

  void _listenTokenRefresh() {
    if (_tokenRefreshListenerStarted) return;
    _tokenRefreshListenerStarted = true;

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      token = newToken;
      if (HelperAuth().getLogin()) {
        await syncTokenWithServer();
      }
    });
  }

  Future<void> _initLocalNotifications() async {
    var androidSettings = const AndroidInitializationSettings(
      '@drawable/logo_app',
    );
    var iosSettings = const DarwinInitializationSettings();
    var initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationSelected,
    );

    if (Platform.isAndroid) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }
  }

  int parseMessageId(String? id) {
    if (id == null || id.isEmpty) {
      return DateTime.now().millisecondsSinceEpoch ~/ 1000;
    }

    final numeric = id.replaceAll(RegExp(r'[^0-9]'), '');
    if (numeric.isEmpty) {
      return DateTime.now().millisecondsSinceEpoch ~/ 1000;
    }

    String lastDigits =
        numeric.length > 6 ? numeric.substring(numeric.length - 6) : numeric;

    return int.parse(lastDigits);
  }

  void _listenFCM() {
    // Foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("FCM Message Received: ${jsonEncode(message.data)}");

      if (message.notification != null) {
        _showNotification(
          messageId: parseMessageId(message.messageId),
          title: message.notification!.title,
          body: message.notification!.body,
          payload: jsonEncode(message.data),
        );
      }
      if (message.data.isNotEmpty) {
        _handleSilent(message.data);
      }
    });

    // Background / app opened via notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("FCM Opened Message: ${jsonEncode(message.data)}");

      if (message.notification != null) {
        _showNotification(
          messageId: parseMessageId(message.messageId),
          title: message.notification!.title,
          body: message.notification!.body,
          payload: jsonEncode(message.data),
        );
      }
      _onNotificationSelected(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          payload: jsonEncode(message.data),
        ),
      );
    });
  }

  Future<void> _showNotification({
    required int messageId,
    String? title,
    String? body,
    required String payload,
  }) async {
    var androidDetails = AndroidNotificationDetails(
      _channelId,
      "Camel Channel",
      channelDescription: "Default channel for notifications",
      playSound: true,
      enableVibration: true,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@drawable/logo_app',
      largeIcon: DrawableResourceAndroidBitmap('@drawable/logo_app'),
    );

    var iosDetails = const DarwinNotificationDetails(presentSound: true);

    var details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await flutterLocalNotificationsPlugin.show(
      messageId,
      title,
      body,
      details,
      payload: payload,
    );
  }

  void _onNotificationSelected(NotificationResponse response) {
    if (response.payload == null) return;

    Map<String, dynamic> data = jsonDecode(response.payload!);

    // Example: handle routing by notification type
    String type = data['notification_type_id'].toString();
    log("Notification Type: $type");

    switch (type) {
      case "1":
        // Navigate to Auction Win Page

        break;
      case "30":
        // Silent / custom handling
        break;
      default:
        // Default action
        break;
    }
  }

  void _handleSilent(Map<String, dynamic> data) {
    String productId = data['product_id'].toString();
    String userId = data['user_id'].toString();
    switch (data['notification_type_id'].toString()) {
      case "30":
        break;
    }
    log("Silent Notification: ${jsonEncode(data)}");
  }

  // Optional: background handler
  static Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {
    await Firebase.initializeApp();
    print("Background message received: ${message.messageId}");
  }
}
