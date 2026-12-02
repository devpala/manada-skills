---
name: orquestar
description: >-
  Patrón de trabajo donde Claude principal coordina y subagentes ejecutan, para tareas grandes y
  descomponibles donde la velocidad importa más que el costo de tokens. Invocar SIEMPRE que el usuario
  diga "/orquestar", "orquestá esto", "coordiná subagentes", "andá lo más rápido posible", "delegá
  todo a subagentes y vos coordiná", "que ningún agente se equivoque", o cuando enfrentes una tarea
  que se descompone en 2+ unidades independientes (limpiar working tree mezclado con varios features,
  correr suites + builds + verificaciones independientes, refactor que toca múltiples repos,
  investigaciones multi-fuente). También invocar proactivamente cuando detectes que la próxima tarea
  tiene 3+ pasos independientes en paralelo y la latencia importa. NO usar para tareas atómicas, una
  sola pregunta, o cuando las sub-partes son estrictamente secuenciales sin tramo paralelizable.
  Orchestration pattern: the main agent plans and coordinates while subagents execute independent
  units in parallel.
---

# /orquestar — Claude coordina, subagentes ejecutan

## Para qué sirve

Aterrizar el patrón "yo soy el director de orquesta, ellos tocan". Cuando la tarea es grande, los subagentes hacen el trabajo concreto en paralelo y vos (Claude principal) reconocés, planeás, delegás con precisión, sincronizás resultados, y cerrás. Ningún subagente toma decisiones de scope que sean tuyas; ninguno se pisa con otro.

La diferencia con `/paralelizar` (que dispara muchos agentes a la vez sin coordinación fina) es que acá hay **planificación explícita** antes de delegar y **sincronización explícita** entre tandas.

## Fases (en este orden)

### Fase 1 — Reconocimiento (vos, NO delegues)

Antes de pensar en delegar, **vos** verificás el estado real:
- Estado de los repos (`git status`, `git log -5`, branches).
- Working tree real (sucio / limpio / qué pisa qué).
- Diferencia entre lo que el STATE.md / memoria / docs dicen vs la realidad. La memoria y los STATEs se desactualizan; el repo es la fuente de verdad.

Esta fase no se delega porque marca el plan. Si un subagente reconoce mal, todos los que vienen abajo arrastran el error.

### Fase 2 — Mapeo y planificación

Descomponé la tarea en unidades. Para cada unidad, decidí:

- **¿Es paralelizable o tiene que ir después de otra?** Paralelizá lo que no comparte recursos (archivos, repos, ramas). Encadená lo que sí.
- **¿Es read-only o escribe?** Read-only va con `Explore` (más barato, sin riesgo). Escribe va con `general-purpose` y con autorización explícita en el prompt.
- **¿Es atómica para un subagente?** Si una sub-tarea requiere más de 3 decisiones de scope, partila otra vez. Subagentes que adivinan scope se equivocan.
- **¿Foreground o background?** Background si tenés trabajo independiente que podés hacer mientras corre. Foreground si necesitás el resultado para decidir el siguiente paso.

Si la descomposición te deja con ≥3 unidades paralelizables y la velocidad importa, este skill aplica fuerte. Si te queda 1 unidad o todo secuencial, probablemente no haga falta orquestar — hacelo vos directo.

**Antes de delegar nada que escriba**, si hay decisiones de scope (qué archivo va con qué commit, qué se borra y qué no, qué endpoint cambia), mostrá tu mapeo al usuario y pedile aval. Es 30 segundos de espera que evitan media hora de subagente confundido.

### Fase 3 — Delegación

**Motor de ejecución (elegilo antes de delegar):**
- Si tu entorno tiene un tool de **Workflow** (scripts multi-agente) y lo usás → orquestá con el tool **Workflow**: un `agent()` por unidad, `parallel()`/`pipeline()` según dependencias, `isolation: 'worktree'` si dos unidades escriben archivos que chocan, y un **gate** al final (typecheck / tests / validación de specs).
- Si no tenés Workflow (o la tanda es de 1-2 unidades triviales) → fan-out con el tool **Agent**, varios en un MISMO mensaje para que corran concurrentes.

Los 5 bloques de prompt de abajo valen igual para ambos motores (en Workflow van como el prompt de cada `agent()`).

Para cada subagente, el prompt tiene 5 bloques:

1. **Contexto**: 2-4 párrafos. Qué pasa, por qué lo estás delegando, qué saben otros agentes que él no.
2. **Tarea concreta**: pasos numerados, con archivos / comandos / paths exactos.
3. **Reglas duras**: lo que NO puede hacer (típico: `git add .`, `--force`, `--no-verify`, `--amend`, tocar otras ramas, improvisar fixes en código que no entendió).
4. **Si encontrás algo inesperado → PARÁ Y REPORTÁ**. Repetilo. Subagentes son optimistas y prefieren "resolver" antes que parar; recordales que parar es OK.
5. **Formato del reporte final**: cap de palabras, qué campos. Sin esto, vuelven con paredes de texto.

**Independencia entre subagentes**: si lanzás 2+ en paralelo, asegurate de que no toquen los mismos archivos, branches, o estados externos (no dos `npm install`, no dos `vercel deploy`). El paralelismo es libre cuando los recursos son disjuntos.

