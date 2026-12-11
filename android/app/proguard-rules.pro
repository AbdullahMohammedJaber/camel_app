# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Flutter deferred components (referenced by the engine, not used by the app)
-dontwarn com.google.android.play.core.**

# Agora RTC (live streaming) - uses JNI/reflection
-keep class io.agora.** { *; }
-dontwarn io.agora.**

# Firebase / Google Play services
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**

# SignalR (signalr_netcore is pure Dart; kept for any native transport deps)
-dontwarn org.slf4j.**

# Keep annotations / generic signatures used by Gson-style reflection
-keepattributes Signature, *Annotation*, InnerClasses, EnclosingMethod
