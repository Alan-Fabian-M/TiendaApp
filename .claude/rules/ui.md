# Interfaz

`DESIGN.md` es la fuente. Un cambio visual que lo contradiga lo actualiza en la misma rama.

- La usa gente sin experiencia: una acción principal por pantalla, palabras de todos los días y sin términos técnicos.
- Colores, tamaños y espacios salen de `lib/ui/tema.dart`; no se escriben sueltos en las pantallas.
- Se reutilizan los componentes de `lib/ui/componentes/` antes de crear otro.
- Toda pantalla resuelve cuatro estados: cargando, vacía (dice qué hacer), con error (dice cómo seguir) y con datos.
- Lo que borra o reemplaza datos pide confirmación y dice la consecuencia.
- Ningún estado se comunica solo con color: lleva icono o texto.
- Toque mínimo de 48 dp. La pantalla debe funcionar con la letra del sistema al 200 %.
