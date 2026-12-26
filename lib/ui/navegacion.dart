import 'package:material_ui/material_ui.dart';

import 'compras/compras.dart';
import 'guia.dart';
import 'inicio/inicio.dart';
import 'productos/productos.dart';
import 'ventas/ventas.dart';

/// Las cuatro pestañas. Cada una conserva su posición al cambiar.
class Navegacion extends StatefulWidget {
  const Navegacion({super.key});

  @override
  State<Navegacion> createState() => _NavegacionState();
}

class _NavegacionState extends State<Navegacion> {
  int _actual = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => mostrarGuiaSiEsNueva(context),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // Volver desde otra pestaña lleva a Inicio antes de salir.
    canPop: _actual == 0,
    onPopInvokedWithResult: (salio, _) {
      if (!salio) setState(() => _actual = 0);
    },
    child: Scaffold(
      body: IndexedStack(
        index: _actual,
        children: const [
          PantallaInicio(),
          PantallaProductos(),
          PantallaCompras(),
          PantallaVentas(),
        ],
      ),
      // Más grande, «Productos» no entra en su cuarto de pantalla.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: NavigationBar(
          selectedIndex: _actual,
          onDestinationSelected: (i) => setState(() => _actual = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_rounded),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_rounded),
              label: 'Productos',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_shipping_rounded),
              label: 'Compras',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_rounded),
              label: 'Ventas',
            ),
          ],
        ),
      ),
    ),
  );
}
