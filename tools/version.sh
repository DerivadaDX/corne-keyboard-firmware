#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

fail() {
  printf 'Error: %s\n' "$1" >&2
  exit 1
}

determine_increment() {
  local subject increment=
  local pattern='^(feat|fix)\(([^()[:space:]]+)\)(!)?:[[:space:]]+[^[:space:]]'
  while IFS= read -r subject; do
    [[ $subject =~ $pattern ]] || continue
    case ${BASH_REMATCH[2]} in
      tooling|build|release) continue ;;
    esac

    if [[ ${BASH_REMATCH[3]} == '!' ]]; then
      increment=major
      break
    elif [[ ${BASH_REMATCH[1]} == feat ]]; then
      increment=minor
    elif [[ -z $increment ]]; then
      increment='patch'
    fi
  done
  printf '%s\n' "$increment"
}

[[ $# == 0 || ( $# == 1 && $1 == --check ) ]] || fail "Uso: tools/version.sh [--check]"
previous_tag=$(git describe --tags --abbrev=0 --match 'v[0-9]*' HEAD 2>/dev/null) ||
  fail "No se encontró un tag de versión anterior en el historial de la rama"
subjects=$(git log --format=%s "$previous_tag..HEAD")
increment=$(determine_increment <<< "$subjects")
[[ -n $increment ]] ||
  fail "No se encontraron cambios de firmware desde $previous_tag que justifiquen una nueva versión"

if [[ $# == 0 ]]; then
  npx commit-and-tag-version --release-as "$increment" --skip.commit=true --skip.tag=true
fi
