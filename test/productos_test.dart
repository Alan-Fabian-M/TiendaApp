import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'apoyo_ui.dart';

void main() {
  for (final letra in [1.0, 2.0]) {
    testWidgets('crea un producto con nombre y precio, letra x$letra', (
      tester,
    ) async {
      final tienda = await abrirApp(tester, letra: letra);
      await tester.tap(find.text('Productos').last);
      await reposar(tester);
      await tester.ensureVisible(find.text('Agregar producto'));
      await tester.tap(find.text('Agregar producto'));
      await reposar(tester);

      await tester.tap(find.text('Guardar producto'));
      await reposar(tester);
      expect(find.text('Escribe el nombre'), findsOneWidget);
      expect(find.text('Escribe un precio mayor que 0'), findsOneWidget);

      Future<void> llenar(String campo, String valor) async {
        final c = find.widgetWithText(TextFormField, campo);
        await tester.ensureVisible(c);
        await tester.enterText(c, valor);
      }

      await llenar('Nombre', 'Arroz');
      await llenar('Precio de venta', '12,50');
      await llenar('Cantidad que tienes ahora', '3');
      await tester.tap(find.text('Guardar producto'));
      await reposar(tester);

      final p = (await tester.runAsync(tienda.productos))!.single;
      expect((p.nombre, p.precio, p.stock), ('Arroz', 1250, 3));
      expect(find.text('Bs 12,50'), findsOneWidget);
      expect(find.text('Quedan 3'), findsOneWidget);
    });

    testWidgets('corrige la cantidad desde el detalle, letra x$letra', (
      tester,
    ) async {
      final tienda = await abrirApp(
        tester,
        letra: letra,
        preparar: (t) => t.crearProducto(
          nombre: 'Leche',
          precio: 800,
          cantidad: 9,
          vence: DateTime(2027, 1, 12),
        ),
      );
      await tester.tap(find.text('Productos').last);
      await reposar(tester);
      expect(find.text('Vence en 2 días'), findsOneWidget);
      await tester.tap(find.text('Leche'));
      await reposar(tester);
      await tester.scrollUntilVisible(find.text('9 unidades'), 200);
      await reposar(tester);
      await tester.tap(find.text('9 unidades'));
      await reposar(tester);
      await tester.enterText(find.byType(TextFormField), '7');
      await tester.ensureVisible(find.text('Guardar'));
      await tester.tap(find.text('Guardar'));
      await reposar(tester);
      final p = (await tester.runAsync(tienda.productos))!.single;
      expect(p.stock, 7);
    });
  }

  testWidgets('salir con algo escrito pregunta antes', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.text('Productos').last);
    await reposar(tester);
    await tester.tap(find.text('Agregar producto'));
    await reposar(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Nombre'), 'X');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await reposar(tester);
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);
    await tester.tap(find.text('Seguir aquí'));
    await reposar(tester);
    expect(find.text('Nuevo producto'), findsOneWidget);
  });
}
