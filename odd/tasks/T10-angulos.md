# T10 · Reconocer el producto desde otros ángulos
Nivel: grande · Estado: en curso
Depende de: T04, T08 · Rama: `feat/T10-angulos` · Código: `lib/servicios/reconocedor.dart`, `lib/ui/buscar/`

## Specs
- S1: «mejora la comparación por vectores de embedding porque tomé una foto a un mouse, lo guardé en productos, y luego le tomé la misma pose en la misma posición y ya lo encontró, pero […] saqué la foto desde arriba, pero no lo encontró o no pudo adivinar cuál era» — Acepta: mejora medida con objetos vistos desde ángulos distintos al guardado, con una sola foto guardada.
- S2: «le tiene que salir el producto más parecido a ese» (T04) — Acepta: si duda, muestra los más parecidos en vez de no mostrar nada.
- S3: los productos ya guardados siguen sirviendo — Acepta: sus vectores se recalculan solos desde sus fotos.

## Tasks
- [ ] T1 (S1): medir modelos con cambios de ángulo
- [ ] T2 (S1, S3): aplicar el mejor y recalcular lo guardado
- [ ] T3 (S1, S2): aprender del ángulo nuevo cuando la persona confirma el producto

## Log
- L1 (2026-12-26): la persona probó con un mouse: lo reconoce en la misma pose, no desde arriba.
