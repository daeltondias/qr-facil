import 'package:material_ui/material_ui.dart';

import 'data/app_store.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

class QrFacilApp extends StatelessWidget {
  const QrFacilApp({required this.store, this.theme, super.key});

  final AppStore store;
  final ThemeData? theme;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QR Fácil',
      debugShowCheckedModeBanner: false,
      theme: theme ?? buildTheme(),
      // Em telas largas (web no computador), mantém a largura de celular.
      builder: (context, child) => ColoredBox(
        color: const Color(0xFF0A0B14),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ClipRect(child: child),
          ),
        ),
      ),
      home: HomeShell(store: store),
    );
  }
}
