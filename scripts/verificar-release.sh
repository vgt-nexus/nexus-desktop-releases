#!/usr/bin/env bash
# Revisa una versión (borrador o publicada) antes de que el launcher la use.
# Necesita gh con sesión iniciada (o GH_TOKEN) y sha256sum.
# Uso: scripts/verificar-release.sh <etiqueta> [dueño/repositorio]
set -euo pipefail

etiqueta="${1:-}"
repo="${2:-vgt-nexus/nexus-desktop-releases}"

if ! [[ "$etiqueta" =~ ^(hub|nexus-pro|nexus-pro-mobile)-v([0-9]+\.[0-9]+\.[0-9]+)$ ]]; then
  echo "Uso: scripts/verificar-release.sh <etiqueta>" >&2
  echo "La etiqueta debe ser hub-vX.Y.Z, nexus-pro-vX.Y.Z o nexus-pro-mobile-vX.Y.Z (recibido: '$etiqueta')." >&2
  exit 2
fi
producto="${BASH_REMATCH[1]}"
version="${BASH_REMATCH[2]}"
if ! [[ "$repo" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
  echo "Repositorio no válido: '$repo'" >&2
  exit 2
fi

if [ "$producto" = "nexus-pro-mobile" ]; then
  instalador='\.apk'
else
  instalador='\.(exe|msi|dmg|AppImage|deb|rpm)'
fi

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT

echo "Descargando $etiqueta de $repo..."
gh release download "$etiqueta" --repo "$repo" --dir "$dir"

errores=0
falla() {
  echo "ERROR: $*" >&2
  errores=$((errores + 1))
}

cd "$dir"
shopt -s nullglob dotglob
archivos=(*)
if [ "${#archivos[@]}" -eq 0 ]; then
  echo "ERROR: la versión no tiene archivos." >&2
  exit 1
fi

instaladores=0
for f in "${archivos[@]}"; do
  if [ "$f" = "SHA256SUMS.txt" ]; then
    continue
  fi
  if ! [[ "$f" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]]; then
    falla "nombre de archivo no permitido: '$f'"
    continue
  fi
  if [[ "$f" =~ ${instalador}$ ]]; then
    instaladores=$((instaladores + 1))
    if [[ "$f" != *"$version"* ]]; then
      falla "el nombre del instalador no lleva la versión $version: $f"
    fi
    if [ "$producto" != "nexus-pro-mobile" ] && [ ! -f "$f.sig" ]; then
      falla "falta la firma $f.sig"
    fi
  elif [[ "$f" =~ ${instalador}\.sig$ ]] && [ "$producto" != "nexus-pro-mobile" ]; then
    if [ ! -f "${f%.sig}" ]; then
      falla "firma sin instalador: $f"
    fi
  else
    falla "archivo no permitido en una versión de $producto: $f"
  fi
done
if [ "$instaladores" -eq 0 ]; then
  falla "la versión no tiene ningún instalador de $producto"
fi

if [ ! -f SHA256SUMS.txt ]; then
  falla "falta SHA256SUMS.txt"
else
  # Cada archivo (salvo SHA256SUMS.txt) aparece exactamente una vez, y nada más.
  listados=$(awk '{ n = $2; sub(/^\*/, "", n); print n }' SHA256SUMS.txt | sort)
  esperados=$(printf '%s\n' "${archivos[@]}" | grep -vx 'SHA256SUMS.txt' | sort)
  if [ "$listados" != "$esperados" ]; then
    falla "SHA256SUMS.txt no lista exactamente los archivos de la versión"
    diff <(echo "$esperados") <(echo "$listados") >&2 || true
  fi
  if ! sha256sum --check --strict --quiet SHA256SUMS.txt; then
    falla "alguna suma de SHA256SUMS.txt no coincide"
  fi
fi

if [ "$errores" -gt 0 ]; then
  echo "La versión $etiqueta tiene $errores problema(s). No la publiques; bórrala y vuelve a crearla." >&2
  exit 1
fi
echo "OK: $etiqueta tiene $instaladores instalador(es), sumas correctas y firmas presentes."
echo "Falta comprobar la firma criptográfica con agentic-hub-tools verify-release (ver docs/publicar-version.md)."
