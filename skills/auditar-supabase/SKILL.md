---
name: auditar-supabase
description: |
  Auditoría de seguridad end-to-end de una base Supabase: RLS, grants reales, PoC de exposición con anon key, mapeo de acceso desde las apps cliente (web/móvil), generación de migración de remediación idempotente en branch nueva, validación opcional con JWT reales, y reporte escrito en el repo.

  Invocar SIEMPRE cuando el usuario diga /auditar-supabase, "auditá supabase", "revisá el RLS", "seguridad de la base", "auditoría de base de datos", "hay agujeros en la base", "revisá la seguridad de supabase", "RLS de supabase", "está la base expuesta", "revisá los permisos de supabase", o cuando cambie el schema y quiera verificar que no rompió el aislamiento. También invocar proactivamente si el usuario menciona que aplicó una migración y quiere chequear que todo sigue cerrado.

  End-to-end Supabase security audit: RLS, real grants, read-only exposure PoC, idempotent remediation migration and a written report.
---

# auditar-supabase

Auditoría de seguridad de una base Supabase. Sigue 6 fases en orden. El flujo es autónomo pero pide OK explícito antes de cualquier escritura a prod.

> Contexto típico: una o más apps cliente (web, móvil) que leen Supabase directo con la anon/publishable key + un backend que usa `service_role`. Antes de empezar, identificá los repos de las apps y del backend.
> MCP requerido: `mcp__supabase__*`. Si no está disponible, abortar con aviso claro.

---

## Reglas duras (leer antes de empezar)

1. **PoC SIEMPRE read-only.** El PoC de exposición nunca escribe, actualiza ni borra datos. Solo GET.
2. **Nunca aplicar migración a prod sin OK explícito del usuario.** Prod tiene usuarios reales. Mostrar la migración propuesta y esperar confirmación antes de llamar a `apply_migration`.
3. **Si hay que escribir data de test en prod:** pedir OK explícito, limpiar todo después con DELETE verificado (0 filas).
4. **"RLS off + grant" ≠ "RLS on sin policy".** Son opuestos: el primero es un agujero abierto; el segundo es cerrado correctamente (solo service_role pasa). No confundirlos en el reporte.
5. **La migración siempre va en branch nueva.** Nunca commitear directo a main.
6. **Si `mcp__supabase__*` no está disponible:** avisar claramente y abortar. Este skill no funciona sin el MCP de Supabase.

---

## Fase 1 — Recon de advisors

Correr `mcp__supabase__get_advisors` con `type=security`.

Clasificar los resultados por nivel:

| Nivel | Descripción |
|-------|-------------|
| ERROR | Crítico, exploitable |
| WARN  | Riesgo medio, revisar |
| INFO  | Mejora recomendada |

Hallazgos críticos a marcar con prioridad máxima:
- `rls_disabled_in_public` — tabla pública con RLS apagado
- `rls_policy_always_true` — policy con `USING(true)` en tabla sensible
- `sensitive_columns_exposed` — columnas sensibles visibles
- `anon_security_definer_function_executable` — función SECURITY DEFINER ejecutable por anon

Mostrar tabla de hallazgos clasificados antes de continuar. Si no hay ERRORs, seguir igual (puede haber WAGs o exposición real que los advisors no detectan).

---

## Fase 2 — Verificar exposición REAL

Los advisors son teoría. Esta fase confirma si hay agujero explotable HOY.

### 2a. Grants reales

Para cada tabla flaggeada en Fase 1 (y cualquier tabla pública sospechosa), ejecutar via `mcp__supabase__execute_sql`:

```sql
SELECT grantee, table_schema, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE table_schema = 'public'
  AND grantee IN ('anon', 'authenticated')
  AND table_name = '<tabla>'
ORDER BY grantee, privilege_type;
```

Criterio: **RLS apagado + grant SELECT/INSERT/UPDATE/DELETE a anon = agujero real**. Documentarlo así en el reporte.

Criterio complementario: **RLS on + sin policies = cerrado** (solo service_role bypassa RLS). NO reportarlo como agujero.

### 2b. PoC read-only

Obtener:
- Publishable key: `mcp__supabase__get_publishable_keys`
- Project URL: `mcp__supabase__get_project_url`

