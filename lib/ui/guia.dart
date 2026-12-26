import 'package:material_ui/material_ui.dart';

import 'ambito.dart';
import 'componentes/componentes.dart';
import 'tema.dart';

const _clave = 'guia_vista';

/// Abre la guía la primera vez que se usa la aplicación.
Future<void> mostrarGuiaSiEsNueva(BuildContext context) async {
  final tienda = Ambito.de(context).tienda;
  if (await tienda.ajuste(_clave) != null) return;
  await tienda.guardarAjuste(_clave, 'si');
  if (context.mounted) await abrir<void>(context, const PantallaGuia());
}

/// Tres pasos para empezar.
class PantallaGuia extends StatefulWidget {
  const PantallaGuia({super.key});

  @override
  State<PantallaGuia> createState() => _PantallaGuiaState();
}

class _PantallaGuiaState extends State<PantallaGuia> {
  static const _pasos = [
    (
      icono: Icons.inventory_2_rounded,
      fondo: Colores.petroleoSuave,
      titulo: 'Agrega tus productos',
      texto:
          'Tómale una foto, escribe el nombre y el precio. Si le pones cuántos '
          'tienes y cuándo vence, te aviso a tiempo.',
    ),
    (
      icono: Icons.shopping_basket_rounded,
      fondo: Colores.petroleoSuave,
      titulo: 'Anota cada venta',
      texto:
          'Toca «Vender», elige los productos y di si te pagaron con QR o en '
          'efectivo. Lo que te queda se descuenta solo.',
    ),
    (
      icono: Icons.photo_camera_rounded,
      fondo: Colores.ambar,
      titulo: '¿No recuerdas el precio?',
      texto:
          'Toca «Buscar con foto» y apunta al producto: verás cuánto cuesta y '
          'cuántos quedan. Con fotos de varios lados lo reconoce mejor.',
    ),
  ];
  int _actual = 0;

  @override
  Widget build(BuildContext context) {
    final paso = _pasos[_actual];
    final ultimo = _actual == _pasos.length - 1;
    return PopScope(
      canPop: _actual == 0,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) setState(() => _actual--);
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text('Paso ${_actual + 1} de ${_pasos.length}'),
          actions: [
            if (!ultimo)
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Saltar'),
              ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            key: ValueKey(_actual),
            padding: const EdgeInsets.all(Espacio.xl),
            child: Column(
              spacing: Espacio.l,
              children: [
                CircleAvatar(
                  radius: Medida.fotoDetalle / 2,
                  backgroundColor: paso.fondo,
                  child: Icon(
                    paso.icono,
                    size: Medida.toque,
                    color: Colores.tinta,
                  ),
                ),
                Text(
                  paso.titulo,
                  style: Letra.titulo,
                  textAlign: TextAlign.center,
                ),
                Text(
                  paso.texto,
                  style: Letra.cuerpo,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Espacio.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BotonPrincipal(
                  texto: ultimo ? 'Empezar' : 'Siguiente',
                  alTocar: () async => ultimo
                      ? Navigator.pop(context)
                      : setState(() => _actual++),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
