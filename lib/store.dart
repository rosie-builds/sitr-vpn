import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Small persisted surface: the server list, which one is selected, language, auto-connect.
class Store {
  static const _profilesKey = 'sitr.profiles';
  static const _activeKey = 'sitr.active';
  static const _langKey = 'sitr.arabic';
  static const _autoKey = 'sitr.autoConnect';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _p async => _prefs ??= await SharedPreferences.getInstance();

  Future<List<VpnProfile>> loadProfiles() async {
    final prefs = await _p;
    final raw = prefs.getString(_profilesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(VpnProfile.fromJson)
          .whereType<VpnProfile>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveProfiles(List<VpnProfile> profiles) async {
    final prefs = await _p;
    await prefs.setString(
      _profilesKey,
      jsonEncode(profiles.map((p) => p.toJson()).toList()),
    );
  }

  Future<String?> loadActiveId() async => (await _p).getString(_activeKey);

  Future<void> saveActiveId(String? id) async {
    final prefs = await _p;
    if (id == null) {
      await prefs.remove(_activeKey);
    } else {
      await prefs.setString(_activeKey, id);
    }
  }

  Future<bool> loadArabic() async => (await _p).getBool(_langKey) ?? true;

  Future<void> saveArabic(bool arabic) async => (await _p).setBool(_langKey, arabic);

  Future<bool> loadAutoConnect() async => (await _p).getBool(_autoKey) ?? false;

  Future<void> saveAutoConnect(bool value) async => (await _p).setBool(_autoKey, value);
}