Para cada tabla con agujero confirmado, ejecutar un GET sin autenticación:

```bash
curl -s \
  -H "apikey: <publishable_key>" \
  -H "Authorization: Bearer <publishable_key>" \
  "<project_url>/rest/v1/<tabla>?select=count" \
  | python -c "import sys,json; d=json.load(sys.stdin); print(d[0].get('count','?'))"
```

Reportar: **"anon leyó N filas de `<tabla>` sin login"**.

Si la tabla devuelve 0 con RLS on, confirmarlo: "tabla cerrada correctamente".

---

## Fase 3 — Mapear acceso desde las apps

El objetivo es saber qué tablas necesitan policies de lectura (las que las apps cliente leen directo) vs. las que solo pasa el backend (que usa service_role y bypassa RLS de todas formas).

### 3a. Buscar acceso directo desde las apps

```bash
# Para cada app cliente (ajustá ruta y extensiones a tu stack: *.kt, *.ts, *.tsx, *.swift, *.dart...)
grep -rn '\.from("' /path/to/<app>/src --include="*.kt" --include="*.ts" --include="*.tsx" | grep -v "^\s*//"
```

Extraer los nombres de tabla únicos de cada match.

### 3b. Buscar subscripciones realtime

```bash
# Kotlin: postgresChangeFlow / table = "..."  ·  JS/TS: .on('postgres_changes', { table: '...' })
grep -rn 'postgresChangeFlow\|postgres_changes\|table = "' /path/to/<app>/src
```

Las tablas con realtime necesitan policies `SELECT WHERE auth.uid() = <campo_owner>` — el canal de realtime corre autenticado, así que una policy de owner funciona correctamente.

### 3c. Clasificar

Producir dos listas:

| Categoría | Tablas | Policy necesaria |
|-----------|--------|-----------------|
| Leídas directo por app | ... | SELECT con filtro owner o USING(true) si es catálogo |
| Realtime | ... | SELECT WHERE auth.uid() = user_id |
| Solo backend (service_role) | ... | RLS on sin policy (cerrado) |

> **Nota clave:** si el backend usa `service_role`, este que bypassa RLS por diseño. Prender RLS en cualquier tabla no rompe el backend. Solo afecta a `anon` y `authenticated`.

---

## Fase 4 — Generar migración de remediación

### 4a. Preparar branch

```bash
cd /path/to/<repo-con-migraciones>
git checkout -b fix/rls-audit-$(date +%Y%m%d)
```

### 4b. Generar el archivo SQL

Crear `supabase/migrations/<timestamp>_rls_remediation.sql` en el repo que tenga las migraciones.

Leer `references/migration-template.sql` para los patrones exactos. Resumen de patrones:

**Tablas de catálogo** (referencia pública, ej. `categories`, `service_types`):
```sql
ALTER TABLE public.<tabla> ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "allow_anon_select" ON public.<tabla>;
CREATE POLICY "allow_anon_select" ON public.<tabla>
  FOR SELECT USING (true);
```

**Tablas por dueño** (usadas en realtime, ej. `bookings`, `notifications`):
```sql
ALTER TABLE public.<tabla> ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "owner_select" ON public.<tabla>;
CREATE POLICY "owner_select" ON public.<tabla>
  FOR SELECT USING (auth.uid() = user_id);
```

**Tablas sensibles solo-backend** (ej. `audit_log`, `payments`):
```sql
ALTER TABLE public.<tabla> ENABLE ROW LEVEL SECURITY;
-- Sin policies: RLS on + sin policy = cerrado para anon y authenticated.
-- service_role bypassa RLS de todas formas.
```

**Drop de policies USING(true) peligrosas:**
```sql
DROP POLICY IF EXISTS "<nombre_policy_peligrosa>" ON public.<tabla>;
```

**Revoke EXECUTE en funciones SECURITY DEFINER expuestas a anon:**
```sql
REVOKE EXECUTE ON FUNCTION public.<funcion>(<args>) FROM anon;
```

Todo debe ser idempotente (`DROP POLICY IF EXISTS`, `CREATE POLICY IF NOT EXISTS` o bloques `DO $$`).

