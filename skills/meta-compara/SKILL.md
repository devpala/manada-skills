---
name: meta-compara
description: >-
  Compará HEAD-TO-HEAD dos o más iteraciones de pauta de Meta Ads (ej. ad set v1 con intereses vs ad
  set v2 broad, o el mismo ad set en dos períodos distintos) usando datos REALES vía un MCP/conector
  de Meta Ads (read-only) o métricas pegadas, y emití un veredicto de si el cambio MEJORÓ, EMPEORÓ o
  quedó EMPATADO — con disciplina estadística sobre el tamaño de muestra — y una única recomendación
  priorizada de la próxima palanca a tocar. Es el skill de "iteración con memoria": cierra el loop
  cambio → medición → veredicto → próximo cambio, y deja constancia en la nota de campaña del
  proyecto. Invocar SIEMPRE que el usuario diga "/meta-compara", "compará las campañas", "comparado
  con los resultados anteriores", "mejoró la campaña?", "v1 vs v2", "funcionó el cambio", "cómo viene
  el broad vs el anterior", "el swap sirvió?", "compará iteraciones", "antes vs después de la pauta",
  o pregunte si un cambio que le hizo a un ad set/campaña dio resultado comparado con la versión
  previa. NO usar para: diagnosticar en profundidad UNA campaña que corre sola sin punto de
  comparación (eso es `/meta-audit`), planificar la estructura/presupuesto de una campaña nueva desde
  cero (eso es `/meta-campana`), generar copy/creativos (eso es `/meta-creativos`), ni crear/activar
  campañas reales (eso es trabajo aparte, con OK explícito). Head-to-head comparison of Meta Ads
  iterations with sample-size discipline, a verdict and one prioritized next lever.
---

# meta-compara — comparar iteraciones de pauta head-to-head

Este skill responde una sola pregunta, bien: **¿el cambio que hicimos sirvió?** Toma dos (o más)
iteraciones de la misma pauta — un ad set viejo vs uno nuevo, el mismo ad set antes/después de un
ajuste — trae sus métricas reales del MCP, y devuelve un veredicto honesto más una única próxima
acción. Es el cierre del loop que arrancan `/meta-campana` (planificar) y `/meta-audit` (diagnosticar
y proponer un fix): sin `/meta-compara`, cada iteración es un cambio a ciegas.

| Skill | Rol |
|---|---|
| `/meta-campana` | Planifica y deja el spec YAML (no ejecuta). |
| `/meta-audit` | Diagnostica UNA campaña que corre, síntoma → causa → fix. |
| `/meta-creativos` | Genera creativos/copy/hooks. |
| **`/meta-compara`** (este) | **Compara iteraciones entre sí** y decide si el cambio funcionó. |

## Regla de oro: read-only, siempre

Este skill nunca pausa, activa ni cambia presupuestos — ni un ad set, ni una campaña. Solo lee: con las
tools de lectura de tu MCP de Meta Ads (ej. `report_metrics`, `list_campaigns`, `account_status`) o con
métricas/exports que pegue el usuario. Si de la comparación surge que hay que pausar algo o mover budget,
la recomendación se la das al usuario — vos no tocás la cuenta.

## Flujo de trabajo

### Paso 1 — Identificar las iteraciones a comparar

Si el usuario ya nombró las dos (o más) iteraciones — por nombre de ad set, por ID, o simplemente
"el v1 y el v2", "el de antes y el broad" — confirmá cuáles son y pasá al Paso 2.

Si no las nombró (p. ej. te preguntó "¿mejoró la campaña?" sin especificar), corré
`report_metrics` (o el equivalente de tu MCP) con `level: adset` y `date_preset: maximum` para listar los ad sets de
la campaña en cuestión, y proponé la comparación más obvia: **el ad set activo vs su predecesor
pausado**. La convención de naming del usuario te da la pista — p. ej. un patrón tipo
`META_<Objetivo>_<Audiencia>_<Geo>_<Variante>_<Quarter>` (ej. `META_CWA_Proveedores_CiudadX_2026Q3`
vs `..._BROAD_2026Q3`); la parte `<Variante>` es la que cambió entre iteraciones y suele decirte qué se
probó.

