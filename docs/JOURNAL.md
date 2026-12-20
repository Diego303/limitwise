# Journal de Limitwise

Diario de a bordo del proyecto: por dónde vamos y qué toca después.
El diseño completo está en [`master-guide.md`](master-guide.md). Lo aprendido en cada fase se apunta en [`notes/`](notes/).

**Cómo trabajamos:** Claude explica qué vamos a hacer y por qué → Claude escribe el código para acelerar → tú lo revisas y lo entiendes → lo ejecutas tú y miras el resultado → lo apuntamos aquí.

---

## Dónde estamos

> **Fase 0 · Esqueleto: terminada.** Siguiente: **Fase 1 · Modelo de ML** (por empezar).

Leyenda: ✅ hecho · 🔄 en curso · ⬜ pendiente

---

## Mapa de fases

| Fase | Qué construimos | Al terminar puedo… | Estado |
|---|---|---|---|
| **0 · Esqueleto** | Workspace Python, calidad de código, Postgres y MLflow | Pasar los tests y abrir MLflow en el navegador | ✅ |
| **1 · Modelo de ML** | El modelo que estima la probabilidad de impago (PD) | Ver los entrenamientos comparados y un modelo `champion` | ⬜ |
| **2 · Motor de reglas** | La política de riesgos como código determinista | Saber qué decisiones permite la política para cada caso | ⬜ |
| **3 · seed + fin-mcp** | Datos sintéticos y el primer servidor MCP (cálculos y modelo) | Puntuar la solicitud SOL-0042 desde un cliente MCP | ⬜ |
| **4 · Agente mínimo** | El agente LangChain con salida estructurada y guardrails | Obtener un informe validado de una solicitud | ⬜ |
| **5 · bank-mcp** | Solicitudes y clientes, sin exponer datos personales | Leer una solicitud sin PII | ⬜ |
| **6 · ingest + rag-mcp** | Búsqueda en la política y en la ficha del modelo | Buscar "banda B" y obtener la regla R-03 | ⬜ |
| **7 · agent-api + Open WebUI** | La API con streaming y la interfaz de chat | Hacer la demo completa en el navegador | ⬜ |
| **8 · Tracing** | Trazas de cada petición en MLflow | Ver la traza completa de una revisión | ⬜ |
| **9 · Contenedores** | Todo el sistema en Docker, con redes separadas | Levantar el sistema completo con un comando | ⬜ |
| **10 · Evals y publicación** | Medir el agente y el RAG; README, ADRs y GIF | Ver los resultados de los evals y publicar el repo | ⬜ |

---

## Fase 0 · Esqueleto ✅

**Objetivo:** tener la base sobre la que se construye todo lo demás.

| Paso | Qué hacemos | Estado |
|---|---|---|
| 0.0 | **Preparar el repo:** ignorar `TMP/`, actualizar el orden de fases en `CLAUDE.md`, revisar el autor de git y primer commit en `develop` | ✅ |
| 0.1 | **Workspace de Python:** `uv`, ruff, mypy y pytest, más el primer paquete (`contracts`) con su primera función y sus tests | ✅ |
| 0.2 | **Postgres:** contenedor, bases de datos, roles con contraseña y permisos mínimos | ✅ |
| 0.3 | **MLflow:** servidor con sus datos en Postgres y sus ficheros en un volumen | ✅ |
| 0.4 | **Cierre:** notas de la fase y marcarla como hecha (commit, push y PR a `main` los haces tú) | ✅ |

Lo aprendido y las desviaciones de la guía están en [`notes/fase-0.md`](notes/fase-0.md).

**Qué aprendo:** qué es un workspace de `uv`, el layout `src/`, el tipado estricto, cómo arranca Postgres en Docker, roles y permisos de base de datos y cómo guarda MLflow sus datos.

**Decisiones tomadas:**
- **D1:** en esta fase solo creamos el paquete `contracts`. El resto llega en su fase.
- **D2:** Postgres crea al arrancar solo las bases de datos, los roles y los esquemas vacíos. Las tablas las crea cada job. Así, cambiar una tabla no obliga a borrar todo (incluido lo guardado en MLflow).
- **D3:** `seed` pasa a la fase 3, porque fin-mcp necesita datos para funcionar.

**Registro:**
- *2026-12-20* · Análisis del repo y de la guía maestra. Decisiones D1–D3. Creado este journal.
- *2026-12-20* · Paso 0.0 hecho: `TMP/` ignorado, fases 3 y 5 reordenadas, trabajo siempre sobre `develop`, regla de modelos y coste en `CLAUDE.md`, primer commit (`f897fdd`).
- *2026-12-20* · Paso 0.1 hecho: workspace `uv` con ruff, mypy (strict) y pytest, paquete `contracts` con `catch()` y 4 tests en verde.
- *2026-12-20* · Paso 0.2 hecho: `compose.yaml` con Postgres 17 + pgvector, `scripts/gen-env.sh` para generar `.env`, y tres SQL de arranque (`01-roles`, `02-databases`, `03-app`) con 7 roles, 3 bases de datos y permisos por defecto verificados.
- *2026-12-20* · Paso 0.3 hecho: MLflow 3.18.2 en Docker (backend en Postgres, artefactos en volumen) y `scripts/fase0_smoke_mlflow.py`, que guarda un run completo.
- *2026-12-20* · Paso 0.4 hecho: notas en `notes/fase-0.md` y fase 0 marcada en `CLAUDE.md`. **Fase 0 terminada.**

