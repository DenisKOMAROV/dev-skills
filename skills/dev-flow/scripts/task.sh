#!/usr/bin/env bash
# dev-flow task helper. Run from anywhere inside the target git repository.
#   task.sh init <slug> "<title>"   create .dev-tasks/<date>-<slug>/, record git baseline, add INDEX row; prints the dir
#   task.sh list                    show INDEX.md
#   task.sh step <dir> <event> "<text>" [--status S] [--mode M] [--outcome O]
#                                   append a log.md line and update the task's INDEX row (events/statuses are checked)
#   task.sh lock <dir>              snapshot the approved spec
#   task.sh start <dir>             before an executor run: record the baseline (first run only)
#   task.sh verify <dir>            exit 1 with a diff if spec.md differs from the approved snapshot
#   task.sh restore <dir>           put the approved snapshot back into spec.md
#   task.sh snap <dir> <N>          record the working tree after iteration N (for delta review)
#   task.sh diff <dir> [--stat|--name-only] [--since N]   changes since the baseline, or since snapshot N
set -euo pipefail

root="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "dev-flow: not inside a git repository" >&2; exit 1; }
tasks="$root/.dev-tasks"
[[ ! -L "$tasks" ]] || { echo "Refusing symlinked task root" >&2; exit 1; }
now() { date '+%Y-%m-%d %H:%M'; }
EVENTS=" request mode question answer summary approved exec review replan recheck incident escalate commit merge user-check parked done cancelled note "
STATUSES=" planning awaiting-approval in-progress blocked done-pending-user done parked cancelled "

write_baseline() {
  {
    echo "head: $(git -C "$root" rev-parse --verify -q HEAD || echo none)"
    local tree; tree="$(tree_now)" || return 1
    echo "tree: $tree"
    echo "branch: $(git -C "$root" branch --show-current 2>/dev/null || echo detached)"
    echo "created: $(now)"
    echo "pre-existing changes (not part of this task):"
    git -C "$root" status --porcelain -- . ':(exclude).dev-tasks' | sed 's/^/  /' || true
  } > "$1/baseline.txt"
}
clean() { printf '%s' "$1" | tr '|\n' '/ '; }

ensure_kb() {
  mkdir -p "$tasks"
  local exclude
  exclude="$(cd "$root" && git rev-parse --path-format=absolute --git-path info/exclude)"
  mkdir -p "$(dirname "$exclude")"
  grep -qxF '/.dev-tasks/' "$exclude" 2>/dev/null || echo '/.dev-tasks/' >> "$exclude"
  [[ -f "$tasks/INDEX.md" ]] || printf '# Dev tasks\n\n| id | date | title | mode | status | outcome |\n|---|---|---|---|---|---|\n' > "$tasks/INDEX.md"
  [[ -f "$tasks/ROADMAP.md" ]] || printf '# Roadmap\n\nEpics and their entries, plus ideas. Format: dev-flow skill, references/knowledge-base.md\n\n## Ideas and parked\n| id | idea | source | status |\n|---|---|---|---|\n' > "$tasks/ROADMAP.md"
  [[ -f "$tasks/BACKLOG.md" ]] || printf '# Backlog\n\n| id | kind | severity | area / file | what | source | status | task |\n|---|---|---|---|---|---|---|---|\n' > "$tasks/BACKLOG.md"
  [[ -f "$tasks/DECISIONS.md" ]] || printf '# Decisions\n\nAppend-only decision log for this repository (dev-flow). Newest at the bottom.\n' > "$tasks/DECISIONS.md"
}

need_dir() {
  local d="${1:-}"
  [[ -n "$d" && -d "$d" ]] || { echo "dev-flow: task dir not found: $d" >&2; exit 1; }
  local actual; actual="$(cd "$d" && pwd -P)"
  [[ "$(dirname "$actual")" == "$tasks" && -f "$actual/log.md" ]] || { echo "Invalid task directory" >&2; exit 1; }
  printf '%s' "$actual"
}

# Tree object of the current working tree (tracked + untracked, honouring ignores), without touching the real index.
tree_now() (
  local dir idx; dir="$(mktemp -d)"; idx="$dir/index"
  trap 'rm -f "$idx" "$idx.lock"; rmdir "$dir"' EXIT
  cd "$root" || exit 1
    GIT_INDEX_FILE="$idx" git read-tree HEAD 2>/dev/null || true
    GIT_INDEX_FILE="$idx" git add -A -- . >&2 || exit 1
    GIT_INDEX_FILE="$idx" git write-tree
)

