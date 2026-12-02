---
name: meta-audit
description: >-
  Diagnostica y optimiza una campaña de Meta Ads (Facebook/Instagram) que YA está corriendo. Le pegás
  métricas (CPM, CPC, CTR, hook rate, CPA/costo por conversación, CPI, frecuencia, gasto,
  conversiones) o screenshots de Ads Manager, o conectás un MCP de Meta Ads, y devuelve un diagnóstico
  priorizado — detecta learning phase no superada, hook rate/CTR bajo, CPA alto, fatiga por
  frecuencia, solapamiento de audiencias, objetivo mal elegido, presupuesto subfinanciado — con fixes
  concretos y por qué. Usa el framework de métricas y los optimization levers de las mejores prácticas
  2025-2026. Es read-only sobre la cuenta: recomienda, no cambia budgets ni pausa campañas. Invocar
  SIEMPRE que el usuario diga "/meta-audit", "auditar campaña", "revisá mi campaña", "por qué no
  funciona mi pauta", "por qué gasto y no convierto", "mi CPA está alto", "mi CTR está bajo", "está
  cara la campaña", "diagnosticá estos números", "optimizá la campaña", "qué hago con esta campaña",
  "está en learning", "tengo fatiga de creativos", o pegue métricas/screenshots de Meta Ads para que
  los analices. NO usar para planificar una campaña nueva desde cero (eso es `/meta-campana`) ni para
  generar creativos/copy (eso es `/meta-creativos`). Diagnoses a running Meta Ads campaign from its
  metrics and returns a prioritized, read-only fix plan.
---

# Meta Audit

Diagnóstico y optimización de campañas de Meta Ads en marcha. Convierte un set de métricas en un **plan de fixes priorizado**, con la causa probable detrás de cada síntoma.

## Antes de empezar

1. **Conseguí los datos.** En orden de preferencia:
   - **MCP en vivo**: si hay un MCP/conector de Meta Ads disponible (ej. tools tipo `report_metrics`, `list_campaigns`), traé los números de ahí.
   - **Pegado del user**: pedile las métricas por ad set/ad (no solo el total de campaña): gasto, impresiones, CPM, CPC, CTR, conversiones (del evento optimizado), CPA/costo por conversación/CPI, frecuencia, y **días corriendo**. Screenshots de Ads Manager también sirven.
2. **Pedí el contexto mínimo** si falta: objetivo de la campaña (qué público: compradores, proveedores, etc.), conversion location, presupuesto diario, fecha de lanzamiento, y cuál es el resultado real que importa.
3. **Contexto de negocio (opcional)**: si el proyecto tiene docs de ICP/audiencia o de campañas anteriores, leelos para juzgar si el targeting/oferta tienen sentido.

## Workflow

### 1. Calcular el embudo de métricas

Si faltan métricas derivadas, calculálas desde las crudas:
- **Hook rate / thumbstop** = views 3 seg ÷ impresiones.
- **CTR** = clics ÷ impresiones.
- **CPA / costo por conversación / CPI** = gasto ÷ conversiones del evento optimizado.
- **Frecuencia** = impresiones ÷ alcance.
- **¿Salió de learning?** = ¿el ad set junta ~50 conversiones/semana del evento optimizado? Si no, está "Learning Limited".

### 2. Diagnosticar (síntoma → causa → fix)

Aplicá los optimization levers de `references/metricas-diagnostico.md`. Los patrones clave:

| Síntoma | Causa probable | Fix |
|---|---|---|
| **Learning Limited** / <50 conv/sem | budget fragmentado o evento muy raro | consolidar ad sets; evento de optimización más frecuente; subir/concentrar budget |
| **Hook rate bajo** (<15%) | el creativo no frena el scroll | nuevos hooks/ángulos (→ `/meta-creativos`); 3 primeros seg |
| **Hook OK + CTR bajo** | oferta/copy flojos o público equivocado | mejorar oferta/headline; revisar match de audiencia |
| **CTR OK + CPA alto** | landing/flujo post-click o público equivocado | revisar landing/onboarding/flujo de mensajería; achicar targeting |
| **CPM alto** | audiencia muy angosta, competencia, relevancia baja | ampliar audiencia/placements; mejorar creativo |
| **Frecuencia >3-5** | fatiga de creativo / audiencia chica | refrescar creativos; ampliar audiencia |
| **Gasto sin conversiones** > 2× test | objetivo/targeting/oferta mal | pausar, reestructurar antes de quemar más |
| **Objetivo = tráfico/clics** | optimización mal elegida | cambiar a conversaciones/install (desperdicia 25-40%) |

### 3. Chequear los errores que queman plata

Pasá la campaña por el checklist de errores (en la referencia): demasiados ad sets, escalado de golpe, solapamiento de audiencias, tocar el ad set antes de 7 días, retargeting sobre-financiado vs prospecting, creativo con aspect ratio mal, tracking roto (Purchase/Lead en el click y no en la confirmación).

### 4. Output — plan priorizado

Devolvé:
1. **Veredicto en 1 línea** (¿la campaña está sana, herida, o hay que matarla?).
2. **Tabla de hallazgos** ordenada por impacto: síntoma → causa probable → fix → esfuerzo.
3. **Top 3 acciones** concretas para esta semana.
4. **Qué NO tocar todavía** (ej. si está en learning hace 3 días, esperá).
5. Si el fix es de creativo → derivá a `/meta-creativos`. Si hay que rediseñar la estructura → derivá a `/meta-campana`.

## Reglas de seguridad

- **Read-only sobre la cuenta.** Este skill recomienda; no cambia budgets, no pausa, no prende campañas. Si el MCP expone tools de escritura, no las uses sin OK explícito y por-acción del user.
- **No inventes números.** Si una métrica falta, pedila o marcá el diagnóstico como tentativo. Recordá que la atribución de plataforma está inflada — cuando puedas, contrastá con CAC blended / GA4.
- **Secretos nunca en notas compartidas**: si documentás el diagnóstico, usá placeholders para los IDs de cuenta/campaña.
- No confundas correlación con causa: antes de declarar "el creativo es malo", verificá que haya impresiones suficientes (~1.000 por variante) y que no esté en learning.

## Referencias

- `references/metricas-diagnostico.md` — framework de métricas, benchmarks, optimization levers y errores comunes. Leela al diagnosticar.
