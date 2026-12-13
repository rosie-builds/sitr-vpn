import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'models.dart';

/// What the UI needs from whatever is actually moving packets.
abstract class VpnEngine {
  /// Shown in settings so it is obvious which backend is in use.
  String get label;

  /// True only when a real tunnel can be brought up on this platform.
  bool get canTunnel;

  Future<void> init();

  /// Asks Android for VPN consent. Returns false when the user said no.
  Future<bool> requestPermission();

  Future<void> up({required String name, required String config});

  Future<void> down();

  Future<EngineStats> poll();

  Stream<TunnelState> get states;

  Future<void> dispose();
}

TunnelState _parseState(String? raw) {
  switch (raw) {
    case 'UP':
      return TunnelState.up;
    case 'DOWN':
      return TunnelState.down;
    case 'TOGGLE':
      return TunnelState.connecting;
    default:
      return TunnelState.down;
  }
}

/// Android: talks to the official WireGuard tunnel library through a platform channel.
class NativeVpnEngine implements VpnEngine {
  static const _methods = MethodChannel('sitr/vpn');
  static const _events = EventChannel('sitr/vpn/events');

  final _stateController = StreamController<TunnelState>.broadcast();
  StreamSubscription<dynamic>? _sub;
  String _label = 'WireGuard tunnel library';

  @override
  String get label => _label;

  @override
  bool get canTunnel => true;

  @override
  Stream<TunnelState> get states => _stateController.stream;

  @override
  Future<void> init() async {
    try {
      final version = await _methods.invokeMethod<String>('version');
      if (version != null && version.trim().isNotEmpty) {
        _label = version.trim();
      }
    } on PlatformException {
      // Keep the default label; the channel still works for connect/disconnect.
    }
    _sub = _events.receiveBroadcastStream().listen(
      (event) => _stateController.add(_parseState(event?.toString())),
      onError: (Object _) {},
    );
  }

  @override
  Future<bool> requestPermission() async {
    try {
      final granted = await _methods.invokeMethod<bool>('prepare');
      return granted ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> up({required String name, required String config}) async {
    await _methods.invokeMethod<void>('up', {'name': name, 'config': config});
  }

  @override
  Future<void> down() async {
    await _methods.invokeMethod<void>('down');
  }

  @override
  Future<EngineStats> poll() async {
    try {
      final raw = await _methods.invokeMapMethod<String, dynamic>('status');
      if (raw == null) return const EngineStats.down();
      return EngineStats(
        state: _parseState(raw['state'] as String?),
        rx: (raw['rx'] as num?)?.toInt() ?? 0,
        tx: (raw['tx'] as num?)?.toInt() ?? 0,
      );
    } on PlatformException {
      return const EngineStats.down();
    }
  }

  @override
  Future<void> dispose() async {
    await _sub?.cancel();
    await _stateController.close();
  }
}

/// Web/desktop builds have no VpnService, so the UI runs against a preview backend.
/// The Android build never uses this: [createEngine] only returns it off-Android.
///
/// It reports [canTunnel] so the design can be exercised and screenshotted, and the UI
/// marks every screen it drives with a visible "preview" badge. On Android this class is
/// never constructed, so no shipped build can show a simulated connection.
class PreviewVpnEngine implements VpnEngine {
  PreviewVpnEngine({this.fakeLatency = true});

  final bool fakeLatency;
  final _stateController = StreamController<TunnelState>.broadcast();
  final _random = Random(7);
  TunnelState _state = TunnelState.down;
  int _rx = 0;
  int _tx = 0;
  Timer? _timer;
  int _tick = 0;

  @override
  String get label => 'preview';

  @override
  bool get canTunnel => true;

  @override
  Stream<TunnelState> get states => _stateController.stream;

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async => true;

  void _set(TunnelState next) {
    _state = next;
    _stateController.add(next);
  }

  @override
  Future<void> up({required String name, required String config}) async {
    _set(TunnelState.connecting);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    _tick = 0;
    _rx = 42000;
    _tx = 9000;
    _set(TunnelState.up);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      _tick++;
      // A believable up/down curve so the chart and counters move like the real thing.
      _rx += (26000 + _random.nextInt(90000)) + (_tick % 7 == 0 ? 90000 : 0);
      _tx += 4000 + _random.nextInt(16000);
    });
  }

  @override
  Future<void> down() async {
    _timer?.cancel();
    _set(TunnelState.disconnecting);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    _set(TunnelState.down);
  }

  @override
  Future<EngineStats> poll() async => EngineStats(state: _state, rx: _rx, tx: _tx);

  @override
  Future<void> dispose() async {
    _timer?.cancel();
    await _stateController.close();
  }
}

VpnEngine createEngine() {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return NativeVpnEngine();
  }
  return PreviewVpnEngine();
}
