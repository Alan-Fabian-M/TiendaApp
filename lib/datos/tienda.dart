import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'base.dart';
import 'formato.dart';
import 'modelos.dart';

/// Días de anticipación con que se avisa un vencimiento.
const diasDeAviso = 7;

/// Fotos por producto, entre las que toma la persona y las que se aprenden.
const maximoDeFotos = 10;

/// Todo lo que la tienda guarda. Avisa a la interfaz cuando algo cambia.
class Tienda extends ChangeNotifier {
  Tienda._(this._fabrica, this.carpeta, this._db, this.ahora);

  final DatabaseFactory _fabrica;

  /// Carpeta privada con `tienda.db` y `fotos/`.
  final Directory carpeta;
  Database _db;
  final DateTime Function() ahora;

  String get rutaBase => p.join(carpeta.path, 'tienda.db');
  Directory get carpetaFotos => Directory(p.join(carpeta.path, 'fotos'));
  File archivoFoto(Foto f) => File(p.join(carpetaFotos.path, f.archivo));
  DateTime get hoy => soloDia(ahora());

  static Future<Tienda> abrir(
    DatabaseFactory fabrica,
    Directory carpeta, {
    DateTime Function() ahora = DateTime.now,
  }) async {
    await _terminarReemplazo(carpeta);
    await Directory(p.join(carpeta.path, 'fotos')).create(recursive: true);
    final db = await abrirBase(fabrica, p.join(carpeta.path, 'tienda.db'));
    return Tienda._(fabrica, carpeta, db, ahora);
  }

  Future<void> cerrar() => _db.close();

  /// Cierra la base mientras se copian o reemplazan sus archivos.
  Future<T> conBaseCerrada<T>(Future<T> Function() accion) async {
    await _db.close();
    try {
      return await accion();
    } finally {
      _db = await abrirBase(_fabrica, rutaBase);
      notifyListeners();
    }
  }

  static Directory _anterior(Directory carpeta) =>
      Directory('${carpeta.path}.anterior');

  /// Si el celular se apagó durante un reemplazo, deja un solo juego de datos.
  static Future<void> _terminarReemplazo(Directory carpeta) async {
    final anterior = _anterior(carpeta);
    if (!await anterior.exists()) return;
    if (await File(p.join(carpeta.path, 'tienda.db')).exists()) {
      await anterior.delete(recursive: true);
    } else {
      if (await carpeta.exists()) await carpeta.delete(recursive: true);
      await anterior.rename(carpeta.path);
    }
  }

  /// Cambia todos los datos por los de [nueva]. Lanza [CopiaInvalida] sin
  /// tocar nada si no son datos de esta aplicación.
  Future<void> reemplazarPor(Directory nueva) async {
    await _comprobar(p.join(nueva.path, 'tienda.db'));
    final anterior = _anterior(carpeta);
    await conBaseCerrada(() async {
      await carpeta.rename(anterior.path);
      try {
        await nueva.rename(carpeta.path);
        final db = await abrirBase(_fabrica, rutaBase);
        await db.close();
      } catch (_) {
        if (await carpeta.exists()) await carpeta.delete(recursive: true);
        await anterior.rename(carpeta.path);
        rethrow;
      }
      await anterior.delete(recursive: true);
    });
  }

  Future<void> _comprobar(String ruta) async {
    Database? db;
    try {
      db = await _fabrica.openDatabase(
        ruta,
        options: OpenDatabaseOptions(readOnly: true, singleInstance: false),
      );
      final version = await db.getVersion();
      if (version > versionBase) {
        throw const CopiaInvalida('es de una versión más nueva');
      }
      final estado = await db.rawQuery('PRAGMA integrity_check');
      final tablas = await db.rawQuery(
        """SELECT name FROM sqlite_master WHERE type = 'table' AND name IN
           ('productos', 'fotos', 'lotes', 'ventas', 'compras')""",
      );
      if (version < 1 ||
          estado.first.values.first != 'ok' ||
          tablas.length != 5) {
        throw const CopiaInvalida('los datos están dañados');
      }
    } on DatabaseException {
      throw const CopiaInvalida('los datos están dañados');
    } finally {
      await db?.close();
    }
  }

