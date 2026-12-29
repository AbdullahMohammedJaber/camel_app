import 'package:equatable/equatable.dart';

enum SellerLiveStatus {
  initial,
  preparing,
  previewReady,
  starting,
  live,
  ending,
  ended,
  error,
  permissionDenied,
}

class SellerLiveState extends Equatable {
  final SellerLiveStatus status;

  final String title;
  final String description;

  final bool isCameraOn;
  final bool isMicOn;
  final bool isPreviewReady;
  final bool isJoined;

  /// The connection dropped and is being restored; the live is still open.
  final bool isReconnecting;

  final String? liveId;
  final String? channelName;
  final String? token;
  final int? uid;

  final String? errorMessage;
  final String? successMessage;
  final dynamic id;

  /// When the live must stop on its own.
  final DateTime? endsAt;
  const SellerLiveState({
    this.endsAt,
    this.status = SellerLiveStatus.initial,
    this.title = '',
    this.description = '',
    this.isCameraOn = true,
    this.id,
    this.isMicOn = true,
    this.isPreviewReady = false,
    this.isJoined = false,
    this.isReconnecting = false,
    this.liveId,
    this.channelName,
    this.token,
    this.uid,
    this.errorMessage,
    this.successMessage,
  });

  SellerLiveState copyWith({
    SellerLiveStatus? status,
    String? title,
    String? description,
    bool? isCameraOn,
    bool? isMicOn,
    bool? isPreviewReady,
    bool? isJoined,
    bool? isReconnecting,
    String? liveId,
    String? channelName,
    String? token,
    int? uid,
    dynamic id,
    String? errorMessage,
    String? successMessage,
    DateTime? endsAt,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearEndsAt = false,
  }) {
    return SellerLiveState(
      endsAt: clearEndsAt ? null : (endsAt ?? this.endsAt),
      status: status ?? this.status,
      title: title ?? this.title,
      description: description ?? this.description,
      isCameraOn: isCameraOn ?? this.isCameraOn,
      isMicOn: isMicOn ?? this.isMicOn,
      isPreviewReady: isPreviewReady ?? this.isPreviewReady,
      isJoined: isJoined ?? this.isJoined,
      isReconnecting: isReconnecting ?? this.isReconnecting,
      liveId: liveId ?? this.liveId,
      channelName: channelName ?? this.channelName,
      token: token ?? this.token,
      id: id ?? this.id,
      uid: uid ?? this.uid,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  bool get isFinishing =>
      status == SellerLiveStatus.ending || status == SellerLiveStatus.ended;

  /// Decided by the channel, not by [status]: an error while on air must not
  /// send the seller back to the "create live" page with the live running.
  bool get showsBroadcast => isJoined || isFinishing;

  bool get canStart =>
      title.trim().isNotEmpty &&
      description.trim().isNotEmpty &&
      isPreviewReady &&
      status != SellerLiveStatus.starting &&
      status != SellerLiveStatus.ending;

  @override
  List<Object?> get props => [
    status,
    title,
    description,
    isCameraOn,
    isMicOn,
    isPreviewReady,
    isJoined,
    isReconnecting,
    liveId,
    channelName,
    token,
    uid,
    errorMessage,
    successMessage,
    id,
    endsAt,
  ];
}
