import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme.dart';
import 'generate_screen.dart';
import 'history_screen.dart';
import 'scan_screen.dart';
import 'settings_screen.dart';

/// Abas principais, com o botão de leitura no centro da barra.
class HomeShell extends StatefulWidget {
  const HomeShell({required this.store, super.key});

  final AppStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _scanTab = 2;

  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;

    return Scaffold(
      backgroundColor: AppColors.navy,
      body: switch (_tab) {
        0 => GenerateScreen(store: store),
        1 => HistoryScreen(key: const ValueKey('history'), store: store),
        _scanTab => ScanScreen(store: store),
        3 => HistoryScreen(
          key: const ValueKey('favorites'),
          store: store,
          favoritesOnly: true,
        ),
        _ => SettingsScreen(store: store),
      },
      bottomNavigationBar: _bar(),
    );
  }

  Widget _bar() {
    // O fundo acompanha a tela para os cantos arredondados aparecerem.
    return ColoredBox(
      color: _tab == _scanTab ? Colors.black : AppColors.surface,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _item(0, Icons.grid_view_rounded, 'Criar'),
                _item(1, Icons.schedule_rounded, 'Histórico'),
                _scanButton(),
                _item(3, Icons.favorite_border_rounded, 'Favoritos'),
                _item(4, Icons.settings_outlined, 'Ajustes'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int index, IconData icon, String label) {
    return IconButton(
      tooltip: label,
      isSelected: _tab == index,
      onPressed: () => setState(() => _tab = index),
      icon: Icon(icon, color: _tab == index ? Colors.white : Colors.white38),
    );
  }

  Widget _scanButton() {
    return Tooltip(
      message: 'Ler QR Code',
      child: Material(
        color: AppColors.blue,
        elevation: 8,
        shadowColor: AppColors.blue,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _tab = _scanTab),
          child: const SizedBox.square(
            dimension: 60,
            child: Icon(
              Icons.qr_code_scanner_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ),
      ),
    );
  }
}
