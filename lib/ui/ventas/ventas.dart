import 'package:material_ui/material_ui.dart';

import '../componentes/componentes.dart';

class PantallaVentas extends StatelessWidget {
  const PantallaVentas({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ventas')),
    body: const EstadoVacio(
      icono: Icons.receipt_long_rounded,
      titulo: 'Todavía no hay ventas',
      texto: 'Aquí verás lo que vendes cada día.',
    ),
  );
}
