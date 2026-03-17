import 'package:flutter/material.dart';

class NotesField extends StatefulWidget {
  final String? value;
  final Function(String?) onChanged;
  final Color habitColor;

  const NotesField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.habitColor,
  });

  @override
  State<NotesField> createState() => _NotesFieldState();
}

class _NotesFieldState extends State<NotesField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focusNode = FocusNode();
    
    _focusNode.addListener(() {
      setState(() {
        _isEditing = _focusNode.hasFocus;
      });
    });
  }

  @override
  void didUpdateWidget(NotesField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && widget.value != _controller.text) {
      _controller.text = widget.value ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _saveNotes() {
    final text = _controller.text.trim();
    widget.onChanged(text.isEmpty ? null : text);
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: 8),
          
          // Label
          Row(
            children: [
              Icon(
                Icons.note_alt_outlined,
                size: 16,
                color: colorScheme.onSurface.withOpacity(0.5),
              ),
              const SizedBox(width: 6),
              Text(
                'Observações',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Campo de texto
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: _isEditing
                  ? widget.habitColor.withOpacity(0.05)
                  : colorScheme.onSurface.withOpacity(0.03),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isEditing
                    ? widget.habitColor.withOpacity(0.3)
                    : Colors.transparent,
              ),
            ),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLines: 3,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Adicione uma observação...',
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.4),
                    ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(12),
                suffixIcon: _isEditing
                    ? IconButton(
                        icon: Icon(
                          Icons.check_circle,
                          color: widget.habitColor,
                        ),
                        onPressed: _saveNotes,
                      )
                    : null,
              ),
              onSubmitted: (_) => _saveNotes(),
              onTapOutside: (_) => _saveNotes(),
            ),
          ),
          
          // Contador de caracteres
          if (_isEditing)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${_controller.text.length}/500',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.4),
                    ),
              ),
            ),
        ],
      ),
    );
  }
}
