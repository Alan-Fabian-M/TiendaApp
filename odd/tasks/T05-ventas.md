# T05 · Ventas
Nivel: grande · Estado: cerrada
Depende de: T03, T04 · Rama: `feat/T05-ventas` · Código: `lib/ui/ventas/`, `lib/ui/inicio/`

## Specs
- S1: «llevar la cuenta de lo que se vende por QR y por físico» — Acepta: al cobrar se elige; Inicio y Ventas muestran cada total.
- S2: se vende desde una foto o por nombre — Acepta: desde ambos caminos el producto llega a la venta.
- S3: se puede corregir — Acepta: anular devuelve el stock y deja de sumar.
- S4: no vender por error lo vencido ni lo que no hay — Acepta: lo vencido pide confirmación; sin stock no se agrega.

## Tasks
- [x] T1 (S1, S2, S4): vender y cobrar
- [x] T2 (S1, S3): lista de ventas, detalle y anulación
- [x] T3 (S1): resumen del día en Inicio

## Log
- L1 (2026-12-26): con QR se pregunta si el pago llegó antes de guardar, porque la app no lo puede comprobar (D1).
- L2 (2026-12-26): `flutter test` pasa con 39 tests. En el celular se vendieron 3 unidades por QR: total, stock y aviso de stock bajo correctos.
