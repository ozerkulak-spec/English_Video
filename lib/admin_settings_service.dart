import 'package:shared_preferences/shared_preferences.dart';

class AdminSettingsService {
  static const _keyAdminMode = 'adminModeEnabled';
  static const _keyAvatarSet = 'avatarSet';

  static const List<String> avatarSets = <String>[
    'default',
    'doctor',
    'lawyer',
    'engineer',
    'psychologist',
    'developer',
  ];

  static Future<bool> isAdminModeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyAdminMode) ?? false;
  }

  static Future<void> setAdminModeEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAdminMode, enabled);
  }

  static Future<String> getAvatarSet() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_keyAvatarSet);
    if (value == null || value.isEmpty) return 'default';
    if (!avatarSets.contains(value)) return 'default';
    return value;
  }

  static Future<void> setAvatarSet(String set) async {
    final prefs = await SharedPreferences.getInstance();
    final safe = avatarSets.contains(set) ? set : 'default';
    await prefs.setString(_keyAvatarSet, safe);
  }
}
