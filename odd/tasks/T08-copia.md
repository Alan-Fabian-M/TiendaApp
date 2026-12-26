# T08 · Copia de seguridad
Nivel: grande · Estado: cerrada
Depende de: T02 · Rama: `feat/T08-copia` · Código: `lib/servicios/copia.dart`, `lib/ui/copia.dart`

## Specs
- S1: copia manual en un archivo, con datos y fotos (D4) — Acepta: restaurarla devuelve productos, fotos, stock y ventas.
- S2: restaurar nunca deja la tienda a medias — Acepta: un archivo ajeno, dañado o incompleto no cambia nada; si el celular se apaga en medio, vuelven los datos anteriores.
- S3: la persona sabe qué va a pasar — Acepta: pide confirmación y dice qué se pierde.

## Tasks
- [x] T1 (S1, S2): crear y restaurar
- [x] T2 (S3): pantalla

## Log
- L1 (2026-12-26): los datos nuevos se preparan aparte y se cambian renombrando carpetas. Se rechazan nombres de archivo que no crea la aplicación.
- L2 (2026-12-26): `flutter test` pasa con 51 tests. Pendiente para la T09: guardar y restaurar en el celular.
- L3 (2026-12-26): en el celular, guardar la copia fallaba: el isolate arrastraba la base abierta. Corregido en `fix/copia-en-celular`, con un test que lo reproduce.
- L4 (2026-12-26): en el celular se guardó una copia en Descargas y se restauró: productos, ventas y compras intactos.
