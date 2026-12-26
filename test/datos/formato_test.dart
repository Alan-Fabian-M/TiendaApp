import 'package:flutter_test/flutter_test.dart';
import 'package:mi_tienda/datos/formato.dart';

void main() {
  test('muestra el dinero en bolivianos', () {
    expect(dinero(0), 'Bs 0,00');
    expect(dinero(5), 'Bs 0,05');
    expect(dinero(123450), 'Bs 1.234,50');
    expect(dinero(123456789), 'Bs 1.234.567,89');
  });

  test('lee el dinero como lo escribe la gente', () {
    expect(leerDinero('12'), 1200);
    expect(leerDinero('12,5'), 1250);
    expect(leerDinero('12.50'), 1250);
    expect(leerDinero('0,29'), 29);
    expect(leerDinero('1.234,50'), 123450);
    expect(leerDinero('1.234'), 123400);
    for (final malo in ['', 'abc', '1,234', '-5', '1,2,3', '99999999']) {
      expect(leerDinero(malo), isNull, reason: malo);
    }
  });

  test('lo que se pone en el campo se vuelve a leer igual', () {
    for (final c in [5, 100, 1250, 123456]) {
      expect(leerDinero(dineroParaCampo(c)), c);
    }
  });

  test('las fechas cercanas se dicen con palabras', () {
    final hoy = DateTime(2026, 12, 31);
    expect(fecha(DateTime(2026, 12, 31), hoy: hoy), 'Hoy');
    expect(fecha(DateTime(2027, 1, 1), hoy: hoy), 'Mañana');
    expect(fecha(DateTime(2027, 1, 5), hoy: hoy), '5 ene 2027');
  });

  test('busca sin tildes ni mayúsculas', () {
    expect(normalizar(' Azúcar ÑANDÚ '), 'azucar nandu');
  });
}
