#!/bin/sh
# Turn parts of the copied library on or off. One file, switch.json, holds the state. This script writes
# everything a session reads from it: the two lists in plugin.json, .mcp.json, the helper files and the two
# tables (SKILLS.md, CONNECTORS.md). Nothing in library/ is ever edited, moved or deployed.
#
# Usage: switch.sh status                  what is on; exit 1 if a generated file no longer matches switch.json
#        switch.sh render                  write the generated files again from switch.json
#        switch.sh init                    read library/ and add any part switch.json does not know yet (off, not reviewed)
#        switch.sh defaults                apply the default rule to every part nobody has turned on or off yet
#        switch.sh on|off <name | group | kind:name> [--by <role>] [--all] [--endpoint <https address>]
#        switch.sh set <kind:name> [access=<reads|recommends|acts-after-yes|changes>] [needs=<a,b>] [reason=<text>]
# Exit:  0 done · 1 generated files differ (status) · 2 bad input · 3 nothing matched
set -eu
root=$(cd -P "$(dirname "$0")/.." && pwd -P)
lib="$root/library"; state="$root/switch.json"
command -v jq >/dev/null || { echo "switch.sh needs jq (https://jqlang.org)" >&2; exit 2; }
clean() { LC_ALL=C tr -d '\001-\010\013-\037\177'; }
save() { # stdin: the new switch.json. It replaces the record only when it is whole; otherwise nothing changes and the run stops.
  cat > "$state.tmp"
  if jq -e '(.parts | type) == "array" and (.parts | length) > 0' "$state.tmp" >/dev/null 2>&1; then mv "$state.tmp" "$state"
  else rm -f "$state.tmp"; echo "switch.json was not changed: the new record could not be written" >&2; exit 2; fi
}
ORIGIN="Built from AWS's open-source Tools for AWS Ops Agent (Apache-2.0). Not an AWS product; not affiliated with or endorsed by AWS."

