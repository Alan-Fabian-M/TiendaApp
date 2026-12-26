import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../../datos/tienda.dart';
import '../ambito.dart';
import '../camara.dart';
import '../componentes/componentes.dart';
import '../tema.dart';

final soloDinero = FilteringTextInputFormatter.allow(RegExp('[0-9.,]'));
final soloEnteros = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(4),
];

String? validarPrecio(String? t) =>
    (leerDinero(t ?? '') ?? 0) > 0 ? null : 'Escribe un precio mayor que 0';

/// Crea un producto, o edita [producto]. Devuelve el id del producto creado.
class FormularioProducto extends StatefulWidget {
  const FormularioProducto({super.key, this.producto, this.fotoInicial});
  final Producto? producto;

  /// La foto con la que se buscó y no se encontró nada.
  final FotoNueva? fotoInicial;

  @override
  State<FormularioProducto> createState() => _FormularioProductoState();
}

class _FormularioProductoState extends State<FormularioProducto> {
  final _llave = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.producto?.nombre);
  late final _precio = TextEditingController(
    text: widget.producto == null
        ? null
        : dineroParaCampo(widget.producto!.precio),
  );
  late final _minimo = TextEditingController(
    text: '${widget.producto?.stockMinimo ?? 5}',
  );
  final _cantidad = TextEditingController();
  DateTime? _comprado;
  DateTime? _vence;
  late final List<Foto> _guardadas = [...?widget.producto?.fotos];
  final List<Foto> _quitadas = [];
  late final List<FotoNueva> _nuevas = [?widget.fotoInicial];
  bool _preparando = false;
  late bool _cambio = widget.fotoInicial != null;

  bool get _esNuevo => widget.producto == null;

  @override
  void dispose() {
    for (final c in [_nombre, _precio, _minimo, _cantidad]) {
      c.dispose();
    }
    super.dispose();
  }

  void _cambiar(VoidCallback f) => setState(() {
    f();
    _cambio = true;
  });

  Future<void> _agregarFoto() async {
    final reconocedor = Ambito.de(context).reconocedor;
    final ruta = await abrir<String>(
      context,
      const PantallaCamara(titulo: 'Foto del producto'),
    );
    if (ruta == null || !mounted) return;
    setState(() => _preparando = true);
    try {
      final foto = await reconocedor.preparar(ruta);
      if (mounted) _cambiar(() => _nuevas.add(foto));
    } catch (e, s) {
      debugPrint('No se pudo preparar la foto: $e\n$s');
      if (mounted) avisar(context, 'No se pudo usar la foto. Toma otra.');
    } finally {
      File(ruta).delete().ignore();
      if (mounted) setState(() => _preparando = false);
    }
  }

  Future<void> _guardar() async {
    if (!_llave.currentState!.validate()) return;
    final tienda = Ambito.de(context).tienda;
    final navegador = Navigator.of(context);
    final precio = leerDinero(_precio.text)!;
    final minimo = int.tryParse(_minimo.text) ?? 0;
    try {
      int? id;
      if (_esNuevo) {
        id = await tienda.crearProducto(
          nombre: _nombre.text,
          precio: precio,
          stockMinimo: minimo,
          cantidad: int.tryParse(_cantidad.text) ?? 0,
          comprado: _comprado,
          vence: _vence,
          fotos: _nuevas,
        );
      } else {
        await tienda.actualizarProducto(
          widget.producto!.id,
          nombre: _nombre.text,
          precio: precio,
          stockMinimo: minimo,
          agregar: _nuevas,
          quitar: _quitadas,
        );
      }
      if (!mounted) return;
      avisar(context, _esNuevo ? 'Producto agregado' : 'Cambios guardados');
      navegador.pop(id);
    } catch (e, s) {
      debugPrint('No se pudo guardar: $e\n$s');
      if (mounted) avisar(context, 'No se pudo guardar. Intenta de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) => CuidarCambios(
    hayCambios: _cambio,
    child: Scaffold(
      appBar: AppBar(
        title: Text(_esNuevo ? 'Nuevo producto' : 'Editar producto'),
      ),
      body: Form(
        key: _llave,
        onChanged: () {
          if (!_cambio) setState(() => _cambio = true);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Espacio.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Espacio.l,
            children: [
              Campo(
                'Nombre',
                child: TextFormField(
                  controller: _nombre,
                  style: Letra.subtitulo,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    hintText: 'Ejemplo: Arroz 1 kilo',
                    counterText: '',
                  ),
                  validator: (t) =>
                      (t ?? '').trim().isEmpty ? 'Escribe el nombre' : null,
                ),
              ),
              Campo(
                'Precio de venta',
                child: TextFormField(
                  controller: _precio,
                  style: Letra.subtitulo,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [soloDinero],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    prefixIcon: prefijoDinero,
                    prefixIconConstraints: BoxConstraints(),
                    hintText: 'Ejemplo: 12,50',
                  ),
                  validator: validarPrecio,
                ),
              ),
              if (_esNuevo)
                Campo(
                  '¿Cuántos tienes ahora?',
                  child: TextFormField(
                    controller: _cantidad,
                    style: Letra.subtitulo,
                    keyboardType: TextInputType.number,
                    inputFormatters: soloEnteros,
                    decoration: const InputDecoration(hintText: 'Ejemplo: 20'),
                  ),
                ),
              _fotos(),
              TituloSeccion(_esNuevo ? 'Si quieres, agrega' : 'Avisos'),
              if (_esNuevo) ...[
                CampoFecha(
                  etiqueta: 'Fecha de vencimiento',
                  valor: _vence,
                  alCambiar: (f) => _cambiar(() => _vence = f),
                ),
                CampoFecha(
                  etiqueta: 'Fecha de compra',
                  valor: _comprado,
                  futuro: false,
                  alCambiar: (f) => _cambiar(() => _comprado = f),
                ),
              ],
              Campo(
                'Avísame cuando queden',
                ayuda: 'Así sabrás cuándo volver a comprar.',
                child: TextFormField(
                  controller: _minimo,
                  style: Letra.subtitulo,
                  keyboardType: TextInputType.number,
                  inputFormatters: soloEnteros,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: PieDeAccion(
        child: BotonPrincipal(
          texto: _esNuevo ? 'Guardar producto' : 'Guardar cambios',
          icono: Icons.check_rounded,
          alTocar: _preparando ? null : _guardar,
        ),
      ),
    ),
  );

  Widget _fotos() {
    final tienda = Ambito.de(context).tienda;
    final total = _guardadas.length + _nuevas.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Espacio.s,
      children: [
        const TituloSeccion('Fotos'),
        const Text(
          'Sirven para encontrarlo con la cámara. Toma 3 o más, de distintos '
          'lados, y lo reconocerá mucho mejor.',
          style: Letra.cuerpo,
        ),
        Wrap(
          spacing: Espacio.s,
          runSpacing: Espacio.s,
          children: [
            for (final f in _guardadas)
              _FotoQuitable(
                FileImage(tienda.archivoFoto(f)),
                alQuitar: () => _cambiar(() {
                  _guardadas.remove(f);
                  _quitadas.add(f);
                }),
              ),
            for (final f in _nuevas)
              _FotoQuitable(
                MemoryImage(f.jpg),
                alQuitar: () => _cambiar(() => _nuevas.remove(f)),
              ),
          ],
        ),
        if (total < maximoDeFotos)
          BotonSecundario(
            texto: _preparando
                ? 'Preparando la foto…'
                : total == 0
                ? 'Tomar foto'
                : 'Tomar otra foto',
            icono: Icons.photo_camera_rounded,
            alTocar: _preparando ? null : _agregarFoto,
          ),
      ],
    );
  }
}

class _FotoQuitable extends StatelessWidget {
  const _FotoQuitable(this.imagen, {required this.alQuitar});
  final ImageProvider imagen;
  final VoidCallback alQuitar;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: Medida.fotoDetalle,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Medida.radioCampo),
          child: Image(
            image: ResizeImage(imagen, width: 300),
            fit: BoxFit.cover,
            semanticLabel: 'Foto del producto',
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: Colores.petroleoSuave),
          ),
        ),
        Align(
          alignment: Alignment.topRight,
          child: IconButton(
            tooltip: 'Quitar foto',
            onPressed: alQuitar,
            icon: const CircleAvatar(
              radius: 18,
              backgroundColor: Colores.tinta,
              child: Icon(
                Icons.close_rounded,
                size: 24,
                color: Colores.superficie,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
