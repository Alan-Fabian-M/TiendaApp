/// Componentes de DESIGN.md §5.
library;

import 'package:material_ui/material_ui.dart';

import '../../datos/formato.dart';
import '../../datos/modelos.dart';
import '../ambito.dart';
import '../tema.dart';

/// La acción principal de la pantalla. Mientras trabaja no se puede repetir.
class BotonPrincipal extends StatefulWidget {
  const BotonPrincipal({
    super.key,
    required this.texto,
    required this.alTocar,
    this.icono,
    this.color,
  });
  final String texto;
  final Future<void> Function()? alTocar;
  final IconData? icono;
  final Color? color;

  @override
  State<BotonPrincipal> createState() => _BotonPrincipalState();
}

class _BotonPrincipalState extends State<BotonPrincipal> {
  bool _ocupado = false;

  Future<void> _tocar() async {
    setState(() => _ocupado = true);
    try {
      await widget.alTocar!();
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: _ocupado || widget.alTocar == null ? null : _tocar,
      style: FilledButton.styleFrom(backgroundColor: widget.color),
      child: _ocupado
          ? const SizedBox.square(
              dimension: Espacio.xl,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                semanticsLabel: 'Un momento',
              ),
            )
          : _TextoConIcono(widget.texto, widget.icono),
    ),
  );
}

class BotonSecundario extends StatelessWidget {
  const BotonSecundario({
    super.key,
    required this.texto,
    required this.alTocar,
    this.icono,
    this.color = Colores.petroleo,
  });
  final String texto;
  final VoidCallback? alTocar;
  final IconData? icono;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      onPressed: alTocar,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color),
      ),
      child: _TextoConIcono(texto, icono),
    ),
  );
}

class _TextoConIcono extends StatelessWidget {
  const _TextoConIcono(this.texto, this.icono);
  final String texto;
  final IconData? icono;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icono != null) ...[Icon(icono), const SizedBox(width: Espacio.s)],
      Flexible(child: Text(texto, textAlign: TextAlign.center)),
    ],
  );
}

/// Los dos botones grandes de Inicio.
class BotonGrande extends StatelessWidget {
  const BotonGrande({
    super.key,
    required this.texto,
    required this.icono,
    required this.fondo,
    required this.frente,
    required this.alTocar,
  });
  final String texto;
  final IconData icono;
  final Color fondo;
  final Color frente;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: fondo,
      borderRadius: BorderRadius.circular(Medida.radioTarjeta),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Medida.botonGrande),
          child: Padding(
            padding: const EdgeInsets.all(Espacio.l),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icono, size: Espacio.xxl + Espacio.s, color: frente),
                const SizedBox(height: Espacio.s),
                Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: Letra.boton.copyWith(color: frente),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class FotoProducto extends StatelessWidget {
  const FotoProducto(this.producto, {super.key, this.lado = Medida.fotoLista});
  final Producto producto;
  final double lado;

  @override
  Widget build(BuildContext context) {
    final foto = producto.fotos.firstOrNull;
    const vacio = ColoredBox(
      color: Colores.petroleoSuave,
      child: Icon(Icons.inventory_2_rounded, color: Colores.petroleo),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(Medida.radioCampo),
      child: SizedBox.square(
        dimension: lado,
        child: foto == null
            ? vacio
            : Image.file(
                Ambito.de(context).tienda.archivoFoto(foto),
                fit: BoxFit.cover,
                cacheWidth: (lado * MediaQuery.devicePixelRatioOf(context))
                    .round(),
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => vacio,
              ),
      ),
    );
  }
}

/// Nombre, precio y stock. Toda la fila se toca.
class FilaProducto extends StatelessWidget {
  const FilaProducto(
    this.producto, {
    super.key,
    required this.alTocar,
    this.accion,
  });
  final Producto producto;
  final VoidCallback? alTocar;
  final Widget? accion;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: alTocar,
      child: Padding(
        padding: const EdgeInsets.all(Espacio.m),
        child: Row(
          children: [
            FotoProducto(producto),
            const SizedBox(width: Espacio.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(producto.nombre, style: Letra.subtitulo),
                  Text(dinero(producto.precio), style: Letra.cuerpo),
                  const SizedBox(height: Espacio.xs),
                  EstadosProducto(producto),
                ],
              ),
            ),
            ?accion,
          ],
        ),
      ),
    ),
  );
}

enum Tono {
  normal(Colores.petroleo, Colores.petroleoSuave),
  bien(Colores.efectivo, Colores.efectivoSuave),
  qr(Colores.qr, Colores.qrSuave),
  aviso(Colores.aviso, Colores.avisoSuave),
  peligro(Colores.peligro, Colores.peligroSuave);

  const Tono(this.color, this.suave);
  final Color color;
  final Color suave;
}

class EtiquetaEstado extends StatelessWidget {
  const EtiquetaEstado(this.texto, this.icono, this.tono, {super.key});
  final String texto;
  final IconData icono;
  final Tono tono;

