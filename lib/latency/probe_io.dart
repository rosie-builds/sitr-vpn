import 'dart:io';

/// Real measurement, not a fake number: time a TCP handshake to the server's
/// WireGuard endpoint. A refused connection still measures the round trip.
Future<int?> probeLatency(String host, int port) async {
  final sw = Stopwatch()..start();
  try {
    final socket = await Socket.connect(host, port, timeout: const Duration(seconds: 3));
    socket.destroy();
    return sw.elapsedMilliseconds;
  } on SocketException catch (e) {
    // A reset or a refusal means something answered, so the timing is still real.
    if (e.osError != null && e.message.contains('refused')) {
      return sw.elapsedMilliseconds;
    }
    return null;
  } catch (_) {
    return null;
  }
}
