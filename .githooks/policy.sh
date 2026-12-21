#!/bin/sh
# policy: the one body that resolves a setting for a repo (Checks lines, then
# docs/agents/workflow-settings.md, then defaults.md), reading lines through parse.awk.
# Run it:     sh policy.sh <repo> get <key> [flow]
# Source it:  . "$(dirname "$0")/policy.sh"   (defines functions, does nothing on load)
#   policy_get <repo-top> <key> [flow]   print the resolved value, nothing when unset
#   policy_load <repo-top>               read all sources into $policy_all; later policy_get/policy_guarded_branch calls
#                                        for the same repo reuse it (a hook loads once)
#   policy_resolve <key> [flow]          print "value<TAB>source" from $policy_all
#   policy_guarded_branch <repo-top>     print the branch to guard; return 1 when none is found
#                                        (origin/HEAD, else main_branch if that branch exists, else main, else master;
#                                        in a brand-new repo with no refs and an unborn HEAD: the main_branch setting, else main)
#   policy_check <repo-top> --staged | <old> <new>   print one refusal line per path the allow-list
#                                        (main_paths_file) does not allow; nothing, return 0 when allowed
#   policy_allowed_list <repo-top>       the allow-list as one line, for a refusal message
# parse.awk and defaults.md are found in this script's folder: $POLICY_DIR if set, else the
# folder of $0 (right for a hook or a script that sits next to it). A missing defaults.md is
# skipped, so a copy without it still resolves Checks and workflow-settings.
# Run mode: exit 0 done (an unset key prints nothing), 1 not a folder or not a git repo, 2 usage error,
# 3 guarded-branch found no main branch (prints nothing; stderr says why); check: 0 allowed, 1 refused (lines on stdout).
# See README.md.

policy_tab=$(printf '\t')
# The one wording of "no main branch found", for every caller (hooks, repo-facts, session-facts).
policy_none_msg="no main branch found (no origin/HEAD, main_branch setting, main or master)"
# git's empty tree: what a root commit's missing parent is compared against.
policy_empty_tree=4b825dc642cb6eb9a060e54bf8d69288fbee4904
[ -n "${POLICY_DIR:-}" ] || POLICY_DIR=$(cd "$(dirname "$0")" && pwd)

