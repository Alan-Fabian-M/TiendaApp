import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../ambito.dart';
import '../componentes/componentes.dart';
import '../productos/elegir.dart';
import '../productos/formulario.dart' show soloDinero, soloEnteros;
import '../tema.dart';

/// Anota una compra, o confirma lo que llegó de [recibir].
class FormularioCompra extends StatefulWidget {
  const FormularioCompra({super.key, this.recibir});
  final Compra? recibir;

  @override
  State<FormularioCompra> createState() => _FormularioCompraState();
}

class _FormularioCompraState extends State<FormularioCompra> {
  final _proveedor = TextEditingController();
  late final List<LineaCompra> _lineas = [...?widget.recibir?.lineas];
  bool _cambio = false;
  bool _guardando = false;

  @override
  void dispose() {
    _proveedor.dispose();
    super.dispose();
  }

  Future<void> _agregar() async {
    final p = await abrir<Producto>(
      context,
      const ElegirProducto(permitirNuevo: true),
    );
    if (p == null || !mounted) return;
    await _editar(
      LineaCompra(productoId: p.id, nombre: p.nombre, cantidad: 0),
      null,
    );
  }

  Future<void> _editar(LineaCompra linea, int? posicion) async {
    final nueva = await showModalBottomSheet<LineaCompra>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _HojaLinea(linea),
    );
    if (nueva == null || !mounted) return;
    setState(() {
      _cambio = true;
      if (posicion == null) {
        _lineas.add(nueva);
      } else {
        _lineas[posicion] = nueva;
      }
    });
  }

  Future<void> _guardar({required bool yaLlego}) async {
    if (_guardando) return;
    _guardando = true;
    final tienda = Ambito.de(context).tienda;
    final navegador = Navigator.of(context);
    try {
      final pedido = widget.recibir;
      if (pedido != null) {
        await tienda.recibirCompra(pedido.id, _lineas);
      } else {
        await tienda.crearCompra(
          proveedor: _proveedor.text,
          lineas: _lineas,
          yaLlego: yaLlego,
        );
      }
      if (!mounted) return;
      avisar(context, yaLlego ? 'Se sumó a lo que tienes' : 'Pedido guardado');
      navegador.pop();
    } catch (e, s) {
      debugPrint('No se pudo guardar la compra: $e\n$s');
      if (mounted) avisar(context, 'No se pudo guardar. Intenta de nuevo.');
    } finally {
      _guardando = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final recibiendo = widget.recibir != null;
    final hoy = Ambito.de(context).tienda.hoy;
    return CuidarCambios(
      hayCambios: _cambio,
      child: Scaffold(
        appBar: AppBar(
          title: Text(recibiendo ? 'Llegó el pedido' : 'Nueva compra'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(Espacio.l),
          children: [
            if (recibiendo)
              const Text(
                'Revisa que llegó todo. Toca un producto para corregir la '
                'cantidad o poner su vencimiento.',
                style: Letra.cuerpo,
              )
            else
              Campo(
                '¿A quién le compras?',
                opcional: true,
                child: TextField(
                  controller: _proveedor,
                  style: Letra.subtitulo,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 60,
                  onChanged: (_) {
                    if (!_cambio) setState(() => _cambio = true);
                  },
                  decoration: const InputDecoration(
                    hintText: 'Ejemplo: Distribuidora Sur',
                    counterText: '',
                  ),
                ),
              ),
            const TituloSeccion('Productos'),
            for (final (i, l) in _lineas.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Espacio.s),
                child: Card(
                  child: InkWell(
                    onTap: () => _editar(l, i),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Espacio.l,
                        Espacio.s,
                        Espacio.xs,
                        Espacio.s,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.nombre, style: Letra.subtitulo),
                                Text(
                                  [
                                    unidades(l.cantidad),
                                    if (l.costo != null)
                                      '${dinero(l.costo!)} cada una',
                                    if (l.vence != null)
                                      'Vencimiento: '
                                          '${fecha(l.vence!, hoy: hoy)}',
                                  ].join(' · '),
                                  style: Letra.apoyo,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Quitar ${l.nombre}',
                            constraints: const BoxConstraints.tightFor(
                              width: Medida.toque,
                              height: Medida.toque,
                            ),
                            onPressed: () => setState(() {
                              _cambio = true;
                              _lineas.removeAt(i);
                            }),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            BotonSecundario(
              texto: _lineas.isEmpty ? 'Agregar producto' : 'Agregar otro',
              icono: Icons.add_rounded,
              alTocar: _agregar,
            ),
          ],
        ),
        bottomNavigationBar: _lineas.isEmpty
            ? null
            : PieDeAccion(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: Espacio.s,
                  children: [
                    BotonPrincipal(
                      texto: recibiendo
                          ? 'Sumar a lo que tengo'
                          : 'Ya llegó, sumar a lo que tengo',
                      icono: Icons.check_rounded,
                      alTocar: () => _guardar(yaLlego: true),
                    ),
                    if (!recibiendo)
                      BotonSecundario(
                        texto: 'Todavía no llega',
                        icono: Icons.schedule_rounded,
                        alTocar: () => _guardar(yaLlego: false),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _HojaLinea extends StatefulWidget {
  const _HojaLinea(this.linea);
  final LineaCompra linea;

  @override
  State<_HojaLinea> createState() => _HojaLineaState();
}

class _HojaLineaState extends State<_HojaLinea> {
  final _llave = GlobalKey<FormState>();
  late final _cantidad = TextEditingController(
    text: widget.linea.cantidad == 0 ? null : '${widget.linea.cantidad}',
  );
  late final _costo = TextEditingController(
    text: widget.linea.costo == null
        ? null
        : dineroParaCampo(widget.linea.costo!),
  );
  late DateTime? _vence = widget.linea.vence;

  @override
  void dispose() {
    _cantidad.dispose();
    _costo.dispose();
    super.dispose();
  }

  void _listo() {
    if (!_llave.currentState!.validate()) return;
    Navigator.pop(
      context,
      LineaCompra(
        productoId: widget.linea.productoId,
        nombre: widget.linea.nombre,
        cantidad: int.parse(_cantidad.text),
        costo: leerDinero(_costo.text),
        vence: _vence,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _llave,
    child: Hoja(
      titulo: widget.linea.nombre,
      children: [
        Campo(
          '¿Cuántos?',
          child: TextFormField(
            controller: _cantidad,
            autofocus: widget.linea.cantidad == 0,
            style: Letra.subtitulo,
            keyboardType: TextInputType.number,
            inputFormatters: soloEnteros,
            textInputAction: TextInputAction.next,
            validator: (t) =>
                (int.tryParse(t ?? '') ?? 0) > 0 ? null : 'Escribe cuántos',
          ),
        ),
        Campo(
          '¿Cuánto cuesta cada uno?',
          opcional: true,
          child: TextFormField(
            controller: _costo,
            style: Letra.subtitulo,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [soloDinero],
            decoration: const InputDecoration(
              prefixIcon: prefijoDinero,
              prefixIconConstraints: BoxConstraints(),
            ),
            validator: (t) => (t ?? '').isEmpty || leerDinero(t!) != null
                ? null
                : 'Escribe el costo así: 12,50',
          ),
        ),
        CampoFecha(
          etiqueta: 'Fecha de vencimiento',
          valor: _vence,
          alCambiar: (f) => setState(() => _vence = f),
        ),
        BotonPrincipal(
          texto: 'Listo',
          icono: Icons.check_rounded,
          alTocar: () async => _listo(),
        ),
        BotonSecundario(
          texto: 'Cancelar',
          alTocar: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}
