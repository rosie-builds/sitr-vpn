/// A server as the app knows it: a WireGuard config plus a name and a measured latency.
class VpnProfile {
  const VpnProfile({
    required this.id,
    required this.name,
    required this.config,
    required this.endpointHost,
    required this.endpointPort,
    required this.address,
    this.dns,
    this.latencyMs,
  });

  final String id;
  final String name;
  final String config;
  final String endpointHost;
  final int endpointPort;
  final String address;
  final String? dns;
  final int? latencyMs;

  String get endpoint => '$endpointHost:$endpointPort';

  VpnProfile copyWith({String? name, int? latencyMs, bool clearLatency = false}) {
    return VpnProfile(
      id: id,
      name: name ?? this.name,
      config: config,
      endpointHost: endpointHost,
      endpointPort: endpointPort,
      address: address,
      dns: dns,
      latencyMs: clearLatency ? null : (latencyMs ?? this.latencyMs),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'config': config,
        'endpointHost': endpointHost,
        'endpointPort': endpointPort,
        'address': address,
        'dns': dns,
        'latencyMs': latencyMs,
      };

  static VpnProfile? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final config = json['config'];
    if (id is! String || name is! String || config is! String) return null;
    return VpnProfile(
      id: id,
      name: name,
      config: config,
      endpointHost: (json['endpointHost'] as String?) ?? '',
      endpointPort: (json['endpointPort'] as num?)?.toInt() ?? 51820,
      address: (json['address'] as String?) ?? '',
      dns: json['dns'] as String?,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
    );
  }
}

enum TunnelState { down, connecting, up, disconnecting, error }

class EngineStats {
  const EngineStats({required this.state, required this.rx, required this.tx});

  const EngineStats.down() : state = TunnelState.down, rx = 0, tx = 0;

  final TunnelState state;
  final int rx;
  final int tx;
}
