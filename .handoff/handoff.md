---
date: 2026-12-19T12:03:48.263Z
project: quietpane
session: 417adea9
schema_version: 1
next_steps_count: 3
has_blockers: false
keywords: quietpane, smart app control, start quietpane no cmd, build-release, one-liner
headline: Goal: let Quietpane (unsigned Windows debloat tool, PowerShell) start on PCs where Smart App Control blocks cmd.exe laun
---

# Session Handoff Snapshot
> **Generated:** 12/19/2026, 12:03:48 PM

## 🎯 High-Level Objective
* **Goal:** Goal: let Quietpane (unsigned Windows debloat tool, PowerShell) start on PCs where Smart App Control blocks cmd.exe launcher. Why: unsigned → SAC blocks Start Quietpane.cmd → users cannot run it; no signing planned (SignPath dropped).

## 📌 Current State & Next Steps
* **Status:** Done: shortcut in build, README Steps 1-3, HOW TO USE/SECURITY/GUIDE updated, 1 static test, CI green, merged. Remaining: release not published yet; no real-PC test; SAC effect unverified.
* **Next Action:** Publish new release so ZIP contains shortcut and Step 3 one-liner matches it

### Remaining Queue
- [ ] Test on real Windows 11 with Smart App Control on: shortcut starts app? empty Start-in resolves to lnk folder? one-liner passes SAC? right-click ZIP > Properties > Unblock before extract fixes it? Then adjust README (maybe Unblock as Step 0)
- [ ] Deferred, out of scope: Start Quietpane.cmd :restricted text still says signed version 'on the way' though SignPath dropped; src/Quietpane.psm1 AppFileNames list lacks the new shortcut

## 🛠️ Modified Files Delta
* tools/build-release.ps1: creates Start Quietpane (no cmd).lnk via WScript.Shell, zeroes header times
* README.md: line under Get started; Steps 1-3 in blocked section; one-liner + network note
* tools/release/HOW TO USE.txt: mention no-cmd starter
* SECURITY.md: blocked-table row points to shortcut first
* docs/GUIDE.md: SAC entry points to shortcut first
* tests/Run-QuietpaneTests.ps1: static test for shortcut + README mention

## 🚫 Failed Approaches (DO NOT RETRY)
* Approach: edit CRLF files via Python text mode → Result: whole-file diffs (LF flattened) → Lesson: edit in binary or restore CRLF from git HEAD
* Approach: join -Command lines with '; ' → Result: '}; else' invalid PowerShell → Lesson: keep '} else {' on one line, join with spaces
* Approach: squash merge → Result: 405 not allowed → Lesson: use merge_method=merge

## 🔑 Crucial Context & Implicit Rules
* Repo files use CRLF line endings; preserve on edit
* Repo disallows squash merges; default branch main
* No PowerShell in Linux container; build/tests only run in GitHub Actions on Windows
* README promise: app makes no network connections; keep wording accurate

## Key Decisions
- Decision: reject Docker — Reason: containers isolated from host Windows; cannot edit its registry/apps; Docker Desktop itself another unsigned-risk install
- Decision: shortcut targets powershell.exe -Command with relative path to App files folder, empty Start-in — Reason: no cmd.exe; works wherever unzipped; popup if files missing; unverified that empty Start-in = lnk folder
- Decision: zero lnk header times/size (bytes 28-55) — Reason: keep release ZIP reproducible; residual machine data in lnk possible
- Decision: README Step1 shortcut, Step2 manual PowerShell cmd, Step3 one-liner with SHA256 check, last resort SAC off — Reason: escalating fallbacks; none guaranteed
- Decision: one-liner kept despite network use, with note 'uses internet once to download; app itself never connects' — Reason: user explicit request; download needs internet either way
- Decision: merge commit used — Reason: repo disallows squash

## 🙋 User Contribution (human-authored)
Proposed Docker idea; asked for plan and README advertising; asked to verify SAC behavior online; requested the one-liner with a network-use explanation next to it; asked to merge.

## 🙋 User Decisions (made by the human)
- **Add the one-liner download command to README with explanation that it uses internet to download but the app itself never connects**
  - Reason: Download needs internet anyway; wanted the note kept next to the command
  - Rejected: Dropping the network-connection explanation
- **Merge PR #32**
  - Reason: Approved after CI green

## Summary
User proposed Docker; rejected (container cannot change host Windows registry/apps). Built second starter 'Start Quietpane (no cmd).lnk' in release build + docs + one-liner download command. PR #32 merged to main (merge commit 3f4e95d; squash disabled). CI green. Web research: SAC reportedly blocks downloaded script files with Mark of the Web; Unblock helps (user reports, not Microsoft docs). Nothing tested on real Windows 11 with SAC.

---
*A short hint surfaces on session start; full context loads only if your next prompt matches a keyword above, or via manual `/handoff-resume`. The same record is available as a sibling `.json` file for external tools.*