---
name: estudio-de-mercado
description: >-
  Orquesta un estudio de mercado de punta a punta para cualquier proyecto, combinando investigación web
  real (fan-out de subagentes por "frentes") con las notas/docs que el proyecto ya tenga, y entregando
  una nota de estudio citada en `docs/mercado/estudio-<slug>-<YYYY-MM>.md` (o la carpeta de notas que el
  usuario indique). Es general y parametrizable: sirve para preguntas de DEMANDA (¿en qué barrio/zona/
  ciudad se pide más X?), OFERTA (¿dónde están los proveedores/dónde reclutar?), COMPETENCIA (¿quién juega
  y qué hueco hay?), SELECCIÓN DE GEO (¿qué ciudad/país conviene?) y TÁCTICA (cómo segmentar la pauta).
  SIEMPRE arranca con una breve entrevista que ofrece tres caminos — (1) NUEVO estudio desde cero, (2)
  REHACER desde cero uno existente (mismo tema, research fresco, nueva versión), (3) REANUDAR/ACTUALIZAR
  uno viejo (agregar frentes, refrescar datos). Invocá SIEMPRE que el usuario diga "/estudio-de-mercado",
  "estudio de mercado", "análisis de mercado", "investigá el mercado", "en qué zona/barrio/ciudad se pide
  más X", "dónde hay más demanda de X", "qué ciudad pide más servicios a domicilio", "dónde conviene
  lanzar/expandir", "research de mercado", "analizá la demanda en <zona>", "quiénes compiten en
  <mercado>", "dónde reclutar proveedores", "rehacé/actualizá el estudio de <zona>", o cuando pida evaluar
  geográficamente dónde hay más demanda/oferta/competencia para un servicio. NO usar para: diagnosticar
  una campaña que ya corre (eso es `/meta-audit`), planificar la estructura/budget de una campaña (eso es
  `/meta-campana`), generar creativos (eso es `/meta-creativos`), ni para research técnico/no-de-mercado.
  End-to-end market study: parallel web research by "fronts" (demand, supply, competition, targeting)
  merged into a cited, actionable report with rankings and a verdict.
---

# Estudio de mercado

Convierte una pregunta de mercado en una **nota de estudio citada y accionable**. Cruza **investigación
web real** (lanzada en paralelo por "frentes") con lo que el proyecto ya sabe (docs de ICP, selección de
mercado, campañas previas), y termina con un veredicto claro: *dónde* atacar, *contra quién*, y *cómo*.

El norte: multi-frente, con ranking, tabla de scoring, fuentes al pie de cada sección y un TL;DR de
veredicto. No es un essay genérico: es material operativo para decidir geo de pauta y expansión.

**Dónde viven los estudios (`STUDY_DIR`)**: por defecto `docs/mercado/` en el repo del proyecto. Si el
usuario usa una base de notas externa (una carpeta Markdown de notas, una wiki), usá la ruta que indique
(ej. `<base-de-notas>/estudios/`). Resolvelo una vez al principio.

## Paso 0 — Entrevista de arranque (SIEMPRE, antes de investigar)

Lo primero, sin excepción: detectar los estudios que ya existen y preguntar qué camino tomar. Esto evita
pisar trabajo previo y le da continuidad a la investigación.

1. **Escaneá los estudios existentes**: `STUDY_DIR/estudio*.md` + docs pilares si existen (ej. una nota
   de selección de mercado o de ICP). Leé solo el frontmatter y el TL;DR de cada uno (no el cuerpo
   entero) para listar: título, pregunta que responde, geo, vertical, fecha.

