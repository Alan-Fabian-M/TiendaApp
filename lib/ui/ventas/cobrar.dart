import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../ambito.dart';
import '../componentes/componentes.dart';
import '../tema.dart';
import 'vender.dart';

class PantallaCobrar extends StatefulWidget {
  const PantallaCobrar({
    super.key,
    required this.total,
    required this.cantidades,
  });
  final int total;
  final Map<int, int> cantidades;

  @override
  State<PantallaCobrar> createState() => _PantallaCobrarState();
}

class _PantallaCobrarState extends State<PantallaCobrar> {
  bool _guardando = false;

  Future<void> _cobrar(Pago pago) async {
    if (_guardando) return;
    final navegador = Navigator.of(context);
    final Ambito(:tienda, :avisos) = Ambito.de(context);
    setState(() => _guardando = true);
    try {
      if (pago == Pago.qr && !await _llegoElPago()) return;
      final r = await tienda.vender(widget.cantidades, pago);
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

  Future<bool> _llegoElPago() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Revisa que llegó el pago'),
          content: Text(
            'Mira en la aplicación de tu banco que hayan llegado '
            '${dinero(widget.total)}.',
          ),
          actionsOverflowButtonSpacing: Espacio.s,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Todavía no'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colores.qr),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sí, ya llegó'),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cobrar')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Espacio.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: Espacio.l),
            const Text(
              'Total a cobrar',
              style: Letra.cuerpo,
              textAlign: TextAlign.center,
            ),
            Text(
              dinero(widget.total),
              style: Letra.cifra,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Espacio.xxl),
            const Text(
              '¿Cómo te pagaron?',
              style: Letra.titulo,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Espacio.l),
            BotonGrande(
              texto: 'Efectivo',
              icono: Icons.payments_rounded,
              fondo: Colores.efectivo,
              frente: Colores.superficie,
              alTocar: () => _cobrar(Pago.efectivo),
            ),
            const SizedBox(height: Espacio.m),
            BotonGrande(
              texto: 'QR',
              icono: Icons.qr_code_2_rounded,
              fondo: Colores.qr,
              frente: Colores.superficie,
              alTocar: () => _cobrar(Pago.qr),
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
              Text(dinero(resultado.total), style: Letra.cifra),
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
                texto: 'Listo',
                alTocar: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
