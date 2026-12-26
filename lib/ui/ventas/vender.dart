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

  @override
  void initState() {
    super.initState();
    final p = widget.inicial;
    if (p != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _agregar(p));
    }
  }

  @override
  void dispose() {
    _control.dispose();
    _lista.dispose();
    super.dispose();
  }

  void _agregar(Producto p) => _poner(p, (_cantidades[p.id] ?? 0) + 1);

  Future<void> _poner(Producto p, int cantidad) async {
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
      if (cantidad > antes && _buscar.isNotEmpty) {
        _control.clear();
        _buscar = '';
      }
    });
    // Al agregar un producto se sube para ver su cantidad.
    if (antes == 0 && _lista.hasClients) _lista.jumpTo(0);
  }

  void _conFoto() => abrir<void>(
    context,
    PantallaBuscar(
      accion: 'Agregar a la venta',
      alElegir: (contexto, p) {
        Navigator.pop(contexto);
        _agregar(p);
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
        final otros = [
          for (final p in todos)
            if (!_cantidades.containsKey(p.id) &&
                palabras.every(normalizar(p.nombre).contains))
              p,
        ];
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
                    if (elegidos.isNotEmpty) ...[
                      const Text('En esta venta', style: Letra.subtitulo),
                      const SizedBox(height: Espacio.s),
                      Card(
                        child: Column(
                          children: [
                            for (final (i, p) in elegidos.indexed) ...[
                              if (i > 0) const Divider(),
                              _Linea(
                                p,
                                cantidad: _cantidades[p.id]!,
                                alCambiar: (n) => _poner(p, n),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: Espacio.xl),
                    ],
                    Text(
                      elegidos.isEmpty ? '¿Qué te compran?' : '¿Algo más?',
                      style: Letra.subtitulo,
                    ),
                    const SizedBox(height: Espacio.s),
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
                    if (otros.isEmpty && _buscar.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(Espacio.l),
                        child: Text(
                          'No encontramos "$_buscar"',
                          style: Letra.cuerpo,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    for (final p in otros)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Espacio.s),
                        child: FilaProducto(
                          p,
                          alTocar: () => _agregar(p),
                          accion: p.stock == 0
                              ? null
                              : const Icon(
                                  Icons.add_circle_rounded,
                                  size: Espacio.xxl,
                                  color: Colores.petroleo,
                                ),
                        ),
                      ),
                  ],
                ),
          bottomNavigationBar: elegidos.isEmpty
              ? null
              : PieDeAccion(
                  child: BotonPrincipal(
                    texto: 'Cobrar ${dinero(total)}',
                    icono: Icons.arrow_forward_rounded,
                    alTocar: () => abrir<void>(
                      context,
                      PantallaCobrar(
                        total: total,
                        cantidades: Map.of(_cantidades),
                      ),
                    ),
                  ),
                ),
        );
      },
    ),
  );
}

class _Linea extends StatelessWidget {
  const _Linea(
    this.producto, {
    required this.cantidad,
    required this.alCambiar,
  });
  final Producto producto;
  final int cantidad;
  final ValueChanged<int> alCambiar;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Espacio.m),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(producto.nombre, style: Letra.subtitulo),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Espacio.m,
          children: [
            Text(dinero(producto.precio * cantidad), style: Letra.cuerpo),
            SelectorCantidad(
              cantidad: cantidad,
              minimo: 0,
              maximo: producto.stock,
              de: producto.nombre,
              alCambiar: alCambiar,
            ),
          ],
        ),
      ],
    ),
  );
}
