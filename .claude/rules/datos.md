# Datos

- **Dinero:** enteros en centavos. Nunca `double`. Se muestra como `Bs 12,50`.
- **Cantidades:** enteros mayores que cero. No hay venta por peso.
- **Stock:** es la suma de `lotes.cantidad`; no se guarda en el producto. Nunca queda negativo.
- **Salida de stock:** primero el lote vigente que vence antes, luego los que no tienen vencimiento y al final los vencidos; entre iguales, el más antiguo.
- **Venta:** se guarda en una sola transacción con el nombre y el precio de ese momento, y registra de qué lote salió cada unidad. Anularla devuelve cada unidad a su lote; no se borra.
- **Compra:** «por llegar» no cambia el stock. Al recibirla crea un lote por línea, una sola vez.
- **Producto con historial:** se archiva, no se borra.
- **Fechas:** los días (compra, vencimiento) son texto `AAAA-MM-DD`; los momentos son milisegundos.
- **Esquema:** cada cambio sube la versión y agrega una migración que conserva los datos, con su test.
