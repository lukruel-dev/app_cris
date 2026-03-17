import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class NotificationSettingsSheet extends StatefulWidget {
  final bool isEnabled;
  final String currentTime;
  final Function(bool) onEnabledChanged;
  final Function(String) onTimeChanged;

  const NotificationSettingsSheet({
    super.key,
    required this.isEnabled,
    required this.currentTime,
    required this.onEnabledChanged,
    required this.onTimeChanged,
  });

  @override
  State<NotificationSettingsSheet> createState() => _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState extends State<NotificationSettingsSheet> {
  late bool _isEnabled;
  late String _selectedTime;

  @override
  void initState() {
    super.initState();
    _isEnabled = widget.isEnabled;
    _selectedTime = widget.currentTime;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.notifications_rounded,
                    color: colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Configurar Lembrete',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        'Receba um lembrete diário',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.6),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Toggle
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(
                  _isEnabled
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_off_rounded,
                  color: _isEnabled ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.4),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _isEnabled ? 'Lembrete Ativado' : 'Lembrete Desativado',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                Switch(
                  value: _isEnabled,
                  onChanged: (value) {
                    setState(() => _isEnabled = value);
                    widget.onEnabledChanged(value);
                  },
                  activeColor: colorScheme.primary,
                ),
              ],
            ),
          ),

          // Seletor de horário (só aparece se habilitado)
          if (_isEnabled) ...[
            const Divider(height: 1),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Horário do Lembrete',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 16),

                  // Horários predefinidos
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _TimeChip(
                        time: '08:00',
                        label: 'Manhã',
                        isSelected: _selectedTime == '08:00',
                        onTap: () => _selectTime('08:00'),
                      ),
                      _TimeChip(
                        time: '12:00',
                        label: 'Meio-dia',
                        isSelected: _selectedTime == '12:00',
                        onTap: () => _selectTime('12:00'),
                      ),
                      _TimeChip(
                        time: '18:00',
                        label: 'Tarde',
                        isSelected: _selectedTime == '18:00',
                        onTap: () => _selectTime('18:00'),
                      ),
                      _TimeChip(
                        time: '20:00',
                        label: 'Noite',
                        isSelected: _selectedTime == '20:00',
                        onTap: () => _selectTime('20:00'),
                      ),
                      _TimeChip(
                        time: '22:00',
                        label: 'Antes de dormir',
                        isSelected: _selectedTime == '22:00',
                        onTap: () => _selectTime('22:00'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Botão personalizado
                  OutlinedButton.icon(
                    onPressed: () => _showCustomTimePicker(context),
                    icon: const Icon(Icons.access_time_rounded),
                    label: Text(
                      _isCustomTime()
                          ? 'Personalizado: $_selectedTime'
                          : 'Escolher outro horário',
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Preview da notificação
          if (_isEnabled)
            Container(
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colorScheme.primary.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.preview_rounded,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preview',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Você receberá: "📝 Hora de registrar seus hábitos!" às $_selectedTime',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface.withOpacity(0.7),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Safe area
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }

  void _selectTime(String time) {
    setState(() => _selectedTime = time);
    widget.onTimeChanged(time);
  }

  bool _isCustomTime() {
    return !['08:00', '12:00', '18:00', '20:00', '22:00'].contains(_selectedTime);
  }

  void _showCustomTimePicker(BuildContext context) async {
    final parts = _selectedTime.split(':');
    final initialTime = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (picked != null) {
      final newTime = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      _selectTime(newTime);
    }
  }
}

class _TimeChip extends StatelessWidget {
  final String time;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimeChip({
    required this.time,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outline.withOpacity(0.3),
          ),
        ),
        child: Column(
          children: [
            Text(
              time,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : colorScheme.onSurface,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isSelected
                        ? Colors.white.withOpacity(0.8)
                        : colorScheme.onSurface.withOpacity(0.5),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
