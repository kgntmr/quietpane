<p align="center">
  <img src="docs/images/banner.svg" width="100%" alt="Quietpane: debloat, quiet and tidy Windows 10 and 11, with Undo built in">
</p>

<p align="center">
  <a href="https://github.com/KomodoWorks/quietpane/releases/latest"><img src="https://img.shields.io/github/v/release/KomodoWorks/quietpane?style=flat-square&label=release&color=0078D4" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?style=flat-square&logo=windows11&logoColor=white" alt="Windows 10 and 11">
  <img src="https://img.shields.io/badge/telemetry-none-3CC6A5?style=flat-square" alt="No telemetry">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-3CC6A5?style=flat-square" alt="Apache licence"></a>
  <a href="https://github.com/kgntmr/quietpane/actions/workflows/tests.yml"><img src="https://img.shields.io/github/actions/workflow/status/kgntmr/quietpane/tests.yml?style=flat-square&label=tests" alt="Tests"></a>
</p>

<p align="center">
  <a href="https://github.com/KomodoWorks/quietpane/releases/latest/download/Quietpane.zip"><img src="docs/images/download.svg" width="300" alt="Download Quietpane"></a><br>
  <sub>One small ZIP &middot; no installer &middot; no <code>.exe</code></sub>
</p>

> [!NOTE]
> Quietpane changes Windows settings and can remove apps and files. Most changes can be undone on the **Undo** page, but back up anything important. It's free, with no warranty ([Terms](TERMS.md)). No data loss has been [reported](https://github.com/kgntmr/quietpane/issues) so far. Quietpane starts through a Command Prompt that may flash for a second, and Smart App Control may block that because the app isn't signed. Windows Defender shows Quietpane as Trojan in some computers. For being sure, there's a prompt in TRUST.md that is ready to paste to check with AI.

## Get started

<table align="center">
  <tr>
    <td align="center" width="33%"><h3>1</h3><b>Download</b><br>Get the <a href="https://github.com/KomodoWorks/quietpane/releases/latest/download/Quietpane.zip">ZIP file</a>, then right-click it &rarr; <b>Extract All</b>.</td>
    <td align="center" width="33%"><h3>2</h3><b>Open</b><br>Double-click <b>Start Quietpane</b> inside the new folder.</td>
    <td align="center" width="33%"><h3>3</h3><b>Press one button</b><br><b>Quiet my PC now</b>, or tick what you want and press <b>Apply</b>.</td>
  </tr>
</table>

**Important to know**
- This is **Smart App Control**, a Windows 11 safety feature. It sometimes stops the small starter file from running, because the app isn't signed. It does **not** mean Quietpane is unsafe.
- A black window may flash for a second. That's normal, and nothing has changed yet.
- A shield on a button means Windows will ask for permission before that change.

### Windows says it's blocked, or nothing opens?

<p align="center">
  <img src="docs/images/fix-flowchart.png" width="560" alt="Step-by-step guide. Start: double-click Start Quietpane. If a blue box appears, click More info, then Run anyway. If Quietpane opens, you are done: press Quiet my PC now. If it is blocked or nothing happens, try Fix 1: double-click Start Quietpane (no cmd). Still blocked? Fix 2: run the PowerShell command. Still blocked? Fix 3: paste the one-line download. Last resort: turn Smart App Control off.">
</p>

