import 'package:material_ui/material_ui.dart';

import '../componentes/componentes.dart';

class PantallaProductos extends StatelessWidget {
  const PantallaProductos({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Productos')),
    body: const EstadoVacio(
      icono: Icons.inventory_2_rounded,
      titulo: 'Todavía no tienes productos',
      texto: 'Aquí estará todo lo que vendes, con su precio y cuánto queda.',
    ),
  );
}
