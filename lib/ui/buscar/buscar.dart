import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../../datos/tienda.dart';
import '../../servicios/reconocedor.dart';
import '../ambito.dart';
import '../camara.dart';
import '../componentes/componentes.dart';
import '../productos/elegir.dart';
import '../productos/formulario.dart';
import '../tema.dart';

/// Encuentra un producto con una foto y dice cuánto cuesta y cuánto queda.
class PantallaBuscar extends StatefulWidget {
  const PantallaBuscar({
    super.key,
    required this.accion,
    required this.alElegir,
  });

  /// Texto del botón sobre el producto encontrado, por ejemplo «Vender este».
  final String accion;

  /// Recibe el contexto de esta pantalla y el producto que eligió la persona.
  final void Function(BuildContext, Producto) alElegir;

  @override
  State<PantallaBuscar> createState() => _PantallaBuscarState();
}

enum _Paso { camara, buscando, resultado, sinFotos, error }

class _PantallaBuscarState extends State<PantallaBuscar> {
  _Paso _paso = _Paso.camara;
  FotoNueva? _foto;
  List<Producto> _hallados = const [];
  bool _segura = false;

  /// El producto que la persona corrigió a mano. Al terminar se le suma la
  /// foto: así la próxima vez se reconoce desde ese ángulo.
  Producto? _corregido;
  late Tienda _tienda;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tienda = Ambito.de(context).tienda;
  }

  @override
  void dispose() {
    _aprender();
    super.dispose();
  }

  void _aprender() {
    final (producto, foto) = (_corregido, _foto);
    _corregido = null;
    if (producto != null && foto != null) {
      _tienda.aprenderFoto(producto.id, foto).ignore();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tomar());
  }

  Future<void> _tomar() async {
    final Ambito(:tienda, :reconocedor) = Ambito.de(context);
    final hayFotos = (await tienda.vectores()).isNotEmpty;
    if (!mounted) return;
    if (!hayFotos) return setState(() => _paso = _Paso.sinFotos);
    final ruta = await abrir<String>(
      context,
      PantallaCamara(
        titulo: 'Buscar con foto',
        sinCamara: BotonSecundario(
          texto: 'Buscar por nombre',
          icono: Icons.search_rounded,
          alTocar: _porNombre,
        ),
      ),
    );
    if (!mounted) return;
    if (ruta == null) {
      // Se volvió atrás sin foto ni resultado que mostrar.
      if (_paso == _Paso.camara) Navigator.pop(context);
      return;
    }
    _aprender();
    _foto = null;
    setState(() => _paso = _Paso.buscando);
    try {
      await reconocedor.ponerAlDia(tienda);
      final foto = await reconocedor.preparar(ruta);
      final guardadas = await tienda.vectores();
      final busqueda = Reconocedor.buscar(foto.vector, guardadas);
      final hallados = [
        for (final id in busqueda.candidatos) ?await tienda.producto(id),
      ];
      if (!mounted) return;
      setState(() {
        _foto = foto;
        _hallados = hallados;
        _segura = busqueda.segura;
        _paso = _Paso.resultado;
      });
    } catch (e, s) {
      debugPrint('No se pudo buscar: $e\n$s');
      if (mounted) setState(() => _paso = _Paso.error);
    } finally {
      File(ruta).delete().ignore();
    }
  }

  Future<void> _porNombre() async {
    final p = await abrir<Producto>(context, const ElegirProducto());
    if (p == null || !mounted) return;
    _corregir(p);
    // Si se llegó desde la cámara, se cierra para ver el producto.
    final aqui = ModalRoute.of(context);
    Navigator.popUntil(context, (r) => r == aqui);
  }

  void _corregir(Producto p) {
    // Sin foto (se llegó sin cámara) no hay nada que aprender.
    if (_foto != null) _corregido = p;
    _mostrar(p);
  }

  /// Muestra [p] en grande y deja los demás como alternativas.
  void _mostrar(Producto p) => setState(() {
    _hallados = [p, ..._hallados.where((x) => x.id != p.id)];
    _segura = true;
    _paso = _Paso.resultado;
  });

  Future<void> _agregarNuevo() async {
    final tienda = Ambito.de(context).tienda;
    final id = await abrir<int>(
      context,
      FormularioProducto(fotoInicial: _foto),
    );
    if (id == null) return;
    final p = await tienda.producto(id);
    if (p != null && mounted) {
      // El producto nuevo ya guardó esta foto.
      _corregido = null;
      _mostrar(p);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Buscar con foto')),
    body: switch (_paso) {
      _Paso.camara => const SizedBox.shrink(),
      _Paso.buscando => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Espacio.l,
          children: [
            CircularProgressIndicator(),
            Text('Buscando…', style: Letra.subtitulo),
          ],
        ),
      ),
      _Paso.sinFotos => EstadoVacio(
        icono: Icons.add_a_photo_rounded,
        titulo: 'Primero agrega fotos a tus productos',
        texto: 'Entra a Productos, toca uno, luego «Editar» y «Tomar foto».',
        accion: BotonSecundario(
          texto: 'Volver',
          alTocar: () => Navigator.pop(context),
        ),
      ),
      _Paso.error => EstadoVacio(
        icono: Icons.error_outline_rounded,
        titulo: 'No se pudo usar la foto',
        texto: 'Toma otra foto con más luz.',
        accion: Column(spacing: Espacio.m, children: _otrasOpciones()),
      ),
      _Paso.resultado when _hallados.isEmpty => EstadoVacio(
        icono: Icons.image_search_rounded,
        titulo: 'No reconocí el producto',
        texto: 'Acércate un poco más, con buena luz, o búscalo por nombre.',
        accion: Column(
          spacing: Espacio.m,
          children: [..._otrasOpciones(), _botonNuevo()],
        ),
      ),
      _Paso.resultado => ListView(
        padding: const EdgeInsets.all(Espacio.l),
        children: [
          if (_segura) ..._encontrado(_hallados.first) else ..._dudoso(),
          const SizedBox(height: Espacio.xl),
          Column(
            spacing: Espacio.m,
            children: [..._otrasOpciones(), if (!_segura) _botonNuevo()],
          ),
        ],
      ),
    },
  );

  Widget _botonNuevo() => BotonSecundario(
    texto: 'Agregar producto nuevo',
    icono: Icons.add_rounded,
    alTocar: _agregarNuevo,
  );

  List<Widget> _otrasOpciones() => [
    BotonSecundario(
      texto: 'Tomar otra foto',
      icono: Icons.photo_camera_rounded,
      alTocar: _tomar,
    ),
    BotonSecundario(
      texto: 'Buscar por nombre',
      icono: Icons.search_rounded,
      alTocar: _porNombre,
    ),
  ];

  List<Widget> _encontrado(Producto p) => [
    Card(
      child: Padding(
        padding: const EdgeInsets.all(Espacio.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Espacio.m,
          children: [
            Row(
              spacing: Espacio.l,
              children: [
                FotoProducto(p, lado: Medida.fotoDetalle),
                Expanded(child: Text(p.nombre, style: Letra.titulo)),
              ],
            ),
            Text(dinero(p.precio), style: Letra.cifra),
            EstadosProducto(p),
            if (_corregido?.id == p.id)
              const Text(
                'Recordaré esta foto para reconocerlo mejor la próxima vez.',
                style: Letra.apoyo,
              ),
            BotonPrincipal(
              texto: widget.accion,
              alTocar: () async => widget.alElegir(context, p),
            ),
          ],
        ),
      ),
    ),
    if (_hallados.length > 1) ...[
      const SizedBox(height: Espacio.xl),
      const Text('¿No es este?', style: Letra.subtitulo),
      const SizedBox(height: Espacio.s),
      ..._filas(_hallados.skip(1)),
    ],
  ];

  List<Widget> _dudoso() => [
    Text(
      _hallados.length == 1
          ? 'No estoy seguro. ¿Es este?'
          : 'No estoy seguro. ¿Es alguno de estos?',
      style: Letra.titulo,
    ),
    const SizedBox(height: Espacio.xs),
    const Text('Toca el correcto.', style: Letra.apoyo),
    const SizedBox(height: Espacio.l),
    ..._filas(_hallados),
  ];

  /// Al tocar uno se muestra en grande, con su precio y su stock.
  Iterable<Widget> _filas(Iterable<Producto> lista) sync* {
    for (final p in lista) {
      yield Padding(
        padding: const EdgeInsets.only(bottom: Espacio.s),
        child: FilaProducto(p, alTocar: () => _corregir(p)),
      );
    }
  }
}
