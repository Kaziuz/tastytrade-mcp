# Renovación de credenciales

## API Key de OpenAI para el túnel

1. Accede a [OpenAI Platform → API keys](https://platform.openai.com/settings/organization/api-keys) en la organización/proyecto del túnel.
2. Crea una clave **Restricted** con **Tunnels Read + Use**. Guarda su valor en el gestor de contraseñas. El perfil sigue referenciando `env:CONTROL_PLANE_API_KEY`.
3. Detén la instancia activa con **Ctrl+C**. Vuelve a iniciar `./scripts/start-tastytrade.sh` e introduce la clave nueva en el cuarto prompt. Conserva el mismo perfil y la misma asociación de workspace.
4. Comprueba el estado de disponibilidad y prueba una consulta de lectura desde ChatGPT. Una vez comprobada la clave nueva, revoca la clave anterior si ya no la usa otro consumidor. Si fue comprometida, revócala inmediatamente.

Consulta [Secure MCP Tunnel](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels) para confirmar los requisitos de organización y workspace.

## Personal Grant de Tastytrade

Usa el grant vigente mientras funcione. El MCP canjea el refresh token por access tokens de vida corta. Si necesitas reemplazar un grant perdido, revocado o comprometido, gestiona solo ese grant desde **Manage → My Profile → API → OAuth Applications** y conserva `read` como alcance. La regeneración del Client Secret puede invalidar grants activos de esa aplicación. Para un secreto comprometido, sigue el procedimiento oficial y actualiza el secreto y los grants afectados en tu gestor.

Detén el cliente antes de cambiar lo que introduce el script. Tras reiniciar, valida el scope sin `trade`, el modo de solo lectura y una consulta de lectura. Evita copiar credenciales en comandos, archivos de configuración compartidos o tickets. [OAuth de Tastytrade](https://developer.tastytrade.com/docs/authentication/oauth2/)
