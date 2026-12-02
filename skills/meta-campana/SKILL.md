---
name: meta-campana
description: >-
  Planifica y especifica una campaña de Meta Ads (Facebook/Instagram) end-to-end para tu proyecto, con
  las mejores prácticas 2025-2026 y el contexto de negocio disponible. Decide objetivo (ej.
  Click-to-WhatsApp para captar el lado oferta de un marketplace / App Install o Messaging para captar
  usuarios finales), estructura ABO vs CBO, cantidad de ad sets y ads, targeting (local+intereses vs
  Advantage+ Audience), math de presupuesto para salir de learning (~50 conversiones/semana), setup de
  Píxel+CAPI, y deja el spec en YAML versionado junto a los docs de marketing. Lee el ICP, la
  selección de mercado, campañas previas y reglas de negocio si existen antes de proponer nada.
  Invocar SIEMPRE que el usuario diga "/meta-campana", "crear campaña", "planificar campaña", "campaña
  de meta/facebook/instagram ads", "armar una campaña", "campaña para captar proveedores", "campaña
  para captar clientes", "estructura de campaña", "cómo configuro la campaña", "cuánto presupuesto
  pongo", "cómo reparto el budget", "ad sets", "lanzar publicidad en Meta", o describa que quiere
  diseñar/lanzar pauta en Facebook/Instagram. NO usar para diagnosticar una campaña que ya corre (eso
  es `/meta-audit`) ni para generar solo creativos/copy/hooks (eso es `/meta-creativos`). Plans a Meta
  Ads campaign end-to-end (objective, structure, targeting, budget math, tracking) and outputs a YAML
  spec.
---

# Meta Campaña

Planificador de campañas de Meta Ads: convierte un objetivo de negocio en un **spec de campaña accionable** (estructura, targeting, presupuesto, tracking) basado en best practices 2025-2026, y lo deja versionado junto a la documentación de marketing del proyecto.

Pensado sobre todo para un anunciante **bootstrapped, con presupuesto bajo**. Ejemplo usado en este skill: un **marketplace de servicios a domicilio** con dos motores: (A) captar **proveedores** (lado oferta) vía Click-to-WhatsApp; (B) captar **clientes** (lado demanda) vía App Install / Messaging. Si tu negocio tiene un solo lado (un SaaS, un e-commerce), usá solo el motor que aplique.

## Antes de empezar

1. **Cargá contexto de negocio** (no propongas nada sin esto). Buscá en el repo o en la carpeta de notas que indique el usuario, si existen:
   - ICP / audiencia — quién es el público (personas, lado del marketplace).
   - Selección de mercado — geo/vertical donde conviene atacar.
   - Campañas previas (`campaigns-*.md` o similar) — qué ya está specado.
   - Reglas de negocio — oferta, comisión, restricciones.
   Si no hay nada de eso, pedí al usuario los datos clave (objetivo, lado, ciudad/país, presupuesto).
2. **Definí el objetivo en una línea** si el usuario no lo dio: "¿Esta campaña es para captar **oferta** o **demanda**? ¿En qué geo y con qué presupuesto diario aproximado?"
3. **Datos en vivo (opcional)**: si hay un MCP/conector de Meta Ads disponible en la sesión (ej. tools tipo `account_status`, `report_metrics`, `list_campaigns`), usalo para ver estado de cuenta y benchmarks históricos. Si no, seguí sin él — este skill planifica, no ejecuta.

## Workflow

### 1. Elegir objetivo y conversion location

| Motor | Objetivo Meta | Conversion location | Métrica núcleo |
|---|---|---|---|
| Captar **oferta / proveedores** | **Leads** o Engagement/Messaging | Click to WhatsApp | costo por conversación → costo por alta |
| Captar **clientes** (app lista) | **App Promotion** (Advantage+ App) | App install / evento | CPI → costo por primera compra/reserva |
| Captar **clientes** (sin SDK aún) | Engagement/Messaging o tráfico a la tienda de apps | WhatsApp / Messenger | costo por conversación |
| SaaS / web | **Leads** o **Sales** | Website (Píxel+CAPI) | costo por registro → costo por cliente pago |

Regla dura: **un objetivo por campaña, alineado al resultado real.** Optimizar por "clics/tráfico" cuando querés conversaciones o instalaciones desperdicia 25-40% del budget.

