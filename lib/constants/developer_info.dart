/// Datos del desarrollador del rediseño Liquid Glass (pantalla
/// Ajustes > Acerca de > Desarrollador).
///
/// Un enlace vacío oculta su botón.
class DeveloperInfo {
  DeveloperInfo._();

  static const String name = 'Elmer Calla Huayhua';
  static const String photo = 'assets/developer/elmer.webp';

  /// Herramientas de infraestructura (nombres propios, sin traducir).
  static const List<String> devOpsTools = ['Docker', 'Kubernetes', 'n8n'];

  /// Lenguajes y frameworks.
  static const List<String> devTools = ['Java', 'NestJS', 'React', 'Flutter'];

  // Contacto (pendiente de completar).
  static const String githubUrl = '';
  static const String linkedinUrl = '';
  static const String email = '';

  /// Número con código de país, solo dígitos (p. ej. 591XXXXXXXX).
  static const String whatsapp = '';
}
