# AGENTS.md

## Auto-Commit & Push Workflow

Per the repository owner's standing instruction, at the end of **every prompt that changes project files**:

1. Stage all safe, relevant source/documentation changes (never stage `node_modules/`, large `.apk`/`.aab` binaries, `android/local.properties`, `*.log`, build outputs, or secrets).
2. Choose a clear conventional commit message automatically and create the primary commit (`<new_commit>`).
3. Prepend a progression entry to `CHANGELOG.md` (3–4 line **Progression Summary** plus 3–4 line **Keylogger Report** comparing against the newest `.log` in `setup/keylogger/Windows/logs/` — never fabricate log activity if none matches the session).
4. Commit `CHANGELOG.md` separately as `docs(changelog): record progression for <new_commit>`.
5. Push both commits to `origin` (`git push -u origin HEAD`). Never force-push.

See [`setup/AGENTS.md`](setup/AGENTS.md) and [`setup/.agents/skills/commit-progression-changelog-builder/SKILL.md`](setup/.agents/skills/commit-progression-changelog-builder/SKILL.md) for the full skill format.
