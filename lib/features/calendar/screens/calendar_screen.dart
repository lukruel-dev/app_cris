import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/providers/habit_provider.dart';
import '../../../data/models/habit_entry.dart';
import '../../checklist/screens/checklist_screen.dart';
import '../widgets/calendar_day_cell.dart';
import '../widgets/day_detail_sheet.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final allEntries = ref.watch(allEntriesProvider);
    
    final entriesMap = <String, HabitEntry>{};
    for (final entry in allEntries) {
      entriesMap[entry.id] = entry;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendário'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.today_rounded),
            tooltip: 'Ir para hoje',
            onPressed: () {
              setState(() {
                _focusedDay = DateTime.now();
                _selectedDay = DateTime.now();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCalendar(entriesMap, colorScheme)
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: -0.1, end: 0),
          
          const Divider(height: 1),
          
          _buildLegend(context)
              .animate()
              .fadeIn(duration: 400.ms, delay: 200.ms),
          
          Expanded(
            child: _buildSelectedDayDetails(entriesMap)
                .animate()
                .fadeIn(duration: 400.ms, delay: 300.ms),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar(Map<String, HabitEntry> entriesMap, ColorScheme colorScheme) {
    return TableCalendar<HabitEntry>(
      firstDay: DateTime(2020, 1, 1),
      lastDay: DateTime(2030, 12, 31),
      focusedDay: _focusedDay,
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      calendarFormat: _calendarFormat,
      startingDayOfWeek: StartingDayOfWeek.monday,
      locale: 'pt_BR',

      daysOfWeekHeight: 24, // <-- Adicione esta linha!
      
      onDaySelected: (selectedDay, focusedDay) {
        setState(() {
          _selectedDay = selectedDay;
          _focusedDay = focusedDay;
        });
      },
      onFormatChanged: (format) {
        setState(() {
          _calendarFormat = format;
        });
      },
      onPageChanged: (focusedDay) {
        _focusedDay = focusedDay;
      },
      
      eventLoader: (day) {
        final id = _dateToId(day);
        final entry = entriesMap[id];
        if (entry != null && entry.filledCount > 0) {
          return [entry];
        }
        return [];
      },
      
      headerStyle: HeaderStyle(
        formatButtonVisible: true,
        titleCentered: true,
        formatButtonShowsNext: false,
        formatButtonDecoration: BoxDecoration(
          color: colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        formatButtonTextStyle: TextStyle(
          color: colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
        titleTextStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
              fontWeight: FontWeight.bold,
            ),
        leftChevronIcon: Icon(
          Icons.chevron_left_rounded,
          color: colorScheme.primary,
        ),
        rightChevronIcon: Icon(
          Icons.chevron_right_rounded,
          color: colorScheme.primary,
        ),
      ),
      
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: Theme.of(context).textTheme.labelMedium!.copyWith(
              color: colorScheme.onSurface.withOpacity(0.6),
              fontWeight: FontWeight.w600,
            ),
        weekendStyle: Theme.of(context).textTheme.labelMedium!.copyWith(
              color: colorScheme.primary.withOpacity(0.6),
              fontWeight: FontWeight.w600,
            ),
      ),
      
      calendarBuilders: CalendarBuilders(
        defaultBuilder: (context, day, focusedDay) {
          return _buildDayCell(day, entriesMap, isSelected: false, isToday: false);
        },
        
        todayBuilder: (context, day, focusedDay) {
          return _buildDayCell(day, entriesMap, isSelected: false, isToday: true);
        },
        
        selectedBuilder: (context, day, focusedDay) {
          return _buildDayCell(day, entriesMap, isSelected: true, isToday: AppDateUtils.isToday(day));
        },
        
        outsideBuilder: (context, day, focusedDay) {
          return _buildDayCell(day, entriesMap, isOutside: true);
        },
        
        markerBuilder: (context, day, events) => null,
      ),
      
      calendarStyle: const CalendarStyle(
        outsideDaysVisible: true,
        cellMargin: EdgeInsets.all(4),
        cellPadding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildDayCell(
    DateTime day,
    Map<String, HabitEntry> entriesMap, {
    bool isSelected = false,
    bool isToday = false,
    bool isOutside = false,
  }) {
    final id = _dateToId(day);
    final entry = entriesMap[id];
    final isFuture = day.isAfter(DateTime.now());

    return CalendarDayCell(
      day: day,
      entry: entry,
      isSelected: isSelected,
      isToday: isToday,
      isOutside: isOutside,
      isFuture: isFuture,
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _LegendItem(
            color: AppColors.success,
            label: 'Completo',
          ),
          _LegendItem(
            color: AppColors.warning,
            label: 'Parcial',
          ),
          _LegendItem(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
            label: 'Vazio',
          ),
        ],
      ),
    );
  }

    Widget _buildSelectedDayDetails(Map<String, HabitEntry> entriesMap) {
    if (_selectedDay == null) {
      return const SizedBox.shrink();
    }

    final id = _dateToId(_selectedDay!);
    final entry = entriesMap[id];
    final colorScheme = Theme.of(context).colorScheme;
    final isFutureDay = _selectedDay!.isAfter(DateTime.now());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título do dia selecionado
          Text(            
            AppDateUtils.formatFullDate(_selectedDay!),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          
          // Status do dia
          if (entry != null && entry.filledCount > 0)
            Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: _getCompletionColor(entry.completionPercentage),
                ),
                const SizedBox(width: 4),
                Text(
                  '${entry.filledCount}/${entry.totalFields} hábitos • ${entry.dailyPoints} pts',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                ),
              ],
            )
          else
            Text(
              isFutureDay ? 'Dia futuro' : 'Nenhum registro',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.5),
                  ),
            ),
          
          const SizedBox(height: 16),
          
          // Preview dos hábitos preenchidos
          if (entry != null && entry.filledCount > 0)
            Expanded(
              child: _DayPreview(entry: entry),
            )
          else
            const Spacer(),
          
          // Botão centralizado na parte de baixo
          if (!isFutureDay)
            Center(
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChecklistScreen(date: _selectedDay!),
                    ),
                  );
                },
                icon: Icon(
                  entry != null && entry.filledCount > 0
                      ? Icons.edit_rounded
                      : Icons.add_rounded,
                  size: 18,
                ),
                label: Text(
                  entry != null && entry.filledCount > 0 ? 'Editar' : 'Preencher',
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _getCompletionColor(double percentage) {
    if (percentage >= 100) return AppColors.success;
    if (percentage >= 50) return AppColors.warning;
    return AppColors.error;
  }

  String _dateToId(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
        ),
      ],
    );
  }
}

