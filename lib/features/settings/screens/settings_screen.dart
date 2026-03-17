import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/providers/theme_provider.dart';
import '../../../shared/providers/stats_provider.dart';
import '../../../shared/providers/achievement_provider.dart';
import '../../../data/repositories/habit_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../widgets/settings_tile.dart';
import '../widgets/theme_selector.dart';
import '../widgets/notification_settings.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final SettingsRepository _settingsRepo = SettingsRepository();
  bool _notificationsEnabled = true;
  String _notificationTime = '20:00';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    setState(() {
      _notificationsEnabled = _settingsRepo.getNotificationsEnabled();
      _notificationTime = _settingsRepo.getNotificationTime();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final stats = ref.watch(userStatsProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ═══════════════════════════════════════════════════════════
            // SEÇÃO: PERFIL
            // ═══════════════════════════════════════════════════════════
            _SectionHeader(title: 'Perfil')
                .animate()
                .fadeIn(duration: 300.ms),

            const SizedBox(height: 12),

            _ProfileCard(stats: stats)
                .animate()
                .fadeIn(duration: 300.ms, delay: 50.ms)
                .slideX(begin: -0.1, end: 0),

            const SizedBox(height: 24),

            // ═══════════════════════════════════════════════════════════
            // SEÇÃO: APARÊNCIA
            // ═══════════════════════════════════════════════════════════
            _SectionHeader(title: 'Aparência')
                .animate()
                .fadeIn(duration: 300.ms, delay: 100.ms),

            const SizedBox(height: 12),

            _SettingsCard(
              children: [
                SettingsTile(
                  icon: Icons.palette_outlined,
                  title: 'Tema',
                  subtitle: _getThemeLabel(themeMode),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showThemeSelector(context),
                ),
              ],
            ).animate()
                .fadeIn(duration: 300.ms, delay: 150.ms)
                .slideX(begin: -0.1, end: 0),

            const SizedBox(height: 24),

            // ═══════════════════════════════════════════════════════════
            // SEÇÃO: NOTIFICAÇÕES
            // ═══════════════════════════════════════════════════════════
            _SectionHeader(title: 'Notificações')
                .animate()
                .fadeIn(duration: 300.ms, delay: 200.ms),

            const SizedBox(height: 12),

            _SettingsCard(
              children: [
                SettingsTile(
                  icon: Icons.notifications_outlined,
                  title: 'Lembrete Diário',
                  subtitle: _notificationsEnabled
                      ? 'Ativado às $_notificationTime'
                      : 'Desativado',
                  trailing: Switch(
                    value: _notificationsEnabled,
                    onChanged: (value) => _toggleNotifications(value),
                    activeColor: colorScheme.primary,
                  ),
                  onTap: () => _toggleNotifications(!_notificationsEnabled),
                ),
                if (_notificationsEnabled) ...[
                  const Divider(height: 1, indent: 56),
                  SettingsTile(
                    icon: Icons.access_time_rounded,
                    title: 'Horário do Lembrete',
                    subtitle: _notificationTime,
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showTimePicker(context),
                  ),
                ],
              ],
            ).animate()
                .fadeIn(duration: 300.ms, delay: 250.ms)
                .slideX(begin: -0.1, end: 0),

            const SizedBox(height: 24),

            // ═══════════════════════════════════════════════════════════
            // SEÇÃO: DADOS
            // ═══════════════════════════════════════════════════════════
            _SectionHeader(title: 'Dados')
                .animate()
                .fadeIn(duration: 300.ms, delay: 300.ms),

            const SizedBox(height: 12),

            _SettingsCard(
              children: [
                SettingsTile(
                  icon: Icons.download_outlined,
                  title: 'Exportar Dados',
                  subtitle: 'Salvar seus dados em arquivo',
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _exportData(context),
                ),
                const Divider(height: 1, indent: 56),
                SettingsTile(
                  icon: Icons.restart_alt_rounded,
                  title: 'Resetar Conquistas',
                  subtitle: 'Zerar progresso das conquistas',
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showResetAchievementsDialog(context),
                ),
                const Divider(height: 1, indent: 56),
                SettingsTile(
                  icon: Icons.delete_outline_rounded,
                  iconColor: AppColors.error,
                  title: 'Apagar Todos os Dados',
                  titleColor: AppColors.error,
                  subtitle: 'Esta ação não pode ser desfeita',
                  trailing: Icon(Icons.chevron_right_rounded, color: AppColors.error),
                  onTap: () => _showDeleteAllDataDialog(context),
                ),
              ],
            ).animate()
                .fadeIn(duration: 300.ms, delay: 350.ms)
                .slideX(begin: -0.1, end: 0),

            const SizedBox(height: 24),

            // ═══════════════════════════════════════════════════════════
            // SEÇÃO: SOBRE
            // ═══════════════════════════════════════════════════════════
            _SectionHeader(title: 'Sobre')
                .animate()
                .fadeIn(duration: 300.ms, delay: 400.ms),

            const SizedBox(height: 12),

            _SettingsCard(
              children: [
                SettingsTile(
                  icon: Icons.info_outline_rounded,
                  title: 'Versão',
                  subtitle: AppConstants.appVersion,
                ),
                const Divider(height: 1, indent: 56),
                SettingsTile(
                  icon: Icons.star_outline_rounded,
                  title: 'Avaliar o App',
                  subtitle: 'Deixe sua avaliação na loja',
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _rateApp(),
                ),
                const Divider(height: 1, indent: 56),
                SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Política de Privacidade',
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openPrivacyPolicy(),
                ),
                const Divider(height: 1, indent: 56),
                SettingsTile(
                  icon: Icons.favorite_outline_rounded,
                  iconColor: Colors.red,
                  title: 'Feito com ❤️',
                  subtitle: 'Para ajudar você a criar hábitos saudáveis',
                ),
              ],
            ).animate()
                .fadeIn(duration: 300.ms, delay: 450.ms)
                .slideX(begin: -0.1, end: 0),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════
  // MÉTODOS AUXILIARES
  // ═══════════════════════════════════════════════════════════════════════

  String _getThemeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Claro';
      case ThemeMode.dark:
        return 'Escuro';
      case ThemeMode.system:
        return 'Sistema';
    }
  }

  void _showThemeSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const ThemeSelectorSheet(),
    );
  }

  void _toggleNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    await _settingsRepo.setNotificationsEnabled(value);

    if (value) {
      // TODO: Agendar notificação
      _showSnackBar('Lembrete ativado para $_notificationTime');
    } else {
      // TODO: Cancelar notificação
      _showSnackBar('Lembrete desativado');
    }
  }

  void _showTimePicker(BuildContext context) async {
    final parts = _notificationTime.split(':');
    final initialTime = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final newTime = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() => _notificationTime = newTime);
      await _settingsRepo.setNotificationTime(newTime);
      
      // TODO: Reagendar notificação
      _showSnackBar('Horário alterado para $newTime');
    }
  }

  void _exportData(BuildContext context) {
    // TODO: Implementar exportação de dados
    _showSnackBar('Funcionalidade em desenvolvimento');
  }

  void _showResetAchievementsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resetar Conquistas?'),
        content: const Text(
          'Isso irá zerar todo o progresso das suas conquistas. Seus dados de hábitos serão mantidos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final repo = ref.read(achievementRepositoryProvider);
              await repo.resetAllAchievements();
              _showSnackBar('Conquistas resetadas');
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.warning,
            ),
            child: const Text('Resetar'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAllDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_rounded, color: AppColors.error),
            const SizedBox(width: 8),
            const Text('Apagar Tudo?'),
          ],
        ),
        content: const Text(
          'Esta ação irá apagar TODOS os seus dados permanentemente:\n\n'
          '• Todos os registros de hábitos\n'
          '• Todas as conquistas\n'
          '• Todas as configurações\n\n'
          'Esta ação NÃO pode ser desfeita!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteAllData();
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Apagar Tudo'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAllData() async {
    final habitRepo = HabitRepository();
    final achievementRepo = ref.read(achievementRepositoryProvider);
    
    await habitRepo.clearAll();
    await achievementRepo.resetAllAchievements();
    await _settingsRepo.resetAllSettings();
    
    _showSnackBar('Todos os dados foram apagados');
  }

  void _rateApp() {
    // TODO: Abrir loja de aplicativos
    _showSnackBar('Obrigado pelo interesse! Em breve na loja.');
  }

  void _openPrivacyPolicy() async {
    // TODO: Substituir pela URL real
    final uri = Uri.parse('https://example.com/privacy');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// WIDGETS AUXILIARES
// ═══════════════════════════════════════════════════════════════════════════

/// Header de seção
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
    );
  }
}

/// Card container para settings
class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

/// Card de perfil
class _ProfileCard extends StatelessWidget {
  final dynamic stats;

  const _ProfileCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary.withOpacity(0.15),
            colorScheme.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          // Avatar com nível
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary,
                  colorScheme.primary.withOpacity(0.7),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '${stats.level}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stats.levelTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Nível ${stats.level} • ${stats.totalPoints} pontos',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                ),
                const SizedBox(height: 8),
                // Barra de progresso
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: stats.levelProgress,
                    minHeight: 6,
                    backgroundColor: colorScheme.primary.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stats.level >= 10
                      ? '🎉 Nível máximo alcançado!'
                      : '${stats.pointsToNextLevel} pts para o próximo nível',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.5),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