  factory EtiquetaEstado.pago(Pago pago) => pago == Pago.qr
      ? const EtiquetaEstado('QR', Icons.qr_code_2_rounded, Tono.qr)
      : const EtiquetaEstado('Efectivo', Icons.payments_rounded, Tono.bien);

  /// Null si no vence pronto.
  static EtiquetaEstado? vencimiento(DateTime? vence, DateTime hoy) {
    if (vence == null) return null;
    final dias = diasEntre(hoy, vence);
    if (dias > 7) return null;
    return switch (dias) {
      < 0 => const EtiquetaEstado(
        'Vencido',
        Icons.event_busy_rounded,
        Tono.peligro,
      ),
      0 => const EtiquetaEstado('Vence hoy', Icons.event_rounded, Tono.peligro),
      1 => const EtiquetaEstado(
        'Vence mañana',
        Icons.event_rounded,
        Tono.aviso,
      ),
      _ => EtiquetaEstado(
        'Vence en $dias días',
        Icons.event_rounded,
        Tono.aviso,
      ),
    };
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: tono.suave,
      borderRadius: BorderRadius.circular(Espacio.s),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Espacio.s,
        vertical: Espacio.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 18, color: tono.color),
          const SizedBox(width: Espacio.xs),
          Flexible(
            child: Text(
              texto,
              style: Letra.apoyo.copyWith(
                color: tono.color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Stock y vencimiento de un producto.
class EstadosProducto extends StatelessWidget {
  const EstadosProducto(this.producto, {super.key});
  final Producto producto;

  @override
  Widget build(BuildContext context) {
    final p = producto;
    return Wrap(
      spacing: Espacio.s,
      runSpacing: Espacio.xs,
      children: [
        EtiquetaEstado(
          quedan(p.stock),
          p.stockBajo ? Icons.warning_amber_rounded : Icons.inventory_2_rounded,
          p.stock == 0
              ? Tono.peligro
              : p.stockBajo
              ? Tono.aviso
              : Tono.normal,
        ),
        ?EtiquetaEstado.vencimiento(p.vence, Ambito.de(context).tienda.hoy),
      ],
    );
  }
}

class SelectorCantidad extends StatelessWidget {
  const SelectorCantidad({
    super.key,
    required this.cantidad,
    required this.alCambiar,
    this.minimo = 1,
    this.maximo = 9999,
    this.de = '',
  });
  final int cantidad;
  final int minimo;
  final int maximo;
  final ValueChanged<int> alCambiar;

  /// Nombre del producto, para el lector de pantalla.
  final String de;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton.outlined(
        tooltip: 'Quitar uno $de'.trim(),
        constraints: const BoxConstraints.tightFor(
          width: Medida.toque,
          height: Medida.toque,
        ),
        onPressed: cantidad > minimo ? () => alCambiar(cantidad - 1) : null,
        icon: const Icon(Icons.remove_rounded),
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: Medida.toque),
        child: Text(
          '$cantidad',
          textAlign: TextAlign.center,
          style: Letra.subtitulo,
        ),
      ),
      IconButton.filled(
        tooltip: 'Agregar uno $de'.trim(),
        constraints: const BoxConstraints.tightFor(
          width: Medida.toque,
          height: Medida.toque,
        ),
        onPressed: cantidad < maximo ? () => alCambiar(cantidad + 1) : null,
        icon: const Icon(Icons.add_rounded),
      ),
    ],
  );
}

class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.texto,
    this.accion,
  });
  final IconData icono;
  final String titulo;
  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(Espacio.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: Espacio.xxl + Espacio.s,
            backgroundColor: Colores.petroleoSuave,
            child: Icon(icono, size: Espacio.xxl, color: Colores.petroleo),
          ),
          const SizedBox(height: Espacio.l),
          Text(titulo, style: Letra.titulo, textAlign: TextAlign.center),
          const SizedBox(height: Espacio.s),
          Text(texto, style: Letra.cuerpo, textAlign: TextAlign.center),
          if (accion != null) ...[const SizedBox(height: Espacio.xl), accion!],
        ],
      ),
    ),
  );
}

class EstadoError extends StatelessWidget {
  const EstadoError({super.key, required this.alReintentar});
  final VoidCallback alReintentar;

  @override
  Widget build(BuildContext context) => EstadoVacio(
    icono: Icons.error_outline_rounded,
    titulo: 'No se pudo mostrar',
    texto: 'Tus datos siguen guardados. Intenta de nuevo.',
    accion: BotonSecundario(texto: 'Intentar de nuevo', alTocar: alReintentar),
  );
}

/// Lee datos de la tienda y los vuelve a leer cuando algo cambia.
class Datos<T> extends StatefulWidget {
  const Datos({
    super.key,
    required this.leer,
    required this.mostrar,
    this.clave,
  });
  final Future<T> Function() leer;
  final Widget Function(BuildContext, T) mostrar;

