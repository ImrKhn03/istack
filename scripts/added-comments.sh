#!/usr/bin/env bash
# List comment lines added by the current change, so narrating, history and dead-code comments can be removed.
#
# Usage: added-comments.sh [base-ref]
#   base-ref defaults to the merge base with origin's default branch.
#   Covers committed, staged, unstaged and untracked changes. Run from inside the repo.
#
# Output: path:line: text for each added comment line, then a count. Always exits 0.
set -uo pipefail

top=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "not a git repository" >&2; exit 0; }
cd "$top" || exit 0

base=${1:-}
if [ -z "$base" ]; then
  def=$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || true)
  for ref in $def origin/main origin/master main master; do
    if git rev-parse -q --verify "$ref" >/dev/null 2>&1; then
      base=$(git merge-base HEAD "$ref" 2>/dev/null || true)
      [ -n "$base" ] && break
    fi
  done
fi
[ -n "$base" ] || base=HEAD

{
  git diff -U0 --no-color "$base" -- . ':(exclude)*.md' ':(exclude)*.lock' ':(exclude)*-lock.json' 2>/dev/null
  git ls-files --others --exclude-standard -- . ':(exclude)*.md' 2>/dev/null | while IFS= read -r f; do
    [ -f "$f" ] && git diff -U0 --no-color --no-index /dev/null "$f" 2>/dev/null
  done
} | awk '
  function kind(path,   base, ext) {
    base = path; sub(/.*\//, "", base)
    if (base ~ /^(Dockerfile|Makefile|Procfile)$/ || base ~ /^\.env/) return "hash"
    ext = base; if (ext !~ /\./) return "none"; sub(/.*\./, "", ext); ext = tolower(ext)
    if (ext ~ /^(js|jsx|ts|tsx|mjs|cjs|java|kt|kts|go|swift|c|h|cc|cpp|hpp|m|mm|cs|rs|php|dart|scala|groovy|proto)$/) return "slash"
    if (ext ~ /^(vue|svelte|astro)$/) return "slashhtml"
    if (ext ~ /^(css|scss|sass|less)$/) return "css"
    if (ext ~ /^(py|rb|sh|bash|zsh|fish|yml|yaml|toml|ini|cfg|conf|tf|tfvars|r|pl|ps1|dockerfile|mk|gitignore|properties)$/) return "hash"
    if (ext ~ /^(html|htm|xml|svg|xhtml)$/) return "html"
    if (ext ~ /^(sql|lua|hs|elm)$/) return "dash"
    return "none"
  }
  /^\+\+\+ / { f = substr($0, 5); sub(/^b\//, "", f); k = kind(f); next }
  /^@@/ { split($3, a, ","); n = substr(a[1], 2) + 0; next }
  /^\+/ {
    t = substr($0, 2); s = t; sub(/^[ \t]+/, "", s); hit = 0
    u = t
    gsub(/"([^"\\]|\\.)*"/, "\"\"", u)
    gsub(/'\''([^'\''\\]|\\.)*'\''/, "\"\"", u)
    gsub(/`([^`\\]|\\.)*`/, "\"\"", u)
    if (k == "slash" || k == "slashhtml") {
      if (s ~ /^(\/\/|\/\*|\*\/|\* |\*$)/) hit = 1
      else if (u ~ /(^|[^:\\])\/\/|\/\*/) hit = 1
    }
    if ((k == "html" || k == "slashhtml") && u ~ /<!--/) hit = 1
    if (k == "css" && (s ~ /^(\* |\*\/)/ || u ~ /\/\*/)) hit = 1
    if (k == "hash" && s !~ /^#!/ && u ~ /(^|[ \t])#/) hit = 1
    if (k == "dash" && u ~ /(^|[ \t])--/) hit = 1
    if (hit) { printf "%s:%d: %s\n", f, n, s; c++ }
    n++
  }
  END { printf "\n%d added comment line(s)\n", c + 0 }
'
exit 0
