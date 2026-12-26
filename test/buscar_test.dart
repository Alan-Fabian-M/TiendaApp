import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mi_tienda/datos/modelos.dart';

import 'apoyo_ui.dart';

void main() {
  testWidgets('sin fotos guardadas explica cómo agregarlas', (tester) async {
    await abrirApp(
      tester,
      letra: 2,
      preparar: (t) => t.crearProducto(nombre: 'Sal', precio: 100),
    );
    await tester.ensureVisible(find.text('Buscar con foto'));
    await tester.tap(find.text('Buscar con foto'));
    await reposar(tester);
    expect(find.text('Primero agrega fotos a tus productos'), findsOneWidget);
  });

  testWidgets('sin cámara se busca por nombre y se ve precio y stock', (
    tester,
  ) async {
    await abrirApp(
      tester,
      preparar: (t) => t.crearProducto(
        nombre: 'Aceite',
        precio: 1990,
        cantidad: 6,
        fotos: [
          FotoNueva(jpg: Uint8List(1), vector: Float32List.fromList([1])),
        ],
      ),
    );
    await tester.tap(find.text('Buscar con foto'));
    await reposar(tester);
    expect(find.text('No se pudo abrir la cámara'), findsOneWidget);
    await tester.tap(find.text('Buscar por nombre'));
    await reposar(tester);
    await tester.tap(find.text('Aceite'));
    await reposar(tester);
    await reposar(tester);
    expect(find.text('Bs 19,90'), findsOneWidget);
    expect(find.text('Quedan 6'), findsOneWidget);
    expect(find.text('Buscar con foto'), findsOneWidget);
  });
}
