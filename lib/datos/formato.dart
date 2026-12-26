/// Dinero y fechas como los lee la persona. El dinero siempre va en centavos.
library;

String dinero(int centavos) {
  final signo = centavos < 0 ? '-' : '';
  final valor = centavos.abs();
  final enteros = (valor ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  return '${signo}Bs $enteros,${(valor % 100).toString().padLeft(2, '0')}';
}

/// El precio como se escribe en un campo: `12,50` o `12`.
String dineroParaCampo(int centavos) => centavos % 100 == 0
    ? '${centavos ~/ 100}'
    : '${centavos ~/ 100},${(centavos % 100).toString().padLeft(2, '0')}';

/// Lee `12`, `12,5`, `12.50` o `1.234,50`. Devuelve null si no se entiende.
int? leerDinero(String texto) {
  final t = texto.trim();
  final miles = RegExp(r'^(\d{1,3}(?:\.\d{3})+)(?:,(\d{1,2}))?$').firstMatch(t);
  final simple = RegExp(r'^(\d{1,7})(?:[.,](\d{1,2}))?$').firstMatch(t);
  final partes = miles ?? simple;
  if (partes == null) return null;
  final enteros = int.parse(partes[1]!.replaceAll('.', ''));
  if (enteros > 9999999) return null;
  return enteros * 100 + int.parse((partes[2] ?? '').padRight(2, '0'));
}

const _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun', //
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

const meses = [
  'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', //
  'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
];

DateTime soloDia(DateTime f) => DateTime(f.year, f.month, f.day);

/// Días de calendario entre dos fechas, sin que afecte el cambio de hora.
int diasEntre(DateTime desde, DateTime hasta) => DateTime.utc(
  hasta.year,
  hasta.month,
  hasta.day,
).difference(DateTime.utc(desde.year, desde.month, desde.day)).inDays;

String diaATexto(DateTime f) =>
    '${f.year.toString().padLeft(4, '0')}-'
    '${f.month.toString().padLeft(2, '0')}-${f.day.toString().padLeft(2, '0')}';

DateTime? textoADia(Object? t) =>
    t == null ? null : DateTime.parse(t as String);

String fecha(DateTime f, {required DateTime hoy}) =>
    switch (diasEntre(hoy, f)) {
      0 => 'Hoy',
      1 => 'Mañana',
      -1 => 'Ayer',
      _ => '${f.day} ${_meses[f.month - 1]} ${f.year}',
    };

String hora(DateTime f) =>
    '${f.hour.toString().padLeft(2, '0')}:${f.minute.toString().padLeft(2, '0')}';

String quedan(int n) => switch (n) {
  0 => 'No queda',
  1 => 'Queda 1',
  _ => 'Quedan $n',
};

String unidades(int n) => n == 1 ? '1 unidad' : '$n unidades';

/// Para buscar sin que importen mayúsculas ni tildes.
String normalizar(String t) {
  const con = 'áéíóúüñ', sin = 'aeiouun';
  var r = t.toLowerCase().trim();
  for (var i = 0; i < con.length; i++) {
    r = r.replaceAll(con[i], sin[i]);
  }
  return r;
}
