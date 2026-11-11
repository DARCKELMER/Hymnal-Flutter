import 'package:audio_service/audio_service.dart' as audio;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hymnal_app/constants/developer_info.dart';
import 'package:hymnal_app/l10n/generated/app_localizations.dart';
import 'package:hymnal_app/layers/screens/developer/developer_screen.dart';
import 'package:hymnal_app/services/audio_handler.dart';
import 'package:hymnal_app/services/audio_service.dart';
import 'package:hymnal_app/services/locator_service.dart';
import 'package:hymnal_app/styles/theme.dart';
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
  });

  testWidgets('Perfil del desarrollador: foto, nombre y habilidades', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const GlassScope(tintAmount: 0, child: DeveloperScreen()),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(DeveloperInfo.name), findsOneWidget);
    expect(find.text('Ingeniero de Sistemas · Cloud DevOps'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget); // La foto.
    expect(find.byType(SvgPicture), findsNWidgets(8)); // Los logos.
    for (final skill in [
      'Servidores Linux',
      'Docker',
      'Kubernetes',
      'n8n',
      'Java',
      'NestJS',
      'React',
      'Flutter',
    ]) {
      expect(find.text(skill), findsOneWidget, reason: skill);
    }
    // Contacto: LinkedIn, correo y WhatsApp (GitHub aún sin enlace).
    await tester.dragUntilVisible(
      find.text('WhatsApp'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    expect(find.text(DeveloperInfo.email), findsOneWidget);
    expect(find.text(DeveloperInfo.whatsappDisplay), findsOneWidget);
    expect(find.text('LinkedIn'), findsOneWidget);
    expect(find.text('GitHub'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
