import 'package:hive_flutter/hive_flutter.dart';

/// Repositório para gerenciar configurações do app
class SettingsRepository {
  final Box _box = Hive.box('settings');

  // ═══════════════════════════════════════════════════════════════
  // CHAVES DE CONFIGURAÇÃO
  // ═══════════════════════════════════════════════════════════════
  
  static const String _themeKey = 'theme_mode';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _notificationTimeKey = 'notification_time';
  static const String _userNameKey = 'user_name';
  static const String _firstLaunchKey = 'first_launch';
  static const String _onboardingCompleteKey = 'onboarding_complete';

  // ═══════════════════════════════════════════════════════════════
  // TEMA
  // ═══════════════════════════════════════════════════════════════

  String getTheme() {
    return _box.get(_themeKey, defaultValue: 'system');
  }

  Future<void> setTheme(String theme) async {
    await _box.put(_themeKey, theme);
  }

  // ═══════════════════════════════════════════════════════════════
  // NOTIFICAÇÕES
  // ═══════════════════════════════════════════════════════════════

  bool getNotificationsEnabled() {
    return _box.get(_notificationsEnabledKey, defaultValue: true);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _box.put(_notificationsEnabledKey, enabled);
  }

  String getNotificationTime() {
    return _box.get(_notificationTimeKey, defaultValue: '20:00');
  }

  Future<void> setNotificationTime(String time) async {
    await _box.put(_notificationTimeKey, time);
  }

  // ═══════════════════════════════════════════════════════════════
  // USUÁRIO
  // ═══════════════════════════════════════════════════════════════

  String? getUserName() {
    return _box.get(_userNameKey);
  }

  Future<void> setUserName(String name) async {
    await _box.put(_userNameKey, name);
  }

  // ═══════════════════════════════════════════════════════════════
  // PRIMEIRO USO / ONBOARDING
  // ═══════════════════════════════════════════════════════════════

  bool isFirstLaunch() {
    return _box.get(_firstLaunchKey, defaultValue: true);
  }

  Future<void> setFirstLaunchComplete() async {
    await _box.put(_firstLaunchKey, false);
  }

  bool isOnboardingComplete() {
    return _box.get(_onboardingCompleteKey, defaultValue: false);
  }

  Future<void> setOnboardingComplete() async {
    await _box.put(_onboardingCompleteKey, true);
  }

  // ═══════════════════════════════════════════════════════════════
  // RESET
  // ═══════════════════════════════════════════════════════════════

  Future<void> resetAllSettings() async {
    await _box.clear();
  }
}
