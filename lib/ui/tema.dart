import 'package:material_ui/material_ui.dart';

/// Valores de DESIGN.md §2 a §4. Las pantallas no escriben otros.
abstract final class Colores {
  static const petroleo = Color(0xFF0F4C5C);
  static const petroleoSuave = Color(0xFFDCEBEE);
  static const ambar = Color(0xFFF2A541);
  static const tinta = Color(0xFF17252A);
  static const tintaSuave = Color(0xFF3F5057);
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
  static const toque = 56.0;
  static const boton = 64.0;
  static const botonGrande = 96.0;
  static const icono = 44.0;
  static const fotoLista = 72.0;
  static const fotoDetalle = 112.0;
  static const radioCampo = 12.0;
  static const radioTarjeta = 16.0;
  static const radioHoja = 24.0;
}

abstract final class Letra {
  static const _familia = 'Roboto';
  static const _fijas = [FontFeature.tabularFigures()];
  static const cifra = TextStyle(
    fontFamily: _familia,
    fontSize: 44,
    height: 1.15,
    fontWeight: FontWeight.w700,
    color: Colores.tinta,
    fontFeatures: _fijas,
  );
  static const precio = TextStyle(
    fontFamily: _familia,
    fontSize: 24,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: Colores.tinta,
    fontFeatures: _fijas,
  );
  static const titulo = TextStyle(
    fontFamily: _familia,
    fontSize: 26,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: Colores.tinta,
    fontFeatures: _fijas,
  );
  static const subtitulo = TextStyle(
    fontFamily: _familia,
    fontSize: 21,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: Colores.tinta,
    fontFeatures: _fijas,
  );
  static const cuerpo = TextStyle(
    fontFamily: _familia,
    fontSize: 19,
    height: 1.4,
    color: Colores.tinta,
    fontFeatures: _fijas,
  );
  static const boton = TextStyle(
    fontFamily: _familia,
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w600,
  );
  static const apoyo = TextStyle(
    fontFamily: _familia,
    fontSize: 17,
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
        iconSize: 26,
        shape: forma,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(Medida.toque, Medida.boton),
        padding: relleno,
        textStyle: Letra.boton,
        iconSize: 26,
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
      hintStyle: Letra.cuerpo.copyWith(
        color: Colores.tintaSuave,
        fontWeight: FontWeight.w400,
      ),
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
      height: 84,
      iconTheme: WidgetStateProperty.resolveWith(
        (e) => IconThemeData(
          size: 28,
          color: e.contains(WidgetState.selected)
              ? Colores.petroleo
              : Colores.tintaSuave,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (e) => Letra.apoyo.copyWith(
          fontSize: 15,
          color: Colores.tinta,
          fontWeight: e.contains(WidgetState.selected) ? FontWeight.w700 : null,
        ),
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
    dialogTheme: const DialogThemeData(
      backgroundColor: Colores.superficie,
      titleTextStyle: Letra.titulo,
      contentTextStyle: Letra.cuerpo,
      insetPadding: EdgeInsets.all(Espacio.l),
    ),
    chipTheme: ChipThemeData(
      padding: const EdgeInsets.all(Espacio.m),
      backgroundColor: Colores.superficie,
      selectedColor: Colores.petroleo,
      checkmarkColor: Colores.superficie,
      side: const BorderSide(color: Colores.petroleo),
      shape: forma,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colores.tinta,
      closeIconColor: Colores.superficie,
      contentTextStyle: Letra.cuerpo.copyWith(color: Colores.superficie),
      shape: forma,
    ),
    dividerTheme: const DividerThemeData(color: Colores.borde, space: 1),
  );
}
