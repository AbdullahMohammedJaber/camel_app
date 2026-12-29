import 'dart:async';
import 'dart:developer';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/managment/shared/live/live_engine.dart';

import 'live_customer_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';

/// Watches one live. In the background the live is silenced and its video is
/// not downloaded; it carries on by itself when the app is opened again.
class LiveCustomerCubit extends Cubit<LiveCustomerState> {
  LiveCustomerCubit() : super(const LiveCustomerState()) {
    _lifecycle = AppLifecycleListener(
      onHide: () => _setInBackground(true),
      onResume: () => _setInBackground(false),
    );
  }

  static const String appId = 'c68262b115c240649848cb77aa42c49e';

  /// How long a seller who dropped out (weak network, app in background) is
  /// waited for before the live counts as ended.
  static const Duration _hostReturnTimeout = Duration(minutes: 2);
  static const int _maxRejoins = 10;

  late final AppLifecycleListener _lifecycle;
  RtcEngine? _engine;
  Timer? _hostReturnTimer;
  bool _inBackground = false;
  bool _joining = false;
  bool _rejoining = false;
  int _rejoins = 0;
  bool _closing = false;

  RtcEngine? get engine => _engine;

  bool get _finished => _closing || state.isLiveEnded;

  /// Engine callbacks and requests can still land after the screen is closed.
  @override
  void emit(LiveCustomerState state) {
    if (_closing || isClosed) return;
    super.emit(state);
  }

  /// Also used by the "try again" button.
  Future<void> initAndJoinAsAudience({
    required String id,
    required String channelName,
  }) async {
    if (_joining || _closing) return;
    _joining = true;
    _rejoins = 0;

    emit(
      state.copyWith(
        status: CustomerLiveStatus.loading,
        id: id,
        channelName: channelName,
        isJoined: false,
        isReconnecting: false,
        isHostAway: false,
        clearRemoteUid: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      await _initEngine();
      if (_finished) return;

      emit(state.copyWith(status: CustomerLiveStatus.tokenLoading));
      await _joinChannel(channelName);
    } on LiveException catch (e) {
      _fail(e.message);
    } catch (e, s) {
      log('initAndJoinAsAudience error: $e', stackTrace: s);
      _fail(AppStrings.happenedErrorAthnaInitializingLiveAlmshahdh);
    } finally {
      _joining = false;
    }
  }

  void _fail(String message) {
    if (_finished) return;
    _hostReturnTimer?.cancel();
    emit(
      state.copyWith(
        status: CustomerLiveStatus.error,
        errorMessage: message,
        isJoined: false,
        isReconnecting: false,
        clearSuccess: true,
      ),
    );
  }

  Future<void> _joinChannel(String channelName) async {
    final credentials = await LiveToken.fetch(channelName);
    final engine = _engine;
    if (_finished || engine == null) return;

    emit(
      state.copyWith(
        // A rejoin keeps the live on screen.
        status:
            state.status == CustomerLiveStatus.joined
                ? null
                : CustomerLiveStatus.joining,
        token: credentials.token,
        liveId: credentials.liveId,
        uid: credentials.uid,
        clearError: true,
      ),
    );

    await engine.joinChannel(
      token: credentials.token,
      channelId: channelName,
      uid: credentials.uid,
      options: const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleAudience,
        publishCameraTrack: false,
        publishMicrophoneTrack: false,
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
      ),
    );
  }

  Future<void> _initEngine() async {
    // A retry after a failed join starts from a clean engine.
    await _releaseEngine();
    emit(state.copyWith(status: CustomerLiveStatus.engineInitializing));

    final engine = await LiveEngine.create(appId);
    if (_closing) {
      await LiveEngine.release(engine);
      return;
    }
    _engine = engine;
    _registerEvents(engine);

    await engine.enableVideo();
    await engine.setClientRole(role: ClientRoleType.clientRoleAudience);
    await LiveEngine.setupAudio(engine, isViewer: true);
  }

