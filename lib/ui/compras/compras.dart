import 'package:material_ui/material_ui.dart';

import '../componentes/componentes.dart';

class PantallaCompras extends StatelessWidget {
  const PantallaCompras({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Compras')),
    body: const EstadoVacio(
      icono: Icons.local_shipping_rounded,
      titulo: 'Todavía no hay compras',
      texto: 'Anota aquí lo que pides a tus proveedores.',
    ),
  );
}
