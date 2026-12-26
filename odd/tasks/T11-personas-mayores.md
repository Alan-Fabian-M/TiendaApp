# T11 · Interfaz para personas mayores
Nivel: grande · Estado: cerrada
Depende de: T09 · Rama: `feat/T11-personas-mayores` · Código: `lib/ui/`

## Specs
- S1: «analices cómo sería mejor el diseño para una persona mayor de edad» — Acepta: lo hallado está abajo, cada punto con su cambio.
- S2: «que necesita tener todo esto que hay en la aplicación» — Acepta: ninguna función desaparece.
- S3: «que esté ordenado y bien estructurado» — Acepta: cada pantalla separa lo principal de lo opcional, y nada queda en un menú oculto ni en un icono sin texto.

## Hallazgos
| Problema | Cambio |
|---|---|
| Texto desde 15; en las listas el precio pesa menos que el nombre | Mínimo 17; precio en 24 y negrita |
| Copia y guía escondidas en «⋮»; basurero sin texto junto a «Editar» | Sección «Más opciones» en Inicio; botones con texto al final del detalle |
| Al vender, el producto tocado desaparece de su lugar y salta arriba | La cantidad aparece en la misma fila; se revisa todo en «Cobrar» |
| Un toque en «Efectivo» guarda la venta y no se ofrece corregir | «Me equivoqué, anular» en la pantalla de venta guardada |
| El nombre del campo se achica al escribir; obligatorio y opcional mezclados | Nombre siempre visible encima; primero lo necesario y luego lo opcional |
| Calendario con números pequeños para fechas lejanas | Día, mes y año por separado, como en el envase |
| Diálogos con botones pequeños; mensajes de 2,5 segundos | Botones de ancho completo; mensajes de 6 segundos que se pueden cerrar |
| Hojas que solo se cierran deslizando | Botón «Cerrar» o «Cancelar» |
| «Productos» se parte en la barra con letra al 130 % | La barra limita cuánto crece su letra |
| «Stock» no es una palabra de todos los días | «No queda», «lo que tienes» |

## Tasks
- [x] T1 (S1): tema y componentes
- [x] T2 (S2, S3): pantallas
- [x] T3: verificación con letra normal, 130 % y 200 %, y en el celular

## Log
- L1 (2026-12-26): se dibujaron 13 pantallas antes y después con datos de ejemplo, a 360 de ancho y con letra al 100, 130 y 200 %.
- L2 (2026-12-26): `flutter test` pasa con 59 tests, con tests nuevos para corregir al cobrar, anular al instante y elegir la fecha.
- L3 (2026-12-26): en el celular se recorrieron Inicio, producto, fecha, vender, cobrar y la pregunta del QR, sin guardar nada. Ahí se vio el precio centrado en «Producto»; corregido.
- L4: es una revisión de experto, no una prueba con personas. Falta ver a una persona mayor usarla: agregar un producto, venderlo y buscarlo con foto, sin ayuda.
