import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../models/qr_payload.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'form_screen.dart';

class GenerateScreen extends StatelessWidget {
  const GenerateScreen({required this.store, super.key});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      title: 'Criar QR Code',
      child: GridView(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisExtent: 150,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        children: [
          _Tile(
            label: 'Área de transferência',
            icon: Icons.content_paste_rounded,
            color: const Color(0xFFFDC65E),
            onTap: () => _fromClipboard(context),
          ),
          for (final type in const [
            QrType.url,
            QrType.text,
            QrType.wifi,
            QrType.phone,
            QrType.email,
            QrType.sms,
          ])
            _Tile(
              label: type.label,
              icon: type.icon,
              color: type.color,
              onTap: () => _openForm(context, type),
            ),
        ],
      ),
    );
  }

  void _openForm(BuildContext context, QrType type, [String initial = '']) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            FormScreen(store: store, type: type, initialValue: initial),
      ),
    );
  }

  Future<void> _fromClipboard(BuildContext context) async {
    String? text;
    try {
      text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    } catch (_) {
      // Alguns navegadores bloqueiam a leitura da área de transferência.
    }
    if (!context.mounted) return;
    if (text == null || text.trim().isEmpty) {
      showMessage(context, 'Não há texto disponível para colar.');
      return;
    }
    _openForm(context, QrType.text, text.trim());
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: color,
                child: Icon(icon, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
