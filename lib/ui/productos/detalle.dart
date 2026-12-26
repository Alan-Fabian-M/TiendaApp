import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../ambito.dart';
import '../componentes/componentes.dart';
import '../tema.dart';
import '../ventas/vender.dart';
import 'formulario.dart';

class DetalleProducto extends StatelessWidget {
  const DetalleProducto({super.key, required this.id});
  final int id;

  Future<void> _quitar(BuildContext context, Producto p) async {
    final tienda = Ambito.de(context).tienda;
    final navegador = Navigator.of(context);
    if (!await confirmar(
      context,
      titulo: '¿Quitar ${p.nombre}?',
      consecuencia:
          'Ya no aparecerá en tus productos y no se puede deshacer. '
          'Las ventas que hiciste se conservan.',
      hacer: 'Quitar producto',
    )) {
      return;
    }
    navegador.pop();
    await tienda.archivarProducto(p.id);
  }

  @override
  Widget build(BuildContext context) {
    final tienda = Ambito.de(context).tienda;
    return Datos(
      leer: () async => (await tienda.producto(id), await tienda.lotes(id)),
      mostrar: (context, datos) {
        final (producto, lotes) = datos;
        if (producto == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EstadoVacio(
              icono: Icons.inventory_2_rounded,
              titulo: 'Este producto ya no está',
              texto: 'Vuelve atrás para ver tus productos.',
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Producto')),
          body: ListView(
            padding: const EdgeInsets.all(Espacio.l),
            children: [
              if (producto.fotos.isNotEmpty) ...[
                _Fotos(producto),
                const SizedBox(height: Espacio.l),
              ],
              Text(producto.nombre, style: Letra.titulo),
              Cifra(producto.precio),
              const SizedBox(height: Espacio.s),
              EstadosProducto(producto),
              const TituloSeccion('Lo que tienes'),
              if (lotes.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: Espacio.m),
                  child: Text(
                    'No queda nada. Agrega cantidad cuando llegue más.',
                    style: Letra.cuerpo,
                  ),
                ),
              for (final l in lotes) ...[
                _FilaLote(l, alTocar: () => _corregir(context, l)),
                const SizedBox(height: Espacio.s),
              ],
              BotonSecundario(
                texto: 'Agregar cantidad',
                icono: Icons.add_rounded,
                alTocar: () => _corregir(context, null),
              ),
              const TituloSeccion('Cambiar este producto'),
              BotonSecundario(
                texto: 'Editar nombre, precio o fotos',
                icono: Icons.edit_rounded,
                alTocar: () => abrir<void>(
                  context,
                  FormularioProducto(producto: producto),
                ),
              ),
              const SizedBox(height: Espacio.xl),
              BotonSecundario(
                texto: 'Quitar producto',
                icono: Icons.delete_outline_rounded,
                color: Colores.peligro,
                alTocar: () => _quitar(context, producto),
              ),
            ],
          ),
          bottomNavigationBar: producto.stock == 0
              ? null
              : PieDeAccion(
                  child: BotonPrincipal(
                    texto: 'Vender',
                    icono: Icons.shopping_basket_rounded,
                    alTocar: () =>
                        abrir<void>(context, PantallaVender(inicial: producto)),
                  ),
                ),
        );
      },
    );
  }

  Future<void> _corregir(BuildContext context, Lote? lote) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _HojaLote(productoId: id, lote: lote),
      );
}

class _Fotos extends StatelessWidget {
  const _Fotos(this.producto);
  final Producto producto;

