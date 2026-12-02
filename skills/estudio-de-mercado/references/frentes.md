# Frentes de un estudio de mercado (catálogo)

Cada "frente" es un eje de investigación independiente que corre en su propio subagente (con WebSearch).
Elegí los que apliquen a la pregunta. Cada uno devuelve **ranking + evidencia + fuentes**.

Regla común a todos: cuantificá cuando puedas, **citá la fuente** (URL/publicación) y poné **confianza**
(ALTA/MEDIA/BAJA) por fila. Lo que no se encuentra → hueco, no se inventa.

---

## 1. Demanda (¿dónde/quién pide más?)

**Objetivo:** rankear zonas/ciudades por demanda real (o proxy) del servicio.

**Scoring (cruzar varias señales, no una sola):**
- Tamaño del pool del ICP (población del segmento demográfico objetivo).
- Poder adquisitivo / NSE de la zona (ingreso por comuna/ciudad).
- Fit con "a domicilio" (hogares unipersonales, profesionales time-poor, edificios premium).
- Señal de demanda real: búsquedas (Google Trends), oferta en marketplaces a domicilio, volumen de
  hashtags/cuentas locales, listados de servicios.

**Fuentes típicas:** censo nacional / institutos y direcciones de estadística (población, hogares), estudios de
ingreso por comuna/ciudad, Google Trends, marketplaces de servicios a domicilio, prensa local, redes sociales
(volumen de hashtags por ciudad/barrio).

## 2. Oferta (¿dónde están / dónde reclutar proveedores?)

**Objetivo:** rankear zonas por densidad y accesibilidad de proveedores. **Ojo:** la geografía de
la oferta y la de la demanda suelen **divergir** — no las mezcles en una misma campaña.

**Scoring:** densidad de proveedores independientes y negocios chicos del rubro, NSE de la
zona (donde viven los proveedores, que no siempre es donde viven los clientes premium), movilidad/transporte, motivación económica, saturación de
captación.

**Canales concretos a listar:** academias/cursos del rubro (egresan proveedores nuevos), hashtags y
cuentas-directorio locales, grupos, ferias. Salida útil: direcciones para geocercar pauta + handles para
audiencias por interés/lookalike.

## 3. Competencia (¿quién juega y qué hueco hay?)

**Objetivo:** mapear competidores y encontrar el hueco/ángulo.

**Qué traer:** apps/players verticales (¿hay un líder fundeado con tracción?), el canal informal real
(muchas veces redes sociales + mensajería), sustitutos (locales físicos, cadenas), y el **ángulo ganador** que explota la
debilidad del competidor (ej. verificación + prepago + respaldo ante ausencias vs la informalidad del canal directo).

**Fuentes:** App stores (rankings/reviews/recencia de updates), Crunchbase/notas de inversión, prensa de
negocios, búsqueda de marca, presencia en redes.

## 4. Táctica de targeting (¿cómo segmentar la pauta?)

**Objetivo:** traducir demanda+oferta a una táctica de Meta Ads concreta.

**Qué traer:** pins+radio por zona (lat/lng, km), separación de campañas demanda vs oferta (porque
divergen), intereses/comportamientos candidatos, riesgo de audiencia chica (fatiga / no salir de learning),
y nivel de CPM esperado de la zona (caro/barato vs promedio del país).

**Handoff:** este frente alimenta directo a `/meta-campana` (estructura) y `/meta-creativos` (anuncios).

## 5. Regulación / barreras (opcional)

Habilitaciones, restricciones del rubro a domicilio, formas de pago dominantes (¿billeteras digitales locales?), informalidad,
impuestos. Relevante sobre todo para **selección de geo/país**.

## 6. Ticket / pricing / unit economics (opcional)

Precio típico del servicio en la zona, ticket promedio, frecuencia de recompra, y CAC esperado vs LTV.
Sirve para priorizar zonas por rentabilidad, no solo por volumen.

## 7. Estacionalidad / timing (opcional)

Picos de demanda (fechas, eventos, clima), mejor momento para entrar. Útil para calendarizar el lanzamiento.

---

## Notas de método

- **Triangulá**: ningún ranking sale de una sola fuente. Si dos fuentes se contradicen, decílo y dale más
  peso a la más confiable/reciente.
- **Proxies cuando no hay dato directo**: la demanda real raramente está medida; usá proxies (búsquedas,
  oferta a domicilio, NSE × pool) y sé explícito en que son proxies.
- **Confianza honesta**: preferí decir "MEDIA-BAJA, dato 2015 ordinal" antes que fingir precisión.
