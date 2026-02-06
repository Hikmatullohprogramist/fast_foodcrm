import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/db/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  await database.init();
  runApp(FastFoodApp(database: database));
}
