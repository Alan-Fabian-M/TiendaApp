import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../ambito.dart';
import '../componentes/componentes.dart';
import '../tema.dart';
import 'formulario.dart';

class PantallaCompras extends StatelessWidget {
  const PantallaCompras({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Compras')),
    body: Datos(
      leer: () => Ambito.de(context).tienda.compras(),
      mostrar: (context, compras) {
        final nueva = BotonPrincipal(
          texto: 'Nueva compra',
          icono: Icons.add_rounded,
          alTocar: () => abrir<void>(context, const FormularioCompra()),
        );
        if (compras.isEmpty) {
          return EstadoVacio(
            icono: Icons.local_shipping_rounded,
            titulo: 'Todavía no hay compras',
            texto:
                'Anota aquí lo que pides a tus proveedores. Cuando llegue, '
                'se suma solo a lo que tienes.',
            accion: nueva,
          );
        }
        final porLlegar = [
          for (final c in compras)
            if (c.estado == EstadoCompra.pedida) c,
        ];
        final pasadas = [
          for (final c in compras)
            if (c.estado != EstadoCompra.pedida) c,
        ];
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Espacio.l,
                  0,
                  Espacio.l,
                  Espacio.l,
                ),
                children: [
                  for (final (titulo, lista) in [
                    ('Por llegar', porLlegar),
                    ('Anteriores', pasadas),
                  ])
                    if (lista.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: Espacio.s,
                        ),
                        child: Text(titulo, style: Letra.subtitulo),
                      ),
                      for (final c in lista)
                        Padding(
                          padding: const EdgeInsets.only(bottom: Espacio.s),
                          child: _TarjetaCompra(c),
                        ),
                    ],
                ],
              ),
            ),
            PieDeAccion(child: nueva),
          ],
        );
      },
    ),
  );
}

class _TarjetaCompra extends StatelessWidget {
  const _TarjetaCompra(this.compra);
  final Compra compra;

  Future<void> _cancelar(BuildContext context) async {
    final tienda = Ambito.de(context).tienda;
    if (await confirmar(
      context,
      titulo: '¿Cancelar este pedido?',
      consecuencia: 'No se suma nada a lo que tienes y no se puede deshacer.',
      hacer: 'Cancelar pedido',
    )) {
      await tienda.cancelarCompra(compra.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hoy = Ambito.de(context).tienda.hoy;
    final c = compra;
    final total = c.total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Espacio.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Espacio.s,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Espacio.m,
              runSpacing: Espacio.xs,
              children: [
                Text(
                  c.proveedor ?? unidades(c.unidades),
                  style: Letra.subtitulo,
                ),
                switch (c.estado) {
                  EstadoCompra.pedida => const EtiquetaEstado(
                    'Por llegar',
                    Icons.schedule_rounded,
                    Tono.aviso,
                  ),
                  EstadoCompra.recibida => const EtiquetaEstado(
                    'Recibida',
                    Icons.check_rounded,
                    Tono.bien,
                  ),
                  EstadoCompra.cancelada => const EtiquetaEstado(
                    'Cancelada',
                    Icons.block_rounded,
                    Tono.peligro,
                  ),
                },
              ],
            ),
            Text(switch (c.estado) {
              EstadoCompra.recibida => 'Llegó: ${fecha(c.recibida!, hoy: hoy)}',
              _ => 'Pedido: ${fecha(c.creada, hoy: hoy)}',
            }, style: Letra.apoyo),
            for (final l in c.lineas)
              Text('${l.cantidad} × ${l.nombre}', style: Letra.cuerpo),
            if (total != null)
              Text('Costo: ${dinero(total)}', style: Letra.cuerpo),
            if (c.estado == EstadoCompra.pedida) ...[
              const SizedBox(height: Espacio.xs),
              BotonPrincipal(
                texto: 'Llegó el pedido',
                icono: Icons.check_rounded,
                alTocar: () =>
                    abrir<void>(context, FormularioCompra(recibir: c)),
              ),
              TextButton(
                onPressed: () => _cancelar(context),
                style: TextButton.styleFrom(foregroundColor: Colores.peligro),
                child: const Text('Cancelar pedido'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
