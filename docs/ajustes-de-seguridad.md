# Ajustes de seguridad del repositorio

Estos ajustes **no se pueden guardar en archivos**: los activa un administrador del
repositorio en GitHub, una sola vez. Mientras no estén activos, el repositorio
funciona, pero sin estas barreras.

Para revisar en qué estado está cada uno, un administrador puede correr:

```sh
gh api repos/vgt-nexus/nexus-desktop-releases --jq '{visibility, has_wiki, has_projects, has_issues, security_and_analysis}'
gh api repos/vgt-nexus/nexus-desktop-releases/rulesets
```

## 1. Reglas de `main` y de las etiquetas (obligatorio)

Las dos reglas ya están escritas en `.github/rulesets/`. Para importarlas:
**Settings → Rules → Rulesets → New ruleset → Import a ruleset**, una vez por archivo.
También se pueden crear desde la consola:

```sh
gh api -X POST repos/vgt-nexus/nexus-desktop-releases/rulesets --input .github/rulesets/main.json
gh api -X POST repos/vgt-nexus/nexus-desktop-releases/rulesets --input .github/rulesets/etiquetas.json
```

- **`main.json`**:
  - todo cambio entra por PR, con una aprobación de alguien distinto de quien hizo el último cambio;
  - la comprobación `verificar` debe estar en verde;
  - no se permite forzar (`force push`) ni borrar la rama;
  - el historial queda lineal (solo *squash*).
- **`etiquetas.json`**: solo los administradores crean, mueven o borran etiquetas.
  Como cada versión necesita su etiqueta, **solo los administradores publican**.

## 2. Versiones inmutables (obligatorio)

**Settings → General → Releases → Enable release immutability.**

Una versión publicada ya no permite cambiar, agregar ni quitar archivos, ni mover
su etiqueta. Los borradores sí se pueden editar, y por eso se publica primero en
borrador.

## 3. Escaneo de secretos (obligatorio)

**Settings → Security → Advanced Security** (en algunas cuentas se llama *Code security*):

- **Secret scanning**: activado.
- **Push protection**: activado. GitHub bloquea un `git push` que contenga un token
  o una clave conocida.
- **Private vulnerability reporting**: activado (es lo que usa `SECURITY.md`).
- **Dependabot alerts**: activado.

## 4. Actions (obligatorio)

**Settings → Actions → General**:

- **Actions permissions**: *Allow vgt-nexus, and select non-vgt-nexus, actions and
  reusable workflows*, marcando solo *Allow actions created by GitHub*. Los flujos de
  este repositorio solo usan `actions/checkout`.
- Marcar *Require actions to be pinned to a full-length commit SHA*, si aparece.
- **Fork pull request workflows**: *Require approval for all external contributors*.
- **Workflow permissions**: *Read repository contents and packages permissions*.
- Desmarcar *Allow GitHub Actions to create and approve pull requests*.

## 5. Funciones que sobran (recomendado)

**Settings → General → Features**: desactivar **Wikis**, **Projects** y **Discussions**.
**Issues** también puede desactivarse: los problemas de seguridad entran por el
reporte privado y el resto se maneja en los repositorios de cada app. Son superficies
públicas que nadie revisa aquí.

**Settings → General → Pull Requests**: dejar solo *Allow squash merging* y marcar
*Automatically delete head branches*.

## 6. Acceso (obligatorio)

- **Settings → Collaborators and teams**: el permiso de escritura (*Write*) solo
  para quien mantiene la documentación, y el de administrador solo para quien
  publica. Nadie más.
- En la organización: **Settings → Authentication security → Require two-factor
  authentication**. Es el ajuste que más protege contra el robo de una cuenta.

## 7. Descripción del repositorio (recomendado)

Actualizar la descripción para incluir el móvil, por ejemplo: «Instaladores de
Agentic Hub, Nexus Pro y Nexus Pro Mobile (solo binarios firmados)».
