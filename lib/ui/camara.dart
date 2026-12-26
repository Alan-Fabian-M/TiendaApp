import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import 'componentes/componentes.dart';
import 'tema.dart';

/// Toma una foto del producto. Devuelve la ruta del archivo, o null al volver.
class PantallaCamara extends StatefulWidget {
  const PantallaCamara({super.key, required this.titulo, this.sinCamara});
  final String titulo;

  /// Qué ofrecer si no hay cámara o permiso.
  final Widget? sinCamara;

  @override
  State<PantallaCamara> createState() => _PantallaCamaraState();
}

class _PantallaCamaraState extends State<PantallaCamara>
    with WidgetsBindingObserver {
  CameraController? _control;
  String? _problema;
  bool _abriendo = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _abrir();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _control?.dispose();
    super.dispose();
  }

  /// Suelta la cámara al salir de la app y la retoma al volver.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.paused) {
      final control = _control;
      if (control == null) return;
      setState(() => _control = null);
      control.dispose();
    } else if (estado == AppLifecycleState.resumed && _control == null) {
      _abrir();
    }
  }

  Future<void> _abrir() async {
    if (_abriendo) return;
    _abriendo = true;
    CameraController? control;
    try {
      final camaras = await availableCameras();
      if (camaras.isEmpty) throw CameraException('SinCamara', null);
      control = CameraController(
        camaras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => camaras.first,
        ),
        ResolutionPreset.high,
        enableAudio: false,
      );
      await control.initialize();
      if (!mounted) {
        await control.dispose();
        return;
      }
      setState(() {
        _control = control;
        _problema = null;
      });
    } catch (e) {
      debugPrint('No se pudo abrir la cámara: $e');
      await control?.dispose();
      if (!mounted) return;
      setState(
        () => _problema =
            e is CameraException && e.code.startsWith('CameraAccess')
            ? 'Para usar la cámara, abre los ajustes del celular, entra a '
                  'Aplicaciones, luego a Mi Tienda y permite la cámara.'
            : 'Cierra otras aplicaciones que usen la cámara e intenta de nuevo.',
      );
    } finally {
      _abriendo = false;
    }
  }

  Future<void> _tomar() async {
    try {
      final foto = await _control!.takePicture();
      if (mounted) Navigator.pop(context, foto.path);
    } on CameraException {
      if (mounted) avisar(context, 'No se tomó la foto. Intenta de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final control = _control;
    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      body: _problema != null
          ? EstadoVacio(
              icono: Icons.no_photography_rounded,
              titulo: 'No se pudo abrir la cámara',
              texto: _problema!,
              accion: Column(
                children: [
                  BotonSecundario(texto: 'Intentar de nuevo', alTocar: _abrir),
                  if (widget.sinCamara != null) ...[
                    const SizedBox(height: Espacio.m),
                    widget.sinCamara!,
                  ],
                ],
              ),
            )
          : control == null
          ? const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Abriendo la cámara',
              ),
            )
          : Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(Espacio.l),
                  child: Text(
                    'Pon el producto dentro del cuadro',
                    style: Letra.cuerpo,
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(child: Center(child: _Recuadro(control))),
              ],
            ),
      bottomNavigationBar: control == null
          ? null
          : PieDeAccion(
              child: BotonPrincipal(
                texto: 'Tomar foto',
                icono: Icons.photo_camera_rounded,
                alTocar: _tomar,
              ),
            ),
    );
  }
}

/// Muestra justo el cuadrado central que se guarda.
class _Recuadro extends StatelessWidget {
  const _Recuadro(this.control);
  final CameraController control;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
    child: AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Medida.radioTarjeta),
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: 100,
            height: 100 * control.value.aspectRatio,
            child: CameraPreview(control),
          ),
        ),
      ),
    ),
  );
}
