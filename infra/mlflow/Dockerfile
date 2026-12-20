# La imagen oficial no trae el driver de Postgres. La versión de MLflow debe
# coincidir con la del cliente que usarán el trainer y los servicios.
FROM ghcr.io/mlflow/mlflow:v3.18.2

RUN pip install --no-cache-dir psycopg2-binary==2.9.13
