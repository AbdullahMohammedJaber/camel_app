import 'package:camel_market/core/server/dio_helper.dart';
import 'dart:async';

import 'package:signalr_netcore/hub_connection.dart';
import 'package:signalr_netcore/hub_connection_builder.dart';
import 'package:signalr_netcore/http_connection_options.dart';

class LiveReportStopSignalrService {
  static const String liveEndedEvent = 'LiveEnded';

  HubConnection? _connection;

  final StreamController<Object?> _stopController =
      StreamController<Object?>.broadcast();

  Stream<Object?> get stopStream => _stopController.stream;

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

    _connection!.on(liveEndedEvent, (arguments) {
      _stopController.add(_firstNonNull(arguments));
    });

    await _connection!.start();
    await _connection!.invoke('JoinLive', args: [channelName]);
  }

  Object? _firstNonNull(List<Object?>? arguments) {
    if (arguments == null || arguments.isEmpty) return null;

    for (final argument in arguments) {
      if (argument != null) return argument;
    }

    return null;
  }

  Future<void> disconnect() async {
    try {
      await _connection?.stop();
    } catch (_) {}
    _connection = null;
  }

  Future<void> dispose() async {
    await disconnect();
    await _stopController.close();
  }
}
