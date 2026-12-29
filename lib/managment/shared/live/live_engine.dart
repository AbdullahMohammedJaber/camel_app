import 'dart:async';
import 'dart:developer';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// What `LiveStreams/GetToken` returns.
class LiveToken {
  final String token;
  final String liveId;
  final int uid;

  const LiveToken({
    required this.token,
    required this.liveId,
    required this.uid,
  });

  /// Throws a [LiveException] whose message can be shown to the user.
  static Future<LiveToken> fetch(String channelName) async {
    final result = await UserCaseState().liveSellerUserCase.getToken(
      channleName: channelName,
    );
    if (result.isNoInternet) throw const LiveException(AppStrings.noInternet);
    if (!result.isSuccess) {
      final message = result.messageAsString;
      throw LiveException(
        message.isNotEmpty
            ? message
            : AppStrings.happenedErrorAthnaAlandmamLlbth,
      );
    }

    final data = result.data?['token'];
    final token = data is Map ? data['token']?.toString() ?? '' : '';
    if (token.isEmpty) {
      throw const LiveException(AppStrings.lmIsAstlamAltwknFromAlsyrfr);
    }
    return LiveToken(
      token: token,
      liveId: data['live_Id'].toString(),
      uid: int.tryParse(data['uid'].toString()) ?? 0,
    );
  }
}

class LiveException implements Exception {
  final String message;

  const LiveException(this.message);

  @override
  String toString() => message;
}

/// Creates, sets up and releases the Agora engine, for viewers and sellers.
///
/// The native engine is a singleton, so a new one is only created once the
/// previous one is fully released (leaving a live and quickly opening
/// another). The screen is kept on for as long as an engine is alive:
/// otherwise the phone locks itself mid-live and the app goes to background.
class LiveEngine {
  LiveEngine._();

  /// Loudness of the live for viewers, in percent (0-400). Agora protects
  /// against overflow above 100.
  static const int viewerVolume = 200;

  static Future<void>? _releasing;

  static Future<RtcEngine> create(String appId) async {
    await _releasing;

    final engine = createAgoraRtcEngine();
    try {
      await engine.initialize(
        RtcEngineContext(
          appId: appId,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        ),
      );
    } catch (_) {
      await release(engine);
      rethrow;
    }
    await _keepScreenOn(true);
    return engine;
  }

  static Future<void> release(RtcEngine engine) {
    final work = _release(engine);
    _releasing = work;
    return work;
  }

  static Future<void> _release(RtcEngine engine) async {
    await attempt('leaveChannel', engine.leaveChannel);
    await attempt('stopPreview', engine.stopPreview);
    await attempt('release', engine.release);
    await _keepScreenOn(false);
  }

  /// Sound goes to the loudspeaker, never the earpiece. Headphones and
  /// Bluetooth still win when they are connected. Call before joining.
  static Future<void> setupAudio(
    RtcEngine engine, {
    required bool isViewer,
  }) async {
    if (isViewer) {
      // Media volume (the louder one), not the phone-call volume.
      await attempt(
        'setAudioScenario',
        () => engine.setAudioScenario(
          AudioScenarioType.audioScenarioGameStreaming,
        ),
      );
      await attempt(
        'adjustPlaybackSignalVolume',
        () => engine.adjustPlaybackSignalVolume(viewerVolume),
      );
    }
    await attempt(
      'setDefaultAudioRouteToSpeakerphone',
      () => engine.setDefaultAudioRouteToSpeakerphone(true),
    );
  }

  /// Only works inside a channel. No effect while headphones are connected.
  static Future<void> forceSpeaker(RtcEngine engine) => attempt(
    'setEnableSpeakerphone',
    () => engine.setEnableSpeakerphone(true),
  );

  /// Some phones fall back to the earpiece, e.g. after a phone call or after
  /// headphones are unplugged.
  static void onAudioRouteChanged(RtcEngine? engine, int route) {
    if (engine == null || route != AudioRoute.routeEarpiece.value()) return;
    unawaited(forceSpeaker(engine));
  }

  /// One refused engine call must not stop the live.
  static Future<void> attempt(String name, Future<void> Function() call) async {
    try {
      await call();
    } catch (e) {
      log('live engine: $name failed: $e');
    }
  }

  static Future<void> _keepScreenOn(bool on) =>
      attempt('wakelock', () => WakelockPlus.toggle(enable: on));
}
