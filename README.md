<p align="center">
  <img src="docs/images/banner.svg" width="100%" alt="Quietpane: debloat, quiet and tidy Windows 10 and 11, with Undo built in">
</p>

<p align="center">
  <a href="https://github.com/kgntmr/quietpane/releases/latest"><img src="https://img.shields.io/github/v/release/kgntmr/quietpane?style=flat-square&label=release&color=0078D4" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?style=flat-square&logo=windows11&logoColor=white" alt="Windows 10 and 11">
  <img src="https://img.shields.io/badge/telemetry-none-3CC6A5?style=flat-square" alt="No telemetry">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-3CC6A5?style=flat-square" alt="MIT licence"></a>
  <a href="https://github.com/kgntmr/quietpane/actions/workflows/tests.yml"><img src="https://img.shields.io/github/actions/workflow/status/kgntmr/quietpane/tests.yml?style=flat-square&label=tests" alt="Tests"></a>
</p>

<p align="center">
  <a href="https://github.com/kgntmr/quietpane/releases/latest/download/Quietpane.zip"><img src="docs/images/download.svg" width="300" alt="Download Quietpane"></a><br>
  <sub>One small ZIP &middot; no installer &middot; no <code>.exe</code></sub>
</p>

<p align="center">
  <img src="docs/images/dark-home.png" width="860" alt="Quietpane Home in dark mode: four cards for tracking, apps, space and adware, and the buttons Quiet my PC now, Check for adware and Debloat your Windows">
</p>

> [!WARNING]
> **Use Quietpane at your own risk.** It changes Windows settings and can remove apps and files. Most changes can be undone from the **Undo** page, but keep your own backup of anything important. It is free and provided as is, without warranty ([Terms](TERMS.md)). So far, no one has reported data loss in this project's [issues](https://github.com/kgntmr/quietpane/issues).

## Get started

1. **[Download](https://github.com/kgntmr/quietpane/releases/latest/download/Quietpane.zip)** and unzip it (right-click &rarr; **Extract All**).
2. Double-click **Start Quietpane**.
3. Press **Quiet my PC now** - or tick what you want on any page and press **Apply**.

Quietpane isn't digitally signed yet, so Windows asks first: **More info &rarr; Run anyway**. It asks for admin rights only when a change needs them, and shows a shield on those buttons.

## What it does

<table>
  <tr><td width="22%"><b>Privacy</b></td><td>Switch off tracking, ads and tips. See which browser add-ons, apps and connections reach your data.</td></tr>
  <tr><td width="22%"><b>Debloat</b></td><td>Remove pre-installed apps, stop programs starting with Windows, quiet the makers' background extras.</td></tr>
  <tr><td width="22%"><b>Personalize</b></td><td>76 ways Windows looks and behaves: taskbar, Start, File Explorer, Copilot and more.</td></tr>
  <tr><td width="22%"><b>Free up space</b></td><td>Clear temporary files and caches. Files go to the Recycle Bin.</td></tr>
  <tr><td width="22%"><b>Safety scan</b></td><td>Ask Microsoft Defender, and look for the usual adware tricks. Looking changes nothing.</td></tr>
  <tr><td width="22%"><b>Undo</b></td><td>Every setting it changes is saved first, so you can put it back.</td></tr>
</table>

It never turns off Defender, SmartScreen, the firewall or Windows Update, collects nothing, and makes no network connections.

## A look around

<table>
  <tr>
    <td width="50%"><img src="docs/images/dark-privacy.png" alt="Privacy page"><br><b>Privacy</b></td>
    <td width="50%"><img src="docs/images/dark-personalize.png" alt="Personalize page"><br><b>Personalize</b></td>
  </tr>
  <tr>
    <td><img src="docs/images/dark-apps.png" alt="Apps page"><br><b>Apps</b></td>
    <td><img src="docs/images/dark-space.png" alt="Free up space page"><br><b>Free up space</b></td>
  </tr>
  <tr>
    <td><img src="docs/images/dark-telemetry.png" alt="Telemetry page"><br><b>Telemetry</b></td>
    <td><img src="docs/images/dark-scan.png" alt="Safety scan page"><br><b>Safety scan</b></td>
  </tr>
  <tr>
    <td><img src="docs/images/dark-undo.png" alt="Undo page"><br><b>Undo</b></td>
    <td><img src="docs/images/dark-settings.png" alt="Settings page"><br><b>Settings</b></td>
  </tr>
</table>

<sub>Screens from Quietpane 3.0, drawn by the automated Windows test run. Personalize, Debloat your Windows and the command line arrive with the 3.0 download; until then the download is the latest release shown above.</sub>

## Learn more

**[Full guide](docs/GUIDE.md)** &middot; **[Can I trust it?](TRUST.md)** &middot; [Privacy](PRIVACY.md) &middot; [Security](SECURITY.md) &middot; [Terms](TERMS.md) &middot; [Contributing](CONTRIBUTING.md) &middot; [Licence](LICENSE)

Debloat lists based on [Win11Debloat](https://github.com/Raphire/Win11Debloat) by Raphire (MIT, see [notices](THIRD-PARTY-NOTICES.md)). Quietpane is independent and not affiliated with Microsoft or any PC maker.

## Code Signing Policy

Releases are **not signed** yet, so Windows shows "Unknown publisher". Quietpane's September 2026 [SignPath Foundation](https://signpath.org) application was not approved at this stage; the project may reapply after wider adoption. If signing starts, only files on this repository's [Releases](https://github.com/kgntmr/quietpane/releases) page will be official signed releases. Releases are built from their version tag by GitHub Actions, with a SHA256 file and a provenance record; publishing stays a human decision.

| Role | Members |
|---|---|
| Committers, reviewers and approvers | [kgntmr](https://github.com/kgntmr) (KomodoWorks) |

**Privacy:** This program will not transfer any information to other networked systems unless specifically requested by the user or the person installing or operating it. Details: [Privacy Policy](PRIVACY.md).

---

<p align="center">
  <a href="https://www.komodoworks.com"><img src="assets/komodoworks-logo.png" width="40" alt="KomodoWorks"></a><br>
  <sub>Made by <a href="https://www.komodoworks.com"><b>KomodoWorks.com</b></a> in Dublin, Ireland &middot; <a href="https://komodoworks.com/en/contact">Get in touch</a></sub>
</p>
