# Mi Tienda

App Android en Flutter para una tienda de barrio: registra ventas (pago por QR o efectivo), stock, vencimientos y compras, y encuentra un producto con una foto. La usan personas sin experiencia con aplicaciones. Todo vive en el celular, sin internet ni cuentas.

## Dónde está cada cosa
- `DESIGN.md`: diseño completo (colores, letra, componentes, pantallas, textos).
- `docs/decisiones.md`: qué se decidió y por qué.
- `odd/backlog.md`: orden y estado del trabajo; el detalle está en `odd/tasks/`.
- `.claude/rules/`: `git.md`, `odd.md`, `flutter.md`, `datos.md`, `ui.md`. Son obligatorias.

## Reglas que no se rompen
1. Ninguna IA figura como autora o coautora en commits ni Pull Requests.
2. Cada tarea o feature en su propia rama; a `main` se llega por Pull Request con los tests en verde.
3. El dinero va en centavos enteros y el stock nunca queda negativo.
4. Los datos de la tienda no salen del celular, salvo la copia que la persona guarda a mano.

## Comandos
```
git config core.hooksPath .githooks   # una vez por clon
flutter pub get
flutter analyze
flutter test
flutter run                           # con el celular conectado
flutter build apk --release --split-per-abi
```

## Código
- `lib/datos/`: SQLite, modelos y reglas de negocio.
- `lib/servicios/`: reconocimiento por foto, avisos y copia de seguridad.
- `lib/ui/`: tema, componentes y pantallas.
- `test/`: los tests de datos usan `sqflite_common_ffi`, sin celular.
