# CLAUDE.md

<!-- handoff:learnings:begin -->
## Session Learnings (auto-updated by handoff)

### Implicit Rules
- Repo files use CRLF line endings; preserve on edit
- Repo disallows squash merges; default branch main
- No PowerShell in Linux container; build/tests only run in GitHub Actions on Windows
- README promise: app makes no network connections; keep wording accurate

### Key Decisions
- Decision: reject Docker — Reason: containers isolated from host Windows; cannot edit its registry/apps; Docker Desktop itself another unsigned-risk install
- Decision: shortcut targets powershell.exe -Command with relative path to App files folder, empty Start-in — Reason: no cmd.exe; works wherever unzipped; popup if files missing; unverified that empty Start-in = lnk folder
- Decision: zero lnk header times/size (bytes 28-55) — Reason: keep release ZIP reproducible; residual machine data in lnk possible
- Decision: README Step1 shortcut, Step2 manual PowerShell cmd, Step3 one-liner with SHA256 check, last resort SAC off — Reason: escalating fallbacks; none guaranteed
- Decision: one-liner kept despite network use, with note 'uses internet once to download; app itself never connects' — Reason: user explicit request; download needs internet either way
- Decision: merge commit used — Reason: repo disallows squash

<!-- handoff:learnings:end -->
