# Modelo de seguridad

Este documento explica por qué un repositorio público puede alojar instaladores sin
riesgo, y qué protege cada capa.

## La idea principal

Este repositorio **solo distribuye** archivos: no decide qué se instala.
La confianza no está en GitHub, sino en dos claves que nunca salen de los equipos de
AgenticISP:

| Clave | Quién la guarda | Qué firma | Dónde está la parte pública |
|---|---|---|---|
| Clave del **catálogo** (principal + respaldo) | Por decidir (decisión 5) | El catálogo: qué versión instalar, de qué URL y con qué SHA-256 | Fijada dentro del launcher (`BUILTIN_KEYS`) |
| Clave de **cada instalador de escritorio** (launcher y Nexus Pro) | Quien compila cada producto | El `.sig` de cada instalador | En el catálogo (`release_pubkey`) |
| Llave de **firma Android** del APK | La cuenta de EAS (Expo) | El propio APK | En el certificado del APK |

Aunque alguien consiguiera escribir aquí, no podría hacer que se instale algo
distinto: necesitaría además las claves privadas.

## Amenazas y cómo se cubren

| Amenaza | Qué la frena |
|---|---|
| Reemplazar un instalador de una versión publicada | El SHA-256 del catálogo firmado y el `.sig` no coinciden: el launcher lo rechaza. Además, con las **versiones inmutables** activadas, GitHub no deja cambiar los archivos ni mover la etiqueta. |
| Publicar una versión falsa con etiqueta nueva | El launcher solo instala lo que dice el catálogo firmado. Las etiquetas de versión solo las crean los administradores (regla de etiquetas). |
| Subir un archivo malicioso a `main` | `main` solo acepta cambios por PR revisado y con la comprobación `verificar` en verde, que solo deja pasar documentación, scripts y configuración. |
| Filtrar una clave o token en un commit | Escaneo de secretos con bloqueo al subir (push protection), `.gitignore` estricto y la comprobación `verificar`. |
| Un flujo de Actions que filtre permisos | Los flujos tienen permisos de solo lectura, las acciones están fijadas por SHA, no se usa `pull_request_target` y no se guardan credenciales en el checkout. |
| Descarga interceptada (HTTP, proxy) | El launcher solo descarga por HTTPS y verifica SHA-256 y firma. |
| Instalar una versión vieja con fallos conocidos | El catálogo firmado fija la versión vigente. Las versiones viejas pueden seguir aquí sin riesgo porque el launcher no las elige. |
| Un APK modificado | Android exige que una actualización tenga la misma firma que la app instalada. En la primera instalación, el usuario puede comparar el SHA-256 y la huella del certificado publicados en las notas de la versión. |

## Limitaciones conocidas

- **Sin certificado de código (decisión 3).** Windows muestra SmartScreen y
  «editor desconocido». La integridad la dan el catálogo firmado, el SHA-256 y el
  `.sig`, no Authenticode.
- **El APK no lo verifica el launcher**: el launcher solo muestra el QR y el enlace.
  Para el APK la verificación es la de Android más la comparación manual del SHA-256.
- **El nombre del repositorio dice «desktop»**, pero también aloja el APK.
  Renombrarlo lo puede hacer un administrador; GitHub redirige los enlaces viejos,
  pero conviene actualizar el catálogo a la URL nueva.
