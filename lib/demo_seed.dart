import 'models.dart';

/// Preview-only server list. These configs point at documentation hostnames and exist
/// so the UI can be designed and screenshotted on a machine with no Android device.
/// The Android build starts with an empty list and only ever uses configs the user
/// imports, so nothing fake can ever be dialled.
List<VpnProfile> demoProfiles() => const [
  VpnProfile(
    id: 'demo-1',
    name: 'فرانكفورت',
    endpointHost: 'de1.sitr.example.com',
    endpointPort: 51820,
    address: '10.8.0.2/32',
    dns: '1.1.1.1, 1.0.0.1',
    latencyMs: 18,
    config: '''[Interface]
PrivateKey = AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=
Address = 10.8.0.2/32
DNS = 1.1.1.1, 1.0.0.1

[Peer]
PublicKey = AQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQE=
PresharedKey = AgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgI=
Endpoint = de1.sitr.example.com:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
''',
  ),
  VpnProfile(
    id: 'demo-2',
    name: 'أمستردام',
    endpointHost: 'nl1.sitr.example.com',
    endpointPort: 51820,
    address: '10.8.0.3/32',
    dns: '1.1.1.1, 1.0.0.1',
    latencyMs: 42,
    config: '''[Interface]
PrivateKey = AwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwM=
Address = 10.8.0.3/32
DNS = 1.1.1.1, 1.0.0.1

[Peer]
PublicKey = BAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQ=
PresharedKey = BQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQU=
Endpoint = nl1.sitr.example.com:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
''',
  ),
  VpnProfile(
    id: 'demo-3',
    name: 'إسطنبول',
    endpointHost: 'tr1.sitr.example.com',
    endpointPort: 51820,
    address: '10.8.0.4/32',
    dns: '1.1.1.1, 1.0.0.1',
    latencyMs: 67,
    config: '''[Interface]
PrivateKey = BgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgY=
Address = 10.8.0.4/32
DNS = 1.1.1.1, 1.0.0.1

[Peer]
PublicKey = BwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwc=
PresharedKey = CAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg=
Endpoint = tr1.sitr.example.com:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
''',
  ),
  VpnProfile(
    id: 'demo-4',
    name: 'دبي',
    endpointHost: 'ae1.sitr.example.com',
    endpointPort: 51820,
    address: '10.8.0.5/32',
    dns: '1.1.1.1, 1.0.0.1',
    latencyMs: 95,
    config: '''[Interface]
PrivateKey = CQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQk=
Address = 10.8.0.5/32
DNS = 1.1.1.1, 1.0.0.1

[Peer]
PublicKey = CgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgo=
PresharedKey = CwsLCwsLCwsLCwsLCwsLCwsLCwsLCwsLCwsLCwsLCws=
Endpoint = ae1.sitr.example.com:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
''',
  ),
];
