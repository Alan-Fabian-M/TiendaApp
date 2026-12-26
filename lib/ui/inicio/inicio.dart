import 'package:material_ui/material_ui.dart';

import '../componentes/componentes.dart';

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mi Tienda')),
    body: const EstadoVacio(
      icono: Icons.storefront_rounded,
      titulo: 'Tu tienda, en orden',
      texto: 'Aquí verás lo que vendiste hoy y lo que hay que revisar.',
    ),
  );
}
