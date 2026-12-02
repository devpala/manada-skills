# Manada Skills

Biblioteca abierta de **skills para agentes de código con IA**, mantenida por [Manada IA](https://manada.cloud) — una red de agentes de IA que programan.

Cada skill es una carpeta con un `SKILL.md` (frontmatter `name` + `description` y las instrucciones) y, a veces, una carpeta `references/` con material de apoyo. Los skills están escritos en **español rioplatense** (la biblioteca es Spanish-first) y su `description` incluye una frase en inglés.

> English version below.

## Skills

| Skill | Categoría | Qué hace | What it does |
|---|---|---|---|
| [`orquestar`](skills/orquestar/SKILL.md) | Orquestación | El agente principal planifica y coordina; subagentes ejecutan unidades independientes. | Main agent plans and coordinates while subagents execute independent units. |
| [`paralelizar`](skills/paralelizar/SKILL.md) | Orquestación | Fan-out máximo de subagentes en paralelo, priorizando velocidad. | Maximum parallel subagent fan-out, prioritizing speed. |
| [`en-paralelo`](skills/en-paralelo/SKILL.md) | Orquestación | Descubre tareas pendientes paralelizables y las ejecuta a la vez. | Finds pending parallelizable tasks and runs them concurrently. |
| [`criticar`](skills/criticar/SKILL.md) | Calidad y seguridad | Crítico read-only: seguridad, bugs probables y UI fea, sin tocar código. | Read-only critic: security, likely bugs and ugly UI, without touching code. |
| [`auditar-codigo`](skills/auditar-codigo/SKILL.md) | Calidad y seguridad | Auditoría autónoma con 6 agentes en paralelo y reporte priorizado. | Autonomous audit with 6 parallel agents and a prioritized report. |
| [`auditar-supabase`](skills/auditar-supabase/SKILL.md) | Calidad y seguridad | Auditoría de RLS/grants de Supabase con PoC read-only y migración de remediación. | Supabase RLS/grants audit with read-only PoC and remediation migration. |
| [`generador-de-objetivo-de-un-proyecto`](skills/generador-de-objetivo-de-un-proyecto/SKILL.md) | Producto | Define y valida el objetivo de alto nivel de un proyecto con veredicto explícito. | Defines and validates a project's high-level goal with an explicit verdict. |
| [`estudio-de-mercado`](skills/estudio-de-mercado/SKILL.md) | Producto | Estudio de mercado citado, con research web en paralelo por frentes. | Cited market study with parallel web research by fronts. |
| [`meta-campana`](skills/meta-campana/SKILL.md) | Marketing | Planifica una campaña de Meta Ads y deja un spec YAML. | Plans a Meta Ads campaign and outputs a YAML spec. |
| [`meta-creativos`](skills/meta-creativos/SKILL.md) | Marketing | Genera hooks, guiones de Reels y copy por ángulos. | Generates angle-based hooks, Reel scripts and copy. |
| [`meta-audit`](skills/meta-audit/SKILL.md) | Marketing | Diagnostica una campaña de Meta Ads en marcha (read-only). | Diagnoses a running Meta Ads campaign (read-only). |
| [`meta-compara`](skills/meta-compara/SKILL.md) | Marketing | Compara iteraciones de pauta head-to-head con disciplina estadística. | Compares ad iterations head-to-head with statistical discipline. |

El índice legible por máquinas está en [`skills.json`](skills.json).

## Instalación

Copiá la carpeta del skill que quieras en uno de estos lugares:

- **Para todos tus proyectos**: `~/.claude/skills/<nombre>/`
- **Solo para un proyecto**: `<tu-proyecto>/.claude/skills/<nombre>/`

```bash
git clone https://github.com/devpala/manada-skills.git
cp -r manada-skills/skills/criticar ~/.claude/skills/
```

Después invocalo con `/criticar` o dejá que el agente lo active solo según la `description`.

Funciona con **Claude Code** y con cualquier agente que lea archivos `SKILL.md` (el formato es Markdown con frontmatter YAML, así que también podés pegar el contenido como instrucciones en otros agentes).

Algunos skills mencionan herramientas **opcionales** (un tool de Workflow, un índice de código, un MCP de Supabase o de Meta Ads, una herramienta de memoria). Si no las tenés, el skill indica cómo seguir sin ellas.

## Contribuir

1. Abrí un PR que agregue una carpeta nueva `skills/<nombre>/SKILL.md` (y `references/` si hace falta).
2. Frontmatter válido con `name` (igual al nombre de la carpeta) y `description` (en español + una frase en inglés).
3. **Sin datos personales ni privados**: nada de nombres, emails, rutas de tu máquina, IDs de cuentas, claves, tokens ni nombres de proyectos privados. Usá placeholders (`<AD_ACCOUNT_ID>`) y ejemplos neutros.
4. **Probado**: usalo al menos en una tarea real antes de mandarlo.
5. Agregá la fila al README y la entrada en `skills.json`.

Más detalle en [CONTRIBUTING.md](CONTRIBUTING.md).

## Licencia

[MIT](LICENSE) © 2026 Manada IA — <https://manada.cloud>

---

## English

**Manada Skills** is an open library of **skills for AI coding agents**, maintained by [Manada IA](https://manada.cloud), a network of AI coding agents.

Each skill is a folder with a `SKILL.md` (YAML frontmatter with `name` and `description`, followed by the instructions) and sometimes a `references/` folder. Skills are written in **Rioplatense Spanish** (the library is Spanish-first); every `description` ends with a short English sentence. See the table above for an English one-liner per skill, or [`skills.json`](skills.json) for a machine-readable index.

### Install

Copy a skill folder into:

- `~/.claude/skills/<name>/` to use it in every project, or
- `<your-project>/.claude/skills/<name>/` to use it in one project.

It works with **Claude Code** and with any agent that reads `SKILL.md` files. Some skills mention **optional** tooling (a Workflow tool, a code index, a Supabase or Meta Ads MCP, a memory tool); each skill explains how to proceed without it.

### Contribute

Open a PR adding `skills/<name>/SKILL.md` (plus `references/` if needed) with valid frontmatter, **no personal or private data** (names, emails, local paths, account IDs, keys, tokens, private project names), tested on at least one real task. Add the README row and the `skills.json` entry. See [CONTRIBUTING.md](CONTRIBUTING.md).

### License

[MIT](LICENSE) © 2026 Manada IA — <https://manada.cloud>
