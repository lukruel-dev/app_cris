import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PeriodSelector extends StatelessWidget {
  final int selectedPeriod;
  final Function(int) onPeriodChanged;

  const PeriodSelector({
    super.key,
    required this.selectedPeriod,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _PeriodButton(
            label: '7 dias',
            isSelected: selectedPeriod == 7,
            onTap: () {
              HapticFeedback.selectionClick();
              onPeriodChanged(7);
            },
          ),
          _PeriodButton(
            label: '30 dias',
            isSelected: selectedPeriod == 30,
            onTap: () {
              HapticFeedback.selectionClick();
              onPeriodChanged(30);
            },
          ),
          _PeriodButton(
            label: '90 dias',
            isSelected: selectedPeriod == 90,
            onTap: () {
              HapticFeedback.selectionClick();
              onPeriodChanged(90);
            },
          ),
        ],
      ),
    );
  }
}

class _PeriodButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isSelected
                      ? Colors.white
                      : colorScheme.onSurface.withOpacity(0.6),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
          ),
        ),
      ),
    );
  }
}
