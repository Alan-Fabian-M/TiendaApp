# T06 · Compras
Nivel: grande · Estado: cerrada
Depende de: T03 · Rama: `feat/T06-compras` · Código: `lib/ui/compras/`

## Specs
- S1: «podrá registrar comprar que tendrá o hará ya que le pide cargamento de productos» — Acepta: se anota un pedido por llegar o una compra que ya llegó.
- S2: el stock sube solo al recibir — Acepta: se ajusta lo que de verdad llegó, y suma una sola vez.

## Tasks
- [x] T1 (S1): lista y nueva compra, con producto nuevo desde ahí
- [x] T2 (S2): recibir y cancelar

## Log
- L1 (2026-12-26): `flutter test` pasa con 41 tests, incluido pedir 12, recibir 10 y ver el stock en 10.
