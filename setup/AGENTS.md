# AGENTS.md

## Commit workflow

Every milestone in this repository follows the
[`commit-progression-changelog-builder`](../.agents/skills/commit-progression-changelog-builder/SKILL.md)
workflow.

Guidelines:
- Keep commits focused, clean, and compilable.
- Record progression summaries in `CHANGELOG.md`.
- Never commit secrets, keylogger logs, `android/local.properties`, or large `.apk`/`.aab` binaries.
- Never force-push.
- Do not read or expose personal keylogger log contents; only note whether logs exist if referencing them.