  // ---------------------------------------------------------------- Productos

  Future<List<Producto>> productos({String buscar = ''}) async {
    final lista = await _leerProductos(_db, 'p.archivado = 0', const []);
    final palabras = normalizar(buscar).split(' ').where((w) => w.isNotEmpty);
    return lista
        .where((x) => palabras.every(normalizar(x.nombre).contains))
        .toList()
      ..sort((a, b) => normalizar(a.nombre).compareTo(normalizar(b.nombre)));
  }

  Future<Producto?> producto(int id) async => (await _leerProductos(
    _db,
    'p.archivado = 0 AND p.id = ?',
    [id],
  )).firstOrNull;

  Future<List<Producto>> _leerProductos(
    DatabaseExecutor db,
    String donde,
    List<Object?> args,
  ) async {
    final filas = await db.rawQuery(
      '''SELECT p.id, p.nombre, p.precio, p.stock_minimo,
           COALESCE(SUM(l.cantidad), 0) AS stock,
           MIN(CASE WHEN l.cantidad > 0 THEN l.vence END) AS vence,
           COALESCE(SUM(CASE WHEN l.vence < ? THEN l.cantidad END), 0) AS vencidas
         FROM productos p LEFT JOIN lotes l ON l.producto_id = p.id
         WHERE $donde GROUP BY p.id''',
      [diaATexto(hoy), ...args],
    );
    final fotos = <int, List<Foto>>{};
    for (final f in await db.query(
      'fotos',
      columns: ['id', 'producto_id', 'archivo'],
      orderBy: 'id',
    )) {
      final foto = Foto(
        id: f['id'] as int,
        productoId: f['producto_id'] as int,
        archivo: f['archivo'] as String,
      );
      (fotos[foto.productoId] ??= []).add(foto);
    }
    return [
      for (final f in filas)
        Producto(
          id: f['id'] as int,
          nombre: f['nombre'] as String,
          precio: f['precio'] as int,
          stockMinimo: f['stock_minimo'] as int,
          stock: f['stock'] as int,
          vence: textoADia(f['vence']),
          vencidas: f['vencidas'] as int,
          fotos: fotos[f['id']] ?? const [],
        ),
    ];
  }

  Future<int> crearProducto({
    required String nombre,
    required int precio,
    int stockMinimo = 5,
    int cantidad = 0,
    DateTime? comprado,
    DateTime? vence,
    List<FotoNueva> fotos = const [],
  }) async {
    final archivos = await _escribirFotos(fotos);
    try {
      final id = await _db.transaction((t) async {
        final id = await t.insert('productos', {
          'nombre': nombre.trim(),
          'precio': precio,
          'stock_minimo': stockMinimo,
        });
        await _insertarFotos(t, id, fotos, archivos);
        if (cantidad > 0) {
          await t.insert('lotes', {
            'producto_id': id,
            'cantidad': cantidad,
            'comprado': comprado == null ? null : diaATexto(comprado),
            'vence': vence == null ? null : diaATexto(vence),
          });
        }
        return id;
      });
      notifyListeners();
      return id;
    } catch (_) {
      await _borrarArchivos(archivos);
      rethrow;
    }
  }

  Future<void> actualizarProducto(
    int id, {
    required String nombre,
    required int precio,
    required int stockMinimo,
    List<FotoNueva> agregar = const [],
    List<Foto> quitar = const [],
  }) async {
    final archivos = await _escribirFotos(agregar);
    try {
      await _db.transaction((t) async {
        await t.update(
          'productos',
          {
            'nombre': nombre.trim(),
            'precio': precio,
            'stock_minimo': stockMinimo,
          },
          where: 'id = ?',
          whereArgs: [id],
        );
        for (final f in quitar) {
          await t.delete('fotos', where: 'id = ?', whereArgs: [f.id]);
        }
        await _insertarFotos(t, id, agregar, archivos);
      });
    } catch (_) {
      await _borrarArchivos(archivos);
      rethrow;
    }
    await _borrarArchivos([for (final f in quitar) f.archivo]);
    notifyListeners();
  }

