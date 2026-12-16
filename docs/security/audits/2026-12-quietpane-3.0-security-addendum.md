# Quietpane 3.0 Security Addendum

| | |
|---|---|
| **Release** | Quietpane 3.0, **not yet released** (developed in pull request #20) |
| **Date** | December 2026 |
| **Kind of review** | Internal security engineering addendum to the [2.1 review](2026-09-quietpane-2.1-security-audit.md), written by the project itself. It is **not** an independent audit, a certification or a penetration test. |
| **Scope** | Only what 3.0 adds: Win11Debloat's settings ported into Quietpane's catalogs, the new machine-wide writes, two new kinds of change, another account and new accounts from an admin shell, the command line, and files of choices. Everything else stands as the 2.1 review describes it. |
| **Status** | **Automated checks done; real-PC checks outstanding.** What is marked *Outstanding* in [section 5](#5-outstanding-verification) has not been done and must not be read as done. |

## 1. Summary

3.0 brings the useful parts of [Win11Debloat](https://github.com/Raphire/Win11Debloat) (Raphire, MIT) into Quietpane as **data**, not code. Its settings, app list and Windows-version ranges became entries in `src/catalog/*.psd1`; its own engine, window, launcher, online update check and `winget` path were left out, because Quietpane already does each of those its own way. So every new change goes through the same engine checks as before: the batch is checked before its first write, each change is checked again just before it happens, and Undo replays only what Quietpane's own catalogs could have changed.

The design rule from 2.1 is unchanged: **the engine decides, not the window**. Nothing in a command line, a file of choices or a restore point can widen what a change with administrator rights may do.

Left out on purpose, as the owner decided: turning off driver updates, turning off BitLocker's automatic encryption, force-removing Edge, removing apps through `winget`, and anything that goes online. Windows Update is never turned off.

## 2. What 3.0 adds, and the risk each one carries

| # | Addition | Risk | Response |
|---|---|---|---|
| 1 | **More machine-wide settings.** About 30 new `HKLM` keys: browser policies (Edge, Chrome, Brave), Windows AI and Copilot policies, Paint and Notepad policies, File Explorer's folder list, Windows Update's restart policy, a power setting and a Windows feature override | More places an administrator window writes to | Each value is catalog data, read from Quietpane's own folder. The engine classifies each one as the PC's (scope *Machine*, privilege *Admin*), so it carries the shield and is refused in a window without administrator rights. Its restore point goes to the locked machine store. Undo replays a registry value only if a catalog names it. |
| 2 | **Removing a registry value** (`RegDelete`) | Deleting something that can't be put back | One value only, never a key. Its old value and type are recorded first, as an ordinary undo entry, and the value is read back afterwards to confirm it is gone. |
| 3 | **Optional Windows features** (`WindowsFeature`: Windows Subsystem for Linux, Windows Sandbox) | A name smuggled into a servicing call, or Windows going online for files | Administrator rights only, machine store only. A name must match a strict pattern and be in a catalog, or it is refused before Windows is asked. Turning one on tells Windows to use only files already on the PC (`-LimitAccess`), so Quietpane still connects to nothing. Nothing restarts by itself. |
| 4 | **Clearing Start's pins** (`assets/start/start2.bin`, from Win11Debloat) | A binary file in the download, and a file written into the user's profile | The file is a 972-byte Start layout with nothing pinned, not a program. Its SHA256 is published in the README and checked by a test. Only the asking account's own layout file is replaced, after a check that no link is on the way. The old file is copied into the restore point first, and Undo copies it back. |
| 5 | **Windows Update: wait for new features, and no automatic restart while signed in** | Leaving a PC unpatched for longer | Both are unticked, and neither is recommended. Each one's first line is its cost ("Warning: updates wait for your restart, so restart often."). Security updates are not delayed. Both are policies that Undo removes. |
| 6 | **Another account, or new accounts** (`-ForAccount <SID>`, `-NewUsers`) | Writing into the wrong account, or using one account to reach another | See [section 3](#3-another-account-and-new-accounts). |
| 7 | **Files of choices** (Settings > Your choices, and `-Config`) | A crafted file steering a change | See [section 4](#4-files-of-choices-and-the-command-line). |
| 8 | **The command line** (`-Apply`, `-Config`, `-Undo`, `-Preview`) | A second way in that skips the window's checks | See [section 4](#4-files-of-choices-and-the-command-line). |
| 9 | **Either/or questions and Windows versions** | Two answers to one question applied together; a change on a Windows that doesn't have the setting | A batch with two answers to one question is refused whole, before anything is read or changed. Outside an item's Windows-version range it is shown as not on this PC and never changed. |

## 3. Another account and new accounts

From an admin shell, `-ForAccount <SID>` or `-NewUsers` with `-Apply` or `-Config` makes the choices for that account, or for the Default profile that new accounts are copied from (for Sysprep). The boundary:

- **Who.** The account is named by its exact SID, which must be a real account's: local (`S-1-5-21-...`) or Microsoft Entra (`S-1-12-1-...`). It is never a built-in account and never the shell's own. It must be in Windows' own list of profiles. Its profile folder must sit directly in Windows' profiles folder, spelled as Windows spells it, with `NTUSER.DAT` there and no link or junction on the way. Otherwise nothing is done, and the reason is given.
- **What.** Only that account's own registry settings, under its `HKCU`. Never `HKCU\Software\Classes`, which Windows keeps in a separate file per account, and never a machine-wide setting, a file, a service, a task or an app. The whole batch is checked for this before its first write, and each change again just before it happens.
- **How.** An admin shell only: the command line never asks for administrator rights. If the account is signed in, Windows already has its settings open, and Quietpane uses them there. If it isn't, its settings file is loaded under a name of Quietpane's own (`HKU\Quietpane-<random>`) and let go afterwards. While it is open, every read and write the engine makes under `HKCU` goes to that account and nowhere else.
- **Undo.** The restore point (schema version 3) records the account. It goes to the locked machine store. When it is read back, it is refused if it names a built-in account or the reader's own, if it has no account, or if it holds anything but that account's own registry settings. `-Undo` opens that account's settings again before putting anything back.

## 4. Files of choices and the command line

**Files of choices** are treated as untrusted, because anyone could have written one:
- at most 256 KB, and never read through a link;
- strict JSON with exactly the fields Quietpane writes, a known version, and no duplicate or differently-cased keys;
- only the lists Quietpane writes (Privacy, Personalize, Telemetry), each at most 500 entries of plain ids with no control characters;
- an id Quietpane doesn't have is left out and named, never guessed at.

In the window, loading a file only ticks boxes that are on screen. Nothing changes until you press Preview or Apply, and then it goes through the same checks as ticking by hand. The file holds setting ids and nothing else.

**The command line** goes through the same batch checks as the window's Apply, in one restore point, under the same single-copy lock as the window, and it never asks for administrator rights. In a shell without them, a batch that needs them is refused whole, with nothing written. It refuses the switches the window uses to hand over to an administrator window. Its exit codes say what happened: 0 done, 1 not all of it done, 2 nothing done, 3 Quietpane is already open.

## 5. Verification

**Done (automated).** The full test suite runs on GitHub Actions (`windows-latest`, Windows PowerShell 5.1, with administrator rights) for every push to pull request #20. On commit `d081d02` it gave **400 passed, 0 failed, 3 skipped**. Tests added for 3.0 include:

- optional features are the PC's to change, need administrator rights, and an odd name is refused outright; a restore point may turn back only the features a catalog changes, and only from the machine store;
- removing a value records its old value and type first, and Undo puts it back;
- two answers to one either/or question are refused before anything changes, with no restore point;
- no setting is offered twice: what one item changes, no other item changes;
- clearing Start keeps your layout in the restore point, Undo puts it back, and the blank layout is the published one;
- a choices file keeps only Quietpane's own ids, and a file that isn't exactly what Quietpane writes is refused whole;
- loading a choices file in the window only ticks boxes, and changes nothing;
- the command line makes what it is told in one restore point, and `-Undo` puts it all back; without administrator rights, a run that needs them changes nothing; it refuses the window's own switches;
- another account: only a real profile in Windows' own list, never a built-in account, the shell's own or a tampered path; while its settings are open only its own settings may change; for another account and for new accounts, their own settings file changes and never the shell's, and `-Undo` puts it back; a restore point for another account is refused if it names its account wrongly or holds anything else;
- every page draws in light and dark, every control has a name in both, and the colours pass the contrast check.

None of these tests turns a real optional feature on or off, and none touches a real account: the account tests use settings files made for the test.

**Outstanding (real PC).**
- The full suite **without** administrator rights. CI runs it with them.
- `-ForAccount` on a real second account, both signed in and signed out.
- `-NewUsers` followed by a real Sysprep, then a new account picking up the settings.
- Turning Windows Subsystem for Linux and Windows Sandbox on and off on real hardware, including a PC without the files, where it should fail and say so.
- Clearing Start's pins on Windows 10, which has no such file, and on Windows 11 with pins of its own.
- Windows 10 generally, as for 2.1.
- A repeat of 2.1's Process Monitor check that the ordinary window never touches `%ProgramData%\Quietpane`.
- A Narrator pass over the new navigation pane.

## 6. Known limits

- A policy under the Edge or Chrome keys makes the browser say "Managed by your organization". This was already true in 2.1.
- The no-automatic-restart policy also sets Windows Update to download and install on a schedule, and locks those settings while it is set. The item says so.
- Changes for the Default profile reach only accounts created afterwards, never existing ones.
- If Windows keeps a loaded settings file open, Quietpane can't let it go. It says so in the log, and Windows lets it go at the next restart.
- The 2.1 limits still apply, including the time between a check and its use, and the fact that Windows doesn't treat your own ordinary and administrator windows as a security boundary.

## 7. Where to look in the code

| What | Where |
|---|---|
| Removing a value, optional features, Start's pins | `Invoke-QpRegDeleteAction`, `Get-QpWindowsFeatureState`, `Set-QpWindowsFeatureState`, `Invoke-QpWindowsFeatureAction`, `Invoke-QpStartPinsAction` in `src/Quietpane.psm1` |
| Either/or questions | `Get-QpChoiceConflicts` |
| Files of choices | `Read-QpChoices`, `Save-QpChoices`, `ConvertTo-QpChoicesText` |
| Another account | `Test-QpAccountName`, `Resolve-QpAccountTarget`, `Test-QpAccountOperation`, `Mount-QpAccountHive`, `Dismount-QpAccountHive` |
| The command line | `Invoke-QpCommandLine`, and the switches at the top of `Quietpane.ps1` |
| The ported settings | `src/catalog/customize.psd1`, and the additions to `privacy.psd1` and `apps.psd1` |
| The tests | `tests/Run-QuietpaneTests.ps1` |
