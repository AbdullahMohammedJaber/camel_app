import 'package:equatable/equatable.dart';

enum CustomerLiveStatus {
  initial,
  loading,
  engineInitializing,
  tokenLoading,
  joining,
  joined,
  liveEnded,
  error,
}

class LiveCustomerState extends Equatable {
  final CustomerLiveStatus status;
  final String? errorMessage;
  final String? successMessage;

  final String? id;
  final String? liveId;
  final String? channelName;
  final String? token;
  final int? uid;

  final int? remoteUid;
  final bool isJoined;
  final bool isLiveEnded;
  final bool isLoadingDetails;

  /// The viewer's own mute button.
  final bool isSoundOn;

  /// This phone lost the live and is getting it back.
  final bool isReconnecting;

  /// The seller dropped out without ending the live, and may return.
  final bool isHostAway;

  /// False while the seller's camera is off or their app is in background.
  final bool isHostVideoOn;

  const LiveCustomerState({
    this.status = CustomerLiveStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.id,
    this.liveId,
    this.channelName,
    this.token,
    this.uid,
    this.remoteUid,
    this.isJoined = false,
    this.isLiveEnded = false,
    this.isLoadingDetails = false,
    this.isSoundOn = true,
    this.isReconnecting = false,
    this.isHostAway = false,
    this.isHostVideoOn = true,
  });

  LiveCustomerState copyWith({
    CustomerLiveStatus? status,
    String? errorMessage,
    String? successMessage,
    String? id,
    String? liveId,
    String? channelName,
    String? token,
    int? uid,
    int? remoteUid,
    bool? isJoined,
    bool? isLiveEnded,
    bool? isLoadingDetails,
    bool? isSoundOn,
    bool? isReconnecting,
    bool? isHostAway,
    bool? isHostVideoOn,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearRemoteUid = false,
  }) {
    return LiveCustomerState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      id: id ?? this.id,
      liveId: liveId ?? this.liveId,
      channelName: channelName ?? this.channelName,
      token: token ?? this.token,
      uid: uid ?? this.uid,
      remoteUid: clearRemoteUid ? null : (remoteUid ?? this.remoteUid),
      isJoined: isJoined ?? this.isJoined,
      isLiveEnded: isLiveEnded ?? this.isLiveEnded,
      isLoadingDetails: isLoadingDetails ?? this.isLoadingDetails,
      isSoundOn: isSoundOn ?? this.isSoundOn,
      isReconnecting: isReconnecting ?? this.isReconnecting,
      isHostAway: isHostAway ?? this.isHostAway,
      isHostVideoOn: isHostVideoOn ?? this.isHostVideoOn,
    );
  }

  @override
  List<Object?> get props => [
    status,
    errorMessage,
    successMessage,
    id,
    liveId,
    channelName,
    token,
    uid,
    remoteUid,
    isJoined,
    isLiveEnded,
    isLoadingDetails,
    isSoundOn,
    isReconnecting,
    isHostAway,
    isHostVideoOn,
  ];
}