  /// Lo saca de las listas. Sus ventas y compras se conservan.
  Future<void> archivarProducto(int id) async {
    await _db.update(
      'productos',
      {'archivado': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
    notifyListeners();
  }

  Future<List<String>> _escribirFotos(List<FotoNueva> fotos) async {
    final base = DateTime.now().microsecondsSinceEpoch;
    final nombres = <String>[];
    for (final (i, f) in fotos.indexed) {
      final nombre = '${base}_$i.jpg';
      await File(p.join(carpetaFotos.path, nombre)).writeAsBytes(f.jpg);
      nombres.add(nombre);
    }
    return nombres;
  }

  Future<void> _insertarFotos(
    Transaction t,
    int productoId,
    List<FotoNueva> fotos,
    List<String> archivos,
  ) async {
    for (final (i, f) in fotos.indexed) {
      await t.insert('fotos', {
        'producto_id': productoId,
        'archivo': archivos[i],
        'vector': Uint8List.fromList(Uint8List.sublistView(f.vector)),
      });
    }
  }

  Future<void> _borrarArchivos(List<String> nombres) async {
    for (final n in nombres) {
      final archivo = File(p.join(carpetaFotos.path, n));
      if (await archivo.exists()) await archivo.delete();
    }
  }

  /// Suma una foto que la persona confirmó al buscar, para reconocer mejor el
  /// producto la próxima vez. Con [maximoDeFotos] ya no agrega más.
  Future<void> aprenderFoto(int productoId, FotoNueva foto) async {
    final cuantas = Sqflite.firstIntValue(
      await _db.rawQuery('SELECT COUNT(*) FROM fotos WHERE producto_id = ?', [
        productoId,
      ]),
    )!;
    if (cuantas >= maximoDeFotos) return;
    final archivos = await _escribirFotos([foto]);
    try {
      await _db.transaction(
        (t) => _insertarFotos(t, productoId, [foto], archivos),
      );
    } catch (_) {
      await _borrarArchivos(archivos);
      rethrow;
    }
    notifyListeners();
  }

  /// Fotos cuyo vector no tiene [largo] números: las guardó otra versión del
  /// reconocimiento y hay que calcularlas de nuevo.
  Future<List<Foto>> fotosPorRecalcular(int largo) async => [
    for (final f in await _db.query(
      'fotos',
      columns: ['id', 'producto_id', 'archivo'],
      where: 'length(vector) != ?',
      whereArgs: [largo * Float32List.bytesPerElement],
    ))
      Foto(
        id: f['id'] as int,
        productoId: f['producto_id'] as int,
        archivo: f['archivo'] as String,
      ),
  ];

  Future<void> cambiarVector(int fotoId, Float32List vector) => _db.update(
    'fotos',
    {'vector': Uint8List.fromList(Uint8List.sublistView(vector))},
    where: 'id = ?',
    whereArgs: [fotoId],
  );

  /// Los vectores de todas las fotos de productos vigentes.
  Future<List<(int productoId, Float32List vector)>> vectores() async {
    final filas = await _db.rawQuery(
      '''SELECT f.producto_id, f.vector FROM fotos f
         JOIN productos p ON p.id = f.producto_id WHERE p.archivado = 0''',
    );
    return [
      for (final f in filas)
        (
          f['producto_id'] as int,
          // Se copia: los bytes que entrega SQLite pueden no estar alineados.
          Uint8List.fromList(f['vector'] as Uint8List).buffer.asFloat32List(),
        ),
    ];
  }

  // -------------------------------------------------------------------- Lotes

  Future<List<Lote>> lotes(int productoId) async {
    final filas = await _db.query(
      'lotes',
      where: 'producto_id = ? AND cantidad > 0',
      whereArgs: [productoId],
      orderBy: 'vence IS NULL, vence, id',
    );
    return [
      for (final f in filas)
        Lote(
          id: f['id'] as int,
          productoId: productoId,
          cantidad: f['cantidad'] as int,
          comprado: textoADia(f['comprado']),
          vence: textoADia(f['vence']),
        ),
    ];
  }

  /// Corrige un lote a mano, o agrega uno si [id] es null.
  Future<void> guardarLote(
    int productoId, {
    int? id,
    required int cantidad,
    DateTime? comprado,
    DateTime? vence,
  }) async {
    final datos = {
      'producto_id': productoId,
      'cantidad': cantidad,
      'comprado': comprado == null ? null : diaATexto(comprado),
      'vence': vence == null ? null : diaATexto(vence),
    };
    if (id == null) {
      await _db.insert('lotes', datos);
    } else {
      await _db.update('lotes', datos, where: 'id = ?', whereArgs: [id]);
    }
    notifyListeners();
  }

  // ------------------------------------------------------------------- Ventas

  /// Guarda la venta y descuenta el stock en una sola transacción.
  /// Lanza [StockInsuficiente] sin guardar nada si no alcanza.
  Future<ResultadoVenta> vender(Map<int, int> cantidades, Pago pago) async {
    if (cantidades.isEmpty || cantidades.values.any((c) => c <= 0)) {
      throw ArgumentError('La venta necesita productos con cantidad.');
    }
    final resultado = await _db.transaction((t) async {
      final ids = cantidades.keys.toList();
      final marcas = List.filled(ids.length, '?').join(',');
      final antes = {
        for (final x in await _leerProductos(
          t,
          'p.archivado = 0 AND p.id IN ($marcas)',
          ids,
        ))
          x.id: x,
      };
      var total = 0;
      for (final MapEntry(key: id, value: cantidad) in cantidades.entries) {
        final x = antes[id];
        if (x == null) throw StateError('El producto $id no existe.');
        if (x.stock < cantidad) throw StockInsuficiente(x.nombre, x.stock);
        total += x.precio * cantidad;
      }
      final ventaId = await t.insert('ventas', {
        'momento': ahora().millisecondsSinceEpoch,
        'pago': pago.name,
        'total': total,
      });
      for (final MapEntry(key: id, value: cantidad) in cantidades.entries) {
        final x = antes[id]!;
        final detalleId = await t.insert('venta_detalle', {
          'venta_id': ventaId,
          'producto_id': id,
          'nombre': x.nombre,
          'precio': x.precio,
          'cantidad': cantidad,
        });
        var falta = cantidad;
        final lotes = await t.rawQuery(
          '''SELECT id, cantidad FROM lotes
             WHERE producto_id = ? AND cantidad > 0
             ORDER BY CASE WHEN vence >= ? THEN 0 WHEN vence IS NULL THEN 1
               ELSE 2 END, vence, id''',
          [id, diaATexto(hoy)],
        );
        for (final l in lotes) {
          if (falta == 0) break;
          final hay = l['cantidad'] as int;
          final sale = falta < hay ? falta : hay;
          await t.update(
            'lotes',
            {'cantidad': hay - sale},
            where: 'id = ?',
            whereArgs: [l['id']],
          );
          await t.insert('venta_lotes', {
            'detalle_id': detalleId,
            'lote_id': l['id'],
            'cantidad': sale,
          });
          falta -= sale;
        }
      }
      final despues = await _leerProductos(t, 'p.id IN ($marcas)', ids);
      return ResultadoVenta(
        id: ventaId,
        total: total,
        quedaronBajos: [
          for (final x in despues)
            if (x.stockBajo && !antes[x.id]!.stockBajo) x,
        ],
      );
    });
    notifyListeners();
    return resultado;
  }

  /// Devuelve cada unidad a su lote. Anular dos veces no hace nada.
  Future<void> anularVenta(int id) async {
    await _db.transaction((t) async {
      final cambio = await t.update(
        'ventas',
        {'anulada': ahora().millisecondsSinceEpoch},
        where: 'id = ? AND anulada IS NULL',
        whereArgs: [id],
      );
      if (cambio == 0) return;
      for (final f in await t.rawQuery(
        '''SELECT vl.lote_id, vl.cantidad FROM venta_lotes vl
           JOIN venta_detalle d ON d.id = vl.detalle_id WHERE d.venta_id = ?''',
        [id],
      )) {
        await t.rawUpdate(
          'UPDATE lotes SET cantidad = cantidad + ? WHERE id = ?',
          [f['cantidad'], f['lote_id']],
        );
      }
    });
    notifyListeners();
  }

  /// Ventas de los últimos [dias] días, contando hoy.
  Future<List<Venta>> ventas({int dias = 1}) async {
    final desde = _inicio(dias);
    final filas = await _db.query(
      'ventas',
      where: 'momento >= ?',
      whereArgs: [desde],
      orderBy: 'momento DESC, id DESC',
    );
    final lineas = <int, List<LineaVenta>>{};
    for (final f in await _db.rawQuery(
      '''SELECT d.* FROM venta_detalle d JOIN ventas v ON v.id = d.venta_id
         WHERE v.momento >= ? ORDER BY d.id''',
      [desde],
    )) {
      (lineas[f['venta_id'] as int] ??= []).add(
        LineaVenta(
          productoId: f['producto_id'] as int,
          nombre: f['nombre'] as String,
          precio: f['precio'] as int,
          cantidad: f['cantidad'] as int,
        ),
      );
    }
    return [
      for (final f in filas)
        Venta(
          id: f['id'] as int,
          momento: DateTime.fromMillisecondsSinceEpoch(f['momento'] as int),
          pago: Pago.values.byName(f['pago'] as String),
          total: f['total'] as int,
          anulada: f['anulada'] != null,
          lineas: lineas[f['id']] ?? const [],
        ),
    ];
  }

  Future<Resumen> resumen({int dias = 1}) async {
    final porPago = {
      for (final f in await _db.rawQuery(
        '''SELECT pago, SUM(total) AS total, COUNT(*) AS n FROM ventas
           WHERE anulada IS NULL AND momento >= ? GROUP BY pago''',
        [_inicio(dias)],
      ))
        f['pago']: (f['total'] as int, f['n'] as int),
    };
    final (efectivo, n1) = porPago['efectivo'] ?? (0, 0);
    final (qr, n2) = porPago['qr'] ?? (0, 0);
    return Resumen(efectivo: efectivo, qr: qr, ventas: n1 + n2);
  }

  int _inicio(int dias) =>
      DateTime(hoy.year, hoy.month, hoy.day - dias + 1).millisecondsSinceEpoch;

  // ------------------------------------------------------------------ Compras

  Future<int> crearCompra({
    String? proveedor,
    required List<LineaCompra> lineas,
    required bool yaLlego,
  }) async {
    if (lineas.isEmpty) throw ArgumentError('La compra necesita productos.');
    final nombre = proveedor?.trim() ?? '';
    final id = await _db.transaction((t) async {
      final id = await t.insert('compras', {
        'proveedor': nombre.isEmpty ? null : nombre,
        'estado': EstadoCompra.pedida.name,
        'creada': ahora().millisecondsSinceEpoch,
      });
      await _insertarLineas(t, id, lineas);
      if (yaLlego) await _recibir(t, id, lineas);
      return id;
    });
    notifyListeners();
    return id;
  }

  /// Suma al stock lo que llegó. Las líneas pueden diferir de lo pedido.
  Future<void> recibirCompra(int id, List<LineaCompra> lineas) async {
    if (lineas.isEmpty) throw ArgumentError('No llegó ningún producto.');
    await _db.transaction((t) async {
      if (!await _recibir(t, id, lineas)) return;
      await t.delete('compra_detalle', where: 'compra_id = ?', whereArgs: [id]);
      await _insertarLineas(t, id, lineas);
    });
    notifyListeners();
  }

  Future<void> cancelarCompra(int id) async {
    await _db.update(
      'compras',
      {'estado': EstadoCompra.cancelada.name},
      where: "id = ? AND estado = 'pedida'",
      whereArgs: [id],
    );
    notifyListeners();
  }

  /// False si la compra ya no estaba por llegar: el stock no se suma dos veces.
  Future<bool> _recibir(Transaction t, int id, List<LineaCompra> lineas) async {
    final cambio = await t.update(
      'compras',
      {
        'estado': EstadoCompra.recibida.name,
        'recibida': ahora().millisecondsSinceEpoch,
      },
      where: "id = ? AND estado = 'pedida'",
      whereArgs: [id],
    );
    if (cambio == 0) return false;
    for (final l in lineas) {
      await t.insert('lotes', {
        'producto_id': l.productoId,
        'compra_id': id,
        'cantidad': l.cantidad,
        'comprado': diaATexto(hoy),
        'vence': l.vence == null ? null : diaATexto(l.vence!),
      });
    }
    return true;
  }

  Future<void> _insertarLineas(
    Transaction t,
    int compraId,
    List<LineaCompra> lineas,
  ) async {
    for (final l in lineas) {
      await t.insert('compra_detalle', {
        'compra_id': compraId,
        'producto_id': l.productoId,
        'cantidad': l.cantidad,
        'costo': l.costo,
        'vence': l.vence == null ? null : diaATexto(l.vence!),
      });
    }
  }

  Future<List<Compra>> compras() async {
    final lineas = <int, List<LineaCompra>>{};
    for (final f in await _db.rawQuery(
      '''SELECT d.*, p.nombre FROM compra_detalle d
         JOIN productos p ON p.id = d.producto_id ORDER BY d.id''',
    )) {
      (lineas[f['compra_id'] as int] ??= []).add(
        LineaCompra(
          productoId: f['producto_id'] as int,
          nombre: f['nombre'] as String,
          cantidad: f['cantidad'] as int,
          costo: f['costo'] as int?,
          vence: textoADia(f['vence']),
        ),
      );
    }
    return [
      for (final f in await _db.query('compras', orderBy: 'id DESC'))
        Compra(
          id: f['id'] as int,
          proveedor: f['proveedor'] as String?,
          estado: EstadoCompra.values.byName(f['estado'] as String),
          creada: DateTime.fromMillisecondsSinceEpoch(f['creada'] as int),
          recibida: f['recibida'] == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(f['recibida'] as int),
          lineas: lineas[f['id']] ?? const [],
        ),
    ];
  }

  // ------------------------------------------------------------------- Avisos

  /// Lotes con unidades que vencen hasta dentro de [dias] días, o ya vencidos.
  Future<List<PorVencer>> porVencer({int dias = diasDeAviso}) async {
    final limite = DateTime(hoy.year, hoy.month, hoy.day + dias);
    return [
      for (final f in await _db.rawQuery(
        '''SELECT l.id, l.producto_id, l.cantidad, l.vence, p.nombre
           FROM lotes l JOIN productos p ON p.id = l.producto_id
           WHERE p.archivado = 0 AND l.cantidad > 0 AND l.vence <= ?
           ORDER BY l.vence, l.id''',
        [diaATexto(limite)],
      ))
        PorVencer(
          loteId: f['id'] as int,
          productoId: f['producto_id'] as int,
          nombre: f['nombre'] as String,
          cantidad: f['cantidad'] as int,
          vence: textoADia(f['vence'])!,
        ),
    ];
  }

  // ------------------------------------------------------------------ Ajustes

  Future<String?> ajuste(String clave) async =>
      (await _db.query(
            'ajustes',
            where: 'clave = ?',
            whereArgs: [clave],
          )).firstOrNull?['valor']
          as String?;

  Future<void> guardarAjuste(String clave, String valor) async {
    await _db.insert('ajustes', {
      'clave': clave,
      'valor': valor,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    notifyListeners();
  }
}
