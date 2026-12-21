---
name: dev-flow
description: "Plan, implement and independently review a Git task against an approved spec. Use for explicit dev-flow requests, including list and resume, or when the user asks for a planner and reviewer."
---

# Dev-flow

Use the main session to coordinate, record the task and communicate in the user's language. Accept a request, `list` or `resume <id>`. Resolve the installed folder from this SKILL.md. Set T to its absolute scripts/task.sh path. In examples `$T` means `bash "$T"`, D is the absolute task directory and N is the iteration. Quote actual paths and re-establish variables across shells. Run inside a trusted Git checkout with Bash and Git 2.31+. Read [knowledge-base.md](references/knowledge-base.md) before updating project records. Snapshots write non-ignored files to local Git objects. Check for unignored secrets before init.

## Role dispatch

Use the host's available, authorized subagent tools. In Codex, explicitly request delegated dev-flow in the invocation when required. Send each worker only its role file path, T, task inputs and paths. Use a fresh context without inherited chat for review. No named agent registration or fixed model is required.

- [dev-planner](references/planner.md) may write only D/spec.md.
- [dev-executor](references/executor.md) changes approved project files and returns a report. No task metadata edits.
- [dev-reviewer](references/reviewer.md) may write only D/review-N.md. Never expose executor reports to it.

Workers must not stage, commit, switch branches or push. Use host permissions where available. These role instructions provide no OS sandbox. If delegation is unavailable, perform planning and execution sequentially using the role files, disclose the fallback and arrange a separate clean session for review. Give it the reviewer file, T, repo root, D, N and previous review number if any. Without independent review record incomplete and stop. Never present self-review as independent.

## Rules

- **The user approves.** Implementation waits for approval. Agents never approve.
  - **Per spec:** the user OKs the spec card.
  - **Standing:** the user OKs a roadmap entry or a feature. Record it as a D-entry naming the entries it covers. Inside those you approve specs yourself.
  - **NEEDS_USER:** always the user's, even under standing approval: narrowing or dropping an AC; privacy, security or data-retention choices; a new dependency or service; a breaking public API change; data deletion. Such a spec waits; independent tasks may go on.
  - A change to goal, scope or AC after approval needs a new approval of the same kind.
- **Asking.** Put all pending approvals and questions into one user message. After that, end status updates with at most one line of what you still need. Before a long chain, ask in advance for the approvals it will need.
- Agents get paths, not chat. Never pass the executor's report to the reviewer.
- Use agents' status blocks; read their files only at STOP and Close.
- Log each step as it happens: `$T step D <event> "<text>" [--status S]`.
- **Git.**
  - Follow the project branch policy and user instructions. The original epic workflow (epic/<slug> from dev, one commit per passed task, then a no-ff merge to dev) is optional. Only switch branches, commit, merge or push when authorized. Preserve user changes and the real index.
- Talk in the user's language, one or two lines between steps.

## Budget and STOP

