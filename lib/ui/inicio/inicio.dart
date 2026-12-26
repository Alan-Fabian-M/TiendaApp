import 'package:material_ui/material_ui.dart';

import '../ambito.dart';
import '../buscar/buscar.dart';
import '../componentes/componentes.dart';
import '../copia.dart';
import '../guia.dart';
import '../productos/formulario.dart';
import '../tema.dart';
import '../ventas/resumen.dart';
import '../ventas/vender.dart';
import 'revisar.dart';

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  void _buscar(BuildContext context) => abrir<void>(
    context,
    PantallaBuscar(
      accion: 'Vender este',
      alElegir: (contexto, p) => Navigator.pushReplacement(
        contexto,
        MaterialPageRoute<void>(builder: (_) => PantallaVender(inicial: p)),
      ).ignore(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tienda = Ambito.de(context).tienda;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Tienda'),
        actions: [
          PopupMenuButton<Widget>(
            tooltip: 'Más opciones',
            onSelected: (pantalla) => abrir<void>(context, pantalla),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: PantallaGuia(),
                child: Text('Ver la guía', style: Letra.cuerpo),
              ),
              PopupMenuItem(
                value: PantallaCopia(),
                child: Text('Copia de seguridad', style: Letra.cuerpo),
              ),
            ],
          ),
        ],
      ),
      body: Datos(
        leer: () async => (
          await tienda.resumen(),
          await tienda.productos(),
          await tienda.porVencer(),
        ),
        mostrar: (context, datos) {
          final (resumen, productos, porVencer) = datos;
          if (productos.isEmpty && resumen.ventas == 0) {
            return EstadoVacio(
              icono: Icons.storefront_rounded,
              titulo: 'Empieza agregando tu primer producto',
              texto:
                  'Con el nombre y el precio alcanza. Después podrás '
                  'venderlo y encontrarlo con una foto.',
              accion: BotonPrincipal(
                texto: 'Agregar producto',
                icono: Icons.add_rounded,
                alTocar: () => abrir<void>(context, const FormularioProducto()),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(Espacio.l),
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Espacio.m,
                  children: [
                    Expanded(
                      child: BotonGrande(
                        texto: 'Vender',
                        icono: Icons.shopping_basket_rounded,
                        fondo: Colores.petroleo,
                        frente: Colores.superficie,
                        alTocar: () =>
                            abrir<void>(context, const PantallaVender()),
                      ),
                    ),
                    Expanded(
                      child: BotonGrande(
                        texto: 'Buscar con foto',
                        icono: Icons.photo_camera_rounded,
                        fondo: Colores.ambar,
                        frente: Colores.tinta,
                        alTocar: () => _buscar(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Espacio.l),
              TarjetaResumen(titulo: 'Hoy vendiste', resumen: resumen),
              const SizedBox(height: Espacio.xl),
              ParaRevisar(productos: productos, porVencer: porVencer),
            ],
          );
        },
      ),
    );
  }
}
