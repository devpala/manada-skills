---
name: auditar-codigo
description: >-
  Auditoría técnica de código 100% autónoma para cualquier repo (cualquier stack: Kotlin/Android,
  Next.js/TypeScript, Python, Go, etc.). Lee todo el código del repo actual, lanza 6 agentes de
  análisis en paralelo (arquitectura, bugs, performance, seguridad, deuda técnica, testing), y escribe
  un reporte completo con propuestas priorizadas en docs/auditorias/<YYYY-MM-DD>-auditoria.md (o la
  carpeta de notas que el usuario indique). Cero intervención del usuario — corre de punta a punta sin
  preguntar nada. Invocar SIEMPRE que el usuario diga "/auditar-codigo", "auditá el código", "analizá
  el código y proponé mejoras", "auditoría de código", "qué mejorarías del código", "propuestas de
  mejora técnica", "code audit", "hacé una auditoría", "revisá el código y decime qué mejorarías",
  "analizá todo el código", o pida un análisis técnico profundo del codebase. NO usar para: fixear o
  implementar código (trabajo normal), mejoras de producto o UX (eso es otro flujo de producto),
  review de un diff o PR puntual (eso es /code-review), ni para preguntas sobre el código (respondé
  directamente). Fully autonomous code audit: six parallel read-only agents (architecture, bugs,
  performance, security, tech debt, testing) produce a prioritized written report.
allowed-tools: Read Write Edit Bash Glob Grep Agent
---

# Auditar Código

Auditoría técnica autónoma del codebase. Lee todo, analiza en paralelo por 6 dimensiones, y escribe el reporte en la carpeta de auditorías. No pregunta nada, no toca código.

## Flujo completo

```
Paso 1: Detectar scope (qué repo y stack)
Paso 2: Detectar commit auditado
Paso 3: Revisar reportes previos (anti-duplicación)
Paso 4: Lanzar 6 agentes en paralelo (read-only)
Paso 5: Crear carpeta de auditorías si no existe
Paso 6: Escribir reporte
Paso 7: Imprimir resumen al usuario
```

---

## Paso 1 — Detectar el scope

Corré: `basename $(pwd)` para leer el nombre del repo. Ese es el `APP_SLUG` (en kebab-case).

**Override por argumento**: si se invocó el skill con un argumento (ej. `/auditar-codigo backend` o una ruta), ese argumento tiene precedencia sobre el cwd.

Detectá el stack por los manifiestos presentes en la raíz:

| Manifiesto | stack |
|---|---|
| `build.gradle(.kts)` | Kotlin / Android (o JVM) |
| `package.json` (+ `next.config.*`) | Node / TypeScript (Next.js si aplica) |
| `pyproject.toml` / `requirements.txt` | Python |
| `go.mod` | Go |
| `Cargo.toml` | Rust |
| `Package.swift` / `*.xcodeproj` | Swift / iOS |

**Si el cwd no es un repo de código** (no hay manifiesto ni código fuente) Y no se pasó argumento: imprimí este mensaje y terminá sin hacer nada más:

```
No pude detectar un repo de código. Corré /auditar-codigo desde la raíz del repo,
o pasá la ruta como argumento: /auditar-codigo <ruta-al-repo>
```

Una vez resuelto, anotá:
- `APP_SLUG`: nombre del repo en kebab-case
- `APP_REPO_PATH`: el cwd actual (o el path del argumento)
- `APP_STACK`: el stack detectado (si es un monorepo, listá los sub-stacks)
- `AUDIT_DIR`: carpeta de reportes. Por defecto `<APP_REPO_PATH>/docs/auditorias/`. Si el usuario usa una base de notas externa (ej. una carpeta Markdown de notas) y lo indicó, usá `<base-de-notas>/Mejoras-Codigo/<APP_SLUG>/`.

---

## Paso 2 — Leer el commit auditado

```bash
git rev-parse --short HEAD 2>/dev/null || echo "sin-git"
git log -1 --format="%H %s" 2>/dev/null || echo ""
```

Guardá el hash corto como `COMMIT_SHORT`.

---

## Paso 3 — Revisar reportes previos (anti-duplicación)

Antes de analizar, leé los reportes ya existentes para no repetir lo que ya fue propuesto.

