import 'package:material_ui/material_ui.dart';

import '../../datos/modelos.dart';
import '../ambito.dart';
import '../componentes/componentes.dart';
import '../tema.dart';
import 'formulario.dart';

/// Busca un producto por nombre. Devuelve el [Producto] tocado.
class ElegirProducto extends StatefulWidget {
  const ElegirProducto({super.key, this.permitirNuevo = false});

  /// Ofrece crear el producto si todavía no existe.
  final bool permitirNuevo;

  @override
  State<ElegirProducto> createState() => _ElegirProductoState();
}

class _ElegirProductoState extends State<ElegirProducto> {
  String _buscar = '';

  Future<void> _nuevo() async {
    final tienda = Ambito.de(context).tienda;
    final navegador = Navigator.of(context);
    final id = await abrir<int>(context, const FormularioProducto());
    final p = id == null ? null : await tienda.producto(id);
    if (p != null && mounted) navegador.pop(p);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Elige un producto')),
    bottomNavigationBar: widget.permitirNuevo
        ? PieDeAccion(
            child: BotonSecundario(
              texto: 'Es un producto nuevo',
              icono: Icons.add_rounded,
              alTocar: _nuevo,
            ),
          )
        : null,
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Espacio.l,
            0,
            Espacio.l,
            Espacio.m,
          ),
          child: Buscador(alCambiar: (t) => setState(() => _buscar = t)),
        ),
        Expanded(
          child: Datos(
            clave: _buscar,
            leer: () => Ambito.de(context).tienda.productos(buscar: _buscar),
            mostrar: (context, lista) => lista.isEmpty
                ? EstadoVacio(
                    icono: Icons.search_off_rounded,
                    titulo: _buscar.isEmpty
                        ? 'Todavía no tienes productos'
                        : 'No encontramos "$_buscar"',
                    texto: _buscar.isEmpty
                        ? widget.permitirNuevo
                              ? 'Agrega el primero con el botón de abajo.'
                              : 'Agrégalos en la pestaña Productos.'
                        : 'Prueba con otra palabra.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      Espacio.l,
                      0,
                      Espacio.l,
                      Espacio.xl,
                    ),
                    itemCount: lista.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: Espacio.s),
                    itemBuilder: (context, i) => FilaProducto(
                      lista[i],
                      alTocar: () => Navigator.pop<Producto>(context, lista[i]),
                    ),
                  ),
          ),
        ),
      ],
    ),
  );
}
