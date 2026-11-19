import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

typedef Json = Map<String, dynamic>;

/// Thin WebSocket wrapper: connect, send JSON, receive JSON, heartbeat.
class OnlineService {
  OnlineService({required this.onMessage, required this.onClosed});

  final void Function(Json message) onMessage;

  /// Called when the socket drops without [close] being called.
  final void Function() onClosed;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  Timer? _ping;
  bool _closing = false;

  bool get isOpen => _channel != null;

  /// Free hosting tiers may need up to a minute to wake up, hence the long timeout.
  Future<void> connect(
    String url, {
    Duration timeout = const Duration(seconds: 60),
  }) async {
    await close();
    _closing = false;
    final channel = WebSocketChannel.connect(Uri.parse(url));
    try {
      await channel.ready.timeout(timeout);
    } catch (_) {
      try {
        await channel.sink.close();
      } catch (_) {}
      rethrow;
    }
    _channel = channel;
    _sub = channel.stream.listen(
      (dynamic data) {
        if (data is! String) return;
        try {
          final decoded = jsonDecode(data);
          if (decoded is Map<String, dynamic>) onMessage(decoded);
        } catch (_) {
          // Ignore malformed frames.
        }
      },
      onDone: _dropped,
      onError: (Object _) => _dropped(),
      cancelOnError: true,
    );
    _ping = Timer.periodic(const Duration(seconds: 20), (_) {
      send(<String, dynamic>{'t': 'ping'});
    });
  }

  void send(Json message) {
    final ch = _channel;
    if (ch == null) return;
    try {
      ch.sink.add(jsonEncode(message));
    } catch (_) {
      _dropped();
    }
  }

  void _dropped() {
    if (_closing || _channel == null) return;
    _cleanup();
    onClosed();
  }

  void _cleanup() {
    _ping?.cancel();
    _ping = null;
    _sub?.cancel();
    _sub = null;
    final ch = _channel;
    _channel = null;
    if (ch != null) {
      try {
        ch.sink.close();
      } catch (_) {}
    }
  }

  Future<void> close() async {
    _closing = true;
    _cleanup();
  }
}
