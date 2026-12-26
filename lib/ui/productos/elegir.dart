import 'package:material_ui/material_ui.dart';

import '../../datos/modelos.dart';
import '../ambito.dart';
import '../componentes/componentes.dart';
import '../tema.dart';

/// Busca un producto por nombre. Devuelve el [Producto] tocado.
class ElegirProducto extends StatefulWidget {
  const ElegirProducto({super.key});

  @override
  State<ElegirProducto> createState() => _ElegirProductoState();
}

class _ElegirProductoState extends State<ElegirProducto> {
  String _buscar = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Elige un producto')),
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
                        ? 'Agrégalos en la pestaña Productos.'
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
