import 'dart:async';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:camel_market/core/server/dio_helper.dart';
import 'package:signalr_netcore/http_connection_options.dart';
import 'package:signalr_netcore/hub_connection.dart';
import 'package:signalr_netcore/hub_connection_builder.dart';

/// A `/liveHub` connection that stays in the live's group.
///
/// The server forgets the group when the connection drops, so `JoinLive` is
/// sent again after every reconnect. SignalR's own reconnect gives up after
/// about 40 seconds; after that this keeps retrying, and it reconnects at once
/// when the app returns from the background.
class LiveHubConnection {
  LiveHubConnection(this._handlers);

  static const List<int> _retrySeconds = [2, 5, 10, 20];

  final Map<String, void Function(List<Object?>? arguments)> _handlers;

  HubConnection? _connection;
  AppLifecycleListener? _lifecycle;
  Timer? _retryTimer;
  int _retries = 0;
  bool _opening = false;
  bool _disposed = false;

  late String _baseUrl;
  late String _channelName;
  String? _accessToken;

  /// Doesn't throw: a failed connection is retried in the background.
  Future<void> connect({
    required String baseUrl,
    required String channelName,
    String? accessToken,
  }) async {
    if (_disposed) return;
    _baseUrl = baseUrl;
    _channelName = channelName;
    _accessToken = accessToken;
    _lifecycle ??= AppLifecycleListener(onResume: _onResume);
    await _open();
  }

  void _onResume() {
    if (_connection?.state == HubConnectionState.Connected) return;
    _retries = 0;
    unawaited(_open());
  }

  Future<void> _open() async {
    if (_opening || _disposed) return;
    _opening = true;
    _retryTimer?.cancel();

    try {
      await _stop();
      if (_disposed) return;

      final accessToken = _accessToken;
      final connection =
          HubConnectionBuilder()
              .withUrl(
                '$_baseUrl/liveHub',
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
      _connection = connection;

      _handlers.forEach((event, handler) {
        connection.on(event, (arguments) {
          if (!_disposed) handler(arguments);
        });
      });
      connection.onreconnected(({connectionId}) => _rejoin(connection));
      connection.onclose(({error}) {
        if (identical(connection, _connection)) _scheduleRetry();
      });

      await connection.start();
      if (_disposed) return;
      await connection.invoke('JoinLive', args: [_channelName]);
      _retries = 0;
    } catch (e) {
      log('live hub: connect failed: $e');
      _scheduleRetry();
    } finally {
      _opening = false;
    }
  }

  Future<void> _rejoin(HubConnection connection) async {
    try {
      await connection.invoke('JoinLive', args: [_channelName]);
    } catch (e) {
      log('live hub: rejoin failed: $e');
      if (identical(connection, _connection)) _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    if (_disposed) return;
    final seconds = _retrySeconds[_retries.clamp(0, _retrySeconds.length - 1)];
    _retries++;
    _retryTimer?.cancel();
    _retryTimer = Timer(Duration(seconds: seconds), _open);
  }

  Future<void> _stop() async {
    final connection = _connection;
    // Cleared first, so onclose doesn't schedule a retry.
    _connection = null;
    try {
      await connection?.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    _lifecycle?.dispose();
    await _stop();
  }
}
