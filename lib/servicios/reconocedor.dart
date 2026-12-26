import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;

import '../datos/modelos.dart';

/// Umbrales medidos con 31 envases muy parecidos (odd/tasks/T04-buscar.md).
const parecidoMinimo = 0.50;
const parecidoSeguro = 0.60;
const margenSeguro = 0.05;

class Busqueda {
  const Busqueda(this.candidatos, {required this.segura});

  /// Ids de productos, del más al menos parecido. Vacía si nada se parece.
  final List<int> candidatos;

  /// El primero se distingue con claridad de los demás.
  final bool segura;
}

/// Convierte fotos en vectores, dentro del celular.
class Reconocedor {
  Reconocedor(this._modelo);
  final Uint8List _modelo;

  static Future<Reconocedor> cargar() async {
    final datos = await rootBundle.load(
      'assets/modelo/mobilenet_v3_small.tflite',
    );
    return Reconocedor(Uint8List.sublistView(datos));
  }

  /// Recorta el centro cuadrado, lo achica para guardarlo y saca su vector.
  Future<FotoNueva> preparar(String ruta) {
    final modelo = _modelo;
    return Isolate.run(() {
      final foto = img.decodeImage(File(ruta).readAsBytesSync());
      if (foto == null) throw const FormatException('La foto no se pudo leer.');
      final derecha = img.bakeOrientation(foto);
      final lado = math.min(derecha.width, derecha.height);
      final cuadrada = _centro(derecha, lado, math.min(lado, 640));
      final interprete = Interpreter.fromBuffer(
        modelo,
        options: InterpreterOptions()..threads = 2,
      );
      try {
        return FotoNueva(
          jpg: img.encodeJpg(cuadrada, quality: 85),
          vector: _vector(interprete, cuadrada),
        );
      } finally {
        interprete.close();
      }
    });
  }

  static const _entrada = 224;

  /// Peso del color frente a la forma en la comparación.
  static const _pesoColor = 0.3;

  static img.Image _centro(img.Image i, int lado, int salida) => img.copyResize(
    img.copyCrop(
      i,
      x: (i.width - lado) ~/ 2,
      y: (i.height - lado) ~/ 2,
      width: lado,
      height: lado,
    ),
    width: salida,
    height: salida,
    interpolation: img.Interpolation.average,
  );

  /// Une la foto completa, su parte central ampliada y sus colores.
  static Float32List _vector(Interpreter interprete, img.Image cuadrada) {
    interprete.allocateTensors();
    final completa = _centro(cuadrada, cuadrada.width, _entrada);
    final cerca = _centro(cuadrada, cuadrada.width * 3 ~/ 4, _entrada);
    final peso = math.sqrt((1 - _pesoColor) / 2);
    return Float32List.fromList([
      ..._normalizar(_modeloSobre(interprete, completa), peso),
      ..._normalizar(_modeloSobre(interprete, cerca), peso),
      ..._normalizar(_colores(cerca), math.sqrt(_pesoColor)),
    ]);
  }

  static List<double> _modeloSobre(Interpreter interprete, img.Image i) {
    final pixeles = Float32List(_entrada * _entrada * 3);
    var n = 0;
    for (final p in i) {
      pixeles[n++] = p.r / 255;
      pixeles[n++] = p.g / 255;
      pixeles[n++] = p.b / 255;
    }
    interprete.getInputTensor(0).data = Uint8List.sublistView(pixeles);
    interprete.invoke();
    final salida = Uint8List.fromList(interprete.getOutputTensor(0).data);
    return salida.buffer.asFloat32List();
  }

  /// Cuánto hay de cada color, en 4 niveles por canal.
  static List<double> _colores(img.Image i) {
    final cuenta = List.filled(64, 0.0);
    for (final p in i) {
      cuenta[(p.r.toInt() >> 6) * 16 +
          (p.g.toInt() >> 6) * 4 +
          (p.b.toInt() >> 6)]++;
    }
    return [for (final c in cuenta) math.sqrt(c)];
  }

  static Iterable<double> _normalizar(List<double> v, double peso) {
    final largo = math.sqrt(v.fold(0.0, (s, x) => s + x * x));
    return v.map((x) => largo == 0 ? 0 : x / largo * peso);
  }

  /// Compara con todas las fotos guardadas. De cada producto vale su mejor foto.
  static Busqueda buscar(
    Float32List foto,
    List<(int productoId, Float32List vector)> guardadas,
  ) {
    final mejores = <int, double>{};
    for (final (id, vector) in guardadas) {
      if (vector.length != foto.length) continue;
      var parecido = 0.0;
      for (var i = 0; i < foto.length; i++) {
        parecido += foto[i] * vector[i];
      }
      if (parecido > (mejores[id] ?? -1)) mejores[id] = parecido;
    }
    final orden = mejores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (orden.isEmpty || orden.first.value < parecidoMinimo) {
      return const Busqueda([], segura: false);
    }
    final segundo = orden.length > 1 ? orden[1].value : 0.0;
    return Busqueda(
      [
        for (final e in orden.take(3))
          if (e.value >= parecidoMinimo) e.key,
      ],
      segura:
          orden.first.value >= parecidoSeguro &&
          orden.first.value - segundo >= margenSeguro,
    );
  }
}
