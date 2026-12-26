import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mi_tienda/datos/modelos.dart';
import 'package:mi_tienda/datos/tienda.dart';
import 'package:mi_tienda/main.dart';
import 'package:mi_tienda/servicios/avisos.dart';
import 'package:mi_tienda/servicios/reconocedor.dart';
import 'package:mi_tienda/ui/componentes/componentes.dart';

import 'datos/apoyo.dart';

/// Recuerda lo que se avisó, sin tocar el celular.
class AvisosFalsos extends Avisos {
  bool permiso = false;
  final List<String> bajos = [];

  @override
  Future<bool> permitidos() async => permiso;

  @override
  Future<bool> pedirPermiso() async => permiso = true;

  @override
  Future<void> stockBajo(List<Producto> productos) async =>
      bajos.addAll([for (final p in productos) p.nombre]);
}

/// Abre la app con una tienda de prueba, en un celular pequeño (360 x 740).
Future<Tienda> abrirApp(
  WidgetTester tester, {
  double letra = 1,
  Avisos? avisos,
  bool guiaVista = true,
  Future<void> Function(Tienda)? preparar,
}) async {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = letra;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final tienda = (await tester.runAsync(() async {
    final t = await tiendaDePrueba();
    if (guiaVista) await t.guardarAjuste('guia_vista', 'si');
    await preparar?.call(t);
    return t;
  }))!;
  await tester.pumpWidget(
    MiTienda(
      tienda: tienda,
      reconocedor: Reconocedor(Uint8List(0)),
      avisos: avisos ?? AvisosFalsos(),
    ),
  );
  await reposar(tester);
  return tienda;
}

/// Deja terminar las lecturas de SQLite y las animaciones.
Future<void> reposar(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// El campo de escribir que está bajo el nombre [etiqueta].
Finder campoDe(String etiqueta) => find.descendant(
  of: find.widgetWithText(Campo, etiqueta),
  matching: find.byType(TextFormField),
);

/// Baja por la lista visible hasta encontrar [buscado].
Future<void> bajarHasta(WidgetTester tester, Finder buscado) async {
  for (var i = 0; i < 20 && buscado.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView).last, const Offset(0, -200));
    await reposar(tester);
  }
  await tester.ensureVisible(buscado);
  await reposar(tester);
}
