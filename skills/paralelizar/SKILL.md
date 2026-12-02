---
name: paralelizar
description: >-
  Activador de subagentes en paralelo masivo — descompone una tarea en unidades independientes y lanza
  la mayor cantidad posible de subagentes a la vez para terminar lo más rápido posible, priorizando
  velocidad por sobre el consumo de tokens. Invocar SIEMPRE que el usuario diga "/paralelizar",
  "paralelizá esto", "corré todo en paralelo", "máximo paralelismo", "lo más rápido posible", "usá
  muchos subagentes", "tirá varios agentes", "enjambre de agentes", "no importa los tokens, andá
  rápido", "dividí esto en agentes", o cuando enfrentes una tarea grande y descomponible (buscar/leer
  en muchos archivos o módulos, generar varios artefactos independientes, correr varios checks,
  refactor que toca muchos archivos sin dependencia entre sí) donde la velocidad importa más que el
  costo. NO usar para una tarea atómica de un solo paso, ni cuando las sub-partes dependen
  secuencialmente unas de otras sin ningún tramo paralelizable. Maximum subagent fan-out: split a task
  into independent units and run as many in parallel as possible, prioritizing speed.
---

# Paralelizar — máximo fan-out de subagentes

El objetivo es **terminar rápido**. El usuario eligió explícitamente velocidad por
sobre tokens: cuando una tarea se puede partir en pedazos independientes, cada
pedazo va a un subagente y todos arrancan al mismo tiempo. Más agentes corriendo en
paralelo = menos tiempo de pared. La quema de tokens NO es una restricción acá.

Lo único que sí importa además de la velocidad es la **corrección**: dos agentes
que editan el mismo archivo a la vez se pisan. Por eso la regla no es "paralelizá
todo a ciegas", sino "paralelizá todo lo que sea independiente, y aislá lo que se
pisa".

## Cuándo aplica

Esta es la herramienta correcta cuando la tarea se descompone en unidades que (a)
no dependen del output de la otra y (b) no escriben sobre los mismos archivos.
Casos típicos:

- **Fan-out de lectura/búsqueda**: mapear varios módulos, buscar un patrón en
  muchas carpetas, reconocer varias áreas a la vez (read-only, cero conflicto — el
  caso ideal, paralelizá sin límite).
- **Generación de N artefactos independientes**: varias pantallas/componentes/
  endpoints/tests que no se cruzan.
- **Checks independientes**: lint + typecheck + tests + security review corriendo
  juntos.
- **Transformación repetida**: el mismo refactor aplicado a N archivos disjuntos.

Cuándo **no**: una tarea atómica de un paso, o una cadena estrictamente secuencial
(A produce lo que B necesita, B lo que C necesita) sin ningún tramo ancho. Si hay
aunque sea un tramo paralelizable, paralelizá ese tramo.

## Cómo decidir cuántos subagentes

1. **Descomponé** la tarea en las unidades de trabajo más chicas que tengan sentido
   por separado.
2. **Construí el grafo de dependencias** entre unidades. Una arista A→B significa
   "B necesita el resultado de A".
3. **Agrupá en capas (orden topológico)**:
   - **Capa 0** = unidades sin dependencias → se lanzan TODAS ya, juntas.
   - **Capa N** = unidades que solo dependen de capas anteriores → se lanzan
     cuando esas terminan.
   El ancho de la capa más grande es tu máximo paralelismo real.
4. **Detectá conflictos de escritura**: dentro de una capa, si dos unidades editan
   el mismo archivo, NO son realmente independientes. Resolvelo con aislamiento
   (ver abajo) o moviéndolas a capas distintas.

Reportá el plan en una línea antes de lanzar: cuántas unidades, cuántas capas, y
cuántas arrancan ahora. Ej: *"7 unidades, 2 capas. Lanzo 5 en paralelo ahora; las
2 que dependen de la búsqueda salen en la segunda ola."*

## Cómo lanzar

- **Elegí el motor primero**: si tu entorno tiene un tool de **Workflow** y lo
  usás, la tanda va por el tool **Workflow** (un `agent()` por unidad
  dentro de `parallel()`/`pipeline()`, `isolation: 'worktree'` para escrituras que
  chocan, gate al final si hay código tocado); todo lo de abajo sobre prompts
  autocontenidos y tipos de agente aplica igual dentro del script. Si no,
  usá el tool **Agent** como sigue.
- **Una sola tanda, varios `Agent` en el mismo mensaje.** Todas las unidades de una
  capa se lanzan con múltiples llamadas a `Agent` en una única respuesta, así
  corren concurrentes. NO las lances de a una esperando que termine la anterior —
  eso es serial y rompe el propósito.
- **Elegí el `subagent_type` por unidad**:
  - `Explore` → búsqueda/lectura/reconocimiento read-only (no edita).
  - `general-purpose` → trabajo multi-paso que incluye editar/crear/correr.
  - `Plan` → diseño de estrategia sin tocar archivos.
  - el agente específico del dominio si existe uno que encaje.
- **Prompts autocontenidos**: cada subagente arranca sin tu contexto. Dale objetivo
  concreto, rutas/archivos, qué devolver, y "no toques nada fuera de tu unidad".
  Recordá que solo te vuelve el mensaje final del agente — pedile el resultado
  destilado, no un volcado.
- **Escrituras que se pisan → `isolation: "worktree"`** por agente (cada uno trabaja
  en su copia git aislada) y después integrás; o, si integrar es más caro que el
  tiempo que ahorrás, serializá esas unidades en capas distintas. La velocidad no
  justifica corromper el árbol de trabajo.
- **`run_in_background: true`** para unidades largas cuando tenés trabajo en
  primer plano mientras tanto; te avisan al terminar. Si solo estás esperando
  resultados, lanzá en primer plano en paralelo y listo.

## Olas dependientes

**Con Workflow**, las capas se expresan con `pipeline()`: cada unidad avanza a su
siguiente etapa apenas termina la suya, SIN esperar a las hermanas (la unidad A puede
ir por la etapa 3 mientras B sigue en la 1 — cero tiempo de pared desperdiciado).
Reservá la barrera (`parallel()` entre etapas) SOLO para cuando la etapa siguiente
necesita TODOS los resultados de la anterior juntos: dedup/merge global, early-exit
si el total da cero, comparación entre hallazgos. "Las etapas son conceptualmente
distintas" NO justifica una barrera.

**Sin Workflow** (fan-out con `Agent`), trabajá por olas: lanzá toda la Capa 0
junta → recolectá → lanzá toda la Capa 1 junta → etc. Dentro de cada ola, máximo
ancho. El harness corre tantos subagentes concurrentes como puede y encola el resto;
igual es lo óptimo, no lo fuerces de a uno.

## Cerrar

Cuando vuelven los resultados, **sintetizá** en una respuesta coherente para el
usuario (no le pegues los outputs crudos de cada agente). Si alguna unidad falló,
decilo y proponé reintento o fallback. Si quedaron olas pendientes, seguí con la
siguiente.

## Anti-patrones

- ❌ Lanzar agentes de a uno y esperar entre medio (eso es serial disfrazado).
- ❌ Paralelizar escrituras al mismo archivo sin aislamiento → conflictos y árbol
  corrupto.
- ❌ Inventar dependencias que no existen y serializar de más por miedo (read-only
  nunca tiene conflicto: paralelizá agresivo).
- ❌ Frenar por el costo en tokens. Acá no es una restricción; la métrica es tiempo.
- ❌ Devolver los volcados crudos de cada subagente sin sintetizar.
