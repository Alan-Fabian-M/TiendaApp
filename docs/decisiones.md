# Decisiones

- **D1 · Forma de pago (2026-12-26).** «QR y físico» es cómo paga el cliente: QR o efectivo. La app lo anota, pero no comprueba que el dinero llegó al banco.
- **D2 · Moneda (2026-12-26).** Solo bolivianos, con centavos. No hay nada que configurar.
- **D3 · Cantidades (2026-12-26).** Unidades enteras. Vender por peso exigiría cambiar la base de datos.
- **D4 · Copia de seguridad (2026-12-26).** Manual, en un archivo con datos y fotos. Restaurar reemplaza todo y pide confirmación. Se desactiva la copia automática de Android para que nada salga sin que la persona lo decida.
- **D5 · Vencimiento por lote (2026-12-26).** Cada compra puede vencer en otra fecha, así que la fecha va en el lote y no en el producto. Se vende primero lo que vence antes.
- **D6 · Reconocimiento en el celular (2026-12-26).** MobileNetV3 convierte cada foto en un vector y se compara con los guardados. No usa internet ni requiere entrenamiento. Puede confundir envases casi iguales: por eso muestra alternativas y la persona elige.
- **D7 · Sin gestor de estado externo (2026-12-26).** Alcanza con los repositorios y un `ChangeNotifier`; menos piezas que mantener.
- **D8 · Integración (2026-12-26).** Un Pull Request por tarea, unido cuando los tests pasan. Repositorio público.
