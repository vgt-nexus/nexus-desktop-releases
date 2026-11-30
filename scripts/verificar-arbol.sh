#!/usr/bin/env bash
# Revisa que la rama solo contenga archivos permitidos y nada con forma de secreto.
# Lo corre la comprobación "verificar" en cada PR y en cada cambio de main.
# Uso: scripts/verificar-arbol.sh   (desde la raíz del repositorio)
set -euo pipefail

errores=0
falla() {
  echo "ERROR: $*" >&2
  errores=$((errores + 1))
}

# 1. Solo documentación, scripts y configuración. Los instaladores van en Releases.
permitido='^(README\.md|SECURITY\.md|CLAUDE\.md|\.gitignore|\.gitattributes|docs/[A-Za-z0-9._-]+\.md|scripts/[A-Za-z0-9._-]+\.sh|\.github/(dependabot\.yml|pull_request_template\.md|workflows/[A-Za-z0-9._-]+\.yml|rulesets/[A-Za-z0-9._-]+\.json))$'
limite=$((200 * 1024))

while IFS= read -r -d '' archivo; do
  if ! [[ "$archivo" =~ $permitido ]]; then
    falla "archivo no permitido en la rama: $archivo (los instaladores van como archivos de una versión, nunca en la rama)"
    continue
  fi
  if [ -L "$archivo" ]; then
    falla "no se permiten enlaces simbólicos: $archivo"
    continue
  fi
  tamano=$(wc -c < "$archivo")
  if [ "$tamano" -gt "$limite" ]; then
    falla "archivo demasiado grande ($tamano bytes): $archivo"
  fi
  if grep -qP '\x00' "$archivo"; then
    falla "archivo binario: $archivo"
  fi
done < <(git ls-files -z)

# 2. Nada con forma de clave privada o token. Los patrones se escriben partidos para
#    que este mismo script no coincida consigo mismo.
patrones=(
  'BEGIN [A-Z ]*PRIV''ATE KEY'
  'gh[pousr]_[A-Za-z0-9]{36,}'
  'github_''pat_[A-Za-z0-9_]{20,}'
  'AK''IA[0-9A-Z]{16}'
  'AI''za[0-9A-Za-z_-]{35}'
  'sk-''ant-[A-Za-z0-9_-]{20,}'
  'xox[abposr]-[A-Za-z0-9-]{10,}'
  '"private_''key"'
)
for patron in "${patrones[@]}"; do
  if coincidencias=$(git grep -nIE "$patron" -- . 2>/dev/null); then
    # Solo archivo y línea: el log de Actions es público y no debe repetir el secreto.
    falla "posible secreto (patrón: $patron) en: $(echo "$coincidencias" | cut -d: -f1,2 | tr '\n' ' ')"
  fi
done

if [ "$errores" -gt 0 ]; then
  echo "La rama tiene $errores problema(s)." >&2
  exit 1
fi
echo "OK: solo archivos permitidos y sin secretos a la vista."
