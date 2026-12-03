# Uso diario

## Iniciar y detener

En una Terminal privada, ejecuta desde la raíz del repo:

```sh
./scripts/start-tastytrade.sh
```

También funciona invocando el script por su ruta absoluta desde otro directorio. Introduce cuatro valores en el orden indicado:

1. Client ID de Tastytrade.
2. Client Secret de la misma aplicación.
3. Refresh token del Personal Grant de producción con scope `read`.
4. API Key de ejecución de OpenAI con **Tunnels Read + Use**.

Cada valor se introduce con eco desactivado. El script lee del terminal, mantiene los valores en el entorno del proceso y desactiva la captura de payloads, el registro HTTP sin redacción y las trazas del cliente. No carga archivos `.env`. Deja la terminal y el Mac activos; **Ctrl+C** detiene tunnel-client y su subproceso stdio. Si ya tienes un cliente activo para el mismo túnel, detén esa instancia antes de iniciar otra.

Un Llavero local puede servir como fuente para copiar los valores a los prompts. Este arranque carece de integración automática con el Llavero y de persistencia de credenciales. Si el gestor copia por portapapeles, borra su contenido cuando termines. Evita capturas o sesiones con registro de pulsaciones.

## Uso en ChatGPT

Selecciona **Tastytrade Opciones Copiloto** en la conversación. Ejemplos de consulta: buscar un símbolo, revisar una cadena de opciones o consultar una cotización puntual. Mantén las consultas de cuenta dentro del workspace autorizado. El catálogo upstream en solo lectura incluye 70 herramientas y conserva simulaciones `dry_run_*` y la herramienta de token DXLink. Para este flujo de consultas, evita pedir simulaciones o tokens y mantén el grant `read` y el flag como controles independientes.

El MCP oficial ofrece snapshots, métricas y cadenas. Carece de una herramienta que recupere series históricas OHLCV. Tastytrade documenta eventos `Candle` de DXLink con un cliente de streaming separado, sujeto a cobertura y al intervalo elegido. Las instantáneas y los saldos históricos no son velas; pide al plugin que indique la limitación cuando falten series. [Streaming de Tastytrade](https://developer.tastytrade.com/docs/concepts/streaming/)

## Diagnóstico

| Síntoma                        | Qué comprobar                                                                                                                                                                                                                                                                                                                                                                                                            |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Falta Node.js o tunnel-client  | Ejecuta `node --version` y `tunnel-client --version`. Añade al PATH la instalación de Node o instala las dependencias descritas en la guía.                                                                                                                                                                                                                                                                              |
| Falta `dist/index.js`          | Desde el checkout, ejecuta `npm ci --ignore-scripts` y `npm run build`.                                                                                                                                                                                                                                                                                                                                                  |
| Perfil ausente                 | Ejecuta `tunnel-client profiles list`. Usa el perfil `tastytrade`. Si se guardó en otra ubicación, define `TUNNEL_CLIENT_PROFILE_DIR` con la ruta del directorio privado.                                                                                                                                                                                                                                                |
| Error del grant o cuentas      | Comprueba que aplicación, secreto y token sean de producción y de la misma aplicación. Ejecuta `npm run doctor -- --json` en una terminal privada con las tres variables de Tastytrade cargadas localmente, `TASTYTRADE_ENV=production` y `TASTYTRADE_READ_ONLY=1`. Revisa canje, cuentas, flag activo y scope `read` sin `trade`. El código 3 incluye el aviso esperado de producción; revisa el resto de advertencias. |
| 401/403 del túnel              | Comprueba la API Key de OpenAI, los permisos **Tunnels Read + Use**, la organización y la asociación con el workspace. Tras renovar la clave, reinicia el script.                                                                                                                                                                                                                                                        |
| Plugin sin conexión            | Comprueba que la sesión siga en primer plano. Con el puerto por defecto, ejecuta `tunnel-client health --url http://127.0.0.1:8080` en otra terminal. Si el perfil tiene otro puerto, utiliza su URL local.                                                                                                                                                                                                              |
| Puerto ocupado o desconexiones | Cierra la sesión previa del mismo túnel. Si el Mac entró en reposo, comprueba que el cliente haya retomado el polling antes de volver a usar el plugin.                                                                                                                                                                                                                                                                  |
| Catálogo obsoleto              | Refresca el servidor personalizado desde ChatGPT y abre una conversación nueva. Si aparecen herramientas de escritura, detén el cliente y revisa el arranque y la conexión seleccionada.                                                                                                                                                                                                                                 |

Para diagnosticar por separado el perfil, ejecuta `tunnel-client doctor --profile tastytrade --explain` desde la raíz del repo en una terminal privada con la clave de ejecución ya cargada mediante su referencia local. Usa `tunnel-client health` para verificar una sesión ya iniciada.

Revisa los diagnósticos localmente. Los metadatos del túnel y los sufijos de cuentas pueden aparecer incluso con registros seguros. Evita compartir la salida sin sanear.
