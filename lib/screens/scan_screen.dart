import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/app_store.dart';
import '../services/scan_feedback.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'result_screen.dart';

/// Leitor pela câmera. Só existe enquanto a aba está aberta, então a câmera
/// é liberada ao trocar de aba.
class ScanScreen extends StatefulWidget {
  const ScanScreen({required this.store, super.key});

  final AppStore store;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  final _feedback = ScanFeedback();

  bool _busy = false;
  String? _lastValue;
  DateTime _ignoreLastUntil = DateTime(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_busy || !_controller.value.hasCameraPermission) return;
    switch (state) {
      case AppLifecycleState.resumed:
        _start();
      case AppLifecycleState.inactive:
        unawaited(_controller.stop());
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller.dispose());
    _feedback.dispose();
    super.dispose();
  }

  void _start() {
    if (!mounted || _controller.value.isStarting) return;
    unawaited(_controller.start());
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_busy) return;
    final value = capture.barcodes.firstOrNull?.rawValue;
    if (value == null || value.isEmpty) return;
    if (value == _lastValue && DateTime.now().isBefore(_ignoreLastUntil)) {
      return;
    }
    _busy = true;
    await _open(value);
  }

  Future<void> _open(String value) async {
    final entry = widget.store.add(value, EntrySource.scanned);
    unawaited(_feedback.play(widget.store));
    await _controller.stop();
    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(store: widget.store, entry: entry),
      ),
    );

    // Evita reabrir o mesmo código ainda enquadrado ao voltar.
    _lastValue = value;
    _ignoreLastUntil = DateTime.now().add(const Duration(seconds: 2));
    _busy = false;
    _start();
  }

  Future<void> _pickImage() async {
    _busy = true;
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image == null) return;
      final capture = await _controller.analyzeImage(image.path);
      final value = capture?.barcodes.firstOrNull?.rawValue;
      if (value != null && value.isNotEmpty) {
        await _open(value);
      } else if (mounted) {
        showMessage(context, 'Nenhum QR Code encontrado na imagem.');
      }
    } catch (error) {
      debugPrint('Falha ao analisar imagem: $error');
      if (mounted) showMessage(context, 'Não foi possível ler essa imagem.');
    } finally {
      _busy = false;
      _start();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => _CameraError(
              error: error,
              onRetry: () async {
                await _controller.stop();
                _start();
              },
            ),
          ),
          // Moldura e dica somem quando a tela mostra um erro da câmera.
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, child) =>
                state.error == null ? child! : const SizedBox.shrink(),
            child: const IgnorePointer(child: _Guide()),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: _toolbar(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolbar() {
    return ValueListenableBuilder<MobileScannerState>(
      valueListenable: _controller,
      builder: (context, state, _) {
        final running = state.isRunning;
        final hasTorch = state.torchState != TorchState.unavailable;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Lanterna',
                color: Colors.white,
                disabledColor: Colors.white30,
                onPressed: running && hasTorch ? _controller.toggleTorch : null,
                icon: Icon(
                  state.torchState == TorchState.on
                      ? Icons.flash_on_rounded
                      : Icons.flash_off_rounded,
                ),
              ),
              // A web não oferece leitura a partir de arquivo.
              if (!kIsWeb)
                IconButton(
                  tooltip: 'Ler de uma imagem',
                  color: Colors.white,
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image_outlined),
                ),
              IconButton(
                tooltip: 'Trocar câmera',
                color: Colors.white,
                disabledColor: Colors.white30,
                onPressed: running ? () => _controller.switchCamera() : null,
                icon: const Icon(Icons.cameraswitch_outlined),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error, required this.onRetry});

  final MobileScannerException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;

    return ColoredBox(
      color: AppColors.navy,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                color: Colors.white,
                size: 56,
              ),
              const SizedBox(height: 16),
              Text(
                denied
                    ? 'Sem acesso à câmera. Libere a permissão nas '
                          'configurações do aparelho ou do navegador.'
                    : 'Não foi possível abrir a câmera.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                onPressed: onRetry,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Guide extends StatelessWidget {
  const _Guide();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      painter: _FramePainter(),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Aponte a câmera para um QR Code',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              shadows: [Shadow(blurRadius: 8)],
            ),
          ),
        ),
      ),
    );
  }
}

/// Os quatro cantos que marcam a área de leitura.
class _FramePainter extends CustomPainter {
  const _FramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final side = (size.shortestSide * 0.68).clamp(0.0, 320.0);
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: side,
      height: side,
    );
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const arm = 40.0;

    for (final (corner, dx, dy) in [
      (rect.topLeft, 1.0, 1.0),
      (rect.topRight, -1.0, 1.0),
      (rect.bottomLeft, 1.0, -1.0),
      (rect.bottomRight, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx, corner.dy + arm * dy)
          ..lineTo(corner.dx, corner.dy)
          ..lineTo(corner.dx + arm * dx, corner.dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => false;
}
