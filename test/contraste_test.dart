import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_tienda/ui/tema.dart';

double _contraste(Color a, Color b) {
  final l = [a.computeLuminance(), b.computeLuminance()]..sort();
  return (l[1] + 0.05) / (l[0] + 0.05);
}

void main() {
  test('los textos cumplen contraste 4,5:1 (DESIGN.md §2)', () {
    const pares = [
      (Colores.tinta, Colores.fondo),
      (Colores.tinta, Colores.ambar),
      (Colores.tintaSuave, Colores.fondo),
      (Colores.tintaSuave, Colores.superficie),
      (Colores.superficie, Colores.petroleo),
      (Colores.superficie, Colores.peligro),
      (Colores.superficie, Colores.efectivo),
      (Colores.superficie, Colores.qr),
      (Colores.petroleo, Colores.petroleoSuave),
      (Colores.efectivo, Colores.efectivoSuave),
      (Colores.qr, Colores.qrSuave),
      (Colores.aviso, Colores.avisoSuave),
      (Colores.peligro, Colores.peligroSuave),
    ];
    for (final (texto, fondo) in pares) {
      expect(
        _contraste(texto, fondo),
        greaterThanOrEqualTo(4.5),
        reason: '$texto sobre $fondo',
      );
    }
  });
}
