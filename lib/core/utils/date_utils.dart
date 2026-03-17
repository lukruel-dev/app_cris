import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Utilitários para manipulação de datas
class AppDateUtils {
  static bool _initialized = false;

  /// Inicializa a localização
  static Future<void> initialize() async {
    if (!_initialized) {
      await initializeDateFormatting('pt_BR', null);
      _initialized = true;
    }
  }

  /// Formata data como "Hoje - Segunda-feira, 18 de Fevereiro"
  static String formatFullDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);

    String prefix;
    if (targetDate == today) {
      prefix = 'Hoje';
    } else if (targetDate == today.subtract(const Duration(days: 1))) {
      prefix = 'Ontem';
    } else if (targetDate == today.add(const Duration(days: 1))) {
      prefix = 'Amanhã';
    } else {
      prefix = DateFormat('EEEE', 'pt_BR').format(date);
      prefix = prefix[0].toUpperCase() + prefix.substring(1);
    }

    final dayMonth = DateFormat("d 'de' MMMM", 'pt_BR').format(date);
    
    if (prefix == 'Hoje' || prefix == 'Ontem' || prefix == 'Amanhã') {
      final weekDay = DateFormat('EEEE', 'pt_BR').format(date);
      final capitalizedWeekDay = weekDay[0].toUpperCase() + weekDay.substring(1);
      return '$prefix - $capitalizedWeekDay, $dayMonth';
    }
    
    return '$prefix, $dayMonth';
  }

  /// Formata data curta "18 Fev"
  static String formatShortDate(DateTime date) {
    return DateFormat('d MMM', 'pt_BR').format(date);
  }

  /// Formata apenas o dia da semana "Segunda"
  static String formatWeekDay(DateTime date) {
    final weekDay = DateFormat('EEEE', 'pt_BR').format(date);
    return weekDay[0].toUpperCase() + weekDay.substring(1);
  }

  /// Formata mês e ano "Fevereiro 2025"
  static String formatMonthYear(DateTime date) {
    final formatted = DateFormat('MMMM yyyy', 'pt_BR').format(date);
    return formatted[0].toUpperCase() + formatted.substring(1);
  }

  /// Verifica se é hoje
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && 
           date.month == now.month && 
           date.day == now.day;
  }

  /// Verifica se é o mesmo dia
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Retorna o início da semana (segunda-feira)
  static DateTime startOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  /// Retorna o fim da semana (domingo)
  static DateTime endOfWeek(DateTime date) {
    return date.add(Duration(days: 7 - date.weekday));
  }

  /// Retorna lista de dias da semana
  static List<DateTime> getWeekDays(DateTime date) {
    final start = startOfWeek(date);
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  /// Retorna o início do mês
  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  /// Retorna o fim do mês
  static DateTime endOfMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0);
  }

  /// Conta dias entre duas datas
  static int daysBetween(DateTime from, DateTime to) {
    from = DateTime(from.year, from.month, from.day);
    to = DateTime(to.year, to.month, to.day);
    return (to.difference(from).inHours / 24).round();
  }
}
