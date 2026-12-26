# ODD (Organic-Driven Development)

La ceremonia crece con el riesgo del cambio, no con la costumbre.

1. **Autorizar:** las preguntas, revisiones y propuestas son solo lectura.
2. **Explorar:** leer el código y los documentos en proporción a la tarea.
3. **Resolver dudas:** investigar primero; preguntar con opciones y una recomendación.
4. **Clasificar:** pequeño (se entiende con la petición y el `git diff`) o grande (cruza capas, cambia la base de datos o necesita varias sesiones). Tocar el esquema, el stock, el dinero o la copia de seguridad siempre es grande.
5. **Registrar:** si es grande, crear `odd/tasks/Tnn-<tema>.md` y sumarlo a `odd/backlog.md` antes de escribir código.
6. **Implementar:** en su rama, tarea a tarea, con el test primero en las reglas de negocio.
7. **Cerrar:** marcar las tareas y anotar qué se verificó (comando y resultado), qué falló y qué quedó pendiente.

Cada documento tiene cabecera (Nivel, Estado, Depende de, Rama), **Specs** con criterios «Acepta», **Tasks** y **Log**. El Log solo crece: no se reescriben entradas. Solo se anota como verificado lo que se observó.
