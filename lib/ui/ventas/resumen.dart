import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../componentes/componentes.dart';
import '../tema.dart';

/// Total vendido, separado en efectivo y QR.
class TarjetaResumen extends StatelessWidget {
  const TarjetaResumen({
    super.key,
    required this.titulo,
    required this.resumen,
  });
  final String titulo;
  final Resumen resumen;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(Espacio.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: Letra.cuerpo),
          Text(dinero(resumen.total), style: Letra.cifra),
          const SizedBox(height: Espacio.m),
          const Divider(),
          for (final (pago, monto) in [
            (Pago.efectivo, resumen.efectivo),
            (Pago.qr, resumen.qr),
          ])
            Padding(
              padding: const EdgeInsets.only(top: Espacio.m),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    EtiquetaEstado.pago(pago),
                    Text(dinero(monto), style: Letra.subtitulo),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
