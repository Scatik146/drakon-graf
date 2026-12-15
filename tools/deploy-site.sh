#!/usr/bin/env bash
# Сборка сайта и публикация: _site → ветка gh-pages (GitHub Pages, основной сайт),
# _site-sc → ветка sajt (SourceCraft Sites: все наши ссылки — на SourceCraft; учитель 15.12 23:32).
# Зеркало переносит обе ветки на SourceCraft; там сайт берётся из sajt (.sourcecraft/sites.yaml).
# Если в копиях найдена «чужая» ссылка, tools/site.mjs завершается с ошибкой — ничего не публикуется.
set -euo pipefail
cd "$(dirname "$0")/.."
node tools/site.mjs
SHA=$(git rev-parse --short HEAD)
URL=$(git remote get-url origin)

# vylozhit: папка ветка → новый коммит поверх прежней ветки, без перезаписи (зеркало SourceCraft шлёт ветки без силы)
vylozhit() {
  local papka="$1" vetka="$2" tmp
  tmp=$(mktemp -d)
  if git ls-remote --exit-code --heads origin "$vetka" >/dev/null; then
    git clone -q --depth 1 --branch "$vetka" "$URL" "$tmp"
  else
    git init -q -b "$vetka" "$tmp"; git -C "$tmp" remote add origin "$URL"
  fi
  find "$tmp" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
  cp -r "$papka"/. "$tmp"/
  git -C "$tmp" add -A
  if git -C "$tmp" diff --cached --quiet; then echo "$vetka: сайт не изменился"; return; fi
  git -C "$tmp" -c user.name="${GIT_AUTHOR_NAME:-drakon-graf}" -c user.email="${GIT_AUTHOR_EMAIL:-noreply@github.com}" \
    commit -q -m "Сайт ДРАКОН-ГРАФ из main@$SHA ($vetka)"
  git -C "$tmp" push -q origin "$vetka"
  echo "$vetka: опубликовано"
}

vylozhit _site gh-pages
vylozhit _site-sc sajt
echo "GitHub: https://scatik146.github.io/drakon-graf/"
echo "SourceCraft (после зеркала): https://scatik146.sourcecraft.site/drakon-graf/"