- `N` numbers report and review files (+1 per executor run).
- Each approval (the user's or standing), approved replan or "continue" gives a **budget of 3 executor runs** and **1 automatic replan**.
- **STOP** when: the budget is spent; a second replan is needed; a replan changes goal, scope or AC, or hits `NEEDS_USER`; the planner returns `escalate`, or says the report or review was wrong; the reviewer returns `incomplete`; an agent stops at the turn limit; an agent returns no status block (ask it once first).
- **On STOP:** `$T step D escalate "<why>" --status blocked`. Show the agent's diagnosis, `$T diff D --stat` and a 3-line history from `log.md`; for a scope change, show what changed as an approval request. Offer: continue (new budget), replan, split, park or cancel. On continue: `$T step D note "continue" --status in-progress`. Never restart agents on your own.

## Start

- `list` → `$T list`, then the open rows of `ROADMAP.md` and `BACKLOG.md`.
- `resume <id>`, or "where did we stop" → read the task's `log.md`, its INDEX row and `ROADMAP.md`. Say where things stopped and what is next, then resume from the recorded state. Preserve approval, remaining budget and iteration numbers. If blocked, follow STOP.
- New request:
  1. Check it is a git repo. Uncommitted changes are recorded as pre-existing and excluded from the task; tell the user.
  2. **Epic or task.** A whole system or multi-part feature is an epic: add it to `ROADMAP.md` as ordered entries, one component each, with dependencies, and run one task per entry. Ideas mentioned in passing go into `ROADMAP.md` as `idea`. Get on the branch (see Git).
  3. **One task = one logical change = one commit.** Split independent fixes or features before `init` and tell the user. Each task leaves the build green. A refactor is its own task, before the change that needs it. Tests stay with the code they check.
  4. `$T init <kebab-slug> "<short title>"` prints `D`; use literal paths for `T` and `D`, since shell variables do not survive between calls. Then `$T step D request "<request>"`.
  5. **Triage.** **Light** if all hold: ≤3 files, clear intent, tests exist or the check is trivial, and no public API, schema/migration, dependency, security/auth, data deletion or shared config. Otherwise **full**. `$T step D mode "<why>" --mode light|full`.

## Plan

- **Full:** start `dev-planner` with the request, the repo root and `D`; keep its ID. It may return `questions` once: ask the user, log the answers, send them to the same planner via the host follow-up tool. It then returns `spec_ready`.
- **Light:** write `D/spec.md` yourself from the request and a quick look at the named files: `version:`, Card, Goal, Scope, Context, and 1–3 ACs with checks.
- **Planned ahead:** before the first run of a spec written before its `depends-on` tasks were committed, send the planner "re-check vX against the merged code". A new version needs approval again.

## Approve

1. `$T step D summary "spec vX" --status awaiting-approval`.
2. Show the spec card word for word, with the mode and `NEEDS_USER`. Under standing approval and without `NEEDS_USER`, approve it yourself and tell the user in one line.
3. On OK: capture any baseline files the card asks for, then `$T lock D`, then `$T step D approved "spec vX" --status in-progress` (add "(standing D-xxxx)" if so). A new budget starts.
4. On requested changes: send them to the planner (light: edit the spec yourself), then show the card again.

## Loop

**Execute.**
1. `N += 1`, `$T start D`. On the first run of a budget, or after a replan, start a fresh `dev-executor` with the repo root, `D`, `N` and the latest review path, if any. In a fix round, follow up with the same executor: "iteration N: address review-(N-1).md"; if it cannot be continued, start a fresh one.
2. Save the `REPORT` block of its reply word for word to `D/report-N.md`.
3. `$T verify D`. On mismatch preserve the conflicting spec, log an incident and STOP. Restore only after resolving the conflict.
4. Log `$T step D exec "iter N, spec vX, <status>"`. Then `done` → `$T snap D N`, Review; `blocked` → Replan, or STOP if the reason is "turn limit".

**Review.** Start a fresh `dev-reviewer` with the repo root, `D`, `N`, and in later rounds `P` (the previous review number). Log `$T step D review "iter N, spec vX, <verdict>"`.
- `pass` → Close.
- `fix` → Execute if the budget allows, else STOP.
- `spec_issue` → Replan.
- `incomplete` → STOP.

**Replan.** In light mode, first switch to full (`--mode full`). follow up with the planner (or start one with `D`), with the path of the report or review. Go on only if it returns `spec_ready` with a changed spec, `SCOPE_CHANGED: no` and no new `NEEDS_USER`, and this is the first replan of the budget: `$T lock D`, log it, tell the user in one line, Execute. Anything else → STOP.

## Close

1. **DECISIONS.md:** append the spec's Decisions and the review's "Conventions worth recording".
2. **BACKLOG.md:** add a row for each `should` left unfixed, each `[note]` that is a defect or a risk, and each idea dropped from scope. Mark rows this task resolved as `done`.
3. **ROADMAP.md:** set the entry's status.
4. **Git.** Inspect the final diff before any authorized commit. Include only reviewed task changes. Exclude unrelated edits, including changes made concurrently. Stop on ambiguous overlap. Never unstage user files. Record commit and merge IDs when applicable.
5. **Status.** If the review lists user checks, log `note` with `--status done-pending-user` and ask the user to run them; when confirmed, log `user-check` with `--status done`. Otherwise `$T step D done "<outcome>" --status done --outcome "<few words>"`.
6. **Report:** each AC with the reviewer's evidence, `$T diff D --stat`, the sha, runs, replans and incidents, new BACKLOG rows, user checks.
7. **Process lesson.** If the task hit an incident or a workaround that would apply in any repo, propose a concrete edit to this skill or an agent, in one line.
8. **PR**, only when one is wanted. Use the project PR checklist if present. Open the description with: the one thing it fixes and the proven case, why now, the change, checks run with real numbers, what is not included, the issue line.

**Park:** `$T step D parked "<why>" --status parked`, and set the ROADMAP entry to `parked`.
**Cancel:** `$T step D cancelled "<why>" --status cancelled`, record the decisions made so far, show `$T diff D --stat`.
