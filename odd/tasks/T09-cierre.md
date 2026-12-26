# T09 · Guía de primer uso y cierre
Nivel: grande · Estado: cerrada
Depende de: todas · Rama: `feat/T09-cierre` · Código: `lib/ui/guia.dart`, `android/app/src/main/res/`

## Specs
- S1: que guíe a quien no usa aplicaciones — Acepta: la primera vez salen tres pasos; se pueden saltar y volver a ver desde Inicio.
- S2: la aplicación se reconoce en el celular — Acepta: tiene su propio icono.
- S3: la versión final no usa internet — Acepta: el APK no declara `INTERNET` y funciona en el celular.

## Tasks
- [x] T1 (S1): guía
- [x] T2 (S2): icono
- [x] T3 (S3): versión final instalada y recorrida

## Log
- L1 (2026-12-26): `flutter test` pasa con 56 tests. En el celular (Android 16) se recorrió la versión final: guía, inicio, búsqueda con foto y «Ver la guía».
- L2 (2026-12-26): el APK final (arm64, 72 MB) solo pide cámara, notificaciones, vibración y arranque; no declara `INTERNET`.
- L3 (2026-12-26): en el celular, corregir una búsqueda por nombre sumó la foto al producto (pendiente de T10).
- L4 (2026-12-26): Gradle pedía 8 GB y agotaba la memoria del computador; ahora usa hasta 2 GB.
- L5: el APK está firmado con la clave de desarrollo. Para Google Play hace falta una clave propia. Falta medir el reconocimiento con productos reales de la tienda.
