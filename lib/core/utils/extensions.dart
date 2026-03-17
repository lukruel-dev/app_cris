import 'package:flutter/material.dart';

/// Extensões para String
extension StringExtension on String {
  /// Capitaliza a primeira letra
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitaliza cada palavra
  String get capitalizeWords {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Remove espaços extras
  String get trimAll {
    return replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

/// Extensões para DateTime
extension DateTimeExtension on DateTime {
  /// Retorna apenas a data (sem hora)
  DateTime get dateOnly => DateTime(year, month, day);

  /// Verifica se é hoje
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Verifica se é ontem
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  /// Verifica se é amanhã
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year && month == tomorrow.month && day == tomorrow.day;
  }

  /// Verifica se é o mesmo dia
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// Retorna o início da semana (segunda-feira)
  DateTime get startOfWeek {
    return subtract(Duration(days: weekday - 1)).dateOnly;
  }

  /// Retorna o fim da semana (domingo)
  DateTime get endOfWeek {
    return add(Duration(days: 7 - weekday)).dateOnly;
  }

  /// Retorna o início do mês
  DateTime get startOfMonth => DateTime(year, month, 1);

  /// Retorna o fim do mês
  DateTime get endOfMonth => DateTime(year, month + 1, 0);

  /// Formata para ID único
  String get toId {
    return '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  }
}

/// Extensões para num
extension NumExtension on num {
  /// Limita o valor entre min e max
  num clampValue(num min, num max) => this < min ? min : (this > max ? max : this);
}

/// Extensões para List
extension ListExtension<T> on List<T> {
  /// Retorna o primeiro elemento ou null
  T? get firstOrNull => isEmpty ? null : first;

  /// Retorna o último elemento ou null
  T? get lastOrNull => isEmpty ? null : last;

  /// Retorna elemento no índice ou null
  T? elementAtOrNull(int index) {
    if (index < 0 || index >= length) return null;
    return this[index];
  }
}

/// Extensões para BuildContext
extension ContextExtension on BuildContext {
  /// Retorna o tema atual
  ThemeData get theme => Theme.of(this);

  /// Retorna o ColorScheme atual
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Retorna o TextTheme atual
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Retorna o tamanho da tela
  Size get screenSize => MediaQuery.of(this).size;

  /// Retorna a largura da tela
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Retorna a altura da tela
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Retorna o padding seguro
  EdgeInsets get safeAreaPadding => MediaQuery.of(this).padding;

  /// Verifica se está em modo escuro
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Mostra um SnackBar
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
