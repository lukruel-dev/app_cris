import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/models/habit_options.dart';
import 'habit_selector_sheet.dart';
import 'mood_selector.dart';
import 'notes_field.dart';

class HabitCard extends StatefulWidget {
  final HabitType type;
  final String? value;
  final String? notes;
  final Function(String?) onChanged;
  final Function(String?) onNotesChanged;
  final bool isMood;

  const HabitCard({
    super.key,
    required this.type,
    required this.value,
    required this.notes,
    required this.onChanged,
    required this.onNotesChanged,
    this.isMood = false,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> {
  bool _isExpanded = false;

  void _toggleExpanded() {
    HapticFeedback.lightImpact();
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  void _showSelector() {
    HapticFeedback.mediumImpact();
    
    if (widget.isMood) {
      _showMoodSelector();
    } else {
      _showOptionsSheet();
    }
  }

  void _showOptionsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => HabitSelectorSheet(
        type: widget.type,
        currentValue: widget.value,
        onSelected: (value) {
          widget.onChanged(value);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showMoodSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MoodSelector(
        currentValue: widget.value,
        onSelected: (value) {
          widget.onChanged(value);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isFilled = widget.value != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFilled
              ? widget.type.color.withOpacity(0.4)
              : colorScheme.outline.withOpacity(0.1),
          width: isFilled ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isFilled
                ? widget.type.color.withOpacity(0.1)
                : Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Card principal
          InkWell(
            onTap: _showSelector,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Ícone
                  _HabitIcon(
                    type: widget.type,
                    isFilled: isFilled,
                    isMood: widget.isMood,
                    moodValue: widget.value,
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Conteúdo
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.type.label,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isFilled ? widget.value! : widget.type.description,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isFilled
                                    ? widget.type.color
                                    : colorScheme.onSurface.withOpacity(0.5),
                                fontWeight: isFilled ? FontWeight.w500 : FontWeight.normal,
                              ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Status e ações
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isFilled)
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: widget.type.color.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: widget.type.color,
                            size: 16,
                          ),
                        ),
                      const SizedBox(width: 8),
                      // Botão de expandir para notas
                      IconButton(
                        icon: AnimatedRotation(
                          turns: _isExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.expand_more_rounded,
                            color: colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                        onPressed: _toggleExpanded,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Campo de observações (expansível)
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: NotesField(
              value: widget.notes,
              onChanged: widget.onNotesChanged,
              habitColor: widget.type.color,
            ),
            crossFadeState: _isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}

/// Ícone do hábito
class _HabitIcon extends StatelessWidget {
  final HabitType type;
  final bool isFilled;
  final bool isMood;
  final String? moodValue;

  const _HabitIcon({
    required this.type,
    required this.isFilled,
    required this.isMood,
    this.moodValue,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: isFilled
            ? type.color.withOpacity(0.15)
            : colorScheme.onSurface.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: isMood && moodValue != null
            ? Text(
                HabitOptions.moodEmojis[moodValue] ?? '😐',
                style: const TextStyle(fontSize: 24),
              )
            : Icon(
                type.icon,
                color: isFilled
                    ? type.color
                    : colorScheme.onSurface.withOpacity(0.4),
                size: 24,
              ),
      ),
    );
  }
}
