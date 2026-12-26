# Decisiones

- **D1 · Forma de pago (2026-12-26).** «QR y físico» es cómo paga el cliente: QR o efectivo. La app lo anota, pero no comprueba que el dinero llegó al banco.
- **D2 · Moneda (2026-12-26).** Solo bolivianos, con centavos. No hay nada que configurar.
- **D3 · Cantidades (2026-12-26).** Unidades enteras. Vender por peso exigiría cambiar la base de datos.
- **D4 · Copia de seguridad (2026-12-26).** Manual, en un archivo con datos y fotos. Restaurar reemplaza todo y pide confirmación. Se desactiva la copia automática de Android para que nada salga sin que la persona lo decida.
- **D5 · Vencimiento por lote (2026-12-26).** Cada compra puede vencer en otra fecha, así que la fecha va en el lote y no en el producto. Se vende primero lo que vence antes.
- **D6 · Reconocimiento en el celular (2026-12-26).** MobileNetV3 convierte cada foto en un vector y se compara con los guardados. No usa internet ni requiere entrenamiento. Puede confundir envases casi iguales: por eso muestra alternativas y la persona elige.
- **D7 · Sin gestor de estado externo (2026-12-26).** Alcanza con los repositorios y un `ChangeNotifier`; menos piezas que mantener.
- **D8 · Integración (2026-12-26).** Un Pull Request por tarea, unido cuando los tests pasan. Repositorio público.
- **D9 · Cambio de modelo (2026-12-26, reemplaza el modelo de D6).** TinyCLIP ViT-M/32 en vez de MobileNetV3: con una sola foto guardada acierta más desde otro ángulo (58 % frente a 36 %) y en envases (69 % frente a 51 %). Cuesta unos 37 MB más de instalación. Se midieron también DINOv2-S y mezclas de varios modelos: no lo superaron. Lo guardado se recalcula solo desde las fotos.
- **D10 · Aprender al corregir (2026-12-26).** Ninguna foto muestra todos los lados: cuando la persona corrige el resultado, esa foto se suma al producto, hasta 10. Con tres fotos el acierto desde otro ángulo sube a 73 %.
- **D11 · Diseño para personas mayores (2026-12-26).** Letra desde 17, precio destacado, botones de 64 y ninguna función en menús ocultos. Al vender, la cantidad aparece en la misma fila en vez de mover el producto arriba. Se acepta ver menos productos por pantalla a cambio de leerlos y tocarlos sin error.
