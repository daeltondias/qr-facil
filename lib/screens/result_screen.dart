import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/app_store.dart';
import '../models/qr_payload.dart';
import '../widgets/common.dart';

/// Detalhes de um código lido ou gerado.
class ResultScreen extends StatelessWidget {
  const ResultScreen({required this.store, required this.entry, super.key});

  final AppStore store;
  final QrEntry entry;

  @override
  Widget build(BuildContext context) {
    final content = entry.content;
    final type = detectType(content);
    final wifi = WifiInfo.tryParse(content);
    final uri = launchableUri(content);

    return PageFrame(
      title: type.label,
      actions: [
        ListenableBuilder(
          listenable: store,
          builder: (context, _) => IconButton(
            tooltip: entry.favorite ? 'Remover dos favoritos' : 'Favoritar',
            color: Colors.white,
            onPressed: () => store.toggleFavorite(entry),
            icon: Icon(
              entry.favorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
            ),
          ),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: _QrPreview(content)),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: wifi == null
                  ? SelectableText(content)
                  : _WifiDetails(wifi),
            ),
          ),
          const SizedBox(height: 20),
          if (uri != null) ...[
            FilledButton.icon(
              onPressed: () => _open(context, uri),
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(switch (type) {
                QrType.phone => 'Ligar',
                QrType.email => 'Escrever e-mail',
                QrType.sms => 'Enviar SMS',
                _ => 'Abrir link',
              }),
            ),
            const SizedBox(height: 12),
          ],
          if (wifi != null && wifi.password.isNotEmpty) ...[
            FilledButton.icon(
              onPressed: () => _copy(context, wifi.password, 'Senha copiada.'),
              icon: const Icon(Icons.key_rounded),
              label: const Text('Copiar senha'),
            ),
            const SizedBox(height: 12),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () => _copy(context, content, 'Conteúdo copiado.'),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copiar'),
              ),
              Builder(
                builder: (context) => OutlinedButton.icon(
                  onPressed: () => _shareImage(context),
                  icon: const Icon(Icons.qr_code_2_rounded),
                  label: Text(kIsWeb ? 'Salvar imagem' : 'Compartilhar imagem'),
                ),
              ),
              Builder(
                builder: (context) => OutlinedButton.icon(
                  onPressed: () => _shareText(context),
                  icon: const Icon(Icons.share_rounded),
                  label: const Text('Compartilhar texto'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _copy(BuildContext context, String text, String done) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showMessage(context, done);
  }

  Future<void> _open(BuildContext context, Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('Falha ao abrir: $error');
    }
    if (!opened && context.mounted) {
      showMessage(context, 'Nenhum app conseguiu abrir este conteúdo.');
    }
  }

  /// O iPad exige a posição de onde a folha de compartilhamento sai.
  Rect? _origin(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _shareText(BuildContext context) async {
    final origin = _origin(context);
    try {
      await SharePlus.instance.share(
        ShareParams(text: entry.content, sharePositionOrigin: origin),
      );
    } catch (error) {
      debugPrint('Falha ao compartilhar: $error');
      if (context.mounted) {
        showMessage(context, 'Não foi possível compartilhar.');
      }
    }
  }

  Future<void> _shareImage(BuildContext context) async {
    final origin = _origin(context);
    try {
      final bytes = await renderQrPng(entry.content);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'image/png')],
          fileNameOverrides: const ['qr-facil.png'],
          sharePositionOrigin: origin,
        ),
      );
    } catch (error) {
      debugPrint('Falha ao exportar: $error');
      if (context.mounted) {
        showMessage(context, 'Não foi possível exportar a imagem.');
      }
    }
  }
}

/// PNG com fundo branco e margem, para continuar legível em qualquer lugar.
Future<Uint8List> renderQrPng(String content) async {
  const size = 1024.0;
  const margin = 80.0;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      const Rect.fromLTWH(0, 0, size, size),
      Paint()..color = Colors.white,
    )
    ..translate(margin, margin);

  QrPainter(
    data: content,
    version: QrVersions.auto,
    gapless: true,
  ).paint(canvas, const Size.square(size - margin * 2));

  final picture = recorder.endRecording();
  final image = await picture.toImage(size.toInt(), size.toInt());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}

class _QrPreview extends StatelessWidget {
  const _QrPreview(this.content);

  final String content;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: QrImageView(
          data: content,
          size: 220,
          semanticsLabel: 'QR Code',
          errorStateBuilder: (context, error) => const SizedBox.square(
            dimension: 220,
            child: Center(
              child: Text(
                'Conteúdo grande demais para um QR Code.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WifiDetails extends StatefulWidget {
  const _WifiDetails(this.wifi);

  final WifiInfo wifi;

  @override
  State<_WifiDetails> createState() => _WifiDetailsState();
}

class _WifiDetailsState extends State<_WifiDetails> {
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    final wifi = widget.wifi;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectableText('Rede: ${wifi.ssid}'),
        const SizedBox(height: 8),
        Text('Segurança: ${wifi.security.label}'),
        if (wifi.password.isNotEmpty)
          Row(
            children: [
              Expanded(
                child: Text(
                  'Senha: ${_showPassword ? wifi.password : '••••••••'}',
                ),
              ),
              IconButton(
                tooltip: _showPassword ? 'Ocultar senha' : 'Mostrar senha',
                onPressed: () => setState(() => _showPassword = !_showPassword),
                icon: Icon(
                  _showPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ],
          ),
        if (wifi.hidden) const Text('Rede oculta'),
      ],
    );
  }
}
