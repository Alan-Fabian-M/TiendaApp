import 'package:material_ui/material_ui.dart';

import '../buscar/buscar.dart';
import '../componentes/componentes.dart';
import '../productos/detalle.dart';
import '../tema.dart';

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mi Tienda')),
    body: ListView(
      padding: const EdgeInsets.all(Espacio.l),
      children: [
        BotonGrande(
          texto: 'Buscar con foto',
          icono: Icons.photo_camera_rounded,
          fondo: Colores.ambar,
          frente: Colores.tinta,
          alTocar: () => abrir<void>(
            context,
            PantallaBuscar(
              accion: 'Ver producto',
              alElegir: (context, p) =>
                  abrir<void>(context, DetalleProducto(id: p.id)),
            ),
          ),
        ),
      ],
    ),
  );
}
