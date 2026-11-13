import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:just_audio/just_audio.dart';

import 'package:hymnal_app/services/settings_service.dart';

/// Sonido suave de papel al pasar la hoja (`assets/sounds/page_turn.wav`,
/// generado para este proyecto).
///
/// Usa un reproductor aparte que **no pide el foco de audio**: si un himno
/// está sonando, sigue sonando (el papel se mezcla encima).
abstract final class PageSound {
  static AudioPlayer? _player;
  static bool _failed = false;

  static const String asset = 'assets/sounds/page_turn.wav';

  /// Suena si está activado en Ajustes.
  static Future<void> play() async {
    if (_failed) return;
    if (GetIt.I.isRegistered<SettingsService>() &&
        !GetIt.I<SettingsService>().pageSound) {
      return;
    }
    try {
      var player = _player;
      if (player == null) {
        player = AudioPlayer(
          handleInterruptions: false,
          androidApplyAudioAttributes: false,
          handleAudioSessionActivation: false,
        );
        await player.setAsset(asset);
        await player.setVolume(.7);
        _player = player;
      }
      await player.seek(Duration.zero);
      // play() termina al acabar el sonido: no se espera.
      unawaited(player.play());
    } catch (e) {
      // Sin el complemento (pruebas) o sin audio: en silencio.
      _failed = true;
      if (kDebugMode) debugPrint('[PageSound] $e');
    }
  }
}
