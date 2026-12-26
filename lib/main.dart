import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'datos/tienda.dart';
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
  late Future<Tienda> _abriendo = _abrir();

  Future<Tienda> _abrir() async {
    final base = await getApplicationSupportDirectory();
    return Tienda.abrir(databaseFactory, Directory('${base.path}/tienda'));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _abriendo,
    builder: (context, estado) => switch (estado) {
      AsyncSnapshot(hasData: true, :final data!) => MiTienda(tienda: data),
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
  const MiTienda({super.key, required this.tienda});
  final Tienda tienda;

  @override
  Widget build(BuildContext context) =>
      Ambito(tienda: tienda, child: _app(const Navegacion()));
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
