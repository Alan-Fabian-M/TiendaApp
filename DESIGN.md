# Diseño de Mi Tienda

Fuente única del diseño. El código lo aplica en `lib/ui/tema.dart` y `lib/ui/componentes/`. Si una pantalla necesita algo que no está aquí, primero se agrega aquí.

## 1. Para quién y para qué
Quien atiende la tienda, a menudo sin experiencia con aplicaciones, de pie, con clientes esperando y una mano ocupada. Necesita tres respuestas rápidas: **cuánto cuesta, cuánto queda, cuánto vendí hoy.**

### Principios
1. **Una acción principal por pantalla**, abajo, grande y al alcance del pulgar.
2. **Decir qué hacer**, no solo qué pasa. Toda pantalla vacía o con error indica el siguiente paso.
3. **Palabras de la tienda:** «Me pagaron», «Llegó el pedido». Nunca «registro», «embedding» o «sincronizar».
4. **Pedir lo mínimo.** Un producto se crea con nombre y precio; lo demás es opcional y lo dice.
5. **Se puede corregir.** Una venta se anula; borrar o reemplazar datos siempre se confirma.
6. **La persona decide.** La foto propone productos; no vende sola.

## 2. Color
Solo tema claro: se usa de día, en mostrador. Todos los pares de texto cumplen contraste 4,5:1.

| Nombre | Valor | Uso |
|---|---|---|
| `petroleo` | `#0F4C5C` | Color principal: botones, barra, selección |
| `petroleoSuave` | `#DCEBEE` | Fondo de elementos seleccionados e iconos |
| `ambar` | `#F2A541` | Botón «Buscar con foto»; siempre con texto `tinta` |
| `tinta` | `#17252A` | Texto principal |
| `tintaSuave` | `#51636A` | Texto secundario |
| `fondo` | `#F3F6F6` | Fondo de pantalla |
| `superficie` | `#FFFFFF` | Tarjetas y campos |
| `borde` | `#D3DCDE` | Líneas y contornos decorativos |
| `efectivo` / `efectivoSuave` | `#1E6B3C` / `#E0F1E6` | Pago en efectivo, éxito |
| `qr` / `qrSuave` | `#5B3FA6` / `#EAE4F8` | Pago por QR |
| `aviso` / `avisoSuave` | `#8A4B00` / `#FDEBD0` | Stock bajo, vence pronto |
| `peligro` / `peligroSuave` | `#B3261E` / `#FBE3E1` | Vencido, sin stock, anular, error |

El color nunca va solo: cada estado lleva icono y texto.

## 3. Letra
Roboto, la del sistema: no hay que descargar nada. Los números de dinero usan cifras de ancho fijo.

| Estilo | Tamaño / peso | Uso |
|---|---|---|
| `cifra` | 40 / 700 | Precio en el resultado de la foto, total de una venta |
| `titulo` | 24 / 700 | Título de pantalla, total del día |
| `subtitulo` | 20 / 600 | Nombre del producto, secciones |
| `cuerpo` | 17 / 400 | Texto general |
| `boton` | 18 / 600 | Botones |
| `apoyo` | 15 / 400 | Ayudas y datos secundarios. Es el mínimo |

Respeta el tamaño de letra del sistema hasta 200 %: los textos bajan de línea; no se recortan precios ni cantidades.

## 4. Espacio, forma y movimiento
- Espacios: 4, 8, 12, 16, 24, 32. Margen de pantalla: 16.
- Esquinas: 12 en campos y botones, 16 en tarjetas, 24 arriba en hojas inferiores.
- Sin sombras: las tarjetas se separan por el fondo y un borde de 1.
- Toque mínimo 48; botón principal 56 de alto; botones de Inicio, 112.
- Movimiento: solo el propio de Android entre pantallas. Nada parpadea.
- Iconos: Material redondeados, siempre con texto, salvo volver, más y menos (con etiqueta para lector de pantalla).

## 5. Componentes

| Componente | Qué es | Reglas |
|---|---|---|
| `BotonPrincipal` | Botón lleno, ancho completo, 56 | Uno por pantalla. Mientras guarda muestra un indicador y no se puede tocar dos veces |
| `BotonSecundario` | Botón con contorno, 56 | Alternativa a la acción principal |
| `BotonGrande` | Tarjeta de Inicio con icono y texto | «Vender» en `petroleo`, «Buscar con foto» en `ambar` |
| `FotoProducto` | Foto cuadrada o icono de reemplazo | 56 en listas, 96 en detalle |
| `FilaProducto` | Foto, nombre, precio y stock | Toda la fila se toca |
| `EtiquetaEstado` | Icono, texto y fondo suave | «Quedan 3», «Sin stock», «Vence en 5 días», «Vencido» |
| `SelectorCantidad` | Menos, número y más | De 1 al máximo posible |
| `EstadoVacio` | Icono, título, explicación y acción | En toda lista sin datos |
| `EstadoError` | Qué pasó y «Intentar de nuevo» | Sin mensajes técnicos |
| `confirmar()` | Diálogo con la consecuencia | Los botones repiten el verbo: «Anular venta» y «No, volver» |
| `avisar()` | Mensaje breve abajo | Confirma lo hecho: «Venta guardada» |

## 6. Navegación
Cuatro pestañas abajo, siempre con texto: **Inicio · Productos · Compras · Ventas**. «Vender», «Buscar con foto» y los formularios se abren encima, a pantalla completa, con flecha para volver. Salir de un formulario o una venta con cambios pregunta antes de perderlos.

## 7. Pantallas

