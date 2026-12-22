import 'package:camel_market/core/server/dio_helper.dart';
import 'dart:async';

import 'package:camel_market/core/data/response/live/live_commint_model.dart';
import 'package:signalr_netcore/hub_connection.dart';
import 'package:signalr_netcore/hub_connection_builder.dart';
import 'package:signalr_netcore/http_connection_options.dart';

class LiveCommentsService {
  HubConnection? _connection;

  final StreamController<LiveCommentModel> _commentsController =
      StreamController<LiveCommentModel>.broadcast();

  final StreamController<int> _viewerCountController =
      StreamController<int>.broadcast();

  Stream<LiveCommentModel> get commentsStream => _commentsController.stream;
  Stream<int> get viewerCountStream => _viewerCountController.stream;

  Future<void> connect({
    required String baseUrl,
    required String channelName,
    String? accessToken,
  }) async {
    await disconnect();

    _connection =
        HubConnectionBuilder()
            .withUrl(
              '$baseUrl/liveHub',
              options: HttpConnectionOptions(
                accessTokenFactory:
                    accessToken != null
                        ? () async =>
                            await DioClient.freshAccessToken() ?? accessToken
                        : null,
              ),
            )
            .withAutomaticReconnect()
            .build();

    _connection!.on('ReceiveComment', (arguments) {
      if (arguments == null || arguments.isEmpty) return;
      _commentsController.add(LiveCommentModel.fromSignalRArguments(arguments));
    });

    _connection!.on('ViewerCountUpdated', (arguments) {
      if (arguments == null || arguments.isEmpty) return;
      final count = _readViewerCount(arguments);
      _viewerCountController.add(count);
    });

    await _connection!.start();

    await _connection!.invoke('JoinLive', args: [channelName]);
  }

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

  Future<void> disconnect() async {
    try {
      await _connection?.stop();
    } catch (_) {}
    _connection = null;
  }

  Future<void> dispose() async {
    await disconnect();
    await _commentsController.close();
    await _viewerCountController.close();
  }
}
