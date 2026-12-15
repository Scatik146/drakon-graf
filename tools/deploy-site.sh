#!/usr/bin/env bash
# Сборка сайта и публикация в ветку gh-pages (GitHub Pages: Settings → Pages → Deploy from a branch → gh-pages / root).
set -euo pipefail
cd "$(dirname "$0")/.."
node tools/site.mjs
SHA=$(git rev-parse --short HEAD)
TMP=$(mktemp -d)
URL=$(git remote get-url origin)
# Новым коммитом поверх прежнего gh-pages, без перезаписи (зеркало SourceCraft отправляет ветки без силы)
if git ls-remote --exit-code --heads origin gh-pages >/dev/null; then
  git clone -q --depth 1 --branch gh-pages "$URL" "$TMP"
else
  git init -q -b gh-pages "$TMP"; git -C "$TMP" remote add origin "$URL"
fi
find "$TMP" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -r _site/. "$TMP"/
cd "$TMP"
git add -A
if git diff --cached --quiet; then echo "сайт не изменился"; exit 0; fi
git -c user.name="${GIT_AUTHOR_NAME:-drakon-graf}" -c user.email="${GIT_AUTHOR_EMAIL:-noreply@github.com}" commit -q -m "Сайт ДРАКОН-ГРАФ из main@$SHA"
git push -q origin gh-pages
echo "опубликовано: https://scatik146.github.io/drakon-graf/"
