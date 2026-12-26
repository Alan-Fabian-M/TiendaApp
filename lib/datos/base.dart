import 'package:sqflite/sqflite.dart';

/// Cada cambio de esquema sube la versión y agrega su migración.
const versionBase = 1;

Future<Database> abrirBase(DatabaseFactory fabrica, String ruta) =>
    fabrica.openDatabase(
      ruta,
      options: OpenDatabaseOptions(
        version: versionBase,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          for (final sql in _esquema) {
            await db.execute(sql);
          }
        },
      ),
    );

const _esquema = [
  '''CREATE TABLE productos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre TEXT NOT NULL,
    precio INTEGER NOT NULL CHECK (precio > 0),
    stock_minimo INTEGER NOT NULL CHECK (stock_minimo >= 0),
    archivado INTEGER NOT NULL DEFAULT 0
  )''',
  '''CREATE TABLE fotos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    producto_id INTEGER NOT NULL REFERENCES productos (id),
    archivo TEXT NOT NULL UNIQUE,
    vector BLOB NOT NULL
  )''',
  '''CREATE TABLE compras (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    proveedor TEXT,
    estado TEXT NOT NULL CHECK (estado IN ('pedida', 'recibida', 'cancelada')),
    creada INTEGER NOT NULL,
    recibida INTEGER
  )''',
  '''CREATE TABLE compra_detalle (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    compra_id INTEGER NOT NULL REFERENCES compras (id),
    producto_id INTEGER NOT NULL REFERENCES productos (id),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    costo INTEGER CHECK (costo >= 0),
    vence TEXT
  )''',
  '''CREATE TABLE lotes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    producto_id INTEGER NOT NULL REFERENCES productos (id),
    compra_id INTEGER REFERENCES compras (id),
    cantidad INTEGER NOT NULL CHECK (cantidad >= 0),
    comprado TEXT,
    vence TEXT
  )''',
  '''CREATE TABLE ventas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    momento INTEGER NOT NULL,
    pago TEXT NOT NULL CHECK (pago IN ('efectivo', 'qr')),
    total INTEGER NOT NULL,
    anulada INTEGER
  )''',
  '''CREATE TABLE venta_detalle (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    venta_id INTEGER NOT NULL REFERENCES ventas (id),
    producto_id INTEGER NOT NULL REFERENCES productos (id),
    nombre TEXT NOT NULL,
    precio INTEGER NOT NULL,
    cantidad INTEGER NOT NULL CHECK (cantidad > 0)
  )''',
  '''CREATE TABLE venta_lotes (
    detalle_id INTEGER NOT NULL REFERENCES venta_detalle (id),
    lote_id INTEGER NOT NULL REFERENCES lotes (id),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    PRIMARY KEY (detalle_id, lote_id)
  )''',
  'CREATE TABLE ajustes (clave TEXT PRIMARY KEY, valor TEXT NOT NULL)',
  'CREATE INDEX fotos_producto ON fotos (producto_id)',
  'CREATE INDEX lotes_producto ON lotes (producto_id)',
  'CREATE INDEX ventas_momento ON ventas (momento)',
  'CREATE INDEX venta_detalle_venta ON venta_detalle (venta_id)',
  'CREATE INDEX compra_detalle_compra ON compra_detalle (compra_id)',
];
