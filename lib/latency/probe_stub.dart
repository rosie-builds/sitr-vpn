/// Web has no raw sockets, so latency stays unknown there.
Future<int?> probeLatency(String host, int port) async => null;
