# nexus-desktop-releases — instrucciones para Claude Code

Repositorio **público** de instaladores de Agentic Hub, Nexus Pro y Nexus Pro Mobile.
Lee `README.md` y `docs/modelo-de-seguridad.md` antes de cambiar algo.

## Reglas

- **Nunca** subas a la rama instaladores, firmas `.sig`, claves, `.env`, tokens,
  código de las apps ni datos de clientes. Los instaladores van solo como archivos
  de una versión (Releases). `scripts/verificar-arbol.sh` lo comprueba.
- **No publiques, edites ni borres versiones (Releases) ni etiquetas.** Eso lo hace
  un administrador siguiendo `docs/publicar-version.md`.
- **No generes ni manejes claves privadas.** `keygen` y `sign-release` se corren en
  el equipo de quien publica, nunca en una sesión con acceso a este repositorio.
- Los flujos de Actions:
  - permisos `contents: read`;
  - acciones fijadas por SHA completo;
  - `persist-credentials: false`;
  - nunca `pull_request_target`;
  - nunca interpolar `${{ }}` dentro de `run:`: se pasa por `env:`.
- Todo cambio entra por PR hacia `main`. Usa el semáforo de la plantilla de PR.

## Verificación antes de entregar

1. `bash scripts/verificar-arbol.sh` → «OK».
2. Si tocaste scripts: `shellcheck scripts/*.sh` (GitHub lo corre en cada PR).
