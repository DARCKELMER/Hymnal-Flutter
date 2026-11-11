import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:hymnal_app/services/settings_service.dart';

/// Mantiene la pantalla encendida mientras haya algún himno abierto (si el
/// ajuste "Mantener pantalla encendida" está activo).
///
/// Cuenta referencias: cada pantalla de himno llama a [acquire] al abrirse
/// y a [release] al cerrarse. Así, cerrar un himno abierto encima de otro
/// no apaga la pantalla del de abajo.
class ScreenAwake {
  ScreenAwake._();

  static int _holders = 0;

  /// Pantallas de himno abiertas.
  @visibleForTesting
  static int get holders => _holders;

  static void acquire() {
    _holders++;
    update();
  }

  static void release() {
    if (_holders > 0) _holders--;
    update();
  }

  /// Aplica el estado actual (también al cambiar el ajuste).
  static void update() {
    final settings = GetIt.I.isRegistered<SettingsService>()
        ? GetIt.I<SettingsService>()
        : null;
    final enable = _holders > 0 && (settings?.keepScreenOn ?? false);
    WakelockPlus.toggle(enable: enable).catchError((Object e) {
      debugPrint('Warning: Failed to toggle wakelock: $e');
    });
  }
}