  /// Si cambia, se vuelve a leer (por ejemplo, el texto buscado).
  final Object? clave;

  @override
  State<Datos<T>> createState() => _DatosState<T>();
}

class _DatosState<T> extends State<Datos<T>> {
  Listenable? _tienda;
  (T,)? _datos;
  bool _error = false;
  int _pedido = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tienda = Ambito.de(context).tienda;
    if (identical(tienda, _tienda)) return;
    _tienda?.removeListener(_leer);
    _tienda = tienda..addListener(_leer);
    _leer();
  }

  @override
  void didUpdateWidget(Datos<T> anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.clave != widget.clave) _leer();
  }

  @override
  void dispose() {
    _tienda?.removeListener(_leer);
    super.dispose();
  }

  Future<void> _leer() async {
    final pedido = ++_pedido;
    try {
      final datos = await widget.leer();
      if (!mounted || pedido != _pedido) return;
      setState(() {
        _datos = (datos,);
        _error = false;
      });
    } catch (e, s) {
      debugPrint('No se pudo leer: $e\n$s');
      if (mounted && pedido == _pedido) setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error) return EstadoError(alReintentar: _leer);
    final datos = _datos;
    return datos == null
        ? const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Cargando'),
          )
        : widget.mostrar(context, datos.$1);
  }
}

class Buscador extends StatelessWidget {
  const Buscador({super.key, required this.alCambiar, this.control});
  final ValueChanged<String> alCambiar;
  final TextEditingController? control;

  @override
  Widget build(BuildContext context) => TextField(
    controller: control,
    onChanged: alCambiar,
    textInputAction: TextInputAction.search,
    style: Letra.cuerpo,
    decoration: const InputDecoration(
      hintText: 'Buscar por nombre',
      prefixIcon: Icon(Icons.search_rounded),
    ),
  );
}

/// Zona fija de abajo con la acción principal.
class PieDeAccion extends StatelessWidget {
  const PieDeAccion({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Colores.superficie,
      border: Border(top: BorderSide(color: Colores.borde)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(padding: const EdgeInsets.all(Espacio.l), child: child),
    ),
  );
}

/// Campo de fecha opcional que se puede vaciar.
class CampoFecha extends StatelessWidget {
  const CampoFecha({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.alCambiar,
    this.futuro = true,
  });
  final String etiqueta;
  final DateTime? valor;
  final ValueChanged<DateTime?> alCambiar;
  final bool futuro;

  @override
  Widget build(BuildContext context) {
    final hoy = Ambito.de(context).tienda.hoy;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Medida.radioCampo),
        onTap: () async {
          final elegida = await showDatePicker(
            context: context,
            initialDate: valor ?? hoy,
            firstDate: DateTime(hoy.year - 10),
            lastDate: futuro ? DateTime(hoy.year + 20) : hoy,
            helpText: etiqueta,
          );
          if (elegida != null) alCambiar(elegida);
        },
        child: InputDecorator(
          isEmpty: valor == null,
          decoration: InputDecoration(
            labelText: '$etiqueta (opcional)',
            prefixIcon: const Icon(Icons.event_rounded),
            suffixIcon: valor == null
                ? null
                : IconButton(
                    tooltip: 'Quitar fecha',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => alCambiar(null),
                  ),
          ),
          child: valor == null
              ? null
              : Text(fecha(valor!, hoy: hoy), style: Letra.cuerpo),
        ),
      ),
    );
  }
}

/// Pregunta antes de algo que borra o reemplaza. [hacer] repite el verbo.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String consecuencia,
  required String hacer,
  String volver = 'No, volver',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(consecuencia),
        actionsOverflowButtonSpacing: Espacio.s,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(volver),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colores.peligro),
            onPressed: () => Navigator.pop(context, true),
            child: Text(hacer),
          ),
        ],
      ),
    ) ??
    false;

void avisar(BuildContext context, String texto) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(texto),
      duration: const Duration(milliseconds: 2500),
    ),
  );

/// Evita perder lo escrito al salir por accidente.
class CuidarCambios extends StatelessWidget {
  const CuidarCambios({
    super.key,
    required this.hayCambios,
    required this.child,
  });
  final bool hayCambios;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !hayCambios,
    onPopInvokedWithResult: (salio, _) async {
      if (salio) return;
      final navegador = Navigator.of(context);
      if (await confirmar(
        context,
        titulo: '¿Salir sin guardar?',
        consecuencia: 'Se pierde lo que anotaste en esta pantalla.',
        hacer: 'Salir sin guardar',
        volver: 'Seguir aquí',
      )) {
        navegador.pop();
      }
    },
    child: child,
  );
}

Future<T?> abrir<T>(BuildContext context, Widget pantalla) =>
    Navigator.push<T>(context, MaterialPageRoute(builder: (_) => pantalla));
