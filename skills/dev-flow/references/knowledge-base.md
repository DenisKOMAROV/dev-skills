# dev-flow knowledge base

`<repo>/.dev-tasks/` is listed in `.git/info/exclude` (local; `.gitignore` is untouched). Nothing in the repo's code, comments or test names refers to it.

```text
INDEX.md          one row per task, written by task.sh
ROADMAP.md        epics and their entries, plus parked ideas
BACKLOG.md        follow-ups; the planner reads it
DECISIONS.md      append-only decision log; the planner and reviewer grep it
<date>-<slug>/
  baseline.txt    git HEAD, working tree and pre-existing changes before the first run
  spec.md         spec; .spec.approved.md = the locked approved version
  report-N.md     executor report, saved by the orchestrator
  review-N.md     reviewer verdict
  .snap-N         working-tree snapshot after iteration N (delta review)
  log.md          task history, one line per step, written by task.sh
```

INDEX status `blocked` = at STOP; `done-pending-user` = only user checks remain.

## ROADMAP.md

```markdown
## Epic: <name> (branch epic/<slug>)
| id | title | depends on | status | task |
|---|---|---|---|---|
| A1 | storage | | done | 2026-01-10-storage |
| A2 | UI | A1 | approved (standing D-0002) | |

## Ideas and parked
| id | idea | source | status |
|---|---|---|---|
| I-1 | <idea> | user 2026-01-10 | idea |
```

Statuses: `idea`, `proposed`, `approved`, `in-progress`, `awaiting-user`, `done`, `parked`, `dropped`.
IDs are never reused. A split gets suffixes (A2a, A2b).

## BACKLOG.md

```markdown
| id | kind | severity | area / file | what | source | status | task |
|---|---|---|---|---|---|---|---|
| B-1 | contract | must | `api.py` | failure returns 500, D-0001 says 503 | review A1 | open | |
```

- Kinds: `contract` (breaks a recorded decision or an API contract), `bug`, `risk`, `perf`, `cleanup`, `test-gap`, `idea`.
- Severity: `must` / `should` / `could`. Status: `open`, `taken`, `done`, `dropped`.

## DECISIONS.md

Record only what would change how a future task here is planned or built: a chosen approach, a user constraint, a standing approval and its limits, a scope cut, a replan outcome, a code convention, a lesson for every future spec. No routine details; follow-ups go to BACKLOG.

Number entries in sequence, at most 5 short lines each. Never edit an old entry; supersede it.

```markdown
## D-0003 · <date> · task <task-id>
**Decision:** <what>
**Why:** <reason>
**Alternatives:** <rejected options>
**Source:** user | planner | replan | reviewer | orchestrator (standing D-xxxx)
**Supersedes:** D-0001   (only if it does)
```
