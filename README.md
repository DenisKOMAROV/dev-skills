# Personal development skills

English-language skills for Codex. Retro responds in the user's language.

- [retro](skills/retro/SKILL.md) reviews a task, maintains local skills and tracks evidence in the project's lessons journal. Invoke explicitly with `$retro`. Use `$retro dry run` for analysis without edits.
- [agents-best-practices](skills/agents-best-practices/SKILL.md) covers agent architecture, feedback loops, memory and evaluation. Vendored from [Denis Shiryaev's repository](https://github.com/DenisSergeevitch/agents-best-practices/tree/da245f8cbfc4c358e8c3cde61dbb703bd40292bc) under its [MIT license](skills/agents-best-practices/LICENSE).

## Install from the repository root

Run once per machine. Existing skills are preserved. Keep this checkout in place.

```sh
mkdir -p "$HOME/.agents/skills"
for skill in retro agents-best-practices; do
  target="$HOME/.agents/skills/$skill"
  if [ -e "$target" ] || [ -L "$target" ]; then
    echo "Skipping existing $target"
    continue
  fi
  ln -s "$PWD/skills/$skill" "$target"
done
```

Open a new Codex session and select the skill by name.
