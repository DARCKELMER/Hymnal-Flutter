// Pruebas finales (plan, sección 10): letra del sistema al 200 % sin
// desbordes y botones con etiqueta para el lector de pantalla, en celular
// y en tableta.
import 'package:audio_service/audio_service.dart' as audio;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hymnal_app/l10n/generated/app_localizations.dart';
import 'package:hymnal_app/layers/screens/developer/developer_screen.dart';
import 'package:hymnal_app/layers/screens/hymn/hymn_screen.dart';
import 'package:hymnal_app/layers/screens/main_tabs_screen.dart';
import 'package:hymnal_app/layers/screens/settings/settings_screen.dart';
import 'package:hymnal_app/services/audio_handler.dart';
import 'package:hymnal_app/services/audio_service.dart';
import 'package:hymnal_app/services/locator_service.dart';
import 'package:hymnal_app/services/settings_service.dart';
import 'package:hymnal_app/styles/theme.dart';
import 'package:hymnal_app/widgets/app_scaffold.dart';
import 'package:hymnal_app/widgets/glass/glass_scope.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SilentAudio extends AudioService {
  _SilentAudio() : super.test();
}

const _phone = Size(390, 844);
const _tablet = Size(1280, 800);

void main() {
  setUp(() async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'selectedHymnal': 'es-newVersion'});
    PackageInfo.setMockInitialValues(
      appName: 'Himnario',
      packageName: 'test',
      version: '0',
      buildNumber: '0',
      buildSignature: '',
    );
    await GetIt.I.reset();
    setupLocator();
    GetIt.I.registerSingleton<audio.AudioHandler>(MyAudioHandler());
    GetIt.I.unregister<AudioService>();
    GetIt.I.registerSingleton<AudioService>(_SilentAudio());
  });

  /// Abre [screen] con la letra del sistema a [scale] y espera a que
  /// cargue (assets reales). Devuelve los errores de dibujo (desbordes).
  Future<List<FlutterErrorDetails>> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    required Size size,
    double scale = 1,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final errors = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      errors.add(details);
      debugPrint('QA-ERROR ${details.toString().replaceAll('\n', ' | ')}');
    };

    await tester.runAsync(() => GetIt.I<SettingsService>().initialize());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: GlassScope(tintAmount: 0, child: screen),
      ),
    );
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(seconds: 1));
    FlutterError.onError = previous; // Antes de cualquier expect.
    return errors;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  final screens = <String, Widget>{
    'Inicio': const MainTabsScreen(),
    'Himno': const HymnScreen(
      hymnalId: 'es-newVersion',
      hymnNumber: 1,
      skipHistory: true,
    ),
    'Ajustes': const AppScaffold(body: SettingsScreen()),
    'Desarrollador': const DeveloperScreen(),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    for (final (device, size) in [('celular', _phone), ('tableta', _tablet)]) {
      testWidgets('$name en $device: letra al 200 % sin desbordes', (
        tester,
      ) async {
        final errors = await pumpScreen(tester, screen, size: size, scale: 2);
        expect(
          errors.map((e) => e.exceptionAsString().split('\n').first),
          isEmpty,
        );
        await close(tester);
      });
    }

    testWidgets('$name: todos los botones tienen etiqueta', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpScreen(tester, screen, size: _phone);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
      await close(tester);
    });
  }

  // Pantalla dividida al 50 % en la tableta (846 dp): dos columnas y el
  // himno en un panel angosto. Debe usar el diseño de celular.
  testWidgets('Himno en panel angosto de tableta: diseño de celular', (
    tester,
  ) async {
    final errors = await pumpScreen(
      tester,
      const Row(
        children: [
          Spacer(),
          SizedBox(
            width: 470,
            child: HymnScreen(
              hymnalId: 'es-newVersion',
              hymnNumber: 1,
              skipHistory: true,
            ),
          ),
        ],
      ),
      size: const Size(846, 1056),
    );
    expect(
      errors.map((e) => e.exceptionAsString().split('\n').first),
      isEmpty,
    );
    expect(find.text('Cantad alegres al Señor'), findsWidgets);
    // "‹ Himno 1 de 614 ›" es solo del diseño de tableta.
    expect(find.textContaining('de 614'), findsNothing);
    await close(tester);
  });
}
