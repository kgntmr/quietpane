# Quietpane 3.0.0

Quietpane 3.0 brings Win11Debloat's settings into Quietpane, with Quietpane's restore points and Undo
around every one of them, and a Windows 11 look.

## What's new

- **Personalize page.** 76 ways Windows looks and behaves: taskbar, Start, File Explorer, appearance,
  Copilot and AI features, gaming, Windows Update behaviour and optional features. Nothing changes until
  you press Apply, and every change can be undone.
- **More privacy settings and apps.** Win11Debloat's privacy settings and app list are merged into
  Quietpane's own, without duplicates.
- **One Apply for every page.** Ticks on Privacy, Telemetry, Apps, Personalize and Free up space are
  applied together, in one restore point, and one Undo puts them all back.
- **Debloat your Windows** button on Home, next to Check for adware.
- **Windows 11 look.** A left menu that shows icons and opens on hover, Windows 11 colours, light and
  dark, and themed tick boxes, buttons, lists and scroll bars.
- **Shorter text.** What you need to use a page is shown; the rest is one hover away.
- **Saved choices.** Save your ticks to a file and tick from a file on another PC (Settings > Your choices).
- **Command line.** `-Apply`, `-Undo` and `-Config` for scripted use, with `-Preview` to see what would
  change.
- **Other accounts and new accounts.** From an admin shell, apply settings for another account
  (`-ForAccount`) or for accounts created later (`-NewUsers`).

## Still true

Quietpane remains offline, has no telemetry, never turns off Defender, SmartScreen, the firewall or
Windows Update, and supports Windows 10 and 11 with Windows PowerShell 5.1.

## Checks

The full test suite passes with administrator rights on Windows in GitHub Actions (402 passed, 0 failed,
3 skipped). What 3.0 adds is reviewed in the
[3.0 Security Addendum](security/audits/2026-12-quietpane-3.0-security-addendum.md). Some checks on a
real PC are still outstanding and are listed there: the suite without administrator rights, a real second
account, a real Sysprep, and turning Windows Subsystem for Linux and Windows Sandbox on and off on real
hardware.

Use it at your own risk, and keep your own backup of anything important.

Debloat lists based on [Win11Debloat](https://github.com/Raphire/Win11Debloat) by Raphire (MIT, see
[THIRD-PARTY-NOTICES.md](../THIRD-PARTY-NOTICES.md)).
