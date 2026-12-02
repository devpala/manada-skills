# Meta Ads — Best Practices 2025-2026 (referencia)

Para anunciante bootstrapped, presupuesto bajo. Ejemplo de referencia: un marketplace local de servicios a domicilio en un mercado hispano. Dos motores: (A) proveedores (oferta) vía Click-to-WhatsApp; (B) clientes (demanda) vía App Install / Messaging.

> Datos compilados 2026-05 de docs de Meta + media buyers reconocidos. Donde un punto es disputado, está marcado. Los benchmarks son direccionales; los números reales salen de la cuenta tras 1-2 semanas.

## 0. Reglas de oro (poca plata)

1. **No fragmentes.** El error #1 con budget bajo: muchos ad sets de $1-5/día → "Learning Limited" → CPA +20-50%. Consolidá.
2. **Un objetivo por campaña**, alineado al resultado real (conversación / install), no a clics/tráfico.
3. **Testeá en ABO, escalá en CBO/Advantage+.**
4. **El creativo es la palanca #1**, no el targeting. Reels 9:16, UGC, hook en 3 seg.
5. **Píxel + CAPI desde el día 1.**
6. Mirá **CPA / costo por conversación / CPI**, no reach ni impresiones.

## 1. Estructura de campaña

**Tendencia: consolidación + automatización.** Meta renombró CBO → "Advantage Campaign Budget" y empuja Advantage+. Pero conviene **híbrido**, no dogma.

- **Advantage+** (Sales/App/Leads): Meta arma audiencia×creativo solo. Meta dice ~12% menor costo/compra. Bueno para **escalar** ganadores.
- **Manual**: control fino. Bueno para **testeo** controlado.
- **Disputado**: Lebesgue (2025) encontró ABO ganando a CBO en *prospecting* (94% vs 81% ROAS). Advantage+ NO gana siempre, menos en cuentas chicas/nuevas. → testeá, no asumas.

**ABO vs CBO:**
- **ABO** (budget por ad set): para **testear** — oportunidad pareja a cada creativo/audiencia.
- **CBO** (budget a nivel campaña): para **escalar** — Meta reparte a lo que rinde.
- **Regla de hit rate**: si 6-7 de 10 ads pegan tu meta → ABO eficiente. Si 2-3 de 10 → CBO. Bajo 50% hit rate, ABO sale caro.

**Cuántos (poca plata):** 1-2 ad sets (idealmente 1 consolidado) · 3-5 ads por ad set. Más data a Meta = más chance de salir de learning. No corras Advantage+ App + App manual a la misma audiencia (solapamiento).

## 2. Targeting (qué cambió)

**El detailed targeting está muriendo; Meta empuja "broad + IA".**
- **Advantage+ Audience** (default de Meta): trata intereses/edad como *sugerencias*; solo ubicación y edad mínima son límites duros. Hasta -32% CPA en e-commerce (dato Meta).
- 23-jun-2025: Meta consolidó categorías de interés; muchos intereses muestran "alcance limitado".
- **Cuándo SÍ usar detailed targeting (= tu caso al arrancar)**: cuenta nueva con <50 conv/sem, nicho específico, **hiper-local**, o budget <$30/día. La IA no tiene data para aprender → dale pistas.
- **Geo crítico** en servicios a domicilio: radio realista de cobertura del proveedor (no toda la ciudad si no llega).
- **Lookalikes**: pierden relevancia; Meta hace expansión implícita si le subís audiencias first-party (lista de clientes/proveedores de alto valor). Seguí subiendo la lista.
- **Retargeting**: ventanas amplias (web 180 días; video viewers/engagers 365). 
- **Exclusiones siempre**: clientes/proveedores ya dados de alta, conversores recientes (7-14 días), bounces.

**Para un marketplace local al arrancar:** detailed targeting acotado por geo (radio ciudad/barrio + intereses del rubro) → a medida que juntás conversiones + lista, soltá hacia Advantage+ Audience.

## 3. Click-to-WhatsApp (motor OFERTA / PROVEEDORES) ⭐

Ideal porque reclutar es conversacional.
- **Setup**: Auction → conversion location "Messaging Apps" → "Click to message" → WhatsApp. Necesitás WhatsApp Business.
- **Objetivo**: Meta extendió **Leads** a Click-to-WhatsApp, con flujos de calificación Q&A en Ads Manager + Advantage+. Definí **3-5 preguntas** para filtrar. Probá Leads vs Engagement/Messaging (Leads suele rendir mejor en resultados medibles; disputado, depende del caso).
- **Métrica núcleo**: Messaging Conversations Started. Pero medí el embudo: costo/mensaje → mensaje→calificado → calificado→alta → alta→activo = **costo real por proveedor reclutado**.
- **Costo (cambio jul-2025)**: Meta pasó a precio **por mensaje** (cada template se cobra). **Ventana de 72 hs GRATIS**: cuando alguien te escribe desde el ad, todos los mensajes (incl. templates) son gratis 72 hs → calificá y cerrá el alta ahí sin costo.
- **Best practices**: dejá correr ≥7 días antes de tocar; personalizá la respuesta referenciando el anuncio ("Vi que te interesó sumarte como profesional a la plataforma…"); respondé rápido (no enfriar el lead ni perder las 72 hs).
- **Errores**: optimizar por tráfico/clics; no responder rápido; no tener guion de calificación.

## 4. App Install / Advantage+ App (motor DEMANDA / CLIENTES)

