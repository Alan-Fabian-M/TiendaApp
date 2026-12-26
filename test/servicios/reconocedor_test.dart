import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mi_tienda/servicios/reconocedor.dart';

Float32List v(double x, double y, double z) => Float32List.fromList([x, y, z]);

void main() {
  test('gana la mejor foto de cada producto y muestra hasta 3', () {
    final b = Reconocedor.buscar(v(1, 0, 0), [
      (1, v(0.2, 0, 0)),
      (1, v(0.9, 0, 0)),
      (2, v(0.7, 0, 0)),
      (3, v(0.6, 0, 0)),
      (4, v(0.55, 0, 0)),
    ]);
    expect(b.candidatos, [1, 2, 3]);
    expect(b.segura, isTrue);
  });

  test('si dos se parecen casi igual, no está segura', () {
    final b = Reconocedor.buscar(v(1, 0, 0), [
      (1, v(0.80, 0, 0)),
      (2, v(0.78, 0, 0)),
    ]);
    expect(b.candidatos, [1, 2]);
    expect(b.segura, isFalse);
  });

  test('si nada se parece, no propone ninguno', () {
    expect(
      Reconocedor.buscar(v(1, 0, 0), [(1, v(0.3, 0, 0))]).candidatos,
      isEmpty,
    );
    expect(Reconocedor.buscar(v(1, 0, 0), []).candidatos, isEmpty);
  });

  test('distingue dos envases dibujados con el modelo real', () async {
    final dir = await Directory.systemTemp.createTemp('fotos');
    addTearDown(() => dir.delete(recursive: true));
    Future<String> envase(String n, img.Color color, int radio) async {
      final i = img.Image(width: 600, height: 800);
      img.fill(i, color: img.ColorRgb8(230, 230, 225));
      img.fillRect(i, x1: 180, y1: 160, x2: 420, y2: 640, color: color);
      img.fillCircle(
        i,
        x: 300,
        y: 380,
        radius: radio,
        color: img.ColorRgb8(255, 255, 255),
      );
      final f = File('${dir.path}/$n.jpg');
      await f.writeAsBytes(img.encodeJpg(i));
      return f.path;
    }

    final r = Reconocedor(
      await File('assets/modelo/mobilenet_v3_small.tflite').readAsBytes(),
    );
    final rojo = img.ColorRgb8(200, 30, 30), azul = img.ColorRgb8(30, 60, 190);
    final a = await r.preparar(await envase('a', rojo, 60));
    final b = await r.preparar(await envase('b', azul, 60));
    final otra = await r.preparar(await envase('c', rojo, 70));
    expect(a.vector.length, 2112);
    final largo = a.vector.fold<double>(0, (s, x) => s + x * x);
    expect(largo, closeTo(1, 0.001));
    final guardada = img.decodeJpg(a.jpg)!;
    expect((guardada.width, guardada.height), (600, 600));
    expect(
      Reconocedor.buscar(otra.vector, [
        (1, a.vector),
        (2, b.vector),
      ]).candidatos.first,
      1,
    );
  });
}
