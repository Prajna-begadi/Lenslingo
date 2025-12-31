import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static const _kUsername = "username";
  static const _kSaveHistory = "save_history";
  static const _kHistory = "translation_history";

  // ---------------- USERNAME ----------------
  static Future<void> saveUsername(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUsername, name);
  }

  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUsername);
  }

  // ---------------- PRIVACY ----------------
  static Future<void> setSaveHistory(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSaveHistory, value);
  }

  static Future<bool> getSaveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kSaveHistory) ?? true;
  }

  // ---------------- TRANSLATION HISTORY ----------------
  static Future<void> saveTranslation({
    required String original,
    required String translated,
    required String targetLang,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final allow = prefs.getBool(_kSaveHistory) ?? true;
    if (!allow) return;

    final List<String> existing =
        prefs.getStringList(_kHistory) ?? [];

    final entry = {
      "original": original,
      "translated": translated,
      "lang": targetLang,
      "time": DateTime.now().toIso8601String(),
    };

    existing.insert(0, jsonEncode(entry)); // newest first
    await prefs.setStringList(_kHistory, existing);
  }

  static Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_kHistory) ?? [];

    return raw.map((e) {
      return jsonDecode(e) as Map<String, dynamic>;
    }).toList();
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kHistory);
  }
}
