# Personal development skills

Portable English instructions for coding agents. Choose the model in your host. No API key, provider SDK or model name is embedded in the skills.

| Skill | When to use it |
| --- | --- |
| [dev-flow](skills/dev-flow/SKILL.md) | Agree on acceptance criteria, implement, then get an independent review. Resume work from a local task history. |
| [retro](skills/retro/SKILL.md) | Learn from completed work, test improvements and maintain skills. Explicit invocation recommended. |
| [agents-best-practices](skills/agents-best-practices/SKILL.md) | Design and evaluate agent systems, tools, memory and feedback loops. |

## Ask your agent to install

Paste this into Codex, Claude Code, OpenCode or another agent with filesystem access. Edit the skill list to taste.

```text
Install dev-flow, retro and agents-best-practices from
https://github.com/DenisKOMAROV/dev-skills using my current agent's conventions.

1. Find the supported user-level skills directory for this host and profile.
   If a project-only install was requested, use its project directory instead.
2. Fetch a single revision of the repository. Inspect each selected skills/<name>/
   and copy the whole folder, including scripts, references and metadata.
   Keep the layout <skills-directory>/<name>/SKILL.md.
3. Preserve existing installs and report any conflicts. Do not change model settings,
   permissions or hooks. If native skills are unavailable, explain how to load
   the instructions directly in this environment.
4. Verify the installed files and relative links. Report the revision, destinations,
   skipped names, any missing runtime capabilities and how to invoke dev-flow.
```

## Install yourself

Clone once, or download and extract the [ZIP](https://github.com/DenisKOMAROV/dev-skills/archive/refs/heads/main.zip). From the repository root, choose **one** command for your host. Python 3.8+ is optional.

```sh
git clone https://github.com/DenisKOMAROV/dev-skills.git
cd dev-skills
```

| Host | Install all three | Default user directory | Project directory |
| --- | --- | --- | --- |
| [Codex](https://developers.openai.com/codex/skills/) | `python3 install.py --host codex` | `~/.agents/skills` | `.agents/skills` |
| [Claude Code](https://code.claude.com/docs/en/skills) | `python3 install.py --host claude` | `~/.claude/skills` | `.claude/skills` |
| [OpenCode](https://opencode.ai/docs/skills/) | `python3 install.py --host opencode` | `~/.config/opencode/skills` | `.opencode/skills` |

On Windows use `py -3` in place of `python3`. For another host, a custom profile or a project, pass the exact skills directory. A relative path is resolved from the current working directory.

```sh
python3 install.py --dest /path/to/project/.agents/skills --skill dev-flow --dry-run
python3 install.py --dest /path/to/project/.agents/skills --skill dev-flow
```

Repeat `--skill` to select several. Existing paths are skipped, including broken symlinks. Check for older versions in other discovery paths. Use `--link` for a live checkout where symlinks are supported. Keep that checkout in place and review updates before pulling. For copies, compare changes and back up your edits before replacing a folder.

**No Python:** copy each selected directory under `skills/` into the appropriate location above. Start a fresh session and check the skill picker. If the host has no skill discovery, point it to the full path of the selected SKILL.md and ask it to follow the instructions, resolving linked files relative to that directory. A chat-only model can work from supplied files but cannot run local checks on its own.

## First run

- Codex: `$dev-flow Use subagents to plan, implement and review a fix for the failing parser test.`
- Claude Code: `/dev-flow list`. In OpenCode ask: `Load the dev-flow skill and list my tasks.`
- Other hosts: `Use dev-flow with separate workers. Resume <task-id>.`
- After delivery: `$retro dry run` previews lessons without writing them.

Dev-flow uses [planner](skills/dev-flow/references/planner.md), [executor](skills/dev-flow/references/executor.md) and [reviewer](skills/dev-flow/references/reviewer.md) instructions. Roles need no host-specific registration. Role boundaries are instructions only. The original Claude hook is not installed. Use a fresh independent reviewer session when delegation is unavailable. Without independent verification the review stays incomplete.

Run dev-flow in a trusted Git checkout with Bash, Git 2.31+ and standard Unix utilities (on Windows use WSL or Git Bash). The [helper](skills/dev-flow/scripts/task.sh) stores local records in `.dev-tasks/`, adds a local Git exclude and snapshots non-ignored files into Git objects using a temporary index. Keep secrets outside those snapshots. See the [record formats](skills/dev-flow/references/knowledge-base.md). Run `bash tests/smoke.sh` from this repository for a disposable self-test.

## Attribution

[agents-best-practices](skills/agents-best-practices/) is a snapshot of [Denis Shiryaev's repository](https://github.com/DenisSergeevitch/agents-best-practices/tree/da245f8cbfc4c358e8c3cde61dbb703bd40292bc) distributed under its [MIT license](skills/agents-best-practices/LICENSE).
