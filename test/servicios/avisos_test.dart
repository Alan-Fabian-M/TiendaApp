import 'package:flutter_test/flutter_test.dart';
import 'package:mi_tienda/datos/modelos.dart';
import 'package:mi_tienda/servicios/avisos.dart';

PorVencer lote(String nombre, DateTime vence) => PorVencer(
  loteId: 0,
  productoId: 0,
  nombre: nombre,
  cantidad: 1,
  vence: vence,
);

void main() {
  test('avisa 7 días antes y el mismo día, a las 9', () {
    final plan = planear([
      lote('Leche', DateTime(2027, 1, 20)),
    ], DateTime(2027, 1, 10, 12));
    expect(
      [for (final a in plan) a.cuando],
      [DateTime(2027, 1, 13, 9), DateTime(2027, 1, 20, 9)],
    );
    expect(plan.first.texto, 'Vence en 7 días: Leche.');
    expect(plan.last.texto, 'Vence hoy: Leche.');
  });

  test('junta en un aviso lo del mismo día y no repite nombres', () {
    final plan = planear([
      lote('Leche', DateTime(2027, 1, 20)),
      lote('Leche', DateTime(2027, 1, 20)),
      lote('Pan', DateTime(2027, 1, 13)),
    ], DateTime(2027, 1, 10, 12));
    expect(plan.first.texto, 'Vence hoy: Pan. Vence en 7 días: Leche.');
    expect(plan.length, 2);
  });

  test('no avisa momentos que ya pasaron', () {
    final ahora = DateTime(2027, 1, 10, 9);
    expect(planear([lote('Pan', DateTime(2027, 1, 10))], ahora), isEmpty);
    expect(planear([lote('Pan', DateTime(2027, 1, 2))], ahora), isEmpty);
  });
}
