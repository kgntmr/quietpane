<p align="center">
  <a href="https://www.komodoworks.com"><img src="assets/komodoworks-logo.png" width="96" alt="KomodoWorks emblem"></a>
</p>

<h1 align="center">Quietpane</h1>

<p align="center">
  <b>A Windows utility whose claims are inspectable instead of trusted.</b><br>
  See what your PC is telling on you, and switch it off: browser add-ons, camera and microphone use, live connections, tracking, bloat and wasted space.<br>
  Quietpane itself sends nothing off your PC.<br><br>
  Developed by <a href="https://www.komodoworks.com"><b>KomodoWorks.com</b></a> &middot; Free &amp; open source (MIT) &middot; Windows 10 / 11
</p>

<p align="center">
  <b>Admin rights only when the action needs them.</b><br>
  <sub>Runs without admin by default &middot; Offline &middot; No telemetry &middot; v2.1 evidence: 326 checks without admin + 339 with admin, 0 failures</sub><br>
  <sub><a href="TRUST.md"><b>Current verification status</b></a> &middot; <a href="docs/security/audits/2026-09-quietpane-2.1-security-audit.md">Internal security review</a> &middot; <a href="docs/security/evidence/2.1/README.md">Evidence</a></sub>
</p>

<p align="center">
  <a href="https://github.com/kgntmr/quietpane/releases/latest/download/Quietpane.zip"><b>⬇&nbsp;&nbsp;Download Quietpane</b></a> &nbsp;(one small ZIP file)
</p>

<p align="center">
  <sub><b>No <code>.exe</code>, no installer, no precompiled binary.</b> Quietpane is readable PowerShell plus a few short C# blocks that PowerShell compiles on your PC as it runs, so you can read every line before you run it - and you should, with anything that can ask for administrator rights. <a href="#verify-it-yourself">How to check it in four steps</a>.</sub>
</p>

<p align="center"><img src="docs/screenshot-home.png" width="820" alt="Quietpane home screen: a navigation pane on the left, cards showing what could be better, and one button that does it"></p>

## Get started