  void _registerEvents(RtcEngine engine) {
    engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          _rejoins = 0;
          emit(
            state.copyWith(
              status: CustomerLiveStatus.joined,
              isJoined: true,
              isReconnecting: false,
              clearError: true,
            ),
          );
          unawaited(_applyPlayback());
        },
        onRejoinChannelSuccess: (RtcConnection connection, int elapsed) {
          emit(state.copyWith(isJoined: true, isReconnecting: false));
          unawaited(_applyPlayback());
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          _hostReturnTimer?.cancel();
          emit(
            state.copyWith(
              remoteUid: remoteUid,
              status: CustomerLiveStatus.joined,
              isJoined: true,
              isHostAway: false,
              isHostVideoOn: true,
              clearError: true,
            ),
          );
        },
        onUserOffline: (
          RtcConnection connection,
          int remoteUid,
          UserOfflineReasonType reason,
        ) {
          if (remoteUid != state.remoteUid) return;
          if (reason == UserOfflineReasonType.userOfflineQuit) {
            unawaited(finishLive());
          } else {
            _waitForHost();
          }
        },
        onUserMuteVideo: (RtcConnection connection, int remoteUid, bool muted) {
          if (remoteUid != state.remoteUid) return;
          emit(state.copyWith(isHostVideoOn: !muted));
        },
        onRemoteVideoStateChanged: (
          RtcConnection connection,
          int remoteUid,
          RemoteVideoState videoState,
          RemoteVideoStateReason reason,
          int elapsed,
        ) {
          if (remoteUid != state.remoteUid) return;
          if (reason ==
                  RemoteVideoStateReason.remoteVideoStateReasonRemoteMuted ||
              reason ==
                  RemoteVideoStateReason
                      .remoteVideoStateReasonSdkInBackground) {
            emit(state.copyWith(isHostVideoOn: false));
          } else if (videoState == RemoteVideoState.remoteVideoStateDecoding) {
            emit(state.copyWith(isHostVideoOn: true));
          }
        },
        onAudioRoutingChanged:
            (int route) => LiveEngine.onAudioRouteChanged(_engine, route),
        // Reported for recoverable problems too. Real failures arrive through
        // onConnectionStateChanged or as an exception from joinChannel.
        onError: (ErrorCodeType err, String msg) {
          log('live viewer: agora error ${err.name} $msg');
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
            (RtcConnection connection, String token) => renewToken(),
        onRequestToken: (RtcConnection connection) => renewToken(),
      ),
    );
  }

  void _onConnectionFailed(ConnectionChangedReasonType reason) {
    log('live viewer: connection failed: ${reason.name}');
    if (_finished) return;

    if (reason == ConnectionChangedReasonType.connectionChangedBannedByServer) {
      unawaited(finishLive());
    } else if (state.isJoined) {
      unawaited(_rejoin());
    } else {
      _fail(AppStrings.happenedErrorAthnaAlandmamLlbth);
    }
  }

  /// The SDK gave up on the connection (token expired, or offline for long):
  /// join again with a new token.
  Future<void> _rejoin() async {
    if (_rejoining) return;
    _rejoining = true;
    emit(state.copyWith(isReconnecting: true));

    try {
      while (_rejoins < _maxRejoins) {
        _rejoins++;
        await Future<void>.delayed(const Duration(seconds: 3));
        final engine = _engine;
        if (_finished || engine == null) return;
        try {
          await LiveEngine.attempt('leaveChannel', engine.leaveChannel);
          await _joinChannel(state.channelName!);
          return;
        } catch (e) {
          log('live viewer: rejoin failed: $e');
        }
      }
      _fail(AppStrings.happenedErrorAthnaAlandmamLlbth);
    } finally {
      _rejoining = false;
    }
  }

  void _waitForHost() {
    emit(state.copyWith(isHostAway: true, clearRemoteUid: true));
    _hostReturnTimer?.cancel();
    _hostReturnTimer = Timer(_hostReturnTimeout, finishLive);
  }

  /// The seller or the server ended the live.
  Future<void> finishLive() async {
    if (_finished) return;
    _hostReturnTimer?.cancel();
    emit(
      state.copyWith(
        status: CustomerLiveStatus.liveEnded,
        isLiveEnded: true,
        isJoined: false,
        isReconnecting: false,
        isHostAway: false,
        clearRemoteUid: true,
        clearError: true,
      ),
    );
    // Released in close(), once its video view is off the screen.
    final engine = _engine;
    if (engine != null) {
      await LiveEngine.attempt('leaveChannel', engine.leaveChannel);
    }
  }

  void _setInBackground(bool value) {
    if (_inBackground == value) return;
    _inBackground = value;
    unawaited(_applyPlayback());
  }

  Future<void> toggleSound() async {
    emit(state.copyWith(isSoundOn: !state.isSoundOn));
    await _applyPlayback();
  }

  Future<void> _applyPlayback() async {
    final engine = _engine;
    if (engine == null) return;

    await LiveEngine.attempt(
      'muteAllRemoteAudioStreams',
      () => engine.muteAllRemoteAudioStreams(_inBackground || !state.isSoundOn),
    );
    await LiveEngine.attempt(
      'muteAllRemoteVideoStreams',
      () => engine.muteAllRemoteVideoStreams(_inBackground),
    );
    if (!_inBackground && state.isJoined) await LiveEngine.forceSpeaker(engine);
  }

  Future<void> renewToken() async {
    final channelName = state.channelName;
    if (_finished || channelName == null || channelName.isEmpty) return;

    try {
      final credentials = await LiveToken.fetch(channelName);
      if (_finished) return;
      await _engine?.renewToken(credentials.token);
      emit(state.copyWith(token: credentials.token));
    } catch (e) {
      // When the token does expire, the connection fails and _rejoin runs.
      log('live viewer: renew token failed: $e');
    }
  }

  Future<void> _releaseEngine() async {
    final engine = _engine;
    _engine = null;
    if (engine != null) await LiveEngine.release(engine);
  }

  @override
  Future<void> close() async {
    _closing = true;
    _lifecycle.dispose();
    _hostReturnTimer?.cancel();
    await _releaseEngine();
    return super.close();
  }
}
