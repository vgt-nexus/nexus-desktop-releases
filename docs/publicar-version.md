# Publicar una versión

Solo los **administradores** del repositorio pueden crear etiquetas de versión, y por
tanto publicar. El orden importa: **la versión se publica primero como borrador, se
comprueba y solo después se hace pública.** Una vez publicada no se puede cambiar.

## 1. Preparar los archivos (fuera de GitHub)

Hazlo en un equipo de confianza. Las claves privadas no se copian a ningún otro lugar.

**Launcher (Agentic Hub)**

1. Compila el instalador del launcher Tauri.
2. Firma el instalador. El comando escribe `<instalador>.sig` e imprime el SHA-256:

   ```sh
   agentic-hub-tools sign-release <instalador> --key <clave privada> --version <x.y.z>
   ```

   La cabecera por defecto es `agentic-hub-actualizacion`.

**Nexus Pro (escritorio)**

1. En el repositorio `VGTNexusDesktop`, `npm run dist` genera el instalador
   `VGT-Nexus-NOC-Setup-<versión>.exe` y su `.sig`.
   Esto lo hace Miguel, con la llave del actualizador.

**Nexus Pro Mobile**

1. Compila el APK con EAS (perfil `production`). Esto lo hace Miguel.
2. Anota la huella SHA-256 del certificado de firma:

   ```sh
   apksigner verify --print-certs <app>.apk
   ```

**En los tres casos**

- El nombre de cada instalador debe llevar el número de versión.
- Comprueba la firma antes de publicar (no aplica al APK):

  ```sh
  agentic-hub-tools verify-release <instalador> --pubkey <clave pública> --version <x.y.z> --header <cabecera>
  ```

- Genera `SHA256SUMS.txt` en la carpeta que solo tiene los archivos de la versión:

  ```sh
  sha256sum <archivos> > SHA256SUMS.txt
  ```

## 2. Crear el borrador

```sh
gh release create <etiqueta> --repo vgt-nexus/nexus-desktop-releases --draft --target main \
  --title "<Producto> <versión>" --notes-file notas.md \
  <instalador> <instalador>.sig SHA256SUMS.txt
```

La etiqueta es `hub-v<versión>`, `nexus-pro-v<versión>` o `nexus-pro-mobile-v<versión>`.
En las notas incluye:

- el SHA-256 de cada archivo;
- en el APK, la huella del certificado de firma.

## 3. Comprobar el borrador

```sh
scripts/verificar-release.sh <etiqueta>
```

El script descarga los archivos del borrador y revisa lo siguiente:

- que solo haya archivos permitidos;
- que cada nombre lleve la versión;
- que cada instalador de escritorio tenga su `.sig`;
- que `SHA256SUMS.txt` cubra todos los archivos y que las sumas coincidan.

Si algo falla, **borra el borrador y empieza de nuevo**. No lo corrijas a mano.

## 4. Publicar

```sh
gh release edit <etiqueta> --repo vgt-nexus/nexus-desktop-releases --draft=false
```

Al publicarse, el flujo **Verificar versión publicada** repite la comprobación en GitHub.
Con las versiones inmutables activadas, desde ese momento ni los archivos ni la
etiqueta se pueden cambiar.

## 5. Actualizar el catálogo

En el catálogo firmado (no está en este repositorio):

- `installer_url`: el enlace fijo
  `https://github.com/vgt-nexus/nexus-desktop-releases/releases/download/<etiqueta>/<archivo>`.
- `sha256`: el del instalador.
- `version` y, la primera vez, `release_pubkey`.
- En el móvil, `android_url` con el enlace del APK.

Luego firma el catálogo y publícalo.

## Si hay que retirar una versión

No borres ni reemplaces archivos de una versión publicada:

1. Quítala del catálogo firmado.
2. Publica una versión nueva con una etiqueta nueva.
3. Si la versión tenía un problema de seguridad, márcala en sus notas.
