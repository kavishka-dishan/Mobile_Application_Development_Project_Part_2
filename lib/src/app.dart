import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'router.dart';
import 'state/app_state.dart';
import 'theme/vestra_theme.dart';

class VestraApp extends StatefulWidget {
  const VestraApp({super.key});

  @override
  State<VestraApp> createState() => _VestraAppState();
}

class _VestraAppState extends State<VestraApp> {
  late final AppState _app;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _app = AppState()..bootstrap();
    _router = buildRouter(_app);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _app),
      ],
      child: Consumer<AppState>(
        builder: (context, app, _) {
          return MaterialApp.router(
            title: 'Vestra',
            debugShowCheckedModeBanner: false,
            theme: VestraTheme.light(),
            darkTheme: VestraTheme.dark(),
            themeMode: app.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}