### Paso 2 — Traer métricas por iteración

Para cada iteración, `report_metrics` con `level: adset` (usá `level: ad` en cambio si
la comparación es específicamente entre dos creativos dentro del mismo ad set, no entre ad sets).

Si las iteraciones corrieron en fechas distintas — o si una quedó pausada pero siguió goteando gasto
residual después de pausarse — acotá cada llamada con `since`/`until` (formato `YYYY-MM-DD`) para que
cada número le corresponda de verdad al período que le toca a esa iteración. Comparar todo el
historial de un ad set contra solo 3 días del otro te da un veredicto mentiroso.

### Paso 3 — Normalizar las métricas (y el gotcha del conteo de conversaciones)

Para cada iteración, extraé y alineá en una tabla: gasto, impresiones, reach, frequency, CPM, CTR, CPC,
conversaciones y CAC (costo por conversación).

**Gotcha crítico — leelo con cuidado antes de calcular el CAC.** Si la campaña optimiza por conversaciones
de mensajería (Click-to-WhatsApp/Messenger), la métrica real vive dentro de `actions[]` como
`onsite_conversion.messaging_conversation_started_7d`. NO uses `total_messaging_connection` ni el
campo resumido "conversaciones" que a veces devuelve el output del MCP — ese campo puede sumar varios
action types superpuestos (conexiones + mensajes + conversaciones iniciadas) y termina duplicando el
conteo, lo que infla las conversiones reales y te da un CAC falsamente bueno. El **CAC real** es
siempre: `gasto ÷ conversation_started_7d`. Si no encontrás ese campo en la respuesta, decilo
explícitamente en vez de aproximarlo con otro — un CAC mal calculado es peor que no tener CAC.

Armá la tabla comparativa, algo así:

| Métrica | Iteración A | Iteración B | Δ |
|---|---|---|---|
| Gasto | $X | $Y | — |
| Impresiones | ... | ... | ... |
| CTR | ... | ... | ... |
| CPM | ... | ... | ... |
| Conversaciones (conversation_started_7d) | ... | ... | ... |
| **CAC** | **$...** | **$...** | **...×** |

### Paso 4 — Veredicto, con disciplina estadística

Declarás MEJOR / PEOR / EMPATE por métrica, pero la confianza del veredicto tiene que ser proporcional
al tamaño de muestra — no todo lo que se mueve es señal. Con **menos de 500 impresiones o menos de 3
conversaciones de cualquiera de los dos lados**, calificá el veredicto como "tendencia, no
concluyente" en vez de darlo por sentado. Esto no es burocracia: con 1 conversación de cada lado, un
CAC 3 veces mejor puede ser ruido tan fácilmente como puede ser señal real, y recomendar matar una
iteración por eso sería tirar a la basura una muestra que todavía no habló.

La única excepción para actuar sobre muestra chica: una **sangría obvia de CAC** — más de 3× el gate
vigente — amerita frenar aunque la muestra sea chica, porque ahí el downside de seguir gastando pesa
más que el de esperar más data.

### Paso 5 — Contrastar contra la nota de campaña: ¿el cambio atacó lo que se proponía atacar?

Si el proyecto documenta sus campañas (ej. `docs/marketing/campaigns-<slug>.md` o la carpeta de notas
que use el usuario), leé la nota relevante para recuperar:

- El **gate vigente** — el umbral de costo por conversación que define si la iteración va bien (ej.
  "≤ X por conversación"). Casi siempre está en el frontmatter o en el bloque de "Registro"/
  "Operación" de la nota.
- La **hipótesis que motivó el cambio** de iteración — normalmente documentada en un bloque tipo "Qué
  cambia vs el ad set anterior" (ej.: el cambio a broad se hizo específicamente para bajar el CPM, que
  estaba 2-3× el benchmark por una audiencia asfixiada).

Si no hay nota, pedile al usuario el gate y la hipótesis en una línea.

Con eso, contrastá: la métrica que efectivamente se movió, ¿es la misma que la hipótesis decía que iba
a moverse? Si el cambio fue "sacar intereses para bajar el CPM" pero lo que mejoró fue el CTR y el CPM
quedó igual, decilo — es información valiosa sobre qué palanca realmente está actuando.

