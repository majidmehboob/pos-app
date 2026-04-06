import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final bool isTableSystemEnabled;
  final bool isGlassyEffectEnabled;

  AppSettings({
    this.isTableSystemEnabled = false,
    this.isGlassyEffectEnabled = false,
  });

  AppSettings copyWith({
    bool? isTableSystemEnabled,
    bool? isGlassyEffectEnabled,
  }) {
    return AppSettings(
      isTableSystemEnabled: isTableSystemEnabled ?? this.isTableSystemEnabled,
      isGlassyEffectEnabled: isGlassyEffectEnabled ?? this.isGlassyEffectEnabled,
    );
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier() : super(AppSettings()) {
    _loadSettings();
  }

  static const _keyTableSystem = 'is_table_system_enabled';
  static const _keyGlassyEffect = 'is_glassy_effect_enabled';

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final isTableEnabled = prefs.getBool(_keyTableSystem) ?? false;
    final isGlassyEnabled = prefs.getBool(_keyGlassyEffect) ?? false;
    state = AppSettings(
      isTableSystemEnabled: isTableEnabled,
      isGlassyEffectEnabled: isGlassyEnabled,
    );
  }

  Future<void> setTableSystemEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTableSystem, enabled);
    state = state.copyWith(isTableSystemEnabled: enabled);
  }

  Future<void> setGlassyEffectEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyGlassyEffect, enabled);
    state = state.copyWith(isGlassyEffectEnabled: enabled);
  }
}

final appSettingsProvider = StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
  return AppSettingsNotifier();
});
