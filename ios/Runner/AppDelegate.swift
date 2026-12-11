import FirebaseCore
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // The firebase_messaging plugin hands the APNs token to FIRMessaging as soon
    // as iOS delivers it, and FIRMessaging throws (crashing the app on launch)
    // if no default FirebaseApp exists. There is no GoogleService-Info.plist,
    // so configure it here with the same values as lib/firebase_options.dart.
    if FirebaseApp.app() == nil {
      let options = FirebaseOptions(
        googleAppID: "1:951650248469:ios:040c6c4516512a5fdaeb1c",
        gcmSenderID: "951650248469"
      )
      options.apiKey = "AIzaSyAcPdDMP_j5A7QKy8c7EwLa90MAQQWsqV0"
      options.projectID = "camelmarket-a4d65"
      options.storageBucket = "camelmarket-a4d65.firebasestorage.app"
      options.bundleID = "com.onpoint.camel"
      FirebaseApp.configure(options: options)
    }

    // Required by flutter_local_notifications / firebase_messaging so
    // notifications are delivered while the app is in the foreground.
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate

    GeneratedPluginRegistrant.register(with: self)

    application.registerForRemoteNotifications()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
