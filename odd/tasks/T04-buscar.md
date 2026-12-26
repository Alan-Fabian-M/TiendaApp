# T04 · Buscar con foto
Nivel: grande · Estado: cerrada
Depende de: T03 · Rama: `feat/T04-buscar` · Código: `lib/servicios/reconocedor.dart`, `lib/ui/buscar/`

## Specs
- S1: «si saca una foto con la aplicación le tiene que salir el producto más parecido […] con embedding y decir el stock y el precio primeramente» — Acepta: tras la foto se ven nombre, precio y stock en grande.
- S2: no inventar — Acepta: si nada se parece lo dice; si hay duda muestra hasta 3 y la persona elige.
- S3: siempre hay salida — Acepta: sin cámara o sin permiso se puede buscar por nombre.

## Tasks
- [x] T1 (S1): comparar modelos y ajustar los umbrales con fotos reales
- [x] T2 (S1, S2, S3): pantalla de búsqueda y elección por nombre

## Medición
Fotos públicas de 31 envases de supermercado muy parecidos entre sí (Grocery Store Dataset, 12 por envase), con el código de la app. Cada búsqueda usa una foto que no está guardada.

| Fotos guardadas por producto | Acierta a la primera | Está entre las 3 opciones | Cuando dice estar segura, acierta |
|---|---|---|---|
| 1 | 54,9 % | 73,9 % | 80,5 % |
| 3 | 75,5 % | 91,0 % | 94,1 % |
| 5 | 80,6 % | 94,5 % | 95,0 % |

Con 80 fotos de fruta y verdura, que no estaban registradas, no propuso ninguna.

## Log
- L1 (2026-12-26): se elige MobileNetV3 pequeño (4 MB): igualó al grande (11 MB). Sumar el color subió el acierto de 69 % a 73 % en el prototipo. El modelo espera valores de 0 a 1; con -1 a 1 empeora mucho.
- L2 (2026-12-26): como con una sola foto acierta poco, el formulario pide 3 o más.
- L3 (2026-12-26): `flutter test` pasa con 33 tests. En el celular se tomó una foto y mostró el producto guardado, pero con el lente tapado. Pendiente: medir con unos 10 productos reales de la tienda.