cmd="${1:-}"; shift || true
case "$cmd" in
  init)
    slug="${1:-}"; title="$(clean "${2:-$slug}")"
    [[ "$slug" =~ ^[a-z0-9][a-z0-9-]{1,48}$ ]] || { echo "dev-flow: slug must be kebab-case [a-z0-9-], 2-49 chars" >&2; exit 1; }
    ensure_kb
    id="$(date +%F)-$slug"; n=2
    while [[ -e "$tasks/$id" ]]; do id="$(date +%F)-$slug-$n"; n=$((n+1)); done
    dir="$tasks/$id"; mkdir -p "$dir"
    write_baseline "$dir"
    printf '# Log: %s\n\n' "$id" > "$dir/log.md"
    echo "| $id | $(date +%F) | $title | ? | planning | |" >> "$tasks/INDEX.md"
    echo "$dir"
    ;;
  list)
    ensure_kb
    cat "$tasks/INDEX.md" ;;
  step)
    d="$(need_dir "${1:-}")"; ev="${2:-note}"; text="${3:-}"; shift 3 || true
    st=""; md=""; oc=""
    while (( $# )); do
      case "$1" in
        --status) st="$(clean "$2")"; shift 2 ;;
        --mode) md="$(clean "$2")"; shift 2 ;;
        --outcome) oc="$(clean "$2")"; shift 2 ;;
        *) echo "dev-flow: unknown option $1" >&2; exit 1 ;;
      esac
    done
    [[ "$EVENTS" == *" $ev "* ]] || { echo "dev-flow: unknown event '$ev'. Allowed:$EVENTS" >&2; exit 1; }
    [[ -z "$st" || "$STATUSES" == *" $st "* ]] || { echo "dev-flow: unknown status '$st'. Allowed:$STATUSES" >&2; exit 1; }
    echo "- $(now) · $ev · $(printf '%s' "$text" | tr '\n' ' ')" >> "$d/log.md"
    if [[ -n "$st$md$oc" ]]; then
      id="$(basename "$d")"; tmp="$(mktemp)"
      awk -v id="$id" -v m="$md" -v s="$st" -v o="$oc" 'BEGIN{FS=OFS="|"}
        $2==" "id" " { if(m!="")$5=" "m" "; if(s!="")$6=" "s" "; if(o!="")$7=" "o" " } {print}' \
        "$tasks/INDEX.md" > "$tmp" && mv "$tmp" "$tasks/INDEX.md"
    fi
    ;;
  lock)
    d="$(need_dir "${1:-}")"
    [[ -f "$d/spec.md" ]] || { echo "dev-flow: no spec.md in $d" >&2; exit 1; }
    cp "$d/spec.md" "$d/.spec.approved.md"; echo "spec locked"
    ;;
  verify)
    d="$(need_dir "${1:-}")"
    [[ -f "$d/.spec.approved.md" ]] || { echo "dev-flow: spec was never locked" >&2; exit 1; }
    diff -u "$d/.spec.approved.md" "$d/spec.md" >&2 || { echo "SPEC CHANGED since approval" >&2; exit 1; }
    echo "spec unchanged"
    ;;
  start)
    # Once per task, right before the first executor run; later runs must not absorb the task's own changes.
    d="$(need_dir "${1:-}")"
    if [[ -f "$d/.started" ]]; then echo "already started"; else write_baseline "$d"; touch "$d/.started"; cat "$d/baseline.txt"; fi
    ;;
  restore)
    d="$(need_dir "${1:-}")"
    cp "$d/.spec.approved.md" "$d/spec.md"; echo "spec restored to the approved version" ;;
  snap)
    d="$(need_dir "${1:-}")"; n="${2:?iteration number}"
    [[ "$n" =~ ^[1-9][0-9]*$ ]] || exit 1
    tree_now > "$d/.snap-$n"; echo "snapshot $n: $(cat "$d/.snap-$n")" ;;
  diff)
    d="$(need_dir "${1:-}")"; shift
    stat=""; since=""
    while (( $# )); do
      case "$1" in
        --stat|--name-only) stat="$1"; shift ;;
        --since) since="${2:?}"; shift 2 ;;
        *) echo "dev-flow: unknown option $1" >&2; exit 1 ;;
      esac
    done
    if [[ -n "$since" ]]; then
      [[ -f "$d/.snap-$since" ]] || { echo "dev-flow: no snapshot $since" >&2; exit 1; }
      current="$(tree_now)"
      git -C "$root" -c core.quotePath=false diff --no-renames $stat "$(cat "$d/.snap-$since")" "$current" -- . ':(exclude).dev-tasks'
    else
      base="$(sed -n 's/^tree: //p' "$d/baseline.txt")"
      current="$(tree_now)"
      git -C "$root" -c core.quotePath=false diff --no-renames $stat "$base" "$current" -- . ':(exclude).dev-tasks'
    fi
    ;;
  *)
    sed -n '2,12p' "$0"; exit 1 ;;
esac
