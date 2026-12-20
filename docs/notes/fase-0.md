# Fase 0 · Esqueleto

## Qué quedó hecho

- Workspace `uv` con un único `uv.lock`, ruff, mypy (strict) y pytest.
- `packages/contracts` con `catch()` y 4 tests.
- Postgres 17 + pgvector con 7 roles, 3 bases de datos y permisos por esquema.
- MLflow 3.18.2 con su backend en Postgres y los artefactos en un volumen.
- Scripts: `scripts/gen-env.sh` (genera `.env`) y `scripts/fase0_smoke_mlflow.py` (prueba un run completo).

## Qué aprendí

- **`default` vs `catch`:** `default` actúa cuando el campo falta; `catch`, cuando está pero es inválido. Los campos críticos no llevan `catch`.
- **El arranque de Postgres solo corre una vez** (volumen vacío). Por eso crea lo mínimo y las tablas las crean los jobs.
- **Owner no es lo mismo que permiso.** Una vista da acceso a unos datos sin dar acceso a las tablas de origen, porque se ejecuta con los permisos de su dueño.
- **`ALTER DEFAULT PRIVILEGES` solo vale para tablas futuras** y solo para las que cree el rol indicado en `FOR ROLE`.
- **Indica el driver en la URL de SQLAlchemy** (`postgresql+psycopg2://`): la 2.1 usa `psycopg` v3 por defecto.
- **MLflow separa metadatos (Postgres) y ficheros (volumen).** `--serve-artifacts` hace que los clientes no necesiten acceso al volumen.
- **PEP 723:** un script con sus dependencias en la cabecera no ensucia el proyecto.

## Desviaciones de la guía maestra

| Guía | Lo hecho | Por qué |
|---|---|---|
| `04-schema.sql` con todas las tablas | Solo `01-roles`, `02-databases`, `03-app` (esquemas vacíos y permisos); las tablas las crean `seed` e `ingest` | Cambiar una tabla no obliga a borrar el volumen (y con él MLflow) — D2 |
| Postgres en red `data` interna y sin publicar | Red por defecto y puertos solo en `127.0.0.1` | Los servicios corren en local con `uv run`. La segmentación llega en la fase 9 |
| BD y rol de LiteLLM en la fase 4 | Ya creados | El arranque solo corre una vez |
| `seed` en la fase 5 | Pasa a la fase 3, antes de fin-mcp | fin-mcp lee una vista que `seed` llena — D3 |
| Sin `scripts/` | Carpeta `scripts/` | Pedido en la fase; regla de nombres en `CLAUDE.md` |
| Contenedor de Postgres con `.env` completo | Solo recibe las contraseñas de BD | Que no vea las claves de los proveedores LLM |

## Para recordar en próximas fases

- **Fase 1:** el motor de reglas debe ser compartido entre trainer y fin-mcp (auditoría de sesgo); suponer un "límite solicitado" en esa simulación; guardar los nombres de las variables junto a las contribuciones del modelo; la muestra pequeña para el CI se genera en el test (los `.parquet` están ignorados).
- **Fase 2:** R-09 y R-10 las aplica el agente, no el motor; comprobar si faltan R-07 y R-08.
- **Fase 3:** `bank_mcp` tendrá `SELECT` en todas las tablas de `bank` (incluida `credit_history`, que no necesita): decidir si se restringe.
- **Fase 9:** el API de MLflow rechaza `Host: mlflow:5000` (403): añadir `--allowed-hosts`. `/health` está exento.
- **Erratas de la guía:** §6.4 importa `limitwise_mcp.scoring` (debería ser `limitwise_fin_mcp`) y usa `ApplicationId`, que no está definido en §7.3.
- ruff trata `limitwise_contracts` como librería externa al ordenar imports; revisarlo cuando haya varios paquetes.
