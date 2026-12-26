# T07 · Avisos de stock y vencimiento
Nivel: grande · Estado: cerrada
Depende de: T05, T06 · Rama: `feat/T07-avisos` · Código: `lib/servicios/avisos.dart`, `lib/ui/inicio/revisar.dart`

## Specs
- S1: «si se acerca a la fecha de vencimiento le avisará» — Acepta: aviso 7 días antes y el mismo día, a las 9:00 aproximadamente, aunque la app esté cerrada.
- S2: «si hay stock bajo de algo le avisará» — Acepta: aviso en la venta que lo provoca, sin repetirse.
- S3: sin permiso de notificaciones no se pierde nada — Acepta: todo aparece en «Para revisar» de Inicio.

## Tasks
- [x] T1 (S1, S2): notificaciones y su programación
- [x] T2 (S3): «Para revisar» y la oferta de avisos

## Log
- L1 (2026-12-26): se programan alarmas aproximadas, que no exigen un permiso especial; Android puede demorarlas unos minutos.
- L2 (2026-12-26): un test encontró que la oferta de avisos no desaparecía al responder; corregido.
- L3 (2026-12-26): `flutter test` pasa con 47 tests. En el celular se vio «Para revisar» y la oferta. Pendiente para la T09: ver una notificación real y la alarma programada.
- L4 (2026-12-26): verificado en el celular: salió «Queda poco en tu tienda» al vender y quedó una alarma para el 31 de diciembre a las 9:00.
