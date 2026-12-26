import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_tienda/datos/tienda.dart';
import 'package:mi_tienda/main.dart';
import 'package:mi_tienda/servicios/reconocedor.dart';

import 'datos/apoyo.dart';

/// Abre la app con una tienda de prueba, en un celular pequeño (360 x 740).
Future<Tienda> abrirApp(
  WidgetTester tester, {
  double letra = 1,
  Future<void> Function(Tienda)? preparar,
}) async {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = letra;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final tienda = (await tester.runAsync(() async {
    final t = await tiendaDePrueba();
    await preparar?.call(t);
    return t;
  }))!;
  await tester.pumpWidget(
    MiTienda(tienda: tienda, reconocedor: Reconocedor(Uint8List(0))),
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

/// Baja por la lista visible hasta encontrar [buscado].
Future<void> bajarHasta(WidgetTester tester, Finder buscado) async {
  for (var i = 0; i < 20 && buscado.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView).last, const Offset(0, -200));
    await reposar(tester);
  }
  await tester.ensureVisible(buscado);
  await reposar(tester);
}
