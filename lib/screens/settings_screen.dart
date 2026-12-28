import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.store, super.key});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      title: 'Ajustes',
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  // Navegadores não expõem a vibração da mesma forma.
                  if (!kIsWeb)
                    SwitchListTile(
                      title: const Text('Vibrar'),
                      subtitle: const Text('Ao ler um código'),
                      value: store.vibrate,
                      onChanged: store.setVibrate,
                    ),
                  SwitchListTile(
                    title: const Text('Bipe'),
                    subtitle: const Text('Tocar um som ao ler um código'),
                    value: store.beep,
                    onChanged: store.setBeep,
                  ),
                  SwitchListTile(
                    title: const Text('Repetidos no histórico'),
                    subtitle: const Text(
                      'Salvar novamente um código já existente',
                    ),
                    value: store.saveDuplicates,
                    onChanged: store.setSaveDuplicates,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(
                  Icons.delete_sweep_outlined,
                  color: AppColors.pink,
                ),
                title: const Text('Limpar histórico'),
                subtitle: const Text('Os favoritos são mantidos'),
                enabled: store.entries.any((e) => !e.favorite),
                onTap: () => _confirmClear(context),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'QR Fácil 1.0.0\nSeu histórico fica somente neste dispositivo.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar histórico?'),
        content: const Text('Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
    if (confirmed == true) store.clearHistory();
  }
}