### 4c. NO aplicar sin OK

Mostrar el contenido completo del SQL generado y preguntar:
> "Esta es la migración propuesta. ¿La reviso con vos antes de aplicar, o la aplicamos a prod ahora?"

Solo si el usuario dice que sí, llamar a `mcp__supabase__apply_migration` con el contenido del SQL.

---

## Fase 5 — Validar con sesiones reales (OPCIONAL)

Solo ejecutar esta fase si el usuario da OK explícito y proporciona credenciales de test (email/password de dos usuarios de prueba con roles distintos, ej. un cliente y un proveedor).

Leer `references/jwt-matrix.md` para el snippet de mint-JWT y la matriz de casos de prueba completa.

### 5a. Mintear tokens

```bash
# Token de cliente
curl -s -X POST "<project_url>/auth/v1/token?grant_type=password" \
  -H "apikey: <publishable_key>" \
  -H "Content-Type: application/json" \
  -d '{"email":"<email_cliente>","password":"<pass_cliente>"}' \
  | python -c "import sys,json; d=json.load(sys.stdin); print(d.get('access_token','ERROR'))"
```

Repetir para el profesional.

### 5b. Correr matriz de lecturas

Para cada tabla crítica, verificar con el token del cliente y el del profesional:

| Tabla | Cliente (propio) | Cliente (ajeno) | Profesional (propio) | anon |
|-------|-----------------|-----------------|----------------------|------|
| bookings | ✓ N filas | 0 filas | ✓ N filas | 0 filas |
| notifications | ✓ N filas | 0 filas | ✓ N filas | 0 filas |
| categories | ✓ N filas | — | ✓ N filas | ✓ N filas |
| audit_log | 0 filas | 0 filas | 0 filas | 0 filas |

Resultado esperado: cada user ve solo lo suyo, catálogo es legible para todos, tablas sensibles dan 0 para todos excepto service_role.

### 5c. Test de realtime en vivo (solo si el usuario lo pide explícitamente)

1. Pedir OK del usuario antes de insertar cualquier fila en prod.
2. Insertar fila de prueba via `mcp__supabase__execute_sql`.
3. Verificar que llega al device del usuario.
4. **Limpiar obligatoriamente:** DELETE de la fila insertada, verificar 0 filas con `SELECT COUNT(*)`.

---

## Fase 6 — Reporte + memoria

### 6a. Escribir el reporte

Crear `docs/security/<YYYY-MM-DD>-auditoria-supabase.md` en el repo (o donde el equipo guarde sus reportes de QA/seguridad):

```markdown
---
fecha: <YYYY-MM-DD>
tipo: auditoria-seguridad
proyecto: <nombre del proyecto>
veredicto: 🔴 / 🟡 / 🟢
---

# Auditoría Supabase — <fecha>

## Veredicto: 🔴 Crítico / 🟡 Warnings / 🟢 Limpio

## Hallazgos

| # | Tabla | Tipo | Nivel | PoC | Estado |
|---|-------|------|-------|-----|--------|
| 1 | ... | rls_disabled_in_public | ERROR | anon leyó N filas | pendiente-fix |

## Migración propuesta

`supabase/migrations/<timestamp>_rls_remediation.sql`

[Pegar SQL o link al archivo]

## Estado

- [ ] Migración aplicada a prod
- [ ] Validación post-aplicación completada
```

Veredicto:
- 🔴 hay ERRORs con exposición confirmada por PoC
- 🟡 solo WAGs o exposición teórica sin PoC exitoso
- 🟢 sin hallazgos o ya remediado y validado

### 6b. Guardar en memoria (opcional)

Si usás una herramienta de memoria persistente entre sesiones, guardá un resumen:

```
"Auditoría Supabase <fecha> — veredicto: <color>. Hallazgos: <lista breve>. Migración: <path o 'no necesaria'>. Estado: <pendiente-aplicar/aplicado/sin-hallazgos>."
```

---

## Referencias

- `references/migration-template.sql` — template comentado con todos los patrones de remediación, listo para copiar y adaptar
- `references/jwt-matrix.md` — snippet curl de mint-JWT + tabla completa de casos de validación

Leer solo la referencia relevante para la fase actual.
