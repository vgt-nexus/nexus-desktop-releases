# Seguridad

## Reportar un problema

**No abras un issue público** ni publiques detalles en otro lugar.

Usa el reporte privado de GitHub: pestaña **Security** → **Report a vulnerability**.
Solo lo ven los administradores del repositorio.

Ejemplos de lo que conviene reportar:

- un instalador publicado cuyo SHA-256 o firma `.sig` no coincide;
- un archivo en una versión que no debería estar ahí;
- una clave privada, contraseña o token que aparezca en el repositorio o en una versión;
- una forma de que el launcher acepte un instalador que no fue firmado por AgenticISP.

## Qué hacemos si se filtra una clave

1. **Retirar** de inmediato las versiones afectadas: quitarlas del catálogo firmado
   y dejar de enlazarlas.
2. **Generar una clave nueva** con `agentic-hub-tools keygen`, en un equipo de confianza.
3. **Cambiar la clave en el catálogo**:
   - Si se filtró la clave de un instalador, se cambia su `release_pubkey`.
   - Si se filtró la del catálogo, se firma con la clave de respaldo y se publica
     un launcher nuevo que ya no confíe en la clave filtrada.
4. **Volver a firmar y publicar** las versiones vigentes con una etiqueta nueva.
   Nunca se reemplazan los archivos de una versión ya publicada.
5. **Avisar** a los usuarios afectados.

## Lo que este repositorio nunca debe contener

- Claves privadas (`.key`, `.pem`, `.p12`, `.pfx`, `.jks`, ni la salida de `keygen`).
- Archivos `.env`, contraseñas, tokens o el `google-services.json` del móvil.
- Código fuente de las apps.
- Datos de clientes, incluidas capturas con datos reales.
- Instaladores dentro de la rama `main`: solo van como archivos de una versión (Releases).

La comprobación automática `verificar` rechaza cualquier cambio que agregue a
`main` un archivo fuera de la lista permitida o algo con forma de clave o token.
