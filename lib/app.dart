import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/db/app_database.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/state/auth_controller.dart';
import 'features/pos/data/catalog_repository.dart';
import 'features/pos/data/sales_repository.dart';
import 'features/pos/state/cart_controller.dart';
import 'features/pos/state/catalog_controller.dart';
import 'features/settings/data/receipt_settings_repository.dart';
import 'features/settings/state/receipt_settings_controller.dart';
import 'features/settings/data/telegram_settings_repository.dart';
import 'features/settings/state/telegram_settings_controller.dart';
import 'features/reports/data/reports_repository.dart';
import 'features/reports/state/reports_controller.dart';
import 'features/users/data/users_repository.dart';
import 'features/users/state/users_controller.dart';
import 'features/session/data/session_repository.dart';
import 'features/session/state/session_controller.dart';
import 'features/session/ui/session_gate.dart';
import 'core/telegram/telegram_queue_service.dart';

class FastFoodApp extends StatelessWidget {
  const FastFoodApp({super.key, required this.database});

  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: database),
        Provider<AuthRepository>(
          create: (context) => AuthRepository(database.db),
        ),
        Provider<SessionRepository>(
          create: (context) => SessionRepository(database.db),
        ),
        Provider<CatalogRepository>(
          create: (context) => CatalogRepository(database.db),
        ),
        Provider<SalesRepository>(
          create: (context) => SalesRepository(database.db),
        ),
        Provider<ReceiptSettingsRepository>(
          create: (context) => ReceiptSettingsRepository(database.db),
        ),
        Provider<TelegramSettingsRepository>(
          create: (context) => TelegramSettingsRepository(database.db),
        ),
        Provider<UsersRepository>(
          create: (context) => UsersRepository(database.db),
        ),
        Provider<TelegramQueueService>(
          create: (context) => TelegramQueueService(
            database.db,
            context.read<TelegramSettingsRepository>(),
          ),
        ),
        Provider<ReportsRepository>(
          create: (context) => ReportsRepository(database.db),
        ),
        ChangeNotifierProvider<AuthController>(
          create: (context) => AuthController(context.read<AuthRepository>()),
        ),
        ChangeNotifierProxyProvider3<
          AuthController,
          SessionRepository,
          SalesRepository,
          SessionController
        >(
          create: (context) => SessionController(
            context.read<SessionRepository>(),
            context.read<TelegramQueueService>(),
            context.read<SalesRepository>(),
          ),
          update: (context, auth, repo, sales, controller) =>
              controller ??
              SessionController(
                repo,
                context.read<TelegramQueueService>(),
                sales,
              ),
        ),
        ChangeNotifierProvider<CartController>(
          create: (context) => CartController(),
        ),
        ChangeNotifierProxyProvider<CatalogRepository, CatalogController>(
          create: (context) =>
              CatalogController(context.read<CatalogRepository>()),
          update: (context, repo, controller) =>
              controller ?? CatalogController(repo),
        ),
        ChangeNotifierProxyProvider<
          ReceiptSettingsRepository,
          ReceiptSettingsController
        >(
          create: (context) => ReceiptSettingsController(
            context.read<ReceiptSettingsRepository>(),
          ),
          update: (context, repo, controller) =>
              controller ?? ReceiptSettingsController(repo),
        ),
        ChangeNotifierProxyProvider<
          TelegramSettingsRepository,
          TelegramSettingsController
        >(
          create: (context) => TelegramSettingsController(
            context.read<TelegramSettingsRepository>(),
          ),
          update: (context, repo, controller) =>
              controller ?? TelegramSettingsController(repo),
        ),
        ChangeNotifierProxyProvider<UsersRepository, UsersController>(
          create: (context) => UsersController(context.read<UsersRepository>()),
          update: (context, repo, controller) =>
              controller ?? UsersController(repo),
        ),
        ChangeNotifierProxyProvider<ReportsRepository, ReportsController>(
          create: (context) =>
              ReportsController.withDefaults(context.read<ReportsRepository>()),
          update: (context, repo, controller) =>
              controller ?? ReportsController.withDefaults(repo),
        ),
      ],
      child: const _AppBootstrap(),
    );
  }
}

class _AppBootstrap extends StatefulWidget {
  const _AppBootstrap();

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TelegramQueueService>().start();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fast Food POS',
      theme: AppTheme.light(),
      home: const SessionGate(),
    );
  }
}
