import 'package:flutter_test/flutter_test.dart';
import 'package:mi_tienda/datos/modelos.dart';
import 'package:mi_tienda/datos/tienda.dart';

import 'apoyo_ui.dart';

Future<void> dosProductos(Tienda t) async {
  await t.crearProducto(nombre: 'Arroz', precio: 1250, cantidad: 6);
  await t.crearProducto(nombre: 'Yogur', precio: 500);
}

void main() {
  for (final letra in [1.0, 2.0]) {
    testWidgets('vende por QR de principio a fin, letra x$letra', (
      tester,
    ) async {
      final tienda = await abrirApp(
        tester,
        letra: letra,
        preparar: dosProductos,
      );
      Future<void> tocar(Finder f) async {
        await tester.ensureVisible(f);
        await reposar(tester);
        await tester.tap(f);
        await reposar(tester);
      }

      await tocar(find.text('Vender'));
      await bajarHasta(tester, find.text('Arroz'));
      await tocar(find.text('Arroz'));
      await tocar(find.byTooltip('Agregar uno Arroz'));
      await tocar(find.text('Cobrar Bs 25,00'));
      await tocar(find.text('QR'));
      await tocar(find.text('Todavía no'));
      expect((await tester.runAsync(tienda.ventas))!, isEmpty);
      await tocar(find.text('QR'));
      await tocar(find.text('Sí, ya llegó'));
      expect(find.text('Venta guardada'), findsOneWidget);
      expect(find.text('Quedan 4 de Arroz. Compra más pronto'), findsOneWidget);
      await tocar(find.text('Volver al inicio'));

      final r = (await tester.runAsync(tienda.resumen))!;
      expect((r.qr, r.efectivo), (2500, 0));
      await bajarHasta(tester, find.text('Hoy vendiste'));
    });

    testWidgets('anula una venta y vuelve el stock, letra x$letra', (
      tester,
    ) async {
      final tienda = await abrirApp(
        tester,
        letra: letra,
        preparar: (t) async {
          await dosProductos(t);
          await t.vender({1: 2}, Pago.efectivo);
        },
      );
      await tester.tap(find.text('Ventas').last);
      await reposar(tester);
      await bajarHasta(tester, find.textContaining('2 Arroz'));
      await tester.tap(find.textContaining('2 Arroz'));
      await reposar(tester);
      await tester.ensureVisible(find.text('Anular venta'));
      await tester.tap(find.text('Anular venta'));
      await reposar(tester);
      await tester.ensureVisible(find.text('Anular venta').last);
      await tester.pump();
      await tester.tap(find.text('Anular venta').last);
      await reposar(tester);
      expect((await tester.runAsync(() => tienda.producto(1)))!.stock, 6);
      expect(find.text('Anulada'), findsOneWidget);
    });
  }

  testWidgets('se corrige la cantidad al cobrar y se anula al instante', (
    tester,
  ) async {
    final tienda = await abrirApp(tester, preparar: dosProductos);
    Future<void> tocar(Finder f) async {
      await tester.ensureVisible(f);
      await tester.tap(f);
      await reposar(tester);
    }

    await tocar(find.text('Vender'));
    await tocar(find.text('Arroz'));
    await tocar(find.text('Cobrar Bs 12,50'));
    await tocar(find.byTooltip('Agregar uno Arroz').last);
    expect(find.text('Bs 25,00'), findsWidgets);
    await tocar(find.text('Efectivo'));
    expect((await tester.runAsync(() => tienda.producto(1)))!.stock, 4);
    await tocar(find.text('Me equivoqué, anular esta venta'));
    await tocar(find.text('Anular venta'));
    expect((await tester.runAsync(() => tienda.producto(1)))!.stock, 6);
    expect(find.text('Mi Tienda'), findsOneWidget);
  });

  testWidgets('quitar lo último al cobrar vuelve a la lista', (tester) async {
    await abrirApp(tester, preparar: dosProductos);
    for (final f in [
      find.text('Vender'),
      find.text('Arroz'),
      find.text('Cobrar Bs 12,50'),
    ]) {
      await tester.tap(f);
      await reposar(tester);
    }
    final quitar = find.byTooltip('Quitar Arroz').last;
    await tester.ensureVisible(quitar);
    await tester.tap(quitar);
    await reposar(tester);
    expect(find.text('Toca cada producto que te compran.'), findsOneWidget);
    expect(find.textContaining('Cobrar'), findsNothing);
  });

  testWidgets('no deja agregar lo que no queda', (tester) async {
    await abrirApp(tester, preparar: dosProductos);
    await tester.tap(find.text('Vender'));
    await reposar(tester);
    await tester.tap(find.text('Yogur'));
    await tester.pump();
    expect(find.textContaining('No queda Yogur'), findsOneWidget);
    expect(find.textContaining('Cobrar'), findsNothing);
  });

  testWidgets('avisa antes de vender algo vencido', (tester) async {
    await abrirApp(
      tester,
      preparar: (t) => t.crearProducto(
        nombre: 'Leche',
        precio: 800,
        cantidad: 2,
        vence: DateTime(2027, 1, 9),
      ),
    );
    await tester.tap(find.text('Vender'));
    await reposar(tester);
    await tester.tap(find.text('Leche'));
    await reposar(tester);
    expect(find.text('Leche está vencido'), findsOneWidget);
    await tester.tap(find.text('No, volver'));
    await reposar(tester);
    expect(find.textContaining('Cobrar'), findsNothing);
  });
}
