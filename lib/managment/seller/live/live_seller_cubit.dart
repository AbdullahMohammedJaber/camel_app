import 'dart:async';
import 'dart:developer';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:camel_market/core/data/response/live/all_live_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/features/seller/root/root_seller_screen.dart';
import 'package:camel_market/features/seller/wallet/wallet_screen.dart';
import 'package:camel_market/managment/shared/live/live_engine.dart';
import 'package:camel_market/util/live_time_helper.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/permission_gate.dart';
import 'package:camel_market/util/route.dart';

import 'live_seller_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';

/// A live the server has opened (and charged for).
typedef _OpenedLive = ({int id, String channelName, DateTime endsAt});

/// Runs the seller's camera preview and live. In the background the camera and
/// microphone are turned off (the system blocks them there anyway) while the
/// live stays open, and they come back when the app is opened again.
class SellerLiveCubit extends Cubit<SellerLiveState> {
  SellerLiveCubit() : super(const SellerLiveState()) {
    _lifecycle = AppLifecycleListener(
      onHide: () => _setInBackground(true),
      onResume: () => _setInBackground(false),
    );
  }

  static const String agoraAppId = 'c68262b115c240649848cb77aa42c49e';

  late final AppLifecycleListener _lifecycle;

  RtcEngine? _engine;
  RtcEngine? get engine => _engine;

  /// Stops the live at [SellerLiveState.endsAt], whether or not the seller
  /// taps "end".
  Timer? _autoEndTimer;

  /// Kept when joining fails after the server opened the live, so trying again
  /// joins that one instead of paying for another.
  _OpenedLive? _openedLive;

  bool _inBackground = false;
  bool _captureStopped = false;
  Future<void> _captureWork = Future<void>.value();
  bool _rejoining = false;
  bool _closing = false;

  /// Engine callbacks and requests can still land after the page is closed.
  @override
  void emit(SellerLiveState state) {
    if (_closing || isClosed) return;
    super.emit(state);
  }

