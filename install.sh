#!/usr/bin/env bash
# Install these agent skills + AGENTS.md for OpenCode and Crush.
#
# - Symlinks each skills/<name> into ~/.agents/skills/<name> (discovered by
#   both OpenCode and Crush) so `git pull` updates them in place.
# - Symlinks AGENTS.md to ~/.config/opencode/AGENTS.md if none exists; never
#   clobbers an existing file it didn't create.
#
# Idempotent: safe to re-run after every pull.
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
skills_dir="${HOME}/.agents/skills"
opencode_agents_md="${HOME}/.config/opencode/AGENTS.md"

warnings=0

link_into_place() {
  local src="$1" link="$2"

  mkdir -p "$(dirname "$link")"
  if [ -L "$link" ]; then
    ln -sfn "$src" "$link"
    echo "linked   $link -> $src"
  elif [ -e "$link" ]; then
    echo "WARNING: $link already exists and is not a symlink, left untouched." >&2
    echo "         Remove it (or merge it by hand) and re-run to manage it from this repo." >&2
    warnings=$((warnings + 1))
  else
    ln -s "$src" "$link"
    echo "linked   $link -> $src"
  fi
}

for skill_dir in "$repo_dir"/skills/*/; do
  link_into_place "${skill_dir%/}" "$skills_dir/$(basename "$skill_dir")"
done

link_into_place "$repo_dir/AGENTS.md" "$opencode_agents_md"

echo
if [ "$warnings" -gt 0 ]; then
  echo "Done with $warnings warning(s), see above."
  exit 1
fi
echo "Done. Check the skills list in OpenCode or Crush to confirm."