# The lines of the Checks section: inline in AGENTS.md, or in docs/agents/checks.md when
# the section is one pointer line naming that file.
policy_checks_lines() { # $1 = repo top
  agents="$1/AGENTS.md"
  [ -f "$agents" ] || return 0
  sec=$(awk '
    { l = $0; sub(/\r$/, "", l) }
    /^## / { insec = (l ~ /^## Checks[ \t]*$/); next }
    insec && l ~ /[^ \t]/ { print l }
  ' "$agents")
  [ -n "$sec" ] || return 0
  if [ "$(printf '%s\n' "$sec" | wc -l | tr -d ' ')" -eq 1 ] && printf '%s\n' "$sec" | grep -q 'docs/agents/checks\.md'; then
    [ -f "$1/docs/agents/checks.md" ] && cat "$1/docs/agents/checks.md"
  else
    printf '%s\n' "$sec"
  fi
  return 0
}

# Normalise "- key: value" lines to "source<TAB>key<TAB>value" with the shared line rule in parse.awk.
policy_parse() { awk -v src="$1" -f "$POLICY_DIR/parse.awk"; }

policy_read() { # $1 = repo top
  policy_all=$( { policy_checks_lines "$1" | policy_parse checks
                  [ -f "$1/docs/agents/workflow-settings.md" ] && policy_parse settings < "$1/docs/agents/workflow-settings.md"
                  [ -f "$POLICY_DIR/defaults.md" ] && policy_parse defaults < "$POLICY_DIR/defaults.md"
                  true; } )
}

# policy_load reads once and remembers the repo; policy_get for that repo then skips the re-read.
policy_load() { policy_read "$1"; policy_loaded_for=$1; }

# policy_resolve <key> [flow]: prints "value<TAB>source" for the first source, in order, that has a
# non-empty value for key.flow, else key (in each file the first line for a key decides); prints nothing when unset everywhere.
policy_resolve() {
  printf '%s\n' "$policy_all" | awk -F "$policy_tab" -v k="$1" -v f="${2:-}" -v tab="$policy_tab" '
    { if (!(($1, $2) in seen)) { seen[$1, $2] = 1; val[$1, $2] = $3 } }
    END {
      n = split("checks settings defaults", S, " ")
      m = 0; if (f != "") C[++m] = k "." f; C[++m] = k
      for (i = 1; i <= n; i++) for (j = 1; j <= m; j++)
        if (val[S[i], C[j]] != "") { print val[S[i], C[j]] tab S[i]; exit }
    }'
}

policy_get() { # $1 = repo top, $2 = key, $3 = flow (optional)
  [ "${policy_loaded_for:-}" = "$1" ] || policy_read "$1"
  policy_r=$(policy_resolve "$2" "${3:-}")
  [ -z "$policy_r" ] || printf '%s\n' "${policy_r%"$policy_tab"*}"
}

# policy_guarded_branch <repo-top>: print the branch to guard, or return 1 (no main branch found).
# Order (P3-a decision 3): origin/HEAD, else the main_branch setting, else main, else master. The
# setting is a fallback for clones without origin/HEAD: it counts only when that branch exists (a
# remote-tracking branch, a local branch, or the unborn branch HEAD is on); a setting naming a
# missing branch falls through to main, then master. Last step: in a brand-new repo (no refs at
# all, unborn HEAD) the main_branch setting, else main, so the first commit can land.
policy_branch_exists() { # $1 = repo top, $2 = branch name
  git -C "$1" show-ref --verify --quiet "refs/remotes/origin/$2" \
    || git -C "$1" show-ref --verify --quiet "refs/heads/$2" \
    || { [ "$(git -C "$1" symbolic-ref -q HEAD 2> /dev/null)" = "refs/heads/$2" ] && ! git -C "$1" rev-parse -q --verify HEAD > /dev/null 2>&1; }
}

policy_guarded_branch() {
  pg_b=$(git -C "$1" symbolic-ref -q refs/remotes/origin/HEAD 2> /dev/null)  # full ref: --short prints remotes/origin/x when a branch is named origin/x
  pg_b=${pg_b#refs/remotes/origin/}
  if [ -z "$pg_b" ]; then
    for pg_c in "$(policy_get "$1" main_branch)" main master; do
      if [ -n "$pg_c" ] && policy_branch_exists "$1" "$pg_c"; then pg_b=$pg_c; break; fi
    done
  fi
  # A brand-new repo (no ref at all, so no history and no origin): guard the main_branch setting,
  # else main, so the first commit on another branch is allowed. A repo with history and no main
  # branch is still refused.
  if [ -z "$pg_b" ] && [ -z "$(git -C "$1" for-each-ref --count=1 2> /dev/null)" ] \
    && ! git -C "$1" rev-parse -q --verify HEAD > /dev/null 2>&1; then
    pg_b=$(policy_get "$1" main_branch)
    : "${pg_b:=main}"
  fi
  # A setup branch pushed to a remote that has no main branch yet (history, none resolvable here,
  # origin answers): a remote with no heads at all guards the main_branch setting, else main; a
  # remote with heads but none of the main_branch setting guards it only when the setting is
  # explicit (no default, so no setting stays refused). A remote that has that head (only not
  # resolvable here), no origin, or one that does not answer, is still refused.
  if [ -z "$pg_b" ] && git -C "$1" remote get-url origin > /dev/null 2>&1; then
    pg_c=$(policy_get "$1" main_branch)
    if pg_r=$(git -C "$1" ls-remote --heads origin 2> /dev/null); then
      if [ -z "$pg_r" ]; then
        pg_b=${pg_c:-main}
      elif [ -n "$pg_c" ] && ! printf '%s\n' "$pg_r" | grep -q "[[:space:]]refs/heads/$pg_c\$"; then
        pg_b=$pg_c
      fi
    fi
  fi
  [ -n "$pg_b" ] || return 1
  printf '%s\n' "$pg_b"
}

# The allow-list (the main_paths_file setting): one "mode<TAB>entry" line per entry, mode P (plain: a
# folder prefix, or an exact file) or A (append-only: the entry is written "<path> append"). # comments,
# blank lines and CRs are dropped. No setting or no file: nothing printed (no exceptions).
policy_allow_entries() { # $1 = repo top
  pa_list=$(policy_get "$1" main_paths_file)
  [ -n "$pa_list" ] || return 0
  tr -d '\r' < "$1/$pa_list" 2> /dev/null | sed 's/#.*//; s/^[[:space:]]*//; s/[[:space:]]*$//' | awk -v tab="$policy_tab" '
    NF == 0 { next }
    NF == 2 && $2 == "append" { print "A" tab $1; next }
    { print "P" tab $0 }'
}

# policy_allowed_list <repo-top>: the entries as one line for a refusal message ("inbox/, docs/LOG.md
# (append only)"); nothing when there are none.
policy_allowed_list() {
  policy_allow_entries "$1" | awk -F "$policy_tab" '
    { s = s (NR > 1 ? ", " : "") $2 ($1 == "A" ? " (append only)" : "") }
    END { if (s != "") print s }'
}

# policy_match_paths <entries>: paths on stdin, the entries as policy_allow_entries prints them. Prints the paths
# no plain entry allows, as "X<TAB>path" (no entry at all) or "A<TAB>path" (an append-only entry matches the
# path; it applies even when a plain folder entry matches too). An entry matches a path when it is that path,
# or a folder (trailing slash or not) holding it. A path a plain entry alone allows prints nothing.
policy_match_paths() {
  awk -v ent="$1" -v tab="$policy_tab" '
    BEGIN { n = split(ent, E, "\n"); for (i = 1; i <= n; i++) { m[i] = substr(E[i], 1, 1); e[i] = substr(E[i], 3); sub(/\/$/, "", e[i]) } }
    NF == 0 { next }
    { v = "X"
      for (i = 1; i <= n; i++) if (e[i] != "" && ($0 == e[i] || index($0, e[i] "/") == 1)) { if (m[i] == "A") { v = "A"; break } v = "P" }
      if (v != "P") print v tab $0 }'
}

policy_check_lines() { # the refusal lines of policy_check (return 2: usage)
  pc_top=$1; shift
  pc_ent=$(policy_allow_entries "$pc_top")
  pc_merge=
  case "$#:${1:-}" in
    1:--staged) pc_range=--cached ;;
    2:*)
      pc_old=$1; pc_new=$2
      git -C "$pc_top" rev-parse -q --verify "$pc_old^{commit}" > /dev/null 2>&1 || pc_old=$policy_empty_tree
      pc_range="$pc_old $pc_new" ;;
    *) return 2 ;;
  esac
  # $pc_range is --cached or "<old> <new>" (unquoted on purpose: two words); a merge is read with --cc.
  # git's output goes to files and its status is read before the list is used: in a pipe the status
  # would be tr's, and a git failure ("fatal: bad object") would read as an empty, allowed list.
  pc_tmp=$(mktemp) || return 1
  pc_ok=1
  if [ "$pc_range" != --cached ]; then
    pc_parents=$(git -C "$pc_top" rev-list --parents -n 1 "$pc_new" 2> "$pc_tmp.err") || pc_ok=
    [ -n "$pc_ok" ] && [ "$(printf '%s' "$pc_parents" | wc -w | tr -d ' ')" -gt 2 ] && pc_merge=1
  fi
  if [ -z "$pc_ok" ]; then
    :
  elif [ -n "$pc_merge" ]; then
    git -C "$pc_top" diff-tree --cc -r --no-commit-id --name-only --no-renames -z "$pc_new" > "$pc_tmp" 2> "$pc_tmp.err" || pc_ok=
  else
    git -C "$pc_top" diff --name-only --no-renames -z $pc_range > "$pc_tmp" 2> "$pc_tmp.err" || pc_ok=
  fi
  if [ -z "$pc_ok" ]; then
    echo "policy: git failed, refusing the change:" >&2
    cat "$pc_tmp.err" >&2
    rm -f "$pc_tmp" "$pc_tmp.err"
    return 1
  fi
  pc_names=$(tr '\0' '\n' < "$pc_tmp")
  rm -f "$pc_tmp" "$pc_tmp.err"
  pc_res=$(printf '%s\n' "$pc_names" | policy_match_paths "$pc_ent")
  printf '%s\n' "$pc_res" | while IFS="$policy_tab" read -r pc_v pc_p; do
    [ -n "$pc_p" ] || continue
    if [ "$pc_v" = X ]; then printf '%s\n' "$pc_p"; continue; fi
    if [ -n "$pc_merge" ]; then
      git -C "$pc_top" diff-tree --cc -p --no-commit-id "$pc_new" -- "$pc_p" | awk '
        /^diff --cc / { inh = 0; next }
        /^@@@+ / { s = $0; sub(/[^@].*$/, "", s); np = length(s) - 1; inh = 1; next }
        inh && substr($0, 1, np) ~ /-/ { bad = 1 }
        END { exit bad }' || printf '%s (append only: a line was changed or removed)\n' "$pc_p"
    else
      pc_ns=$(git -C "$pc_top" diff --numstat --no-renames $pc_range -- "$pc_p")
      printf '%s\n' "$pc_ns" | awk -F "$policy_tab" 'NR == 1 && $1 ~ /^[0-9]+$/ && $2 == 0 { ok = 1 } END { exit !ok }' \
        || printf '%s (append only: a line was changed or removed)\n' "$pc_p"
    fi
  done
}

