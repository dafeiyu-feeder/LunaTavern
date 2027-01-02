import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/brand.dart';
import 'screens/home_shell.dart';
import 'state/app_state.dart';
import 'theme/luna_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  final appState = AppState();
  await appState.initialize();

  runApp(
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const OtherlaneApp(),
    ),
  );
}

class OtherlaneApp extends StatelessWidget {
  const OtherlaneApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final themePack = appState.activeTheme;
    SystemChrome.setSystemUIOverlayStyle(LunaTheme.systemOverlayStyle(themePack));

    return MaterialApp(
      title: AppBrand.appName,
      debugShowCheckedModeBanner: false,
      theme: LunaTheme.buildTheme(themePack),
      home: const HomeShell(),
    );
  }
}
