# Instalación local en macOS

## 1. Requisitos e instalación

Usa macOS compatible con Homebrew, Git y Node.js 22 o posterior con npm. La línea de referencia del repositorio es Node.js 22. Si ya tienes una versión compatible de Node y tunnel-client, puedes reutilizarlas. El script se preparó con tunnel-client 0.0.22.

```sh
brew install node@22 openai/tools/tunnel-client
export PATH="$(brew --prefix node@22)/bin:$PATH"
node --version
npm --version
tunnel-client --version
```

Sigue la instalación oficial si necesitas añadir Homebrew. [Homebrew](https://brew.sh/) · [Instalación de tunnel-client](https://github.com/openai/tunnel-client#installation)

Clona el fork cuando esté publicado. Reemplaza `TU_USUARIO` por su propietario. La base oficial se obtiene de [tastytrade/tastytrade-mcp](https://github.com/tastytrade/tastytrade-mcp). El clon exclusivo del upstream contiene el MCP y carece del script de esta adaptación.

```sh
git clone https://github.com/TU_USUARIO/tastytrade-mcp.git
cd tastytrade-mcp
git remote add upstream https://github.com/tastytrade/tastytrade-mcp.git
npm ci --ignore-scripts
npm run build
test -f dist/index.js
```

## 2. OAuth de producción con scope `read`

Si ya tienes la aplicación y el grant válidos, conserva ambos. En una instalación nueva:

1. En el portal de Tastytrade abre **Manage → My Profile → API → OAuth Applications → New OAuth client**. Selecciona `read` para la integración y deja `trade` deshabilitado. Si el formulario exige una URI de redirección, utiliza una URI HTTPS válida que controles. El arranque diario utiliza un Personal Grant y carece de callback interactivo.
2. Guarda el Client ID y el Client Secret en tu gestor de contraseñas. Desde **Manage → Create Grant**, crea un grant personal y guarda el refresh token. Si se permite elegir scopes del grant, conserva solo `read`.
3. Usa los tres valores de la misma aplicación y el mismo entorno de producción. El grant de certificación no funciona con el arranque de producción.

[OAuth oficial de Tastytrade](https://developer.tastytrade.com/docs/authentication/oauth2/)

## 3. Túnel, clave restringida y perfil

1. En [OpenAI Platform → Tunnels](https://platform.openai.com/settings/organization/tunnels), crea un túnel o reutiliza el existente. Selecciona la organización autorizada y asocia el túnel al workspace de ChatGPT que usará el plugin. Crear o editar requiere **Tunnels Read + Manage**.
2. En [OpenAI Platform → API keys](https://platform.openai.com/settings/organization/api-keys), crea una clave **Restricted** en la organización/proyecto adecuados. Dale **Tunnels Read + Use** y deja sin acceso los permisos ajenos a esta operación. La identidad asociada también necesita los permisos correspondientes. Guarda la clave en tu gestor de contraseñas.
3. Solo en una instalación nueva, desde la raíz del checkout ejecuta lo siguiente. Sustituye el identificador ficticio en tu terminal privada. El perfil se guarda en el directorio de configuración de tunnel-client fuera del checkout; deja la clave como referencia al entorno.

```sh
tunnel-client init \
  --sample sample_mcp_stdio_local \
  --profile tastytrade \
  --tunnel-id tunnel_0123456789abcdef0123456789abcdef \
  --control-plane-api-key-ref env:CONTROL_PLANE_API_KEY \
  --mcp-command '/usr/bin/env -u CONTROL_PLANE_API_KEY node dist/index.js'
```

El comando usa la ruta relativa portable al build. El script entra en la raíz del repo antes de iniciarlo. Si ya tienes un perfil `tastytrade`, omite `init`. El script reutiliza el perfil y fija el comando stdio para esa ejecución. Consulta la [guía de túneles de OpenAI](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels).

## 4. Conectar ChatGPT y verificar

1. Inicia el script descrito en [Uso diario](GUIA_USO_DIARIO.md). El Mac debe permanecer activo.
2. En **Plugins** de ChatGPT, crea un **Custom MCP server** únicamente si el workspace aún carece de la conexión. Selecciona **Tunnel**, elige el túnel asociado y completa los controles de acceso del workspace. El titular del grant debe ser el único usuario autorizado a consultar su cuenta, salvo autorización explícita y controles de acceso acordes.
3. Si **Tastytrade Opciones Copiloto** ya utiliza el túnel, selecciona el plugin existente en ChatGPT y prueba una consulta de símbolo o cadena de opciones. Revisa que la superficie descubierta corresponda al MCP de lectura. La conexión de ChatGPT usa el túnel y el OAuth del broker permanece en el Mac.

[Conectar y probar un plugin](https://developers.openai.com/plugins/deploy/connect-chatgpt)

## 5. Publicar estas modificaciones en un fork

Después de aprobar el resultado de auditoría, crea un **fork público** con el botón **Fork** del [proyecto oficial](https://github.com/tastytrade/tastytrade-mcp). Si usas GitHub CLI y ya iniciaste sesión, el equivalente es `gh repo fork tastytrade/tastytrade-mcp --clone=false --remote=false`. Si el fork ya existe, reutilízalo. [Manual de GitHub CLI](https://cli.github.com/manual/gh_repo_fork)

Para el checkout original cuyo `origin` aún apunta al upstream:

```sh
git remote rename origin upstream
git remote add origin https://github.com/TU_USUARIO/tastytrade-mcp.git
git add -- README.md GUIA_INSTALACION.md GUIA_USO_DIARIO.md GUIA_RENOVACION_CREDENCIALES.md .env.example .gitignore scripts/start-tastytrade.sh
git diff --cached --check
git diff --cached --name-status
git commit -m "Document and script local read-only Tastytrade MCP startup"
git push -u origin HEAD:main
```

Revisa el destino del push y el correo de autor que quedará público. Si prefieres ocultar ese correo, configura antes del commit tu dirección `noreply` de GitHub. Conserva `LICENSE` y `NOTICE`. El código usa MIT y la documentación vendorizada se redistribuye bajo el permiso específico de `NOTICE` para este software y sus derivados.