# policy_check <repo-top> --staged | <old> <new>: may this change land on the guarded branch?
# Prints nothing and returns 0 when allowed; else one line per refused path and returns 1 (2: usage).
# --staged reads the index against HEAD; <old> <new> reads old..new (an <old> that is no commit, such as
# the parent of a root commit, counts as the empty tree), and a merge <new> is read with --cc (what differs
# from every parent). An entry allows a path when it is that path, or a folder (trailing slash or not)
# holding it; an append-only entry allows it only when the change adds lines and removes none, and it
# wins over a plain entry (a folder) that also holds the path.
policy_check() {
  pc_out=$(policy_check_lines "$@"); pc_r=$?
  [ "$pc_r" -eq 0 ] || return "$pc_r"
  [ -z "$pc_out" ] || { printf '%s\n' "$pc_out"; return 1; }
  return 0
}

policy_main() {
  case "${2:-}" in
    check) [ "$#" -ge 3 ] ;;
    guarded-branch) [ "$#" -eq 2 ] ;;
    get) [ "$#" -ge 3 ] && [ "$#" -le 4 ] && [ -n "$3" ] ;;
    *) false ;;
  esac || {
    echo "usage: policy.sh <repo> get <key> [flow] | guarded-branch | check --staged | <old> <new>" >&2
    return 2
  }
  [ -d "$1" ] || { echo "policy: not a folder: $1" >&2; return 1; }
  policy_top=$(git -C "$1" rev-parse --show-toplevel 2> /dev/null) || { echo "policy: not a git repo: $1" >&2; return 1; }
  pm_cmd=$2
  case "$pm_cmd" in
    check)
      shift 2
      policy_check "$policy_top" "$@"; pm_rc=$?
      [ "$pm_rc" -ne 2 ] || echo "usage: policy.sh <repo> check --staged | <old> <new>" >&2
      return "$pm_rc" ;;
    guarded-branch)
      policy_guarded_branch "$policy_top" || { echo "policy: $policy_none_msg" >&2; return 3; } ;;
    get) policy_get "$policy_top" "$3" "${4:-}" ;;
  esac
}

# Run mode only when this file is the script: a sourcing script keeps its own $0.
case "${0##*/}" in
  policy.sh) policy_main "$@"; exit $? ;;
esac
