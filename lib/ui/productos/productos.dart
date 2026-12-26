import 'package:material_ui/material_ui.dart';

import '../ambito.dart';
import '../componentes/componentes.dart';
import '../tema.dart';
import 'detalle.dart';
import 'formulario.dart';

class PantallaProductos extends StatefulWidget {
  const PantallaProductos({super.key});

  @override
  State<PantallaProductos> createState() => _PantallaProductosState();
}

class _PantallaProductosState extends State<PantallaProductos> {
  String _buscar = '';

  void _agregar() => abrir<void>(context, const FormularioProducto());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Productos')),
    body: Datos(
      clave: _buscar,
      leer: () => Ambito.de(context).tienda.productos(buscar: _buscar),
      mostrar: (context, lista) {
        if (lista.isEmpty && _buscar.isEmpty) {
          return EstadoVacio(
            icono: Icons.inventory_2_rounded,
            titulo: 'Todavía no tienes productos',
            texto:
                'Aquí estará todo lo que vendes, con su precio y cuánto '
                'queda. Por ejemplo: Arroz, Bs 12,50.',
            accion: BotonPrincipal(
              texto: 'Agregar producto',
              icono: Icons.add_rounded,
              alTocar: () async => _agregar(),
            ),
          );
        }
        return Column(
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
              child: lista.isEmpty
                  ? EstadoVacio(
                      icono: Icons.search_off_rounded,
                      titulo: 'No encontramos "$_buscar"',
                      texto: 'Prueba con otra palabra o agrégalo como nuevo.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        Espacio.l,
                        0,
                        Espacio.l,
                        Espacio.l,
                      ),
                      itemCount: lista.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: Espacio.s),
                      itemBuilder: (context, i) => FilaProducto(
                        lista[i],
                        alTocar: () => abrir<void>(
                          context,
                          DetalleProducto(id: lista[i].id),
                        ),
                      ),
                    ),
            ),
            PieDeAccion(
              child: BotonPrincipal(
                texto: 'Agregar producto',
                icono: Icons.add_rounded,
                alTocar: () async => _agregar(),
              ),
            ),
          ],
        );
      },
    ),
  );
}
