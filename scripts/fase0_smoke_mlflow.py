#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.12"
# dependencies = ["mlflow==3.18.2"]
# ///
"""Fase 0 · Comprueba que MLflow guarda un run completo (parámetro, métrica y artefacto).

Existe para verificar el servidor con un solo comando y sin depender del proyecto:
uv instala mlflow únicamente para este script. Uso: ./scripts/fase0_smoke_mlflow.py
"""

import os
import sys
import urllib.error
import urllib.request

import mlflow

TRACKING_URI = os.environ.get("MLFLOW_TRACKING_URI", "http://localhost:5000")
EXPERIMENT = "fase0-smoke"
ARTIFACT_TEXT = "hola desde el cliente"


def check_server(uri: str) -> None:
    """Falla pronto y con un mensaje claro si el servidor no responde."""
    try:
        with urllib.request.urlopen(f"{uri}/health", timeout=5):
            pass
    except (urllib.error.URLError, TimeoutError) as exc:
        sys.exit(f"MLflow no responde en {uri} ({exc}). ¿Has hecho 'docker compose up -d mlflow'?")


def main() -> None:
    check_server(TRACKING_URI)
    mlflow.set_tracking_uri(TRACKING_URI)
    mlflow.set_experiment(EXPERIMENT)

    with mlflow.start_run(run_name="prueba-fase-0") as run:
        mlflow.log_param("fase", 0)
        mlflow.log_metric("x", 1.0)
        mlflow.log_text(ARTIFACT_TEXT, "hola.txt")

    # Lo leemos de vuelta por HTTP: prueba que el artefacto se guardó y se sirve bien.
    stored = mlflow.artifacts.load_text(f"runs:/{run.info.run_id}/hola.txt")
    if stored != ARTIFACT_TEXT:
        sys.exit(f"El artefacto no coincide con lo escrito: {stored!r}")

    print(f"OK · run {run.info.run_id}")
    print(f"Míralo en {TRACKING_URI}/#/experiments/{run.info.experiment_id}")


if __name__ == "__main__":
    main()
