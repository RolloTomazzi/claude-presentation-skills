#!/usr/bin/env bash
# Ставит agency-design и 21st-ui из этого репозитория, остальные скиллы качает из оригиналов.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
mkdir -p "$DEST"
for s in agency-design 21st-ui; do rm -rf "$DEST/$s"; cp -R "$HERE/skills/$s" "$DEST/$s"; echo "ok  $s"; done
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
grep -v '^#' "$HERE/skills.txt" | while IFS='|' read -r name repo path; do
  name="$(echo $name)"; repo="$(echo $repo)"; path="$(echo $path)"; [ -z "$name" ] && continue
  dir="$TMP/${repo//\//_}"
  [ -d "$dir" ] || git clone -q --depth 1 "https://github.com/$repo.git" "$dir"
  if [ -f "$dir/$path/SKILL.md" ]; then
    rm -rf "$DEST/$name"; mkdir -p "$DEST/$name"; cp -R "$dir/$path/." "$DEST/$name/"; rm -rf "$DEST/$name/.git"
    echo "ok  $name  <- github.com/$repo"
  else echo "!!  $name: не найден $path в $repo"; fi
done
echo "Готово: $DEST. Перезапусти Claude Code."
