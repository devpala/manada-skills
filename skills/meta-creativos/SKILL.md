---
name: meta-creativos
description: >-
  Genera creativos de Meta Ads (Facebook/Instagram) en español rioplatense — conceptos, ángulos, hooks
  de 3 segundos, guiones de Reels 9:16, copy (primary text + headline + description) y CTAs — para
  cualquier producto o servicio (ej. captar proveedores o clientes de un marketplace de servicios a
  domicilio, o usuarios de un SaaS). Trabaja por ángulos (no variaciones cosméticas), aplica fórmulas
  de copywriting (PAS, BAB, AIDA), principios de psicología (escasez, prueba social, anclaje, aversión
  a la pérdida), y respeta los límites de caracteres de Meta. Lee el ICP y las reglas de negocio del
  proyecto si existen para hablar con la voz y la oferta reales. Invocar SIEMPRE que el usuario diga
  "/meta-creativos", "generá creativos", "escribí los anuncios", "dame hooks", "ideas de reels", "copy
  para el anuncio", "guion para un reel", "ángulos de anuncio", "variantes de creativo", "headlines
  para la campaña", "qué pongo en el anuncio", "ideas para publicidad", o pida texto/conceptos/guiones
  para anuncios de Meta. NO usar para planificar la estructura/presupuesto de la campaña (eso es
  `/meta-campana`) ni para diagnosticar una campaña que ya corre (eso es `/meta-audit`). Generates
  angle-based Meta Ads creatives (hooks, Reel scripts, copy, CTAs) grounded in copywriting and
  psychology frameworks.
---

# Meta Creativos

Generador de creativos de Meta Ads: produce **conceptos, hooks, guiones de Reels y copy** listos para cargar, en español rioplatense (o en el idioma/voz del proyecto), basados en frameworks de ad-creative + copywriting + psicología.

Principio rector: **el creativo es la palanca #1**. Y lo que más mueve resultados es el **ángulo** (la razón por la que alguien hace click), no cambiar palabras sueltas.

Los ejemplos de este skill usan un caso neutro: **un marketplace de servicios a domicilio** (ej. limpieza, reparaciones, estética) que capta **profesionales** (oferta) y **clientes** (demanda). Reemplazalos por los de tu producto.

## Antes de empezar

1. **Cargá la voz y la oferta reales** (no inventes promesas). Leé, si existen en el repo o en la carpeta de notas del usuario:
   - ICP / audiencia — personas, dolores, lenguaje.
   - Reglas de negocio y docs de campañas — la oferta concreta (precio, comisión, trial, restricciones). **No prometas lo que el producto no da.**
   Si no hay nada, pedí: a quién le hablamos (qué lado / qué persona), la oferta en una línea, y la geo.
2. **Definí el público y el awareness level**: ¿problem-aware, solution-aware o product-aware? Eso decide el ángulo dominante.

## Workflow

### 1. Elegir 3-5 ángulos

Antes de escribir nada, elegí ángulos distintos (cada uno toca una motivación diferente). Catálogo en `references/frameworks.md`: **pain point, outcome, social proof, curiosity, comparison, urgency, identity, contrarian**.

- **Profesionales (oferta)**: identity ("para profesionales independientes sin local"), outcome ("llená tu agenda sin pagar publicidad"), pain ("cansado de buscar clientes uno por uno"), comparison ("vos hacés el trabajo, nosotros traemos los clientes").
- **Clientes (demanda)**: outcome ("el servicio que necesitás, en tu casa, hoy"), pain ("perdés el día esperando a alguien que no llega"), identity ("para quienes no tienen tiempo"), social proof ("[N] reservas en tu zona este mes" — solo con un dato real).

### 2. Hook por ángulo (los primeros 3 seg)

Para cada ángulo, escribí 1-2 hooks. Tipos en la referencia: outcome, curiosity, contrarian, specificity, question, number, story. El hook decide si miran — pattern interrupt, pregunta fuerte, o antes/después.

### 3. Guion de Reel 9:16 (15-30 seg)

Estructura: **Hook (0-3s) → Problema (3-8s) → Solución/demostración (8-20s) → CTA (20-30s)**. Para servicios: antes/después del trabajo, la comodidad de no moverse, testimonio real. Captions siempre (la mayoría mira sin sonido). "Native feel" (parece orgánico) gana a lo súper producido.

### 4. Copy (primary text + headline + description)

- Elegí una **fórmula**: PAS (Problema-Agitar-Solución), BAB (Before-After-Bridge), Social Proof Lead, AIDA. Plantillas en la referencia.
- **Front-load el hook** en el primary text (se ven ~125 chars; en Stories/Reels mantené <72).
- Headline ≤40 chars. Aplicá las reglas: claro > ingenioso, beneficio > feature, específico > vago, voz activa, sin signos de exclamación, sin buzzwords.
- **CTA**: [verbo] + [lo que obtienen] + [calificador]. Ej.: "Reservá tu turno", "Sumate como profesional", "Pedí el servicio a domicilio". Evitá "Enviar", "Más info".

### 5. Aplicar psicología (con ética)

Sumá 1-2 principios por pieza: prueba social (solo con datos reales), escasez (**solo si es real**), anclaje (precio de la alternativa tachado), aversión a la pérdida, autoridad ("profesionales verificados"), reciprocidad ("primer servicio con beneficio"). Catálogo en la referencia.

### 6. Output

Devolvé, por ángulo:
- **Concepto** (1 línea) + tipo de hook.
- **Guion de Reel** (si aplica) con timings.
- **Copy**: primary text + headline + description + CTA.
- **Brief visual**: qué mostrar, formato (9:16), antes/después, props.

Y al final:
- **Qué testear primero** (la jerarquía: concepto/ángulo > hook > visual > body > CTA — una variable por vez).
- Sugerencia: pasar los ganadores a `/meta-campana` (para el spec) y, una vez corriendo, a `/meta-audit`.

## Reglas

- **No prometas lo que el producto no da.** La oferta sale de las reglas de negocio / docs de campaña, no de tu imaginación. Stats o testimonios inventados destruyen confianza y traen riesgo legal y de rechazo de Meta. Si falta un dato para un ángulo de prueba social, dejá un placeholder (`[N]`, `[testimonio real]`) y avisá.
- **Cumplí políticas de Meta**: nada de claims absolutos ni "antes/después" engañosos, nada de targeting sensible. Los antes/después están OK si son reales y el rubro lo permite.
- **Variá el ángulo, no solo las palabras** (el error #1 de creativos).
- **Español rioplatense (voseo)** por defecto, o la voz que use el proyecto. Sin signos de exclamación de más, sin MAYÚSCULAS gritando.

## Referencias

- `references/frameworks.md` — ángulos, tipos de hook, fórmulas de copy, principios de psicología, límites de caracteres de Meta. (Frameworks adaptados del repo MIT de Corey Haines — ver atribución en el archivo.) Leela al generar.
