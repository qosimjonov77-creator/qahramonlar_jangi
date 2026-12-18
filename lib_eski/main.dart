import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import 'logic/app_controller.dart';
import 'storage/profile_repository.dart';
import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repo = await ProfileRepository.open();

  await windowManager.ensureInitialized();
  const options = WindowOptions(
    size: Size(1180, 760),
    minimumSize: Size(960, 640),
    center: true,
    title: 'Qahramonlar Jangi - Flutter Desktop Edition',
  );
  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppController(repo),
      child: const QahramonlarApp(),
    ),
  );
}

class QahramonlarApp extends StatelessWidget {
  const QahramonlarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qahramonlar Jangi',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const Material(color: AppColors.darker, child: AppShell()),
    );
  }
}
