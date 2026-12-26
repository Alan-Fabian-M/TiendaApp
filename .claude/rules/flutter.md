# Flutter

- Solo Android. Material se importa de `package:material_ui/material_ui.dart`, no de `package:flutter/material.dart`.
- Código, nombres y textos en español.
- Capas: `lib/datos/` (SQLite y reglas, sin widgets), `lib/servicios/` (cámara, reconocimiento, avisos, copia), `lib/ui/` (pantallas y componentes). La interfaz no escribe SQL.
- El trabajo pesado (decodificar imágenes, calcular embeddings) no bloquea la interfaz.
- Tras un `await`, comprobar `mounted` antes de usar `context`.
- Antes de agregar una dependencia, ver si ya se resuelve con lo que hay.
- La app no usa internet: la versión final no declara el permiso `INTERNET`.
- El trabajo en otro isolate se lanza desde una función que solo recibe datos simples; un cierre dentro de un método arrastra la base abierta y falla solo en el celular.
