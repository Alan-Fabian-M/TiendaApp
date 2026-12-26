import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../datos/formato.dart';
import '../datos/modelos.dart';
import '../datos/tienda.dart';

class AvisoProgramado {
  const AvisoProgramado(this.cuando, this.titulo, this.texto);
  final DateTime cuando;
  final String titulo;
  final String texto;
}

/// Un aviso por día, a las 9:00: una semana antes y el mismo día.
List<AvisoProgramado> planear(List<PorVencer> lotes, DateTime ahora) {
  final porMomento = <DateTime, Map<bool, List<String>>>{};
  for (final l in lotes) {
    for (final elMismoDia in [true, false]) {
      final v = l.vence;
      final cuando = DateTime(
        v.year,
        v.month,
        v.day - (elMismoDia ? 0 : diasDeAviso),
        9,
      );
      if (!cuando.isAfter(ahora)) continue;
      final nombres = (porMomento[cuando] ??= {})[elMismoDia] ??= [];
      if (!nombres.contains(l.nombre)) nombres.add(l.nombre);
    }
  }
  final momentos = porMomento.keys.toList()..sort();
  return [
    // Android limita cuántas alarmas puede tener una aplicación.
    for (final m in momentos.take(100))
      AvisoProgramado(
        m,
        porMomento[m]!.containsKey(true)
            ? 'Hay productos que vencen hoy'
            : 'Hay productos por vencer',
        [
          if (porMomento[m]![true] case final hoy?)
            'Vence hoy: ${hoy.join(', ')}.',
          if (porMomento[m]![false] case final luego?)
            'Vence en $diasDeAviso días: ${luego.join(', ')}.',
        ].join(' '),
      ),
  ];
}

/// Notificaciones del celular. No usan internet.
class Avisos {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _idStock = 1000;

  static const _detalle = NotificationDetails(
    android: AndroidNotificationDetails(
      'avisos',
      'Avisos de la tienda',
      channelDescription: 'Productos por vencer y con poco stock',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(''),
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation();

  Future<void> iniciar() => _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_aviso'),
    ),
  );

  Future<bool> permitidos() async =>
      await _android?.areNotificationsEnabled() ?? false;

  Future<bool> pedirPermiso() async =>
      await _android?.requestNotificationsPermission() ?? false;

  Future<void> stockBajo(List<Producto> productos) async {
    if (productos.isEmpty) return;
    await _plugin.show(
      id: _idStock,
      title: 'Queda poco en tu tienda',
      body: [for (final p in productos) '${p.nombre}: ${quedan(p.stock)}']
          .join('. '),
      notificationDetails: _detalle,
    );
  }

  Future<void> programar(List<AvisoProgramado> avisos) async {
    await _plugin.cancelAllPendingNotifications();
    for (final (i, a) in avisos.indexed) {
      await _plugin.zonedSchedule(
        id: i,
        title: a.titulo,
        body: a.texto,
        // El instante es el mismo en cualquier zona horaria.
        scheduledDate: tz.TZDateTime.from(a.cuando, tz.UTC),
        notificationDetails: _detalle,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
