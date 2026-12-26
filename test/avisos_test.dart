import 'package:flutter_test/flutter_test.dart';

import 'apoyo_ui.dart';

void main() {
  for (final letra in [1.0, 2.0]) {
    testWidgets('Inicio muestra lo que hay que revisar, letra x$letra', (
      tester,
    ) async {
      final avisos = AvisosFalsos();
      await abrirApp(
        tester,
        letra: letra,
        avisos: avisos,
        preparar: (t) async {
          await t.crearProducto(
            nombre: 'Leche',
            precio: 800,
            cantidad: 9,
            vence: DateTime(2027, 1, 12),
          );
          await t.crearProducto(nombre: 'Sal', precio: 200);
          await t.crearProducto(nombre: 'Arroz', precio: 200, cantidad: 50);
        },
      );
      await bajarHasta(tester, find.text('Sí, avísame'));
      await tester.tap(find.text('Sí, avísame'));
      await reposar(tester);
      expect(avisos.permiso, isTrue);
      expect(find.text('¿Te aviso en el celular?'), findsNothing);
      await bajarHasta(tester, find.text('Sal'));
      expect(find.text('Vence en 2 días'), findsOneWidget);
      expect(find.text('Sin stock'), findsOneWidget);
      expect(find.text('Arroz'), findsNothing);
    });
  }

  testWidgets('avisa el stock bajo al vender', (tester) async {
    final avisos = AvisosFalsos();
    await abrirApp(
      tester,
      avisos: avisos,
      preparar: (t) =>
          t.crearProducto(nombre: 'Arroz', precio: 100, cantidad: 6),
    );
    await tester.tap(find.text('Vender'));
    await reposar(tester);
    await tester.tap(find.text('Arroz'));
    await reposar(tester);
    await tester.tap(find.text('Cobrar Bs 1,00'));
    await reposar(tester);
    await tester.tap(find.text('Efectivo'));
    await reposar(tester);
    expect(avisos.bajos, ['Arroz']);
  });
}
