#!/usr/bin/env bash
# Install these agent skills + AGENTS.md for Claude Code.
#
# - Symlinks each skills/<name> into ~/.claude/skills/<name> so `git pull`
#   updates them in place (Claude Code follows symlinks).
# - Skips the skills in SKIP_SKILLS, which Claude Code gets from a plugin
#   instead: linking this repo's copy too would leave two skills competing
#   for the same triggers. A link to one left by an earlier run is removed.
#   OpenCode and Crush still get them via install.sh.
# - Symlinks AGENTS.md to ~/.claude/CLAUDE.md if none exists; never clobbers
#   an existing file it didn't create.
#
# Idempotent: safe to re-run after every pull.
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
skills_dir="${HOME}/.claude/skills"
claude_md="${HOME}/.claude/CLAUDE.md"

# Skills Claude Code gets from a plugin, so they aren't linked from here:
#   tdd             -> han-coding@han, which tracks upstream; our port doesn't
#   frontend-design -> frontend-design@claude-plugins-official, which our
#                      copy is vendored from verbatim
SKIP_SKILLS=("tdd" "frontend-design")

warnings=0

# Points the symlink $2 at $1, creating it or refreshing an existing link.
# Anything else already at $2 is left alone: the remaining arguments are
# printed to stderr as the warning, and the warning is counted.
link_into_place() {
  local src="$1" link="$2"
  shift 2

  if [ -L "$link" ]; then
    ln -sfn "$src" "$link"
  elif [ -e "$link" ]; then
    printf '%s\n' "$@" >&2
    warnings=$((warnings + 1))
    return
  else
    ln -s "$src" "$link"
  fi
  echo "linked   $link -> $src"
}

is_skipped() {
  local skipped
  # The + guard keeps bash 3.2 (macOS) from calling an empty array unbound.
  for skipped in ${SKIP_SKILLS+"${SKIP_SKILLS[@]}"}; do
    [ "$1" = "$skipped" ] && return 0
  done
  return 1
}

mkdir -p "$skills_dir"

for skill_dir in "$repo_dir"/skills/*/; do
  name="$(basename "$skill_dir")"
  link="$skills_dir/$name"

  if is_skipped "$name"; then
    if [ -L "$link" ]; then
      rm "$link"
      echo "unlinked $link (provided by a plugin)"
    fi
    echo "skipped  $name — provided by a Claude Code plugin"
  else
    link_into_place "${skill_dir%/}" "$link" \
      "WARNING: $link already exists and is not a symlink — left untouched." \
      "         Remove it and re-run to manage '$name' from this repo."
  fi
done

link_into_place "$repo_dir/AGENTS.md" "$claude_md" \
  "WARNING: $claude_md already exists — left untouched." \
  "         Merge $repo_dir/AGENTS.md into it manually (or delete it" \
  "         and re-run to symlink)."

echo
if [ "$warnings" -gt 0 ]; then
  echo "Done with $warnings warning(s) — see above."
  exit 1
fi
echo "Done. Run /skills in Claude Code to confirm the skills are discovered."