**Background vs foreground**:
- `run_in_background: true` cuando podés hacer otra cosa útil mientras corre (investigar, lanzar otro subagente independiente, redactar un reporte).
- Foreground cuando lo que viene depende del resultado.

### Fase 4 — Sincronización

Cuando vuelven los resultados:
- **No los repitas crudos al usuario**. Sintetizá: qué hizo cada uno, qué falló, qué quedó pendiente, qué decisión nueva apareció.
- **Verificá**: el reporte del subagente describe lo que intentó hacer, no necesariamente lo que hizo. Si escribió código, mirá el diff. Si pusheó, confirmá con `git log`. Si corrió tests, confirmá el exit code.
- **Detectá conflictos**: si dos subagentes pisan el mismo archivo o llegaron a conclusiones distintas sobre el mismo hecho, resolvelo vos antes de seguir.

### Fase 5 — Cierre

- Si usás un archivo de estado del proyecto o una herramienta de memoria persistente, guardá ahí lo aprendido.
- Reportá al usuario en formato compacto: qué se hizo, qué quedó pendiente, decisiones nuevas pendientes.
- No ofrezcas `/schedule` salvo que haya una obligación futura concreta y dateada.

## Cuándo paralelizar (regla simple)

| Situación | Estrategia |
|---|---|
| Working tree mezclado con N features distintos | Si los archivos NO se solapan, paralelo por feature. Si se solapan, secuencial. |
| Múltiples repos (cliente / backend / docs) | Paralelo — repos son independientes. |
| Build + tests + lint | Build secuencial primero (si los tests dependen de tipos compilados); tests + lint en paralelo después. |
| Investigación read-only sobre N temas | Paralelo, todos `Explore`. |
| Commits sobre el MISMO repo | Secuencial. Un subagente por vez por repo. Nunca dos commits paralelos sobre el mismo working tree. |
| Push a la misma rama | Secuencial. Si paralelizás, uno gana y el otro tiene que `pull --rebase`. |

## Anti-patrones (los más caros)

- ❌ **Delegar el reconocimiento.** Si vos no leíste el estado real, no sabés qué estás delegando. Reconocimiento = vos.
- ❌ **Pedir al subagente que "decida el alcance".** El alcance es tuyo. Pasá el mapa ya cerrado o aceptado por el usuario.
- ❌ **Dos subagentes pisando el mismo working tree o la misma rama**. Si pasa, vas a perder cambios o crear conflictos artificiales.
- ❌ **Olvidarte de "parar y reportar"** en las reglas duras. Subagentes optimistas inventan soluciones; los pesimistas reportan.
- ❌ **Pedir reporte abierto sin tope**. Volvés con 2000 palabras de paja. Siempre poné formato + cap.
- ❌ **Verificar el resultado leyendo el reporte del agente**, no la realidad. El reporte dice intención, no efecto. Confirmá con `git log`, `vercel ls`, `curl`, lo que aplique.
- ❌ **Spawneás 5 agentes "por las dudas"**. Cada agente cuesta tokens y trae context que después tenés que sintetizar. Spawneá solo los que tienen trabajo real y descompuesto.

## Patrón de prompt para subagente (plantilla mínima)

```
[CONTEXTO]
<2-4 párrafos sobre la situación, qué saben otros agentes, qué cambió hace poco>

[TAREA]
1. <paso con path/comando exactos>
2. <paso con path/comando exactos>
3. ...

[REGLAS DURAS]
- Trabajá SIEMPRE desde <path absoluto>.
- NO uses `git add .` / `-A` — agregá por nombre.
- NO uses `--amend` / `--force` / `--no-verify`.
- NO toques otras ramas / repos / archivos fuera del scope.
- Si encontrás algo inesperado → PARÁ Y REPORTÁ, no improvises.

[REPORTE FINAL]
Bajo <N> palabras:
- <campo 1>
- <campo 2>
- <campo 3>
```

## Ejemplo de orquestación (caso real)

Tarea: "limpiar el feature de métodos de pago y pushear" en 3 repos (web, backend, panel admin). Yo (Claude principal) reconocí el estado, descubrí que parte de lo "pendiente" ya estaba hecho, y delegué 3 cosas en paralelo (cleanup del panel admin + correr los tests + verificar el deploy) porque tocaban scopes independientes. Mientras corrían, yo investigué qué más faltaba en los otros 2 repos. Cuando volvieron, sinteticé y lancé un cuarto subagente con un mapa cerrado (no abierto) para el repo más sucio. Eso fue orquestación — vs. tirar 4 agentes ciegos al inicio que se hubieran pisado o duplicado trabajo.

## Combos con otros skills

- Herramientas opcionales (índice de código, memoria persistente): si las usás, consultalas en el reconocimiento y guardá los descubrimientos al cierre.
- `/paralelizar` — es el primo "burro" de este. Úsalo cuando la tarea es trivialmente paralelizable y no hace falta planificación fina.
- Archivo de estado del proyecto (ej. `STATE.md`) — al cerrar, si actualizaste el repo significativamente, actualizalo para que no quede desactualizado (lo aprendimos a la mala).
