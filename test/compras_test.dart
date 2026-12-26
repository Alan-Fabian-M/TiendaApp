import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'apoyo_ui.dart';

void main() {
  for (final letra in [1.0, 2.0]) {
    testWidgets('pide, espera y recibe una compra, letra x$letra', (
      tester,
    ) async {
      final tienda = await abrirApp(
        tester,
        letra: letra,
        preparar: (t) => t.crearProducto(nombre: 'Fideo', precio: 600),
      );
      Future<int> stock() async =>
          (await tester.runAsync(() => tienda.producto(1)))!.stock;
      Future<void> tocar(String texto) async {
        // El campo enfocado termina de acomodarse antes de buscar el botón.
        await reposar(tester);
        final f = find.text(texto);
        if (f.evaluate().isEmpty) await bajarHasta(tester, f);
        await tester.ensureVisible(f.last);
        await tester.pump();
        await tester.tap(f.last);
        await reposar(tester);
      }

      await tocar('Compras');
      await tocar('Nueva compra');
      await tocar('Agregar producto');
      await tocar('Fideo');
      await tester.enterText(find.byType(TextFormField).first, '12');
      await tester.enterText(find.byType(TextFormField).last, '4,20');
      await tocar('Listo');
      await tocar('Todavía no llega');
      expect(await stock(), 0);
      expect(find.text('Por llegar'), findsWidgets);
      expect(find.text('Costo: Bs 50,40'), findsOneWidget);

      await tocar('Llegó el pedido');
      await tocar('Fideo');
      await tester.enterText(find.byType(TextFormField).first, '10');
      await tocar('Listo');
      await tocar('Sumar a lo que tengo');
      expect(await stock(), 10);
      expect(find.text('Recibida'), findsOneWidget);
    });
  }
}
