import 'package:flutter_test/flutter_test.dart';
import 'package:sitr/wg_config.dart';

const _sample = '''[Interface]
PrivateKey = AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=
Address = 10.8.0.2/32
DNS = 1.1.1.1, 1.0.0.1

[Peer]
PublicKey = AQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQE=
PresharedKey = AgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgI=
Endpoint = de1.example.com:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
''';

void main() {
  test('parses a wg-quick config exported by WireGuard', () {
    final result = WgConfig.parse(_sample);
    expect(result.isOk, isTrue);
    final config = result.config!;
    expect(config.endpointHost, 'de1.example.com');
    expect(config.endpointPort, 51820);
    expect(config.address, '10.8.0.2/32');
    expect(config.dns, '1.1.1.1, 1.0.0.1');
    expect(config.allowedIps, '0.0.0.0/0, ::/0');
  });

  test('accepts CRLF line endings and comments', () {
    final windows = _sample.replaceAll('\n', '\r\n').replaceFirst('[Peer]', '# a comment\r\n[Peer]');
    final result = WgConfig.parse(windows);
    expect(result.isOk, isTrue);
    expect(result.config!.endpointHost, 'de1.example.com');
  });

  test('rejects text with no sections', () {
    expect(WgConfig.parse('hello').problem, ConfigProblem.noSections);
  });

  test('rejects a config without a peer', () {
    const noPeer = '[Interface]\nPrivateKey = AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=\nAddress = 10.8.0.2/32\n';
    expect(WgConfig.parse(noPeer).problem, ConfigProblem.noSections);
  });

  test('rejects a key that is not 44 base64 characters', () {
    final broken = _sample.replaceFirst('PublicKey = AQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQE=', 'PublicKey = short');
    expect(WgConfig.parse(broken).problem, ConfigProblem.badKey);
  });

  test('rejects a missing endpoint', () {
    final broken = _sample.replaceFirst('Endpoint = de1.example.com:51820', '');
    expect(WgConfig.parse(broken).problem, ConfigProblem.missingEndpoint);
  });

  test('rejects an endpoint without a usable port', () {
    final broken = _sample.replaceFirst('Endpoint = de1.example.com:51820', 'Endpoint = de1.example.com:abc');
    expect(WgConfig.parse(broken).problem, ConfigProblem.badEndpoint);
  });

  test('rejects a missing address', () {
    final broken = _sample.replaceFirst('Address = 10.8.0.2/32', '');
    expect(WgConfig.parse(broken).problem, ConfigProblem.missingAddress);
  });
}
