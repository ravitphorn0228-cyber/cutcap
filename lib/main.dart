import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'core/database/project_database.dart';
import 'core/storage/local_storage_service.dart';
import 'core/theme/cutcap_theme.dart';
import 'features/home/presentation/home_screen.dart';

final localStorageProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError();
});

final projectDbProvider = Provider<ProjectDatabase>((ref) {
  throw UnimplementedError();
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  final storage = LocalStorageService();
  await storage.init();

  final db = ProjectDatabase();
  await db.init(storage.rootDir.path);

  runApp(
    ProviderScope(
      overrides: [
        localStorageProvider.overrideWithValue(storage),
        projectDbProvider.overrideWithValue(db),
      ],
      child: const CutCapApp(),
    ),
  );
}

class CutCapApp extends StatelessWidget {
  const CutCapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CutCap',
      debugShowCheckedModeBanner: false,
      theme: CutCapTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}
