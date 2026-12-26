# T00 · Base del proyecto y reglas
Nivel: grande · Estado: cerrada
Depende de: — · Rama: `main` (repositorio vacío)

## Specs
- S1: proyecto creado con el comando de Flutter, para Android — Acepta: compila y abre en el celular.
- S2: ninguna IA como coautora — Acepta: el hook rechaza un commit con `Co-Authored-By` de una IA y acepta uno normal.
- S3: contexto y reglas escritos — Acepta: existen `CLAUDE.md`, `.claude/rules/`, `docs/decisiones.md` y el backlog.

## Tasks
- [x] T1 (S1): `flutter create --platforms=android` y dependencias
- [x] T2 (S2): regla y hook `commit-msg`
- [x] T3 (S3): documentos

## Log
- L1 (2026-12-26): «una aplicación en Flutter […] donde va a llevar la cuenta de lo que se vende por QR y por físico […] simple pero bonita y que guíe a la persona […] base de datos con sqlite en el celular […] si saca una foto con la aplicación le tiene que salir el producto más parecido».
- L2 (2026-12-26): «que cada tasks o feature que agreguen creen su rama hagan commit y que no se coloquen como co-autor […] reglas, documentos importantes […] claude.md […] y también un design.md pero completo».
- L3 (2026-12-26): `compileSdk` pasa a 37 porque lo exige `flutter_local_notifications`. Verificado: el hook rechaza un `Co-Authored-By` de IA y acepta un commit normal y uno con una persona; la app compila y se instala en un Samsung SM-S906E (Android 16).
