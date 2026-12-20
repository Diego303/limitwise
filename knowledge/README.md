# Base de conocimiento

Documentos fuente del RAG (corpus `policy`). El corpus `model` no vive aquí: `ingest` lo descarga del run del modelo `champion` en MLflow.

## Convenciones

Cada documento empieza con frontmatter:

```yaml
---
doc_id: politica-aumento-limite
title: Política de aumento de límite de tarjeta
version: 1.0
---
```

- Cada regla es una sección de nivel 3 con su ID: `### R-03 · Multiplicador máximo por banda`.
- El ID de la sección (`R-03`) es el `section_id` del chunk y lo que cita el agente.
- Todo ID de regla del motor (`services/fin_mcp/.../rules/engine.py`) debe tener su sección aquí, y al revés. Hay un test que lo comprueba.
