import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../ambito.dart';
import '../componentes/componentes.dart';
import '../tema.dart';
import 'resumen.dart';
import 'vender.dart';

class PantallaVentas extends StatefulWidget {
  const PantallaVentas({super.key});

  @override
  State<PantallaVentas> createState() => _PantallaVentasState();
}

class _PantallaVentasState extends State<PantallaVentas> {
  int _dias = 1;

  static const _periodos = [
    (1, 'Hoy', 'Hoy vendiste'),
    (7, '7 días', 'En 7 días vendiste'),
    (30, '30 días', 'En 30 días vendiste'),
  ];

  @override
  Widget build(BuildContext context) {
    final tienda = Ambito.de(context).tienda;
    return Scaffold(
      appBar: AppBar(title: const Text('Ventas')),
      body: Datos(
        clave: _dias,
        leer: () async => (
          await tienda.resumen(dias: _dias),
          await tienda.ventas(dias: _dias),
        ),
        mostrar: (context, datos) {
          final (resumen, ventas) = datos;
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              Espacio.l,
              0,
              Espacio.l,
              Espacio.l,
            ),
            children: [
              Wrap(
                spacing: Espacio.s,
                runSpacing: Espacio.s,
                children: [
                  for (final (dias, texto, _) in _periodos)
                    ChoiceChip(
                      label: Text(
                        texto,
                        style: Letra.boton.copyWith(
                          color: _dias == dias
                              ? Colores.superficie
                              : Colores.petroleo,
                        ),
                      ),
                      selected: _dias == dias,
                      onSelected: (_) => setState(() => _dias = dias),
                    ),
                ],
              ),
              const SizedBox(height: Espacio.m),
              TarjetaResumen(
                titulo: _periodos.firstWhere((p) => p.$1 == _dias).$3,
                resumen: resumen,
              ),
              const SizedBox(height: Espacio.l),
              if (ventas.isEmpty)
                EstadoVacio(
                  icono: Icons.receipt_long_rounded,
                  titulo: 'Todavía no hay ventas',
                  texto: 'Cada venta que guardes aparecerá aquí.',
                  accion: BotonPrincipal(
                    texto: 'Vender',
                    icono: Icons.shopping_basket_rounded,
                    alTocar: () => abrir<void>(context, const PantallaVender()),
                  ),
                ),
              ..._porDia(context, ventas, tienda.hoy),
            ],
          );
        },
      ),
    );
  }

  Iterable<Widget> _porDia(
    BuildContext context,
    List<Venta> ventas,
    DateTime hoy,
  ) sync* {
    DateTime? dia;
    for (final v in ventas) {
      if (soloDia(v.momento) != dia) {
        dia = soloDia(v.momento);
        yield Padding(
          padding: const EdgeInsets.symmetric(vertical: Espacio.s),
          child: Text(fecha(dia, hoy: hoy), style: Letra.titulo),
        );
      }
      yield Padding(
        padding: const EdgeInsets.only(bottom: Espacio.s),
        child: _FilaVenta(
          v,
          alTocar: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (_) => _HojaVenta(v),
          ),
        ),
      );
    }
  }
}

const _tachado = TextStyle(decoration: TextDecoration.lineThrough);

class _FilaVenta extends StatelessWidget {
  const _FilaVenta(this.venta, {required this.alTocar});
  final Venta venta;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: alTocar,
      child: Padding(
        padding: const EdgeInsets.all(Espacio.l),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Espacio.xs,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: Espacio.m,
                    children: [
                      Text(
                        dinero(venta.total),
                        style: Letra.precio.merge(
                          venta.anulada ? _tachado : null,
                        ),
                      ),
                      venta.anulada
                          ? const _Anulada()
                          : EtiquetaEstado.pago(venta.pago),
                    ],
                  ),
                  Text(
                    '${hora(venta.momento)} · '
                    '${venta.lineas.map((l) => '${l.cantidad} ${l.nombre}').join(', ')}',
                    style: Letra.cuerpo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colores.tintaSuave),
          ],
        ),
      ),
    ),
  );
}

class _Anulada extends StatelessWidget {
  const _Anulada();

  @override
  Widget build(BuildContext context) =>
      const EtiquetaEstado('Anulada', Icons.block_rounded, Tono.peligro);
}

/// Pregunta y anula. Devuelve si se anuló.
Future<bool> confirmarAnular(BuildContext context, int id, int total) async {
  final tienda = Ambito.de(context).tienda;
  if (!await confirmar(
    context,
    titulo: '¿Anular esta venta?',
    consecuencia:
        'Los productos vuelven a lo que tienes y ${dinero(total)} dejan de '
        'sumar en tus ventas.',
    hacer: 'Anular venta',
  )) {
    return false;
  }
  await tienda.anularVenta(id);
  if (context.mounted) avisar(context, 'Venta anulada');
  return true;
}

class _HojaVenta extends StatelessWidget {
  const _HojaVenta(this.venta);
  final Venta venta;

  Future<void> _anular(BuildContext context) async {
    final navegador = Navigator.of(context);
    if (await confirmarAnular(context, venta.id, venta.total)) navegador.pop();
  }

  @override
  Widget build(BuildContext context) => Hoja(
    titulo: 'Venta',
    children: [
      Cifra(venta.total),
      Wrap(
        spacing: Espacio.s,
        runSpacing: Espacio.s,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          EtiquetaEstado.pago(venta.pago),
          if (venta.anulada) const _Anulada(),
          Text(
            '${fecha(venta.momento, hoy: Ambito.de(context).tienda.hoy)}, '
            '${hora(venta.momento)}',
            style: Letra.apoyo,
          ),
        ],
      ),
      const Divider(),
      for (final l in venta.lineas)
        Row(
          spacing: Espacio.m,
          children: [
            Expanded(
              child: Text('${l.cantidad} × ${l.nombre}', style: Letra.cuerpo),
            ),
            Text(dinero(l.subtotal), style: Letra.cuerpo),
          ],
        ),
      const SizedBox(height: Espacio.s),
      if (!venta.anulada)
        BotonSecundario(
          texto: 'Anular venta',
          icono: Icons.undo_rounded,
          color: Colores.peligro,
          alTocar: () => _anular(context),
        ),
      BotonSecundario(texto: 'Cerrar', alTocar: () => Navigator.pop(context)),
    ],
  );
}
