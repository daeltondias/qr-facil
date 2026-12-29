import 'package:flutter/services.dart';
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
      // Na web vira o theme-color, a cor da barra no navegador do celular.
      color: AppColors.navy,
      // O topo de todas as telas é escuro: texto e ícones claros na barra de
      // status. A barra de botões do Android é transparente e mostra o azul do
      // app, que é desenhado atrás dela (ver MainActivity).
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light, // Android
          statusBarBrightness: Brightness.dark, // iOS (brilho do fundo)
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.light,
          // Sem isso o Android pode sobrepor um véu para dar contraste.
          systemNavigationBarContrastEnforced: false,
        ),
        // Em telas largas (web no computador), mantém a largura de celular.
        child: ColoredBox(
          color: const Color(0xFF0A0B14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ClipRect(child: child),
            ),
          ),
        ),
      ),
      home: HomeShell(store: store),
    );
  }
}
