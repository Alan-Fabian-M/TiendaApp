import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../ambito.dart';
import '../buscar/buscar.dart';
import '../componentes/componentes.dart';
import '../tema.dart';
import 'cobrar.dart';

/// Elegir productos y cantidades. [inicial] ya viene agregado.
class PantallaVender extends StatefulWidget {
  const PantallaVender({super.key, this.inicial});
  final Producto? inicial;

  @override
  State<PantallaVender> createState() => _PantallaVenderState();
}

class _PantallaVenderState extends State<PantallaVender> {
  final _control = TextEditingController();
  final _lista = ScrollController();
  final Map<int, int> _cantidades = {};
  String _buscar = '';

  /// Los que van arriba de la lista, el último agregado primero.
  final List<int> _primeros = [];

  @override
  void initState() {
    super.initState();
    final p = widget.inicial;
    if (p != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _traer(p));
    }
  }

  @override
  void dispose() {
    _control.dispose();
    _lista.dispose();
    super.dispose();
  }

  /// Agrega uno y lo deja primero en la lista, a la vista: se llegó a él con
  /// la búsqueda, una foto u otra pantalla.
  Future<void> _traer(Producto p) async {
    await _poner(context, p, (_cantidades[p.id] ?? 0) + 1);
    if (!mounted || !_cantidades.containsKey(p.id)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _primeros
        ..remove(p.id)
        ..insert(0, p.id);
      _control.clear();
      _buscar = '';
    });
    if (_lista.hasClients) _lista.jumpTo(0);
  }

  /// Cambia cuántos se llevan. [context] es el de la pantalla que lo pide.
  Future<void> _poner(BuildContext context, Producto p, int cantidad) async {
    if (cantidad > p.stock) {
      avisar(
        context,
        p.stock == 0
            ? 'No queda ${p.nombre}. Agrega cantidad en Productos.'
            : 'Solo quedan ${p.stock} de ${p.nombre}.',
      );
      return;
    }
    final vigentes = p.stock - p.vencidas;
    final antes = _cantidades[p.id] ?? 0;
    if (cantidad > vigentes && antes <= vigentes && cantidad > antes) {
      if (!await confirmar(
        context,
        titulo: '${p.nombre} está vencido',
        consecuencia: vigentes == 0
            ? 'Todo lo que queda ya venció.'
            : 'Solo $vigentes no están vencidos. El resto ya venció.',
        hacer: 'Agregar igual',
      )) {
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      if (cantidad == 0) {
        _cantidades.remove(p.id);
      } else {
        _cantidades[p.id] = cantidad;
      }
    });
  }

  void _conFoto() => abrir<void>(
    context,
    PantallaBuscar(
      accion: 'Agregar a la venta',
      alElegir: (contexto, p) {
        Navigator.pop(contexto);
        _traer(p);
      },
    ),
  );

  @override
  Widget build(BuildContext context) => CuidarCambios(
    hayCambios: _cantidades.isNotEmpty,
    child: Datos(
      leer: () => Ambito.de(context).tienda.productos(),
      mostrar: (context, todos) {
        final elegidos = [
          for (final id in _cantidades.keys) ...todos.where((p) => p.id == id),
        ];
        final total = elegidos.fold(
          0,
          (s, p) => s + p.precio * _cantidades[p.id]!,
        );
        final palabras = normalizar(_buscar).split(' ');
        final unidadesElegidas = _cantidades.values.fold(0, (s, n) => s + n);
        final visibles = [
          for (final id in _primeros) ...todos.where((p) => p.id == id),
          ...todos.where((p) => !_primeros.contains(p.id)),
        ].where((p) => palabras.every(normalizar(p.nombre).contains)).toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Vender')),
          body: todos.isEmpty
              ? const EstadoVacio(
                  icono: Icons.inventory_2_rounded,
                  titulo: 'Todavía no tienes productos',
                  texto: 'Agrégalos en la pestaña Productos para venderlos.',
                )
              : ListView(
                  controller: _lista,
                  padding: const EdgeInsets.fromLTRB(
                    Espacio.l,
                    0,
                    Espacio.l,
                    Espacio.l,
                  ),
                  children: [
                    const Text(
                      'Toca cada producto que te compran.',
                      style: Letra.cuerpo,
                    ),
                    const SizedBox(height: Espacio.m),
                    BotonSecundario(
                      texto: 'Buscar con foto',
                      icono: Icons.photo_camera_rounded,
                      alTocar: _conFoto,
                    ),
                    const SizedBox(height: Espacio.s),
                    Buscador(
                      control: _control,
                      alCambiar: (t) => setState(() => _buscar = t),
                    ),
                    const SizedBox(height: Espacio.s),
                    if (visibles.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(Espacio.l),
                        child: Text(
                          'No encontramos "$_buscar"',
                          style: Letra.cuerpo,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    for (final p in visibles)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Espacio.m),
                        child: _fila(p, _cantidades[p.id] ?? 0),
                      ),
                  ],
                ),
          bottomNavigationBar: elegidos.isEmpty
              ? null
              : PieDeAccion(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Espacio.s,
                    children: [
                      Text(
                        'Llevan ${unidades(unidadesElegidas)}',
                        style: Letra.cuerpo,
                      ),
                      BotonPrincipal(
                        texto: 'Cobrar ${dinero(total)}',
                        icono: Icons.arrow_forward_rounded,
                        alTocar: () => abrir<void>(
                          context,
                          PantallaCobrar(
                            productos: elegidos,
                            cantidades: _cantidades,
                            alCambiar: _poner,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    ),
  );

  Widget _fila(Producto p, int cantidad) => FilaProducto(
    p,
    elegido: cantidad > 0,
    alTocar: cantidad > 0
        ? null
        : _buscar.isEmpty
        ? () => _poner(context, p, 1)
        : () => _traer(p),
    accion: cantidad > 0 || p.stock == 0
        ? null
        : const Icon(
            Icons.add_circle_rounded,
            size: Medida.icono,
            color: Colores.petroleo,
          ),
    abajo: cantidad == 0
        ? null
        : CantidadElegida(
            p,
            cantidad: cantidad,
            alCambiar: (n) => _poner(context, p, n),
          ),
  );
}

/// Cuántos se llevan de un producto y cuánto suman.
class CantidadElegida extends StatelessWidget {
  const CantidadElegida(
    this.producto, {
    super.key,
    required this.cantidad,
    required this.alCambiar,
  });
  final Producto producto;
  final int cantidad;
  final ValueChanged<int> alCambiar;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: Espacio.m,
    children: [
      SelectorCantidad(
        cantidad: cantidad,
        minimo: 0,
        maximo: producto.stock,
        de: producto.nombre,
        alCambiar: alCambiar,
      ),
      Text(dinero(producto.precio * cantidad), style: Letra.precio),
    ],
  );
}
