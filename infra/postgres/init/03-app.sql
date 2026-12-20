-- Estructura vacía de la base `app`: extensión, esquemas y permisos.
-- Las tablas las crean después `seed` e `ingest`; gracias a los permisos por
-- defecto de abajo, cada tabla nueva ya nace con el acceso correcto.
\connect app

CREATE EXTENSION vector;

CREATE SCHEMA bank      AUTHORIZATION seed;
CREATE SCHEMA fin       AUTHORIZATION seed;
CREATE SCHEMA decisions AUTHORIZATION seed;
CREATE SCHEMA rag       AUTHORIZATION ingest;

-- Para usar algo dentro de un esquema hace falta USAGE en el esquema...
GRANT USAGE ON SCHEMA bank, decisions TO bank_mcp;
GRANT USAGE ON SCHEMA fin             TO fin_mcp;
GRANT USAGE ON SCHEMA rag             TO rag_mcp;

-- ...y permiso sobre cada tabla. Estas reglas se aplican a las tablas que cree
-- el rol indicado (FOR ROLE) en el futuro, no a las que ya existan.
ALTER DEFAULT PRIVILEGES FOR ROLE seed IN SCHEMA bank
  GRANT SELECT ON TABLES TO bank_mcp;
ALTER DEFAULT PRIVILEGES FOR ROLE seed IN SCHEMA decisions
  GRANT SELECT, INSERT, UPDATE ON TABLES TO bank_mcp;
ALTER DEFAULT PRIVILEGES FOR ROLE seed IN SCHEMA fin
  GRANT SELECT ON TABLES TO fin_mcp;
ALTER DEFAULT PRIVILEGES FOR ROLE ingest IN SCHEMA rag
  GRANT SELECT ON TABLES TO rag_mcp;
