# Contribuir a Manada Skills

¡Gracias por sumar! Las reglas son pocas:

1. **Una carpeta por skill**: `skills/<nombre>/SKILL.md`, con `references/` opcional. El nombre va en kebab-case y coincide con el campo `name`.
2. **Frontmatter válido** (YAML): `name` y `description`. La `description` dice qué hace el skill y cuándo invocarlo, en español, y termina con una frase corta en inglés.
3. **Sin datos personales ni privados**: nada de nombres de personas, emails, teléfonos, rutas locales (`C:\...`, `/home/...`), IDs de cuentas (publicidad, bases de datos), claves, tokens ni nombres de proyectos privados. Usá placeholders (`<PROJECT_REF>`, `<AD_ACCOUNT_ID>`) y ejemplos neutros ("un SaaS", "un marketplace de servicios a domicilio").
4. **Neutral de stack y de proyecto**: si el skill depende de una herramienta opcional (un MCP, un índice de código, una memoria), explicá qué hacer si no está.
5. **Probado**: usalo en al menos una tarea real antes de abrir el PR y contá en la descripción del PR cómo lo probaste.
6. **Actualizá el índice**: fila en `README.md` y entrada en `skills.json` (`name`, `title_es`, `title_en`, `desc_es`, `desc_en`, `category`).

Categorías actuales: `Orquestación`, `Calidad y seguridad`, `Producto`, `Marketing`. Si tu skill no encaja, proponé una nueva en el PR.

---

**English**: one folder per skill (`skills/<name>/SKILL.md`), valid `name`/`description` frontmatter (Spanish plus one English sentence), no personal or private data, stack/project-neutral, tested on a real task, and update `README.md` + `skills.json`.