1. Revisá si existe `AUDIT_DIR`. Si existe, listá los archivos `.md`.
2. Leé el contenido de los reportes más recientes (máximo los últimos 2 para no saturar context).
3. Extraé los títulos de las propuestas ya existentes. Guardá esa lista como `PROPUESTAS_PREVIAS`.

Durante el análisis (Paso 4), cada agente debe recibir `PROPUESTAS_PREVIAS` y marcará como "ya propuesta" cualquier hallazgo que coincida en esencia con algo previo — en lugar de volver a proponerlo.

---

## Paso 4 — Lanzar 6 agentes de análisis en paralelo

Lanzá los 6 agentes **en el mismo turno**, todos read-only. Cada uno recibe:
- El path del repo a analizar (`APP_REPO_PATH`)
- El stack de la app (`APP_STACK`)
- La lista de propuestas previas a no repetir (`PROPUESTAS_PREVIAS`)
- Su dimensión específica de análisis

**Contrato de cada agente:**
- SOLO lee archivos. No modifica, no crea, no ejecuta código de la app.
- Cita evidencia real con `archivo:línea` (nunca inventar rutas o números de línea — si no encontró evidencia, no la pone).
- Si CodeGraph está disponible (existe `.codegraph/` en el repo), usa `codegraph_*` para preguntas estructurales (qué llama a qué, impacto de un cambio) antes de recurrir a grep.
- Devuelve sus hallazgos en el formato de propuesta definido abajo.
- Si no encontró problemas reales en su dimensión, devuelve una lista vacía (no inventa problemas).

### Dimensión A — Arquitectura y diseño

Prompt para el agente:

```
Analizá el código en <APP_REPO_PATH> (stack: <APP_STACK>) buscando problemas de arquitectura y diseño.

Buscá específicamente:
- Violaciones de separación de responsabilidades (ej: lógica de negocio en controllers/ViewModels que debería estar en servicios/usecases)
- Acoplamiento excesivo entre módulos o capas
- Abstracciones faltantes o mal nombradas
- Patrones de diseño rotos o mal aplicados
- Problemas de organización de carpetas/módulos
- Dependencias circulares o en la dirección equivocada
- Inconsistencias entre cómo se estructuran partes similares del código

Para Kotlin/Android: revisá MVVM, capas (data/domain/presentation), uso de coroutines, LiveData vs Flow.
Para Next.js/TS: revisá separación de api routes / services / components, server vs client components, uso de tipos, composición de hooks.

Propuestas previas a NO repetir: <PROPUESTAS_PREVIAS>

Para cada problema encontrado, devolvé:
- título: (string corto)
- prioridad: alta | media | baja
- problema: descripción del problema
- evidencia: ["archivo:línea — descripción de lo que hace el código ahí"]
- propuesta: qué cambiar concretamente
- impacto: qué mejora
- esfuerzo: S | M | L
- ya_propuesta_en: nombre del reporte previo si aplica, si no null
```

### Dimensión B — Bugs potenciales y manejo de errores

```
Analizá el código en <APP_REPO_PATH> (stack: <APP_STACK>) buscando bugs potenciales y problemas de manejo de errores.

Buscá específicamente:
- NPE / null pointer risks no manejados
- Race conditions o problemas de concurrencia
- Errores silenciados (catch vacíos, errores descartados)
- Casos borde no contemplados (null, empty, 0, -1, strings vacíos)
- Lógica de retry o timeout ausente donde hace falta
- State management que puede quedar inconsistente
- Operaciones asíncronas sin manejo de error
- Validaciones de input faltantes

Para Kotlin: revisá suspend functions sin try/catch, StateFlow sin manejo de error, coroutine scope leaks.
Para TypeScript: revisá promises sin catch, tipos any que ocultan errores, undefined no chequeado.

Propuestas previas a NO repetir: <PROPUESTAS_PREVIAS>

Mismo formato de retorno que Dimensión A.
```

### Dimensión C — Performance

```
Analizá el código en <APP_REPO_PATH> (stack: <APP_STACK>) buscando problemas de performance.

Buscá específicamente:
- Operaciones costosas en el hilo principal / render thread
- Queries N+1 o llamadas a API redundantes
- Listas sin paginación ni virtualización
- Re-renders innecesarios (en React: falta de memo/useCallback/useMemo; en Android: recomposición excesiva en Compose)
- Caché ausente donde el dato cambia poco
- Assets sin optimizar o cargados innecesariamente
- Algoritmos O(n²) o peores aplicados a colecciones que pueden crecer
- Llamadas de red síncronas o bloqueantes

Para Kotlin/Android: revisá ANR risks, Bitmap handling, LazyColumn sin keys, ViewModel recreaciones.
Para Next.js: revisá bundle size, ISR vs SSR vs SSG, middleware overhead, image optimization.

Propuestas previas a NO repetir: <PROPUESTAS_PREVIAS>

Mismo formato de retorno que Dimensión A.
```

