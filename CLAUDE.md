# Limitwise

Copiloto de IA para revisar solicitudes de aumento de límite de tarjeta. La especificación completa está en `docs/master-guide.md`: léela antes de proponer cambios de diseño, y si algo de lo que te pido la contradice, avísame antes de seguir.

## Modo de trabajo: aprendizaje

Estoy construyendo este proyecto para entender cada pieza, no solo para tenerla funcionando.

- **Explica antes de escribir.** Al empezar una tarea, resume en pocas líneas qué vas a hacer, en qué fases y qué ficheros tocarás. Espera mi OK antes de escribir código.
- **Pasos pequeños.** Un cambio cada vez, de unas 150 líneas como máximo, que se pueda ejecutar y comprobar. Nada de generar un servicio entero de golpe.
- **Código legible antes que ingenioso.** Funciones cortas con nombres claros y un docstring breve que diga *por qué* existe. Comentarios solo donde la decisión no sea obvia.
- **Al terminar cada paso**, dime cómo ejecutarlo, qué debería ver (salida, run en MLflow, respuesta de la tool) y qué concepto conviene que entienda.
- **Si hay una decisión de diseño**, dame 2 opciones con su trade-off en dos líneas y recomienda una. No decidas en silencio.
- **No añadas** dependencias, ficheros, abstracciones ni configuración que la fase actual no necesite. Pregunta antes de añadir una dependencia.

## Stack y convenciones

- Python 3.12, `uv` workspace (un único `uv.lock`). PyTorch desde el índice CPU.
- Pydantic v2 para todo contrato; `pydantic-settings` para la configuración. Secretos con `SecretStr`, nunca en el código.
- ruff + mypy (strict) + pytest. Tipado completo.
- Errores gestionados en las fronteras: entradas, red, tools, modelo y LLM.
- Contratos compartidos solo en `packages/contracts` (E/S de tools y respuestas del agente).
- Durante el desarrollo, los servicios se ejecutan en local con `uv run`. Docker solo para la infraestructura (Postgres, MLflow, LiteLLM) hasta la fase 9.

## Reglas que no se rompen (ver §3 de la guía)

- El LLM no decide ni calcula: el motor de reglas fija `allowed_outcomes` y `max_limit_eur`.
- Las tools se encadenan por IDs (`application_id`), nunca reciben cifras del LLM.
- Los MCP no devuelven datos personales al agente.
- El LLM no tiene tools de escritura.
- Si un test parece incorrecto, avísame: no lo cambies ni lo rodees para que pase.

## Comandos

```bash
uv sync --all-packages                     # dependencias
uv run ruff check . && uv run mypy .       # lint y tipos
uv run pytest                              # tests (sin API keys)
docker compose up -d postgres mlflow       # infraestructura mínima
```

## Fases

Todas las fases se trabajan directamente sobre `develop`, sin ramas por fase (gitflow simplificado). Los commits, el push y la PR a `main` los hago yo: no hagas commit ni push salvo que te lo pida. Marca `[x]` al terminar cada fase y anota lo aprendido en `docs/notes/fase-N.md` (corto).

- [ ] **0 · Esqueleto**: workspace uv, ruff/mypy/pytest, compose con postgres + mlflow, init SQL de las bases de datos.
- [ ] **1 · ML, un script por etapa**: `prepare` (descarga UCI → parquet en EUR) → exploración rápida (tasa de impago, distribuciones) → features → baseline logística con MLflow → LightGBM → calibración isotónica → evaluación en test (AUC, KS, Brier, ECE, sesgo por grupo) → pyfunc registrado como `challenger` → `promote`. Cada etapa se ejecuta y se mira en MLflow antes de pasar a la siguiente. El MLP va al final y es opcional.
- [ ] **2 · Motor de reglas**: función pura + tests en tabla + test de consistencia con `knowledge/policy`.
- [ ] **3 · seed + fin-mcp**: primero `seed` (clientes y solicitudes sintéticos en Postgres, que es lo que lee fin-mcp); después solo `score_default_risk`, probada con MCP Inspector; después el resto de tools.
- [ ] **4 · Agente mínimo**: `create_agent` + una tool MCP + texto libre → salida estructurada (`CreditMemo`) → middleware de uno en uno (evidencia, validador, PII, injection, límites).
- [ ] **5 · bank-mcp**.
- [ ] **6 · ingest + rag-mcp**.
- [ ] **7 · agent-api (SSE) + pipe de Open WebUI + render y gráficas**.
- [ ] **8 · Tracing**: autolog, spans de guardrails, tracing distribuido, span processor de PII.
- [ ] **9 · Contenedores**: Dockerfile por servicio (multi-stage con uv), redes edge/core/data, healthchecks.
- [ ] **10 · Evals**: golden set del agente y del RAG → MLflow. README, ADRs y GIF.
