import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/formato.dart';
import '../datos/modelos.dart';
import '../servicios/copia.dart';
import 'ambito.dart';
import 'componentes/componentes.dart';
import 'tema.dart';

class PantallaCopia extends StatefulWidget {
  const PantallaCopia({super.key});

  @override
  State<PantallaCopia> createState() => _PantallaCopiaState();
}

class _PantallaCopiaState extends State<PantallaCopia> {
  static const _clave = 'ultima_copia';

  /// Lo que se está haciendo. Mientras tanto no se puede salir.
  String? _trabajando;

  Future<void> _hacer(String que, Future<void> Function() accion) async {
    setState(() => _trabajando = que);
    try {
      await accion();
    } on CopiaInvalida catch (e) {
      if (mounted) {
        avisar(context, 'Ese archivo no sirve: ${e.motivo}. Nada cambió.');
      }
    } catch (e, s) {
      debugPrint('Falló la copia: $e\n$s');
      if (mounted) {
        avisar(context, 'No se pudo terminar. Tus datos siguen como estaban.');
      }
    } finally {
      if (mounted) setState(() => _trabajando = null);
    }
  }

  Future<void> _guardar() => _hacer('Guardando la copia…', () async {
    final tienda = Ambito.de(context).tienda;
    final bytes = await crearCopia(tienda);
    final destino = await FilePicker.saveFile(
      fileName: nombreDeCopia(tienda.hoy),
      bytes: bytes,
      mimeType: 'application/zip',
    );
    if (destino == null) return;
    await tienda.guardarAjuste(_clave, diaATexto(tienda.hoy));
    if (mounted) avisar(context, 'Copia guardada');
  });

  Future<void> _restaurar() async {
    final tienda = Ambito.de(context).tienda;
    final archivo = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
    if (archivo == null || !mounted) return;
    if (!await confirmar(
      context,
      titulo: '¿Restaurar esta copia?',
      consecuencia:
          'Se reemplaza todo lo que hay ahora en la aplicación por lo que '
          'tiene "${archivo.name}". Lo que anotaste después de esa copia se '
          'pierde.',
      hacer: 'Reemplazar todo',
    )) {
      return;
    }
    await _hacer('Restaurando…', () async {
      await restaurarCopia(tienda, await archivo.xFile.readAsBytes());
      if (mounted) avisar(context, 'Copia restaurada');
    });
  }

  @override
  Widget build(BuildContext context) {
    final tienda = Ambito.de(context).tienda;
    return PopScope(
      canPop: _trabajando == null,
      child: Scaffold(
        appBar: AppBar(title: const Text('Copia de seguridad')),
        body: _trabajando != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: Espacio.l,
                  children: [
                    const CircularProgressIndicator(),
                    Text(_trabajando!, style: Letra.subtitulo),
                    const Text('No cierres la aplicación.', style: Letra.apoyo),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(Espacio.l),
                children: [
                  const Text(
                    'Todo se guarda solo en este celular. Si se pierde o se '
                    'daña, con una copia puedes recuperarlo.',
                    style: Letra.cuerpo,
                  ),
                  const SizedBox(height: Espacio.l),
                  Datos(
                    leer: () => tienda.ajuste(_clave),
                    mostrar: (context, ultima) => EtiquetaEstado(
                      ultima == null
                          ? 'Todavía no guardaste ninguna copia'
                          : 'Última copia: '
                                '${fecha(DateTime.parse(ultima), hoy: tienda.hoy)}',
                      ultima == null
                          ? Icons.warning_amber_rounded
                          : Icons.check_rounded,
                      ultima == null ? Tono.aviso : Tono.bien,
                    ),
                  ),
                  const SizedBox(height: Espacio.l),
                  BotonPrincipal(
                    texto: 'Guardar copia',
                    icono: Icons.save_alt_rounded,
                    alTocar: _guardar,
                  ),
                  const SizedBox(height: Espacio.s),
                  const Text(
                    'Guárdala fuera de este celular: en tu correo, en una '
                    'memoria o en otro teléfono.',
                    style: Letra.apoyo,
                  ),
                  const SizedBox(height: Espacio.xxl),
                  BotonSecundario(
                    texto: 'Restaurar copia',
                    icono: Icons.restore_rounded,
                    alTocar: _restaurar,
                  ),
                  const SizedBox(height: Espacio.s),
                  const Text(
                    'Reemplaza todo lo que hay ahora por lo que tiene la copia.',
                    style: Letra.apoyo,
                  ),
                ],
              ),
      ),
    );
  }
}
