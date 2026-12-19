# Can I trust Quietpane?

**Last checked: 16 December 2026**

You should not have to trust Quietpane just because its website or README says it is safe.

Quietpane is built so you can check the important claims yourself: the source is readable, the tests are published, the limits are written down, and the release has a hash you can compare.

## The short version

Quietpane:

- runs without administrator rights by default;
- asks for administrator rights only when a specific action needs them;
- does not have accounts, ads, analytics or telemetry;
- does not make background network requests;
- shows changes before making them;
- keeps restore points for changes that can be undone;
- labels the few actions that cannot be undone;
- ships as readable PowerShell and source C# - no `.exe` or precompiled program. The release build adds one shortcut file (`Start Quietpane (no cmd).lnk`), made by `tools/build-release.ps1`;
- leaves Defender, SmartScreen, the firewall and Windows Update enabled. If you ask, it can make Windows Update wait for new features, or not restart by itself while you're signed in.

It can ask Microsoft Defender to scan or remove one of Defender's own detections, but only when you choose that action.

**Use it at your own risk.** Quietpane changes Windows settings and can remove apps and files. It is provided as is, without warranty ([Terms](TERMS.md)). Keep your own backup of anything important. As of 16 December 2026, no one has reported data loss in this repository's issues.

## The current download

The current public release is **Quietpane v3.0.4**, published on 18 December 2026.

Source commit:

`7a155f1165241a3dd3d20f2be8554e8d4ef3de36`

SHA256 of the published `Quietpane.zip`:

`D1E0A0C63F5A63E886BD650215D364B0D6AD6751355D476DD93E9118B9CB21A2`

