"""Install complete skill folders without replacing existing installations."""
import argparse
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parent / "skills"
TARGETS = {"codex": ".agents/skills", "claude": ".claude/skills",
           "opencode": ".config/opencode/skills"}
SKILLS = ("dev-flow", "retro", "agents-best-practices")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    target = parser.add_mutually_exclusive_group(required=True)
    target.add_argument("--host", choices=TARGETS)
    target.add_argument("--dest", type=Path, help="custom skills directory")
    parser.add_argument("--skill", choices=SKILLS, action="append", help="repeat to select several")
    parser.add_argument("--link", action="store_true", help="use symlinks to this checkout")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    base = args.dest.expanduser() if args.dest else Path.home() / TARGETS[args.host]
    for name in args.skill or SKILLS:
        source, dest = ROOT / name, base / name
        if not (source / "SKILL.md").is_file():
            parser.error(f"Missing skill source: {source}")
        if dest.exists() or dest.is_symlink():
            print(f"Skipped existing {dest}")
            continue
        if source in dest.resolve().parents:
            parser.error("Choose a destination outside the source skill")
        if args.dry_run:
            print(f"Would {'link' if args.link else 'copy'} {source} -> {dest}")
            continue
        base.mkdir(parents=True, exist_ok=True)
        if args.link:
            dest.symlink_to(source, target_is_directory=True)
        else:
            shutil.copytree(source, dest)
        print(f"Installed {dest}")


if __name__ == "__main__":
    main()