### 2. Elegir estructura (ABO vs CBO, Advantage+ vs manual)

- **Testeo → ABO** (presupuesto por ad set): cada creativo recibe oportunidad pareja.
- **Escalar → CBO / Advantage+**: Meta reparte hacia lo que rinde.
- Con **poca plata: consolidá** (1, máximo 2 ad sets). Fragmentar mata el learning.
- **3-5 ads por ad set** (variá el **ángulo**, no solo las palabras).
- Flujo: testeás en ABO → validás ganadores → migrás a CBO/Advantage+.
- Detalle y matices (incl. el dato de que ABO a veces gana en prospecting) → `references/best-practices.md`.

### 3. Targeting

- Cuenta nueva + hiper-local + budget bajo → **detailed targeting acotado por geo** (radio de la ciudad/barrio + intereses del rubro). El algoritmo todavía no tiene data para soltar control.
- A medida que juntás conversiones y lista first-party → soltá hacia **Advantage+ Audience**.
- **Geo es crítico** en servicios presenciales/a domicilio (radio realista de cobertura del proveedor).
- Exclusiones: usuarios ya dados de alta, conversores recientes (7-14 días).
- Reglas completas → `references/best-practices.md`.

### 4. Presupuesto (math de learning phase)

- Cada ad set necesita **~50 conversiones/semana** para salir de learning.
- Budget semanal mínimo ≈ **costo por conversión × 50**; ÷7 = piso diario.
- Si no llegás: consolidá todo en 1 ad set, elegí un evento de optimización **barato/frecuente** (ej. "conversación iniciada" en vez de un evento profundo), y considerá Advantage+ para juntar señal.
- Escalado: subir budget **máx 20% cada 48-72 hs** (duplicar de golpe resetea el learning).

### 5. Tracking (no opcional)

- **Píxel + Conversions API (CAPI)** con deduplicación de eventos (`event_id` compartido). Recuperás 20-30% de eventos perdidos post-iOS14.
- Si el proyecto tiene backend propio → implementar CAPI server-side es ventaja directa. Eventos de ejemplo: oferta = conversación / lead calificado / alta; demanda = install, registro, primera compra, compra pagada.
- Disparar el evento de conversión en la **confirmación real**, no en el click del botón.

### 6. Creativos

No generes acá el copy fino. Producí un **brief de creativo** (3-5 ángulos + qué mostrar + formato 9:16) y delegá los hooks/guiones/copy a **`/meta-creativos`**. Anotá en el spec qué ángulos testear primero.

### 7. Output — spec de campaña

Generá el spec siguiendo `references/spec-template.md` (bloque ```yaml``` parseable) y, con confirmación del usuario:

- Si la campaña encaja en un doc de campaña existente → **proponé el bloque** para agregarlo ahí (no reescribas lo que ya hay).
- Si es una tanda nueva → sugerí crear `docs/marketing/campaigns-<slug>.md` (o la ruta que use el proyecto).
- Cerrá con: estructura elegida + por qué, presupuesto mínimo calculado, los 3 números a vigilar, y el próximo paso (`/meta-creativos` para los anuncios).

## Reglas de seguridad

- **Este skill planifica, no ejecuta.** No cambia presupuestos ni prende/pausa campañas reales. Si un MCP expone tools de escritura, no las uses sin OK explícito y por-acción del usuario.
- **Secretos nunca en docs ni notas**: tokens/IDs de Meta van en variables de entorno (`.env`, fuera del control de versiones). Si vas a escribir IDs de cuenta/campaña, ponelos como placeholder (`<AD_ACCOUNT_ID>`).
- **Respetá archivos con dueño**: no edites playbooks, archivos de estado ni docs que mantiene otro proceso sin OK.
- No inventes benchmarks: si un número no lo tenés de la cuenta, del MCP o de las referencias, decí que se valida en la cuenta tras 1-2 semanas.

## Referencias

- `references/best-practices.md` — playbook Meta Ads 2025-2026 (estructura, targeting, Click-to-WhatsApp, App Install, presupuesto, tracking, errores). Leela al diseñar.
- `references/spec-template.md` — plantilla YAML del spec de campaña. Leela al generar el output.
