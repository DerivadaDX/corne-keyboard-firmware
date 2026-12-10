#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root_dir"

fail() {
  printf 'Error: %s\n' "$1" >&2
  exit 1
}

for command in git gh make node npx; do
  command -v "$command" >/dev/null || fail "Falta el comando $command. Instalarlo antes de continuar"
done

[[ "$(git branch --show-current)" == main ]] || fail "Se debe ejecutar el release desde main"
[[ -z "$(git status --porcelain --untracked-files=all)" ]] || fail "El árbol de trabajo no está limpio. Hacer commit o descartar los cambios pendientes"
gh auth status --hostname github.com >/dev/null 2>&1 || fail "GitHub CLI no está autenticado. Ejecutar gh auth login para hacerlo"

git fetch --tags origin
git merge-base --is-ancestor refs/remotes/origin/main HEAD ||
  fail "main está atrasada o diverge de origin/main. Integrar los cambios de origin/main antes de continuar"

[[ -z "$(git tag --points-at HEAD --list 'v*')" ]] || fail "HEAD ya tiene un tag de versión"
last_tag="$(git describe --tags --abbrev=0 --match 'v[0-9]*' HEAD 2>/dev/null)" ||
  fail "No se encontró un tag de versión anterior"
[[ "$(git rev-list --count "$last_tag..HEAD")" -gt 0 ]] || fail "No hay commits nuevos desde $last_tag"

artifact=".build/crkbd_r2g_vial.uf2"
make build
[[ -s "$artifact" ]] || fail "No se generó el firmware: $artifact"
[[ -z "$(git status --porcelain --untracked-files=all)" ]] || fail "La compilación modificó el árbol de trabajo. Revisar los cambios con git status"

make version
[[ "$(git status --porcelain --untracked-files=all)" == ' M CHANGELOG.md' ]] ||
  fail "La generación de versión debe modificar únicamente CHANGELOG.md. Revisar los cambios con git status"

notes_file="$(mktemp)"
trap 'rm -f -- "$notes_file"' EXIT

release_tag="$(
  node - "$notes_file" <<'NODE'
const fs = require('node:fs');
const lines = fs.readFileSync('CHANGELOG.md', 'utf8').split(/\r?\n/);
const heading = /^#{2,3}\s+(?:\[(\d+\.\d+\.\d+)\](?:\([^)]*\))?|(\d+\.\d+\.\d+))(?=\s|$)/;
const start = lines.findIndex((line) => heading.test(line));
if (start < 0) {
  console.error('No se encontró una versión en la primera entrada de CHANGELOG.md');
  process.exit(1);
}
const version = heading.exec(lines[start]);
const body = lines.slice(start + 1);
const next = body.findIndex((line) => heading.test(line));
const notes = body.slice(0, next < 0 ? body.length : next).join('\n').trim();
if (!notes) {
  console.error('La entrada de release no contiene notas');
  process.exit(1);
}
fs.writeFileSync(process.argv[2], `${notes}\n`);
console.log(`v${version[1] || version[2]}`);
NODE
)"

if git show-ref --verify --quiet "refs/tags/$release_tag"; then
  fail "El tag $release_tag ya existe"
fi

git add -- CHANGELOG.md
git commit -m "chore(release): $release_tag"
git tag "$release_tag"
if ! git push --atomic origin main "refs/tags/$release_tag"; then
  fail "Falló el push atómico. El commit y el tag $release_tag quedaron locales. No se debe volver a generar la versión."
fi

release_args=(release create "$release_tag" "$artifact" --verify-tag --title "$release_tag" --notes-file "$notes_file")
if ! gh "${release_args[@]}"; then
  trap - EXIT
  printf 'Se publicaron el commit y el tag %s, pero falló la creación del release.\n' "$release_tag" >&2
  printf 'Si el release todavía no existe, reintentar desde la raíz con:\n  gh' >&2
  printf ' %q' "${release_args[@]}" >&2
  printf '\n' >&2
  exit 1
fi

printf 'Release %s publicado con %s\n' "$release_tag" "$artifact"
