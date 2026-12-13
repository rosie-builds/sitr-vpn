/// Parses the wg-quick format that WireGuard's own clients export, which is what the
/// server kit hands out as a .conf file. Keys are matched case-insensitively the way
/// wg-quick does it, and every value is validated before the tunnel ever sees it.
enum ConfigProblem { noSections, missingPrivateKey, missingPublicKey, missingEndpoint, missingAddress, badKey, badEndpoint }

class WgParseResult {
  const WgParseResult.ok(this.config) : problem = null;

  const WgParseResult.failed(this.problem) : config = null;

  final WgConfig? config;
  final ConfigProblem? problem;

  bool get isOk => config != null;
}

class WgConfig {
  WgConfig({required this.interface, required this.peer});

  /// Lower-cased keys of the [Interface] section.
  final Map<String, String> interface;

  /// Lower-cased keys of the first [Peer] section.
  final Map<String, String> peer;

  String get address => interface['address'] ?? '';
  String? get dns => interface['dns'];
  String get privateKey => interface['privatekey'] ?? '';
  String get publicKey => peer['publickey'] ?? '';
  String get endpoint => peer['endpoint'] ?? '';
  String get allowedIps => peer['allowedips'] ?? '';

  String get endpointHost {
    final e = endpoint;
    final idx = e.lastIndexOf(':');
    return idx == -1 ? e : e.substring(0, idx);
  }

  int get endpointPort {
    final e = endpoint;
    final idx = e.lastIndexOf(':');
    if (idx == -1) return 51820;
    return int.tryParse(e.substring(idx + 1)) ?? 51820;
  }

  static bool _isKey(String value) {
    final v = value.trim();
    if (v.length != 44 || !v.endsWith('=')) return false;
    return RegExp(r'^[A-Za-z0-9+/]{43}=$').hasMatch(v);
  }

  static WgParseResult parse(String raw) {
    final text = raw.replaceAll('\r\n', '\n').trim();
    if (!text.contains('[')) return const WgParseResult.failed(ConfigProblem.noSections);

    final sections = <String, Map<String, String>>{};
    String? current;
    for (final line in text.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#') || trimmed.startsWith(';')) continue;
      if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
        current = trimmed.substring(1, trimmed.length - 1).trim().toLowerCase();
        sections.putIfAbsent(current, () => <String, String>{});
        continue;
      }
      final eq = trimmed.indexOf('=');
      if (eq <= 0 || current == null) continue;
      final key = trimmed.substring(0, eq).trim().toLowerCase();
      final value = trimmed.substring(eq + 1).trim();
      sections[current]![key] = value;
    }

    final iface = sections['interface'];
    final peer = sections['peer'];
    if (iface == null || peer == null) {
      return const WgParseResult.failed(ConfigProblem.noSections);
    }

    final privateKey = iface['privatekey'] ?? '';
    if (privateKey.isEmpty) return const WgParseResult.failed(ConfigProblem.missingPrivateKey);
    final publicKey = peer['publickey'] ?? '';
    if (publicKey.isEmpty) return const WgParseResult.failed(ConfigProblem.missingPublicKey);
    if (!_isKey(privateKey) || !_isKey(publicKey)) {
      return const WgParseResult.failed(ConfigProblem.badKey);
    }

    final endpoint = peer['endpoint'] ?? '';
    if (endpoint.isEmpty) return const WgParseResult.failed(ConfigProblem.missingEndpoint);
    final colon = endpoint.lastIndexOf(':');
    final port = colon == -1 ? null : int.tryParse(endpoint.substring(colon + 1));
    if (colon <= 0 || port == null || port < 1 || port > 65535) {
      return const WgParseResult.failed(ConfigProblem.badEndpoint);
    }

    if ((iface['address'] ?? '').isEmpty) {
      return const WgParseResult.failed(ConfigProblem.missingAddress);
    }

    return WgParseResult.ok(WgConfig(interface: iface, peer: peer));
  }
}
