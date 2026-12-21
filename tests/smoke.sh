#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/test home"
python3 install.py --host codex --dry-run
[[ ! -e "$HOME" ]]
for host in codex claude opencode; do python3 install.py --host "$host"; done
for dir in .agents/skills .claude/skills .config/opencode/skills; do
  for s in dev-flow retro agents-best-practices; do
    diff -qr "skills/$s" "$HOME/$dir/$s"
  done
done
python3 install.py --dest "$tmp/links" --skill retro --link
[[ -L "$tmp/links/retro" && ! -e "$tmp/links/dev-flow" ]]
echo keep > "$HOME/.agents/skills/retro/SKILL.md"
python3 install.py --host codex --skill retro
grep -qx keep "$HOME/.agents/skills/retro/SKILL.md"
T="$HOME/.agents/skills/dev-flow/scripts/task.sh"
git init -q "$tmp/test repo"
cd "$tmp/test repo"
echo original > file
git add file
git -c user.email=test@example.com -c user.name=Test commit -qm base
echo staged > user
git add user
before="$(git write-tree)"
D="$(bash "$T" init test-task 'Test task')"
bash "$T" step "$D" mode small --mode light
echo spec > "$D/spec.md"
bash "$T" lock "$D"
bash "$T" start "$D"
echo edit >> file
bash "$T" start "$D"
[[ "$(bash "$T" diff "$D" --name-only)" == file ]]
bash "$T" snap "$D" 1
echo new > extra
[[ "$(bash "$T" diff "$D" --since 1 --name-only)" == extra ]]
echo conflict >> "$D/spec.md"
if bash "$T" verify "$D" 2>/dev/null; then exit 1; fi
bash "$T" restore "$D"
bash "$T" verify "$D"
bash "$T" step "$D" done ok --status done --outcome verified
bash "$T" list | grep -F 'light | done | verified'
[[ "$(git write-tree)" == "$before" ]]
echo PASS
