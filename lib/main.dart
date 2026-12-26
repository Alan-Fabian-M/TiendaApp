import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'datos/tienda.dart';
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

  Future<MiTienda> _abrir() async {
    final base = await getApplicationSupportDirectory();
    return MiTienda(
      tienda: await Tienda.abrir(
        databaseFactory,
        Directory('${base.path}/tienda'),
      ),
      reconocedor: await Reconocedor.cargar(),
    );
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
  const MiTienda({super.key, required this.tienda, required this.reconocedor});
  final Tienda tienda;
  final Reconocedor reconocedor;

  @override
  Widget build(BuildContext context) => Ambito(
    tienda: tienda,
    reconocedor: reconocedor,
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
