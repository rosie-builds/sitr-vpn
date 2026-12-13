import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'core/l10n.dart';
import 'demo_seed.dart';
import 'engine.dart';
import 'latency/probe_stub.dart' if (dart.library.io) 'latency/probe_io.dart';
import 'models.dart';
import 'store.dart';

/// One place that owns the connection state machine, the server list and the settings.
class AppState extends ChangeNotifier {
  AppState({required this.engine, required this.store});

  final VpnEngine engine;
  final Store store;

  bool _ready = false;
  bool ar = true;
  bool autoConnect = false;
  List<VpnProfile> profiles = [];
  String? activeId;
  TunnelState state = TunnelState.down;
  String? errorDetail;
  int rx = 0;
  int tx = 0;
  DateTime? connectedAt;

  final List<double> rxHistory = [];
  final List<double> txHistory = [];

  int _lastRx = 0;
  int _lastTx = 0;
  Timer? _ticker;
  StreamSubscription<TunnelState>? _sub;

  bool get ready => _ready;
  bool get isPreview => engine is PreviewVpnEngine;
  bool get connected => state == TunnelState.up;
  bool get busy => state == TunnelState.connecting || state == TunnelState.disconnecting;
  S get s => S(ar);

  VpnProfile? get active {
    if (profiles.isEmpty) return null;
    for (final p in profiles) {
      if (p.id == activeId) return p;
    }
    return profiles.first;
  }

  Duration get session {
    final started = connectedAt;
    if (started == null) return Duration.zero;
    return DateTime.now().difference(started);
  }

  double get rxRate => rxHistory.isEmpty ? 0 : rxHistory.last;
  double get txRate => txHistory.isEmpty ? 0 : txHistory.last;

  Future<void> bootstrap() async {
    ar = await store.loadArabic();
    autoConnect = await store.loadAutoConnect();
    profiles = await store.loadProfiles();
    activeId = await store.loadActiveId();
    if (profiles.isEmpty && engine is PreviewVpnEngine) {
      // Preview builds only: a design needs servers on screen. Android starts empty.
      profiles = demoProfiles();
    }
    if (activeId == null && profiles.isNotEmpty) {
      activeId = profiles.first.id;
    }
    await engine.init();
    _sub = engine.states.listen(_onEngineState);
    _ready = true;
    notifyListeners();
    if (autoConnect && engine.canTunnel && active != null) {
      unawaited(connect(active!));
    }
    unawaited(refreshLatency());
  }

  void _onEngineState(TunnelState next) {
    if (next == TunnelState.up && state != TunnelState.up) {
      state = TunnelState.up;
      connectedAt ??= DateTime.now();
      _startTicker();
      notifyListeners();
      return;
    }
    if (next == TunnelState.down && (state == TunnelState.up || state == TunnelState.connecting)) {
      // The tunnel went away without us asking: Android revoked consent, or the
      // system killed the service. Reflect it instead of showing a stale "connected".
      _stopTicker();
      state = TunnelState.down;
      connectedAt = null;
      notifyListeners();
    }
  }

  Future<void> toggle() async {
    if (busy) return;
    if (connected) {
      await disconnect();
      return;
    }
    final profile = active;
    if (profile == null) return;
    await connect(profile);
  }

  Future<void> connect(VpnProfile profile) async {
    if (busy || connected) return;
    errorDetail = null;
    if (!engine.canTunnel) {
      state = TunnelState.error;
      errorDetail = s.platformOnly;
      notifyListeners();
      return;
    }
    state = TunnelState.connecting;
    notifyListeners();
    final granted = await engine.requestPermission();
    if (!granted) {
      state = TunnelState.error;
      errorDetail = ar
          ? 'أندرويد محتاج موافقتك على إنشاء نفق VPN.'
          : 'Android needs your consent to create a VPN tunnel.';
      notifyListeners();
      return;
    }
    try {
      await engine.up(name: profile.name, config: profile.config);
      state = TunnelState.up;
      connectedAt = DateTime.now();
      rx = 0;
      tx = 0;
      _lastRx = 0;
      _lastTx = 0;
      rxHistory.clear();
      txHistory.clear();
      activeId = profile.id;
      await store.saveActiveId(profile.id);
      _startTicker();
    } on PlatformException catch (e) {
      state = TunnelState.error;
      errorDetail = e.message ?? e.code;
    } catch (e) {
      state = TunnelState.error;
      errorDetail = e.toString();
    }
    notifyListeners();
  }

  Future<void> disconnect() async {
    if (state == TunnelState.down) return;
    state = TunnelState.disconnecting;
    notifyListeners();
    try {
      await engine.down();
    } catch (_) {
      // Whatever happened, the UI goes back to a known state below.
    }
    _stopTicker();
    state = TunnelState.down;
    connectedAt = null;
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _sample());
  }

  Future<void> _sample() async {
    if (state != TunnelState.up) return;
    final stats = await engine.poll();
    if (state != TunnelState.up) return;
    rx = stats.rx;
    tx = stats.tx;
    final drx = (stats.rx - _lastRx).clamp(0, 1 << 42).toDouble();
    final dtx = (stats.tx - _lastTx).clamp(0, 1 << 42).toDouble();
    _lastRx = stats.rx;
    _lastTx = stats.tx;
    rxHistory.add(drx);
    txHistory.add(dtx);
    if (rxHistory.length > 40) rxHistory.removeAt(0);
    if (txHistory.length > 40) txHistory.removeAt(0);
    notifyListeners();
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> refreshLatency() async {
    if (profiles.isEmpty) return;
    if (engine is PreviewVpnEngine) return; // no raw sockets in a browser
    final updated = <VpnProfile>[];
    for (final profile in profiles) {
      final ms = await probeLatency(profile.endpointHost, profile.endpointPort);
      updated.add(ms == null ? profile.copyWith(clearLatency: true) : profile.copyWith(latencyMs: ms));
    }
    profiles = updated;
    notifyListeners();
  }

  Future<void> addProfile(VpnProfile profile) async {
    profiles = [...profiles, profile];
    activeId ??= profile.id;
    await store.saveProfiles(profiles);
    await store.saveActiveId(activeId);
    notifyListeners();
    unawaited(_probeOne(profile.id));
  }

  Future<void> _probeOne(String id) async {
    final idx = profiles.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    final p = profiles[idx];
    final ms = await probeLatency(p.endpointHost, p.endpointPort);
    if (ms == null) return;
    final next = [...profiles];
    next[idx] = p.copyWith(latencyMs: ms);
    profiles = next;
    notifyListeners();
  }

  Future<void> selectProfile(String id) async {
    activeId = id;
    await store.saveActiveId(id);
    notifyListeners();
  }

  Future<void> deleteProfile(String id) async {
    if (connected && active?.id == id) {
      await disconnect();
    }
    profiles = profiles.where((p) => p.id != id).toList();
    if (activeId == id) {
      activeId = profiles.isEmpty ? null : profiles.first.id;
    }
    await store.saveProfiles(profiles);
    await store.saveActiveId(activeId);
    notifyListeners();
  }

  Future<void> setLanguage({required bool arabic}) async {
    if (ar == arabic) return;
    ar = arabic;
    await store.saveArabic(arabic);
    notifyListeners();
  }

  Future<void> setAutoConnect(bool value) async {
    autoConnect = value;
    await store.saveAutoConnect(value);
    notifyListeners();
  }

  void clearError() {
    if (state != TunnelState.error) return;
    state = TunnelState.down;
    errorDetail = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopTicker();
    unawaited(_sub?.cancel());
    unawaited(engine.dispose());
    super.dispose();
  }
}
