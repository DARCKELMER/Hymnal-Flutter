import 'package:flutter/material.dart';

/// Abre una pantalla (p. ej. Licencias) en el **panel derecho** cuando la
/// pantalla principal lo tiene (tableta, vista expandida); si no, navega a
/// ella como pantalla normal.
class DetailOpener extends InheritedWidget {
  const DetailOpener({required this.onOpen, required super.child, super.key});

  final ValueChanged<WidgetBuilder>? onOpen;

  static DetailOpener? _of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DetailOpener>();

  static void open(BuildContext context, WidgetBuilder builder) {
    final onOpen = _of(context)?.onOpen;
    if (onOpen != null) {
      onOpen(builder);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: builder));
  }

  @override
  bool updateShouldNotify(DetailOpener oldWidget) => onOpen != oldWidget.onOpen;
}

/// Marca una pantalla abierta en el panel derecho: se cierra con
/// [DetailPage.onClose] en vez de volver atrás.
class DetailPage extends InheritedWidget {
  const DetailPage({required this.onClose, required super.child, super.key});

  final VoidCallback onClose;

  static DetailPage? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DetailPage>();

  @override
  bool updateShouldNotify(DetailPage oldWidget) => onClose != oldWidget.onClose;
}
