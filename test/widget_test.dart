import 'package:flutter_test/flutter_test.dart';
import 'package:mi_tienda/main.dart';

void main() {
  testWidgets('la app abre', (tester) async {
    await tester.pumpWidget(const MiTienda());
    expect(find.text('Mi Tienda'), findsOneWidget);
  });
}
