# T02 · Base de datos y reglas de stock y dinero
Nivel: grande · Estado: cerrada
Depende de: T00 · Rama: `feat/T02-datos` · Reglas: `.claude/rules/datos.md`

## Specs
- S1: «base de datos con sqlite en el celular […] los productos, los precios, opcional la fecha que lo compró y la fecha de vencimiento» — Acepta: los datos siguen tras cerrar y abrir.
- S2: «llevar la cuenta de lo que se vende por QR y por físico» — Acepta: total del día separado por forma de pago; una venta anulada no suma.
- S3: el stock nunca queda negativo — Acepta: si no alcanza un producto, no se guarda nada de la venta.
- S4: vencimiento por lote (D5) — Acepta: sale primero el vigente que vence antes; lo vencido, al final.
- S5: «registrar compras que tendrá o hará» — Acepta: por llegar no suma; recibir suma una sola vez.

## Tasks
- [x] T1 (S1): esquema y apertura de SQLite
- [x] T2 (S2, S3, S4): ventas, anulación y salida por lotes
- [x] T3 (S5): compras
- [x] T4: dinero y fechas como los lee la persona

## Log
- L1 (2026-12-26): se hace antes que la T01 porque los componentes usan estos modelos.
- L2 (2026-12-26): la regla de salida cambia: lo vencido sale al final, no primero, para no vender algo vencido habiendo vigente.
- L3 (2026-12-26): `flutter test` pasa con 20 tests (SQLite real en el computador, no en el celular).
