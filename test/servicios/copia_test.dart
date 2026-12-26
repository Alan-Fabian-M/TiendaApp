import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_tienda/datos/modelos.dart';
import 'package:mi_tienda/datos/tienda.dart';
import 'package:mi_tienda/servicios/copia.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../datos/apoyo.dart';

void main() {
  late Tienda t;
  setUp(() async {
    // En el celular la tienda no se puede enviar a otro isolate. Un puerto la
    // vuelve igual de intransferible aquí.
    final puerto = ReceivePort();
    addTearDown(puerto.close);
    t = await tiendaDePrueba(
      reloj: () => puerto.hashCode == -1 ? DateTime(0) : DateTime(2027, 1, 10),
    );
  });

  Future<int> arroz() => t.crearProducto(
    nombre: 'Arroz',
    precio: 1250,
    cantidad: 8,
    fotos: [
      FotoNueva(
        jpg: Uint8List.fromList([7, 8, 9]),
        vector: Float32List.fromList([0.5]),
      ),
    ],
  );

  test('restaurar devuelve productos, fotos, stock y ventas', () async {
    final id = await arroz();
    await t.vender({id: 3}, Pago.qr);
    final copia = await crearCopia(t);

    await t.archivarProducto(id);
    await t.crearProducto(nombre: 'Otro', precio: 1);
    await restaurarCopia(t, copia);

    final p = (await t.productos()).single;
    expect((p.nombre, p.stock), ('Arroz', 5));
    expect(await t.archivoFoto(p.fotos.single).readAsBytes(), [7, 8, 9]);
    expect((await t.vectores()).single.$2, [0.5]);
    expect((await t.resumen()).qr, 3750);
    // Sigue funcionando después de restaurar.
    await t.vender({id: 1}, Pago.efectivo);
    expect(await Directory('${t.carpeta.path}.anterior').exists(), isFalse);
    expect(await Directory('${t.carpeta.path}.nueva').exists(), isFalse);
  });

  test('un archivo que no sirve no cambia nada', () async {
    await arroz();
    Uint8List zip(Map<String, List<int>> archivos) {
      final a = Archive();
      archivos.forEach((n, b) => a.addFile(ArchiveFile.bytes(n, b)));
      return ZipEncoder().encodeBytes(a);
    }

    final buena = await crearCopia(t);
    for (final mala in [
      utf8.encode('hola'),
      zip({
        'foto.jpg': [1],
      }),
      zip({'tienda.db': utf8.encode('esto no es una base de datos' * 50)}),
      Uint8List.sublistView(buena, 0, buena.length ~/ 2),
    ]) {
      await expectLater(restaurarCopia(t, mala), throwsA(isA<CopiaInvalida>()));
      expect((await t.productos()).single.stock, 8);
    }
  });

  test('ignora nombres que intentan salir de la carpeta', () async {
    await arroz();
    final a = ZipDecoder().decodeBytes(await crearCopia(t))
      ..addFile(ArchiveFile.bytes('../intruso.jpg', [1]))
      ..addFile(ArchiveFile.bytes('fotos/../../intruso.jpg', [1]));
    await restaurarCopia(t, ZipEncoder().encodeBytes(a));
    expect(await File('${t.carpeta.parent.path}/intruso.jpg').exists(), false);
    expect((await t.productos()).single.nombre, 'Arroz');
  });

  test(
    'si se apagó a mitad del cambio, vuelven los datos anteriores',
    () async {
      sqfliteFfiInit();
      final raiz = await Directory.systemTemp.createTemp('mi_tienda_corte');
      addTearDown(() => raiz.delete(recursive: true));
      final carpeta = Directory('${raiz.path}/tienda');
      var x = await Tienda.abrir(databaseFactoryFfiNoIsolate, carpeta);
      await x.crearProducto(nombre: 'Sal', precio: 100);
      await x.cerrar();
      await carpeta.rename('${carpeta.path}.anterior');

      x = await Tienda.abrir(databaseFactoryFfiNoIsolate, carpeta);
      expect((await x.productos()).single.nombre, 'Sal');
      await x.cerrar();
    },
  );
}