### Dimensión D — Seguridad

```
Analizá el código en <APP_REPO_PATH> (stack: <APP_STACK>) buscando problemas de seguridad.

Buscá específicamente:
- Secrets o credenciales hardcodeadas (tokens, keys, passwords, URLs de staging)
- Datos sensibles logueados (emails, tokens, UUIDs de usuarios)
- Autenticación o autorización faltante o incompleta
- Inputs no sanitizados que pueden dar injection
- Datos sensibles en storage no seguro (SharedPreferences sin encriptar, localStorage para tokens)
- CORS mal configurado o cabeceras de seguridad faltantes
- Dependencias con vulnerabilidades conocidas (podés revisar package.json o build.gradle)
- Comunicaciones HTTP no seguras (si hay)

Propuestas previas a NO repetir: <PROPUESTAS_PREVIAS>

Mismo formato de retorno que Dimensión A. IMPORTANTE: si encontrás un secret real (key, token, password), no lo expongas en el reporte — solo indicá el archivo:línea y la categoría.
```

### Dimensión E — Deuda técnica y duplicación

```
Analizá el código en <APP_REPO_PATH> (stack: <APP_STACK>) buscando deuda técnica y duplicación.

Buscá específicamente:
- Código duplicado o casi idéntico en más de 2 lugares (candidato a extraer en función/clase/hook)
- TODOs, FIXMEs, HACKs que llevan mucho tiempo sin resolverse
- Feature flags o código de debug olvidado en producción
- Dependencias desactualizadas con reemplazos mejores disponibles
- Código comentado que ya no tiene propósito
- Constantes mágicas sin nombre ni contexto
- Funciones o clases largas (>200 líneas) que hacen demasiadas cosas
- Naming confuso o inconsistente entre partes similares del codebase
- Tests que testean la implementación en vez del comportamiento (frágiles)

Propuestas previas a NO repetir: <PROPUESTAS_PREVIAS>

Mismo formato de retorno que Dimensión A.
```

### Dimensión F — Gaps de testing

```
Analizá el código en <APP_REPO_PATH> (stack: <APP_STACK>) buscando gaps de testing.

Buscá específicamente:
- Lógica de negocio crítica sin tests unitarios
- Flujos happy-path testeados pero casos de error nunca testeados
- Integrations con APIs externas sin mocks ni tests de contrato
- Tests que pasan siempre (falsos positivos) — asserts triviales o tests vacíos
- Cobertura muy baja en módulos de alto riesgo (payments, autenticación, booking)
- Ausencia de tests de integración donde hay acoplamiento entre capas
- Setup de test muy frágil que se rompe con cualquier cambio de estructura

No exijas 100% de coverage — buscá los gaps que realmente importan para el negocio del proyecto.

Propuestas previas a NO repetir: <PROPUESTAS_PREVIAS>

Mismo formato de retorno que Dimensión A.
```

---

## Paso 5 — Preparar la carpeta de auditorías

Si `AUDIT_DIR` no existe, creala. Si no existe un `README.md` en esa carpeta, crealo con este contenido:

```markdown
# Auditorías de código

Reportes de auditoría técnica generados por el skill `/auditar-codigo`.
Cada reporte es un snapshot de un commit puntual: no se modifican a mano.

## Cómo usar estos reportes

1. Abrí el reporte más reciente.
2. Las propuestas de prioridad `alta` son las más urgentes.
3. Para convertir una propuesta en tarea, creá un issue o un brief en tu backlog.
4. Los reportes no se actúan automáticamente — son insumo para decisiones.
```

---

## Paso 6 — Escribir el reporte

La fecha de hoy en formato `YYYY-MM-DD` es la que devuelva `date +%Y-%m-%d`.

Path del reporte: `<AUDIT_DIR>/<FECHA>-auditoria.md`

Si ya existe un reporte con esa fecha exacta (misma app, mismo día), agregá un sufijo `-2`, `-3`, etc.

