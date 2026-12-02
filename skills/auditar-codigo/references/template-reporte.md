# Template de reporte de auditoría

Usá este template exacto para construir el archivo `<FECHA>-auditoria.md`. Reemplazá todos los placeholders `<...>`.

---

```markdown
---
app: <APP_SLUG>
fecha: <FECHA>
commit: <COMMIT_SHORT>
propuestas: <PROPUESTAS_COUNT>
status: propuesto
skill: auditar-codigo
---

# Auditoría técnica — <APP_SLUG> — <FECHA>

## Resumen ejecutivo

<3 a 5 líneas que resuman el estado técnico general del codebase auditado. Incluí: 
cuál es el área más crítica encontrada, qué patrón de problema se repite, y una
frase honesta sobre el nivel de deuda técnica general (bajo/medio/alto).
No uses lenguaje de marketing — sé directo.>

---

## Propuestas por dimensión

### A. Arquitectura y diseño

<!-- Si no hay propuestas en esta dimensión, escribí: "Sin hallazgos significativos." -->

#### A1. <Título de la propuesta>

| Campo      | Detalle |
|------------|---------|
| Prioridad  | alta / media / baja |
| Impacto    | <descripción del impacto> |
| Esfuerzo   | S / M / L |

**Problema:** <descripción del problema en 1-3 frases>

**Evidencia:**
- `archivo/ruta/Archivo.kt:42` — <descripción de lo que hace ese código>
- `otro/archivo.ts:107` — <descripción>

**Propuesta:** <qué cambiar concretamente, en 1-3 frases>

<!-- Repetir bloque para A2, A3, etc. si hay más propuestas en esta dimensión -->

---

### B. Bugs potenciales y manejo de errores

<!-- Si no hay propuestas: "Sin hallazgos significativos." -->

#### B1. <Título>

| Campo      | Detalle |
|------------|---------|
| Prioridad  | alta / media / baja |
| Impacto    | <descripción> |
| Esfuerzo   | S / M / L |

**Problema:** <descripción>

**Evidencia:**
- `archivo:línea` — <descripción>

**Propuesta:** <qué hacer>

---

### C. Performance

<!-- Si no hay propuestas: "Sin hallazgos significativos." -->

#### C1. <Título>

| Campo      | Detalle |
|------------|---------|
| Prioridad  | alta / media / baja |
| Impacto    | <descripción> |
| Esfuerzo   | S / M / L |

**Problema:** <descripción>

**Evidencia:**
- `archivo:línea` — <descripción>

**Propuesta:** <qué hacer>

---

### D. Seguridad

<!-- Si no hay propuestas: "Sin hallazgos significativos." -->

#### D1. <Título>

| Campo      | Detalle |
|------------|---------|
| Prioridad  | alta / media / baja |
| Impacto    | <descripción> |
| Esfuerzo   | S / M / L |

**Problema:** <descripción>

**Evidencia:**
- `archivo:línea` — <descripción (NO exponer el valor del secret, solo la ubicación)>

**Propuesta:** <qué hacer>

---

### E. Deuda técnica y duplicación

<!-- Si no hay propuestas: "Sin hallazgos significativos." -->

#### E1. <Título>

| Campo      | Detalle |
|------------|---------|
| Prioridad  | alta / media / baja |
| Impacto    | <descripción> |
| Esfuerzo   | S / M / L |

**Problema:** <descripción>

**Evidencia:**
- `archivo:línea` — <descripción>

**Propuesta:** <qué hacer>

---

### F. Gaps de testing

<!-- Si no hay propuestas: "Sin hallazgos significativos." -->

#### F1. <Título>

| Campo      | Detalle |
|------------|---------|
| Prioridad  | alta / media / baja |
| Impacto    | <descripción> |
| Esfuerzo   | S / M / L |

**Problema:** <descripción>

**Evidencia:**
- `archivo:línea` — <descripción>

**Propuesta:** <qué hacer>

---

## Propuestas anteriores aún vigentes

<!-- Solo incluir esta sección si existen propuestas de reportes previos que siguen sin resolverse.
     Si no hay ninguna, omitir toda esta sección. -->

- <nombre-reporte-previo> — <título de la propuesta que sigue vigente>
- <nombre-reporte-previo> — <otro título>

---

## Referencias

<!-- Links a documentación existente del proyecto que aplique a los hallazgos de este reporte.
     Solo incluir las que realmente existen. Omitir sección si no aplica ninguna. -->

- `docs/architecture.md` — decisiones de arquitectura relevantes
- `docs/api-contracts.md` — contratos de API auditados
- backlog / issues — algunos hallazgos pueden ya estar registrados ahí

---

*Reporte generado automáticamente por `/auditar-codigo`. Read-only — no modifica código.*
*Para actuar sobre una propuesta: creá un issue o un brief en tu backlog.*
```

---

## Guía de prioridades

Usá estos criterios al asignar prioridad — que sea consistente entre dimensiones:

| Prioridad | Criterio |
|-----------|----------|
| **alta**  | Puede causar pérdida de datos, fallo en producción, brecha de seguridad, o bloquea a usuarios; o deuda que ya está frenando el desarrollo activamente |
| **media** | Degrada la experiencia, complica el mantenimiento futuro, o puede convertirse en `alta` si crece |
| **baja**  | Mejora de calidad / limpieza que no bloquea nada pero vale la pena hacer en algún momento |

## Guía de esfuerzo

| Esfuerzo | Criterio |
|----------|----------|
| **S** | Cambio localizado, < 2 horas, no requiere refactor de otras partes |
| **M** | Toca 2-5 archivos o requiere coordinación entre capas, medio día a 2 días |
| **L** | Refactor amplio, múltiples módulos, posible breaking change, > 2 días |
