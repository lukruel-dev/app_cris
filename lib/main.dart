import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app.dart';
import 'data/models/habit_entry.dart';
import 'data/models/achievement.dart';
import 'core/utils/date_utils.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inicializar locale para pt_BR
  await initializeDateFormatting('pt_BR', null);
  await AppDateUtils.initialize();

  // Inicializar Hive (armazenamento local)
  await Hive.initFlutter();
  Hive.registerAdapter(HabitEntryAdapter());
  Hive.registerAdapter(AchievementAdapter());
  await Hive.openBox<HabitEntry>('habit_entries');
  await Hive.openBox<Achievement>('achievements');
  await Hive.openBox('settings');

  // Inicializar timezone para notificações
  tz.initializeTimeZones();

  // Configurar orientação do app (só funciona em mobile)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configurar estilo da status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(
    const ProviderScope(
      child: HabitTrackerApp(),
    ),
  );
}