Usá el template de `references/template-reporte.md` para construir el reporte. Los datos a insertar:

- `APP_SLUG`, `FECHA`, `COMMIT_SHORT`
- Todas las propuestas de los 6 agentes, consolidadas y deduplicadas
- `PROPUESTAS_COUNT`: total de propuestas nuevas (sin contar las "ya propuestas")
- Links a docs existentes cuando aplique: si una propuesta menciona un dominio que ya tiene documentación (ej. `docs/architecture.md`, `docs/api-contracts.md`), linkeala

**Regla de deduplicación cross-agente**: si dos agentes reportaron el mismo problema desde ángulos distintos (ej. un agente de bugs y uno de arquitectura identificaron el mismo archivo con el mismo issue), consolidalos en una sola propuesta mencionando ambas dimensiones.

**Para propuestas que ya aparecen en reportes previos** (`ya_propuesta_en != null`): no las incluyas en la sección principal. Incluílas en una sección al final titulada `## Propuestas anteriores aún vigentes` con el formato `- <nombre-reporte-previo> — <título de la propuesta>`.

---

## Paso 7 — Resumen al usuario

Al terminar, imprimí esto (y nada más):

```
Auditoría completada.

App auditada:    <APP_SLUG> (commit <COMMIT_SHORT>)
Propuestas nuevas: <N> (<X> alta prioridad, <Y> media, <Z> baja)
Reporte:         <AUDIT_DIR>/<FECHA>-auditoria.md

Top 3 por prioridad:
1. [alta] <título propuesta 1>
2. [alta/media] <título propuesta 2>
3. [media] <título propuesta 3>
```

Si hubo propuestas previas vigentes (del paso de anti-duplicación), agregá:
```
Propuestas previas aún vigentes: <N> (ver sección al final del reporte)
```

---

## Reglas duras

- **Read-only sobre el código.** Nunca edites, fixees, ni ejecutes código de la app. Solo leés.
- **No preguntes nada.** Si hay ambigüedad (ej. dos repos posibles), tomá el más probable y seguí. El único caso en que terminás sin resultado es cuando no hay app detectable Y no hay argumento.
- **Evidencia real o silencio.** Toda cita `archivo:línea` debe ser un archivo y línea que realmente existen. Si un agente no encontró evidencia concreta para un problema sospechado, no incluye esa propuesta.
- **Propietario único.** Este skill solo escribe dentro de `AUDIT_DIR`. No toca código, docs ni archivos de estado del proyecto.
- **Si CodeGraph está disponible, úsalo.** `.codegraph/` en el repo significa que podés usar `codegraph_search`, `codegraph_callers`, `codegraph_impact` para preguntas estructurales. Es más preciso y rápido que grep para esas preguntas.

---

## Notas de implementación

### Cómo lanzar los 6 agentes en paralelo

Usá la tool `Agent` para lanzar los 6 subagentes en el mismo turno. Cada uno es independiente — no necesita esperar a los otros. Cuando todos terminen, consolidás sus outputs en el reporte.

Si `Agent` no está disponible en el contexto actual (entorno sin subagentes), corré los 6 análisis en secuencia en la misma sesión, dimensión por dimensión. El resultado es el mismo, solo más lento.

### Qué archivos leer por stack

**Kotlin/Android**:
- Glob `**/*.kt` para código fuente
- `build.gradle` / `build.gradle.kts` para dependencias
- `src/main/java/` o `src/main/kotlin/` para estructura
- `src/test/` para tests existentes

**Next.js/TypeScript**:
- Glob `**/*.ts` `**/*.tsx` excluyendo `node_modules/`, `.next/`
- `package.json` para dependencias
- `src/app/` o `pages/` para estructura de rutas
- `src/lib/`, `src/services/`, `src/components/` para lógica
- `__tests__/`, `*.test.ts`, `*.spec.ts` para tests

### Otros stacks

Adaptá el mismo criterio: código fuente (excluyendo dependencias y artefactos de build), manifiesto de dependencias, estructura de módulos y carpeta de tests.

### Cómo determinar si CodeGraph (índice de código opcional) está disponible

```bash
ls .codegraph/ 2>/dev/null && echo "CODEGRAPH_OK" || echo "NO_CODEGRAPH"
```

Lee esto con `references/template-reporte.md` para el formato exacto del reporte.
