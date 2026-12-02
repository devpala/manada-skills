---
name: en-paralelo
description: >-
  Busca tareas pendientes que se puedan hacer EN PARALELO y las ejecuta concurrentemente. Escanea el
  estado actual (conversación, archivo de estado/roadmap, backlog, working tree, TODOs/FIXME, objetivo
  de la sesión), identifica las unidades INDEPENDIENTES (sin dependencia secuencial ni archivos de
  escritura compartidos), y las lanza en paralelo — vía un tool de Workflow si tu entorno lo tiene, o
  con subagentes (Agent) en abanico. El hilo principal coordina, no ejecuta. Invocar SIEMPRE que el
  usuario diga "/en-paralelo", "continuá en paralelo", "continua en paralelo", "qué puedo hacer en
  paralelo", "buscá tareas paralelas", "avanzá en paralelo", "mientras tanto hacé otra cosa",
  "aprovechá y adelantá lo que se pueda", o cuando haya varias cosas pendientes y quiera maximizar el
  avance concurrente. NO usar para una tarea atómica única, ni cuando todo lo pendiente es
  estrictamente secuencial. Finds pending tasks that can run in parallel and executes them
  concurrently while the main thread coordinates.
---

# /en-paralelo — descubrí y ejecutá trabajo en paralelo

Este skill NO asume que ya tenés la descomposición: su trabajo es **BUSCAR** qué se puede adelantar en paralelo AHORA y ejecutarlo, manteniendo el hilo principal **coordinando** (no haciendo el trabajo a mano).

## Flujo

### 1. Escanear candidatos (de dónde salen las tareas)
Juntá tareas pendientes de TODAS las fuentes disponibles:
- **La conversación actual**: pendientes mencionados, "lo veo después", próximos pasos, lo que quedó a medias.
- **STATE / roadmap del proyecto**: `STATE.md` o equivalente, roadmap, "qué sigue".
- **Backlog**: archivo de backlog/inbox, TODO/FIXME en código, issues abiertos.
- **Working tree**: cambios sin terminar o sin commitear que sugieren trabajo en curso.
- **Objetivo de la sesión**: lo que el usuario dijo que quiere lograr.

### 2. Clasificar: ¿qué es REALMENTE paralelizable?
Una tarea entra al lote paralelo SOLO si:
- **No depende** del resultado de otra del lote (sin orden obligatorio entre ellas).
- **No comparte archivos de escritura** con otra (si chocan → aislá en worktree o secuencialas).
- **No requiere una decisión del usuario** antes de arrancar (esas se preguntan, no se paralelizan a ciegas).
- **No es espera de un bloqueo externo** (aguardar un dashboard/deploy/cuenta de un tercero NO es trabajo, es espera).

Descartá explícitamente lo que NO entra y por qué (dependencia · choque de archivos · falta input del usuario · bloqueo externo).

### 3. Confirmar (si hay riesgo) o arrancar (si es seguro)
- Tareas seguras, reversibles y de bajo riesgo → arrancá sin preguntar.
- Algo outward-facing, destructivo o ambiguo → listá el plan y pedí OK antes.

### 4. Ejecutar en paralelo
- Si tu entorno tiene un tool de **Workflow** → orquestá con el tool **Workflow**: un agente por unidad, `parallel()`/`pipeline()`, `isolation: 'worktree'` si escriben archivos que chocan, y un **gate** al final (typecheck / tests / validación de specs).
- Si no →  fan-out con el tool **Agent** (varios en un MISMO mensaje para que corran concurrentes).
- El hilo principal **COORDINA**: recolecta resultados, verifica (adversarial si aplica) y reporta. No hace el trabajo él mismo.

### 5. Reportar
Tabla: `tarea | estado (hecho / rojo / pendiente) | qué quedó`. Lo que NO se pudo paralelizar, decilo y por qué.

## Reglas
- **Velocidad > tokens**: el punto es adelantar trabajo concurrente; está OK gastar más tokens.
- **No inventes tareas**: solo lo que sale de fuentes reales (conversación, STATE, backlog, código). Si no hay nada paralelizable, **decilo honestamente** en vez de fabricar trabajo.
- **No toques lo bloqueado** por el usuario ni lo que espera su decisión.
- **No paralelices lo secuencial** ni lo atómico.
- Si el proyecto usa desarrollo guiado por specs (ej. OpenSpec) y el lote tiene features sustanciales, cada una va por su change spec-driven.

## Relación con otros skills
- `/orquestar` y `/paralelizar` asumen que YA tenés la descomposición. **`/en-paralelo` primero la DESCUBRE** (escanea + clasifica) y después ejecuta.
- Es el complemento natural de un Workflow ya corriendo: mientras ese termina, `/en-paralelo` busca qué más adelantar sin chocar con lo que el Workflow está editando.
