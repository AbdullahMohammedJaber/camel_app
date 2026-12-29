import 'package:equatable/equatable.dart';
import 'package:camel_market/core/data/response/live/live_commint_model.dart';

enum LiveCommentsStatus { initial, connecting, connected, sending, error }

class LiveCommentsState extends Equatable {
  final LiveCommentsStatus status;
  final List<LiveCommentModel> comments;

  /// Connections in the live's group, as the server counts them. The seller's
  /// own connection is one of them: show [audienceCount] instead.
  final int viewerCount;
  final String currentMessage;
  final String? errorMessage;

  /// The server said the live is over.
  final bool isLiveEnded;

  /// What came with it, if anything (a text, or a map with `message`).
  final Object? liveEndedPayload;

  const LiveCommentsState({
    this.status = LiveCommentsStatus.initial,
    this.comments = const [],
    this.viewerCount = 0,
    this.currentMessage = '',
    this.errorMessage,
    this.isLiveEnded = false,
    this.liveEndedPayload,
  });

  int get audienceCount => viewerCount > 1 ? viewerCount - 1 : 0;

  LiveCommentsState copyWith({
    LiveCommentsStatus? status,
    List<LiveCommentModel>? comments,
    int? viewerCount,
    String? currentMessage,
    String? errorMessage,
    bool? isLiveEnded,
    Object? liveEndedPayload,
    bool clearError = false,
  }) {
    return LiveCommentsState(
      status: status ?? this.status,
      comments: comments ?? this.comments,
      viewerCount: viewerCount ?? this.viewerCount,
      currentMessage: currentMessage ?? this.currentMessage,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLiveEnded: isLiveEnded ?? this.isLiveEnded,
      liveEndedPayload: liveEndedPayload ?? this.liveEndedPayload,
    );
  }

  @override
  List<Object?> get props => [
    status,
    comments,
    viewerCount,
    currentMessage,
    errorMessage,
    isLiveEnded,
    liveEndedPayload,
  ];
}
