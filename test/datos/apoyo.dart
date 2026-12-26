import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mi_tienda/datos/tienda.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Una tienda vacía en una carpeta temporal. [reloj] fija la hora.
Future<Tienda> tiendaDePrueba({DateTime Function()? reloj}) async {
  sqfliteFfiInit();
  final carpeta = await Directory.systemTemp.createTemp('mi_tienda_test');
  final tienda = await Tienda.abrir(
    databaseFactoryFfiNoIsolate,
    carpeta,
    ahora: reloj ?? () => DateTime(2027, 1, 10, 12),
  );
  addTearDown(() async {
    await tienda.cerrar();
    await carpeta.delete(recursive: true);
  });
  return tienda;
}
