import 'package:material_ui/material_ui.dart';

/// Valores de DESIGN.md §2 a §4. Las pantallas no escriben otros.
abstract final class Colores {
  static const petroleo = Color(0xFF0F4C5C);
  static const petroleoSuave = Color(0xFFDCEBEE);
  static const ambar = Color(0xFFF2A541);
  static const tinta = Color(0xFF17252A);
  static const tintaSuave = Color(0xFF51636A);
  static const fondo = Color(0xFFF3F6F6);
  static const superficie = Color(0xFFFFFFFF);
  static const borde = Color(0xFFD3DCDE);
  static const efectivo = Color(0xFF1E6B3C);
  static const efectivoSuave = Color(0xFFE0F1E6);
  static const qr = Color(0xFF5B3FA6);
  static const qrSuave = Color(0xFFEAE4F8);
  static const aviso = Color(0xFF8A4B00);
  static const avisoSuave = Color(0xFFFDEBD0);
  static const peligro = Color(0xFFB3261E);
  static const peligroSuave = Color(0xFFFBE3E1);
}

abstract final class Espacio {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class Medida {
  static const toque = 48.0;
  static const boton = 56.0;
  static const botonGrande = 112.0;
  static const fotoLista = 56.0;
  static const fotoDetalle = 96.0;
  static const radioCampo = 12.0;
  static const radioTarjeta = 16.0;
  static const radioHoja = 24.0;
}

abstract final class Letra {
  static const _fijas = [FontFeature.tabularFigures()];
  static const cifra = TextStyle(
    fontSize: 40,
    height: 1.15,
    fontWeight: FontWeight.w700,
    color: Colores.tinta,
    fontFeatures: _fijas,
  );
  static const titulo = TextStyle(
    fontSize: 24,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: Colores.tinta,
    fontFeatures: _fijas,
  );
  static const subtitulo = TextStyle(
    fontSize: 20,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: Colores.tinta,
    fontFeatures: _fijas,
  );
  static const cuerpo = TextStyle(
    fontSize: 17,
    height: 1.4,
    color: Colores.tinta,
    fontFeatures: _fijas,
  );
  static const boton = TextStyle(
    fontSize: 18,
    height: 1.25,
    fontWeight: FontWeight.w600,
  );
  static const apoyo = TextStyle(
    fontSize: 15,
    height: 1.4,
    color: Colores.tintaSuave,
    fontFeatures: _fijas,
  );
}

ThemeData temaMiTienda() {
  final forma = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Medida.radioCampo),
  );
  OutlineInputBorder borde(Color color, double ancho) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Medida.radioCampo),
    borderSide: BorderSide(color: color, width: ancho),
  );
  const relleno = EdgeInsets.symmetric(
    horizontal: Espacio.l,
    vertical: Espacio.m,
  );
  return ThemeData(
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: Colores.petroleo,
          primary: Colores.petroleo,
          onPrimary: Colores.superficie,
          primaryContainer: Colores.petroleoSuave,
          onPrimaryContainer: Colores.petroleo,
          secondaryContainer: Colores.petroleoSuave,
          onSecondaryContainer: Colores.petroleo,
          surface: Colores.superficie,
          onSurface: Colores.tinta,
          onSurfaceVariant: Colores.tintaSuave,
          outlineVariant: Colores.borde,
          error: Colores.peligro,
        ).copyWith(
          surfaceContainerLow: Colores.superficie,
          surfaceContainer: Colores.superficie,
          surfaceContainerHigh: Colores.superficie,
        ),
    scaffoldBackgroundColor: Colores.fondo,
    textTheme: const TextTheme(
      titleLarge: Letra.titulo,
      titleMedium: Letra.subtitulo,
      bodyLarge: Letra.cuerpo,
      bodyMedium: Letra.cuerpo,
      bodySmall: Letra.apoyo,
      labelLarge: Letra.boton,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colores.fondo,
      foregroundColor: Colores.tinta,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: Letra.titulo,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colores.superficie,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Medida.radioTarjeta),
        side: const BorderSide(color: Colores.borde),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(Medida.toque, Medida.boton),
        padding: relleno,
        textStyle: Letra.boton,
        shape: forma,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(Medida.toque, Medida.boton),
        padding: relleno,
        textStyle: Letra.boton,
        backgroundColor: Colores.superficie,
        side: const BorderSide(color: Colores.petroleo),
        shape: forma,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(Medida.toque, Medida.toque),
        textStyle: Letra.boton,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colores.superficie,
      contentPadding: const EdgeInsets.all(Espacio.l),
      labelStyle: Letra.cuerpo.copyWith(color: Colores.tintaSuave),
      hintStyle: Letra.cuerpo.copyWith(color: Colores.tintaSuave),
      helperStyle: Letra.apoyo,
      errorStyle: Letra.apoyo.copyWith(color: Colores.peligro),
      helperMaxLines: 3,
      errorMaxLines: 3,
      enabledBorder: borde(Colores.tintaSuave, 1),
      focusedBorder: borde(Colores.petroleo, 2),
      errorBorder: borde(Colores.peligro, 1),
      focusedErrorBorder: borde(Colores.peligro, 2),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colores.superficie,
      indicatorColor: Colores.petroleoSuave,
      labelTextStyle: WidgetStatePropertyAll(
        Letra.apoyo.copyWith(color: Colores.tinta),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colores.fondo,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Medida.radioHoja),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colores.tinta,
      contentTextStyle: Letra.cuerpo.copyWith(color: Colores.superficie),
      shape: forma,
    ),
    dividerTheme: const DividerThemeData(color: Colores.borde, space: 1),
  );
}
