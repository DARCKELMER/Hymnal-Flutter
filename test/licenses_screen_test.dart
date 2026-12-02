import 'package:audio_service/audio_service.dart' as audio;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hymnal_app/l10n/generated/app_localizations.dart';
import 'package:hymnal_app/layers/screens/settings/licenses_screen.dart';
import 'package:hymnal_app/services/audio_handler.dart';
import 'package:hymnal_app/services/audio_service.dart';
import 'package:hymnal_app/services/locator_service.dart';
import 'package:hymnal_app/styles/theme.dart';
import 'package:hymnal_app/widgets/detail_opener.dart';
import 'package:hymnal_app/widgets/glass/glass_scope.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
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
    GetIt.I.registerSingleton<AudioService>(AudioService.test());

    LicenseRegistry.reset();
    LicenseRegistry.addLicense(() async* {
      yield const LicenseEntryWithLineBreaks(['Inter'], 'Licencia de Inter.');
      yield const LicenseEntryWithLineBreaks([
        'paquete_x',
      ], 'Texto de la licencia del paquete X.');
    });
  });

  Future<void> pump(WidgetTester tester, {VoidCallback? onClose}) async {
    tester.view.physicalSize = const Size(390, 1400) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    Widget screen = const LicensesScreen(version: '5.0.2 (1)');
    if (onClose != null) screen = DetailPage(onClose: onClose, child: screen);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: GlassScope(tintAmount: 0, child: screen),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('Licencias por secciones; la licencia se despliega ahí mismo', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Versión 5.0.2 (1)'), findsOneWidget);
    expect(find.text('HIMNOS Y MÚSICA'), findsOneWidget);
    expect(find.text('FUENTES'), findsOneWidget);
    expect(find.text('PAQUETES DE CÓDIGO'), findsOneWidget);
    expect(find.text('Inter'), findsOneWidget);
    expect(find.text('paquete_x'), findsOneWidget);
    expect(find.text('1 licencia'), findsNWidgets(2));

    // Cerrada no se ve el texto; al tocar se despliega y al volver a
    // tocar se pliega.
    expect(find.text('Texto de la licencia del paquete X.'), findsNothing);
    await tester.tap(find.text('paquete_x'));
    await tester.pumpAndSettle();
    expect(find.text('Texto de la licencia del paquete X.'), findsOneWidget);
    await tester.tap(find.text('paquete_x'));
    await tester.pumpAndSettle();
    expect(find.text('Texto de la licencia del paquete X.'), findsNothing);
  });

  testWidgets('en el panel derecho se cierra con la X', (tester) async {
    var closed = false;
    await pump(tester, onClose: () => closed = true);
    await tester.tap(find.byIcon(Icons.close_rounded));
    expect(closed, isTrue);
  });
}