### Inicio
1. Título «Mi Tienda» y menú con «Copia de seguridad» y «Ver la guía».
2. Botones grandes: «Vender» y «Buscar con foto».
3. «Hoy vendiste»: total, y debajo Efectivo y QR por separado.
4. «Para revisar»: vencidos, por vencer y stock bajo. Cada fila abre el producto. Se ven 5 y «Ver todo».
- Sin productos: «Empieza agregando tu primer producto» y su botón.
- Sin avisos: «Todo en orden».

### Productos
Buscador, lista de `FilaProducto` y botón «Agregar producto».
- Vacía: «Todavía no tienes productos».
- Sin resultados: «No encontramos "…"».

### Formulario de producto
Fotos (hasta 10, contando las que la app aprende al buscar; «Toma 3 o más, de distintos lados, y lo reconocerá mucho mejor»), Nombre*, Precio de venta*, Cantidad que tienes, «Avísame cuando queden» (5 si no se cambia), Fecha de compra (opcional), Fecha de vencimiento (opcional). Al editar, la cantidad y las fechas no aparecen: se cambian desde el detalle, por lote.
- Errores bajo cada campo: «Escribe el nombre», «Escribe un precio mayor que 0».

### Detalle de producto
Fotos, nombre, precio, stock y estado. «Lo que tienes», por vencimiento. Cada grupo se toca para corregir su cantidad o sus fechas, y «Agregar cantidad» suma otro. Acciones: «Editar» y «Quitar producto» en la barra; «Vender» abajo.

### Cámara
Vista previa con un recuadro cuadrado, «Pon el producto dentro del cuadro» y un botón redondo con texto «Tomar foto». Se guarda solo lo que está en el recuadro. La misma cámara sirve para agregar fotos y para buscar.

### Buscar con foto
1. Se abre la cámara directamente.
2. «Buscando…».
3. **Resultado:** foto, nombre, precio en `cifra` y stock. Botones «Vender este» y «Tomar otra foto». Debajo, «¿No es este?» con hasta 2 alternativas.
- Con dudas: «No estoy seguro. ¿Es alguno de estos?», sin destacar ninguno, con hasta 3 y «Agregar producto nuevo». Es preferible preguntar a no mostrar nada.
- Si la persona corrige (toca otro o lo busca por nombre), la foto se suma a ese producto y se dice: «Recordaré esta foto para reconocerlo mejor la próxima vez.»
- Nada parecido: «No reconocí el producto», con «Tomar otra foto», «Buscar por nombre» y «Agregar producto nuevo».
- Sin fotos guardadas: «Primero agrega fotos a tus productos».
- Sin permiso de cámara: explica cómo darlo y ofrece buscar por nombre.

### Vender
1. **Productos:** buscador, botón de foto y lista. Tocar agrega 1. Lo agregado queda arriba con `SelectorCantidad`. Sin stock no se puede agregar y lo dice.
2. Abajo, fijo: total y «Cobrar».
3. **«¿Cómo te pagaron?»:** total en `cifra` y dos botones, «Efectivo» y «QR». Con QR pregunta antes de guardar: «Revisa que llegó el pago» → «Sí, ya llegó» o «Todavía no».
4. **«Venta guardada»:** total, forma de pago, «Nueva venta» y «Listo». Si algo quedó con stock bajo, lo dice ahí mismo.
- Vencido: se advierte al agregarlo; la persona decide.

### Ventas
Filtro Hoy, 7 días y 30 días; total, Efectivo y QR; lista por hora. El detalle permite «Anular venta»: «Los productos vuelven al stock». La anulada sigue visible, tachada, con su etiqueta, y no suma.

### Compras
Secciones «Por llegar» y «Anteriores» (recibidas y canceladas). «Nueva compra»: proveedor (opcional), productos, cantidad, costo por unidad (opcional) y vencimiento (opcional). Un producto que no existe se crea ahí mismo. Al final, dos botones: «Ya llegó, sumar a lo que tengo» y «Todavía no llega».
- «Llegó el pedido» deja ajustar cantidades y vencimientos y suma el stock. Una compra por llegar se puede cancelar.
- Vacía: «Anota aquí lo que pides a tus proveedores».

### Copia de seguridad
«Guardar copia» y «Restaurar copia», con la fecha de la última. Restaurar confirma: «Se reemplaza todo lo que hay ahora en la aplicación».

### Guía de primer uso
Tres pasos con «Siguiente» y «Saltar»: agrega productos, vende, busca con una foto. Se puede volver a ver desde Inicio.

## 8. Textos
- De tú, frases cortas, sin signos de alarma ni culpas: «Escribe un precio», no «Precio inválido».
- Botones con verbo: «Guardar producto», no «Aceptar».
- Dinero: `Bs 1.234,50`. Fechas: «5 ene 2027», «Hoy», «Mañana». Cantidades: «Queda 1», «Quedan 3».
- Errores: qué pasó y qué hacer. «No se pudo guardar. Intenta de nuevo».

## 9. Avisos del celular
- El permiso se ofrece en «Para revisar» de Inicio cuando hay algo que avisar: «¿Te aviso en el celular?», con «Sí, avísame» y «Ahora no». No interrumpe ni se repite tras responder.
- Se junta todo en un aviso por día.
- Vencimiento: 7 días antes y el mismo día, cerca de las 9:00. Stock bajo: al terminar la venta que lo provoca, una sola vez hasta reponer.
- Sin permiso, los avisos siguen en Inicio.

## 10. Accesibilidad
Contraste 4,5:1 en texto y 3:1 en iconos y bordes de campos; toque de 48; nombre para lector de pantalla en fotos y botones de icono; orden de lectura igual al visual; letra al 200 % sin cortes; ningún límite de tiempo.
