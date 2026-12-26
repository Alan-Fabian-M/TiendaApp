import 'package:flutter_test/flutter_test.dart';

import 'apoyo_ui.dart';

void main() {
  testWidgets('la guía sale la primera vez y se vuelve a ver desde Inicio', (
    tester,
  ) async {
    final tienda = await abrirApp(tester, letra: 2, guiaVista: false);
    expect(find.text('Agrega tus productos'), findsOneWidget);
    await tester.tap(find.text('Siguiente'));
    await reposar(tester);
    expect(find.text('Anota cada venta'), findsOneWidget);
    await tester.tap(find.text('Siguiente'));
    await reposar(tester);
    expect(find.text('Saltar'), findsNothing);
    await tester.tap(find.text('Empezar'));
    await reposar(tester);
    expect(find.text('Mi Tienda'), findsOneWidget);
    final vista = await tester.runAsync(() => tienda.ajuste('guia_vista'));
    expect(vista, isNotNull);

    await tester.tap(find.byTooltip('Más opciones'));
    await reposar(tester);
    await tester.tap(find.text('Ver la guía'));
    await reposar(tester);
    await tester.tap(find.text('Saltar'));
    await reposar(tester);
    expect(find.text('Mi Tienda'), findsOneWidget);
  });
}
