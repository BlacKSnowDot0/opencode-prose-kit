#!/usr/bin/env bash
# Install the prose kit for OpenCode: two skills, one plugin, and one sentence
# merged into the global instruction file.
#
#   ./install.sh              install (idempotent)
#   ./install.sh --check      report drift, change nothing, exit 1 if not clean
#   ./install.sh --uninstall  remove our files and our sentence, nothing else
#
# Safe to re-run. Prints every action it takes.

set -euo pipefail

SRC="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
AGENTS_MD="$CONFIG_DIR/AGENTS.md"
CLAUDE_MD="$HOME/.claude/CLAUDE.md"

# Distinctive fragment used to detect the sentence without matching the whole line.
MARKER="follow the conventions used in the existing code"
SENTENCE="When a repository's documentation and its existing code disagree, follow the conventions used in the existing code, and in your final reply point out each inconsistency you found between the documentation and the code."

# Paths relative to both $SRC and $CONFIG_DIR. An explicit list, never a recursive
# copy, so no __pycache__ ever ships.
FILES=(
  "skills/ste-writing/SKILL.md"
  "skills/ste-writing/LICENSE"
  "skills/ste-writing/scripts/ste-lint.py"
  "skills/anti-slop-writing/SKILL.md"
  "skills/anti-slop-writing/LICENSE"
  "plugins/ste-lint-guard.ts"
  "guidelines/instruction-authoring.md"
  "guidelines/ste-writing-local-deviations.md"
)

MODE="install"
case "${1:-}" in
  "") ;;
  --check) MODE="check" ;;
  --uninstall) MODE="uninstall" ;;
  -h|--help)
    sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    exit 0 ;;
  *) echo "unknown option: $1 (try --help)" >&2; exit 2 ;;
esac

say()  { printf '  %s\n' "$*"; }
ok()   { printf '  ok       %s\n' "$*"; }
skip() { printf '  skip     %s\n' "$*"; }
warn() { printf '  WARNING  %s\n' "$*" >&2; }
die()  { printf '  ERROR    %s\n' "$*" >&2; exit 1; }

# Write through a symlink instead of replacing it.
resolve() {
  local p="$1"
  if [ -L "$p" ]; then
    local r
    r="$(readlink -f "$p" 2>/dev/null || true)"
    [ -n "$r" ] && p="$r"
  fi
  printf '%s\n' "$p"
}

# Sets the global NL. Deliberately not a command substitution: $(...) strips
# trailing newlines, which would turn LF into nothing and CRLF into a bare CR.
NL=$'\n'
newline_style() {
  if [ -s "$1" ] && LC_ALL=C grep -q "$(printf '\r')" "$1" 2>/dev/null; then
    NL=$'\r\n'
  else
    NL=$'\n'
  fi
}

has_sentence() { [ -f "$1" ] && LC_ALL=C grep -qF "$MARKER" "$1"; }

