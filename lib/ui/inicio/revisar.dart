import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../ambito.dart';
import '../componentes/componentes.dart';
import '../productos/detalle.dart';
import '../tema.dart';

/// Lo que necesita atención: primero lo que vence, luego lo que queda poco.
class ParaRevisar extends StatelessWidget {
  const ParaRevisar({
    super.key,
    required this.productos,
    required this.porVencer,
    this.maximo = 5,
  });
  final List<Producto> productos;
  final List<PorVencer> porVencer;
  final int? maximo;

  @override
  Widget build(BuildContext context) {
    final hoy = Ambito.de(context).tienda.hoy;
    final bajos = productos.where((p) => p.stockBajo).toList()
      ..sort((a, b) => a.stock.compareTo(b.stock));
    final filas = [
      for (final v in porVencer)
        _Fila(
          id: v.productoId,
          nombre: v.nombre,
          detalle: unidades(v.cantidad),
          estado: EtiquetaEstado.vencimiento(v.vence, hoy)!,
        ),
      for (final p in bajos)
        _Fila(
          id: p.id,
          nombre: p.nombre,
          estado: EtiquetaEstado(
            quedan(p.stock),
            Icons.warning_amber_rounded,
            p.stock == 0 ? Tono.peligro : Tono.aviso,
          ),
        ),
    ];
    final visibles = maximo == null ? filas : filas.take(maximo!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espacio.s,
      children: [
        if (maximo != null) const Text('Para revisar', style: Letra.subtitulo),
        if (filas.isEmpty)
          const Row(
            spacing: Espacio.s,
            children: [
              Icon(Icons.check_circle_rounded, color: Colores.efectivo),
              Expanded(
                child: Text(
                  'Todo en orden: nada por vencer ni por acabarse.',
                  style: Letra.cuerpo,
                ),
              ),
            ],
          )
        else ...[
          const _OfrecerAvisos(),
          ...visibles,
          if (visibles.length < filas.length)
            BotonSecundario(
              texto: 'Ver todo (${filas.length})',
              alTocar: () => abrir<void>(context, const _PantallaRevisar()),
            ),
        ],
      ],
    );
  }
}

class _PantallaRevisar extends StatelessWidget {
  const _PantallaRevisar();

  @override
  Widget build(BuildContext context) {
    final tienda = Ambito.de(context).tienda;
    return Scaffold(
      appBar: AppBar(title: const Text('Para revisar')),
      body: Datos(
        leer: () async => (await tienda.productos(), await tienda.porVencer()),
        mostrar: (context, datos) => ListView(
          padding: const EdgeInsets.all(Espacio.l),
          children: [
            ParaRevisar(productos: datos.$1, porVencer: datos.$2, maximo: null),
          ],
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({
    required this.id,
    required this.nombre,
    required this.estado,
    this.detalle,
  });
  final int id;
  final String nombre;
  final String? detalle;
  final EtiquetaEstado estado;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: () => abrir<void>(context, DetalleProducto(id: id)),
      child: Padding(
        padding: const EdgeInsets.all(Espacio.l),
        child: Row(
          spacing: Espacio.s,
          children: [
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: Espacio.m,
                runSpacing: Espacio.xs,
                children: [
                  Text(
                    detalle == null ? nombre : '$nombre · $detalle',
                    style: Letra.cuerpo,
                  ),
                  estado,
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

/// Ofrece las notificaciones una vez, sin interrumpir.
class _OfrecerAvisos extends StatefulWidget {
  const _OfrecerAvisos();

  @override
  State<_OfrecerAvisos> createState() => _OfrecerAvisosState();
}

class _OfrecerAvisosState extends State<_OfrecerAvisos> {
  static const _clave = 'avisos_respondido';
  bool _ofrecer = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _revisar());
  }

  Future<void> _revisar() async {
    final Ambito(:tienda, :avisos) = Ambito.de(context);
    final ofrecer =
        await tienda.ajuste(_clave) == null && !await avisos.permitidos();
    if (mounted) setState(() => _ofrecer = ofrecer);
  }

  Future<void> _responder({required bool si}) async {
    final Ambito(:tienda, :avisos) = Ambito.de(context);
    if (si) await avisos.pedirPermiso();
    await tienda.guardarAjuste(_clave, 'si');
    if (mounted) setState(() => _ofrecer = false);
  }

  @override
  Widget build(BuildContext context) => !_ofrecer
      ? const SizedBox.shrink()
      : Card(
          color: Colores.petroleoSuave,
          child: Padding(
            padding: const EdgeInsets.all(Espacio.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Espacio.s,
              children: [
                const Text('¿Te aviso en el celular?', style: Letra.subtitulo),
                const Text(
                  'Cuando algo esté por vencer o quede poco.',
                  style: Letra.cuerpo,
                ),
                BotonPrincipal(
                  texto: 'Sí, avísame',
                  icono: Icons.notifications_active_rounded,
                  alTocar: () => _responder(si: true),
                ),
                TextButton(
                  onPressed: () => _responder(si: false),
                  child: const Text('Ahora no'),
                ),
              ],
            ),
          ),
        );
}
