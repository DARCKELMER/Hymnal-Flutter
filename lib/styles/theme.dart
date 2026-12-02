import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hymnal_app/styles/glass/glass_tokens.dart';
import 'package:hymnal_app/styles/glass/glass_typography.dart';

class AppTheme {
  /// Transición entre pantallas: la nueva entra deslizándose por la derecha
  /// mientras la anterior sale por la izquierda (ver [GlassSlideTransitions]).
  static const PageTransitionsTheme _pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: GlassSlideTransitions(),
      TargetPlatform.iOS: GlassSlideTransitions(),
      TargetPlatform.macOS: GlassSlideTransitions(),
      TargetPlatform.windows: GlassSlideTransitions(),
      TargetPlatform.linux: GlassSlideTransitions(),
      TargetPlatform.fuchsia: GlassSlideTransitions(),
    },
  );

  static const Color primaryColor = Color(0xFF1565C0);
  static const Color secondaryColor = Color(0xFF1976D2);
  static const Color accentColor = Color(0xFF42A5F5);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
      ),
      // Inter, empaquetada (funciona sin internet).
      fontFamily: GlassTypography.ui,
      extensions: const [GlassTokens.light],
      pageTransitionsTheme: _pageTransitions,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        titleTextStyle: TextStyle(
          fontFamily: GlassTypography.ui,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: accentColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: accentColor,
        brightness: Brightness.dark,
      ),
      fontFamily: GlassTypography.ui,
      extensions: const [GlassTokens.dark],
      pageTransitionsTheme: _pageTransitions,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        titleTextStyle: const TextStyle(
          fontFamily: GlassTypography.ui,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: accentColor,
        unselectedItemColor: Colors.grey[400],
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.grey[900],
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.grey[850],
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}

/// Transición para pantallas de cristal **sin desvanecer ni superponer**:
/// - las pantallas son transparentes (el paisaje es de la principal), así
///   que si se superponen se ven las dos a la vez, como un parpadeo;
/// - el cristal no se dibuja bien dentro de una capa de opacidad ni en una
///   foto de la pantalla.
///
/// La nueva entra por la derecha y la anterior sale por la izquierda, al
/// mismo ritmo; cada una se recorta a su espacio (p. ej. la columna de
/// Ajustes en tableta).
class GlassSlideTransitions extends PageTransitionsBuilder {
  const GlassSlideTransitions();

  static final Animatable<Offset> _enter = Tween<Offset>(
    begin: const Offset(1, 0),
    end: Offset.zero,
  );
  static final Animatable<Offset> _leave = Tween<Offset>(
    begin: Offset.zero,
    end: const Offset(-1, 0),
  );

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    Animation<double> curve(Animation<double> a) => CurvedAnimation(
      parent: a,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return ClipRect(
      child: SlideTransition(
        position: _leave.animate(curve(secondaryAnimation)),
        child: SlideTransition(
          position: _enter.animate(curve(animation)),
          child: child,
        ),
      ),
    );
  }
}
