import 'dart:io';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:camel_market/core/data/response/live/all_live_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/features/seller/root/root_seller_screen.dart';
import 'package:camel_market/features/seller/wallet/wallet_screen.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';

import 'live_seller_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class SellerLiveCubit extends Cubit<SellerLiveState> {
  SellerLiveCubit() : super(const SellerLiveState());

  static const String agoraAppId = 'd20905f569bc4127addb1684ddfdc0c0';

  RtcEngine? _engine;
  RtcEngine? get engine => _engine;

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

  Future<void> initPreview() async {
    if (state.isPreviewReady || state.status == SellerLiveStatus.preparing) {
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
      final granted = await _requestPermissions();
      if (!granted) {
        emit(
          state.copyWith(
            status: SellerLiveStatus.error,
            isPreviewReady: false,
            errorMessage: AppStrings.mustAlsmahBalkamyraWalmaykLardAlmaaynh,
          ),
        );
        return;
      }

      await disposeAgora();
      _engine = createAgoraRtcEngine();

      await _engine!.initialize(
        const RtcEngineContext(
          appId: agoraAppId,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        ),
      );

      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            emit(
              state.copyWith(
                status: SellerLiveStatus.live,
                isJoined: true,
                channelName:
                    connection.channelId?.isNotEmpty == true
                        ? connection.channelId
                        : state.channelName,
                uid: connection.localUid,
                successMessage: AppStrings.doneLoginToLiveStreamBnjah,
                clearError: true,
              ),
            );
          },
          onLeaveChannel: (RtcConnection connection, RtcStats stats) {
            emit(
              state.copyWith(
                status: SellerLiveStatus.previewReady,
                isJoined: false,
                clearError: true,
                clearSuccess: true,
              ),
            );
          },
          onError: (ErrorCodeType err, String msg) {
            emit(
              state.copyWith(
                status: SellerLiveStatus.error,
                errorMessage:
                    'Agora error: ${err.name} ${msg.isNotEmpty ? "- $msg" : ""}',
                clearSuccess: true,
              ),
            );
          },
          onConnectionStateChanged:
              (
                RtcConnection connection,
                ConnectionStateType stateType,
                ConnectionChangedReasonType reason,
              ) {},
        ),
      );

      await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

      await _engine!.enableVideo();
      await _engine!.enableAudio();
      await _engine!.enableLocalVideo(true);
      await _engine!.enableLocalAudio(true);

      await _engine!.muteLocalVideoStream(!state.isCameraOn);
      await _engine!.muteLocalAudioStream(!state.isMicOn);

      await _engine!.startPreview();

      emit(
        state.copyWith(
          status: SellerLiveStatus.previewReady,
          isPreviewReady: true,
          clearError: true,
          clearSuccess: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          isPreviewReady: false,
          errorMessage: AppStrings.fshlInInitializingPreviewCamera,
        ),
      );
    }
  }

  Future<bool> _requestPermissions() async {
    if (Platform.isAndroid || Platform.isIOS) {
      final cameraStatus = await Permission.camera.status;
      final microphoneStatus = await Permission.microphone.status;

      final permissionsToRequest = <Permission>[
        if (!cameraStatus.isGranted) Permission.camera,
        if (!microphoneStatus.isGranted) Permission.microphone,
      ];

      if (permissionsToRequest.isNotEmpty) {
        await permissionsToRequest.request();
      }

      final currentCameraStatus = await Permission.camera.status;
      final currentMicrophoneStatus = await Permission.microphone.status;

      final isGranted =
          currentCameraStatus.isGranted && currentMicrophoneStatus.isGranted;

      if (!isGranted &&
          Platform.isIOS &&
          (_needsSettings(currentCameraStatus) ||
              _needsSettings(currentMicrophoneStatus))) {
        await openAppSettings();
      }

      return isGranted;
    }
    return true;
  }

  bool _needsSettings(PermissionStatus status) {
    return status.isPermanentlyDenied || status.isRestricted;
  }

  Future<void> toggleCamera() async {
    if (_engine == null) return;

    final newValue = !state.isCameraOn;

    try {
      await _engine!.muteLocalVideoStream(!newValue);

      if (state.isJoined) {
        await _engine!.updateChannelMediaOptions(
          ChannelMediaOptions(
            clientRoleType: ClientRoleType.clientRoleBroadcaster,
            publishCameraTrack: newValue,
            publishMicrophoneTrack: state.isMicOn,
            autoSubscribeAudio: true,
            autoSubscribeVideo: true,
          ),
        );
      }

      emit(
        state.copyWith(
          isCameraOn: newValue,
          clearError: true,
          clearSuccess: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          errorMessage: AppStrings.failedChangeHalhCamera,
          clearSuccess: true,
        ),
      );
    }
  }

  Future<void> toggleMic() async {
    if (_engine == null) return;

    final newValue = !state.isMicOn;

    try {
      await _engine!.muteLocalAudioStream(!newValue);

      if (state.isJoined) {
        await _engine!.updateChannelMediaOptions(
          ChannelMediaOptions(
            clientRoleType: ClientRoleType.clientRoleBroadcaster,
            publishCameraTrack: state.isCameraOn,
            publishMicrophoneTrack: newValue,
            autoSubscribeAudio: true,
            autoSubscribeVideo: true,
          ),
        );
      }

      emit(
        state.copyWith(isMicOn: newValue, clearError: true, clearSuccess: true),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          errorMessage: AppStrings.failedChangeHalhAlmayk,
          clearSuccess: true,
        ),
      );
    }
  }

  Future<void> switchCamera() async {
    if (_engine == null) return;

    try {
      await _engine!.switchCamera();
    } catch (_) {
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          errorMessage: AppStrings.failedTbdylCamera,
          clearSuccess: true,
        ),
      );
    }
  }

  Future<void> startLive(
    BuildContext context, {
    required int featurePlanId,
  }) async {
    if (!state.isPreviewReady || _engine == null) {
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          errorMessage: AppStrings.lmIsPrepareAlmaaynhYet,
          clearSuccess: true,
        ),
      );
      return;
    }
    if (state.title.trim().isEmpty) {
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          errorMessage: AppStrings.yrjaEnterTitleLiveStream,
          clearSuccess: true,
        ),
      );
      return;
    }

    if (state.description.trim().isEmpty) {
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          errorMessage: AppStrings.yrjaEnterWsfLiveStream,
          clearSuccess: true,
        ),
      );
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
      final startResult = await UserCaseState().liveSellerUserCase.startLive(
        describtion: state.description,
        featurePlanId: featurePlanId,
        title: state.title,
      );

      startResult.handle(
        onSuccess: (startData) async {
          final String channelName = startData['data']['channel_Name'];
          final int id = startData['data']['live_Id'];
          final tokenResult = await UserCaseState().liveSellerUserCase.getToken(
            channleName: channelName,
          );

          tokenResult.handle(
            onSuccess: (tokenData) async {
              final String token = (tokenData['token']['token']).toString();
              final String liveId = (tokenData['token']['live_Id']).toString();
              final String userId = (tokenData['token']['uid']).toString();

              if (token.isEmpty) {
                emit(
                  state.copyWith(
                    status: SellerLiveStatus.error,
                    errorMessage: AppStrings.lmIsAstlamAltwknFromAlsyrfr,
                    clearSuccess: true,
                  ),
                );
                return;
              }

              emit(
                state.copyWith(
                  channelName: channelName,
                  token: token,
                  liveId: liveId,
                  clearError: true,
                  clearSuccess: true,
                  id: id,
                ),
              );
              await _engine!.joinChannel(
                token: token,
                channelId: channelName,
                uid: int.parse(userId),
                options: ChannelMediaOptions(
                  clientRoleType: ClientRoleType.clientRoleBroadcaster,
                  publishCameraTrack: state.isCameraOn,
                  publishMicrophoneTrack: state.isMicOn,
                  autoSubscribeAudio: true,
                  autoSubscribeVideo: true,
                ),
              );
            },
            onFailed: (message, code) {
              emit(
                state.copyWith(
                  status: SellerLiveStatus.error,
                  errorMessage: message,
                  clearSuccess: true,
                ),
              );
            },
          );
        },
        onFailed: (message, code) {
          emit(
            state.copyWith(
              status: SellerLiveStatus.error,
              errorMessage: message,
              clearSuccess: true,
            ),
          );
          if (code == 407) {
            ToWithFade(context, WalletScreen());
          }
        },
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          errorMessage: AppStrings.happenedErrorAthnaStartLiveStream,
          clearSuccess: true,
        ),
      );
    }
  }

  Future<void> joinExistingLive(LiveResponseItem live) async {
    final channelName = live.channelName?.trim();
    if (channelName == null || channelName.isEmpty) {
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          errorMessage: 'تعذر فتح البث، اسم القناة غير متوفر',
          clearSuccess: true,
        ),
      );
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
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      await initPreview();

      if (_engine == null || !state.isPreviewReady) {
        if (state.errorMessage == null || state.errorMessage!.isEmpty) {
          emit(
            state.copyWith(
              status: SellerLiveStatus.error,
              errorMessage: AppStrings.fshlInInitializingPreviewCamera,
              clearSuccess: true,
            ),
          );
        }
        return;
      }

      emit(
        state.copyWith(
          status: SellerLiveStatus.starting,
          channelName: channelName,
          liveId: live.id?.toString(),
          id: live.id,
          clearError: true,
          clearSuccess: true,
        ),
      );

      final tokenResult = await UserCaseState().liveSellerUserCase.getToken(
        channleName: channelName,
      );

      tokenResult.handle(
        onSuccess: (tokenData) async {
          final String token = (tokenData['token']['token']).toString();
          final String liveId = (tokenData['token']['live_Id']).toString();
          final String userId = (tokenData['token']['uid']).toString();

          if (token.isEmpty) {
            emit(
              state.copyWith(
                status: SellerLiveStatus.error,
                errorMessage: AppStrings.lmIsAstlamAltwknFromAlsyrfr,
                clearSuccess: true,
              ),
            );
            return;
          }

          emit(
            state.copyWith(
              channelName: channelName,
              token: token,
              liveId: liveId,
              id: live.id,
              clearError: true,
              clearSuccess: true,
            ),
          );

          await _engine!.joinChannel(
            token: token,
            channelId: channelName,
            uid: int.tryParse(userId) ?? 0,
            options: ChannelMediaOptions(
              clientRoleType: ClientRoleType.clientRoleBroadcaster,
              publishCameraTrack: state.isCameraOn,
              publishMicrophoneTrack: state.isMicOn,
              autoSubscribeAudio: true,
              autoSubscribeVideo: true,
            ),
          );
        },
        onFailed: (message, code) {
          emit(
            state.copyWith(
              status: SellerLiveStatus.error,
              errorMessage: message,
              clearSuccess: true,
            ),
          );
        },
        onNoInternet: () {
          emit(
            state.copyWith(
              status: SellerLiveStatus.error,
              errorMessage: AppStrings.noInternet,
              clearSuccess: true,
            ),
          );
        },
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          errorMessage: AppStrings.happenedErrorAthnaAlandmamLlbth,
          clearSuccess: true,
        ),
      );
    }
  }

  Future<void> endLive() async {
    emit(
      state.copyWith(
        status: SellerLiveStatus.ending,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      showBoatToast();
      final result = await UserCaseState().liveSellerUserCase.endLive(
        id: state.id,
      );
      result.handle(
        onSuccess: (data) async {
          if (_engine != null && state.isJoined) {
            await _engine!.leaveChannel();
          }

          await _engine?.muteLocalVideoStream(!state.isCameraOn);
          await _engine?.muteLocalAudioStream(!state.isMicOn);
          emit(
            state.copyWith(
              status: SellerLiveStatus.previewReady,
              isJoined: false,
              liveId: null,
              channelName: null,
              token: null,
              uid: null,
              successMessage: AppStrings.doneInhaLiveStream,
              clearError: true,
            ),
          );
          toRemoveAll(RootSellerScreen());
        },
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SellerLiveStatus.error,
          errorMessage: AppStrings.happenedErrorAthnaInhaLiveStream,
        ),
      );
    }
  }

  Future<void> leaveLiveStoppedByReports() async {
    if (state.status == SellerLiveStatus.ending) return;

    emit(
      state.copyWith(
        status: SellerLiveStatus.ending,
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
        successMessage: AppStrings.doneInhaLiveStream,
        clearError: true,
      ),
    );

    toRemoveAll(RootSellerScreen());
  }

  Future<void> disposeAgora() async {
    try {
      if (_engine != null) {
        if (state.isJoined) {
          await _engine!.leaveChannel();
        }
        await _engine!.stopPreview();
        await _engine!.release();
      }
      _engine = null;
    } catch (_) {}
  }

  @override
  Future<void> close() async {
    await disposeAgora();
    return super.close();
  }
}
