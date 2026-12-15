#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

fail() {
  printf 'Error: %s\n' "$1" >&2
  exit 1
}

check_release_requirements() {
  local tool
  for tool in git gh make node npx docker curl zip unzip tar gzip xz sha256sum; do
    command -v "$tool" >/dev/null || fail "Falta el comando $tool. Se debe instalar antes de continuar"
  done

  [[ "$(git branch --show-current)" == main ]] || fail "Se debe ejecutar el release desde main"
  [[ -z "$(git status --porcelain --untracked-files=all)" ]] ||
    fail "Hay cambios pendientes en el árbol de trabajo. Se deben revisar con git status antes de continuar"
  gh auth status --hostname github.com >/dev/null 2>&1 ||
    fail "GitHub CLI no está autenticado. Se debe ejecutar gh auth login"
}

verify_release_history() {
  git fetch --tags origin
  git merge-base --is-ancestor refs/remotes/origin/main HEAD ||
    fail "La rama main está atrasada o diverge de origin/main. Se deben integrar los cambios remotos antes de continuar"

  [[ -z "$(git tag --points-at HEAD --list 'v*')" ]] || fail "El commit actual ya tiene un tag de versión"
  git describe --tags --abbrev=0 --match 'v[0-9]*' HEAD >/dev/null 2>&1 ||
    fail "No se encontró un tag de versión anterior en el historial de la rama"
}

build_firmware_and_sources() {
  make build COLLECT_DIR="$PWD/$staging_dir"
  [[ -s $staging_dir/$firmware ]] || fail "Falta el firmware o está vacío: $firmware"
  (cd "$staging_dir/source" && sha256sum --quiet -c SHA256SUMS) ||
    fail "No se pudo verificar la integridad de las fuentes con SHA256SUMS"
  [[ -z "$(git status --porcelain --untracked-files=all)" ]] ||
    fail "La compilación modificó el árbol de trabajo. Se deben revisar los cambios con git status"
}

generate_release_version() {
  make version
  [[ "$(git status --porcelain --untracked-files=all)" == ' M CHANGELOG.md' ]] ||
    fail "La generación de versión debe modificar únicamente CHANGELOG.md. Se deben revisar los cambios con git status"
}

extract_release_tag_and_notes() {
  node - "$staging_dir/release-notes.md" <<'NODE'
const fs = require('node:fs');
const lines = fs.readFileSync('CHANGELOG.md', 'utf8').split(/\r?\n/);
const heading = /^#{2,3}\s+(?:\[(\d+\.\d+\.\d+)\](?:\([^)]*\))?|(\d+\.\d+\.\d+))(?=\s|$)/;
const start = lines.findIndex((line) => heading.test(line));
if (start < 0) {
  console.error('Error: No se encontró una versión en la primera entrada de CHANGELOG.md');
  process.exit(1);
}
const version = heading.exec(lines[start]);
const body = lines.slice(start + 1);
const next = body.findIndex((line) => heading.test(line));
const notes = body.slice(0, next < 0 ? body.length : next).join('\n').trim();
if (!notes) {
  console.error('Error: La entrada de release no contiene notas');
  process.exit(1);
}
fs.writeFileSync(process.argv[2], `${notes}\n`);
console.log(`v${version[1] || version[2]}`);
NODE
}

verify_release_is_new() {
  if git show-ref --verify --quiet "refs/tags/$release_tag"; then
    fail "El tag $release_tag ya existe"
  fi
  [[ ! -e $release_dir && ! -L $release_dir ]] ||
    fail "Ya existe $release_dir. Se debe revisar el release pendiente sin generar otra versión"
}

prepare_release_attachments() {
  local attachments_dir="$staging_dir/adjuntos" filename
  bash tools/package.sh "$staging_dir/source" "$release_tag" "$attachments_dir"
  mv "$staging_dir/$firmware" "$staging_dir/release-notes.md" "$attachments_dir/"
  for filename in "${attachment_names[@]}"; do
    [[ -s $attachments_dir/$filename ]] || fail "Falta el adjunto o está vacío: $filename"
  done
  (cd "$attachments_dir" && sha256sum -c ../source/firmware.sha256) ||
    fail "No se pudo verificar el SHA-256 del firmware con firmware.sha256"
  [[ "$(git status --porcelain --untracked-files=all)" == ' M CHANGELOG.md' ]] ||
    fail "El estado del árbol de trabajo cambió durante la preparación. Se deben revisar los cambios con git status"
  mv -T "$attachments_dir" "$release_dir"
}

fail_with_recovery() {
  printf 'Error: %s\n' "$1" >&2
  printf 'Se conservaron las notas y los tres adjuntos en %s. No se debe volver a generar la versión.\n' "$release_dir" >&2
  if [[ -n ${2:-} ]]; then
    printf '%s\n' "$2" >&2
  fi
  printf 'Una vez publicado el tag, si el release todavía no existe, se debe ejecutar desde la raíz del repositorio:\n  gh' >&2
  printf ' %q' "${release_args[@]}" >&2
  printf '\nSi el release ya existe, se debe comprobar si es un borrador y revisar sus adjuntos:\n' >&2
  printf '  gh release view %s --json isDraft,assets\n' "$release_tag" >&2
  printf 'Se deben subir solo los adjuntos que falten:\n' >&2
  printf '  gh release upload %s <archivo>...\n' "$release_tag" >&2
  printf 'Si el release sigue en borrador (isDraft: true), se debe publicar solo después de verificar los tres adjuntos (UF2, ZIP y TAR.GZ):\n' >&2
  printf '  gh release edit %s --draft=false\n' "$release_tag" >&2
  exit 1
}

commit_and_push_version() {
  git add -- CHANGELOG.md
  git commit -m "chore(release): $release_tag" ||
    fail_with_recovery "No se pudo crear el commit de versión" \
      "Se debe revisar git status antes de completar el commit y crear el tag $release_tag."
  git tag "$release_tag" ||
    fail_with_recovery "No se pudo crear el tag $release_tag" \
      "Se debe revisar el commit local antes de continuar."
  git push --atomic origin main "refs/tags/$release_tag" ||
    fail_with_recovery "Falló el push atómico" \
      "Se debe revisar el remoto y reintentar: git push --atomic origin main refs/tags/$release_tag"
}

publish_github_release() {
  gh "${release_args[@]}" ||
    fail_with_recovery "Se publicaron el commit y el tag $release_tag, pero falló la creación del release"
  printf 'Release %s publicado con %s\n' "$release_tag" "${attachment_names[*]}"
}

check_release_requirements
verify_release_history

mkdir -p .build/releases
staging_dir=$(mktemp -d .build/releases/.preparar.XXXXXXXX)
trap 'rm -rf -- "$staging_dir"' EXIT
firmware=crkbd_r2g_vial.uf2
build_firmware_and_sources
generate_release_version

release_tag=$(extract_release_tag_and_notes)
release_dir=".build/releases/$release_tag"
verify_release_is_new
attachment_names=("$firmware" "corne-$release_tag-source.zip" "corne-$release_tag-source.tar.gz")
prepare_release_attachments

release_args=(release create "$release_tag")
for filename in "${attachment_names[@]}"; do
  release_args+=("$release_dir/$filename")
done
release_args+=(--verify-tag --title "$release_tag" --notes-file "$release_dir/release-notes.md")

commit_and_push_version
publish_github_release