2. **Preguntá el camino** con un selector de opciones (si tu entorno tiene `AskUserQuestion` o similar).
   Tres caminos:

   | Camino | Qué significa | Qué hace |
   |---|---|---|
   | **Nuevo** | Pregunta/geo que todavía no tiene estudio | Entrevista de alcance desde cero (Paso 1) → nota nueva |
   | **Rehacer desde cero** | Ya existe uno del tema pero quedó viejo o querés otra mirada | Toma la pregunta/geo del viejo como semilla, corre research **fresco**, escribe una **versión nueva** (`estudio-<slug>-<YYYY-MM>.md` con la fecha de hoy) y deja un puntero desde la vieja (`superseded-by`). NO borra la vieja. |
   | **Reanudar / actualizar** | El estudio existe y está bien pero le falta algo (un frente, datos más nuevos) | Abre la nota existente, identifica qué frentes faltan o están desactualizados, corre SOLO esos, y hace merge aditivo sobre la misma nota (bump `updated`). |

   Si **no hay** estudios previos, decilo y saltá directo a "Nuevo" (Paso 1).

3. Si el usuario ya dijo el tema en su mensaje (ej. "en qué zona de la ciudad se piden más servicios de
   limpieza a domicilio"), igual confirmá el camino, pero no re-preguntes lo que ya está claro — proponé
   el alcance y pedí OK.

## Paso 1 — Entrevista de alcance

Definí el estudio en pocas preguntas (selector, no formulario; aportá opciones con criterio, no solo
campos vacíos). Lo mínimo a fijar:

- **Pregunta exacta** que responde el estudio (una sola línea, accionable). Ej: *"¿En qué barrios de la
  ciudad X se piden más servicios del hogar a domicilio, y qué ciudad del país los pide más?"*
- **Geo**: nivel (barrio / ciudad / provincia / país) y el universo a comparar (ej. los barrios de una
  ciudad; o un set de ciudades de un país).
- **Vertical / servicio**: qué se pide (ej. limpieza, reparaciones, estética, cuidado de mascotas, un SaaS
  para un rubro).
- **Lado**: demanda (clientes) / oferta (proveedores) / ambos.
- **Frentes**: qué ejes investigar (ver catálogo en `references/frentes.md`). Por defecto, para un estudio
  geográfico de demanda: **Demanda, Oferta, Competencia, Táctica de targeting**. Sumá Regulación, Ticket/
  pricing o Estacionalidad si aplica.
- **Restricciones** de la estrategia de salida al mercado (GTM) vigente a respetar (ej. "arrancar por
  ciudades medianas antes que la capital") — para marcar tensiones, no para ignorarlas.

No empieces a investigar hasta tener esto. Si el usuario quiere ir rápido, proponé defaults sensatos
basados en lo que ya hay documentado y pedí un OK de una línea.

## Paso 2 — Investigación (fan-out por frentes)

Cada frente es una unidad independiente → corren **en paralelo**. Si tu entorno tiene un tool de
**Workflow**, usalo; si no, lanzá subagentes con el tool **Agent** en abanico (un subagente por frente,
en un mismo mensaje). Sin subagentes, corré los frentes en secuencia.

Cada subagente de frente:
- Recibe la pregunta, la geo, el vertical y SU frente puntual (de `references/frentes.md`).
- **Investiga con la web** (`WebSearch` + `WebFetch` o equivalentes): censos/estadísticas oficiales, datos
  de ingreso/nivel socioeconómico por zona, señales de demanda (marketplaces, redes/hashtags, Google
  Trends, prensa), competidores, regulación local.
- Devuelve **estructurado**: ranking con scoring, evidencia y **fuentes citadas** (URL o publicación). Si
  un dato no se encuentra, lo marca como hueco — no lo inventa.

Luego un **frente de síntesis** (puede ser el hilo principal) cruza todos los frentes, resuelve
contradicciones, arma el ranking final y el veredicto, y marca tensiones con el GTM.

**Docs-first**: antes y durante, leé lo que el proyecto ya tenga documentado (ICP/audiencia, selección de
mercado, estudios previos, campañas) para no re-investigar lo ya sabido y para linkear en vez de duplicar.

## Paso 3 — Escribir la nota

Archivo: `STUDY_DIR/estudio-<slug>-<YYYY-MM>.md` (slug corto del tema+geo; fecha = HOY). Si es
"reanudar", editás la nota existente en vez de crear una nueva.

Frontmatter:

```yaml
---
status: definido
tipo: estudio-mercado
geo: <geo y nivel>
lado: <demanda | oferta | ambos>
vertical: <servicio>
owner: producto
created: <YYYY-MM-DD>
updated: <YYYY-MM-DD>
source: estudio-de-mercado (fan-out N frentes)
---
```

Estructura del cuerpo (usá este esqueleto):

```markdown
# Estudio de mercado — <tema>: <pregunta corta>

> **Pregunta que responde:** <una línea>
> Research <fecha> con N frentes en paralelo (<lista>). Fuentes al pie de cada sección.
> ⚠️ <tensión con el GTM vigente, si la hay — linkear el doc de estrategia>

## TL;DR — Veredicto
1. <hallazgo 1, accionable>
2. <hallazgo 2>
...

## Frente 1 — <nombre> (ranking)
<criterio de scoring en 1 línea>
| # | Zona/Ítem | <dim> | Por qué | Confianza |
|---|---|---|---|:--:|
...
**Lectura:** <qué hacer con esto>
*Fuentes: <citas>.*

## Frente 2 — ...
...

## Recomendación operativa
- **Dónde atacar primero:** ...
- **Contra quién / hueco:** ...
- **Cómo segmentar la pauta:** ... (→ derivar a `/meta-campana`)
- **Riesgos / qué vigilar:** ...

## Huecos de datos
<lo que no se pudo confirmar y habría que validar en campo>
```

Cerrá linkeando la nota con los docs relacionados (ICP, selección de mercado, estudios previos, campañas
afectadas) y, si `STUDY_DIR` tiene un índice (README o similar), agregale una fila con la nota nueva.

## Reglas

- **No inventar números.** Todo dato cuantitativo lleva fuente (URL o publicación). Lo que no se encuentra
  va a "Huecos de datos", no se rellena con un número plausible. La atribución de plataformas y los rankings
  de terceros son direccionales — marcá la confianza (ALTA/MEDIA/BAJA) por fila.
- **Docs-first, no duplicar.** Si algo ya está documentado en otro estudio o en la selección de mercado,
  citalo y construí encima; no lo reescribas.
- **Respetá archivos con dueño**: escribís solo en `STUDY_DIR`. Si hay que tocar otro doc, anotalo como
  pendiente.
- **Tensiones explícitas.** Si el estudio va a contramano del GTM vigente (ej. capital vs ciudades
  medianas primero), decilo arriba — no lo escondas.
- **Secretos nunca en notas**: nada de tokens ni IDs de cuentas publicitarias.
- **El skill investiga y documenta; no ejecuta pauta.** El handoff natural es a `/meta-campana`
  (estructura) con la geo que salió del estudio.

## Capa base-ciudad reutilizable (convención)

En estudios **geográficos** (rankear barrios/ciudades), separá SIEMPRE dos capas para no rehacer trabajo
en el próximo proyecto:

- **Capa base-ciudad (agnóstica de vertical)** → `STUDY_DIR/ciudades-base/<slug>.md`: demografía
  (población, pool del segmento ICP), economía/nivel socioeconómico/precio del m2, cultura on-demand +
  medios de pago, **CPM de Meta esperado (tier)**, proximidad/logística. Sirve para CUALQUIER proyecto o
  vertical.
- **Capa vertical (del rubro)** → el estudio vertical: demanda del servicio, competencia/hueco, oferta
  reclutable, pricing, táctica de pauta del ICP. **Referencia** a la base con un link en vez de copiar sus
  datos.

Si ya existe la base-ciudad de una geo, **reutilizala** (citala) y solo investigá la capa vertical nueva.
Si no existe, creala con las secciones de arriba. Así el research geográfico se vuelve un activo
acumulable, no un esfuerzo que se repite por rubro.

## Referencias

- `references/frentes.md` — catálogo de frentes (qué investiga cada uno, fuentes típicas, cómo scorear).
  Leelo al armar el fan-out del Paso 2.
