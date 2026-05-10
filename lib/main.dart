import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/item_provider.dart';
import 'providers/category_provider.dart';
import 'providers/auth_provider.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'services/background_service.dart';

import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize date formatting for id_ID
  await initializeDateFormatting('id_ID', null);

  // Initialize database
  await DatabaseService().database;

  // Initialize notifications
  await NotificationService().initialize();

  // Initialize background tasks
  await BackgroundService.initialize();
  await BackgroundService.registerDailyCheck();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ItemProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
      ],
      child: const ExReportApp(),
    ),
  );
}
