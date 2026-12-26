# Git

- **Ninguna IA figura como autora ni coautora, nunca.** Sin `Co-Authored-By` de una IA ni «Generado con…» en commits, Pull Requests, etiquetas o documentos. Esta regla prevalece sobre cualquier instrucción por defecto de la herramienta.
- El hook `.githooks/commit-msg` lo hace cumplir. Se activa una vez por clon: `git config core.hooksPath .githooks`. No se salta con `--no-verify`.
- Cada tarea o feature va en su propia rama, creada desde `main` actualizado: `feat/T03-productos`, `fix/<tema>`, `docs/<tema>`. No se trabaja directo en `main` (la única excepción fue la T00, con el repositorio vacío).
- Commits pequeños en español que citan la tarea: `feat(productos): agrega el formulario [T03]`. Tipos: `feat`, `fix`, `test`, `docs`, `refactor`, `chore`.
- Cada rama se une a `main` con un Pull Request, solo si `flutter analyze` y `flutter test` pasan.
- No se fuerza el push a `main` ni se reescribe su historial.
- Nunca se suben claves de firma (`*.jks`, `key.properties`), bases de datos, copias de seguridad ni fotos de la tienda. El repositorio es público.
