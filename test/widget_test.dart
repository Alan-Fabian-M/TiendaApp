import 'package:flutter_test/flutter_test.dart';

import 'apoyo_ui.dart';

void main() {
  for (final letra in [1.0, 2.0]) {
    testWidgets('las cuatro pestañas abren con letra x$letra', (tester) async {
      await abrirApp(tester, letra: letra);
      expect(find.text('Mi Tienda'), findsOneWidget);
      for (final (pestana, texto) in [
        ('Productos', 'Todavía no tienes productos'),
        ('Compras', 'Todavía no hay compras'),
        ('Ventas', 'Todavía no hay ventas'),
      ]) {
        await tester.tap(find.text(pestana).last);
        await reposar(tester);
        if (pestana == 'Ventas') await bajarHasta(tester, find.text(texto));
        expect(find.text(texto), findsOneWidget);
      }
    });
  }
}
