import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/providers/habit_provider.dart';

class DateNavigator extends ConsumerStatefulWidget {
  const DateNavigator({super.key});

  @override
  ConsumerState<DateNavigator> createState() => _DateNavigatorState();
}

class _DateNavigatorState extends ConsumerState<DateNavigator> {
  late PageController _pageController;
  late DateTime _baseDate;
  static const int _initialPage = 500; // Página central para permitir scroll em ambas direções

  @override
  void initState() {
    super.initState();
    _baseDate = DateTime.now();
    _pageController = PageController(initialPage: _initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  DateTime _getDateForPage(int page) {
    final difference = page - _initialPage;
    return _baseDate.add(Duration(days: difference));
  }

  int _getPageForDate(DateTime date) {
    final difference = date.difference(_baseDate).inDays;
    return _initialPage + difference;
  }

  void _goToDate(DateTime date) {
    final page = _getPageForDate(date);
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goToPreviousDay() {
    HapticFeedback.lightImpact();
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goToNextDay() {
    HapticFeedback.lightImpact();
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goToToday() {
    HapticFeedback.mediumImpact();
    _goToDate(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedDateProvider);
    final isToday = AppDateUtils.isToday(selectedDate);
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Header com navegação
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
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
          child: Row(
            children: [
              // Botão Anterior
              _NavButton(
                icon: Icons.chevron_left_rounded,
                onPressed: _goToPreviousDay,
              ),
              
              // Data Central com PageView
              Expanded(
                child: SizedBox(
                  height: 60,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (page) {
                      final newDate = _getDateForPage(page);
                      ref.read(selectedDateProvider.notifier).state = newDate;
                    },
                    itemBuilder: (context, index) {
                      final date = _getDateForPage(index);
                      return _DateDisplay(date: date);
                    },
                  ),
                ),
              ),
              
              // Botão Próximo
              _NavButton(
                icon: Icons.chevron_right_rounded,
                onPressed: _goToNextDay,
              ),
            ],
          ),
        ),
        
        // Botão "Ir para Hoje" (se não estiver no dia atual)
        if (!isToday) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _goToToday,
            icon: const Icon(Icons.today_rounded, size: 18),
            label: const Text('Ir para Hoje'),
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
        ],
      ],
    );
  }
}

/// Botão de navegação
class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _NavButton({
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Icon(
            icon,
            size: 28,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

/// Display da data
class _DateDisplay extends StatelessWidget {
  final DateTime date;

  const _DateDisplay({required this.date});

  @override
  Widget build(BuildContext context) {
    final isToday = AppDateUtils.isToday(date);
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Indicador de "Hoje"
          if (isToday)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'HOJE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),

          // Data formatada - COM FittedBox para evitar overflow
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _formatDate(date, isToday),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isToday ? colorScheme.primary : null,
                    ),
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date, bool isToday) {
    if (isToday) {
      return '${AppDateUtils.formatWeekDay(date)}, ${AppDateUtils.formatShortDate(date)}';
    }

    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);

    if (AppDateUtils.isSameDay(date, yesterday)) {
      return 'Ontem, ${AppDateUtils.formatShortDate(date)}';
    }

    if (AppDateUtils.isSameDay(date, tomorrow)) {
      return 'Amanhã, ${AppDateUtils.formatShortDate(date)}';
    }

    return '${AppDateUtils.formatWeekDay(date)}, ${AppDateUtils.formatShortDate(date)}';
  }
}