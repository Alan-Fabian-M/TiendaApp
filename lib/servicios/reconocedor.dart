import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;

import '../datos/modelos.dart';
import '../datos/tienda.dart';

/// Umbrales medidos con objetos vistos desde varios ángulos
/// (odd/tasks/T10-angulos.md). El mínimo es bajo a propósito: ante la duda se
/// muestran los más parecidos y la persona elige.
const parecidoMinimo = 0.45;
const parecidoSeguro = 0.75;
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
      'assets/modelo/tinyclip_vit_m32.tflite',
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

  /// Cuántos números tiene el vector de una foto.
  static const largoVector = 512;
  static const _entrada = 224;

  Future<void>? _poniendoAlDia;

  /// Vuelve a calcular los vectores que guardó otra versión del
  /// reconocimiento, a partir de sus fotos. Si ya está en marcha, espera a que
  /// termine.
  Future<void> ponerAlDia(Tienda tienda) =>
      _poniendoAlDia ??= _recalcular(tienda)
          .whenComplete(() => _poniendoAlDia = null);

  Future<void> _recalcular(Tienda tienda) async {
    final fotos = await tienda.fotosPorRecalcular(largoVector);
    // De a pocas, para no perder lo avanzado si se cierra la app.
    for (var i = 0; i < fotos.length; i += 8) {
      final grupo = fotos.sublist(i, math.min(i + 8, fotos.length));
      final vectores = await _vectoresAparte(_modelo, [
        for (final f in grupo) tienda.archivoFoto(f).path,
      ]);
      for (final (n, vector) in vectores.indexed) {
        if (vector != null) await tienda.cambiarVector(grupo[n].id, vector);
      }
    }
  }

  static Future<List<Float32List?>> _vectoresAparte(
    Uint8List modelo,
    List<String> rutas,
  ) => Isolate.run(() {
    final interprete = Interpreter.fromBuffer(
      modelo,
      options: InterpreterOptions()..threads = 2,
    );
    try {
      return [
        for (final ruta in rutas) _vectorDeArchivo(interprete, File(ruta)),
      ];
    } finally {
      interprete.close();
    }
  });

  /// Nulo si la foto falta o está dañada: las demás siguen.
  static Float32List? _vectorDeArchivo(Interpreter interprete, File archivo) {
    try {
      final foto = img.decodeImage(archivo.readAsBytesSync());
      return foto == null ? null : _vector(interprete, foto);
    } on Exception {
      return null;
    }
  }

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

  /// Suma lo que el modelo ve en la foto completa y en su parte central.
  static Float32List _vector(Interpreter interprete, img.Image cuadrada) {
    interprete.allocateTensors();
    final suma = Float32List(largoVector);
    for (final lado in [cuadrada.width, cuadrada.width * 3 ~/ 4]) {
      final v = _modeloSobre(interprete, _centro(cuadrada, lado, _entrada));
      for (var i = 0; i < largoVector; i++) {
        suma[i] += v[i];
      }
    }
    final largo = math.sqrt(suma.fold(0.0, (s, x) => s + x * x));
    return Float32List.fromList([for (final x in suma) x / largo]);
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