1. **[Download Quietpane](https://github.com/kgntmr/quietpane/releases/latest/download/Quietpane.zip)**.
2. **Unzip it:** right-click **Quietpane.zip** → **Extract All** → **Extract**. It can't start from inside the ZIP.
3. In the new folder, double-click **Start Quietpane**, then press **Quiet my PC now**.

It shows what it will do before doing anything, and takes about a minute. **Undo everything** puts every setting back; cleared files wait in your Recycle Bin, and any pre-installed app it removed can be reinstalled from the Microsoft Store. You need Windows 10 or 11. Quietpane opens with your own rights and asks for administrator rights only when you press a change to Windows itself. There is no installer: it runs from the folder you unzip, and copies its own files to Program Files only if you explicitly add shortcuts or enable start-at-sign-in.

Quietpane isn't [digitally signed](#code-signing-policy) yet, so Windows asks a few questions first:

| Windows says | Click |
|---|---|
| "Windows protected your PC" | **More info** → **Run anyway** |
| "Do you want to run this file?" | **Run** |
| "Do you want to allow this app to make changes?" (only when you press something with the shield) | **Yes** |

**You should be suspicious of that**, and of anything else that asks for administrator rights. Quietpane is not signed; its September 2026 SignPath Foundation application was not approved because the project does not yet have the public-trust and visibility signals the Foundation program requires. The honest answer is that a signature only tells you who published something, not what it does. Quietpane offers a different kind of check as well: there is no `.exe` and no precompiled binary - even its few C# blocks ship as source and are compiled on your PC as it runs - so you can read the whole app before running it, and [check in about a minute](#verify-it-yourself) that it makes no network connections at all.

**Want to look before you leap?** Double-click **Safety scan only**. It changes nothing on your PC and needs no administrator rights - it only looks, tells you what it found, and names the few things only an administrator can see.

### The shield

Windows' own shield sits on a button when that change needs administrator rights - a service, a machine-wide setting, the quarantine. Everything else (your own settings, your startup apps, your Store apps, your own temp files) happens straight away, with no question. Press a shielded button and Windows asks. Say **No** and nothing changes. Say **Yes** and Quietpane opens again with administrator rights, on the same tab, with the same boxes ticked - and does nothing by itself. You press the button again, and you see the same preview and the same question as always.

> **A good start, not a guarantee.** Quietpane tidies up the usual troublemakers, but it can't promise a PC is clean. If yours still feels wrong, run a deeper scan with a dedicated security tool too.

## How it treats your PC

- **Collects nothing, connects to nothing.** No accounts, analytics, telemetry or ads, and no network requests at all. [Check for yourself](#verify-it-yourself).
- **Tells you first.** Every item explains what it does and its side effects, and **Preview** shows exactly what would change.
- **Can be undone where Windows allows it.** Clean-up uses your Recycle Bin when an item fits. An oversized item is permanently deleted only when you select it and confirm its exact path and size twice. App removal, hibernation changes and Docker removal also state their effects before you confirm.
- **Doesn't weaken Windows security.** Quietpane never disables Defender, SmartScreen, the firewall or Windows Update. If you explicitly ask, it can request a Defender scan or let Defender remove one of Defender's own detections. On **Personalize** you can ask Windows Update to wait for new features, or not to restart by itself while you're signed in; both are unticked, and each one says what it costs you.
- **Owns up when something goes wrong.** If a part of your PC can't be read, that part says so and the rest still works. If Undo can't put something back, it says how many and keeps the restore point so you can try again. One job runs at a time, only one copy of the app opens at once, and an error never takes the window down with it.
- **Says less, means more.** Every screen is one plain line per thing, in everyday words. The detail behind it is one hover or one Tab away, and the full running commentary is always in **Show details** at the bottom. An automated test keeps the window from filling up with words again.
- **Light or dark, as you like it.** It follows Windows' own light or dark setting, and changes with it while it is open. Rather it didn't? Pick Light or Dark under **Appearance** in Settings, and °C or °F under **Temperatures**. The dark colours were checked for contrast the same way the light ones were.
- **Looks like Windows.** A navigation pane on the left like Windows Settings, Windows' own greys and type, and rounded cards. A switch changes something there and then; a tick box waits for **Preview** or **Apply**.
- **Easy to take in.** Every page reads the same way: a ring for how hard something is working, one big number and a bar for what fills up, and a plain list for the rest - the name on the left, the value on the right. Each list page opens with a short **At a glance** box. Colour only ever says how something stands, and a word beside it always says the same.
- **Built for keyboard and screen-reader use.** Everything can be done with a keyboard alone, with a clear outline showing where you are; every control has a name screen readers such as Narrator can say, and the status line is read out as it changes. All text meets the WCAG AA contrast standard, and the automated tests fail if a control ever loses its name or a colour gets too faint to read.
- **Hides nothing.** Plain-text PowerShell you can read, plus four short C# blocks (the graphics driver's temperature, clocks and fan, the drive's own temperature and wear, adding up folder sizes, and making the Start-menu shortcut) - all shipped as source, and compiled on your PC by PowerShell as it runs, only when that part is first needed. The window itself compiles nothing: its taskbar icon and dark title bar use calls WPF already contains. No installer and no `.exe`: it runs from the folder you unzip, and only copies itself to Program Files if you ask for shortcuts or to start it when you sign in.

## Security by design

**[Read the Quietpane 2.1 Internal Security Engineering Review →](docs/security/audits/2026-09-quietpane-2.1-security-audit.md)** &nbsp;·&nbsp; [See the test and Process Monitor evidence](docs/security/evidence/2.1/README.md)

**Admin rights only when the action needs them.** Quietpane doesn't run as administrator by default. It asks Windows for elevation - the UAC prompt - only for operations that need it, saying yes never runs anything by itself, and every privileged action is checked again by the engine before it runs, whatever the window, a command line or a file says.

Quietpane 2.1 went through an extensive internal security engineering review covering the UAC handoff, privilege boundaries, restore and quarantine safety, folder permissions, SID handling, reparse points, malformed state files, alternate administrator accounts, and unelevated access to protected application data. We publish the security reasoning and verification behind privilege-related changes, including what is still outstanding.

**Security verification (2.1)**
- Separate test runs without and with administrator rights: 326 and 339 checks passed, 0 failed
- Automated adversarial security regression tests: malformed and tampered records, junctions, permission takeover, and alternate-account/SID cases
- Process Monitor checks of the protected machine-store boundary: zero accesses from the ordinary app in every capture
- Undo records from before 2.1 are never trusted or replayed
- Real-Windows checks, with the ones still outstanding listed openly

## A look around

<table>
  <tr>
    <td width="50%" align="center">
      <a href="docs/screenshot-personalize.png"><img src="docs/screenshot-personalize.png" alt="The Personalize page: an At a glance box saying how many settings are already set this way, then groups to open - Taskbar, Start and Search, File Explorer, Appearance, Multitasking, System, Gaming, AI and Copilot, Windows Update and Optional features"></a><br>
      <b>Personalize</b><br>
      76 ways Windows looks and behaves, in ten groups.
    </td>
    <td width="50%" align="center">
      <a href="docs/screenshot-privacy.png"><img src="docs/screenshot-privacy.png" alt="The Privacy page: an At a glance box summing up add-ons, camera and microphone use and settings already off, then the browser add-ons, camera and microphone use, live connections, and the settings you can switch off"></a><br>
      <b>Privacy</b><br>
      At a glance, then your browser add-ons and 36 settings to switch off.
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <a href="docs/screenshot-space.png"><img src="docs/screenshot-space.png" alt="The Free up space page: how full the drive is and what can be cleared, then protected items, temporary files, caches, Docker storage and Windows system storage"></a><br>
      <b>Free up space</b><br>
      How full the drive is, then the leftovers, one row each.
    </td>
    <td width="50%" align="center">
      <a href="docs/screenshot-settings.png"><img src="docs/screenshot-settings.png" alt="The Settings page: appearance, temperatures in Celsius or Fahrenheit, protected files and folders, switches for starting at sign-in and for being told when things switch back on, the Start menu button and updates, each on its own row with an icon"></a><br>
      <b>Settings</b><br>
      One row per setting, the choice on the right.
    </td>
  </tr>
</table>

<sub>Real screens, drawn by the Windows test run.</sub>

<p align="center"><a href="docs/screenshot-home-dark.png"><img src="docs/screenshot-home-dark.png" width="600" alt="The Home page in dark mode: the same navigation pane and cards in dark greys with light text"></a><br><sub>The same window in dark mode, which it picks up from Windows.</sub></p>

## What's inside

**Home.** Cards show what could be better, and **Quiet my PC now** applies the recommended items that aren't done yet, all in one restore point, so **Undo everything** puts every setting back in one go - cleared files wait in your Recycle Bin, and removed apps can be reinstalled from the Microsoft Store. It never runs a desktop program's uninstaller. If a Windows update switches things back on, Home says what came back and offers to switch exactly those off again - and if you like, Quietpane can check for that as you sign in and put a small badge on its taskbar icon, so you don't have to remember to look. Only things that are really on again count: a setting your PC no longer has, or a brand app you uninstalled, is never reported as "back".

**Health.** It opens with **one sentence** saying how your PC is doing - "Your PC is calm", or "Your PC is being held back to cool off" - because a screen of a dozen numbers leaves you to work out which one matters; point at it to see why. Underneath, on the left, what changes by the second: a **ring** each for how hard the **processor** and the **graphics card** are working, and **one big number with a bar** each for **memory** and **the drive**, every one with a temperature or a state in plain words and a small mark where that reading stops being ordinary. Point at a number to see how high it went in the last two minutes. Then one list of the **busiest programs**, merged across the processor and the graphics card.

On the right, **one list of everything else**, in boxes, the name on the left and the value on the right: the processor's cores and threads and the speed it is running at; each graphics card's clock, video memory clock and memory, and its fan where the driver reports one; the memory's type, speed and slots; the drive's health, temperature, wear, hours, what has been written to it, how fast it is reading and writing, and how full it is; the battery; how fast the Wi-Fi or wired network is sending and receiving; the power plan; and the PC's maker and model, Windows, its screens, and how steady it has been. Every figure comes from Windows, the graphics driver or the drive itself. A figure your PC doesn't share is left out, or says **not shared** where that is worth knowing - never a made-up number, and never a zero standing in for "don't know". On a narrow window the list moves underneath.

Memory shows both what the chips are holding and **how much Windows has promised** to programs - the figure that fills up first and explains a PC crawling with half its memory apparently free. The drive's temperature and its wear come **from the drive itself**, not from Windows: many storage drivers report a temperature that never moves (60 C at three in the morning and under a heavy copy alike), no wear, and no hours. Asked directly, the same drive gives a temperature that rises and falls with what it is doing, the real share of its writing life that is gone, how long it has been switched on and how much has been written to it. On a laptop the battery box adds the watts the cell itself reports and how long that leaves - worked out from the charge and the measured draw, because Windows' own estimate is a made-up number while you're on mains.

**Watch this session.** One button keeps that same reading going while you work, minimised and all, and tells you afterwards how your PC held up: the peaks rather than averages, the minutes it spent hot or held back to cool off, how far memory got, and what was busiest at the time. It draws as a **timeline**: one column per slice of time, growing taller and darker as the PC got hotter, with a second row underneath marking every spell the processor was held back to cool off. Each column takes **the worst** of what it covers, never the average, because an average hides the very moment worth seeing. If the PC sleeps, that stretch is simply empty - a gap is drawn as a gap, never stretched over. The colours are one hue in steps and the height says the same thing again, so it reads without colour vision, and every step is named in words in the legend. It watches **only while Quietpane is open and only after you press it** - nothing is installed, nothing is scheduled, nothing is written down, and closing the window forgets it. Unless you press **Save it to my Desktop**, which writes the session up as one page you can keep, open without Quietpane, or send to whoever is asking why the PC is slow: the peaks, what it spoke up about and when, where the time went, and what was busiest. Like the scan report it runs no scripts and fetches nothing from the internet.

While it watches, it speaks up about the handful of things worth interrupting for: very hot or held back for more than five minutes, memory promised past 90%, the drive down to its last tenth, or a battery with twenty minutes left. **Each is said once**, on the status line and on the taskbar icon while the window is out of sight - an alert that repeats is an alert people learn to ignore. It says what is happening, never what you ought to do about it, because it can't know whether the game you're playing is worth the heat.

**How it has been holding up.** Windows keeps its own record of how steady your PC has been - the one behind Reliability Monitor, which almost nobody opens. The **This PC** box shows Windows' own score out of ten (Quietpane doesn't work it out) with the date Windows worked it out, what stopped working in the last 30 days and which program most often, how many times the PC stopped without warning, and how long it has been awake. Windows Update and installer entries are left out, because an update that installed is not a problem. Where Windows has kept no score, the list says so instead of showing a zero. The graphics temperature, clocks and fan come from the driver - its clocks match NVIDIA's own tool on the PC this was built on. The processor's temperature comes from Windows' thermal sensor, so treat it as a guide: reading the chip itself would need a kernel driver, and Quietpane won't install one. Nor does it show Windows 11's power mode: the only place it can be read without a new kind of system call can't be checked against anything, so only the power plan is shown.

**Safety scan.** Asks Microsoft Defender what it has found, and looks for the tricks adware uses: odd startup entries and tasks, hijacked network settings, unsigned or tampered programs, cracked-software traces, browser add-ons and notification spam. For anything suspicious, it also shows the folders created at the same moment, which is usually the culprit. Looking changes nothing.

Every finding says who found it: **Microsoft Defender** (a real detection, named by Defender and explained in plain words) or a **Quietpane check** (a warning sign, not proof, and never a malware family). You decide what happens: let Defender handle it, quarantine it (you can put it back), move it to the Recycle Bin, or delete it for good (you're asked twice). Anything with a real file behind it can be acted on, whatever its level - including the everyday Medium and Low ones such as unsigned programs, cracked-software files and a service running from a user folder. Several files found together share one card, with buttons on each. Findings about settings have no buttons, because there is no file to remove; they say what to do instead. **Leave it for now** never creates a Defender exclusion. Windows' own folders are refused, and every action is logged.

**Privacy.** **Your browser add-ons** first, because they see more of your browsing than anything else: every add-on in Edge, Chrome, Brave, Vivaldi, Opera, Opera GX and Firefox, the ones that see the most at the top, each with one plain line - "Reads and changes everything on every site you visit", or the handful of sites it is limited to - plus where it came from (you, or a program on this PC), whether it is on, and when it arrived. Tick one and the browser is told not to load it; the browser then says an administrator blocked it, which is you, and Undo takes that away again. The browser's own files are never written to, and its own parts (its PDF viewer, its store) are summed up in a line rather than filling the list. For Firefox, Vivaldi and Opera the list is read-only, and says where to switch one off instead of pretending.

Then: which apps used your camera, microphone and location, and when, as Windows itself records it. Switch any Store app off (the same switch as in Settings, with Undo); desktop programs share one switch in Windows, and Quietpane says so. Also **what's talking to the internet right now**: the programs with a connection open and where it goes, named from the addresses Windows has already looked up. It is a live list while you watch it, nothing is blocked, and Quietpane still makes no connections of its own. Then 36 settings in five sections: what Windows sends to Microsoft, privacy, ads and tips, background services, and browsers and other software (Edge, Chrome, Office, VS Code and more). Each is one plain line, with the full explanation when you point at it or Tab to it. Anything already done says so.

**Telemetry.** The background extras your PC's makers left running (NVIDIA, Intel, AMD, MSI, ASUS, Dell, HP, Lenovo, Acer), listed only if they're actually on your PC. It targets known reporting, updater and helper components rather than drivers, and each item says what it changes and what should keep working. Extras you could remove are left unticked, and Quietpane warns you before removing one because that can't be undone.

**Personalize.** How Windows looks and behaves, in ten groups: the taskbar, Start and search, File Explorer, appearance, multitasking, system, gaming, AI and Copilot, Windows Update, and optional features. Where one question has several answers, such as where the taskbar sits, ticking one unticks the others. A setting your Windows version doesn't have says **[not on this PC]**. When a change only shows after Explorer starts again, the preview says so. **Remove all pinned apps from Start** keeps a copy of your own Start layout in the restore point, so Undo puts your pins back. **Windows Subsystem for Linux** and **Windows Sandbox** can be turned on here too. They use files already on your PC, never Windows Update, and they say when a restart is needed. Only two are recommended: showing file name extensions, and turning off Recall.

**Apps.** *Starts when you sign in:* **what each one costs you**, worst first - the memory it is using right now, how long after you signed in it started, and the time Windows itself recorded for it where there is one. *Installed apps* is a neutral inventory of desktop and Store apps. The list of pre-installed Store apps you can remove includes the ones [Win11Debloat](https://github.com/Raphire/Win11Debloat) removes; the ones it calls risky stay unticked, with its warning. It shows the size Windows or the installer reports, says when the size is unknown, and never labels ordinary software as bloat. Quietpane runs only the registered uninstaller and protects Windows components.

**Free up space** shows total bytes and bytes eligible now before it asks you to choose. Young temporary files are visible but unticked. Large entries are grouped into temporary files, application and automation caches, Docker storage, and Windows system storage. Repository markers and files or folders you protect in Settings exclude project data. Docker containers, images, build cache and unused named volumes are separate choices; active dependencies are refused and named volumes are never preselected. The Docker virtual disk is advisory only. The hibernation row names its effect on Hibernate and Fast Startup. Files go to the Recycle Bin when they fit; an oversized selected item needs two permanent-deletion confirmations.

**Where your space went** remains the broader read-only drive view. It adds up every folder on a drive and shows the biggest so you can inspect them, while **Worth clearing first** offers old personal files separately and never guesses from "last opened" dates.

**Undo** puts back every recorded change, each with the value and type it had before. **Settings** is one row per setting, with the choice on the right: **Appearance**, **Temperatures** (°C or °F), and two switches - a switch is used only where flipping it changes things there and then, and it shows "on" only once that has worked. **Start Quietpane when I sign in** has it wait on the taskbar, doing nothing until you click it. **Also tell me if Windows switches things back on** has it check once as you sign in (about a second of work) and badge its taskbar icon with the number, only if something came back. One button adds it to your Start menu and desktop with its own icon, so it is easy to find and pins to the taskbar properly. The policies are at the bottom, readable offline. Both open Quietpane's own copy in `C:\Program Files\Quietpane`, so moving or deleting the folder you unzipped never breaks them. Opening a newer Quietpane brings that copy up to date, an older one never replaces it, and an old unzipped folder opened afterwards opens the newer copy instead.

**Your choices, saved.** **Settings > Your choices** saves what is ticked to a file, and ticks from one again. Loading a file only ticks boxes: you still press **Preview** or **Apply**. The file holds the names of Quietpane's own settings and nothing else, and anything else in it is refused.

**From the command line.** `Quietpane.ps1 -Apply <ids>`, `-Config <file>` and `-Undo`, with `-Preview` to look first, do the same as the window without opening it. They go through the same checks, all in one restore point, and they never ask for administrator rights: run them from an admin shell when that's needed. From an admin shell, `-ForAccount <SID>` makes the choices for another account on this PC, and `-NewUsers` makes them for the Default profile that new accounts are copied from (for Sysprep). Only that account's own settings are changed that way, and `-Undo` puts them back. `Get-Help .\Quietpane.ps1` lists it all.

**Updates, without going online.** Quietpane never checks the internet for a newer version. **Settings > Updates > Look for a newer version** says first that it will open GitHub in your browser, and only then does - your browser connects, Quietpane doesn't. If a newer `Quietpane.zip` is already in your Downloads folder, Home says so in one line and **Install it** does the rest: it unpacks it next to the file, keeping Windows' downloaded-from-the-internet mark on every file so SmartScreen still checks it, and starts it the way a double-click would, so SmartScreen checks it as usual. **Install an update from a file...** does the same for a ZIP you pick. Only files named `Quietpane*.zip` are looked at, and only the version written inside them is read.

## What it deliberately doesn't do

| Left alone | Why |
|---|---|
| Defender, SmartScreen, firewall | Your security comes first |
| Windows Update | Never turns it off. If you ask, it can delay new features and stop restarts while you're signed in |
| Drivers, audio and chipset software | Your hardware has to keep working |
| The global "background apps off" switch | It breaks notifications for Store apps |
| Blocking Microsoft servers in the hosts file | It breaks Windows Update, the Store and Defender |
| Deleting NVIDIA's telemetry plugin | It breaks NVIDIA App, so the servers are blocked instead ([why](docs/LESSONS-LEARNED.md#nvidia-app-telemetry-cannot-be-deleted)) |
| Removing Microsoft Edge | Windows blocks it outside the EEA, and WebView2 must stay |

## Verify it yourself

1. **Read it.** The app is `Quietpane.ps1` (the window and the command line), `src/Quietpane.psm1` (the engine) and `src/catalog/*.psd1` (the lists of settings, Personalize settings, apps, folders and brands). The non-PowerShell code is four short C# blocks in the engine, all of them readable in `src/Quietpane.psm1`: one asks the graphics driver three read-only questions (list the adapters, ask each one, close it), one asks the drive about its own temperature and wear (it opens the drive with **no read or write rights at all** - only enough to ask it about itself - so it cannot alter a byte, and closes it again), one adds up folder sizes for "Where your space went" (it reads names and sizes and opens nothing), and one makes the Start-menu shortcut through Windows' own shortcut object. The window compiles nothing of its own: to name the app to Windows (so the taskbar shows its icon instead of PowerShell's) and to ask for a dark title bar when the window is dark, it uses two calls that WPF itself already contains, and WPF draws the window at your screen's real resolution by itself. PowerShell compiles the engine's blocks on your PC with `Add-Type` the first time each is needed; no compiled file ships in the ZIP.
2. **Search for network code.** In the folder, run:
   ```powershell
   Select-String -Path .\Quietpane.ps1, .\src\Quietpane.psm1 -Pattern 'Invoke-WebRequest|Invoke-RestMethod|WebClient|HttpClient|BitsTransfer|TcpClient|curl|wget|DownloadString'
   ```
   You'll find exactly two matches: the scanner's **detection patterns** in `src/Quietpane.psm1`, which are text it looks *for* in malicious startup entries, not network calls.
3. **Watch it.** Open **Resource Monitor** (`resmon`) → **Network** while you use the app. Nothing connects. Your browser opens only when **you** click a link.
4. **See what it keeps.** `%LOCALAPPDATA%\Quietpane` holds your own settings, notes and restore points. `%ProgramData%\Quietpane`, which only administrators can open, holds restore points for changes made with administrator rights, their audit log, and the quarantine (see the [Privacy Policy](PRIVACY.md)). Scan reports go on your Desktop. Delete any of it whenever you like. Only if you add shortcuts or the sign-in start: `C:\Program Files\Quietpane` holds a copy of the app's own files, and Task Scheduler has one task, **Quietpane (KomodoWorks)**, which the Safety scan labels as Quietpane's own.
5. **Check the one data file that isn't text.** `assets/start/start2.bin` (972 bytes) is a Start layout with nothing pinned, taken from [Win11Debloat](https://github.com/Raphire/Win11Debloat) by Raphire (MIT licence, see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)). It is not a program: Windows 11 keeps the apps pinned to Start in a file of that name, and **Remove all pinned apps from Start** copies this one over yours. Your own file is copied into the restore point first, so Undo puts your pins back. Its SHA256 is `2378A237691508B6BFE78AAE3B8C54D626F230D00BFC888213868C02EC81EE65`; check it with `Get-FileHash .\assets\start\start2.bin`.

## FAQ

**Isn't this just another "PC optimizer"?**
That's a fair question to lead with - it's a category full of scams, and several famous names in it ended up shipping adware or worse. Quietpane is free with nothing to upsell, there is no "pro" version and no account. It never invents problems: a setting your PC doesn't have is shown as **[not on this PC]** rather than as something to fix, a reading your PC won't share says **not shared** rather than showing a zero, and it says plainly that it **cannot** promise a PC is clean. It doesn't promise to make anything faster. And it's MIT-licensed plain text, so none of this has to be taken on trust - see [Verify it yourself](#verify-it-yourself).

**When does it need administrator rights?**
Only for changes to Windows itself - services, scheduled tasks, machine-wide registry values, the quarantine - and those buttons carry Windows' shield. Anything that could change those without administrator rights would be a Windows security flaw. Looking, reading your PC's health, the Safety scan, and changes to your own account's settings need none, so Quietpane doesn't ask for them. Read [what it deliberately doesn't do](#what-it-deliberately-doesnt-do) before you give it anything.

**I said Yes, and Quietpane opened again but didn't do anything.**
That's on purpose. Saying yes to Windows only gives Quietpane the rights; you still decide. Your boxes are still ticked - press the button again.

**My undo list says some changes were "made by an older Quietpane".**
Versions before 2.1 kept their undo records in a folder other accounts on the PC could change, so Quietpane can't be sure a record is genuine and won't replay one. They stay listed so you can see what was changed, and you can change any of those settings back in Windows yourself.

**Windows says "Unknown publisher". Should I be worried?**
You should be careful with any unsigned app that can ask for administrator rights, including this one. Quietpane currently has no signing certificate; its September 2026 SignPath Foundation application was not approved at this stage because the project does not yet have the external public-trust and visibility signals the program requires. The thing worth knowing in the meantime is that Quietpane ships no `.exe` and no precompiled binary - its few C# blocks are source, compiled on your PC as it runs - so you can read the entire app, and confirm in a minute that it never connects to anything. Anyone offering you a Quietpane `.exe` or a "cracked" version is offering you something else; see the [Security Policy](SECURITY.md#getting-a-genuine-copy).

**Smart App Control blocked it, or Quietpane says it "can't start on this PC yet".**
Windows 11 on that PC only runs signed apps, and Quietpane isn't signed yet. There's no safe way round that while Quietpane is unsigned, so don't turn Smart App Control off for it - on many PCs it can't be turned back on without resetting Windows. If signed releases start later, this page and the Releases page will say so. [More in the Security Policy](SECURITY.md#if-your-antivirus-or-windows-blocked-it).

**My antivirus deleted it.**
It's a heuristic - a rule about what files do - not a known threat: Quietpane switches off services and edits the hosts file, which adware does too. Check the download, report it to your antivirus as a false positive, and please don't add an exception or turn protection off for it. [How, step by step](SECURITY.md#if-your-antivirus-or-windows-blocked-it).

**How do I get the newest version?**
**Settings > Updates > Look for a newer version** opens the release page in your browser. Download `Quietpane.zip` there, open Quietpane again, and Home offers to install it.

**Another program says my SSD is at 60 °C and Quietpane says something different.**
Quietpane is probably right, and the tool that says 60 is probably reading Windows. On a good many PCs the storage driver reports a made-up temperature that never moves whatever the drive is doing - 60 °C at three in the morning and in the middle of a heavy copy alike - along with no wear and no hours. Quietpane asks the drive itself first and only falls back to Windows if the drive won't answer. Watch the number while you copy a large folder: a real one climbs and then falls again.

**Why doesn't it show my fan speed, like my PC maker's app does?**
Because Windows doesn't have it. On most PCs the fans are run by the maker's own chip, and only the maker's app - with a driver of its own - can ask it. Windows' own fan record gives, at most, the speed a fan was *asked* for, never the speed it is turning, so showing that would be inventing a number. Quietpane installs no drivers and won't guess, so the list says **not shared**. Some graphics cards do report their own fan to Windows, and where yours does, you'll see it under Graphics.

**A window full of code opened, or Windows asked "How do you want to open this file?"**
You opened one of the app's own files. Close it, pick nothing, and double-click **Start Quietpane** instead.

**Chrome or Edge says "Managed by your organization".**
That appears whenever a browser policy is set, which is how the telemetry switches are locked. Nobody controls your browser, and Undo removes the policies.

**Windows still says diagnostic data is "Required".**
Windows Home and Pro can't go below Required. Quietpane disables the Connected User Experiences and Telemetry service and separately configures the related diagnostic policies, reporting tasks and crash-reporting settings it knows about.

**Some items say [not on this PC].**
That service, task or program isn't on your Windows version, or is already gone.

**Is my download genuine?**
Only download from this repository's [Releases](https://github.com/kgntmr/quietpane/releases) page, and check the SHA256 printed there against your copy - [how to do that](SECURITY.md#check-that-your-download-is-genuine). You can also [scan it yourself](SECURITY.md#scanning-it-yourself) before running it.

**I moved the Quietpane folder and my shortcut stopped working.**
Shortcuts made before 1.11.0 opened the folder you unzipped. Double-click **Start Quietpane** in the folder's new place once: it points every Quietpane shortcut, including one pinned to the taskbar, at its own copy in Program Files, so it can't happen again.

**How do I remove Quietpane?**
Removing it doesn't undo its changes, so use **Undo** first if you want your PC back as it was. If you added shortcuts or the sign-in start, take them away in **Settings** (Quietpane's copy in Program Files goes to the Recycle Bin with them). Then delete the Quietpane folder and any Quietpane-Report or Quietpane-Session files on your Desktop. Your undo history stays in `%LOCALAPPDATA%\Quietpane` and `C:\ProgramData\Quietpane` until you delete those too.

## Privacy, terms and security

- **[Privacy Policy](PRIVACY.md):** Quietpane sends no personal data to KomodoWorks and makes no network connections of its own.
- **[Terms of Use](TERMS.md):** free, open source, provided as is. Irish law; your consumer rights are unaffected.
- **[Security Policy](SECURITY.md):** how Quietpane uses administrator rights, reporting a vulnerability, and telling a genuine copy from a fake. Release security reviews are in [docs/security](docs/security/README.md).
- **[Contributing](CONTRIBUTING.md):** how to add to the lists, and the rules the tests enforce.
- **[Code of Conduct](CODE_OF_CONDUCT.md):** Contributor Covenant 2.1.
- **[License](LICENSE):** MIT.

Quietpane is independent and not affiliated with or endorsed by Microsoft, NVIDIA, Intel, AMD or any PC maker. All trademarks belong to their owners.

## Code Signing Policy

Quietpane applied to the [SignPath Foundation](https://signpath.org) program in September 2026. On 3 October 2026, the application was not approved at this stage because the project does not yet show enough external signals of public trust and visibility. SignPath invited the project to reapply after broader community adoption and independent recognition.

> **Status:** releases are **not signed** and Windows shows "Unknown publisher". Quietpane currently has no active code-signing certificate.

**If signing starts later:** only files published on this repository's [Releases](https://github.com/kgntmr/quietpane/releases) page will be treated as official signed releases. The signing provider and release-provenance path will be documented here before signed releases are published.

**How releases are built, stated plainly:** the v2.3.1 download is built from its exact version tag by GitHub Actions after the Windows checks pass. The workflow attaches the deterministic ZIP, its SHA256 file and a provenance record to a draft GitHub Release. Publishing the reviewed draft remains a human decision; a locally built ZIP is never uploaded as the public release asset. Older v2.1.0 predates this workflow and was built locally.

| Role | Members |
|---|---|
| Committers and reviewers | [kgntmr](https://github.com/kgntmr) (KomodoWorks) |
| Approvers | [kgntmr](https://github.com/kgntmr) (KomodoWorks) |

**Privacy:** This program will not transfer any information to other networked systems unless specifically requested by the user or the person installing or operating it. Details: [Privacy Policy](PRIVACY.md).

## For developers

- **Run from source:** clone the repository and double-click `Start Quietpane.cmd` (or `Safety scan only.cmd`).
- **Build the download:** `powershell -ExecutionPolicy Bypass -File tools\build-release.ps1` creates deterministic `dist\Quietpane.zip` and `dist\Quietpane.zip.sha256`. The ZIP holds the release-selected app files from this repository unchanged; the tests and build tools are left out. The script rebuilds after changing staged file timestamps and fails if the hashes differ.
- **Make a release:** follow [`docs/RELEASING.md`](docs/RELEASING.md). The Release workflow reuses the same checks against the exact version tag and prepares a draft release from the Actions artifact; it never publishes automatically.
- **Try the window safely:** `.\Quietpane.ps1 -SelfTest` builds it without showing it; add `-Snapshot file.png -SnapshotTab 0` to save a picture (`-SnapshotWidth` and `-SnapshotHeight` choose its size, `-Theme Dark` its colours).
- **Run the tests:** `powershell -ExecutionPolicy Bypass -File tests\Run-QuietpaneTests.ps1`, and add `-Live` for the EICAR check. No real malware is used anywhere, and the EICAR string is built at runtime, so it's never stored here. The quarantine tests, and the checks on the locked data folder, need administrator rights. From the repository folder, run this in an ordinary PowerShell window and answer **Yes**:
  ```powershell
  Start-Process powershell -Verb RunAs -ArgumentList '-NoExit','-ExecutionPolicy','Bypass','-File',"$PWD\tests\Run-QuietpaneTests.ps1",'-Live'
  ```
  An elevated window says "Administrator:" in its title bar. Without administrator rights **361 checks pass and 15 are skipped** - the quarantine round trip, permanent deletion, the audit log, the sign-in start, the locked data folder and EICAR; the elevated window passes **374 checks**, leaving two environment-dependent checks skipped unless their conditions apply. Add `-Live` for EICAR.
- **Check by hand:** [`docs/manual-checks.md`](docs/manual-checks.md) lists what still needs a person, including the AMTSO feature checks. Those stay manual on purpose: automating them would mean the app downloading files.
- **Contribute:** the lists in [`src/catalog/`](src/catalog) are plain data, so adding a setting, app, folder, brand or startup note needs no code. Describe side effects honestly, and test with **Preview** first. [`CONTRIBUTING.md`](CONTRIBUTING.md) shows a real entry, the word limits the tests enforce, and the two tests that catch people out. The reasons behind a few design choices are in [`docs/LESSONS-LEARNED.md`](docs/LESSONS-LEARNED.md).
- **What CI is configured to check:** pushes to `main`, pull requests targeting `main`, manual runs, and the release workflow use the full suite on `windows-latest`, build the deterministic ZIP, and verify that every script file is still plain ASCII with CRLF endings - see [`.github/workflows/tests.yml`](.github/workflows/tests.yml). The current Actions availability is stated in the Code Signing Policy above.

---

<p align="center">
  <a href="https://www.komodoworks.com"><img src="assets/komodoworks-logo.png" width="40" alt="KomodoWorks"></a><br>
  <b>Developed by <a href="https://www.komodoworks.com">KomodoWorks.com</a></b>, an independent technology studio in Dublin, Ireland &middot; <a href="https://komodoworks.com/en/contact">Get in touch</a>
</p>
