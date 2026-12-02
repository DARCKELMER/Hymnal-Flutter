import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:hymnal_app/core/constants/app_assets.dart';
import 'package:hymnal_app/l10n/generated/app_localizations.dart';
import 'package:hymnal_app/styles/glass/glass_tokens.dart';
import 'package:hymnal_app/styles/glass/glass_typography.dart';
import 'package:hymnal_app/widgets/app_scaffold.dart';
import 'package:hymnal_app/widgets/detail_opener.dart';
import 'package:hymnal_app/widgets/glass/glass_card.dart';
import 'package:hymnal_app/widgets/glass/glass_icon_button.dart';
import 'package:hymnal_app/widgets/glass/glass_zone.dart';

/// Licencias, en tarjetas de cristal por sección: la app y sus autores,
/// los derechos de los himnos, las fuentes y los paquetes de código. Al
/// tocar una fuente o un paquete, su licencia se despliega ahí mismo.
///
/// En tableta se abre en el panel derecho (ver [DetailOpener]).
class LicensesScreen extends StatefulWidget {
  const LicensesScreen({required this.version, super.key});

  /// Versión de la app, p. ej. "5.0.2 (1)".
  final String version;

  /// Fuentes empaquetadas (sus licencias se registran en `main.dart`).
  static const Set<String> fonts = {'Inter', 'Literata'};

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  /// Se arma después de la animación de entrada para no trabarla (son
  /// cientos de licencias).
  late final Future<Map<String, List<LicenseEntry>>> _licenses = Future.wait([
    _load(),
    Future<void>.delayed(const Duration(milliseconds: 380)),
  ]).then((r) => r.first as Map<String, List<LicenseEntry>>);

  /// La fuente o el paquete desplegado.
  String? _open;

  static Future<Map<String, List<LicenseEntry>>> _load() async {
    final byPackage = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final package in entry.packages) {
        (byPackage[package] ??= []).add(entry);
      }
    }
    final names = byPackage.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return {for (final n in names) n: byPackage[n]!};
  }

  void _toggle(String name) =>
      setState(() => _open = _open == name ? null : name);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = GlassTokens.of(context);
    final detail = DetailPage.of(context);
    final body = TextStyle(
      fontFamily: GlassTypography.ui,
      fontSize: 14,
      height: 1.4,
      color: tokens.textSecondary,
    );

    return AppScaffold(
      showPlayer: false,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                GlassMetrics.screenMarginPhone,
                8,
                GlassMetrics.screenMarginPhone,
                120,
              ),
              children: [
                Row(
                  children: [
                    GlassZone(
                      child: detail != null
                          ? GlassIconButton(
                              icon: Icons.close_rounded,
                              semanticLabel: MaterialLocalizations.of(context)
                                  .closeButtonTooltip,
                              onPressed: detail.onClose,
                            )
                          : GlassIconButton(
                              icon: Icons.chevron_left_rounded,
                              semanticLabel: MaterialLocalizations.of(context)
                                  .backButtonTooltip,
                              onPressed: () => Navigator.of(context).maybePop(),
                            ),
                    ),
                    const SizedBox(width: GlassMetrics.gapS),
                    Expanded(
                      child: Text(
                        l10n.licenses,
                        style: GlassTypography.screenTitle(tokens.textPrimary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: GlassMetrics.gapM),

                // La app y sus autores.
                _Card(
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            AppAssets.appIcon,
                            width: 56,
                            height: 56,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.appName,
                                style: GlassTypography.listRow(
                                  tokens.textPrimary,
                                  selected: true,
                                ).copyWith(fontSize: 20),
                              ),
                              Text(
                                '${l10n.version} ${widget.version}',
                                style: body,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(l10n.aboutDevelopers, style: body),
                    const SizedBox(height: 4),
                    Text(l10n.creditsBasedOn, style: body),
                    const SizedBox(height: 4),
                    Text(l10n.creditsRedesign, style: body),
                    const SizedBox(height: 4),
                    Text(
                      l10n.applicationLegalese(DateTime.now().year.toString()),
                      style: body,
                    ),
                  ],
                ),

                _Card(
                  title: l10n.licensesHymnsTitle,
                  children: [Text(l10n.licensesHymnsBody, style: body)],
                ),

                FutureBuilder<Map<String, List<LicenseEntry>>>(
                  future: _licenses,
                  builder: (context, snapshot) {
                    final licenses = snapshot.data;
                    if (licenses == null) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final fonts = [
                      for (final n in licenses.keys)
                        if (LicensesScreen.fonts.contains(n)) n,
                    ];
                    final packages = [
                      for (final n in licenses.keys)
                        if (!LicensesScreen.fonts.contains(n)) n,
                    ];
                    _LicenseRow row(String name) => _LicenseRow(
                      name: name,
                      entries: licenses[name]!,
                      open: _open == name,
                      onTap: () => _toggle(name),
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (fonts.isNotEmpty)
                          _Card(
                            title: l10n.licensesFonts,
                            children: [for (final n in fonts) row(n)],
                          ),
                        _Card(
                          title: l10n.licensesPackages,
                          children: [
                            Text(l10n.licensesPackagesBody, style: body),
                            const SizedBox(height: 6),
                            for (final n in packages) row(n),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta de cristal de una sección, con su título en versalitas (como en
/// Ajustes).
class _Card extends StatelessWidget {
  const _Card({required this.children, this.title});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final title = this.title;
    return Padding(
      padding: const EdgeInsets.only(bottom: GlassMetrics.gapM),
      child: GlassCard(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Semantics(
                header: true,
                child: Text(
                  GlassTypography.sectionText(title),
                  style: GlassTypography.sectionLabel(tokens.textSecondary),
                ),
              ),
              const SizedBox(height: GlassMetrics.gapS),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Una fuente o un paquete: nombre, cuántas licencias tiene y, al tocarlo,
/// el texto de sus licencias debajo.
class _LicenseRow extends StatelessWidget {
  const _LicenseRow({
    required this.name,
    required this.entries,
    required this.open,
    required this.onTap,
  });

  final String name;
  final List<LicenseEntry> entries;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = GlassTokens.of(context);
    final small = TextStyle(
      fontFamily: GlassTypography.ui,
      fontSize: 13,
      color: tokens.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          style: GlassTypography.listRow(
                            tokens.textPrimary,
                            selected: true,
                          ),
                        ),
                        Text(l10n.licensesCount(entries.length), style: small),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: open ? .25 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: tokens.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _LicenseText(entries: entries),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// El texto de las licencias, párrafo por párrafo (con su sangría).
class _LicenseText extends StatelessWidget {
  const _LicenseText({required this.entries});

  final List<LicenseEntry> entries;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final style = TextStyle(
      fontFamily: GlassTypography.ui,
      fontSize: 12.5,
      height: 1.45,
      color: tokens.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0)
            Divider(
              height: 24,
              color: tokens.textSecondary.withValues(alpha: .3),
            ),
          for (final p in entries[i].paragraphs)
            Padding(
              padding: EdgeInsets.only(
                top: 6,
                left: p.indent == LicenseParagraph.centeredIndent
                    ? 0
                    : 14.0 * p.indent,
              ),
              child: Text(
                p.text,
                style: style,
                textAlign: p.indent == LicenseParagraph.centeredIndent
                    ? TextAlign.center
                    : TextAlign.start,
              ),
            ),
        ],
      ],
    );
  }
}
