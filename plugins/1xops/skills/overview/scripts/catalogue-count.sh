#!/bin/sh
# catalogue-count.sh <catalogue folder>: count what a team can build from, by kind of part, read from the folder itself.
# Business purpose: the board page shows the size of the catalogue from the files, never from memory or an estimate.
# Read-only. Prints one line per kind (kind, parts, plugins that hold one), then the plugins and their sources.
# A link that does not resolve is named and left out of the counts. Exit 0 always; exit 2 when the folder is missing.
dir=${1:-plugins}
[ -d "$dir" ] || { echo "catalogue: no folder $dir" >&2; exit 2; }
plugins=0 broken="" sources="" seen="" own=0
sk=0 skp=0 ag=0 agp=0 cm=0 cmp=0 co=0 cop=0 hk=0 hkp=0
for p in "$dir"/*; do
  [ -d "$p" ] || { [ -L "$p" ] && broken="$broken $(basename "$p")"; continue; }
  [ -f "$p/.claude-plugin/plugin.json" ] || [ -d "$p/skills" ] || [ -d "$p/plugins" ] || continue
  real=$(cd "$p" && pwd -P)
  case "$seen" in *"|$real|"*) continue ;; esac   # two links to one plugin count once
  seen="$seen|$real|"
  plugins=$((plugins + 1))
  if [ -L "$p" ]; then
    src=$(readlink "$p" | sed -n 's|.*upstream/\([^/]*\).*|\1|p')
    case "$sources" in *"|$src|"*) ;; *) sources="$sources|$src|" ;; esac
  else own=$((own + 1)); fi
  n=$(find -L "$p" -name SKILL.md -not -path '*/node_modules/*' 2>/dev/null | wc -l | tr -d ' ')
  [ "$n" -gt 0 ] && { sk=$((sk + n)); skp=$((skp + 1)); }
  n=$(find -L "$p" -path '*/agents/*.md' -not -path '*/node_modules/*' 2>/dev/null | wc -l | tr -d ' ')
  [ "$n" -gt 0 ] && { ag=$((ag + n)); agp=$((agp + 1)); }
  n=$(find -L "$p" -path '*/commands/*.md' -not -path '*/node_modules/*' 2>/dev/null | wc -l | tr -d ' ')
  [ "$n" -gt 0 ] && { cm=$((cm + n)); cmp=$((cmp + 1)); }
  if [ -f "$p/.mcp.json" ]; then
    if command -v jq >/dev/null 2>&1; then n=$(jq -r '(.mcpServers // .) | keys | length' "$p/.mcp.json" 2>/dev/null || echo 0)
    else n=$(grep -c '"\(url\|command\)"' "$p/.mcp.json"); fi
    [ "${n:-0}" -gt 0 ] && { co=$((co + n)); cop=$((cop + 1)); }
  fi
  [ -f "$p/hooks/hooks.json" ] && { hk=$((hk + 1)); hkp=$((hkp + 1)); }
done
echo "kind parts plugins"
echo "skills $sk $skp"
echo "agents $ag $agp"
echo "commands $cm $cmp"
echo "connectors $co $cop"
echo "hooks $hk $hkp"
echo "plugins $plugins: $own built here, $((plugins - own)) linked from $(printf '%s' "$sources" | tr '|' '\n' | grep -c .) sources:$(printf '%s' "$sources" | tr '|' '\n' | grep . | sort | tr '\n' ',' | sed 's/,$//; s/,/, /g; s/^/ /')"
[ -n "$broken" ] && echo "not counted (link does not resolve):$broken"
exit 0
