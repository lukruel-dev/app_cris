/// Constantes do aplicativo
class AppConstants {
  // ═══════════════════════════════════════════════════════════════
  // APP INFO
  // ═══════════════════════════════════════════════════════════════
  static const String appName = 'Habit Tracker';
  static const String appVersion = '1.0.0';
  
  // ═══════════════════════════════════════════════════════════════
  // PONTUAÇÃO
  // ═══════════════════════════════════════════════════════════════
  static const int pointsPerHabit = 10;
  static const int bonusCompleteDay = 20;
  
  // ═══════════════════════════════════════════════════════════════
  // LIMITES
  // ═══════════════════════════════════════════════════════════════
  static const int maxNotesLength = 500;
  static const int maxStreakDisplay = 999;
  
  // ═══════════════════════════════════════════════════════════════
  // ANIMAÇÕES
  // ═══════════════════════════════════════════════════════════════
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  
  // ═══════════════════════════════════════════════════════════════
  // HIVE BOXES
  // ═══════════════════════════════════════════════════════════════
  static const String habitEntriesBox = 'habit_entries';
  static const String achievementsBox = 'achievements';
  static const String settingsBox = 'settings';
  
  // ═══════════════════════════════════════════════════════════════
  // NOTIFICAÇÕES
  // ═══════════════════════════════════════════════════════════════
  static const int notificationId = 1;
  static const String notificationChannelId = 'habit_reminder';
  static const String notificationChannelName = 'Lembretes de Hábitos';
  static const String notificationChannelDesc = 'Lembretes diários para preencher seus hábitos';
}
