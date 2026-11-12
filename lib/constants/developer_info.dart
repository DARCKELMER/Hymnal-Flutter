import 'dart:ui';

/// Una herramienta del perfil: su logo (Simple Icons, CC0), color de marca
/// y sitio oficial.
class DeveloperTool {
  const DeveloperTool({
    required this.name,
    required this.logo,
    required this.url,
    required this.color,
  });

  /// Nombre (o, si se pasa una etiqueta traducida, solo para accesibilidad).
  final String name;
  final String logo;
  final String url;

  /// Color de marca (el logo va sobre un círculo blanco: se lee igual de
  /// día y de noche).
  final Color color;
}

/// Datos del desarrollador del rediseño Liquid Glass (pantalla
/// Ajustes > Acerca de > Desarrollador).
///
/// Un enlace vacío oculta su botón.
class DeveloperInfo {
  DeveloperInfo._();

  static const String name = 'Elmer Calla Huayhua';
  static const String photo = 'assets/developer/elmer.webp';

  static const String _logos = 'assets/developer/logos';

  /// Linux (la etiqueta se traduce: "Administración de servidores Linux").
  static const DeveloperTool linux = DeveloperTool(
    name: 'Linux',
    logo: '$_logos/linux.svg',
    url: 'https://www.kernel.org',
    color: Color(0xFF1B1B1B),
  );

  /// Infraestructura y automatización.
  static const List<DeveloperTool> devOpsTools = [
    DeveloperTool(
      name: 'Docker',
      logo: '$_logos/docker.svg',
      url: 'https://www.docker.com',
      color: Color(0xFF2496ED),
    ),
    DeveloperTool(
      name: 'Kubernetes',
      logo: '$_logos/kubernetes.svg',
      url: 'https://kubernetes.io',
      color: Color(0xFF326CE5),
    ),
    DeveloperTool(
      name: 'n8n',
      logo: '$_logos/n8n.svg',
      url: 'https://n8n.io',
      color: Color(0xFFEA4B71),
    ),
  ];

  /// Lenguajes y frameworks.
  static const List<DeveloperTool> devTools = [
    DeveloperTool(
      name: 'Java',
      logo: '$_logos/java.svg',
      url: 'https://dev.java',
      color: Color(0xFFED8B00),
    ),
    DeveloperTool(
      name: 'NestJS',
      logo: '$_logos/nestjs.svg',
      url: 'https://nestjs.com',
      color: Color(0xFFE0234E),
    ),
    DeveloperTool(
      name: 'React',
      logo: '$_logos/react.svg',
      url: 'https://react.dev',
      color: Color(0xFF1FA8D1),
    ),
    DeveloperTool(
      name: 'Flutter',
      logo: '$_logos/flutter.svg',
      url: 'https://flutter.dev',
      color: Color(0xFF02569B),
    ),
  ];

  // Contacto (un enlace vacío oculta su botón).
  static const String githubUrl = 'https://github.com/DARCKELMER';
  static const String linkedinUrl =
      'https://www.linkedin.com/in/elmer-calla-huayhua-a49864407';
  static const String email = 'callaelmer56@gmail.com';

  /// Número con código de país, solo dígitos (p. ej. 591XXXXXXXX).
  static const String whatsapp = '59168188265';

  /// El número como se muestra.
  static const String whatsappDisplay = '+591 68188265';
}
