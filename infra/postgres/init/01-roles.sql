-- Un rol por servicio. Las contraseñas llegan como variables de entorno del
-- contenedor (ver compose.yaml) y se leen con \getenv, así no hay secretos aquí.
-- Si falta alguna, la variable de psql queda sin definir y este script falla.

\getenv mlflow_pw MLFLOW_DB_PASSWORD
\getenv litellm_pw LITELLM_DB_PASSWORD
\getenv bank_mcp_pw BANK_MCP_DB_PASSWORD
\getenv fin_mcp_pw FIN_MCP_DB_PASSWORD
\getenv rag_mcp_pw RAG_MCP_DB_PASSWORD
\getenv ingest_pw INGEST_DB_PASSWORD
\getenv seed_pw SEED_DB_PASSWORD

-- LOGIN permite conectarse; sin más atributos no son superusuarios ni pueden crear roles o BDs.
CREATE ROLE mlflow   LOGIN PASSWORD :'mlflow_pw';
CREATE ROLE litellm  LOGIN PASSWORD :'litellm_pw';
CREATE ROLE bank_mcp LOGIN PASSWORD :'bank_mcp_pw';
CREATE ROLE fin_mcp  LOGIN PASSWORD :'fin_mcp_pw';
CREATE ROLE rag_mcp  LOGIN PASSWORD :'rag_mcp_pw';
CREATE ROLE ingest   LOGIN PASSWORD :'ingest_pw';
CREATE ROLE seed     LOGIN PASSWORD :'seed_pw';