It was built from its version tag by GitHub Actions ([the run](https://github.com/kgntmr/quietpane/actions/runs/50251623585)), and its `PROVENANCE.txt` on the release page records the same commit and hash.

You can compare that hash with the ZIP you downloaded. [SECURITY.md](SECURITY.md#check-that-your-download-is-genuine) explains how.

The version number above refers to the ZIP currently published on the Releases page.

## What the tests actually say

For Quietpane 2.1, the full test suite was run on the maintainer's Windows 11 PC both normally and with administrator rights.

Without administrator rights:

**326 passed, 0 failed, 15 skipped**

With administrator rights:

**339 passed, 0 failed, 2 skipped**

The skipped tests are named in the published output. They are not counted as passes.

For Quietpane 3.0, GitHub Actions runs the full suite with administrator rights on Windows for every change to the pull request. The latest run, on 16 December 2026: **402 passed, 0 failed, 3 skipped**.

You can read the actual results:

- [Tests without administrator rights](docs/security/evidence/2.1/tests-unelevated.txt)
- [Tests with administrator rights](docs/security/evidence/2.1/tests-elevated.txt)
- [Window self-tests](docs/security/evidence/2.1/selftests.txt)
- [Check that the real protected Quietpane folder stayed unchanged during testing](docs/security/evidence/2.1/machine-store-unchanged.txt)

## What was checked on a real Windows PC

The 2.1 security work was not only tested with fake inputs.

Real Windows checks included:

- Quietpane opening without an administrator prompt;
- saying **No** to the UAC prompt and confirming nothing changed;
- saying **Yes** and confirming Quietpane still waits for a second click before making the requested change;
- the handoff working with Windows Terminal and Windows Console Host;
- the protected Quietpane data folder having administrator-only permissions;
- putting a harmless file into Quietpane's quarantine and restoring it;
- checking file hashes during quarantine and restore;
- watching Quietpane with Microsoft Process Monitor.

For the protected folder under `%ProgramData%\Quietpane`, the recorded Process Monitor runs found:

**0 accesses from the ordinary, non-admin Quietpane process.**

The method, what was tested and what was not tested are written in the [2.1 Internal Security Engineering Review](docs/security/audits/2026-09-quietpane-2.1-security-audit.md).

## Does Quietpane send anything away?

Quietpane itself makes no background network requests.

It has no Quietpane account, advertising, analytics, crash reporting or telemetry service.

When you press a link such as **Look for a newer version**, Quietpane tells Windows to open the page in your normal browser. Your browser then goes online as normal. Quietpane does not secretly download an update itself.

You can also check this yourself with the source search and Resource Monitor steps in [the full guide](docs/GUIDE.md#verify-it-yourself).

## What still is not verified

There are things we have **not** proved yet, and they should stay visible.

### Windows 10

Quietpane supports Windows 10 and 11, but the new 2.1 administrator-rights handoff has not yet been re-checked on a real Windows 10 PC.

### Another administrator account

The automated tests cover different Windows account IDs and make sure another administrator cannot silently change the wrong user's settings.

The full real-PC test where a standard user asks a different administrator to approve UAC is still outstanding.

### Other account setups

Real-PC checks are still outstanding for:

- both a Microsoft account and a local Windows account using start-at-sign-in;
- a Windows username containing non-English letters;
- another PC with old CleanMyPC / pre-2.1 restore records.

### Code signing

Quietpane is **not digitally signed**, and there are no plans to sign it.

Windows can therefore show **Unknown publisher**, and Smart App Control can block the launcher on PCs that have it turned on. Releases after v3.0.4 add a second starter, `Start Quietpane (no cmd)`, that skips the Command Prompt. It has not yet been checked on a real PC with Smart App Control on, so it may not help on every PC. The project has decided not to sign it. Quietpane is open source, so anyone can read the code, and each release comes with a SHA256 file and a provenance record you can check.

Do not turn off SmartScreen or antivirus protection just to run Quietpane. Turning off Smart App Control is a last resort, explained in the README, and is your own choice to make.

### The release ZIP

Releases are now built by GitHub Actions from their version tag (v3.0.4 was) after the Windows checks pass. The workflow attaches the deterministic ZIP, its checksum and a provenance record to a draft release, and publishing it stays a human decision.

The older v2.1.0 ZIP was built on the maintainer's PC and uploaded manually, and is not byte-for-byte reproducible from a fresh checkout because that build kept source timestamps in the archive. The current build script fixes entry order and metadata and checks that timestamps make no difference.

Those are things we want to improve, not things we pretend are already solved.

### Quietpane 3.0

Quietpane 3.0 brings in Win11Debloat's settings as Quietpane's own lists, a Personalize page, a command line, files of saved choices, and changes for another account or for new accounts from an admin shell. None of that is in v2.3.1 or earlier downloads.

What 3.0 adds is reviewed in the [3.0 Security Addendum](docs/security/audits/2026-12-quietpane-3.0-security-addendum.md). Its automated tests run with administrator rights on GitHub Actions. The checks it still needs on a real PC are listed there: the suite without administrator rights, a real second account, a real Sysprep, and turning Windows Subsystem for Linux and Windows Sandbox on and off on real hardware. Until they are done, they stay listed as outstanding.

### Independent review

The security review in this repository was carried out by the Quietpane project itself.

It is **not** an independent security audit, certification or penetration test.

## How the repository is protected

The `main` branch is protected.

Changes to it must go through a pull request. Force pushes and deleting `main` are blocked, and unresolved review conversations block merging.

Repository administrators are not forced to follow the review requirement. The owner is the only maintainer, so he can merge a pull request without the required approving review, and has done so for his own pull requests once the checks passed. Each of those merges is the owner's own decision.

Quietpane also has a GitHub Actions test workflow. It is configured to run on:

- pushes to `main`;
- pull requests targeting `main`;
- manual runs.

Those checks run on GitHub Actions, and every run also saves a picture of each page in light and dark, so changes to the window can be seen as well as tested.

## Why publish all of this?

Because Quietpane can change Windows settings and can sometimes ask for administrator rights.

A green badge, a nice website or the words "open source" are not enough on their own.

The useful questions are:

- Can I read what it does?
- Can I see what it will change before it changes it?
- Can I see the test results?
- Are the things that were not tested also listed?
- Can I verify the file I downloaded?
- Is the project clear about what is still unfinished?

That is the standard Quietpane is aiming for.

If something in this page does not match the code or the published evidence, treat that as a bug and report it.
