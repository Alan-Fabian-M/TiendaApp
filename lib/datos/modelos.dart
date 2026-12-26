import 'dart:typed_data';

enum Pago {
  efectivo('Efectivo'),
  qr('QR');

  const Pago(this.texto);
  final String texto;
}

enum EstadoCompra { pedida, recibida, cancelada }

class Foto {
  const Foto({
    required this.id,
    required this.productoId,
    required this.archivo,
  });
  final int id;
  final int productoId;

  /// Nombre del archivo dentro de la carpeta de fotos.
  final String archivo;
}

/// Una foto ya preparada, lista para guardarse.
class FotoNueva {
  const FotoNueva({required this.jpg, required this.vector});
  final Uint8List jpg;
  final Float32List vector;
}

class Producto {
  const Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.stockMinimo,
    required this.stock,
    this.vence,
    this.vencidas = 0,
    this.fotos = const [],
  });

  final int id;
  final String nombre;
  final int precio;
  final int stockMinimo;
  final int stock;

  /// El vencimiento más próximo entre los lotes con unidades.
  final DateTime? vence;

  /// Unidades que ya vencieron.
  final int vencidas;
  final List<Foto> fotos;

  bool get stockBajo => stock <= stockMinimo;
}

class Lote {
  const Lote({
    required this.id,
    required this.productoId,
    required this.cantidad,
    this.comprado,
    this.vence,
  });
  final int id;
  final int productoId;
  final int cantidad;
  final DateTime? comprado;
  final DateTime? vence;
}

class LineaVenta {
  const LineaVenta({
    required this.productoId,
    required this.nombre,
    required this.precio,
    required this.cantidad,
  });
  final int productoId;
  final String nombre;
  final int precio;
  final int cantidad;
  int get subtotal => precio * cantidad;
}

class Venta {
  const Venta({
    required this.id,
    required this.momento,
    required this.pago,
    required this.total,
    required this.anulada,
    required this.lineas,
  });
  final int id;
  final DateTime momento;
  final Pago pago;
  final int total;
  final bool anulada;
  final List<LineaVenta> lineas;
}

class ResultadoVenta {
  const ResultadoVenta({
    required this.id,
    required this.total,
    required this.quedaronBajos,
  });
  final int id;
  final int total;

  /// Productos que con esta venta llegaron a su stock mínimo.
  final List<Producto> quedaronBajos;
}

class Resumen {
  const Resumen({this.efectivo = 0, this.qr = 0, this.ventas = 0});
  final int efectivo;
  final int qr;
  final int ventas;
  int get total => efectivo + qr;
}

class LineaCompra {
  const LineaCompra({
    required this.productoId,
    required this.nombre,
    required this.cantidad,
    this.costo,
    this.vence,
  });
  final int productoId;
  final String nombre;
  final int cantidad;
  final int? costo;
  final DateTime? vence;
}

class Compra {
  const Compra({
    required this.id,
    required this.proveedor,
    required this.estado,
    required this.creada,
    required this.recibida,
    required this.lineas,
  });
  final int id;
  final String? proveedor;
  final EstadoCompra estado;
  final DateTime creada;
  final DateTime? recibida;
  final List<LineaCompra> lineas;

  int get unidades => lineas.fold(0, (s, l) => s + l.cantidad);

  /// Null si a alguna línea le falta el costo.
  int? get total => lineas.any((l) => l.costo == null)
      ? null
      : lineas.fold<int>(0, (s, l) => s + l.costo! * l.cantidad);
}

/// Un lote que vence pronto o ya venció.
class PorVencer {
  const PorVencer({
    required this.loteId,
    required this.productoId,
    required this.nombre,
    required this.cantidad,
    required this.vence,
  });
  final int loteId;
  final int productoId;
  final String nombre;
  final int cantidad;
  final DateTime vence;
}

class StockInsuficiente implements Exception {
  const StockInsuficiente(this.nombre, this.disponible);
  final String nombre;
  final int disponible;
}

/// El archivo elegido no es una copia que esta aplicación pueda usar.
class CopiaInvalida implements Exception {
  const CopiaInvalida(this.motivo);
  final String motivo;
}
