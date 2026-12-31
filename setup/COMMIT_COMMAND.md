Follow the `commit-progression-changelog-builder` skill (`.agents/skills/commit-progression-changelog-builder/SKILL.md`) for milestone commits:

1. Verify staged files are clean and exclude secrets, logs, and build binaries.
2. Commit staged changes with a clear conventional commit message.
3. Update `CHANGELOG.md` with a concise progression summary.
4. Push verified commits to `origin` without force-pushing.
