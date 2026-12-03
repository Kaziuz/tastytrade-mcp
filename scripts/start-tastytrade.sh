#!/bin/bash
set +x
set +v
set -euo pipefail

fail() {
  printf 'Tastytrade MCP: %s\n' "$1" >&2
  exit 1
}

# Find Homebrew binaries even when the invoking shell has a minimal PATH.
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
unset NODE_OPTIONS NODE_DEBUG NODE_DEBUG_NATIVE
unset TASTYTRADE_CLIENT_ID TASTYTRADE_CLIENT_SECRET TASTYTRADE_REFRESH_TOKEN CONTROL_PLANE_API_KEY
repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)" ||
  fail 'No se pudo localizar el repositorio.'
cd -- "$repo_dir" || fail 'No se pudo abrir el repositorio.'

node_bin="$(type -P node)" || fail 'Falta Node.js. Instala Node.js 22 o posterior.'
tunnel_bin="$(type -P tunnel-client)" ||
  fail 'Falta tunnel-client. Ejecuta brew install openai/tools/tunnel-client.'
"$node_bin" -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 22 ? 0 : 1)' ||
  fail 'Se requiere Node.js 22 o posterior.'
[[ -f dist/index.js ]] || fail 'Falta dist/index.js. Ejecuta npm ci --ignore-scripts y npm run build.'

profile=tastytrade
profile_args=()
if [[ -n "${TUNNEL_CLIENT_PROFILE_DIR:-}" ]]; then
  profile_args=(--profile-dir "$TUNNEL_CLIENT_PROFILE_DIR")
fi
if ! "$tunnel_bin" profiles list ${profile_args[@]+"${profile_args[@]}"} --json 2>/dev/null |
  "$node_bin" -e '
    try {
      const profiles = JSON.parse(require("node:fs").readFileSync(0, "utf8"));
      process.exit(profiles.some(profile => profile.name === process.argv[1]) ? 0 : 1);
    } catch {
      process.exit(1);
    }
  ' "$profile"; then
  fail 'No se encontró el perfil tastytrade. Revisa tunnel-client profiles list y la guía de instalación.'
fi

[[ -t 0 ]] || fail 'Ejecuta el script desde una terminal interactiva.'
trap 'printf "\nArranque cancelado.\n" >&2; exit 130' INT
read_secret() {
  local variable="$1" label="$2"
  printf '%s: ' "$label" >&2
  if ! IFS= read -rs "$variable"; then
    printf '\n' >&2
    fail 'Se interrumpió la lectura. Vuelve a ejecutar el comando.'
  fi
  printf '\n' >&2
  [[ "${!variable}" =~ [^[:space:]] ]] || fail "Falta $label."
}

read_secret TASTYTRADE_CLIENT_ID 'Tastytrade Client ID'
read_secret TASTYTRADE_CLIENT_SECRET 'Tastytrade Client Secret'
read_secret TASTYTRADE_REFRESH_TOKEN 'Tastytrade Personal Grant'
read_secret CONTROL_PLANE_API_KEY 'OpenAI Tunnel API Key'
export TASTYTRADE_CLIENT_ID TASTYTRADE_CLIENT_SECRET TASTYTRADE_REFRESH_TOKEN CONTROL_PLANE_API_KEY

# Use the named profile for tunnel routing, with the local build as its stdio target.
unset TUNNEL_CLIENT_CONFIG TUNNEL_CLIENT_PROFILE_FILE CONTROL_PLANE_TUNNEL_ID MCP_SERVER_URL
unset TASTYTRADE_API_URL TASTYTRADE_ALLOW_UNKNOWN_API_HOST TASTYTRADE_ALLOW_PROXY
export TASTYTRADE_ENV=production TASTYTRADE_READ_ONLY=1 TASTYTRADE_CREDENTIAL_CHANNEL=strict

printf 'Iniciando Tastytrade MCP en producción y solo lectura. Pulsa Ctrl+C para detenerlo.\n' >&2
export PATH="$(dirname -- "$node_bin"):$PATH"
# Keep the OpenAI runtime key out of the broker subprocess.
exec "$tunnel_bin" run --profile "$profile" ${profile_args[@]+"${profile_args[@]}"} \
  --control-plane.api-key env:CONTROL_PLANE_API_KEY \
  --mcp.command '/usr/bin/env -u CONTROL_PLANE_API_KEY node dist/index.js' \
  --log.level info --log.file stdout --log.http-raw-unsafe=false \
  --harpoon.capture-payloads=false --tracing.enabled=false