  @override
  Widget build(BuildContext context) {
    final tienda = Ambito.de(context).tienda;
    return SizedBox(
      height: Medida.fotoDetalle * 1.5,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: producto.fotos.length,
        separatorBuilder: (_, _) => const SizedBox(width: Espacio.s),
        itemBuilder: (_, i) => AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Medida.radioTarjeta),
            child: Image.file(
              tienda.archivoFoto(producto.fotos[i]),
              fit: BoxFit.cover,
              semanticLabel: 'Foto de ${producto.nombre}',
              errorBuilder: (_, _, _) =>
                  const ColoredBox(color: Colores.petroleoSuave),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilaLote extends StatelessWidget {
  const _FilaLote(this.lote, {required this.alTocar});
  final Lote lote;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final hoy = Ambito.de(context).tienda.hoy;
    final estado = EtiquetaEstado.vencimiento(lote.vence, hoy);
    return Card(
      child: InkWell(
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.all(Espacio.l),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Espacio.xs,
                  children: [
                    Text(unidades(lote.cantidad), style: Letra.subtitulo),
                    Text(
                      lote.vence == null
                          ? 'Sin fecha de vencimiento'
                          : 'Vencimiento: ${fecha(lote.vence!, hoy: hoy)}',
                      style: Letra.cuerpo,
                    ),
                    if (lote.comprado != null)
                      Text(
                        'Compra: ${fecha(lote.comprado!, hoy: hoy)}',
                        style: Letra.apoyo,
                      ),
                    ?estado,
                    const SizedBox(height: Espacio.xs),
                    Row(
                      spacing: Espacio.s,
                      children: [
                        const Icon(Icons.edit_rounded, color: Colores.petroleo),
                        Flexible(
                          child: Text(
                            'Corregir',
                            style: Letra.boton.copyWith(
                              color: Colores.petroleo,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HojaLote extends StatefulWidget {
  const _HojaLote({required this.productoId, this.lote});
  final int productoId;
  final Lote? lote;

  @override
  State<_HojaLote> createState() => _HojaLoteState();
}

class _HojaLoteState extends State<_HojaLote> {
  final _llave = GlobalKey<FormState>();
  late final _cantidad = TextEditingController(
    text: widget.lote == null ? null : '${widget.lote!.cantidad}',
  );
  late DateTime? _vence = widget.lote?.vence;
  late DateTime? _comprado = widget.lote?.comprado;

  @override
  void dispose() {
    _cantidad.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_llave.currentState!.validate()) return;
    final navegador = Navigator.of(context);
    try {
      await Ambito.de(context).tienda.guardarLote(
        widget.productoId,
        id: widget.lote?.id,
        cantidad: int.parse(_cantidad.text),
        comprado: _comprado,
        vence: _vence,
      );
      navegador.pop();
    } catch (e, s) {
      debugPrint('No se pudo guardar: $e\n$s');
      if (mounted) avisar(context, 'No se pudo guardar. Intenta de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final nuevo = widget.lote == null;
    return Form(
      key: _llave,
      child: Hoja(
        titulo: nuevo ? 'Agregar cantidad' : 'Corregir',
        children: [
          Campo(
            nuevo ? '¿Cuántos llegaron?' : '¿Cuántos hay?',
            ayuda: nuevo ? null : 'Pon 0 si ya no queda ninguno.',
            child: TextFormField(
              controller: _cantidad,
              style: Letra.subtitulo,
              keyboardType: TextInputType.number,
              inputFormatters: soloEnteros,
              validator: (t) => (int.tryParse(t ?? '') ?? -1) < (nuevo ? 1 : 0)
                  ? 'Escribe cuántos'
                  : null,
            ),
          ),
          CampoFecha(
            etiqueta: 'Fecha de vencimiento',
            valor: _vence,
            alCambiar: (f) => setState(() => _vence = f),
          ),
          CampoFecha(
            etiqueta: 'Fecha de compra',
            valor: _comprado,
            futuro: false,
            alCambiar: (f) => setState(() => _comprado = f),
          ),
          BotonPrincipal(
            texto: 'Guardar',
            icono: Icons.check_rounded,
            alTocar: _guardar,
          ),
          BotonSecundario(
            texto: 'Cancelar',
            alTocar: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
