#!/bin/bash
# UserPromptSubmit hook — Personal AI Dev Studio
# Detects add/edit and design intent in the user's prompt and reminds the
# orchestrator of its standing authorizations (CLAUDE.md § Pipeline
# auto-invocation and § Global skills).
#
# Reads the hook payload JSON on stdin. We grep the raw payload rather than
# parsing JSON: the keywords below do not appear in the other payload fields
# (session_id, transcript_path, cwd, hook_event_name), so a raw match is safe
# and avoids a python/jq dependency.

payload=$(cat)

# Case-insensitive, accent-aware intent keywords (Spanish + English).
if echo "$payload" | grep -iqE "agreg|a[nñ]ad|implementa|nueva feature|nuevo feature|crea(r)? (un|una|el|la)|edita|modifica|construye|add |implement|build (a|the)|create (a|the)|new feature"; then
  echo "[router] Esta solicitud parece de agregar/editar algo. Tienes autorizacion permanente (CLAUDE.md) para auto-invocar el pipeline segun el tamano:"
  echo "  - Feature nueva no trivial -> AUTO-INVOCA /team-new-feature (anuncialo en una linea; el usuario puede decir 'directo' para saltarlo)"
  echo "  - Arreglo de bug -> patron Bug Fix (qa-tester -> lead -> specialist -> qa-tester)"
  echo "  - Edit trivial/cosmetico -> hazlo directo, sin pipeline."
fi

# Design / frontend intent -> mandatory design skill suite.
# Short tokens (ui, ux, css) need word boundaries — bare "ui" matches inside
# ordinary Spanish words like "quiero" (false positive found 2026-06-10).
if echo "$payload" | grep -iqE "dise[nñ]|design|\bui\b|\bux\b|ui/ux|frontend|front-end|landing|estilo|style|\bcss\b|tailwind|componente|component|p[aá]gina|website|interfaz|layout|\banima|brand|logo|mockup"; then
  echo "[router] Intencion de diseno/frontend detectada. REGLA DURA (CLAUDE.md + global-skills-map.md):"
  echo "  Engancha la suite de diseno obligatoria: impeccable, ui-ux-pro-max, emil-design-eng, design-taste-frontend (+ derivados segun el caso)."
  echo "  Los subagentes no tienen Skill tool: invoca las skills en el loop principal e inyecta la guia destilada en sus prompts."
fi

exit 0
