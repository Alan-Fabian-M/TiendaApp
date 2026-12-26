import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import '../datos/formato.dart';
import '../datos/modelos.dart';
import '../datos/tienda.dart';

String nombreDeCopia(DateTime dia) => 'mi-tienda-${diaATexto(dia)}.zip';

/// Reúne la base de datos y las fotos en un solo archivo.
Future<Uint8List> crearCopia(Tienda tienda) => tienda.conBaseCerrada(() {
  final base = tienda.rutaBase, fotos = tienda.carpetaFotos.path;
  return Isolate.run(() {
    final zip = Archive()
      ..addFile(ArchiveFile.bytes('tienda.db', File(base).readAsBytesSync()));
    for (final f in Directory(fotos).listSync().whereType<File>()) {
      zip.addFile(
        ArchiveFile.bytes('fotos/${p.basename(f.path)}', f.readAsBytesSync()),
      );
    }
    return ZipEncoder().encodeBytes(zip);
  });
});

/// Reemplaza todo por lo que hay en la copia. Si algo falla, no cambia nada.
Future<void> restaurarCopia(Tienda tienda, Uint8List bytes) async {
  final nueva = Directory('${tienda.carpeta.path}.nueva');
  if (await nueva.exists()) await nueva.delete(recursive: true);
  try {
    final ruta = nueva.path;
    await Isolate.run(() => _extraer(bytes, ruta));
    await tienda.reemplazarPor(nueva);
  } finally {
    if (await nueva.exists()) await nueva.delete(recursive: true);
  }
}

final _fotoValida = RegExp(r'^fotos/[0-9_]+\.jpg$');

void _extraer(Uint8List bytes, String destino) {
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes, verify: true);
  } catch (_) {
    throw const CopiaInvalida('no es un archivo zip');
  }
  if (zip.find('tienda.db') == null) {
    throw const CopiaInvalida('no tiene los datos de la tienda');
  }
  Directory(p.join(destino, 'fotos')).createSync(recursive: true);
  for (final f in zip) {
    // Solo se aceptan los nombres que crea la aplicación.
    if (f.name != 'tienda.db' && !_fotoValida.hasMatch(f.name)) continue;
    File(p.join(destino, f.name)).writeAsBytesSync(f.content);
  }
}
