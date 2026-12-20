#!/usr/bin/env bash
# Crea .env a partir de .env.example y rellena con secretos aleatorios las
# contraseñas y tokens internos que estén vacíos. No toca las claves de
# proveedores externos (Azure, Anthropic): esas las pones tú.
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -e .env ]]; then
  echo "Ya existe .env y no lo toco. Bórralo si quieres generarlo de nuevo." >&2
  exit 1
fi

cp .env.example .env
chmod 600 .env

# Variables vacías que inventamos nosotros: *_PASSWORD, *_TOKEN y dos claves
pattern='^([A-Z_]+_(PASSWORD|TOKEN)|AGENT_API_KEY|LITELLM_MASTER_KEY)=$'
mapfile -t keys < <(grep -E "$pattern" .env.example | tr -d '=')

for key in "${keys[@]}"; do
  value=$(openssl rand -hex 16)
  if [[ $key == LITELLM_MASTER_KEY ]]; then
    value="sk-$value"  # LiteLLM exige que su clave maestra empiece por sk-
  fi
  sed -i "s|^${key}=\$|${key}=${value}|" .env
done

echo "Generados ${#keys[@]} secretos en .env"
echo "Pendientes de rellenar a mano (proveedores externos):"
grep -E '^[A-Z_]+=$' .env | tr -d '=' | sed 's/^/  - /' || true
