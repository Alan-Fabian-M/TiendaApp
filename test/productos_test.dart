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
        final c = campoDe(campo);
        await tester.ensureVisible(c);
        await tester.enterText(c, valor);
      }

      await llenar('Nombre', 'Arroz');
      await llenar('Precio de venta', '12,50');
      await llenar('¿Cuántos tienes ahora?', '3');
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
      await bajarHasta(tester, find.text('9 unidades'));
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

  testWidgets('la fecha se elige por día, mes y año', (tester) async {
    final tienda = await abrirApp(
      tester,
      letra: 2,
      preparar: (t) => t.crearProducto(
        nombre: 'Leche',
        precio: 800,
        cantidad: 9,
        vence: DateTime(2027, 1, 31),
      ),
    );
    Future<void> tocar(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pump();
      await tester.tap(f);
      await reposar(tester);
    }

    await tocar(find.text('Productos').last);
    await tocar(find.text('Leche'));
    await bajarHasta(tester, find.text('Corregir'));
    await tocar(find.text('Corregir'));
    await tocar(find.text('31 ene 2027'));
    await tocar(find.text('Enero (1)').last);
    await tocar(find.text('Febrero (2)').last);
    // Febrero no tiene 31.
    expect(find.text('28'), findsOneWidget);
    await tocar(find.text('Usar esta fecha'));
    await tocar(find.text('Guardar'));
    final lotes = (await tester.runAsync(() => tienda.lotes(1)))!;
    expect(lotes.single.vence, DateTime(2027, 2, 28));
  });

  testWidgets('salir con algo escrito pregunta antes', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.text('Productos').last);
    await reposar(tester);
    await tester.tap(find.text('Agregar producto'));
    await reposar(tester);
    await tester.enterText(campoDe('Nombre'), 'X');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await reposar(tester);
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);
    await tester.tap(find.text('Seguir aquí'));
    await reposar(tester);
    expect(find.text('Nuevo producto'), findsOneWidget);
  });
}
