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
      appBar: AppBar(title: const Text('Mi Tienda')),
      body: Datos(
        leer: () async => (
          await tienda.resumen(),
          await tienda.productos(),
          await tienda.porVencer(),
        ),
        mostrar: (context, datos) {
          final (resumen, productos, porVencer) = datos;
          if (productos.isEmpty && resumen.ventas == 0) {
            return ListView(
              padding: const EdgeInsets.all(Espacio.l),
              children: [
                EstadoVacio(
                  icono: Icons.storefront_rounded,
                  titulo: 'Empieza agregando tu primer producto',
                  texto:
                      'Con el nombre y el precio alcanza. Después podrás '
                      'venderlo y encontrarlo con una foto.',
                  accion: BotonPrincipal(
                    texto: 'Agregar producto',
                    icono: Icons.add_rounded,
                    alTocar: () =>
                        abrir<void>(context, const FormularioProducto()),
                  ),
                ),
                const _MasOpciones(),
              ],
            );
          }
          return ListView(
            padding: const EdgeInsets.all(Espacio.l),
            children: [
              BotonGrande(
                texto: 'Vender',
                detalle: 'Anota lo que te compran',
                icono: Icons.shopping_basket_rounded,
                fondo: Colores.petroleo,
                frente: Colores.superficie,
                alTocar: () => abrir<void>(context, const PantallaVender()),
              ),
              const SizedBox(height: Espacio.m),
              BotonGrande(
                texto: 'Buscar con foto',
                detalle: 'Mira el precio y cuánto queda',
                icono: Icons.photo_camera_rounded,
                fondo: Colores.ambar,
                frente: Colores.tinta,
                alTocar: () => _buscar(context),
              ),
              const SizedBox(height: Espacio.l),
              TarjetaResumen(titulo: 'Hoy vendiste', resumen: resumen),
              ParaRevisar(productos: productos, porVencer: porVencer),
              const _MasOpciones(),
            ],
          );
        },
      ),
    );
  }
}

/// Lo que se usa de vez en cuando, a la vista y con palabras.
class _MasOpciones extends StatelessWidget {
  const _MasOpciones();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const TituloSeccion('Más opciones'),
      FilaOpcion(
        icono: Icons.save_alt_rounded,
        titulo: 'Copia de seguridad',
        detalle: 'Para no perder tus datos si pierdes el celular',
        alTocar: () => abrir<void>(context, const PantallaCopia()),
      ),
      const SizedBox(height: Espacio.s),
      FilaOpcion(
        icono: Icons.help_outline_rounded,
        titulo: 'Ver la guía',
        detalle: 'Cómo se usa la aplicación, en tres pasos',
        alTocar: () => abrir<void>(context, const PantallaGuia()),
      ),
    ],
  );
}