# Which instruction files should carry the sentence.
#
# OpenCode reads ~/.claude/CLAUDE.md only when there is no global AGENTS.md.
# Creating an AGENTS.md next to an existing CLAUDE.md would silently disable it,
# so in that case the sentence goes into the CLAUDE.md and no AGENTS.md is made.
sentence_targets() {
  local -a t=()
  local claude_read=1
  if [ -n "${OPENCODE_DISABLE_CLAUDE_CODE_PROMPT:-}" ] || [ -n "${OPENCODE_DISABLE_CLAUDE_CODE:-}" ]; then
    claude_read=0
  fi
  [ -e "$AGENTS_MD" ] && t+=("$(resolve "$AGENTS_MD")")
  if [ "$claude_read" -eq 1 ] && [ -e "$CLAUDE_MD" ]; then
    t+=("$(resolve "$CLAUDE_MD")")
  fi
  if [ ${#t[@]} -eq 0 ]; then
    t+=("$AGENTS_MD")
  fi
  # Drop duplicates (the two files may be symlinked to one another).
  local -a uniq=() seen="" x
  for x in "${t[@]}"; do
    case " $seen " in
      *" $x "*) continue ;;
    esac
    seen="$seen $x"
    uniq+=("$x")
  done
  printf '%s\n' "${uniq[@]}"
}

append_sentence() {
  local f="$1"
  newline_style "$f"
  if [ -e "$f" ]; then
    [ -w "$f" ] || die "not writable: $f"
    if [ -s "$f" ] && [ "$(tail -c 1 "$f" | wc -l)" -eq 0 ]; then
      printf '%s' "$NL" >> "$f"
    fi
  else
    mkdir -p "$(dirname "$f")"
  fi
  printf '%s%s' "$SENTENCE" "$NL" >> "$f"
}

remove_sentence() {
  local f="$1" tmp
  [ -f "$f" ] || return 0
  has_sentence "$f" || return 0
  [ -w "$f" ] || die "not writable: $f"
  tmp="$(mktemp "${f}.XXXXXX")"
  LC_ALL=C grep -vF "$MARKER" "$f" > "$tmp" || true
  # cat into the original so a symlink stays a symlink and permissions survive.
  cat "$tmp" > "$f"
  rm -f "$tmp"
}

detect_major() {
  command -v opencode >/dev/null 2>&1 || return 0
  opencode --version 2>/dev/null | head -1 | sed -n 's/^[^0-9]*\([0-9][0-9]*\).*/\1/p'
}

echo "prose kit for OpenCode"
echo "  source:  $SRC"
echo "  target:  $CONFIG_DIR"
echo

if [ "$MODE" = "check" ]; then
  bad=0
  echo "files:"
  for rel in "${FILES[@]}"; do
    d="$CONFIG_DIR/$rel"
    if [ ! -f "$d" ]; then say "MISSING  $rel"; bad=1
    elif ! cmp -s "$SRC/$rel" "$d"; then say "DRIFT    $rel"; bad=1
    else ok "$rel"; fi
  done
  echo "instruction sentence:"
  while IFS= read -r f; do
    if has_sentence "$f"; then ok "present in $f"
    else say "MISSING  in $f"; bad=1; fi
  done < <(sentence_targets)
  echo
  [ "$bad" -eq 0 ] && { echo "clean"; exit 0; }
  echo "not clean; run ./install.sh to repair"; exit 1
fi

if [ "$MODE" = "uninstall" ]; then
  echo "files:"
  for rel in "${FILES[@]}"; do
    d="$CONFIG_DIR/$rel"
    if [ -f "$d" ]; then rm -f "$d"; ok "removed $rel"; else skip "$rel (absent)"; fi
  done
  find "$CONFIG_DIR/skills/ste-writing" "$CONFIG_DIR/skills/anti-slop-writing" \
       "$CONFIG_DIR/guidelines" -type d -empty -delete 2>/dev/null || true
  echo "instruction sentence:"
  while IFS= read -r f; do
    if has_sentence "$f"; then remove_sentence "$f"; ok "removed from $f"
    else skip "not present in $f"; fi
  done < <(sentence_targets)
  echo
  echo "done"
  exit 0
fi

# ---- install ----
echo "files:"
for rel in "${FILES[@]}"; do
  s="$SRC/$rel"; d="$CONFIG_DIR/$rel"
  [ -f "$s" ] || die "missing in repo: $rel"
  mkdir -p "$(dirname "$d")"
  if [ -f "$d" ] && cmp -s "$s" "$d"; then
    skip "$rel (already identical)"
  else
    if [ -e "$d" ]; then
      cp -p "$d" "$d.bak"
      say "backed up existing $rel to $rel.bak"
    fi
    install -m 0644 "$s" "$d"
    ok "$rel"
  fi
done

echo "instruction sentence:"
while IFS= read -r f; do
  if has_sentence "$f"; then
    skip "already present in $f"
  else
    append_sentence "$f"
    ok "appended to $f"
  fi
done < <(sentence_targets)

echo "environment:"
if command -v python3 >/dev/null 2>&1; then
  ok "python3 present (the linter needs it)"
else
  warn "python3 not found: the ste-writing verify step cannot run"
fi

major="$(detect_major || true)"
if [ -z "$major" ]; then
  warn "could not detect the OpenCode version; the plugin needs OpenCode 2"
elif [ "$major" -ge 2 ] 2>/dev/null; then
  ok "OpenCode $major detected; the plugin applies"
else
  warn "OpenCode $major detected; the plugin uses the v2 plugin API and will not load"
  warn "remove $CONFIG_DIR/plugins/ste-lint-guard.ts if the server errors on it"
fi

echo
echo "done. No restart needed; OpenCode reloads skills, plugins and instructions on save."
