# nexus-desktop-releases

Instaladores publicados de los productos de AgenticISP que distribuye **Agentic Hub**:

| Producto | Qué se publica | Etiqueta de versión |
|---|---|---|
| **Agentic Hub** (el launcher) | Instalador de escritorio + su firma `.sig` | `hub-v<versión>`, por ejemplo `hub-v1.0.0` |
| **Nexus Pro** (escritorio del NOC) | Instalador de escritorio + su firma `.sig` | `nexus-pro-v<versión>`, por ejemplo `nexus-pro-v0.1.0` |
| **Nexus Pro Mobile** (app Android) | APK firmado | `nexus-pro-mobile-v<versión>`, por ejemplo `nexus-pro-mobile-v3.0.1` |

Este repositorio es **público a propósito**: el launcher y los teléfonos descargan
de aquí sin contraseña. Por eso **solo contiene lo que se publica**: las versiones
(pestaña **Releases**) con sus instaladores, y en la rama `main` la documentación y
las comprobaciones automáticas. Aquí **no hay código de las apps, ni claves
privadas, ni datos de clientes**, y nunca debe haberlos.

## Cómo está protegida una descarga

Que el repositorio sea público no permite cambiar un instalador sin que se note.
Antes de instalar, el launcher comprueba cuatro cosas:

1. **El catálogo está firmado.** El launcher lee la URL exacta y el SHA-256 de
   cada instalador de un catálogo firmado con Ed25519, cuyas claves públicas
   están fijadas dentro del launcher. El catálogo no vive en este repositorio.
2. **El SHA-256 coincide** con el del catálogo.
3. **La firma `.sig` es válida** con la clave pública de ese producto
   (`release_pubkey` del catálogo) y corresponde a esa versión.
4. **Las descargas son solo HTTPS.** Una redirección fuera de HTTPS se rechaza.

Si alguien cambiara un archivo aquí, el launcher lo rechazaría. Las claves privadas
que firman no están nunca en GitHub. Detalle: [docs/modelo-de-seguridad.md](docs/modelo-de-seguridad.md).

## Archivos de cada versión

| Archivo | Para qué |
|---|---|
| El instalador (`.exe`, `.msi`, `.dmg`, `.AppImage`, `.deb`, `.rpm` o `.apk`) | Lo que se instala. Su nombre lleva el número de versión. |
| `<instalador>.sig` | Firma propia del instalador de escritorio (no se usa en el APK). |
| `SHA256SUMS.txt` | La suma SHA-256 de cada archivo de la versión. |

El enlace de cada archivo es fijo y no depende de cuál versión marque GitHub como
la última:

```
https://github.com/vgt-nexus/nexus-desktop-releases/releases/download/<etiqueta>/<archivo>
```

## Comprobar un archivo a mano

En Windows (PowerShell):

```powershell
Get-FileHash .\VGT-Nexus-NOC-Setup-0.1.0.exe -Algorithm SHA256
```

En macOS o Linux:

```sh
sha256sum -c SHA256SUMS.txt --ignore-missing
```

Para la firma `.sig` se usa la herramienta del launcher:

```sh
agentic-hub-tools verify-release <instalador> --pubkey <clave pública> --version <x.y.z> --header <cabecera>
```

## Para quien publica o mantiene

- Publicar una versión: [docs/publicar-version.md](docs/publicar-version.md).
- Ajustes de seguridad que debe activar un administrador: [docs/ajustes-de-seguridad.md](docs/ajustes-de-seguridad.md).
- Reportar un problema de seguridad: [SECURITY.md](SECURITY.md).