class _DayPreview extends StatelessWidget {
  final HabitEntry entry;

  const _DayPreview({required this.entry});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (entry.water != null)
            _PreviewChip(
              icon: Icons.water_drop_rounded,
              label: entry.water!,
              color: AppColors.waterColor,
            ),
          if (entry.coffee != null)
            _PreviewChip(
              icon: Icons.coffee_rounded,
              label: entry.coffee!,
              color: AppColors.coffeeColor,
            ),
          if (entry.fasting != null)
            _PreviewChip(
              icon: Icons.timer_rounded,
              label: entry.fasting!,
              color: AppColors.fastingColor,
            ),
          if (entry.exercise != null)
            _PreviewChip(
              icon: Icons.fitness_center_rounded,
              label: entry.exercise!,
              color: AppColors.exerciseColor,
            ),
          if (entry.sleep != null)
            _PreviewChip(
              icon: Icons.bedtime_rounded,
              label: entry.sleep!,
              color: AppColors.sleepColor,
            ),
          if (entry.screenHygiene != null)
            _PreviewChip(
              icon: Icons.phone_android_rounded,
              label: entry.screenHygiene!,
              color: AppColors.screenColor,
            ),
          if (entry.mood != null)
            _PreviewChip(
              icon: Icons.mood_rounded,
              label: entry.mood!,
              color: AppColors.moodColor,
            ),
        ],
      ),
    );
  }
}

class _PreviewChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _PreviewChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