**Requisito previo**: SDK de Meta en la app + eventos (install, registro, primera compra/reserva). Sin eso, AAC no optimiza.
- Optimizá por install (CPI) al principio; cuando haya volumen, por evento más profundo.
- Subí **muchos creativos** (hasta 50); refrescalos varias veces al mes. Bid: **Lowest Cost sin bid cap** (recomendación Meta).
- **Con poca plata**: AAC rinde mejor con budgets más altos (necesita volumen). Riesgo en apps de nicho: gasta en segmentos irrelevantes (un caso: solo 50.7% del gasto en la audiencia objetivo) → vigilá breakdowns por edad/género/ubicación y excluí.
- **Alternativa low-budget**: si la app es muy nueva, captá clientes por Messaging/Click-to-WhatsApp o tráfico a Play Store, y prendé AAC cuando tengas SDK+eventos+budget sostenido.

## 5. Píxel / CAPI / eventos

- Post-iOS14: confiar solo en el Píxel pierde hasta 61-72% de conversiones mobile reportadas.
- **Best practice: Píxel + CAPI con deduplicación** (mismo `event_id`) → recuperás 20-30%.
- CAPI = server-to-server (hash SHA-256 de email/teléfono/ID por HTTPS). No lo bloquean ad-blockers. Si tenés backend propio → ventaja.
- **Aggregated Event Measurement**: verificar dominio, priorizar top 8 eventos (Purchase #1, Lead #2). Apuntá a Event Match Quality > 6. Validá con Test Events.
- **Error común**: disparar Purchase/Lead en el click del botón en vez de en la confirmación real.

## 6. Presupuesto y testing (poca plata)

**Regla ~50 conversiones/semana** (guía, no muro): cada ad set la necesita para salir de learning.
- Budget semanal mínimo ≈ costo/conversión × 50; ÷7 = piso diario. (Ej: conversión $40 → ~$2.000/sem ≈ $286/día para ESE ad set.)
- Si no llegás: 1 solo ad set, evento de optimización barato/frecuente, considerar Advantage+.
- **Pisos prácticos**: $10-15/día tráfico, $50+/día conversiones. Los mínimos de Meta ($1-$5) no dan poder de optimización.

**Testing de creativos (low budget):**
1. ABO, 1 ad set, 3-6 variantes.
2. Leé hook rate/thumbstop tras ~1.000 impresiones por variante.
3. Matá los que no enganchan; dejá correr los que pegan.
4. Migrá ganadores a CBO/Advantage+.

**Cuándo matar**: gasto > ~2× el budget de test con cero conversiones → pausá y diagnosticá. Proyección de Meta con solo 10-20 conv/sem → subfinanciado, reestructurá.
**Escalar sin romper learning**: +20% cada 48-72 hs. Duplicar de golpe dispara CPA 3-5 días.

## 7. Métricas (vs vanity)

| Etapa | Métrica | Benchmark |
|---|---|---|
| Atención | Hook rate / Thumbstop (% ve ≥3 seg) | <15% malo · 25-35%+ fuerte |
| Interés | Hold rate | — |
| Intención | CTR | <0.5% pobre · >1.5% fuerte |
| Costo entrega | CPM | LatAm hispana << Tier-1 |
| Negocio | **CPA / costo conversación / CPI** | tu norte |
| Negocio | ROAS / CAC vs LTV | métrica final |

- **Frecuencia** >3 alerta, >5 fatiga → refrescá creativo o ampliá audiencia.
- Diagnóstico: hook alto + CTR bajo = oferta/copy flojos. CTR alto + CPA alto = landing/flujo o público equivocado.
- **Vanity a ignorar**: reach, impresiones, likes, "engagement" suelto.
- **Marketplace a diario**: (oferta) costo/conversación → costo/alta · (demanda) CPI → costo/primera compra · ambos: CTR + hook rate + frecuencia.
- Atribución de plataforma **inflada** → usá UTMs, compará vs GA4, mirá CAC blended.

## 8. Errores que queman presupuesto

1. Budget diario ridículo ($1-5/ad set). 2. Demasiados ad sets ("Learning Limited"). 3. Objetivo equivocado (optimizar por clics). 4. Targeting mal calibrado. 5. Escalar de golpe (resetea learning). 6. Creativo IA con aspect ratio mal (Meta recorta). 7. Solapamiento de audiencias (CPM +15-35%). 8. Set & forget (fatiga). 9. Sobre-invertir en retargeting y subfinanciar prospecting. 10. Tocar el ad set cada día (reinicia learning) — dejá correr 7 días.

> El beginner promedio quema ~$2.800 en sus primeros 90 días en errores evitables.

## Plan de arranque sugerido (ejemplo: marketplace de servicios a domicilio)

1. **Setup**: Píxel+CAPI desde backend; SDK Meta + eventos en la app; WhatsApp Business + guion de 3-5 preguntas.
2. **Proveedores (prioridad — sin oferta no hay marketplace)**: Click-to-WhatsApp, objetivo Leads, 1 ad set, geo+intereses del rubro, 3-5 creativos UGC 9:16 ("conseguí más clientes sin pagar local"). 7 días sin tocar. Medí costo/conversación → costo/alta.
3. **Clientes**: si hay SDK+eventos+budget → Advantage+ App (CPI, Lowest Cost). Si no → Messaging/Play Store mientras instrumentás.
4. **Testeo**: ABO → hook rate a ~1.000 impresiones → matá perdedores → escalá ganadores +20%/48-72hs.
5. **Diario**: CPA/costo-conversación/CPI + hook rate + frecuencia. Ignorá reach/impresiones.
