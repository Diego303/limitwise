-- Las tres bases de datos del proyecto. MLflow y LiteLLM son dueños de la suya
-- y se encargan de crear sus propias tablas; `app` la gestionamos nosotros.
CREATE DATABASE app;
CREATE DATABASE mlflow OWNER mlflow;
CREATE DATABASE litellm OWNER litellm;

-- Por defecto cualquier rol puede conectarse a cualquier base de datos
-- (el permiso CONNECT lo tiene PUBLIC, que significa "todos"). Lo quitamos y
-- damos acceso solo a quien lo necesita. Los dueños de mlflow y litellm
-- ya pueden conectarse a la suya.
REVOKE CONNECT ON DATABASE app, mlflow, litellm FROM PUBLIC;
GRANT CONNECT ON DATABASE app TO bank_mcp, fin_mcp, rag_mcp, ingest, seed;
