/// Address of your SinPlay sync server (see server/README.md).
///
/// Deploy the server once, then paste its wss:// address here, or enter it
/// inside the app: Settings -> Long Distance server.
///
/// Use wss:// (secure) for real use. Plain ws:// only works for local testing.
const String kDefaultServerUrl = 'wss://YOUR-SERVER.onrender.com';

bool isPlaceholderServer(String url) => url.contains('YOUR-SERVER');

bool isValidServerUrl(String url) {
  final u = Uri.tryParse(url.trim());
  return u != null &&
      (u.scheme == 'ws' || u.scheme == 'wss') &&
      u.host.isNotEmpty;
}