  void _scheduleAutoEnd() {
    _cancelAutoEnd();

    final endsAt = state.endsAt;
    if (endsAt == null) return;

    final remaining = endsAt.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      endLiveOnTimeout();
      return;
    }
    _autoEndTimer = Timer(remaining, endLiveOnTimeout);
  }

  void _cancelAutoEnd() {
    _autoEndTimer?.cancel();
    _autoEndTimer = null;
  }

  void onTitleChanged(String value) {
    emit(state.copyWith(title: value, clearError: true, clearSuccess: true));
  }

  void onDescriptionChanged(String value) {
    emit(
      state.copyWith(description: value, clearError: true, clearSuccess: true),
    );
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  void _fail(String message) {
    emit(
      state.copyWith(
        status: SellerLiveStatus.error,
        errorMessage: message,
        clearSuccess: true,
      ),
    );
  }

  /// [interactive] is true only when the user just asked for the camera
  /// (opening the live page or tapping "enable"). On app resume it is false,
  /// so a refused permission is never re-prompted on its own.
  Future<void> initPreview({bool interactive = true}) async {
    if (state.isPreviewReady || state.status == SellerLiveStatus.preparing) {
      return;
    }

    const livePermissions = [Permission.camera, Permission.microphone];
    if (!interactive && !await PermissionGate.isGranted(livePermissions)) {
      return;
    }

    emit(
      state.copyWith(
        status: SellerLiveStatus.preparing,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final granted = await PermissionGate.liveVideo(null);
      if (!granted) {
        emit(
          state.copyWith(
            status: SellerLiveStatus.permissionDenied,
            isPreviewReady: false,
          ),
        );
        return;
      }

      await disposeAgora();
      final engine = await LiveEngine.create(agoraAppId);
      if (_closing) {
        await LiveEngine.release(engine);
        return;
      }
      _engine = engine;
      _captureStopped = false;
      _registerEvents(engine);

      await engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

      await engine.enableVideo();
      await engine.enableAudio();
      await LiveEngine.setupAudio(engine, isViewer: false);
      await engine.enableLocalVideo(true);
      await engine.enableLocalAudio(true);

      await engine.muteLocalVideoStream(!state.isCameraOn);
      await engine.muteLocalAudioStream(!state.isMicOn);

      await engine.startPreview();

      emit(
        state.copyWith(
          status: SellerLiveStatus.previewReady,
          isPreviewReady: true,
          clearError: true,
          clearSuccess: true,
        ),
      );
      // The app may have left the screen while the camera was starting.
      unawaited(_syncCapture());
    } catch (e) {
      log('live seller: preview failed: $e');
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          isPreviewReady: false,
          errorMessage: AppStrings.fshlInInitializingPreviewCamera,
        ),
      );
    }
  }

  void _registerEvents(RtcEngine engine) {
    engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          if (state.isFinishing) return;
          final isRejoin = state.isJoined;
          emit(
            state.copyWith(
              status: SellerLiveStatus.live,
              isJoined: true,
              isReconnecting: false,
              channelName:
                  connection.channelId?.isNotEmpty == true
                      ? connection.channelId
                      : state.channelName,
              uid: connection.localUid,
              successMessage:
                  isRejoin ? null : AppStrings.doneLoginToLiveStreamBnjah,
              clearError: true,
            ),
          );
          _scheduleAutoEnd();
          unawaited(_syncCapture());
        },
        onRejoinChannelSuccess: (RtcConnection connection, int elapsed) {
          emit(state.copyWith(isReconnecting: false));
        },
        onAudioRoutingChanged:
            (int route) => LiveEngine.onAudioRouteChanged(_engine, route),
        // Reported for recoverable problems too. Real failures arrive through
        // onConnectionStateChanged or as an exception from joinChannel.
        onError: (ErrorCodeType err, String msg) {
          log('live seller: agora error ${err.name} $msg');
        },
        onConnectionStateChanged: (
          RtcConnection connection,
          ConnectionStateType stateType,
          ConnectionChangedReasonType reason,
        ) {
          switch (stateType) {
            case ConnectionStateType.connectionStateReconnecting:
              emit(state.copyWith(isReconnecting: true));
            case ConnectionStateType.connectionStateConnected:
              emit(state.copyWith(isReconnecting: false));
            case ConnectionStateType.connectionStateFailed:
              _onConnectionFailed(reason);
            default:
              break;
          }
        },
        onTokenPrivilegeWillExpire:
            (RtcConnection connection, String token) => _renewToken(),
        onRequestToken: (RtcConnection connection) => _renewToken(),
      ),
    );
  }

  void _onConnectionFailed(ConnectionChangedReasonType reason) {
    log('live seller: connection failed: ${reason.name}');
    if (_closing || state.isFinishing) return;

    switch (reason) {
      // Stopped by the server, or taken over from another phone. Joining
      // again would only fight it.
      case ConnectionChangedReasonType.connectionChangedBannedByServer:
      case ConnectionChangedReasonType.connectionChangedSameUidLogin:
        unawaited(_leaveStoppedLive());
      default:
        if (state.isJoined) {
          unawaited(_rejoin());
        } else if (state.status == SellerLiveStatus.starting) {
          _fail(AppStrings.happenedErrorAthnaStartLiveStream);
        }
    }
  }

  Future<void> _leaveStoppedLive() async {
    if (!await stopBroadcast()) return;
    showMessage(AppStrings.endedLiveStreamLive, value: true);
    toRemoveAll(RootSellerScreen());
  }

  /// The SDK gave up on the connection (token expired, or offline for long):
  /// join again with a new token, until it works or the live's time is up.
  Future<void> _rejoin() async {
    if (_rejoining) return;
    _rejoining = true;
    emit(state.copyWith(isReconnecting: true));

    try {
      while (true) {
        await Future<void>.delayed(const Duration(seconds: 3));
        final engine = _engine;
        if (_closing || state.isFinishing || engine == null) return;
        try {
          await LiveEngine.attempt('leaveChannel', engine.leaveChannel);
          await _joinChannel(state.channelName!);
          return;
        } catch (e) {
          log('live seller: rejoin failed: $e');
        }
      }
    } finally {
      _rejoining = false;
    }
  }

  /// Without this the live is cut when its token expires.
  Future<void> _renewToken() async {
    final channelName = state.channelName;
    if (_closing || state.isFinishing || channelName == null) return;

    try {
      final credentials = await LiveToken.fetch(channelName);
      await _engine?.renewToken(credentials.token);
      emit(state.copyWith(token: credentials.token));
    } catch (e) {
      // When the token does expire, the connection fails and _rejoin runs.
      log('live seller: renew token failed: $e');
    }
  }

  ChannelMediaOptions _channelOptions() => ChannelMediaOptions(
    clientRoleType: ClientRoleType.clientRoleBroadcaster,
    publishCameraTrack: state.isCameraOn,
    publishMicrophoneTrack: state.isMicOn,
    autoSubscribeAudio: true,
    autoSubscribeVideo: true,
  );

  void _setInBackground(bool value) {
    if (_inBackground == value) return;
    _inBackground = value;

    if (!value && state.isJoined) {
      // Timers don't run while iOS keeps the app suspended.
      _scheduleAutoEnd();
      if (!state.isFinishing) showMessage(AppStrings.liveResumed, value: true);
    }
    unawaited(_syncCapture());
  }

  /// Turns the camera and microphone off in the background and back on after.
  /// Runs one at a time, so quick app switches end in the right state.
  Future<void> _syncCapture() =>
      _captureWork = _captureWork.then((_) => _applyCapture());

  Future<void> _applyCapture() async {
    final engine = _engine;
    if (engine == null || _captureStopped == _inBackground) return;
    final stop = _inBackground;
    _captureStopped = stop;

    await LiveEngine.attempt(
      'enableLocalAudio',
      () => engine.enableLocalAudio(!stop),
    );
    await LiveEngine.attempt(
      'enableLocalVideo',
      () => engine.enableLocalVideo(!stop),
    );
    if (stop) return;

    await LiveEngine.attempt('startPreview', engine.startPreview);
    // Turning capture back on doesn't undo or redo the seller's own mutes.
    await LiveEngine.attempt(
      'muteLocalVideoStream',
      () => engine.muteLocalVideoStream(!state.isCameraOn),
    );
    await LiveEngine.attempt(
      'muteLocalAudioStream',
      () => engine.muteLocalAudioStream(!state.isMicOn),
    );
    if (state.isJoined) {
      await LiveEngine.attempt(
        'updateChannelMediaOptions',
        () => engine.updateChannelMediaOptions(_channelOptions()),
      );
    }
  }

  Future<void> toggleCamera() async {
    final engine = _engine;
    if (engine == null) return;

    final newValue = !state.isCameraOn;
    try {
      await engine.muteLocalVideoStream(!newValue);
      emit(
        state.copyWith(
          isCameraOn: newValue,
          clearError: true,
          clearSuccess: true,
        ),
      );
      if (state.isJoined) {
        await engine.updateChannelMediaOptions(_channelOptions());
      }
    } catch (_) {
      emit(state.copyWith(errorMessage: AppStrings.failedChangeHalhCamera));
    }
  }

  Future<void> toggleMic() async {
    final engine = _engine;
    if (engine == null) return;

    final newValue = !state.isMicOn;
    try {
      await engine.muteLocalAudioStream(!newValue);
      emit(
        state.copyWith(isMicOn: newValue, clearError: true, clearSuccess: true),
      );
      if (state.isJoined) {
        await engine.updateChannelMediaOptions(_channelOptions());
      }
    } catch (_) {
      emit(state.copyWith(errorMessage: AppStrings.failedChangeHalhAlmayk));
    }
  }

  Future<void> switchCamera() async {
    try {
      await _engine?.switchCamera();
    } catch (_) {
      emit(state.copyWith(errorMessage: AppStrings.failedTbdylCamera));
    }
  }

  Future<void> startLive(
    BuildContext context, {
    required int featurePlanId,
    Duration duration = kDefaultLiveDuration,
  }) async {
    if (state.status == SellerLiveStatus.starting) return;
    if (!state.isPreviewReady || _engine == null) {
      _fail(AppStrings.lmIsPrepareAlmaaynhYet);
      return;
    }
    if (state.title.trim().isEmpty) {
      _fail(AppStrings.yrjaEnterTitleLiveStream);
      return;
    }
    if (state.description.trim().isEmpty) {
      _fail(AppStrings.yrjaEnterWsfLiveStream);
      return;
    }
    emit(
      state.copyWith(
        status: SellerLiveStatus.starting,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      var live = _openedLive;
      if (live == null || !live.endsAt.isAfter(DateTime.now())) {
        final result = await UserCaseState().liveSellerUserCase.startLive(
          describtion: state.description,
          featurePlanId: featurePlanId,
          title: state.title,
        );
        if (result.isNoInternet) {
          throw const LiveException(AppStrings.noInternet);
        }
        if (!result.isSuccess) {
          final message = result.messageAsString;
          _fail(
            message.isNotEmpty
                ? message
                : AppStrings.happenedErrorAthnaStartLiveStream,
          );
          if (result.statusCode == 407 && context.mounted) {
            ToWithFade(context, WalletScreen());
          }
          return;
        }

        final data = result.data!['data'];
        live = (
          id: data['live_Id'] as int,
          channelName: data['channel_Name'].toString(),
          endsAt: parseLiveEndTime(data) ?? DateTime.now().add(duration),
        );
        _openedLive = live;
      }

      emit(
        state.copyWith(
          id: live.id,
          channelName: live.channelName,
          endsAt: live.endsAt,
        ),
      );
      await _joinChannel(live.channelName);
    } on LiveException catch (e) {
      _fail(e.message);
    } catch (e) {
      log('live seller: start failed: $e');
      _fail(AppStrings.happenedErrorAthnaStartLiveStream);
    }
  }

  Future<void> joinExistingLive(LiveResponseItem live) async {
    final channelName = live.channelName?.trim();
    if (channelName == null || channelName.isEmpty) {
      _fail('تعذر فتح البث، اسم القناة غير متوفر');
      return;
    }

    emit(
      state.copyWith(
        status: SellerLiveStatus.starting,
        title: live.liveName ?? state.title,
        description: live.liveDescription ?? state.description,
        channelName: channelName,
        liveId: live.id?.toString(),
        id: live.id,
        endsAt: live.endsAt ?? live.startedAt?.add(kDefaultLiveDuration),
        clearEndsAt: live.endsAt == null && live.startedAt == null,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      await initPreview();

      if (_engine == null || !state.isPreviewReady) {
        if (state.errorMessage == null || state.errorMessage!.isEmpty) {
          _fail(
            state.status == SellerLiveStatus.permissionDenied
                ? AppStrings.livePermissionNeeded
                : AppStrings.fshlInInitializingPreviewCamera,
          );
        }
        return;
      }

      emit(
        state.copyWith(
          status: SellerLiveStatus.starting,
          clearError: true,
          clearSuccess: true,
        ),
      );
      await _joinChannel(channelName);
    } on LiveException catch (e) {
      _fail(e.message);
    } catch (e) {
      log('live seller: join failed: $e');
      _fail(AppStrings.happenedErrorAthnaAlandmamLlbth);
    }
  }

  Future<void> _joinChannel(String channelName) async {
    final credentials = await LiveToken.fetch(channelName);
    final engine = _engine;
    if (_closing || state.isFinishing || engine == null) return;

    emit(
      state.copyWith(
        channelName: channelName,
        token: credentials.token,
        liveId: credentials.liveId,
      ),
    );
    await engine.joinChannel(
      token: credentials.token,
      channelId: channelName,
      uid: credentials.uid,
      options: _channelOptions(),
    );
  }

  /// Takes the live off the air at once, before any request, so the camera and
  /// microphone never outlast the seller's tap or the live's time.
  /// Returns false when the live is already being ended.
  Future<bool> stopBroadcast() async {
    if (_closing || state.isFinishing) return false;
    _cancelAutoEnd();
    emit(
      state.copyWith(
        status: SellerLiveStatus.ending,
        isReconnecting: false,
        clearError: true,
        clearSuccess: true,
      ),
    );
    await disposeAgora();
    emit(
      state.copyWith(
        status: SellerLiveStatus.ended,
        isJoined: false,
        isPreviewReady: false,
      ),
    );
    return true;
  }

  /// Returns null once the server confirms, else the message to show.
  Future<String?> _endOnServer() async {
    try {
      for (var attempt = 1; attempt <= 3; attempt++) {
        final result = await UserCaseState().liveSellerUserCase.endLive(
          id: state.id,
        );
        if (result.isSuccess) return null;

        final isOffline = result.isNoInternet || result.statusCode == 408;
        if (!isOffline) {
          final message = result.messageAsString;
          return message.isNotEmpty
              ? message
              : AppStrings.happenedErrorAthnaInhaLiveStream;
        }
        if (attempt < 3) await Future<void>.delayed(const Duration(seconds: 2));
      }
    } catch (e) {
      log('live seller: end request failed: $e');
    }
    return AppStrings.liveEndNotConfirmed;
  }

  /// Called when the live's time is up. Viewers see the seller leave.
  Future<void> endLiveOnTimeout() async {
    if (!await stopBroadcast()) return;
    // The server may have ended it already, so its answer doesn't matter.
    await _endOnServer();
    showMessage(AppStrings.liveTimeEnded, value: true);
    toRemoveAll(RootSellerScreen());
  }

  Future<void> endLive() async {
    if (!await stopBroadcast()) return;

    showBoatToast();
    final error = await _endOnServer();
    closeAllLoading();

    showMessage(error ?? AppStrings.doneInhaLiveStream, value: error == null);
    toRemoveAll(RootSellerScreen());
  }

  Future<void> disposeAgora() async {
    final engine = _engine;
    _engine = null;
    if (engine != null) await LiveEngine.release(engine);
  }

  @override
  Future<void> close() async {
    _closing = true;
    _lifecycle.dispose();
    _cancelAutoEnd();
    await disposeAgora();
    return super.close();
  }
}
