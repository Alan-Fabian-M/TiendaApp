# T03 · Productos con fotos
Nivel: grande · Estado: cerrada
Depende de: T01, T02 · Rama: `feat/T03-productos`

## Specs
- S1: «los productos, los precios, opcional la fecha que lo compró y la fecha de vencimiento» — Acepta: se crea con solo nombre y precio; lo demás es opcional.
- S2: «que tenga acceso a la cámara la aplicación» — Acepta: se toma la foto dentro de la app y queda guardada con su vector.
- S3: se puede corregir — Acepta: cantidad y fechas se corrigen por lote; salir con cambios pregunta.

## Tasks
- [x] T1 (S1, S3): lista, formulario y detalle
- [x] T2 (S2): cámara con recuadro y servicio de reconocimiento
- [x] T3: sin micrófono, almacenamiento ni red en los permisos

## Log
- L1 (2026-12-26): cámara propia (`camera`) en lugar de la del sistema: se toma con un toque y el recuadro guía el encuadre.
- L2 (2026-12-26): `flutter test` pasa con 31 tests, con letra x1 y x2 y el modelo real. En el celular se creó un producto con foto. El teléfono estaba apoyado sobre la mesa, así que la foto salió negra: falta verla con un producto delante.
