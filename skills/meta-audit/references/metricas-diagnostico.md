# Meta Ads — Métricas y diagnóstico (referencia)

Framework para auditar campañas en marcha. Benchmarks direccionales (2025-2026); los reales salen de la cuenta.

## Embudo de métricas (creativo → negocio)

| Etapa | Métrica | Fórmula | Benchmark | Qué dice |
|---|---|---|---|---|
| Atención | **Hook rate / Thumbstop** | views 3s ÷ impresiones | <15% malo · 15-25% promedio · 25-35%+ fuerte (hasta 30-45%) | ¿el creativo frena el scroll? |
| Interés | **Hold rate** | views 15s ÷ views 3s | — | ¿mantiene la atención? |
| Intención | **CTR** (link) | clics ÷ impresiones | <0.5% pobre · >1.5% fuerte | ¿da ganas de clickear? |
| Costo entrega | **CPM** | gasto ÷ (impresiones/1000) | LatAm hispana << Tier-1 ($10-23) | costo de alcanzar 1.000 |
| Costo intención | **CPC** | gasto ÷ clics | global tráfico ~$0.70 | costo por clic |
| **Negocio** | **CPA / costo conversación / CPI** | gasto ÷ conversiones | tu norte real | costo del resultado |
| **Negocio** | **ROAS / CAC vs LTV** | ingreso ÷ gasto | métrica final | ¿ganás plata? |
| Salud | **Frecuencia** | impresiones ÷ alcance | >3 alerta · >5 fatiga | ¿quemaste la audiencia? |

**Vanity a ignorar en performance**: reach, impresiones, likes, "engagement" suelto.

## Learning phase

- Cada ad set necesita **~50 conversiones del evento optimizado por semana** para salir de learning (guía, no muro).
- "**Learning Limited**" = no llega → entrega inestable, CPA inflado.
- Causas típicas: budget fragmentado en muchos ad sets, evento de optimización demasiado raro/profundo, budget total bajo.
- Fix: consolidar, elegir evento más frecuente, concentrar budget. **No toques el ad set los primeros 7 días** (cada cambio reinicia el learning).

## Optimization levers (síntoma → causa → fix)

**CPA alto:**
1. Revisá la **landing/flujo post-click primero** (¿el problema es después del click? respuesta lenta por mensajería, onboarding largo, app que no convierte).
2. Achicá/ajustá targeting.
3. Probá ángulos nuevos de creativo.
4. Mejorá relevancia (creativo↔audiencia).
5. Ajustá bid/estructura.

**CTR bajo:** creativo no resuena (probá hooks/ángulos nuevos) · mismatch de audiencia · fatiga (refrescá).

**CPM alto:** audiencia muy angosta (ampliá) · mucha competencia (probá placements) · relevancia baja (mejor creativo).

**Hook rate bajo:** los primeros 3 seg no enganchan → nuevos hooks (pattern interrupt, pregunta, antes/después). Derivá a `/meta-creativos`.

**Diagnóstico cruzado:**
- Hook alto + CTR bajo → el creativo llama pero la **oferta/copy** no cierra.
- CTR alto + CPA alto → clickean pero **no convierten**: landing/flujo o público equivocado.
- Todo bajo + frecuencia alta → **fatiga**: refrescá creativo o ampliá audiencia.

## Escalado sin romper learning

- Subí budget **máx 20% cada 48-72 hs** (algunos hasta 20-30% cada pocos días).
- Duplicar de golpe → resetea learning → CPA arriba 3-5 días.
- Escalá **combinaciones ganadoras**, no todo a la vez.

## Cuándo matar

- Gasto > **~2× el budget de test** con cero conversiones → pausá y diagnosticá.
- Proyección de Meta con solo **10-20 conv/sem** → subfinanciado, reestructurá antes de quemar.

## Errores que queman presupuesto (checklist)

1. Budget diario ridículo ($1-5/ad set). 2. Demasiados ad sets ("Learning Limited", CPA +20-50%). 3. Objetivo equivocado (optimizar por clics cuando querés conversaciones/installs → -25-40% del budget). 4. Targeting mal calibrado (ni "todos" ni asfixiante). 5. Escalar de golpe (resetea learning). 6. Creativo IA con aspect ratio mal (Meta recorta, pierde info). 7. **Solapamiento de audiencias** (tus ad sets compiten → CPM +15-35%; usá Audience Overlap tool). 8. Set & forget (fatiga sin notarlo). 9. Sobre-invertir retargeting (pool chico se agota) y subfinanciar prospecting. 10. Tocar el ad set cada día (reinicia learning) — dejá correr 7 días.

## Tracking — fallas comunes

- Confiar solo en el Píxel post-iOS14 pierde 61-72% de conversiones mobile → faltan eventos. Verificá **Píxel + CAPI con deduplicación** (`event_id` compartido).
- Disparar Purchase/Lead en el **click del botón** en vez de en la **confirmación real** → conversiones infladas/equivocadas.
- Event Match Quality bajo (<6) → mandá más identificadores hasheados.
- Aggregated Event Measurement: dominio verificado, top 8 eventos priorizados.

## Atribución

- La atribución de la plataforma está **inflada**. Usá UTMs consistentes, compará contra GA4, mirá **CAC blended** (gasto total ÷ altas reales), no solo el CPA que reporta Meta.

## Ejemplo: marketplace de dos lados — los números a vigilar

- **Oferta (proveedores)**: costo por conversación iniciada → costo por alta → % alta→activo.
- **Demanda (compradores)**: CPI → costo por primera compra/reserva → costo por compra pagada.
- **Ambos**: hook rate + CTR (palanca de costo del creativo) + frecuencia (fatiga).
