# T10 · Reconocer el producto desde otros ángulos
Nivel: grande · Estado: cerrada
Depende de: T04, T08 · Rama: `feat/T10-angulos` · Código: `lib/servicios/reconocedor.dart`, `lib/ui/buscar/`

## Specs
- S1: «mejora la comparación por vectores de embedding porque tomé una foto a un mouse, lo guardé en productos, y luego le tomé la misma pose en la misma posición y ya lo encontró, pero […] saqué la foto desde arriba, pero no lo encontró o no pudo adivinar cuál era» — Acepta: mejora medida con objetos vistos desde ángulos distintos al guardado, con una sola foto guardada.
- S2: «le tiene que salir el producto más parecido a ese» (T04) — Acepta: si duda, muestra los más parecidos en vez de no mostrar nada.
- S3: los productos ya guardados siguen sirviendo — Acepta: sus vectores se recalculan solos desde sus fotos.

## Tasks
- [x] T1 (S1): medir modelos con cambios de ángulo
- [x] T2 (S1, S3): aplicar el mejor y recalcular lo guardado
- [x] T3 (S1, S2): aprender del ángulo nuevo cuando la persona confirma el producto

## Log
- L1 (2026-12-26): la persona probó con un mouse: lo reconoce en la misma pose, no desde arriba.
- L2 (2026-12-26): exámenes con una foto guardada, acierto a la primera / entre 3. Otro ángulo (140 objetos, 5 vistas): antes 36/50 %, ahora 58/74 %. Fotos reales de vendedores (116 objetos en varias posiciones): antes 51/66 %, ahora 66/77 %. Envases (31): antes 51/73 %, ahora 69/91 %. Con tres fotos: 73/89, 82/91 y 81/97 %.
- L3 (2026-12-26): se descartaron DINOv2-S (peor en envases), mezclas de modelos (sin ganancia clara) y TinyCLIP pequeño. El modelo reducido a 8 bits da 64/77 % en fotos reales y 69/90 % en envases.
- L4 (2026-12-26): con el código de la app sobre los 116 objetos reales, una foto guardada y otra distinta para buscar: 80 a la primera, 95 entre las 3 opciones, 1 sin propuesta. Dijo estar segura en 58 y acertó 52.
- L5 (2026-12-26): al instalar en el celular, los vectores de los productos ya guardados se recalcularon solos (512 números).
- L6: falta que la persona repita su prueba del mouse desde arriba. Aprender al corregir está probado en los datos, no recorrido en el celular.
