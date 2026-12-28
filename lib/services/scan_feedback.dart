import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';

/// Vibração e bipe ao ler um código, conforme os ajustes.
class ScanFeedback {
  AudioPlayer? _player;

  Future<void> play(AppStore store) async {
    try {
      if (store.vibrate) await HapticFeedback.vibrate();
      if (store.beep) {
        final player = _player ??= AudioPlayer();
        await player.play(AssetSource('sounds/beep.wav'));
      }
    } catch (_) {
      // O retorno sensorial é opcional e nunca pode atrapalhar a leitura.
    }
  }

  void dispose() => _player?.dispose();
}