**Jump straight to a fix:** [Fix 1](#fix-1-other-starter) &middot; [Fix 2](#fix-2-powershell-command) &middot; [Fix 3 (Recommended)](#fix-3-one-line-download) &middot; [Last resort](#last-resort-smart-app-control-off)

> [!NOTE]
> Fixes 1-3 may not work on every PC. Smart App Control may also block unsigned PowerShell scripts.

### Fix 1: other starter
In the same folder, double-click **Start Quietpane (no cmd)**. It starts Quietpane without the black window that Smart App Control blocks.

This file comes with v3.0.5 and later. If your folder doesn't have it, go to Fix 2.

If it says it can't find its files, you haven't unzipped yet. Right-click the ZIP &rarr; **Extract All**, then try again from inside the new folder.

### Fix 2: PowerShell command
Open **PowerShell** (search for it in the Start menu), paste this, and press Enter. First replace the path in quotes with the folder you unzipped Quietpane into:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\PATH\TO\Quietpane\App files - no need to open\Quietpane.ps1"
```

### Fix 3: one-line download (Recommended)
Paste this one line into PowerShell and press Enter. It downloads Quietpane, checks that the download arrived intact (against the checksum published with it), unzips it into your Downloads folder and starts it:

```powershell
$ProgressPreference='SilentlyContinue'; $u='https://github.com/KomodoWorks/quietpane/releases/latest/download'; $d="$env:USERPROFILE\Downloads"; iwr "$u/Quietpane.zip" -OutFile "$d\Quietpane.zip"; iwr "$u/Quietpane.zip.sha256" -OutFile "$d\Quietpane.zip.sha256"; if ((Get-FileHash "$d\Quietpane.zip").Hash -ne (Get-Content "$d\Quietpane.zip.sha256" -Raw).Split(' ')[0]) { throw 'Checksum does not match - not starting it.' }; Expand-Archive "$d\Quietpane.zip" $d -Force; powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "$d\Quietpane\App files - no need to open\Quietpane.ps1"
```

> [!NOTE]
> This line uses the internet once, to download the app. Quietpane itself makes no background connections. Like any command you paste, it runs without you reading it first, so only use it if you trust this page.

### Last resort: Smart App Control off
Open **Windows Security** &rarr; **App & browser control** &rarr; **Smart App Control settings** &rarr; **Off**.

> [!WARNING]
> Windows can't turn Smart App Control back on without resetting the PC. Only do this if you're comfortable with that.

## What it does

<table>
  <tr><td width="22%"><b>Privacy</b></td><td>Switch off tracking, ads and tips. See which browser add-ons, apps and connections reach your data.</td></tr>
  <tr><td width="22%"><b>Debloat</b></td><td>Remove pre-installed apps, stop programs starting with Windows, quiet the makers' background extras.</td></tr>
  <tr><td width="22%"><b>Personalize</b></td><td>76 ways Windows looks and behaves: taskbar, Start, File Explorer, Copilot and more.</td></tr>
  <tr><td width="22%"><b>Free up space</b></td><td>Clear temporary files and caches. Files go to the Recycle Bin.</td></tr>
  <tr><td width="22%"><b>Safety scan</b></td><td>Ask Microsoft Defender, and look for the usual adware tricks. Looking changes nothing.</td></tr>
  <tr><td width="22%"><b>Undo</b></td><td>Settings it changes are saved first, so you can put them back. The few things that can't be undone are labelled.</td></tr>
</table>

It never turns off Defender, SmartScreen, the firewall or Windows Update, collects nothing, and makes no background network connections. Links open in your normal browser. [Every setting it can change is listed here](docs/WHAT-IT-CHANGES.md).

## Check it with an AI

Don't take our word for it. Want an AI to check Quietpane for you? There's a ready-to-copy prompt in [TRUST.md](TRUST.md#check-it-with-an-ai).

## A look around

<p align="center">
  <img src="docs/images/carousel.gif" width="860" alt="Slideshow of Quietpane's pages: Privacy, Personalize, Apps, Free up space, Telemetry, Safety scan, Undo and Settings">
</p>

<sub>Screens from Quietpane 3.0, drawn by the automated Windows test run.</sub>

## Learn more

**[Full guide](docs/GUIDE.md)** &middot; **[Can I trust it?](TRUST.md)** &middot; [Privacy](PRIVACY.md) &middot; [Security](SECURITY.md) &middot; [Terms](TERMS.md) &middot; [Contributing](CONTRIBUTING.md) &middot; [Licence](LICENSE)

Debloat lists based on [Win11Debloat](https://github.com/Raphire/Win11Debloat) by Raphire (MIT, see [notices](THIRD-PARTY-NOTICES.md)). Quietpane is independent and not affiliated with Microsoft or any PC maker.

## Code Signing Policy

Releases are **not signed** (and won't be), so Windows shows "Unknown publisher". Every line is open to read. Only files on the [Releases](https://github.com/KomodoWorks/quietpane/releases) page are official: they're built from the version tag by GitHub Actions, with a SHA256 file and a provenance record, and a human decides when to publish.

| Role | Members |
|---|---|
| Committers, reviewers and approvers | [kgntmr](https://github.com/kgntmr) (KomodoWorks) |

**Privacy:** This program will not transfer any information to other networked systems unless specifically requested by the user or the person installing or operating it. Details: [Privacy Policy](PRIVACY.md).

<p align="center">
  <img src="docs/images/dark-home.png" width="860" alt="Quietpane Home in dark mode: four cards for tracking, apps, space and adware, and the buttons Quiet my PC now, Check for adware and Debloat your Windows">
</p>

---

<p align="center">
  <a href="https://www.komodoworks.com"><img src="assets/komodoworks-logo.png" width="40" alt="KomodoWorks"></a><br>
  <sub>Made by <a href="https://www.komodoworks.com"><b>KomodoWorks.com</b></a> in Dublin, Ireland &middot; <a href="https://komodoworks.com/en/contact">Get in touch</a></sub>
</p>
