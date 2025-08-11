import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reading_settings.dart';

class SettingsService {
  static const String _settingsKey = 'reading_settings';

  // Get reading settings
  Future<ReadingSettings> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = prefs.getString(_settingsKey);
    
    if (settingsJson != null) {
      try {
        final settingsMap = jsonDecode(settingsJson) as Map<String, dynamic>;
        return ReadingSettings.fromJson(settingsMap);
      } catch (e) {
        // Return default settings if parsing fails
        return const ReadingSettings();
      }
    }
    
    return const ReadingSettings();
  }

  // Save reading settings
  Future<void> saveSettings(ReadingSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = jsonEncode(settings.toJson());
    await prefs.setString(_settingsKey, settingsJson);
  }

  // Update specific setting
  Future<void> updateFontSize(double fontSize) async {
    final settings = await getSettings();
    final newSettings = settings.copyWith(fontSize: fontSize);
    await saveSettings(newSettings);
  }

  Future<void> updateTheme(ReadingTheme theme) async {
    final settings = await getSettings();
    final newSettings = settings.copyWith(theme: theme);
    await saveSettings(newSettings);
  }

  Future<void> updateLineHeight(double lineHeight) async {
    final settings = await getSettings();
    final newSettings = settings.copyWith(lineHeight: lineHeight);
    await saveSettings(newSettings);
  }
}