### Paso 6 — Proponer la siguiente mejora (una sola, priorizada)

No entregues una lista de sugerencias lavada. Dado el veredicto y el contraste del Paso 5, elegí **una**
palanca priorizada para la siguiente iteración — creativo, audiencia, geo, presupuesto o placement — y
decí por qué esa y no otra. Sumale el gate que hay que usar para evaluarla y una fecha sugerida de
próximo checkpoint (usá el ritmo que ya tiene la campaña — normalmente checkpoints de 5-7 días, para no
tocar el ad set antes de que salga de learning).

### Paso 7 — Registrar en la nota de campaña (aditivo, nunca reescribas lo existente)

Appendeá a la nota de campaña una sección nueva con la fecha de hoy, siguiendo el mismo patrón que ya
use el "Registro"/bitácora de la nota (típicamente bullets fechados al final del archivo):

```markdown
## Comparación <YYYY-MM-DD>

| Métrica | <Iteración A> | <Iteración B> | Δ |
|---|---|---|---|
| ... | ... | ... | ... |

**Veredicto**: <MEJOR/PEOR/EMPATE por métrica clave, con la calificación de confianza>.
**¿Atacó la hipótesis?**: <sí/no/parcial, y por qué>.
**Próxima acción**: <la única recomendación priorizada> — checkpoint sugerido <fecha>.
```

Nunca borres ni reescribas contenido existente de la nota — solo agregás esta sección al final (o donde
ya viene la bitácora de esa nota). Si la nota no existe todavía, decíselo al usuario en vez de crearla
sin avisar; puede que el veredicto merezca su propia nota nueva.

## Reglas duras

- **Read-only sobre la cuenta, sin excepción.** Nunca pausás, activás ni cambiás budgets desde este
  skill. Si el diagnóstico pide una acción de escritura, proponela — no la ejecutés.
- **No inventes métricas.** Todo número sale del MCP o de los datos que pegó el usuario. Si un campo no está en la respuesta (p. ej. no
  hay `conversation_started_7d` para una iteración), decilo explícitamente en vez de estimarlo o
  aproximarlo con otro campo.
- **Una sola moneda.** Usá la moneda de la cuenta publicitaria en toda la tabla y aclarala — no
  mezcles monedas ni compares benchmarks en dólares contra gasto en moneda local sin convertir.
- **Una sola recomendación por comparación**, no una lista de "podrías probar A, B o C". El valor de
  este skill es cerrar el loop con una decisión, no abrir diez puertas nuevas.
- **Muestra chica no es excusa para no dar veredicto — es excusa para calificarlo bien.** "Tendencia,
  no concluyente" sigue siendo información útil; lo que no hay que hacer es dar un veredicto categórico
  con 1 conversación de cada lado como si fuera definitivo.

## Ejemplo de referencia

Con estos datos hipotéticos (montos en unidades de la moneda de la cuenta):

- **v1** `META_CWA_Proveedores_CiudadX_2026Q3` (intereses, pausado): gasto 120, 1.400
  impresiones, CTR 1,2%, CPM 86, 1 conversación → CAC 120.
- **v2 broad** `META_CWA_Proveedores_CiudadX_BROAD_2026Q3` (activo): gasto 40, 480 impresiones,
  CTR 1,05%, CPM 83, 1 conversación → CAC 40.

El veredicto esperado: **v2 tendencia mejor en CAC (~3× más bajo)**, CPM prácticamente sin cambio
(la hipótesis de "sacar intereses baja el CPM" todavía no se confirma con este volumen), pero **la
muestra no es concluyente** — ambos lados están debajo de 500-1.500 impresiones y con solo 1
conversación cada uno, así que "3× mejor" es una tendencia a vigilar, no un hecho probado. La próxima
acción: **sostener el ad set v2 sin tocarlo hasta el próximo checkpoint** (no escalar budget ni volver
al v1 con esta muestra), evaluado contra el gate vigente de la campaña en la fecha de checkpoint
anotada en su nota.
