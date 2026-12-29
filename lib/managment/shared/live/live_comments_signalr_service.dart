import 'dart:async';

import 'package:camel_market/core/data/response/live/live_commint_model.dart';
import 'package:camel_market/managment/shared/live/live_hub_connection.dart';

class LiveCommentsService {
  late final LiveHubConnection _hub = LiveHubConnection({
    'ReceiveComment': (arguments) {
      if (arguments == null || arguments.isEmpty) return;
      _commentsController.add(LiveCommentModel.fromSignalRArguments(arguments));
    },
    'ViewerCountUpdated': (arguments) {
      if (arguments == null || arguments.isEmpty) return;
      _viewerCountController.add(_readViewerCount(arguments));
    },
    // The payload may hold the reason, e.g. too many reports.
    'LiveEnded':
        (arguments) => _liveEndedController.add(
          arguments?.firstWhere((a) => a != null, orElse: () => null),
        ),
  });

  final StreamController<LiveCommentModel> _commentsController =
      StreamController<LiveCommentModel>.broadcast();

  final StreamController<int> _viewerCountController =
      StreamController<int>.broadcast();

  final StreamController<Object?> _liveEndedController =
      StreamController<Object?>.broadcast();

  Stream<LiveCommentModel> get commentsStream => _commentsController.stream;
  Stream<int> get viewerCountStream => _viewerCountController.stream;
  Stream<Object?> get liveEndedStream => _liveEndedController.stream;

  Future<void> connect({
    required String baseUrl,
    required String channelName,
    String? accessToken,
  }) => _hub.connect(
    baseUrl: baseUrl,
    channelName: channelName,
    accessToken: accessToken,
  );

  int _readViewerCount(List<Object?> arguments) {
    final first = arguments.first;

    if (first is int) return first;

    if (first is num) return first.toInt();

    if (first is Map) {
      final data = Map<String, dynamic>.from(first);
      for (final key in const [
        'viewerCount',
        'viewersCount',
        'viewers',
        'count',
        'total',
      ]) {
        final value = data[key];
        if (value is int) return value;
        if (value is num) return value.toInt();
        final parsed = int.tryParse(value?.toString() ?? '');
        if (parsed != null) return parsed;
      }
    }

    return int.tryParse(first.toString()) ?? 0;
  }

  Future<void> dispose() async {
    await _hub.dispose();
    await _commentsController.close();
    await _viewerCountController.close();
    await _liveEndedController.close();
  }
}