---

## Fase 1 · Modelo de ML ⬜

**Objetivo:** entrenar un modelo que estime la probabilidad de impago a un mes y dejarlo registrado en MLflow.

**Pasos:** descargar los datos de UCI y pasarlos a euros → exploración rápida → variables → modelo base (regresión logística) → LightGBM → calibración → evaluación en test (AUC, KS, Brier, ECE, sesgo) → registrarlo como `challenger` → promocionarlo a `champion`. *El MLP con PyTorch queda opcional, al final.*

**Qué aprendo:** cómo separar los datos, por qué hace falta calibrar, las métricas de riesgo de crédito y cómo empaquetar un modelo con su preprocesado.

**Por decidir al empezar:**
- Dónde vive el motor de reglas para que el entrenamiento pueda simular la política en la auditoría de sesgo.
- Qué "límite solicitado" suponer en esa simulación (el dataset no lo trae).
- Cómo guardar los nombres de las variables junto a las explicaciones del modelo.
- Cómo se identifican las secciones de la ficha del modelo (`model_card.md`).

---

## Fase 2 · Motor de reglas ⬜

**Objetivo:** escribir la política de riesgos como una función pura que decide qué resultados están permitidos y el límite máximo.

**Pasos:** función `evaluate` → tests con una tabla de casos → documento de la política en `knowledge/policy/` → test que comprueba que el código y el documento coinciden.

**Qué aprendo:** por qué el LLM no decide y cómo se prueba la lógica de negocio con tablas de casos.

**Por decidir al empezar:**
- Las reglas R-09 y R-10 las aplica el agente, no el motor, así que el test de coincidencia tiene que tenerlo en cuenta.
- Faltan R-07 y R-08: ¿es un hueco intencionado?

---

## Fase 3 · seed + fin-mcp ⬜

**Objetivo:** llenar Postgres con clientes y solicitudes ficticios, y crear el primer servidor MCP.

**Pasos:**
- `seed`: identidades falsas, unas 200 solicitudes y los clientes "canario".
- La tool `score_default_risk`, probada con MCP Inspector.
- El resto de tools de fin-mcp.

**Qué aprendo:** qué es MCP, cómo se define una tool tipada y cómo una vista de base de datos oculta los datos personales.

---

## Fase 4 · Agente mínimo ⬜

**Objetivo:** un agente que usa las tools y devuelve un informe estructurado y validado.

**Pasos:**
- Agente con una tool → salida estructurada (`CreditMemo`) → LiteLLM como pasarela del LLM.
- Los guardrails, de uno en uno: evidencia, validador, datos personales, prompt injection y límites.

**Qué aprendo:** cómo funciona un agente de LangChain por dentro, los middleware y los guardrails.

**Nota:** algunos guardrails se prueban con datos falsos hasta las fases 5 y 6.

---

## Fase 5 · bank-mcp ⬜

**Objetivo:** el "banco" simulado. Da las solicitudes al agente sin datos personales y guarda los informes, siempre por código y nunca por el LLM.

**Qué aprendo:** minimización de datos y mínimo privilegio.

---

## Fase 6 · ingest + rag-mcp ⬜

**Objetivo:** que el agente pueda buscar y citar la política y la ficha del modelo.

**Pasos:** trocear los documentos → generar embeddings → guardarlos en pgvector → tools de búsqueda.

**Qué aprendo:** cómo funciona un RAG: chunking, embeddings y búsqueda vectorial.

---

## Fase 7 · agent-api + Open WebUI ⬜

**Objetivo:** la demo. El analista escribe en el chat y ve los pasos en vivo, las fuentes y las gráficas.

**Pasos:** API con streaming (SSE) → pipe de Open WebUI → plantillas del informe → gráficas.

**Qué aprendo:** streaming con SSE, los eventos de Open WebUI y cómo se pinta un informe con código y no con el LLM.

---

## Fase 8 · Tracing ⬜

**Objetivo:** ver en MLflow todo lo que pasa en cada petición: LLM, tools, guardrails y modelo.

**Qué aprendo:** trazas, spans, tracing entre servicios y cómo evitar que los datos personales lleguen a las trazas.

---

## Fase 9 · Contenedores ⬜

**Objetivo:** todo el sistema en Docker, con redes separadas y comprobaciones de salud.

**Qué aprendo:** Dockerfiles multi-stage con `uv`, segmentación de red y healthchecks.

---

## Fase 10 · Evals y publicación ⬜

**Objetivo:** medir con datos si el agente y el RAG funcionan bien, y dejar el repo listo para enseñar.

**Pasos:** golden set del agente → golden set del RAG → resultados en MLflow → README, ADRs y GIF.

**Qué aprendo:** cómo se evalúa un sistema con LLM de forma reproducible.

---

## Siguientes pasos

1. **Antes de empezar la fase 1:** decidir juntos las cuestiones de la lista "Por decidir" de la fase 1 (sobre todo dónde vive el motor de reglas).
2. **Paso 1.0:** descargar el dataset de UCI y pasarlo a euros (`prepare`).
3. **Paso 1.1:** exploración rápida de los datos (tasa de impago, distribuciones).
