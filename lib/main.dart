import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'datos/tienda.dart';
import 'servicios/avisos.dart';
import 'servicios/reconocedor.dart';
import 'ui/ambito.dart';
import 'ui/componentes/componentes.dart';
import 'ui/navegacion.dart';
import 'ui/tema.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const Arranque());
}

/// Abre los datos antes de mostrar la tienda.
class Arranque extends StatefulWidget {
  const Arranque({super.key});

  @override
  State<Arranque> createState() => _ArranqueState();
}

class _ArranqueState extends State<Arranque> {
  late Future<MiTienda> _abriendo = _abrir();

  Timer? _espera;

  Future<MiTienda> _abrir() async {
    final base = await getApplicationSupportDirectory();
    final tienda = await Tienda.abrir(
      databaseFactory,
      Directory('${base.path}/tienda'),
    );
    final avisos = Avisos();
    try {
      await avisos.iniciar();
      tienda.addListener(() => _reprogramar(tienda, avisos));
      _reprogramar(tienda, avisos);
    } catch (e, s) {
      // Sin notificaciones la tienda funciona igual.
      debugPrint('No se pudieron iniciar los avisos: $e\n$s');
    }
    final reconocedor = await Reconocedor.cargar();
    unawaited(
      reconocedor
          .ponerAlDia(tienda)
          .catchError((Object e) => debugPrint('Fotos sin poner al día: $e')),
    );
    return MiTienda(tienda: tienda, reconocedor: reconocedor, avisos: avisos);
  }

  /// Junta los cambios seguidos y vuelve a programar los vencimientos.
  void _reprogramar(Tienda tienda, Avisos avisos) {
    _espera?.cancel();
    _espera = Timer(const Duration(seconds: 2), () async {
      try {
        final lotes = await tienda.porVencer(dias: 3650);
        await avisos.programar(planear(lotes, DateTime.now()));
      } catch (e, s) {
        debugPrint('No se pudieron programar los avisos: $e\n$s');
      }
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _abriendo,
    builder: (context, estado) => switch (estado) {
      AsyncSnapshot(hasData: true, :final data!) => data,
      AsyncSnapshot(hasError: true) => _app(
        Scaffold(
          body: EstadoError(
            alReintentar: () => setState(() => _abriendo = _abrir()),
          ),
        ),
      ),
      _ => _app(
        const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
    },
  );
}

class MiTienda extends StatelessWidget {
  const MiTienda({
    super.key,
    required this.tienda,
    required this.reconocedor,
    required this.avisos,
  });
  final Tienda tienda;
  final Reconocedor reconocedor;
  final Avisos avisos;

  @override
  Widget build(BuildContext context) => Ambito(
    tienda: tienda,
    reconocedor: reconocedor,
    avisos: avisos,
    child: _app(const Navegacion()),
  );
}

Widget _app(Widget inicio) => MaterialApp(
  title: 'Mi Tienda',
  debugShowCheckedModeBanner: false,
  theme: temaMiTienda(),
  locale: const Locale('es'),
  supportedLocales: const [Locale('es')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: inicio,
);
