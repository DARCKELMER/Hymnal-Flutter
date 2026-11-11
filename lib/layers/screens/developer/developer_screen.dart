import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:hymnal_app/constants/developer_info.dart';
import 'package:hymnal_app/l10n/generated/app_localizations.dart';
import 'package:hymnal_app/styles/glass/glass_tokens.dart';
import 'package:hymnal_app/styles/glass/glass_typography.dart';
import 'package:hymnal_app/widgets/app_scaffold.dart';
import 'package:hymnal_app/widgets/glass/glass_card.dart';
import 'package:hymnal_app/widgets/glass/glass_icon_button.dart';
import 'package:hymnal_app/widgets/glass/glass_zone.dart';

/// Perfil del desarrollador del rediseño: foto, nombre, profesión,
/// especialidad, herramientas y contacto, en tarjetas de cristal.
class DeveloperScreen extends StatelessWidget {
  const DeveloperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = GlassTokens.of(context);
    final contacts = <_Contact>[
      if (DeveloperInfo.githubUrl.isNotEmpty)
        _Contact(
          icon: Icons.code_rounded,
          title: 'GitHub',
          subtitle: _short(DeveloperInfo.githubUrl),
          uri: Uri.parse(DeveloperInfo.githubUrl),
        ),
      if (DeveloperInfo.linkedinUrl.isNotEmpty)
        _Contact(
          icon: Icons.work_outline_rounded,
          title: 'LinkedIn',
          subtitle: _short(DeveloperInfo.linkedinUrl),
          uri: Uri.parse(DeveloperInfo.linkedinUrl),
        ),
      if (DeveloperInfo.email.isNotEmpty)
        _Contact(
          icon: Icons.mail_outline_rounded,
          title: l10n.developerEmail,
          subtitle: DeveloperInfo.email,
          uri: Uri(scheme: 'mailto', path: DeveloperInfo.email),
        ),
      if (DeveloperInfo.whatsapp.isNotEmpty)
        _Contact(
          icon: Icons.chat_outlined,
          title: 'WhatsApp',
          subtitle: DeveloperInfo.whatsappDisplay,
          uri: Uri.parse('https://wa.me/${DeveloperInfo.whatsapp}'),
        ),
    ];

    return AppScaffold(
      showPlayer: false,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: GlassZone(
                  child: GlassIconButton(
                    icon: Icons.chevron_left_rounded,
                    semanticLabel: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      GlassMetrics.screenMarginPhone,
                      8,
                      GlassMetrics.screenMarginPhone,
                      48,
                    ),
                    children: [
                      _Card(
                        child: Column(
                          children: [
                            const SizedBox(height: 6),
                            _Avatar(ring: tokens.vivid),
                            const SizedBox(height: 16),
                            Text(
                              DeveloperInfo.name,
                              textAlign: TextAlign.center,
                              style: GlassTypography.screenTitle(
                                tokens.textPrimary,
                              ).copyWith(fontSize: 26),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.developerRole,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: GlassTypography.ui,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: tokens.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.developerRedesign,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: GlassTypography.ui,
                                fontSize: 13,
                                color: tokens.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],
                        ),
                      ),
                      _Card(
                        title: l10n.developerSpecialty,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _ToolChip(
                              label: l10n.developerCloudDevOps,
                              icon: Icons.cloud_outlined,
                            ),
                            _ToolChip(
                              label: l10n.developerLinux,
                              tool: DeveloperInfo.linux,
                            ),
                            for (final tool in DeveloperInfo.devOpsTools)
                              _ToolChip(label: tool.name, tool: tool),
                          ],
                        ),
                      ),
                      _Card(
                        title: l10n.developerStack,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final tool in DeveloperInfo.devTools)
                              _ToolChip(label: tool.name, tool: tool),
                          ],
                        ),
                      ),
                      if (contacts.isNotEmpty)
                        _Card(
                          title: l10n.developerContact,
                          child: Column(children: contacts),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "https://github.com/x" → "github.com/x".
  static String _short(String url) =>
      url.replaceFirst(RegExp(r'^https?://(www\.)?'), '');
}

/// Foto circular con anillo del color de acento.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.ring});

  final Color ring;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: DeveloperInfo.name,
      child: Container(
        width: 136,
        height: 136,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ring,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .18),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: ClipOval(
            child: Image.asset(
              DeveloperInfo.photo,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta de cristal con título opcional en versalitas.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.title});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final title = this.title;
    return Padding(
      padding: const EdgeInsets.only(bottom: GlassMetrics.gapM),
      child: Stack(
        children: [
          const Positioned.fill(child: GlassCard(child: SizedBox.expand())),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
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
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Etiqueta de una habilidad o herramienta: su logo en un círculo blanco
/// y el nombre. Con [tool], al tocarla abre su sitio oficial.
class _ToolChip extends StatelessWidget {
  const _ToolChip({required this.label, this.tool, this.icon});

  final String label;
  final DeveloperTool? tool;

  /// Ícono cuando no hay logo (p. ej. "Cloud DevOps").
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final tool = this.tool;
    final radius = BorderRadius.circular(999);
    final chip = Container(
      padding: const EdgeInsets.fromLTRB(5, 5, 14, 5),
      decoration: BoxDecoration(
        color: tokens.vivid.withValues(alpha: .14),
        borderRadius: radius,
        border: Border.all(color: tokens.vivid.withValues(alpha: .35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .12),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: tool != null
                ? SvgPicture.asset(
                    tool.logo,
                    width: 17,
                    height: 17,
                    colorFilter: ColorFilter.mode(tool.color, BlendMode.srcIn),
                    excludeFromSemantics: true,
                  )
                : Icon(icon, size: 17, color: const Color(0xFF4285F4)),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: GlassTypography.ui,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: tokens.textPrimary,
              ),
            ),
          ),
          if (tool != null) ...[
            const SizedBox(width: 6),
            Icon(
              Icons.north_east_rounded,
              size: 14,
              color: tokens.textSecondary,
            ),
          ],
        ],
      ),
    );
    if (tool == null) return chip;
    return Semantics(
      link: true,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: () => launchUrl(
            Uri.parse(tool.url),
            mode: LaunchMode.externalApplication,
          ),
          child: chip,
        ),
      ),
    );
  }
}

/// Fila de contacto que abre el enlace.
class _Contact extends StatelessWidget {
  const _Contact({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.uri,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Uri uri;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => launchUrl(uri, mode: LaunchMode.externalApplication),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            children: [
              Icon(icon, size: 22, color: tokens.textPrimary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: GlassTypography.listRow(
                        tokens.textPrimary,
                        selected: true,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: GlassTypography.ui,
                        fontSize: 13,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: tokens.textPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
