import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../ambito.dart';
import '../componentes/componentes.dart';
import '../tema.dart';
import 'vender.dart';
import 'ventas.dart' show confirmarAnular;

class PantallaCobrar extends StatefulWidget {
  const PantallaCobrar({
    super.key,
    required this.productos,
    required this.cantidades,
    required this.alCambiar,
  });
  final List<Producto> productos;

  /// La misma cuenta de la pantalla Vender: se corrige en cualquiera de las dos.
  final Map<int, int> cantidades;
  final Future<void> Function(BuildContext, Producto, int) alCambiar;

  @override
  State<PantallaCobrar> createState() => _PantallaCobrarState();
}

class _PantallaCobrarState extends State<PantallaCobrar> {
  bool _guardando = false;

  int get _total => widget.productos.fold(
    0,
    (s, p) => s + p.precio * (widget.cantidades[p.id] ?? 0),
  );

  Future<void> _cambiar(Producto p, int n) async {
    if (_guardando) return;
    await widget.alCambiar(context, p, n);
    if (!mounted) return;
    if (widget.cantidades.isEmpty) return Navigator.pop(context);
    setState(() {});
  }

  Future<void> _cobrar(Pago pago) async {
    if (_guardando) return;
    final navegador = Navigator.of(context);
    final Ambito(:tienda, :avisos) = Ambito.de(context);
    setState(() => _guardando = true);
    try {
      if (pago == Pago.qr && !await _llegoElPago()) return;
      final r = await tienda.vender(Map.of(widget.cantidades), pago);
      // La venta ya está guardada: si el aviso falla, no se dice que falló.
      avisos.stockBajo(r.quedaronBajos).ignore();
      navegador.pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => VentaGuardada(resultado: r, pago: pago),
        ),
        (ruta) => ruta.isFirst,
      );
    } on StockInsuficiente catch (e) {
      if (mounted) {
        avisar(context, 'Solo quedan ${e.disponible} de ${e.nombre}.');
      }
    } catch (e, s) {
      debugPrint('No se pudo vender: $e\n$s');
      if (mounted) {
        avisar(context, 'No se guardó la venta. Intenta de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<bool> _llegoElPago() => confirmar(
    context,
    titulo: '¿Ya llegó el pago?',
    consecuencia:
        'Mira en la aplicación de tu banco que hayan llegado '
        '${dinero(_total)}.',
    hacer: 'Sí, ya llegó',
    volver: 'Todavía no',
    color: Colores.qr,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cobrar')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Espacio.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Total a cobrar',
              style: Letra.cuerpo,
              textAlign: TextAlign.center,
            ),
            Cifra(_total, centrada: true),
            const SizedBox(height: Espacio.xl),
            const Text(
              '¿Cómo te pagaron?',
              style: Letra.titulo,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Espacio.l),
            BotonGrande(
              texto: 'Efectivo',
              detalle: 'Billetes y monedas',
              icono: Icons.payments_rounded,
              fondo: Colores.efectivo,
              frente: Colores.superficie,
              alTocar: () => _cobrar(Pago.efectivo),
            ),
            const SizedBox(height: Espacio.m),
            BotonGrande(
              texto: 'QR',
              detalle: 'Te pagan con el celular',
              icono: Icons.qr_code_2_rounded,
              fondo: Colores.qr,
              frente: Colores.superficie,
              alTocar: () => _cobrar(Pago.qr),
            ),
            const TituloSeccion('Lo que se llevan'),
            for (final p in widget.productos)
              if (widget.cantidades[p.id] case final n?)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espacio.s),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(Espacio.m),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: Espacio.s,
                        children: [
                          Text(p.nombre, style: Letra.subtitulo),
                          CantidadElegida(
                            p,
                            cantidad: n,
                            alCambiar: (n) => _cambiar(p, n),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    ),
  );
}

class VentaGuardada extends StatelessWidget {
  const VentaGuardada({super.key, required this.resultado, required this.pago});
  final ResultadoVenta resultado;
  final Pago pago;

  Future<void> _anular(BuildContext context) async {
    final navegador = Navigator.of(context);
    if (await confirmarAnular(context, resultado.id, resultado.total)) {
      navegador.pop();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Espacio.l),
          child: Column(
            children: [
              const CircleAvatar(
                radius: Espacio.xxl + Espacio.s,
                backgroundColor: Colores.efectivoSuave,
                child: Icon(
                  Icons.check_rounded,
                  size: Espacio.xxl + Espacio.s,
                  color: Colores.efectivo,
                ),
              ),
              const SizedBox(height: Espacio.l),
              const Text('Venta guardada', style: Letra.titulo),
              Cifra(resultado.total),
              const SizedBox(height: Espacio.s),
              EtiquetaEstado.pago(pago),
              for (final p in resultado.quedaronBajos) ...[
                const SizedBox(height: Espacio.l),
                EtiquetaEstado(
                  p.stock == 0
                      ? 'Se acabó ${p.nombre}'
                      : '${quedan(p.stock)} de ${p.nombre}. Compra más pronto',
                  Icons.warning_amber_rounded,
                  Tono.aviso,
                ),
              ],
              const SizedBox(height: Espacio.xxl),
              BotonPrincipal(
                texto: 'Nueva venta',
                icono: Icons.add_rounded,
                alTocar: () async => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const PantallaVender(),
                  ),
                ).ignore(),
              ),
              const SizedBox(height: Espacio.m),
              BotonSecundario(
                texto: 'Volver al inicio',
                icono: Icons.home_rounded,
                alTocar: () => Navigator.pop(context),
              ),
              const SizedBox(height: Espacio.xl),
              TextButton(
                onPressed: () => _anular(context),
                style: TextButton.styleFrom(foregroundColor: Colores.peligro),
                child: const Text('Me equivoqué, anular esta venta'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