# ── init: one record per part, read from the library's own files ─────────────────────────────────────────────
front() { # $1: a SKILL.md; prints name, tier, summary, description, compatibility as tab-separated text
  awk '
    NR == 1 { if ($0 != "---") exit; next }
    $0 == "---" { exit }
    /^[A-Za-z_-]+:/ { top = $0; sub(/:.*/, "", top); val = $0; sub(/^[^:]+:[ ]*/, "", val); cur = top; v[cur] = val; next }
    top == "metadata" && /^[ ]+[A-Za-z_.-]+:/ { k = $0; sub(/^[ ]+/, "", k); val = k; sub(/:.*/, "", k); sub(/^[^:]+:[ ]*/, "", val); cur = "metadata." k; v[cur] = val; next }
    { line = $0; sub(/^[ ]+/, "", line); if (cur != "") v[cur] = v[cur] " " line }
    END { gsub(/\t/, " ", v["description"]); printf "%s\t%s\t%s\t%s\t%s\n", v["name"], v["metadata.tier"], v["metadata.summary"], v["description"], v["compatibility"] }
  ' "$1" | clean
}
connector() { # $1: a connector.yaml; prints tagged lines: M key value · E label address · A type · H header prefix · S skill
  # The vendor writes lists both ways ({ a: b } on one line, or one key per line), so read keys, not layouts.
  awk '
    function unq(s) { gsub(/^[ ]*["\047]?|["\047]?[ ]*$/, "", s); return s }
    function field(line, key,   r) { r = ""; if (match(line, "(^|[ {,-])" key ":[ ]*(\"[^\"]*\"|[^,}]*)")) { r = substr(line, RSTART, RLENGTH); sub("^.*" key ":[ ]*", "", r) } return unq(r) }
    function has(line, key) { return line ~ ("(^|[ {,-])" key ":") }
    function header_out() { if (h != "") printf "H\t%s\t%s\n", h, hp; h = ""; hp = "" }
    /^[ ]*#/ { next }
    /^[a-z_]+:/ { header_out(); top = $0; sub(/:.*/, "", top); lab = "" }
    /^(name|title|vendor|description):/ { val = $0; sub(/^[^:]+:[ ]*/, "", val); printf "M\t%s\t%s\n", top, unq(val); next }
    /^categories:[ ]*\[/ { val = $0; sub(/^[^\[]*\[/, "", val); sub(/\].*/, "", val); n = split(val, a, ","); for (i = 1; i <= n; i++) c = c (c == "" ? "" : ", ") unq(a[i]); next }
    top == "categories" && /^[ ]+- / { val = $0; sub(/^[ ]+- /, "", val); c = c (c == "" ? "" : ", ") unq(val); next }
    /^skills:[ ]*\[/ { val = $0; sub(/^skills:[ ]*\[/, "", val); sub(/\].*/, "", val); n = split(val, a, ","); for (i = 1; i <= n; i++) if (unq(a[i]) != "") printf "S\t%s\n", unq(a[i]); next }
    top == "skills" && /^[ ]+- / { val = $0; sub(/^[ ]+- /, "", val); printf "S\t%s\n", unq(val); next }
    top != "mcp" { next }
    /^[ ]+- type:/ { header_out(); printf "A\t%s\n", $3; next }
    has($0, "label") && !has($0, "header") { lab = field($0, "label") }
    has($0, "endpoint") { printf "E\t%s\t%s\n", lab, field($0, "endpoint"); lab = "" }
    has($0, "header") { header_out(); h = field($0, "header") }
    h != "" && has($0, "prefix") { hp = ""; if (match($0, /prefix:[ ]*"[^"]*"/)) { hp = substr($0, RSTART, RLENGTH); sub(/^prefix:[ ]*"/, "", hp); sub(/"$/, "", hp) } else hp = field($0, "prefix") }
    END { header_out(); printf "M\tcategories\t%s\n", c }
  ' "$1" | clean
}
para() { # $1: a README; $2: optional heading to start after. Prints the first plain paragraph: not a note, badge, list or table.
  [ -f "$1" ] || return 0
  awk -v after="${2:-}" '
    function flush() { if (s != "" && s !~ /^(>|\*\*⚠|!\[|\[!|<|\||[-*] |#|```)/) { print s; done = 1 } s = "" }
    done { exit }
    after != "" && !on { if ($0 ~ after) on = 1; next }
    after != "" && /^## / { flush(); exit }
    !NF { flush(); next }
    /^#/ { flush(); next }
    { s = s (s == "" ? "" : " ") $0 }
    END { if (!done) flush() }
  ' "$1" | head -n 1 | clean
}
cmd_init() {
  [ -d "$lib/skills" ] || { echo "no library at $lib" >&2; exit 2; }
  t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
  : > "$t/connectors.jsonl"; : > "$t/skills.tsv"; : > "$t/helpers.jsonl"; : > "$t/servers.jsonl"
  for f in "$lib"/connectors/*/connector.yaml; do
    connector "$f" | jq -R -s -c '
      [split("\n")[] | select(length > 0) | split("\t")] as $l
      | ($l | map(select(.[0] == "M")) | map({(.[1]): .[2]}) | add) as $m
      | {kind: "connector", name: $m.name, group: $m.title, vendor: $m.vendor, what: $m.description,
         category: ($m.categories // ""), path: ("library/connectors/" + $m.name),
         endpoints: ($l | map(select(.[0] == "E") | {label: .[1], address: .[2]})),
         auth: ($l | map(select(.[0] == "A") | .[1])),
         headers: ($l | map(select(.[0] == "H") | {header: .[1], prefix: (.[2] // "")})),
         skills: ($l | map(select(.[0] == "S") | .[1]))}' >> "$t/connectors.jsonl"
  done
  for f in "$lib"/skills/*/SKILL.md; do
    d=$(basename "$(dirname "$f")")
    k=0; grep -q -E 'use_kubectl|kubectl ' "$f" && k=1
    printf '%s\t%s\t%s\n' "$d" "$k" "$(front "$f")" >> "$t/skills.tsv"
  done
  ls "$lib/skills" > "$t/skillnames"
  for d in "$lib"/custom-agents/*/; do
    n=$(basename "$d")
    what=$(para "$d/README.md" '^## Purpose'); [ -n "$what" ] || what=$(para "$d/README.md")
    used=$(while IFS= read -r s; do
      if grep -q -E -- "(^|[^A-Za-z0-9_-])$s([^A-Za-z0-9_-]|\$)" "$d/SYSTEM_PROMPT.md" 2>/dev/null || grep -q -- "skills/$s/" "$d/README.md" 2>/dev/null; then printf '%s\n' "$s"; fi
    done < "$t/skillnames" | jq -R . | jq -s -c .)
    jq -n -c --arg n "$n" --arg w "$what" --argjson s "$used" \
      '{kind: "helper", name: $n, group: "AWS", what: $w, skills: $s, path: ("library/custom-agents/" + $n)}' >> "$t/helpers.jsonl"
  done
  for kind in server template; do
    [ "$kind" = server ] && sub=mcp || sub=cloudformation
    for d in "$lib/$sub"/*/; do
      n=$(basename "$d")
      what=$(para "$d/README.md")
      files=$(cd "$d" && find . -maxdepth 2 -type f \( -name 'deploy*.sh' -o -name 'template*.y*ml' -o -name 'cdk.json' -o -name 'samconfig*' -o -name '*.yaml' -o -name '*.yml' \) | sed 's|^\./||' | sort | head -n 6 | jq -R . | jq -s -c .)
      jq -n -c --arg k "$kind" --arg n "$n" --arg w "$what" --arg p "library/$sub/$n" --argjson f "$files" \
        '{kind: $k, name: $n, group: "AWS", what: $w, path: $p, files: $f, access: "deploys"}' >> "$t/servers.jsonl"
    done
  done
  [ -f "$state" ] && cp "$state" "$t/old.json" || echo '{"parts": []}' > "$t/old.json"
  commit=$(sed -n 's/^| Pinned commit | `\([0-9a-f]*\)`.*/\1/p' "$root/UPSTREAM.md" 2>/dev/null | head -n 1)
  repo=$(sed -n 's/^| Repository | \(.*\) |$/\1/p' "$root/UPSTREAM.md" 2>/dev/null | head -n 1)
  jq -n --rawfile tsv "$t/skills.tsv" --slurpfile con "$t/connectors.jsonl" --slurpfile hel "$t/helpers.jsonl" \
     --slurpfile srv "$t/servers.jsonl" --slurpfile old "$t/old.json" --arg commit "$commit" --arg repo "$repo" --arg q "'" '
    def tidy: gsub("^[>|][-+]?\\s*"; "") | gsub("^\\s+|\\s+$"; "") | gsub("^\"|\"$"; "") | gsub("^" + $q + "|" + $q + "$"; "") | gsub("\\\\\""; "\"") | gsub("\\s+"; " ");
    def short: tidy | (if test("\\. ") and (split(". ")[0] | test("(e\\.g|i\\.e|etc|vs)$") | not) then (split(". ")[0] + ".") else . end) | (if length > 170 then (.[0:167] + "…") else . end);
    ($con | map({key: .name, value: .}) | from_entries) as $cbyname
    | ([ $con[] | . as $c | .skills[] | {key: ., value: $c.name} ] | from_entries) as $owner
    | [ $tsv | split("\n")[] | select(length > 0) | split("\t")
        | {dir: .[0], kubectl: (.[1] == "1"), tier: (.[3] // "" | tidy), summary: (.[4] // "" | tidy), description: (.[5] // "" | tidy), compatibility: (.[6] // "" | tidy)}
        | . as $s
        | ($owner[$s.dir] // ([ $con[] | select(.name as $n | $s.dir | startswith(($n | split("-")[0]) + "-")) | .name ][0])) as $c
        | {kind: "skill", name: $s.dir, path: ("library/skills/" + $s.dir),
           group: (if $s.tier == "partner-managed" then ($cbyname[$c // ""].group // "Partner") elif $s.tier == "aws-support-managed" then "AWS Support" else "AWS" end),
           what: ((if $s.summary != "" then $s.summary else $s.description end) | short),
           compatibility: $s.compatibility,
           needs: (if $s.tier == "partner-managed" then ["connector:" + ($c // "unknown")] else (["aws"] + (if $s.kubectl then ["kubectl"] else [] end)) end)}
      ] as $skills
    | ($old[0].parts | map({key: (.kind + ":" + .name), value: .}) | from_entries) as $was
    | ($skills + [ $hel[] | .what |= tidy ]
       + [ $con[] | . + {needs: ["connector:" + .name], access: "partner-sign-in", what: (.what | short)} ]
       + [ $srv[] | .what |= short ])
    | map(. as $p | ($was[$p.kind + ":" + $p.name] // {}) as $o
        | $p + {access: ($o.access // $p.access // "not-reviewed"), on: ($o.on // false),
                needs_extra: ($o.needs_extra // []), reason: ($o.reason // ""),
                approved_by: ($o.approved_by // ""), approved_on: ($o.approved_on // "")}
        + (if $o.endpoint then {endpoint: $o.endpoint} else {} end))
    | {library: {repository: $repo, commit: $commit}, parts: (sort_by(.kind, .group, .name))}
  ' > "$t/new.json"
  save < "$t/new.json"
  jq -r '"switch.json: " + (.parts | group_by(.kind) | map("\(length) \(.[0].kind)s") | join(" · "))
         + " · not reviewed: " + ([.parts[] | select(.access == "not-reviewed")] | length | tostring)' "$state"
}

# ── the rules, in one place ──────────────────────────────────────────────────────────────────────────────────
RULES='
def brief: gsub("\\s+"; " ") | (if test("\\. ") and (split(". ")[0] | test("(e\\.g|i\\.e|etc|vs)$") | not) then (split(". ")[0] + ".") else . end) | (if length > 170 then (.[0:167] + "…") else . end);
def needs: ((.needs // []) + (.needs_extra // [])) | unique;
def helperneeds($all): . as $h | ([ $all[] | select(.kind == "skill" and (.name as $n | ($h.skills // []) | index($n))) | needs[] ] + ($h.needs_extra // []) | unique);
def allneeds($all): if .kind == "helper" then helperneeds($all) else needs end;
def safe: (.access == "reads" or .access == "recommends");
def ready($all): (allneeds($all) - ["aws", "kubectl"]) == [];
def default_on($all): (.kind == "skill" or .kind == "helper") and (.group == "AWS" or .group == "AWS Support") and safe and ready($all) and ((.reason // "") == "");
def why_off($all):
  if (.reason // "") != "" then .reason
  elif .access == "not-reviewed" then "not reviewed yet"
  elif .kind == "template" then "reference only: the owner deploys it"
  elif .kind == "server" then "the owner deploys it, then gives its address"
  elif .kind == "connector" then "turn on after the vendor'"'"'s terms are accepted"
  elif (allneeds($all) | map(select(startswith("hosted"))) | length) > 0 then "works only inside AWS'"'"'s own service"
  elif (allneeds($all) | map(select(startswith("server:"))) | length) > 0 then "needs a server the owner deploys first"
  elif .access == "changes" then "changes things without asking: needs a recorded yes"
  elif .access == "acts-after-yes" then "can change things after a yes: needs a recorded yes"
  elif (allneeds($all) | map(select(startswith("connector:"))) | length) > 0 then "partner skill: turn on with its connector"
  else "off" end;
'

cmd_defaults() {
  jq "$RULES"' .parts as $all | .parts |= map(if (.approved_on // "") == "" then .on = default_on($all) else . end)' "$state" | save
}

cmd_set() {
  [ $# -ge 2 ] || { echo "usage: switch.sh set <kind:name> access=… needs=… reason=…" >&2; exit 2; }
  sel=$1; shift
  for kv in "$@"; do
    k=${kv%%=*}; v=$(printf '%s' "${kv#*=}" | tr '\n\r\t' '   ' | clean)
    case $k in
      access) case $v in reads|recommends|acts-after-yes|changes) ;; *) echo "access must be reads, recommends, acts-after-yes or changes" >&2; exit 2 ;; esac
        f='.access = $v' ;;
      needs) f='.needs_extra = ($v | split(",") | map(select(length > 0)))' ;;
      reason) f='.reason = $v' ;;
      *) echo "unknown field '$k'" >&2; exit 2 ;;
    esac
    n=$(jq --arg s "$sel" '[.parts[] | select(.kind + ":" + .name == $s)] | length' "$state")
    [ "$n" = 1 ] || { echo "no part '$sel' (write kind:name, for example skill:aws-health-events)" >&2; exit 3; }
    jq --arg s "$sel" --arg v "$v" "(.parts[] | select(.kind + \":\" + .name == \$s)) |= ($f)" "$state" | save
  done
}

cmd_switch() { # $1: on|off, $2: selector, then options
  want=$1; sel=$2; shift 2
  by=""; all=0; endpoint=""
  while [ $# -gt 0 ]; do
    case $1 in
      --by) [ $# -ge 2 ] || { echo "--by needs a role" >&2; exit 2; }; by=$(printf '%s' "$2" | clean | tr -d '|`'); shift 2 ;;
      --all) all=1; shift ;;
      --endpoint) [ $# -ge 2 ] || { echo "--endpoint needs an address" >&2; exit 2; }; endpoint=$2; shift 2 ;;
      *) echo "unknown option '$1'" >&2; exit 2 ;;
    esac
  done
  case $endpoint in ""|https://[A-Za-z0-9]*) ;; *) echo "--endpoint must start with https:// and a host name" >&2; exit 2 ;; esac
  case $endpoint in *@*) echo "--endpoint must not carry a sign-in (user@host): a key is held in a variable, never in the address" >&2; exit 2 ;; esac
  case $(printf '%s' "$endpoint" | tr 'A-Z' 'a-z') in *[?\&]*key=*|*[?\&]*token=*|*[?\&]*secret=*|*[?\&]*password=*|*[?\&]*auth=*|*[?\&]*sig=*)
    echo "--endpoint must not carry a key or token: a key is held in a variable, never in the address" >&2; exit 2 ;; esac
  case $endpoint in *[!A-Za-z0-9._~:/?#@!\&=+%-]*) echo "--endpoint holds a character an address cannot" >&2; exit 2 ;; esac
  out=$(jq --arg want "$want" --arg sel "$sel" --arg by "$by" --arg ep "$endpoint" --argjson all "$all" --arg today "$(date +%Y-%m-%d)" "$RULES"'
    .parts as $parts
    | ($sel | ascii_downcase) as $s
    | [ $parts[] | select((.kind + ":" + .name) == $sel or .name == $sel) ] as $exact
    | (if ($exact | length) > 0 then $exact else [ $parts[] | select((.group | ascii_downcase) == $s) ] end) as $hit
    | (($exact | length) == 0) as $bygroup
    | if ($hit | length) == 0 then {error: 3, log: ["nothing called \($sel): give a name, a group or kind:name (see SKILLS.md)"]}
      else
        # a helper brings the skills it reads
        ([ $hit[] | select(.kind == "helper") | (.skills // [])[] ] | unique) as $dep
        | reduce $parts[] as $p ({parts: [], log: [], turned: [], need_by: false};
            ($p.kind + ":" + $p.name) as $id
            | (($hit | map(.kind + ":" + .name) | index($id)) != null) as $picked
            | ($want == "on" and $p.kind == "skill" and (($dep | index($p.name)) != null)) as $pulled
            | if ($picked or $pulled) | not then .parts += [$p]
              elif $want == "off" then
                .parts += [$p + {on: false, approved_by: (if $by != "" then $by else ($p.approved_by // "") end), approved_on: $today}]
                | .log += ["off  \($id)"]
                | (if $p.kind == "skill" then ([ $parts[] | select(.kind == "helper" and .on and ((.skills // []) | index($p.name)) != null) | .name ]) else [] end) as $users
                | (if ($users | length) > 0 then .log += ["     note: still on and reading it: " + ($users | join(", "))] else . end)
              elif $p.kind == "template" then .parts += [$p] | .log += ["skip \($id): a template is reference only; the owner deploys it from \($p.path)"]
              elif $p.access == "not-reviewed" then .parts += [$p] | .log += ["skip \($id): not reviewed yet (switch.sh set \($id) access=…)"]
              elif $bygroup and ($all == 0) and ($p.kind == "skill" or $p.kind == "helper") and ($p | safe | not) and ($pulled | not) then
                .parts += [$p] | .log += ["skip \($id): \($p.access); name it, or add --all"]
              elif ($p.kind == "server" or $p.kind == "connector") then
                ([ ($p.endpoints // [])[] | select(.address | test("[{]") | not) ]) as $fixed
                | (if $ep != "" and (($hit | length) == 1 or $p.kind == "connector") then $ep
                   elif ($p.endpoint // "") != "" then $p.endpoint
                   elif ($fixed | length) == 1 and (($p.endpoints | length) == 1) then $fixed[0].address
                   else "" end) as $addr
                | if $addr == "" then .parts += [$p]
                    | .log += ["skip \($id): give its address with --endpoint https://… "
                        + (if $p.kind == "server" then "after the owner has deployed it (\($p.path))"
                           else "(the vendor lists " + (($p.endpoints // []) | length | tostring) + " in \($p.path)/connector.yaml)" end)]
                  elif $by == "" then .parts += [$p] | .need_by = true | .log += ["skip \($id): say who approved it with --by <role>"]
                  else .parts += [$p + {on: true, endpoint: $addr, approved_by: $by, approved_on: $today}] | .log += ["on   \($id)  \($addr)"] end
              elif ($p | safe | not) and $by == "" then .parts += [$p] | .need_by = true | .log += ["skip \($id): \($p.access); say who approved it with --by <role>"]
              else .parts += [$p + {on: true, approved_by: (if $by != "" then $by else ($p.approved_by // "") end), approved_on: $today}] | .turned += [$id]
                | .log += ["on   \($id)" + (if $pulled and ($picked | not) then "  (read by a helper turned on)" else "" end)]
              end)
        # what a part just turned on still lacks, judged on the state after this change
        | .parts as $after
        | ([ $after[] | select((.kind == "connector" or .kind == "server") and .on) | .kind + ":" + .name ]) as $live
        | .log += [ (.turned // [])[] as $id | $after[] | select(.kind + ":" + .name == $id)
                    | ((allneeds($after)) - ["aws", "kubectl"] - $live) as $missing | select(($missing | length) > 0)
                    | "note \($id) also needs " + ($missing | join(", ")) + (if ($missing | any(startswith("hosted"))) then " (AWS\u0027s own service: not available here)" else ": it cannot work until that is on" end) ]
      end' "$state")
  printf '%s' "$out" | jq -r '.log[]'
  err=$(printf '%s' "$out" | jq -r '.error // 0')
  [ "$err" = 0 ] || exit "$err"
  printf '%s' "$out" | jq --slurpfile st "$state" '{library: $st[0].library, parts: .parts}' | save
  cmd_render "$root" >/dev/null
  cmd_status brief
}

# ── render: every generated file, from switch.json only ──────────────────────────────────────────────────────
NOTE='> Note from 1ops, not part of AWS'"'"'s text. This runs outside AWS'"'"'s own service. Where the text below names
> `use_aws`, use the AWS command line with the read-only profile named in `AWS_OPERATIONS_PROFILE` (for cost
> questions, `AWS_BILLING_PROFILE`); `use_kubectl` is `kubectl` with read verbs only. A skill named below loads as
> `1ops:<its name>`. An artifact is the report you return in your reply. Never run a command that creates, changes
> or deletes anything: write it out for a person to run. A step that needs AWS'"'"'s own service (a schedule, a
> memory, an approval card) is not available here: say so and carry on.'

cmd_render() { # $1: where to write (the plugin folder, or a scratch copy for status)
  o=$1
  mkdir -p "$o/.claude-plugin" "$o/agents"
  [ -f "$o/.claude-plugin/plugin.json" ] || cp "$root/.claude-plugin/plugin.json" "$o/.claude-plugin/plugin.json"
  jq --slurpfile st "$state" '
    .skills = [ $st[0].parts[] | select(.kind == "skill" and .on) | "./" + .path ]
    | .agents = [ $st[0].parts[] | select(.kind == "helper" and .on) | "./agents/" + .name + ".md" ]
    | if (.skills | length) == 0 then del(.skills) else . end' "$o/.claude-plugin/plugin.json" > "$o/.claude-plugin/plugin.json.tmp"
  mv "$o/.claude-plugin/plugin.json.tmp" "$o/.claude-plugin/plugin.json"

  jq '{mcpServers: ([ .parts[] | select((.kind == "connector" or .kind == "server") and .on and ((.endpoint // "") != ""))
        | . as $p | (.name | ascii_upcase | gsub("[^A-Z0-9]"; "_")) as $v
        | {key: .name, value: ({type: "http", url: .endpoint}
            + (if .kind == "connector" and ((.auth // []) | all(. == "api_key")) and ((.headers // []) | length) > 0
               then {headers: ([ .headers[] | {key: .header, value: (.prefix + "${ONEOPS_" + $v + "_" + (.header | ascii_upcase | gsub("[^A-Z0-9]"; "_")) + "}")} ] | from_entries)}
               else {} end))} ] | from_entries)}' "$state" > "$o/.mcp.json.tmp"
  mv "$o/.mcp.json.tmp" "$o/.mcp.json"

  rm -f "$o"/agents/*.md
  jq -r '.parts[] | select(.kind == "helper") | [.name, .path, (.what | @json)] | join("\t")' "$state" | while IFS="$(printf '\t')" read -r n p d; do
    { printf -- '---\nname: %s\ndescription: %s\ntools: Read, Grep, Glob, Bash, Skill\ndisallowedTools: Write, Edit, NotebookEdit\n---\n\n%s\n\n' "$n" "$d" "$NOTE"
      cat "$root/$p/SYSTEM_PROMPT.md"; } > "$o/agents/$n.md"
  done

  jq -r --arg origin "$ORIGIN" "$RULES"'
    def cell: tostring | gsub("\\|"; "/") | gsub("[\\r\\n]+"; " ");
    # vendor words as plain text: a shortened description can end inside a link or a bold span
    def plain: gsub("\\[\\s*(?<t>[^\\]]*?)\\s*\\]\\([^)]*(\\)|$)"; .t) | gsub("\\*\\*"; "");
    def needword: if . == "aws" then "AWS read-only role" elif . == "kubectl" then "kubectl, read verbs"
      elif startswith("connector:") then "connector `" + (.[10:]) + "`" elif startswith("server:") then "server `" + (.[7:]) + "`"
      elif startswith("hosted") then "AWS'"'"'s own service" else . end;
    def accessword: if . == "reads" then "reads" elif . == "recommends" then "reads; a person runs any change"
      elif . == "acts-after-yes" then "can change things after a yes" elif . == "changes" then "changes things"
      elif . == "not-reviewed" then "not reviewed" else . end;
    def sw($all): if .on then "**on**" else "off: " + why_off($all) end;
    def who: if (.approved_by // "") != "" then .approved_by + ", " + .approved_on
      elif (.approved_on // "") != "" then "no role recorded, " + .approved_on
      elif .on then "default rule" else "—" end;
    def row($all): "| `\(.name)` | \(.what | plain | cell) | \(allneeds($all) | map(needword) | join(" · ")) | \(.access | accessword) | \(sw($all) | cell) | \(who | cell) |";
    def head: "| Part | What it is for (the vendor'"'"'s words) | Needs | Access | Switch | Approved by |\n|---|---|---|---|---|---|";
    def count(f): [ .[] | select(f) ] | length;
    .parts as $all
    | ([ $all[] | select(.kind == "skill") ]) as $sk | ([ $all[] | select(.kind == "helper") ]) as $he
    | ($sk | map(.group) | unique | map(select(. != "AWS" and . != "AWS Support"))) as $partners
    | [ "# Skills and helpers",
        "",
        "What a new session lists when 1ops is loaded, and why. One row per skill and per helper, with what it needs,",
        "what it can do, whether it is on, and who said so.",
        "",
        "\($origin)",
        "",
        "> [!IMPORTANT]",
        "> **One switch, two layers.**",
        "> **What is on** is decided here: a part that is off is not loaded, and its files are left untouched in `library/`.",
        "> **What a part can reach** is decided by the identity it uses: the tenant'"'"'s read-only sign-ins, checked by",
        "> `1xops doctor` before the first cloud call ([CONNECTORS.md](CONNECTORS.md)).",
        "> The identity is the boundary. The switch only decides what is offered.",
        "",
        "---",
        "",
        "## Contents",
        "",
        "1. [Summary](#summary)",
        "2. [Change the switch](#change-the-switch)",
        "3. [Helpers](#helpers)",
        "4. [AWS skills](#aws-skills)",
        "5. [Partner skills](#partner-skills)",
        "",
        "---",
        "",
        "## Summary",
        "",
        "| Group | Skills on | Skills off | Of those off, can change things |",
        "|---|--:|--:|--:|",
        ( (["AWS", "AWS Support"] + $partners)[] as $g | ($sk | map(select(.group == $g))) as $s | select(($s | length) > 0)
          | "| \($g) | \($s | count(.on)) | \($s | count(.on | not)) | \($s | count((.on | not) and (.access == "changes" or .access == "acts-after-yes"))) |" ),
        ( ($sk | map(select(.group as $g | $partners | index($g)))) as $s
          | "| **All partners (\($partners | length))** | **\($s | count(.on))** | **\($s | count(.on | not))** | **\($s | count((.on | not) and (.access == "changes" or .access == "acts-after-yes")))** |" ),
        "| **All skills** | **\($sk | count(.on))** | **\($sk | count(.on | not))** | **\($sk | count((.on | not) and (.access == "changes" or .access == "acts-after-yes")))** |",
        "| **Helpers** | **\($he | count(.on))** | **\($he | count(.on | not))** | **\($he | count((.on | not) and (.access == "changes" or .access == "acts-after-yes")))** |",
        "",
        "**Switch** says in words whether a part is **on**, or why it is off. The symbols on [the connectors page](CONNECTORS.md) keep the meanings the project gives them and are not reused here.",
        "",
        "**Access:** *reads* only reads · *reads; a person runs any change* may write out a change for a person to run ·",
        "*can change things after a yes* would make the change itself once someone agrees · *changes things* makes changes as its job.",
        "",
        "**Default rule:** on when the part comes from AWS, only reads (or leaves any change to a person), and needs nothing",
        "but the AWS read-only role. Everything else starts off and is turned on by name, with the role that approved it.",
        "",
        "---",
        "",
        "## Change the switch",
        "",
        "```sh",
        "sh plugins/1ops/scripts/switch.sh status                                  # what is on, and whether the tables are current",
        "sh plugins/1ops/scripts/switch.sh off aws-routing --by \"Head of Platform\"   # one part",
        "sh plugins/1ops/scripts/switch.sh on Honeycomb --by \"Head of Platform\"      # a group: its read-only skills and its connector",
        "sh plugins/1ops/scripts/switch.sh on skill:service-quota-check --by \"Head of Platform\"   # a part that can change things, by name",
        "```",
        "",
        "In a session, `/1ops:setup` shows the same table and asks before it changes anything. A change takes effect in the",
        "next session. The switch never deploys anything and never edits a file in `library/`.",
        "",
        "---",
        "",
        "## Helpers",
        "",
        "A helper is one of AWS'"'"'s ready reviews: it runs on its own instructions, reads with the skills named for it, and",
        "returns a report. Each is limited to reading tools; AWS'"'"'s instructions are unchanged.",
        "",
        "| Part | What it is for (the vendor'"'"'s words) | Reads with | Needs | Access | Switch | Approved by |",
        "|---|---|---|---|---|---|---|",
        ( $he[] | "| `\(.name)` | \(.what | brief | plain | cell) | \((.skills // []) | map("`" + . + "`") | join(" ") | if . == "" then "—" else . end) | \(allneeds($all) | map(needword) | join(" · ")) | \(.access | accessword) | \(sw($all) | cell) | \(who | cell) |" ),
        "",
        "---",
        "",
        "## AWS skills",
        "",
        head,
        ( $sk[] | select(.group == "AWS") | row($all) ),
        "",
        "### AWS Support",
        "",
        head,
        ( $sk[] | select(.group == "AWS Support") | row($all) ),
        "",
        "---",
        "",
        "## Partner skills",
        "",
        "Written and maintained by each partner, published in AWS'"'"'s library. Each needs that partner'"'"'s connector and the",
        "partner'"'"'s own terms ([CONNECTORS.md](CONNECTORS.md)). All start off.",
        "",
        ( $partners[] as $g | ($sk | map(select(.group == $g))) as $s
          | "<details>", "<summary><b>\($g)</b> (\($s | length) skills, \($s | count(.on)) on)</summary>", "", head, ($s[] | row($all)), "", "</details>", "" )
      ] | .[]' "$state" > "$o/SKILLS.md"

  jq -r --arg origin "$ORIGIN" "$RULES"'
    def cell: tostring | gsub("\\|"; "/") | gsub("[\\r\\n]+"; " ");
    # vendor words as plain text: a shortened description can end inside a link or a bold span
    def plain: gsub("\\[\\s*(?<t>[^\\]]*?)\\s*\\]\\([^)]*(\\)|$)"; .t) | gsub("\\*\\*"; "");
    def cat: if . == "telemetry" then ["Monitoring", "`~~monitoring`"] elif . == "security" then ["Security posture", "—"]
      elif . == "communication" then ["ITSM", "`~~ITSM`"] elif . == "cloud" then ["Project tracker · knowledge base", "`~~project tracker` `~~knowledge base`"]
      elif . == "devops" then ["Operations tooling", "—"] else ["Not stated by the vendor", "—"] end;
    def signin: (.auth // []) | map(if . == "api_key" then "a key held in a variable" else "the person signs in inside the host" end) | unique | join(" or ");
    def sw($all): if .on then "**on**" else "off: " + why_off($all) end;
    def who: if (.approved_by // "") != "" then .approved_by + ", " + .approved_on elif (.approved_on // "") != "" then "no role recorded, " + .approved_on else "—" end;
    .parts as $all
    | ([ $all[] | select(.kind == "connector") ]) as $co | ([ $all[] | select(.kind == "server") ]) as $se | ([ $all[] | select(.kind == "template") ]) as $te
    | [ "# Connectors",
        "",
        "How 1ops reaches the tools its skills read. It follows the project'"'"'s [CONNECTORS.md](../../CONNECTORS.md): every value",
        "is a variable, and no account ID, address of a tenant or key is written here.",
        "",
        "\($origin)",
        "",
        "> [!IMPORTANT]",
        "> **Two layers, as everywhere in this project.**",
        "> **People** sign in through the tenant'"'"'s identity provider.",
        "> **The assistant** uses only the **read-only identities** the tenant created for it, and `1xops doctor` checks each",
        "> one before the first cloud call. A row that says `can change things` means stop.",
        "> A connector below is **off** until someone turns it on by name and the role that approved it is recorded.",
        "",
        "**Legend**, with the meanings the project'"'"'s page gives each symbol:",
        "- ✅ checked by `1xops doctor`",
        "- 🔑 the partner'"'"'s own sign-in and terms; `1xops doctor` does not check it",
        "- 🛠️ the owner deploys it first",
        "- ➖ no supported server: reference only",
        "",
        "Every category and `~~placeholder` below is a row of the project'"'"'s catalogue. The **Switch** column says in words",
        "whether the part is on, or why it is off.",
        "",
        "---",
        "",
        "## The cloud identity",
        "",
        "| Category | Placeholder | Tool | People sign-in | Assistant identity | 1ops |",
        "|---|---|---|---|---|:-:|",
        "| Cloud: AWS | — | AWS | as the tenant'"'"'s status page says | ReadOnlyAccess role per account, named by `AWS_OPERATIONS_PROFILE` and `AWS_BILLING_PROFILE` | ✅ · \([ $all[] | select(.kind == "skill" and .on and (allneeds($all) | index("aws")) != null) ] | length) skills on |",
        "",
        "---",
        "",
        "## Partner connectors (\($co | length))",
        "",
        "Each is the partner'"'"'s own hosted service, described by the partner in `library/connectors/<name>/`. The partner'"'"'s",
        "terms apply to each customer ([library/connectors/TERMS.md](library/connectors/TERMS.md)). Turning one on writes only its",
        "address into `.mcp.json`; a key is always a `${ONEOPS_…}` variable, never a value.",
        "",
        "| Category | Placeholder | Connector | Vendor | Skills (on / all) | Sign-in | Addresses offered | Switch | Approved by |",
        "|---|---|---|---|:-:|---|:-:|---|---|",
        ( $co[] | . as $c | (.category | cat) as $k | ([ $all[] | select(.kind == "skill" and ((.needs // []) | index("connector:" + $c.name)) != null) ]) as $s
          | "| \($k[0]) | \($k[1]) | 🔑 `\(.name)` | \(.vendor | cell) | \([ $s[] | select(.on) ] | length) / \($s | length) | \(signin) | \((.endpoints // []) | length) | \(sw($all) | cell) | \(who | cell) |" ),
        "",
        "---",
        "",
        "## Servers the owner deploys (\($se | length))",
        "",
        "Each creates resources in an AWS account (roles, functions, and for some a network path). 1ops never deploys one:",
        "the owner reads the folder, deploys it, and gives its address to the switch.",
        "",
        "| Server | What it adds (the vendor'"'"'s words) | Deploy files | Read by | Switch |",
        "|---|---|---|---|---|",
        ( $se[] | . as $x | ([ $all[] | select((.kind == "skill" or .kind == "helper") and (allneeds($all) | index("server:" + $x.name)) != null) | "`" + .name + "`" ] | unique) as $u
          | "| 🛠️ [`\(.name)`](\(.path)/) | \(.what | plain | cell) | \((.files // []) | map("`" + . + "`") | join(" ")) | \($u | join(" ") | if . == "" then "—" else . end) | \(sw($all) | cell) |" ),
        "",
        "---",
        "",
        "## Templates (\($te | length))",
        "",
        "| Template | What it creates (the vendor'"'"'s words) | Files | Switch |",
        "|---|---|---|---|",
        ( $te[] | "| ➖ [`\(.name)`](\(.path)/) | \(.what | plain | cell) | \((.files // []) | map("`" + . + "`") | join(" ")) | \(sw($all) | cell) |" ),
        ""
      ] | .[]' "$state" > "$o/CONNECTORS.md"
}

cmd_status() {
  t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
  mkdir -p "$t/.claude-plugin"; cp "$root/.claude-plugin/plugin.json" "$t/.claude-plugin/plugin.json"
  cmd_render "$t"
  bad=0
  for f in .claude-plugin/plugin.json .mcp.json SKILLS.md CONNECTORS.md; do
    cmp -s "$t/$f" "$root/$f" 2>/dev/null || { echo "out of date: $f (run: switch.sh render)"; bad=1; }
  done
  diff -rq "$t/agents" "$root/agents" >/dev/null 2>&1 || { echo "out of date: agents/ (run: switch.sh render)"; bad=1; }
  rm -rf "$t"
  jq -r '.parts | "on: "
    + ([ .[] | select(.kind == "skill" and .on) ] | length | tostring) + " of " + ([ .[] | select(.kind == "skill") ] | length | tostring) + " skills · "
    + ([ .[] | select(.kind == "helper" and .on) ] | length | tostring) + " of " + ([ .[] | select(.kind == "helper") ] | length | tostring) + " helpers · "
    + ([ .[] | select(.kind == "connector" and .on) ] | length | tostring) + " of " + ([ .[] | select(.kind == "connector") ] | length | tostring) + " connectors · "
    + ([ .[] | select(.kind == "server" and .on) ] | length | tostring) + " of " + ([ .[] | select(.kind == "server") ] | length | tostring) + " servers"' "$state"
  if [ "${1:-}" != brief ]; then
    # one line per group and kind: a helper and a skill can share a name, so they are never mixed in one list
    jq -r '.parts | map(select(.on)) | group_by(.group)[] | .[0].group as $g
      | group_by(.kind)[] | "  " + $g + ", " + (length | tostring) + " " + .[0].kind + (if length == 1 then "" else "s" end)
        + ": " + (map(.name) | join(", "))' "$state"
  fi
  [ "$bad" = 0 ] && echo "tables: current" || return 1
}

case ${1:-} in
  init) cmd_init ;;
  defaults) [ -f "$state" ] || { echo "run: switch.sh init" >&2; exit 2; }; cmd_defaults; cmd_render "$root"; cmd_status brief ;;
  set) shift; cmd_set "$@"; cmd_render "$root" ;;
  on|off) [ $# -ge 2 ] || { echo "usage: switch.sh $1 <name | group | kind:name> [--by <role>] [--all] [--endpoint <address>]" >&2; exit 2; }; cmd_switch "$@" ;;
  render) cmd_render "$root"; cmd_status brief ;;
  status) cmd_status ;;
  *) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
