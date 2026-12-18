# ============================================================================
#  LOOKING FOR HOW TO START Quietpane?  This file is the app's code.
#  Close this window, then double-click "Start Quietpane" instead.
# ============================================================================
#Requires -Version 5.1
<#
.SYNOPSIS
    Quietpane - privacy, telemetry, bloat and clutter clean-up for Windows 10/11.
    Developed by KomodoWorks - https://www.komodoworks.com - free and open source (MIT).

.DESCRIPTION
    Double-click "Start Quietpane" to open the app. From PowerShell:
        .\Quietpane.ps1                          open the app, with your own rights. It asks Windows for
                                                 administrator rights only when a change needs them.
        .\Quietpane.ps1 -Scan                    run only the read-only scan and open the HTML report
        .\Quietpane.ps1 -Minimized               open on the taskbar, out of the way (used at sign-in)
        .\Quietpane.ps1 -Minimized -Watch        the same, and check once for anything Windows switched
                                                 back on - the taskbar icon gets a badge if something did
        .\Quietpane.ps1 -SelfTest                build the window without showing it (used for testing)
        .\Quietpane.ps1 -SelfTest -Snapshot x.png -SnapshotTab 1
                                                 also render the window to an image (used for screenshots);
                                                 -SnapshotWidth / -SnapshotHeight choose its size
        .\Quietpane.ps1 -SelfTest -Theme Dark    build it in the dark colours (the self-test is light unless told)

    Without a window (3.0). These go through the same checks as the window's Apply, as one batch in one
    restore point. They never ask for administrator rights: run them from an admin shell for those.
        .\Quietpane.ps1 -Apply tel.policy,fe.extensions    make these choices (ids from the catalogs)
        .\Quietpane.ps1 -Config choices.json     make the choices in a file saved from Settings
        .\Quietpane.ps1 -Undo                    undo the newest restore point this shell may undo
        Add -Preview to any of them to see what would happen without changing anything.
        From an admin shell, add -ForAccount <SID> to make -Apply or -Config choices for another account
        on this PC, or -NewUsers for the Default profile new accounts are copied from (Sysprep). Only an
        account's own settings are made that way; -Undo then finds the account in its restore point.
        Exit codes: 0 done, 1 some of it not done, 2 nothing done, 3 Quietpane is already open.

    Privacy: this app collects nothing and makes no network connections. See PRIVACY.md.

    When a change needs administrator rights, Quietpane asks Windows to open it again with them, using
    -Elevated -ForUser <SID> -Tab <tab> -Tick <ticked choices> -Pending <what was pressed>. Those only
    choose what the new window shows; none of them makes any change, and each is checked before use.
#>
param(
    [switch]$Scan,
    [switch]$Minimized,
    [switch]$Watch,
    [switch]$SelfTest,
    [string]$Snapshot,
    [int]$SnapshotTab = 0,
    [int]$SnapshotWidth = 0,
    [int]$SnapshotHeight = 0,
    [ValidateSet('', 'Light', 'Dark')][string]$Theme = '',
    # Without a window (3.0): see above. Checked exactly as the window's Apply is.
    [string]$Apply = '',
    [string]$Config = '',
    [switch]$Undo,
    [switch]$Preview,
    [string]$ForAccount = '',
    [switch]$NewUsers,
    # Opened with administrator rights by Quietpane itself. All of these are untrusted: they are checked
    # by Test-QpElevationArguments, and they can only ever change what the window shows.
    [switch]$Elevated,
    [string]$ForUser = '',
    [string]$Tab = '',
    [string]$Tick = '',
    [string]$Pending = ''
)

$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot 'src\Quietpane.psm1'

function Test-IsAdmin {
    ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Quietpane opens with your own rights. There is no asking for administrator rights here any more: each
# change that needs them asks, when it is pressed (Request-Elevation), and nothing else ever does.

Import-Module $modulePath -Force
# A window built only to be tested keeps its own store, even with administrator rights.
if ($SelfTest) { Use-QpSelfTestStores }
$info = Get-QpInfo
# Asked to work without a window: -Apply, -Config, -Undo (or -Preview on its own, which is then refused).
$script:CommandLine = [bool]($Apply -or $Config -or $Undo -or $Preview -or $ForAccount -or $NewUsers)
# Whether -Elevated was given, read now: just below, $script:Elevated - which at this level is the very
# same variable - becomes whether this process has administrator rights.
$script:ElevatedSwitch = [bool]$Elevated

# Who this window works for. An ordinary window works for the account running it. A window opened with
# administrator rights works for the account that asked for them - if that is said, and said properly;
# otherwise for nobody it knows, which limits it to changes to Windows itself. The -Elevated switch is
# only a hint: what counts is the rights this process really has.
$script:Elevated = Test-IsAdmin
$script:MySid = [Security.Principal.WindowsIdentity]::GetCurrent().User
$script:Asked = Test-QpElevationArguments -ForUser $ForUser -Tab $Tab -Tick $Tick -Pending $Pending
# The command line works for whoever runs it - in an admin shell too: that is the account typing.
if (-not $script:Elevated -or $SelfTest -or $script:CommandLine) { Set-QpActor -RequesterSid $script:MySid.Value }
else { Set-QpActor -RequesterSid $script:Asked.RequesterSid }
$script:ActorSid = (Get-QpActor).RequesterSid
$script:OtherAccount = $script:Elevated -and -not (Test-QpSameUser)

# An old unzipped folder opened after an update: open the newer copy in Program Files instead, so the
# update sticks whichever Quietpane someone happens to double-click. That copy can only have been written
# by an administrator, so starting it is safe. The copy itself is never redirected, so this cannot go
# round in a circle; and a window Quietpane opened with administrator rights is never redirected either,
# because the window that asked for it already chose which copy to open.
if (-not $SelfTest -and -not $Scan -and -not $Elevated -and -not $script:CommandLine) {
    $newer = $null
    try { $newer = Get-QpNewerInstalledCopy -Running $PSScriptRoot } catch { }
    if ($newer) {
        $argList = @('-WindowStyle', 'Hidden', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA', '-File', "`"$($newer.Script)`"")
        if ($Minimized) { $argList += '-Minimized' }
        if ($Watch) { $argList += '-Watch' }
        try { Start-Process -FilePath 'powershell.exe' -ArgumentList $argList | Out-Null; exit } catch { }
    }
}

# One Quietpane at a time. Two copies could make changes at once and record them in two different
# restore points, so the second one brings the first to the front and steps aside.
#
# The name is shared by an ordinary window and one with administrator rights, and either may have made
# it, so it carries its own permissions: the account that made it, and Administrators - which is what
# lets a window opened for another administrator account take it over. A copy that isn't allowed to
# open it at all (another account's, or one with more rights) means Quietpane is already open.
# It is only ever taken and let go on this, the window's own thread.
# The self-test uses a name of its own, so it can never collide with a Quietpane that is really open.
$script:MutexName = if ($SelfTest) { "Local\Quietpane-selftest-$PID" } else { 'Local\Quietpane-single-instance' }
$script:OnlyInstance = $null
$script:MutexThreads = New-Object System.Collections.ArrayList   # which thread took and let go of it (always the window's own)
function Show-OtherQuietpane {
    $other = @(Get-Process powershell -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $PID -and $_.MainWindowTitle -like 'Quietpane*' })[0]
    if ($other) { try { [void](New-Object -ComObject WScript.Shell).AppActivate($other.Id); return $true } catch { } }
    return $false
}
function Open-QuietpaneMutex {
    # Returns the mutex, or $null when another Quietpane owns one this window may not even open.
    try { return [System.Threading.Mutex]::OpenExisting($script:MutexName, [System.Security.AccessControl.MutexRights]'Synchronize, Modify') }
    catch [System.Threading.WaitHandleCannotBeOpenedException] { }
    catch [System.UnauthorizedAccessException] { return $null }
    $sec = New-Object System.Security.AccessControl.MutexSecurity
    foreach ($who in $script:MySid, (New-Object System.Security.Principal.SecurityIdentifier('S-1-5-32-544'))) {
        $sec.AddAccessRule((New-Object System.Security.AccessControl.MutexAccessRule($who, [System.Security.AccessControl.MutexRights]'Synchronize, Modify', 'Allow')))
    }
    $created = $false
    try { return (New-Object System.Threading.Mutex($false, $script:MutexName, [ref]$created, $sec)) }
    catch [System.UnauthorizedAccessException] { return $null }
}
function Enter-QuietpaneMutex([int]$WaitMs = 0) {
    <# $true once this window holds the one-at-a-time mutex. A mutex left behind by a Quietpane that crashed counts as free. #>
    if (-not $script:OnlyInstance) { $script:OnlyInstance = Open-QuietpaneMutex }
    if (-not $script:OnlyInstance) { return $false }
    [void]$script:MutexThreads.Add([System.Threading.Thread]::CurrentThread.ManagedThreadId)
    try { return $script:OnlyInstance.WaitOne($WaitMs, $false) }
    catch [System.Threading.AbandonedMutexException] { return $true }
}
function Exit-QuietpaneMutex {
    if (-not $script:OnlyInstance) { return }
    [void]$script:MutexThreads.Add([System.Threading.Thread]::CurrentThread.ManagedThreadId)
    try { $script:OnlyInstance.ReleaseMutex() } catch { }
}
# The command line: no window. It holds the same one-at-a-time mutex, so it can never make changes while
# a window does, and it never asks for administrator rights (Invoke-QpCommandLine).
if ($script:CommandLine) {
    if ($SelfTest -or $Scan -or $Minimized -or $Watch -or $script:ElevatedSwitch -or $ForUser -or $Tab -or $Tick -or $Pending) {
        Write-QpLog '-Apply, -Config and -Undo run on their own, without the window''s switches. Nothing was changed.' 'ERROR'
        exit 2
    }
    if (-not (Enter-QuietpaneMutex 0)) { Write-QpLog 'Quietpane is already open. Close it, then run this again. Nothing was changed.' 'ERROR'; exit 3 }
    $code = 1
    try { $code = [int]@(Invoke-QpCommandLine -Apply $Apply -Config $Config -Undo:$Undo -Preview:$Preview -ForAccount $ForAccount -NewUsers:$NewUsers)[-1] }
    catch { Write-QpLog "Stopped: $($_.Exception.Message)" 'ERROR' }
    finally { Exit-QuietpaneMutex }
    exit $code
}
if (-not $SelfTest -and -not $Scan) {
    # Opened by a Quietpane asking for administrator rights: that window lets go of the mutex a moment
    # after this one starts, so this one waits for it a little. Anyone else takes it at once or steps aside.
    $wait = if ($Elevated) { 10000 } else { 0 }
    if (-not (Enter-QuietpaneMutex $wait)) {
        if (-not (Show-OtherQuietpane) -and -not $Elevated) {
            # Windows won't let this window bring that one forward (it has more rights, or is another
            # account's), so say so rather than vanish.
            # (Windows' own message box, through its shell: the window's code is not loaded yet.)
            try { [void](New-Object -ComObject WScript.Shell).Popup('Quietpane is already open.', 0, 'Quietpane', 64) } catch { }
        }
        exit
    }
}

function Open-AsUser([string]$Target) {
    # Opening through explorer.exe hands links and files to the normal (non-admin) desktop session,
    # so the browser or mail app does not run with administrator rights.
    Start-Process -FilePath 'explorer.exe' -ArgumentList "`"$Target`""
}

# ------------------------------------------------------------------ scan-only mode
if ($Scan) {
    $host.UI.RawUI.WindowTitle = "Quietpane $($info.Version) - Developed by KomodoWorks.com"
    Write-Host ''
    Write-Host '  Quietpane - read-only scan' -ForegroundColor Yellow
    Write-Host '  Developed by KomodoWorks.com  |  free and open source  |  nothing leaves this PC' -ForegroundColor DarkCyan
    Write-Host ''
    # One line that says where it has got to, rewritten in place so the window stays tidy.
    Set-QpProgressSink {
        param($p)
        $text = '  Step {0} of {1}: {2}' -f $p.Step, $p.Of, $p.Stage
        if ($p.Object) { $text += " - $($p.Object)" }
        $text += ' ({0:N0} looked at)' -f $p.Scanned
        Write-Host ("`r" + $text.PadRight(112).Substring(0, 112)) -NoNewline -ForegroundColor DarkCyan
    }
    $result = @(Invoke-QpAudit)[-1]
    Write-Host ''
    if ($result) { Open-AsUser $result.Report }
    Write-Host ''
    Write-Host "  Questions or feedback: $($info.BrandUrl)  |  $($info.BrandEmail)" -ForegroundColor DarkCyan
    Read-Host '  Press Enter to close'
    exit
}

# ------------------------------------------------------------------ window
# The accessibility improvements .NET has added since 4.7.1 (screen readers hearing status changes,
# better keyboard focus, tooltips that also appear for the keyboard) are only on for apps that ask.
# PowerShell doesn't, so Quietpane asks here - before the window's code is loaded, or it's too late.
foreach ($switch in 'Switch.UseLegacyAccessibilityFeatures', 'Switch.UseLegacyAccessibilityFeatures.2',
                    'Switch.UseLegacyAccessibilityFeatures.3', 'Switch.UseLegacyToolTipDisplay') {
    try { [AppContext]::SetSwitch($switch, $false) } catch { }
}
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# Two things Windows has to be told before the first window exists, and neither changes anything on
# this PC. First: this app's own name, so the taskbar groups it on its own and shows the KomodoWorks
# emblem instead of PowerShell's icon. Second: that the window can draw at the screen's real
# resolution - without it Windows stretches the window on a scaled display, which looks blurry and
# can push the buttons off the bottom of a laptop screen. The third line is used once the window
# exists: it asks Windows for a dark title bar when the window is dark, so a white strip is not left
# across the top of it.
# WPF itself already carries both calls into Windows, so nothing is compiled before the window - no
# C# compiler, no temporary DLL. (The sharp picture needs no call at all: WPF asks for it when it makes
# the window.) The two names below are the only parts of WPF the window reaches into.
$script:WpfNative = $null
if (-not $SelfTest) {
    try {
        $script:WpfNative = [System.Windows.Window].Assembly.GetType('Standard.NativeMethods')
        [void]$script:WpfNative.GetMethod('SetCurrentProcessExplicitAppUserModelID').Invoke($null, @([string]$info.AppId))
    } catch { }
}

# The Windows 11 look: Windows' own greys for the window and its cards (light and dark), Segoe UI
# Variable for all type (Segoe UI where it is not installed - nothing is downloaded), and the house teal
# #117A68 as the one accent, as Windows uses its own accent colour. The KomodoWorks logo stays.

# ------------------------------------------------------------------ light and dark
#
# Every colour in the window is asked for by a name that is an old light-mode hex - '#FFFDF8' for a
# card, '#0F1B1C' for text. The name stays put; this table says what each one is in the light and in
# the dark (since 4.0, Windows' own greys rather than the cream it was named after), and Get-Brush
# hands out ONE shared brush per name. Every card holds the same
# card brush, so switching theme is a matter of recolouring a few dozen brushes in place, and WPF
# repaints everything that uses them. Nothing is rebuilt and nothing has to be found first.
#
# Surfaces and text follow Windows 11 Settings: a grey window with slightly lighter cards in the light,
# near-black greys in the dark. Every text colour is checked for 4.5:1 against both surfaces in both
# modes (the tests do it from this table); the amber text is a shade darker than the amber bar so it
# still reads on the grey. Chart colours keep the values the palette checker chose.
#
# A few names are not hexes. A colour used for two jobs cannot always do both in the dark: the house
# teal is text AND a bar, and dark text wants to be light while a bar wants to be quieter. So bars ask
# for 'bar.ok' and 'bar.amber', and the held-back row asks for 'held' (in the light it shares the
# Critical red) - same colours in the light, their own colours in the dark.
$script:Palette = [ordered]@{
    # surfaces
    '#FAF6EC' = @{ Light = '#F3F3F3'; Dark = '#202020' }   # window
    '#FFFDF8' = @{ Light = '#FBFBFB'; Dark = '#2B2B2B' }   # cards
    '#E6DFCC' = @{ Light = '#E5E5E5'; Dark = '#3B3B3B' }   # lines and borders
    '#EDE6D5' = @{ Light = '#E3E3E3'; Dark = '#3D3D3D' }   # the empty part of a bar
    '#EFE7D3' = @{ Light = '#EAEAEA'; Dark = '#333333' }   # hover
    '#E6DCC3' = @{ Light = '#E0E0E0'; Dark = '#3A3A3A' }   # pressed
    '#FFF4DC' = @{ Light = '#FFF4DC'; Dark = '#2E2710' }   # the warm "came back" note
    '#EAF5F1' = @{ Light = '#EAF5F1'; Dark = '#133A33' }   # the mint "all done" note
    # text
    '#0F1B1C' = @{ Light = '#1A1A1A'; Dark = '#FFFFFF' }
    '#4B5B5C' = @{ Light = '#484848'; Dark = '#CFCFCF' }
    '#66706F' = @{ Light = '#5E5E5E'; Dark = '#A8A8A8' }
    '#8C9694' = @{ Light = '#8A8A8A'; Dark = '#7D7D7D' }   # trend lines, the notch on a bar, a switch that is off
    '#B9C0BE' = @{ Light = '#C2C2C2'; Dark = '#5C5C5C' }   # an empty legend key
    # meaning: good, watch, serious - brighter in the dark so they still read on it
    '#117A68' = @{ Light = '#117A68'; Dark = '#3DC2A5' }
    '#1FA187' = @{ Light = '#1FA187'; Dark = '#1E9C82' }
    '#9A6700' = @{ Light = '#8A5C00'; Dark = '#E8B04A' }
    '#A83232' = @{ Light = '#A83232'; Dark = '#FF8A80' }
    '#7B1D1D' = @{ Light = '#7B1D1D'; Dark = '#FF6F6F' }
    '#6E695C' = @{ Light = '#666666'; Dark = '#A6A6A6' }
    '#A02020' = @{ Light = '#A02020'; Dark = '#D85550' }
    # bars: their own names, because a bar and a line of text want different things in the dark
    'bar.ok'    = @{ Light = '#117A68'; Dark = '#1E9C82' }
    'bar.amber' = @{ Light = '#FFB627'; Dark = '#B8892C' }
    'held'      = @{ Light = '#7B1D1D'; Dark = '#D85550' }
    # A ring or bar that says "worth a look": the state between calm (bar.ok) and serious ('#A02020').
    # Put through the palette checker with those two, every pair, both modes: colour-blind separation
    # 9.8 / 8.2, normal vision 22.9 / 15.5, and 3:1 on the card. Only one state is ever shown at a time,
    # always beside a word that says the same, so it is a status colour rather than a series; in the dark
    # it sits a touch brighter than the checker's band for series, to stay clear of the red.
    'bar.warn'  = @{ Light = '#C28400'; Dark = '#C9922E' }
    # a session's heat: one hue getting stronger, which in the dark means brighter, not darker
    '#CFAB60' = @{ Light = '#CFAB60'; Dark = '#7A5E22' }
    '#AB7409' = @{ Light = '#AB7409'; Dark = '#C08A1E' }
    '#5E3A03' = @{ Light = '#5E3A03'; Dark = '#F2C26B' }
    # The accent: Quietpane's teal where Windows would put its own accent colour - the main button and
    # the marker beside the page you are on. Dark text on the brighter teal of dark mode, as Windows does.
    'accent.fill'    = @{ Light = '#117A68'; Dark = '#3DC2A5' }
    'accent.hover'   = @{ Light = '#0E6A5A'; Dark = '#55CDB2' }
    'accent.pressed' = @{ Light = '#0B5A4C'; Dark = '#33A88F' }
    'accent.text'    = @{ Light = '#FFFFFF'; Dark = '#101010' }
    # the page you are on, in the navigation pane
    'nav.selected'   = @{ Light = '#E6E6E6'; Dark = '#2D2D2D' }
    # the same in both: the KomodoWorks amber, and the log box, which stays dark like a console
    '#FFB627' = @{ Light = '#FFB627'; Dark = '#FFB627' }
    '#FFC75A' = @{ Light = '#FFC75A'; Dark = '#FFC75A' }
    '#F0A416' = @{ Light = '#F0A416'; Dark = '#F0A416' }
    '#C9C2B0' = @{ Light = '#C9C2B0'; Dark = '#C9C2B0' }
    '#8FA3A0' = @{ Light = '#8FA3A0'; Dark = '#8FA3A0' }
}
# Not $script:Theme: the -Theme parameter lives at script scope too, and would be the same variable.
$script:ActiveTheme = 'Light'
$script:BrushCache = @{}
# Your own settings live in your own store (%LOCALAPPDATA%\Quietpane), never in the shared machine one.
$script:AppearanceFile = Join-Path $info.UserDataRoot 'appearance.txt'

function Get-Brush([string]$Hex) {
    <# The one shared brush for this colour name, in the current theme's colour. #>
    $key = $Hex.ToUpperInvariant()
    if ($key -notmatch '^#') { $key = $Hex.ToLowerInvariant() }
    $b = $script:BrushCache[$key]
    if ($b) { return $b }
    $entry = $script:Palette[$key]
    if (-not $entry) {
        # A colour with no dark partner would stay light on a dark window. The self-test refuses it,
        # so it is caught before anyone sees it; a real run draws it as it always was.
        if ($SelfTest) { throw "Colour $Hex has no entry in the light/dark palette." }
        return (New-Object System.Windows.Media.BrushConverter).ConvertFromString($Hex)
    }
    $b = New-Object System.Windows.Media.SolidColorBrush ([System.Windows.Media.ColorConverter]::ConvertFromString($entry[$script:ActiveTheme]))
    $script:BrushCache[$key] = $b
    return $b
}

function Get-WindowsTheme {
    <# What Windows is set to for apps. Read-only; a PC that says nothing is light, as Windows is by default. #>
    try {
        $v = Get-ItemPropertyValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'AppsUseLightTheme' -ErrorAction Stop
        if ([int]$v -eq 0) { return 'Dark' }
    } catch { }
    return 'Light'
}

function Get-AppearanceChoice {
    <# 'System' unless someone chose Light or Dark in Settings. #>
    $v = Read-QpTextFile -Path $script:AppearanceFile -MaxBytes 64
    if ($v -and $v.Trim() -in 'Light', 'Dark') { return $v.Trim() }
    return 'System'
}

function Resolve-Theme {
    $choice = Get-AppearanceChoice
    if ($choice -eq 'System') { return (Get-WindowsTheme) }
    return $choice
}

function Set-TitleBarTheme {
    <# A dark title bar on a dark window. Windows 10 before 20H1 knew the setting as 19, later ones as 20. #>
    if (-not $script:WpfNative -or -not $window) { return }
    try {
        $hwnd = (New-Object System.Windows.Interop.WindowInteropHelper $window).Handle
        if ($hwnd -eq [IntPtr]::Zero) { return }
        $on = [int]($script:ActiveTheme -eq 'Dark')
        # WPF's copy of the call does not report failure, so the number is chosen by Windows build (20H1 = 18985).
        $attr = if ([Environment]::OSVersion.Version.Build -ge 18985) { 20 } else { 19 }
        $m = $script:WpfNative.GetMethod('_DwmSetWindowAttribute', [Reflection.BindingFlags]'NonPublic, Static')
        [void]$m.Invoke($null, @($hwnd, [Enum]::ToObject($m.GetParameters()[1].ParameterType, $attr), $on, 4))
    } catch { }
}

function Set-WindowColours {
    <#
        The colours the window's own styles ask for by name (Qp_FFFDF8 and so on). These are fresh brushes
        each time rather than the shared ones: WPF freezes a brush once a style has used it, and a frozen
        brush cannot be recoloured. Replacing the entry instead is just as live - everything that asked
        for it by name picks up the new one.
    #>
    if (-not $window) { return }
    foreach ($key in @($script:Palette.Keys)) {
        # '#117A68' is asked for as Qp_117A68, 'accent.fill' as Qp_accent_fill.
        $name = if ($key -match '^#([0-9A-F]{6})$') { $Matches[1] } else { $key -replace '\.', '_' }
        $c = [System.Windows.Media.ColorConverter]::ConvertFromString($script:Palette[$key][$script:ActiveTheme])
        $window.Resources['Qp_' + $name] = [System.Windows.Media.Brush](New-Object System.Windows.Media.SolidColorBrush $c)
    }
}

function Set-Theme([ValidateSet('Light', 'Dark')][string]$Name) {
    <# Recolours every shared brush in place, and the window's own styles. Everything follows, straight away. #>
    $script:ActiveTheme = $Name
    foreach ($key in @($script:BrushCache.Keys)) {
        $entry = $script:Palette[$key]
        $b = $script:BrushCache[$key]
        if ($entry -and -not $b.IsFrozen) { $b.Color = [System.Windows.Media.ColorConverter]::ConvertFromString($entry[$Name]) }
    }
    Set-WindowColours
    Set-TitleBarTheme
}

function Set-AppearanceChoice([ValidateSet('System', 'Light', 'Dark')][string]$Choice) {
    <# The choice in Settings: remembered as one word, and applied straight away. #>
    $script:AppearanceChoice = $Choice
    # A window working for another account keeps the choice until it closes, and writes nothing.
    [void](Write-QpTextFile -Path $script:AppearanceFile -Text $Choice)
    Set-Theme (Resolve-Theme)
}

function Sync-ThemeWithWindows {
    <#
        Following Windows' light or dark setting while the window is open, called from the window's own
        clock. Asked that way rather than through Windows' change notification, because the notification
        arrives on a thread PowerShell cannot safely run on; one registry read a second, on the window's
        own thread, costs nothing and cannot crash. Does nothing when Light or Dark was chosen in Settings.
    #>
    if ($script:AppearanceChoice -ne 'System') { return }
    if (((Get-Date) - $script:ThemeCheckedAt).TotalSeconds -lt 1) { return }
    $script:ThemeCheckedAt = Get-Date
    $wanted = Get-WindowsTheme
    if ($wanted -ne $script:ActiveTheme) { Set-Theme $wanted }
}

$script:AppearanceChoice = Get-AppearanceChoice
$script:ThemeCheckedAt = [datetime]::MinValue
# The self-test is light unless it is asked for dark, so what it measures does not depend on the PC.
if ($Theme) { $script:ActiveTheme = $Theme; $script:AppearanceChoice = $Theme } elseif ($SelfTest) { $script:AppearanceChoice = 'Light' } else { $script:ActiveTheme = Resolve-Theme }

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Quietpane - by KomodoWorks" Width="1200" Height="780" MinWidth="760" MinHeight="480"
        WindowStartupLocation="CenterScreen" Background="{DynamicResource Qp_FAF6EC}" FontFamily="Segoe UI Variable Text, Segoe UI" Foreground="{DynamicResource Qp_0F1B1C}">
  <Window.Resources>
    <SolidColorBrush x:Key="Anchor" Color="#0F1B1C"/>
    <SolidColorBrush x:Key="Accent" Color="#FFB627"/>
    <SolidColorBrush x:Key="Teal" Color="#117A68"/>
    <SolidColorBrush x:Key="Line" Color="#E6DFCC"/>
    <SolidColorBrush x:Key="Card" Color="#FFFDF8"/>

    <!-- Where the keyboard is: a clear teal outline, shown only while you use the keyboard. -->
    <Style x:Key="FocusRing">
      <Setter Property="Control.Template">
        <Setter.Value>
          <ControlTemplate>
            <Rectangle Margin="-4" Stroke="{DynamicResource Qp_117A68}" StrokeThickness="2.5" RadiusX="3" RadiusY="3" SnapsToDevicePixels="True"/>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="FocusRingInset">
      <Setter Property="Control.Template">
        <Setter.Value>
          <ControlTemplate>
            <Rectangle Margin="2" Stroke="{DynamicResource Qp_117A68}" StrokeThickness="2.5" SnapsToDevicePixels="True"/>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <!-- Windows' own tick boxes, round buttons, lists and scroll bars are drawn in fixed light colours, which
         turn into white squares and white-on-white text in the dark. These draw them from the theme instead. -->
    <Style TargetType="CheckBox">
      <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRing}"/>
      <Setter Property="Foreground" Value="{DynamicResource Qp_0F1B1C}"/>
      <Setter Property="Padding" Value="2,0,0,0"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <Grid Background="Transparent">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Border x:Name="Box" Width="18" Height="18" CornerRadius="4" BorderThickness="1.5" SnapsToDevicePixels="True"
                      BorderBrush="{DynamicResource Qp_8C9694}" Background="{DynamicResource Qp_FFFDF8}"
                      VerticalAlignment="{TemplateBinding VerticalContentAlignment}">
                <Grid>
                  <Path x:Name="Tick" Data="M 3,7.5 L 6.5,11 L 12,4" Stroke="{DynamicResource Qp_accent_text}" StrokeThickness="2"
                        StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Visibility="Collapsed"/>
                  <Rectangle x:Name="Dash" Width="8" Height="2" RadiusX="1" RadiusY="1" Fill="{DynamicResource Qp_accent_text}" Visibility="Collapsed"/>
                </Grid>
              </Border>
              <ContentPresenter Grid.Column="1" Margin="{TemplateBinding Padding}" RecognizesAccessKey="True"
                                VerticalAlignment="{TemplateBinding VerticalContentAlignment}" HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Box" Property="BorderBrush" Value="{DynamicResource Qp_4B5B5C}"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Box" Property="Background" Value="{DynamicResource Qp_accent_fill}"/>
                <Setter TargetName="Box" Property="BorderBrush" Value="{DynamicResource Qp_accent_fill}"/>
                <Setter TargetName="Tick" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsChecked" Value="{x:Null}">
                <Setter TargetName="Box" Property="Background" Value="{DynamicResource Qp_accent_fill}"/>
                <Setter TargetName="Box" Property="BorderBrush" Value="{DynamicResource Qp_accent_fill}"/>
                <Setter TargetName="Dash" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="RadioButton">
      <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRing}"/>
      <Setter Property="Foreground" Value="{DynamicResource Qp_0F1B1C}"/>
      <Setter Property="Padding" Value="4,0,0,0"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Grid Background="Transparent">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid Width="18" Height="18" VerticalAlignment="{TemplateBinding VerticalContentAlignment}">
                <Ellipse x:Name="Ring" StrokeThickness="1.5" Stroke="{DynamicResource Qp_8C9694}" Fill="{DynamicResource Qp_FFFDF8}"/>
                <Ellipse x:Name="Dot" Width="8" Height="8" Fill="{DynamicResource Qp_accent_text}" Visibility="Collapsed"/>
              </Grid>
              <ContentPresenter Grid.Column="1" Margin="{TemplateBinding Padding}" RecognizesAccessKey="True"
                                VerticalAlignment="{TemplateBinding VerticalContentAlignment}" HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Ring" Property="Stroke" Value="{DynamicResource Qp_4B5B5C}"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Ring" Property="Fill" Value="{DynamicResource Qp_accent_fill}"/>
                <Setter TargetName="Ring" Property="Stroke" Value="{DynamicResource Qp_accent_fill}"/>
                <Setter TargetName="Dot" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="Expander">
      <Setter Property="Foreground" Value="{DynamicResource Qp_0F1B1C}"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Expander">
            <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}">
              <DockPanel>
                <ToggleButton x:Name="HeaderSite" DockPanel.Dock="Top" Cursor="Hand" FocusVisualStyle="{StaticResource FocusRing}"
                              IsChecked="{Binding IsExpanded, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}"
                              Content="{TemplateBinding Header}" ContentTemplate="{TemplateBinding HeaderTemplate}" Foreground="{TemplateBinding Foreground}">
                  <ToggleButton.Template>
                    <ControlTemplate TargetType="ToggleButton">
                      <Grid Background="Transparent" Margin="0,2">
                        <Grid.ColumnDefinitions><ColumnDefinition Width="24"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                        <TextBlock x:Name="Chevron" Text="&#xE76C;" FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" FontSize="12"
                                   VerticalAlignment="Center" HorizontalAlignment="Left" Margin="2,0,0,0" Foreground="{DynamicResource Qp_4B5B5C}"/>
                        <ContentPresenter Grid.Column="1" VerticalAlignment="Center" RecognizesAccessKey="True"/>
                      </Grid>
                      <ControlTemplate.Triggers>
                        <Trigger Property="IsChecked" Value="True"><Setter TargetName="Chevron" Property="Text" Value="&#xE70D;"/></Trigger>
                        <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Chevron" Property="Foreground" Value="{DynamicResource Qp_117A68}"/></Trigger>
                      </ControlTemplate.Triggers>
                    </ControlTemplate>
                  </ToggleButton.Template>
                </ToggleButton>
                <ContentPresenter x:Name="ExpandSite" Visibility="Collapsed" Margin="{TemplateBinding Padding}" Focusable="False"
                                  HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="{TemplateBinding VerticalContentAlignment}"/>
              </DockPanel>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsExpanded" Value="True"><Setter TargetName="ExpandSite" Property="Visibility" Value="Visible"/></Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="ListBox">
      <Setter Property="Foreground" Value="{DynamicResource Qp_0F1B1C}"/>
      <Setter Property="Background" Value="{DynamicResource Qp_FFFDF8}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource Qp_E6DFCC}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="2"/>
      <Setter Property="ScrollViewer.HorizontalScrollBarVisibility" Value="Disabled"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ListBox">
            <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}"
                    CornerRadius="4" Padding="{TemplateBinding Padding}" SnapsToDevicePixels="True">
              <ScrollViewer Focusable="False"><ItemsPresenter/></ScrollViewer>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="ListBoxItem">
      <Setter Property="Foreground" Value="{DynamicResource Qp_0F1B1C}"/>
      <Setter Property="Padding" Value="10,6"/>
      <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRingInset}"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ListBoxItem">
            <Grid Margin="0,1">
              <Border x:Name="Bd" Background="Transparent" CornerRadius="4" Padding="{TemplateBinding Padding}" SnapsToDevicePixels="True">
                <ContentPresenter VerticalAlignment="Center"/>
              </Border>
              <Border x:Name="Bar" Width="3" Height="16" CornerRadius="1.5" HorizontalAlignment="Left" Background="{DynamicResource Qp_accent_fill}" Visibility="Collapsed"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="{DynamicResource Qp_EFE7D3}"/></Trigger>
              <Trigger Property="IsSelected" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="{DynamicResource Qp_E6DCC3}"/>
                <Setter TargetName="Bar" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.55"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="ComboBox">
      <Setter Property="Foreground" Value="{DynamicResource Qp_0F1B1C}"/>
      <Setter Property="Background" Value="{DynamicResource Qp_FFFDF8}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource Qp_E6DFCC}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="10,5,32,5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRing}"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ComboBox">
            <Grid>
              <ToggleButton Focusable="False" ClickMode="Press" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                            IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}">
                <ToggleButton.Template>
                  <ControlTemplate TargetType="ToggleButton">
                    <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" CornerRadius="4" SnapsToDevicePixels="True">
                      <TextBlock Text="&#xE70D;" FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" FontSize="10" HorizontalAlignment="Right"
                                 VerticalAlignment="Center" Margin="0,0,12,0" Foreground="{DynamicResource Qp_4B5B5C}"/>
                    </Border>
                    <ControlTemplate.Triggers>
                      <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="{DynamicResource Qp_EFE7D3}"/></Trigger>
                    </ControlTemplate.Triggers>
                  </ControlTemplate>
                </ToggleButton.Template>
              </ToggleButton>
              <ContentPresenter IsHitTestVisible="False" Margin="{TemplateBinding Padding}" VerticalAlignment="Center" HorizontalAlignment="Left"
                                Content="{TemplateBinding SelectionBoxItem}" ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}"
                                ContentTemplateSelector="{TemplateBinding ItemTemplateSelector}"/>
              <Popup x:Name="PART_Popup" Placement="Bottom" AllowsTransparency="True" Focusable="False" PopupAnimation="Fade"
                     IsOpen="{Binding IsDropDownOpen, RelativeSource={RelativeSource TemplatedParent}}">
                <Border Margin="0,2,0,0" Padding="2" CornerRadius="4" BorderThickness="1" Background="{DynamicResource Qp_FFFDF8}" BorderBrush="{DynamicResource Qp_E6DFCC}"
                        MinWidth="{Binding ActualWidth, RelativeSource={RelativeSource TemplatedParent}}" MaxHeight="{TemplateBinding MaxDropDownHeight}">
                  <ScrollViewer><ItemsPresenter KeyboardNavigation.DirectionalNavigation="Contained"/></ScrollViewer>
                </Border>
              </Popup>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="ComboBoxItem">
      <Setter Property="Foreground" Value="{DynamicResource Qp_0F1B1C}"/>
      <Setter Property="Padding" Value="10,5"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ComboBoxItem">
            <Border x:Name="Bd" Background="Transparent" CornerRadius="3" Padding="{TemplateBinding Padding}" SnapsToDevicePixels="True">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsSelected" Value="True"><Setter TargetName="Bd" Property="Background" Value="{DynamicResource Qp_E6DCC3}"/></Trigger>
              <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="Bd" Property="Background" Value="{DynamicResource Qp_EFE7D3}"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="TextBox">
      <Setter Property="Foreground" Value="{DynamicResource Qp_0F1B1C}"/>
      <Setter Property="CaretBrush" Value="{DynamicResource Qp_0F1B1C}"/>
    </Style>
    <!-- Thin scroll bars, as in Windows 11: a rounded thumb and nothing else. -->
    <Style x:Key="QpScrollPage" TargetType="RepeatButton">
      <Setter Property="Focusable" Value="False"/>
      <Setter Property="IsTabStop" Value="False"/>
      <Setter Property="Template">
        <Setter.Value><ControlTemplate TargetType="RepeatButton"><Border Background="Transparent"/></ControlTemplate></Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="QpScrollThumb" TargetType="Thumb">
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Thumb">
            <Border x:Name="T" CornerRadius="3" Background="{DynamicResource Qp_8C9694}"/>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="T" Property="Background" Value="{DynamicResource Qp_66706F}"/></Trigger>
              <Trigger Property="IsDragging" Value="True"><Setter TargetName="T" Property="Background" Value="{DynamicResource Qp_4B5B5C}"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="ScrollBar">
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="MinWidth" Value="0"/>
      <Setter Property="Width" Value="12"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Border Background="{TemplateBinding Background}" Padding="3,2">
              <Track x:Name="PART_Track" IsDirectionReversed="True">
                <Track.DecreaseRepeatButton><RepeatButton Style="{StaticResource QpScrollPage}" Command="ScrollBar.PageUpCommand"/></Track.DecreaseRepeatButton>
                <Track.IncreaseRepeatButton><RepeatButton Style="{StaticResource QpScrollPage}" Command="ScrollBar.PageDownCommand"/></Track.IncreaseRepeatButton>
                <Track.Thumb><Thumb Style="{StaticResource QpScrollThumb}"/></Track.Thumb>
              </Track>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
      <Style.Triggers>
        <Trigger Property="Orientation" Value="Horizontal">
          <Setter Property="Width" Value="Auto"/>
          <Setter Property="MinHeight" Value="0"/>
          <Setter Property="Height" Value="12"/>
          <Setter Property="Template">
            <Setter.Value>
              <ControlTemplate TargetType="ScrollBar">
                <Border Background="{TemplateBinding Background}" Padding="2,3">
                  <Track x:Name="PART_Track">
                    <Track.DecreaseRepeatButton><RepeatButton Style="{StaticResource QpScrollPage}" Command="ScrollBar.PageLeftCommand"/></Track.DecreaseRepeatButton>
                    <Track.IncreaseRepeatButton><RepeatButton Style="{StaticResource QpScrollPage}" Command="ScrollBar.PageRightCommand"/></Track.IncreaseRepeatButton>
                    <Track.Thumb><Thumb Style="{StaticResource QpScrollThumb}"/></Track.Thumb>
                  </Track>
                </Border>
              </ControlTemplate>
            </Setter.Value>
          </Setter>
        </Trigger>
      </Style.Triggers>
    </Style>

    <!-- An on/off switch. Only for a setting that takes effect the moment it is flipped; a list you tick
         and then Apply keeps its tick boxes, so a switch never looks as if it has already changed Windows. -->
    <Style x:Key="Switch" TargetType="CheckBox">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRing}"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <Grid Width="44" Height="24" Background="Transparent">
              <Border x:Name="Track" CornerRadius="12" Background="{DynamicResource Qp_8C9694}"/>
              <Ellipse x:Name="Knob" Width="16" Height="16" Fill="{DynamicResource Qp_FFFDF8}" HorizontalAlignment="Left" Margin="4,0,0,0"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Track" Property="Background" Value="{DynamicResource Qp_117A68}"/>
                <Setter TargetName="Knob" Property="HorizontalAlignment" Value="Right"/>
                <Setter TargetName="Knob" Property="Margin" Value="0,0,4,0"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Qp_0F1B1C}"/>
      <Setter Property="Background" Value="{DynamicResource Qp_FFFDF8}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource Qp_E6DFCC}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="14,6"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRing}"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" CornerRadius="4"
                    BorderThickness="{TemplateBinding BorderThickness}" Padding="{TemplateBinding Padding}" SnapsToDevicePixels="True">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
      <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="{DynamicResource Qp_EFE7D3}"/></Trigger>
        <Trigger Property="IsPressed" Value="True"><Setter Property="Background" Value="{DynamicResource Qp_E6DCC3}"/></Trigger>
        <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
      </Style.Triggers>
    </Style>

    <Style x:Key="Primary" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="{DynamicResource Qp_accent_fill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource Qp_accent_fill}"/>
      <Setter Property="Foreground" Value="{DynamicResource Qp_accent_text}"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="{DynamicResource Qp_accent_hover}"/><Setter Property="BorderBrush" Value="{DynamicResource Qp_accent_hover}"/></Trigger>
        <Trigger Property="IsPressed" Value="True"><Setter Property="Background" Value="{DynamicResource Qp_accent_pressed}"/><Setter Property="BorderBrush" Value="{DynamicResource Qp_accent_pressed}"/></Trigger>
      </Style.Triggers>
    </Style>

    <!-- The pages down the left: icons only, and their names slide out over the page while you point at
         them or move into them with the keyboard (Set-NavOpen). Up and Down move between them. -->
    <Style TargetType="TabControl">
      <Setter Property="TabStripPlacement" Value="Left"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="TabControl">
            <Grid KeyboardNavigation.TabNavigation="Local">
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="64"/>
                <ColumnDefinition Width="*"/>
              </Grid.ColumnDefinitions>
              <Border Grid.Column="1" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}"
                      CornerRadius="8,0,0,0" KeyboardNavigation.TabNavigation="Local" KeyboardNavigation.DirectionalNavigation="Contained" KeyboardNavigation.TabIndex="2">
                <ContentPresenter x:Name="PART_SelectedContentHost" ContentSource="SelectedContent"/>
              </Border>
              <Border x:Name="NavPane" Grid.ColumnSpan="2" HorizontalAlignment="Left" Panel.ZIndex="1" Background="{DynamicResource Qp_FAF6EC}"
                      BorderBrush="{DynamicResource Qp_E6DFCC}" BorderThickness="0" CornerRadius="0,8,8,0" KeyboardNavigation.TabIndex="1">
                <StackPanel x:Name="HeaderPanel" IsItemsHost="True" Margin="8,4,8,8" VerticalAlignment="Top" Background="Transparent" KeyboardNavigation.DirectionalNavigation="Cycle"/>
              </Border>
            </Grid>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="TabItem">
      <Setter Property="Foreground" Value="{DynamicResource Qp_0F1B1C}"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="FontSize" Value="13.5"/>
      <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRing}"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="TabItem">
            <Grid Margin="0,1,0,1" MinHeight="36">
              <Border x:Name="Bd" Background="Transparent" CornerRadius="4" Padding="14,8,18,8">
                <ContentPresenter ContentSource="Header" HorizontalAlignment="Left" VerticalAlignment="Center"/>
              </Border>
              <Border x:Name="Marker" Width="3" Height="16" CornerRadius="1.5" HorizontalAlignment="Left" VerticalAlignment="Center"
                      Background="{DynamicResource Qp_accent_fill}" Visibility="Collapsed"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="{DynamicResource Qp_EFE7D3}"/>
              </Trigger>
              <Trigger Property="IsSelected" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="{DynamicResource Qp_nav_selected}"/>
                <Setter TargetName="Marker" Property="Visibility" Value="Visible"/>
                <Setter Property="FontWeight" Value="SemiBold"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style TargetType="Hyperlink">
      <Setter Property="Foreground" Value="{DynamicResource Qp_117A68}"/>
      <Setter Property="TextDecorations" Value="None"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True"><Setter Property="TextDecorations" Value="Underline"/></Trigger>
        <Trigger Property="IsKeyboardFocused" Value="True"><Setter Property="TextDecorations" Value="Underline"/></Trigger>
      </Style.Triggers>
    </Style>
  </Window.Resources>

  <DockPanel>
    <!-- Header -->
    <Border DockPanel.Dock="Top" Padding="16,10,20,8">
      <Grid>
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="Auto"/>
          <ColumnDefinition Width="*"/>
          <ColumnDefinition Width="Auto"/>
        </Grid.ColumnDefinitions>
        <Image x:Name="HeaderLogo" Width="32" Height="32" Margin="0,0,12,0" VerticalAlignment="Center" RenderOptions.BitmapScalingMode="HighQuality"
               AutomationProperties.Name="Quietpane emblem"/>
        <TextBlock Grid.Column="1" VerticalAlignment="Center" Text="Quietpane" Foreground="{DynamicResource Qp_0F1B1C}" FontSize="20" FontWeight="SemiBold"
                   FontFamily="Segoe UI Variable Display, Segoe UI"/>
        <TextBlock x:Name="AdminNote" Grid.Column="2" VerticalAlignment="Center" Foreground="{DynamicResource Qp_9A6700}" FontSize="11.5" FontWeight="SemiBold"
                   Visibility="Collapsed" Text="Admin rights on until you close Quietpane"/>
      </Grid>
    </Border>

    <!-- Action bar -->
    <Border DockPanel.Dock="Bottom" Background="{DynamicResource Qp_FFFDF8}" BorderBrush="{DynamicResource Qp_E6DFCC}" BorderThickness="1" CornerRadius="8"
            Margin="8,6,12,10" Padding="16,10">
      <Grid>
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="*"/>
          <ColumnDefinition Width="Auto"/>
        </Grid.ColumnDefinitions>
        <TextBlock x:Name="StatusLine" VerticalAlignment="Center" Foreground="{DynamicResource Qp_4B5B5C}" TextTrimming="CharacterEllipsis"
                   AutomationProperties.LiveSetting="Polite">
          <Run x:Name="Status" Text="Starting..."/><Run Text="    "/><Hyperlink x:Name="LinkDetails" Foreground="{DynamicResource Qp_117A68}">Show details</Hyperlink>
        </TextBlock>
        <StackPanel x:Name="AdvancedButtons" Grid.Column="1" Orientation="Horizontal">
          <Button x:Name="BtnRecommended" Content="Select recommended" Margin="0,0,8,0"/>
          <Button x:Name="BtnNone" Content="Select none" Margin="0,0,8,0"/>
          <Button x:Name="BtnPreview" Content="Preview (no changes)" Margin="0,0,8,0"/>
          <Button x:Name="BtnApply" Content="Apply selected" Style="{StaticResource Primary}" Padding="20,7"/>
        </StackPanel>
      </Grid>
    </Border>

    <!-- Content -->
    <Grid>
      <Grid.RowDefinitions>
        <RowDefinition Height="*"/>
        <RowDefinition Height="6"/>
        <RowDefinition x:Name="LogRow" Height="0"/>
      </Grid.RowDefinitions>
      <TabControl x:Name="Tabs" Margin="0,4,0,0" Padding="0" Background="Transparent" BorderThickness="0"/>
      <GridSplitter x:Name="LogSplitter" Grid.Row="1" HorizontalAlignment="Stretch" Background="Transparent" Visibility="Collapsed"/>
      <TextBox x:Name="LogBox" Grid.Row="2" Margin="14,0,14,12" IsReadOnly="True" FontFamily="Consolas" FontSize="12"
               AutomationProperties.Name="Details: what Quietpane has done"
               VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto" TextWrapping="NoWrap"
               Background="#0F1B1C" Foreground="#FAF6EC" BorderThickness="0" Padding="10,8"/>
    </Grid>
  </DockPanel>
</Window>
'@

$window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
# The window's own styles ask for their colours by name; give them those names now. (The cast inside
# matters: the resource list takes any object, and without it PowerShell stores its own wrapper around
# the brush, which WPF then refuses as a colour.)
Set-WindowColours
$window.Add_SourceInitialized({ Set-TitleBarTheme })

# Fit the screen it actually opens on. On a small or scaled laptop display a fixed size would push
# the buttons along the bottom out of sight.
try {
    $work = [System.Windows.SystemParameters]::WorkArea
    if ($work.Width -gt 200 -and $window.Width -gt ($work.Width - 40)) { $window.Width = [math]::Max(760, $work.Width - 40) }
    if ($work.Height -gt 200 -and $window.Height -gt ($work.Height - 40)) { $window.Height = [math]::Max(480, $work.Height - 40) }
} catch { }


# Started at sign-in: wait on the taskbar without taking the focus, and do nothing until clicked.
if ($Minimized -and -not $SelfTest) { $window.WindowState = 'Minimized'; $window.ShowActivated = $false }

# A mistake inside the window must never take the whole app down with it: say what happened, write it
# to the details log, and carry on. Nothing on the PC is changed by an error here.
$window.Dispatcher.add_UnhandledException({
    param($sender, $e)
    $e.Handled = $true
    try {
        $ui.LogBox.AppendText(('[{0}] ERROR   {1}' -f (Get-Date -Format 'HH:mm:ss'), $e.Exception.Message) + [Environment]::NewLine)
        Set-Busy $false 'Something went wrong - Quietpane is still running.'
        [void][System.Windows.MessageBox]::Show(
            "Something went wrong inside Quietpane:`n`n$($e.Exception.Message)`n`nThe app is still running and nothing on your PC was changed by this. There is more under `"Show details`" at the bottom.",
            'Quietpane')
        # An error that escaped the window's clock stops it, and with it every job, reading and log line
        # after this one. Stop and start it again (start alone does not bring it back).
        if ($timer -and $timer.IsEnabled) { $timer.Stop(); $timer.Start() }
    } catch { }
})

$ui = @{}
foreach ($n in 'Tabs', 'LogBox', 'Status', 'BtnRecommended', 'BtnNone', 'BtnPreview', 'BtnApply', 'HeaderLogo',
               'LinkDetails', 'AdvancedButtons', 'LogRow', 'LogSplitter', 'StatusLine', 'AdminNote') { $ui[$n] = $window.FindName($n) }
# A window with administrator rights says so, in its title and at the top, for as long as it is open.
$script:TitleBase = if ($script:Elevated -and -not $SelfTest) { 'Quietpane - by KomodoWorks (admin)' } else { 'Quietpane - by KomodoWorks' }
$window.Title = $script:TitleBase
if ($script:Elevated -and -not $SelfTest) { $ui.AdminNote.Visibility = 'Visible' }
# Screen readers hear the status line whenever it changes ("Reading the current state...", "All done").
# It is spoken by name, so the name follows the text.
function Send-StatusToScreenReader {
    try {
        [System.Windows.Automation.AutomationProperties]::SetName($ui.StatusLine, [string]$ui.Status.Text)
        $peer = [System.Windows.Automation.Peers.UIElementAutomationPeer]::CreatePeerForElement($ui.StatusLine)
        if ($peer) { $peer.RaiseAutomationEvent([System.Windows.Automation.Peers.AutomationEvents]::LiveRegionChanged) }
    } catch { }
}
try {
    $statusWatch = [System.ComponentModel.DependencyPropertyDescriptor]::FromProperty([System.Windows.Documents.Run]::TextProperty, [System.Windows.Documents.Run])
    $statusWatch.AddValueChanged($ui.Status, { Send-StatusToScreenReader })
} catch { }
# What the engine does straight from this window (shortcuts, starting at sign-in) goes in the details
# log too. Background jobs have their own log line, set up in Start-Work.
Set-QpLogSink { param($line) try { $ui.LogBox.AppendText($line + [Environment]::NewLine) } catch { } }

$thickConv = New-Object System.Windows.ThicknessConverter
# Invariant: margins are written '0,4,0,6', which a PC set to a decimal comma (German, French, Turkish...)
# would otherwise read as numbers and refuse, so the window could not be built at all.
function Get-Thick([string]$Value) { $thickConv.ConvertFromInvariantString($Value) }

function Set-CardLook($Border, [string]$Padding = '') {
    <# A Windows 11 card: the card colour, a thin line round it, rounded corners. Every card, row and box uses it. #>
    $Border.Background = Get-Brush '#FFFDF8'
    $Border.BorderBrush = Get-Brush '#E6DFCC'
    $Border.BorderThickness = Get-Thick '1'
    $Border.CornerRadius = New-Object System.Windows.CornerRadius 4
    if ($Padding) { $Border.Padding = Get-Thick $Padding }
}

function Get-Bitmap([string]$Path) {
    if (-not (Test-Path $Path)) { return $null }
    $bi = New-Object System.Windows.Media.Imaging.BitmapImage
    $bi.BeginInit()
    $bi.UriSource = New-Object System.Uri($Path)
    $bi.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
    $bi.EndInit()
    $bi.Freeze()
    return $bi
}
$logo = Get-Bitmap $info.LogoPath
if ($logo) { $ui.HeaderLogo.Source = $logo; $window.Icon = $logo }
# The .ico holds every size Windows asks for (title bar, Alt+Tab, taskbar), so each one stays sharp.
try { $window.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create([Uri]$info.IconPath, 'None', 'OnLoad') } catch { }

function New-Text {
    param([string]$Text, [double]$Size = 13, [string]$Weight = 'Normal', [string]$Color = '#0F1B1C', [string]$Margin = '0,0,0,6', [string]$Font = '')
    $tb = New-Object System.Windows.Controls.TextBlock
    $tb.Text = $Text
    $tb.FontSize = $Size
    $tb.TextWrapping = 'Wrap'
    $tb.FontWeight = [System.Windows.FontWeights]::$Weight
    $tb.Foreground = Get-Brush $Color
    $tb.Margin = Get-Thick $Margin
    if ($Font) { $tb.FontFamily = New-Object System.Windows.Media.FontFamily($Font) }
    return $tb
}

function New-Button([string]$Text, [string]$Margin = '0,0,8,0', [switch]$Primary) {
    $b = New-Object System.Windows.Controls.Button
    $b.Content = $Text
    $b.Margin = Get-Thick $Margin
    if ($Primary) { $b.Style = $window.FindResource('Primary') }
    return $b
}

# A small outline icon beside each tab's name, from the icon font built into Windows (Segoe Fluent Icons
# on Windows 11, Segoe MDL2 Assets on 10 - the same code for the same picture in both), so there are no
# image files. The codes are written as numbers to keep this file plain ASCII.
$script:TabIcons = @{ home = 0xE80F; health = 0xE95E; scan = 0xEA18; privacy = 0xE890; vendors = 0xE774
    apps = 0xE71D; customize = 0xE771; cleanup = 0xEDA2; undo = 0xE7A7; about = 0xE713 }
$script:IconFont = New-Object System.Windows.Media.FontFamily('Segoe Fluent Icons, Segoe MDL2 Assets')
$script:TabIconBlocks = New-Object System.Collections.ArrayList
$script:TabWordBlocks = New-Object System.Collections.ArrayList
$script:TabPanels = @{}
# The pane down the left shows only its icons, so the page keeps its room at any width. Pointing at it,
# or moving into it with the keyboard, slides the pages' names out over the page - the page itself never
# moves - and moving away hides them again. Screen readers always have the names.
$script:NavPane = $null
$script:NavOpen = $false
$script:NavShadow = New-Object System.Windows.Media.Effects.DropShadowEffect -Property @{ BlurRadius = 18; ShadowDepth = 0; Opacity = 0.22; Color = [System.Windows.Media.Colors]::Black }
# A short wait before opening, so a pointer passing over on its way somewhere else doesn't flash it open.
$script:NavTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:NavTimer.Interval = [TimeSpan]::FromMilliseconds(150)

function Set-NavOpen([bool]$Open) {
    $script:NavOpen = $Open
    $show = if ($Open) { 'Visible' } else { 'Collapsed' }
    foreach ($w in $script:TabWordBlocks) { if ($w.Visibility -ne $show) { $w.Visibility = $show } }
    $gap = if ($Open) { Get-Thick '0,1,12,0' } else { Get-Thick '0,1,0,0' }
    foreach ($i in $script:TabIconBlocks) { $i.Margin = $gap }
    if ($script:NavPane) {
        $script:NavPane.BorderThickness = if ($Open) { Get-Thick '0,0,1,0' } else { Get-Thick '0' }
        $script:NavPane.Effect = if ($Open) { $script:NavShadow } else { $null }
        # Closed, it is exactly its column: an icon's own measure never spills a fraction over the page.
        $script:NavPane.Width = if ($Open) { [double]::NaN } else { 64 }
    }
}

# WPF counts the page as part of the pane's icon strip (the page belongs to the same tab control), so
# IsMouseOver is true over the whole page. Ask where the pointer really is instead.
function Test-NavPointer {
    $icons = $script:NavPane.Child
    $p = [System.Windows.Input.Mouse]::GetPosition($icons)
    return ($p.X -ge 0 -and $p.Y -ge 0 -and $p.X -le $icons.ActualWidth -and $p.Y -le $icons.ActualHeight)
}

function Initialize-NavPane {
    [void]$ui.Tabs.ApplyTemplate()
    $script:NavPane = $ui.Tabs.Template.FindName('NavPane', $ui.Tabs)
    if (-not $script:NavPane) { return }
    # Only the icons open it, and only the icons and names keep it open: the empty strip below them and the
    # page never do. The pointer leaving the icons and names closes it straight away.
    $icons = $script:NavPane.Child
    $script:NavTimer.Add_Tick({ $script:NavTimer.Stop(); if ((Test-NavPointer)) { Set-NavOpen $true } })
    $icons.Add_MouseEnter({ $script:NavTimer.Start() })
    $icons.Add_MouseLeave({ $script:NavTimer.Stop(); Set-NavOpen $false })
    # Whatever opened it, moving the pointer anywhere but the icons and names closes it, so it can never be
    # left open under a pointer that is over the page.
    $window.Add_PreviewMouseMove({
        if ($script:NavOpen -and -not (Test-NavPointer)) { $script:NavTimer.Stop(); Set-NavOpen $false }
    })
    # Open for the keyboard only when Tab or an arrow key moves into it: a click on a page, or Windows giving
    # the focus back when the window is switched to, also moves the focus here, and neither may open it.
    $script:NavPane.Add_IsKeyboardFocusWithinChanged({
        param($s, $e)
        if ($e.NewValue) {
            $kb = [System.Windows.Input.Keyboard]
            $moved = $kb::IsKeyDown('Tab') -or $kb::IsKeyDown('Up') -or $kb::IsKeyDown('Down') -or $kb::IsKeyDown('Left') -or $kb::IsKeyDown('Right')
            $alt = ($kb::Modifiers -band [System.Windows.Input.ModifierKeys]::Alt) -ne 0
            if ($moved -and -not $alt -and $script:NavPane.IsKeyboardFocusWithin) { Set-NavOpen $true }
        } elseif (-not (Test-NavPointer)) { Set-NavOpen $false }
    })
    Set-NavOpen $false
}

# Kept for the self-tests and snapshots, which lay the window out at a given width: the pane looks the same at any.
function Update-TabIcons([double]$Width) { Set-NavOpen $script:NavOpen }

function New-TabPage {
    param([string]$Header, [string]$Key, [string]$Intro)
    $tab = New-Object System.Windows.Controls.TabItem
    # The icon and the name take their colour and weight from the tab, so the chosen tab's style reaches both.
    $head = New-Object System.Windows.Controls.StackPanel
    $head.Orientation = 'Horizontal'
    if ($script:TabIcons.ContainsKey($Key)) {
        $icon = New-Object System.Windows.Controls.TextBlock
        $icon.Text = [string][char]$script:TabIcons[$Key]
        $icon.FontFamily = $script:IconFont
        $icon.FontSize = 16
        $icon.VerticalAlignment = 'Center'
        $icon.Margin = if ($script:NavOpen) { Get-Thick '0,1,12,0' } else { Get-Thick '0,1,0,0' }
        [void]$head.Children.Add($icon)
        [void]$script:TabIconBlocks.Add($icon)
    }
    $word = New-Object System.Windows.Controls.TextBlock
    $word.Text = $Header
    $word.VerticalAlignment = 'Center'
    if (-not $script:NavOpen) { $word.Visibility = 'Collapsed' }
    [void]$head.Children.Add($word)
    [void]$script:TabWordBlocks.Add($word)
    $tab.Header = $head
    [System.Windows.Automation.AutomationProperties]::SetName($tab, $Header)
    $tab.Tag = $Key
    $sv = New-Object System.Windows.Controls.ScrollViewer
    $sv.VerticalScrollBarVisibility = 'Auto'
    # The page itself can take the keyboard, so arrow keys and Page Down scroll it - and shows it has.
    $sv.FocusVisualStyle = $window.FindResource('FocusRingInset')
    [System.Windows.Automation.AutomationProperties]::SetName($sv, "$Header page")
    $sp = New-Object System.Windows.Controls.StackPanel
    $sp.Margin = Get-Thick '20,8,20,16'
    if ($Key -ne 'home') {
        $title = New-Text $Header 24 'SemiBold' '#0F1B1C' '0,0,0,10' 'Segoe UI Variable Display, Segoe UI'
        if ($Intro) { Set-MoreInfo $title $Intro }
        [void]$sp.Children.Add($title)
    }
    if ($Intro) { Set-MoreInfo $tab $Intro }
    $sv.Content = $sp
    $tab.Content = $sv
    [void]$ui.Tabs.Items.Add($tab)
    $script:TabPanels[$Key] = $sp
    return $sp
}

Initialize-NavPane

function New-GroupHeader([string]$Text) { New-Text $Text 16 'SemiBold' '#0F1B1C' '0,18,0,0' 'Segoe UI Variable Display, Segoe UI' }

function Set-MoreInfo($Element, [string]$Text) {
    <#
        The longer explanation, kept one step away so the window stays calm: it appears when you point
        at the thing or Tab to it, and screen readers read it as the thing's help text.
    #>
    if (-not $Element -or -not $Text) { return }
    $tip = New-Object System.Windows.Controls.TextBlock
    $tip.Text = $Text; $tip.TextWrapping = 'Wrap'; $tip.MaxWidth = 440
    $Element.ToolTip = $tip
    [System.Windows.Controls.ToolTipService]::SetShowDuration($Element, 30000)
    [System.Windows.Automation.AutomationProperties]::SetHelpText($Element, $Text)
}

# Windows' own shield, for anything that needs administrator rights (see Request-Elevation).
$script:ShieldImage = $null
$script:ShieldTip = 'Windows will ask for permission. Quietpane reopens with admin rights and your choices still ticked - nothing happens until you press this again.'
$script:ShieldPrev = @{}
function Get-ShieldImage {
    <# Windows' own shield, from Windows itself - no picture shipped, nothing downloaded. Made once, then shared. #>
    if (-not $script:ShieldImage) {
        try {
            Add-Type -AssemblyName System.Drawing
            $src = [System.Windows.Interop.Imaging]::CreateBitmapSourceFromHIcon([System.Drawing.SystemIcons]::Shield.Handle, [System.Windows.Int32Rect]::Empty,
                [System.Windows.Media.Imaging.BitmapSizeOptions]::FromWidthAndHeight(16, 16))
            $src.Freeze()
            $script:ShieldImage = $src
        } catch { }
    }
    return $script:ShieldImage
}
# ------------------------------------------------------------------ the shared pieces
# One way of showing information on every tab, after the way MSI Center shows its hardware: a ring for
# the two things that work hardest, one big number and one bar for things that fill up, and a plain list
# for everything else - the name on the left, the value on the right, a hairline between. Colour only
# ever says how something stands, and a word beside it always says the same, so nothing depends on
# seeing colour.

$script:GridLength = New-Object System.Windows.GridLengthConverter
# How a reading stands: as words and text (HeatColours), and as a bar or ring (StateBars).
$script:HeatColours = @{ ok = '#117A68'; warn = '#9A6700'; high = '#A83232'; none = '#66706F' }
$script:StateBars = @{ ok = 'bar.ok'; warn = 'bar.warn'; high = '#A02020'; none = 'bar.ok' }

function New-RingArc([double]$Cx, [double]$Cy, [double]$R, [double]$FromDeg, [double]$SweepDeg) {
    <# One arc of a ring, clockwise from $FromDeg (0 is three o'clock, -90 the top). #>
    $a1 = $FromDeg * [Math]::PI / 180.0
    $a2 = ($FromDeg + $SweepDeg) * [Math]::PI / 180.0
    $fig = New-Object System.Windows.Media.PathFigure
    $fig.StartPoint = [System.Windows.Point]::new($Cx + $R * [Math]::Cos($a1), $Cy + $R * [Math]::Sin($a1))
    $arc = New-Object System.Windows.Media.ArcSegment
    $arc.Point = [System.Windows.Point]::new($Cx + $R * [Math]::Cos($a2), $Cy + $R * [Math]::Sin($a2))
    $arc.Size = [System.Windows.Size]::new($R, $R)
    $arc.SweepDirection = 'Clockwise'
    $arc.IsLargeArc = ($SweepDeg -gt 180)
    [void]$fig.Segments.Add($arc)
    $geo = New-Object System.Windows.Media.PathGeometry
    [void]$geo.Figures.Add($fig)
    return $geo
}

function New-ReadingParts([object]$Tile) {
    <#
        The words under a ring or a big number, the same on both: how it stands in plain words, one
        caption, and two lines kept for the moments worth breaking the pattern for.
    #>
    $Tile.Heat = New-Text '' 12.5 'SemiBold' '#117A68' '0,8,0,0'
    $Tile.Caption = New-Text '' 11.5 'Normal' '#66706F' '0,2,0,0'
    $Tile.Extra = New-Text '' 11.5 'Normal' '#66706F' '0,4,0,0'
    $Tile.Extra.Visibility = 'Collapsed'
    $Tile.Delta = New-Text '' 12.5 'SemiBold' '#117A68' '0,4,0,0'
    $Tile.Delta.Visibility = 'Collapsed'
    foreach ($x in $Tile.Heat, $Tile.Caption, $Tile.Extra, $Tile.Delta) { [void]$Tile.Border.Children.Add($x) }
}

function New-Gauge([string]$Title, [double]$Size = 136) {
    <#
        A ring with the number in the middle, for how hard something is working. The ring fills clockwise
        from the top; a small tick on it marks where that reading stops being ordinary.
    #>
    $sp = New-Object System.Windows.Controls.StackPanel
    $sp.Width = 214
    $sp.Margin = Get-Thick '0,0,16,16'
    [void]$sp.Children.Add((New-Text $Title 11.5 'SemiBold' '#4B5B5C' '0,0,0,10'))
    $thick = 12.0
    $r = ($Size - $thick) / 2 - 3
    $c = $Size / 2
    $canvas = New-Object System.Windows.Controls.Canvas
    $canvas.Width = $Size; $canvas.Height = $Size
    $canvas.HorizontalAlignment = 'Left'
    $track = New-Object System.Windows.Shapes.Ellipse
    $track.Width = $r * 2; $track.Height = $r * 2
    $track.Stroke = Get-Brush '#EDE6D5'; $track.StrokeThickness = $thick
    [System.Windows.Controls.Canvas]::SetLeft($track, $c - $r); [System.Windows.Controls.Canvas]::SetTop($track, $c - $r)
    [void]$canvas.Children.Add($track)
    $arc = New-Object System.Windows.Shapes.Path
    $arc.Stroke = Get-Brush $script:StateBars.ok
    $arc.StrokeThickness = $thick
    $arc.StrokeStartLineCap = 'Round'; $arc.StrokeEndLineCap = 'Round'
    [void]$canvas.Children.Add($arc)
    $mark = New-Object System.Windows.Shapes.Line
    $mark.Stroke = Get-Brush '#8C9694'; $mark.StrokeThickness = 2
    $mark.Visibility = 'Collapsed'
    [void]$canvas.Children.Add($mark)
    # The number, shrunk to fit the hole rather than spilling over the ring when it is a word.
    $fit = New-Object System.Windows.Controls.Viewbox
    $fit.StretchDirection = 'DownOnly'
    $fit.Width = ($r - $thick / 2) * 2 - 14
    $fit.Height = 44
    $value = New-Text '...' 30 'SemiBold' '#0F1B1C' '0' 'Segoe UI Variable Display, Segoe UI'
    $value.TextWrapping = 'NoWrap'
    $fit.Child = $value
    [System.Windows.Controls.Canvas]::SetLeft($fit, $c - $fit.Width / 2); [System.Windows.Controls.Canvas]::SetTop($fit, $c - 22)
    [void]$canvas.Children.Add($fit)
    [void]$sp.Children.Add($canvas)
    $tile = [pscustomobject]@{ Border = $sp; Value = $value; Fill = $arc; Mark = $mark; Heat = $null; Caption = $null; Extra = $null
        Delta = $null; TrackWidth = 0; Ring = [pscustomobject]@{ Cx = $c; Cy = $c; R = $r; Thick = $thick }; Canvas = $canvas }
    New-ReadingParts $tile
    return $tile
}

function New-BigNumber([string]$Title, [double]$Width = 214, [switch]$Card) {
    <#
        One big number and one bar, for something that fills up. With -Card it stands on its own in a
        bordered card; without, it sits beside the rings on the Health tab.
    #>
    $sp = New-Object System.Windows.Controls.StackPanel
    $trackWidth = $Width - 14
    [void]$sp.Children.Add((New-Text $Title 11.5 'SemiBold' '#4B5B5C' '0,0,0,4'))
    $value = New-Text '...' 30 'SemiBold' '#0F1B1C' '0,0,0,8' 'Segoe UI Variable Display, Segoe UI'
    [void]$sp.Children.Add($value)
    $track = New-Object System.Windows.Controls.Border
    $track.Height = 10
    $track.Width = $trackWidth
    $track.HorizontalAlignment = 'Left'
    $track.Background = Get-Brush '#EDE6D5'
    $track.CornerRadius = New-Object System.Windows.CornerRadius(5)
    # A grid, so the mark can sit over the fill instead of beside it.
    $lane = New-Object System.Windows.Controls.Grid
    $fill = New-Object System.Windows.Controls.Border
    $fill.Height = 10
    $fill.Width = 0
    $fill.HorizontalAlignment = 'Left'
    $fill.Background = Get-Brush $script:StateBars.ok
    $fill.CornerRadius = New-Object System.Windows.CornerRadius(5)
    [void]$lane.Children.Add($fill)
    $mark = New-Object System.Windows.Controls.Border
    $mark.Width = 2; $mark.Height = 14
    $mark.HorizontalAlignment = 'Left'
    $mark.VerticalAlignment = 'Center'
    $mark.Background = Get-Brush '#8C9694'
    $mark.Visibility = 'Collapsed'
    [void]$lane.Children.Add($mark)
    $track.Child = $lane
    [void]$sp.Children.Add($track)
    $outer = $sp
    if ($Card) {
        $b = New-Object System.Windows.Controls.Border
        $b.Width = $Width + 28
        $b.Padding = Get-Thick '14,12'
        $b.Margin = Get-Thick '0,0,12,12'
        Set-CardLook $b
        $b.Child = $sp
        $outer = $b
    } else {
        $sp.Width = $Width
        $sp.Margin = Get-Thick '0,0,16,16'
    }
    $tile = [pscustomobject]@{ Border = $sp; Outer = $outer; Value = $value; Fill = $fill; Mark = $mark; Heat = $null; Caption = $null
        Extra = $null; Delta = $null; TrackWidth = $trackWidth; Ring = $null }
    New-ReadingParts $tile
    return $tile
}

function New-DetailsBox([string]$Title, [double]$Width = 0) {
    <# A titled list of name-and-value rows. It hides itself while it has no rows to show. #>
    $b = New-Object System.Windows.Controls.Border
    Set-CardLook $b '14,10,14,4'
    $b.Margin = Get-Thick '0,0,0,12'
    if ($Width -gt 0) { $b.Width = $Width }
    $sp = New-Object System.Windows.Controls.StackPanel
    $head = New-Text $Title 14 'SemiBold' '#0F1B1C' '0,0,0,4' 'Segoe UI Variable Display, Segoe UI'
    [void]$sp.Children.Add($head)
    $rows = New-Object System.Windows.Controls.StackPanel
    [void]$sp.Children.Add($rows)
    $b.Child = $sp
    $b.Visibility = 'Collapsed'
    return [pscustomobject]@{ Border = $b; Title = $head; Rows = $rows }
}

function Add-DetailRow {
    <#
        One row: the name on the left, the value on the right, a hairline above it. A value that could
        not be read is left out, or - with -ShowMissing, where its absence is worth knowing - says
        "not shared". It is never drawn as a zero, which would look like an answer. -Ratio adds a small
        bar before the value; -Tone colours the value when it is worth a look (warn) or serious (high).
    #>
    param($Box, [string]$Label, $Value, $Ratio = $null, [string]$Tone = '', [string]$Tip = '', [switch]$ShowMissing)
    if ($null -eq $Value -or "$Value".Trim() -eq '') {
        if (-not $ShowMissing) { return $null }
        $Value = 'not shared'; $Tone = 'none'; $Ratio = $null
    }
    $row = New-Object System.Windows.Controls.Border
    $row.Padding = Get-Thick '0,7,0,7'
    if ($Box.Rows.Children.Count) { $row.BorderBrush = Get-Brush '#E6DFCC'; $row.BorderThickness = Get-Thick '0,1,0,0' }
    $grid = New-Object System.Windows.Controls.Grid
    foreach ($w in 'Auto', '*') { $cd = New-Object System.Windows.Controls.ColumnDefinition; $cd.Width = $script:GridLength.ConvertFromInvariantString($w); [void]$grid.ColumnDefinitions.Add($cd) }
    $name = New-Text $Label 12.5 'Normal' '#4B5B5C' '0,0,16,0'
    $name.TextWrapping = 'NoWrap'
    $name.VerticalAlignment = 'Center'
    [void]$grid.Children.Add($name)
    $right = New-Object System.Windows.Controls.StackPanel
    $right.Orientation = 'Horizontal'
    $right.HorizontalAlignment = 'Right'
    [System.Windows.Controls.Grid]::SetColumn($right, 1)
    if ($null -ne $Ratio) {
        $r = [math]::Min(1.0, [math]::Max(0.0, [double]$Ratio))
        $track = New-Object System.Windows.Controls.Border
        $track.Width = 64; $track.Height = 6
        $track.Margin = Get-Thick '0,0,10,0'
        $track.VerticalAlignment = 'Center'
        $track.Background = Get-Brush '#EDE6D5'
        $track.CornerRadius = New-Object System.Windows.CornerRadius(3)
        $bar = New-Object System.Windows.Controls.Border
        $bar.Height = 6
        $bar.Width = [math]::Max(3, [math]::Round(64 * $r))
        $bar.HorizontalAlignment = 'Left'
        $bar.CornerRadius = New-Object System.Windows.CornerRadius(3)
        $bar.Background = Get-Brush $script:StateBars[$(if ($Tone -in 'warn', 'high') { $Tone } else { 'ok' })]
        $track.Child = $bar
        [void]$right.Children.Add($track)
    }
    $valueColour = switch ($Tone) { 'warn' { $script:HeatColours.warn } 'high' { $script:HeatColours.high } 'none' { '#66706F' } 'good' { '#117A68' } default { '#0F1B1C' } }
    $val = New-Text ([string]$Value) 12.5 $(if ($Tone -in 'warn', 'high') { 'SemiBold' } else { 'Normal' }) $valueColour '0'
    $val.TextAlignment = 'Right'
    $val.VerticalAlignment = 'Center'
    [void]$right.Children.Add($val)
    [void]$grid.Children.Add($right)
    $row.Child = $grid
    # Read out as one thing: "Temperature: 47 degrees - cool".
    [System.Windows.Automation.AutomationProperties]::SetName($row, ('{0}: {1}' -f $Label, $Value))
    if ($Tip) { Set-MoreInfo $row $Tip }
    [void]$Box.Rows.Children.Add($row)
    $Box.Border.Visibility = 'Visible'
    return $val
}

function Add-DetailHeading($Box, [string]$Text) {
    <# A sub-heading inside a box, for a PC with two graphics cards: each card's rows sit under its name. #>
    $t = New-Text $Text 12.5 'SemiBold' '#0F1B1C' $(if ($Box.Rows.Children.Count) { '0,10,0,0' } else { '0,2,0,0' })
    $t.TextTrimming = 'CharacterEllipsis'
    $t.TextWrapping = 'NoWrap'
    [void]$Box.Rows.Children.Add($t)
    $Box.Border.Visibility = 'Visible'
}

function Clear-DetailsBox($Box) {
    $Box.Rows.Children.Clear()
    $Box.Border.Visibility = 'Collapsed'
}

function Get-DetailsText($Box) {
    <# A box's rows as plain text, "name: value | name: value" - what a screen reader hears, and what the self-test reads. #>
    @(foreach ($row in $Box.Rows.Children) {
        if ($row -is [System.Windows.Controls.TextBlock]) { '[' + $row.Text + ']' }
        else { [System.Windows.Automation.AutomationProperties]::GetName($row) }
    }) -join ' | '
}

function New-Switch([string]$Name) {
    <# An on/off switch, named for screen readers. Only for a setting that takes effect the moment it is flipped. #>
    $cb = New-Object System.Windows.Controls.CheckBox
    $cb.Style = $window.FindResource('Switch')
    $cb.VerticalAlignment = 'Center'
    [System.Windows.Automation.AutomationProperties]::SetName($cb, $Name)
    return $cb
}

function New-SettingRow([string]$Label, [string]$Note, $Control, [int]$Icon = 0) {
    <#
        One setting, as a Windows Settings card: an icon if it has one, what it is (and a short note), and
        the switch or choice on the right.
    #>
    $row = New-Object System.Windows.Controls.Border
    Set-CardLook $row '16,10,16,10'
    $row.Margin = Get-Thick '0,0,0,4'
    $grid = New-Object System.Windows.Controls.Grid
    foreach ($w in 'Auto', '*', 'Auto') { $cd = New-Object System.Windows.Controls.ColumnDefinition; $cd.Width = $script:GridLength.ConvertFromInvariantString($w); [void]$grid.ColumnDefinitions.Add($cd) }
    if ($Icon) {
        $glyph = New-Object System.Windows.Controls.TextBlock
        $glyph.Text = [string][char]$Icon
        $glyph.FontFamily = $script:IconFont
        $glyph.FontSize = 18
        $glyph.Foreground = Get-Brush '#0F1B1C'
        $glyph.VerticalAlignment = 'Center'
        $glyph.Margin = Get-Thick '0,0,16,0'
        [void]$grid.Children.Add($glyph)
    }
    $left = New-Object System.Windows.Controls.StackPanel
    $left.VerticalAlignment = 'Center'
    $left.Margin = Get-Thick '0,0,20,0'
    [System.Windows.Controls.Grid]::SetColumn($left, 1)
    $name = New-Text $Label 13.5 'SemiBold' '#0F1B1C' '0'
    [void]$left.Children.Add($name)
    $noteBlock = New-Text $Note 12 'Normal' '#66706F' '0,2,0,0'
    if (-not $Note) { $noteBlock.Visibility = 'Collapsed' }
    [void]$left.Children.Add($noteBlock)
    [void]$grid.Children.Add($left)
    if ($Control) {
        [System.Windows.Controls.Grid]::SetColumn($Control, 2)
        $Control.VerticalAlignment = 'Center'
        [void]$grid.Children.Add($Control)
    }
    $row.Child = $grid
    return [pscustomobject]@{ Border = $row; Label = $name; Note = $noteBlock; Control = $Control }
}

# At a glance: the top of each list tab, one short box summing up the sections below it - a count, and
# a bar where "how much of it" is the point. Filled in by the same code that fills the sections.
$script:GlanceBoxes = @{}
$script:Glance = @{}
$script:GlanceOrder = @{
    privacy = 'addons', 'devices', 'settings'
    vendors = 'brands', 'open'
    apps    = 'startup', 'remove'
    customize = 'set'
    cleanup = 'drive', 'leftovers'
    undo    = 'points', 'newest'
}
function New-GlanceBox([string]$Tab) {
    $box = New-DetailsBox 'At a glance'
    $box.Border.Margin = Get-Thick '0,4,0,12'
    $script:GlanceBoxes[$Tab] = $box
    $script:Glance[$Tab] = @{}
    return $box.Border
}
function Set-Glance([string]$Tab, [string]$Key, [string]$Label, $Value, $Ratio = $null, [string]$Tone = '', [string]$Tip = '') {
    <# One line of a tab's summary, then the box drawn again in its set order. A value of $null leaves the line out. #>
    if (-not $script:GlanceBoxes.ContainsKey($Tab)) { return }
    $script:Glance[$Tab][$Key] = [pscustomobject]@{ Label = $Label; Value = $Value; Ratio = $Ratio; Tone = $Tone; Tip = $Tip }
    $box = $script:GlanceBoxes[$Tab]
    Clear-DetailsBox $box
    foreach ($k in $script:GlanceOrder[$Tab]) {
        $g = $script:Glance[$Tab][$k]
        if ($g) { [void](Add-DetailRow $box $g.Label $g.Value -Ratio $g.Ratio -Tone $g.Tone -Tip $g.Tip) }
    }
}

$script:Options = @{}
foreach ($k in 'privacy', 'devices', 'extensions', 'vendors', 'apps', 'startup', 'customize', 'cleanup') { $script:Options[$k] = New-Object System.Collections.ArrayList }

function Add-Option {
    <#
        One tick box. -Short is the few words shown under it; the full -Description then waits one hover
        away. Without -Short, the description is shown as it is. -Compact shows the name alone, and
        everything else one hover away - except a -Short that is a warning or (-ShortIsStatus) says how
        the item stands, which always stays in view.
    #>
    param($Panel, [string]$Key, [string]$Id, [string]$Title, [string]$Description, [bool]$Recommended, [string]$Short = '', [switch]$Compact, [switch]$ShortIsStatus)
    $cb = New-Object System.Windows.Controls.CheckBox
    $cb.Tag = $Id
    $cb.VerticalContentAlignment = 'Center'
    $label = New-Text $Title 13.5 'SemiBold' '#0F1B1C' '2,0,0,0'
    $cb.Content = $label
    # Keep the Apply button's count honest as things are ticked and unticked.
    $cb.Add_Checked({ Update-TickCount })
    $cb.Add_Unchecked({ Update-TickCount })
    # One card per choice, as in Windows Settings, so a long list reads as a list rather than a page.
    $row = New-Object System.Windows.Controls.Border
    Set-CardLook $row '14,9,14,9'
    $row.Margin = Get-Thick '0,0,0,4'
    $rowStack = New-Object System.Windows.Controls.StackPanel
    [void]$rowStack.Children.Add($cb)
    $row.Child = $rowStack
    [void]$Panel.Children.Add($row)
    $warning = $Short -match '^Warning'
    $shown = if ($Compact) { if ($warning -or $ShortIsStatus) { $Short } else { '' } } elseif ($Short) { $Short } else { $Description }
    if ($shown) {
        $desc = New-Text $shown 12.5 'Normal' $(if ($warning) { '#9A6700' } else { '#66706F' }) '22,2,0,0'
        [void]$rowStack.Children.Add($desc)
        if ($Short -and $Description -and $Description -ne $Short) { Set-MoreInfo $cb $Description; Set-MoreInfo $desc $Description }
    }
    if ($Compact -and -not $shown) {
        $more = if ($Short -and $Description -and -not $Description.Contains($Short)) { "$Short $Description" } elseif ($Description) { $Description } else { $Short }
        if ($more) { Set-MoreInfo $cb $more }
    }
    [void]$script:Options[$Key].Add([pscustomobject]@{ Id = $Id; CheckBox = $cb; Recommended = $Recommended; Label = $label; Title = $Title; Status = 'Unknown'; NeedsAdmin = $false })
}

# ------------------------------------------------------------------ tabs
# 0. Home - the one-click screen for everyone
$homePanel = New-TabPage 'Home' 'home' ''
$homeTitle = New-Text 'Make this PC yours again.' 28 'SemiBold' '#0F1B1C' '0,4,0,18' 'Segoe UI Variable Display, Segoe UI'
Set-MoreInfo $homeTitle 'Review this PC, then Preview or Apply. Reversible changes can be undone.'
[void]$homePanel.Children.Add($homeTitle)

function New-Card([string]$Title) {
    $b = New-Object System.Windows.Controls.Border
    # Narrow enough that all five cards stay on one row even when a scrollbar appears.
    $b.Width = 186
    $b.MinHeight = 96
    $b.Padding = Get-Thick '14,12'
    $b.Margin = Get-Thick '0,0,12,12'
    Set-CardLook $b
    $sp = New-Object System.Windows.Controls.StackPanel
    [void]$sp.Children.Add((New-Text $Title 11.5 'SemiBold' '#4B5B5C' '0,0,0,6'))
    # The answer big, and one line under it. A longer line is cut short on the card and shown whole when
    # you point at it, so every card is the same height and can be read at a glance.
    $value = New-Text 'Checking...' 25 'SemiBold' '#0F1B1C' '0,0,0,4' 'Segoe UI Variable Display, Segoe UI'
    $value.TextWrapping = 'NoWrap'
    $fitValue = New-Object System.Windows.Controls.Viewbox
    $fitValue.StretchDirection = 'DownOnly'
    $fitValue.HorizontalAlignment = 'Left'
    $fitValue.MaxWidth = 158
    $caption = New-Text '' 12 'Normal' '#4B5B5C' '0'
    $caption.TextWrapping = 'NoWrap'
    $caption.TextTrimming = 'CharacterEllipsis'
    $tipBinding = New-Object System.Windows.Data.Binding('Text')
    $tipBinding.RelativeSource = New-Object System.Windows.Data.RelativeSource([System.Windows.Data.RelativeSourceMode]::Self)
    [void]$caption.SetBinding([System.Windows.FrameworkElement]::ToolTipProperty, $tipBinding)
    $fitValue.Child = $value
    [void]$sp.Children.Add($fitValue)
    [void]$sp.Children.Add($caption)
    $b.Child = $sp
    return [pscustomobject]@{ Border = $b; Value = $value; Caption = $caption }
}
$cards = New-Object System.Windows.Controls.WrapPanel
$script:CardTracking = New-Card 'TRACKING & ADS'
$script:CardApps     = New-Card 'UNNEEDED APPS'
$script:CardSpace    = New-Card 'SPACE TO FREE UP'
$script:CardBrands   = New-Card 'HARDWARE & BRANDS'
$script:CardAdware   = New-Card 'ADWARE CHECK'
foreach ($c in $script:CardTracking, $script:CardApps, $script:CardSpace, $script:CardBrands, $script:CardAdware) { [void]$cards.Children.Add($c.Border) }
$script:CardAdware.Value.Text = 'Not checked yet'
$script:CardAdware.Caption.Text = 'About 2 minutes'
Set-MoreInfo $script:CardAdware.Border 'The check takes about 2 minutes and changes nothing.'
[void]$homePanel.Children.Add($cards)

# Things that switched themselves back on since last time - usually a Windows or driver update.
$script:BackPanel = New-Object System.Windows.Controls.Border
$script:BackPanel.Visibility = 'Collapsed'
$script:BackPanel.Margin = Get-Thick '0,0,12,12'
$script:BackPanel.Padding = Get-Thick '16,12'
$script:BackPanel.Background = Get-Brush '#FFF4DC'
$script:BackPanel.BorderBrush = Get-Brush '#FFB627'
$script:BackPanel.BorderThickness = Get-Thick '4,0,0,0'
$backStack = New-Object System.Windows.Controls.StackPanel
$script:BackTitle = New-Text '' 17 'SemiBold' '#0F1B1C' '0,0,0,4' 'Segoe UI Variable Display, Segoe UI'
$script:BackText = New-Text '' 13.5 'Normal' '#0F1B1C' '0,0,0,4'
$script:BackList = New-Text '' 12.5 'Normal' '#4B5B5C' '0,0,0,10'
$backButtons = New-Object System.Windows.Controls.WrapPanel
$btnPutBack = New-Button 'Switch them off again' -Primary
$btnThatWasMe = New-Button 'That was me - leave them'
foreach ($b in $btnPutBack, $btnThatWasMe) { $b.Margin = Get-Thick '0,0,10,0'; [void]$backButtons.Children.Add($b) }
foreach ($x in $script:BackTitle, $script:BackText, $script:BackList, $backButtons) { [void]$backStack.Children.Add($x) }
$script:BackPanel.Child = $backStack
[void]$homePanel.Children.Add($script:BackPanel)

# A newer Quietpane that you have already downloaded. Shown only when there is one; one line, two buttons.
$script:UpdatePanel = New-Object System.Windows.Controls.Border
$script:UpdatePanel.Visibility = 'Collapsed'
$script:UpdatePanel.Margin = Get-Thick '0,0,12,12'
$script:UpdatePanel.Padding = Get-Thick '16,10'
$script:UpdatePanel.Background = Get-Brush '#EAF5F1'
$script:UpdatePanel.BorderBrush = Get-Brush '#117A68'
$script:UpdatePanel.BorderThickness = Get-Thick '4,0,0,0'
$updateRow = New-Object System.Windows.Controls.WrapPanel
$script:UpdateText = New-Text '' 13.5 'SemiBold' '#0F1B1C' '0,0,16,0'
$script:UpdateText.VerticalAlignment = 'Center'
$btnUpdateNow = New-Button 'Install it' -Primary
$btnUpdateLater = New-Button 'Not now'
foreach ($b in $btnUpdateNow, $btnUpdateLater) { $b.Margin = Get-Thick '0,0,10,0' }
foreach ($x in $script:UpdateText, $btnUpdateNow, $btnUpdateLater) { [void]$updateRow.Children.Add($x) }
$script:UpdatePanel.Child = $updateRow
Set-MoreInfo $script:UpdateText 'Found in your Downloads folder. Quietpane never goes online to look - this is a file you downloaded.'
[void]$homePanel.Children.Add($script:UpdatePanel)

# Two jobs, two sets of colour. Words are read close up and need contrast against the cream behind
# them, so the text set is the darker one; a bar is a big block and only has to be told apart from the
# other bars. Both were put through the palette checker rather than chosen by eye: the bar pair clears
# the colour-blindness separation it asks for (deutan 9.8, normal 25.5) and every text colour clears
# 4.5:1 on this background. The house green is a little grey for a chart colour by that checker's
# reckoning, and it stays anyway - it is the product's own colour, and no tile depends on it alone.
$script:BarColours = @{ ok = 'bar.ok'; high = '#A02020' }
$meters = New-Object System.Windows.Controls.WrapPanel
$script:MeterSpace = New-BigNumber 'SPACE ON THIS PC' 380 -Card
$script:MeterSpace.Heat.Visibility = 'Collapsed'
[void]$meters.Children.Add($script:MeterSpace.Outer)

[void]$homePanel.Children.Add($meters)
$script:TotalsText = New-Text '' 13 'Normal' '#117A68' '2,0,0,10'
$script:TotalsText.Visibility = 'Collapsed'
[void]$homePanel.Children.Add($script:TotalsText)

$homeButtons = New-Object System.Windows.Controls.WrapPanel
$homeButtons.Margin = Get-Thick '0,6,0,0'
$btnOneClick = New-Button 'Quiet my PC now' -Primary
$btnOneClick.FontSize = 18
$btnOneClick.Padding = Get-Thick '36,14'
$btnOneClick.Margin = Get-Thick '0,0,12,8'
$btnHomeScan = New-Button 'Check for adware'
$btnHomeScan.FontSize = 15
$btnHomeScan.Padding = Get-Thick '22,14'
$btnHomeScan.Margin = Get-Thick '0,0,12,8'
# Only opens Personalize, so it changes nothing and stays usable while something runs.
$btnHomeDebloat = New-Button 'Debloat your Windows'
$btnHomeDebloat.FontSize = 15
$btnHomeDebloat.Padding = Get-Thick '22,14'
$btnHomeDebloat.Margin = Get-Thick '0,0,12,8'
[void]$homeButtons.Children.Add($btnOneClick)
[void]$homeButtons.Children.Add($btnHomeScan)
[void]$homeButtons.Children.Add($btnHomeDebloat)
[void]$homePanel.Children.Add($homeButtons)
Set-MoreInfo $btnOneClick 'You''ll see every change before it happens. Settings can be undone, cleaned-up files go to your Recycle Bin, and removed apps can be reinstalled from the Microsoft Store.'
Set-MoreInfo $btnHomeDebloat 'Opens Personalize: choose how the taskbar, Start, File Explorer and Copilot look and behave. Nothing changes until you press Apply.'
Set-MoreInfo $btnHomeScan 'A good start, not a guarantee: no single tool can promise a PC is clean. If your PC still feels wrong, also run a full antivirus scan.'

$script:ResultPanel = New-Object System.Windows.Controls.Border
$script:ResultPanel.Visibility = 'Collapsed'
$script:ResultPanel.Margin = Get-Thick '0,18,0,0'
$script:ResultPanel.Padding = Get-Thick '18,14'
$script:ResultPanel.Background = Get-Brush '#EAF5F1'
$script:ResultPanel.BorderBrush = Get-Brush '#117A68'
$script:ResultPanel.BorderThickness = Get-Thick '4,0,0,0'
$resultStack = New-Object System.Windows.Controls.StackPanel
$script:ResultTitle = New-Text '' 22 'SemiBold' '#117A68' '0,0,0,6' 'Segoe UI Variable Display, Segoe UI'
$script:ResultText = New-Text '' 14 'Normal' '#0F1B1C' '0,0,0,12'
$resultButtons = New-Object System.Windows.Controls.WrapPanel
$btnRestart = New-Button 'Restart now' -Primary
$btnUndoAll = New-Button 'Undo everything I just did'
$btnShowDetails = New-Button 'Show what changed'
foreach ($b in $btnRestart, $btnUndoAll, $btnShowDetails) { $b.Margin = Get-Thick '0,0,10,4'; [void]$resultButtons.Children.Add($b) }
[void]$resultStack.Children.Add($script:ResultTitle)
[void]$resultStack.Children.Add($script:ResultText)
[void]$resultStack.Children.Add($resultButtons)
$script:ResultPanel.Child = $resultStack
[void]$homePanel.Children.Add($script:ResultPanel)

# The order people read Home in: how things stand, the one button (and what it just did), then space.
# The button stays in view without scrolling.
$homeTop = @($homePanel.Children)[0]
$homePanel.Children.Clear()
$meters.Margin = Get-Thick '0,20,0,0'
foreach ($x in @($homeTop) + @($script:UpdatePanel, $cards, $script:BackPanel, $homeButtons, $script:ResultPanel, $meters, $script:TotalsText)) { [void]$homePanel.Children.Add($x) }

# Every tab's header is made now, so the strip is complete the moment the window appears.
$healthPanel = New-TabPage 'Health' 'health' ''
$scanPanel = New-TabPage 'Safety scan' 'scan' ('Check with Microsoft Defender. Nothing changes until you act.')
$privacyPanel = New-TabPage 'Privacy' 'privacy' ('Review privacy settings and app access.')
$vendorPanel = New-TabPage 'Telemetry' 'vendors' ('')
$appsPanel = New-TabPage 'Apps' 'apps' ('Review startup items and installed apps.')
$customizePanel = New-TabPage 'Personalize' 'customize' ('How Windows looks and behaves. Tick what you want, then Preview or Apply.')
$cleanupPanel = New-TabPage 'Free up space' 'cleanup' ('Choose what to remove. Protected and recent items stay unticked.')
$undoPanel = New-TabPage 'Undo' 'undo' ('Restore an earlier change.')
$aboutPanel = New-TabPage 'Settings' 'about' ''

# On an ordinary start the window appears as soon as Home is ready, and the other tabs are filled in behind
# it - about a second sooner. (Not for the self-test, a start at sign-in or a window opened with admin rights,
# which carry on as before.)
$script:EarlyShown = $false
if (-not $SelfTest -and -not $Minimized -and -not $script:Elevated -and -not $Snapshot) {
    try {
        $window.Show()
        $window.Cursor = [System.Windows.Input.Cursors]::AppStarting
        # Let it paint once before the rest is built.
        $window.Dispatcher.Invoke([Action] { }, [System.Windows.Threading.DispatcherPriority]::ContextIdle)
        $script:EarlyShown = $true
    } catch { }
}

# 1. Health - how hard the PC is working, how warm it is, and how it is holding up, laid out the way
# MSI Center lays out its hardware: the answer in one line, the four readings that change by the second
# on the left, and one plain list of everything else on the right. Nothing here is read unless this tab
# is open. On a narrow window the list drops underneath rather than being squeezed.
# The answer first. Why, one step away: it appears when you point at it, and screen readers read it out.
$verdictRow = New-Object System.Windows.Controls.StackPanel
$verdictRow.Orientation = 'Horizontal'
$verdictRow.Margin = Get-Thick '0,0,0,18'
$script:VerdictDot = New-Object System.Windows.Shapes.Ellipse
$script:VerdictDot.Width = 12; $script:VerdictDot.Height = 12
$script:VerdictDot.VerticalAlignment = 'Center'
$script:VerdictDot.Margin = Get-Thick '0,2,10,0'
$script:VerdictDot.Fill = Get-Brush '#8C9694'
[void]$verdictRow.Children.Add($script:VerdictDot)
$script:VerdictText = New-Text 'Having a look...' 20 'SemiBold' '#0F1B1C' '0' 'Segoe UI Variable Display, Segoe UI'
$script:VerdictText.VerticalAlignment = 'Center'
[void]$verdictRow.Children.Add($script:VerdictText)
[void]$healthPanel.Children.Add($verdictRow)

$healthColumns = New-Object System.Windows.Controls.WrapPanel
$healthLeft = New-Object System.Windows.Controls.StackPanel
$healthLeft.Width = 460
$healthLeft.Margin = Get-Thick '0,0,28,0'
# How hard the two chips are working: rings. What fills up: one big number and a bar each.
$gaugeRow = New-Object System.Windows.Controls.WrapPanel
$script:TileCpu = New-Gauge 'PROCESSOR'
$script:TileGpu = New-Gauge 'GRAPHICS'
$numberRow = New-Object System.Windows.Controls.WrapPanel
$script:TileMemory = New-BigNumber 'MEMORY'
$script:TileDisk = New-BigNumber 'THE DRIVE'
foreach ($t in $script:TileCpu, $script:TileGpu) { [void]$gaugeRow.Children.Add($t.Border) }
foreach ($t in $script:TileMemory, $script:TileDisk) { [void]$numberRow.Children.Add($t.Border) }
[void]$healthLeft.Children.Add($gaugeRow)
[void]$healthLeft.Children.Add($numberRow)
# The memory number carries the "freed just now" note after Quiet my PC now.
$script:MeterMemory = $script:TileMemory
# One list of the programs working the PC hardest, for all four readings at once.
$script:BusyStrip = New-Object System.Windows.Controls.StackPanel
$script:BusyStrip.Margin = Get-Thick '0,0,0,0'
$script:BusyHead = New-Text 'BUSIEST RIGHT NOW' 11.5 'SemiBold' '#4B5B5C' '0,0,0,6'
[void]$script:BusyStrip.Children.Add($script:BusyHead)
$script:BusyRows = New-Object System.Windows.Controls.StackPanel
[void]$script:BusyStrip.Children.Add($script:BusyRows)
Set-MoreInfo $script:BusyStrip 'The programs working your PC hardest this second, counted the way Task Manager counts them. A program near the top of this list while your PC feels slow is the one to look at first. Live, every 2 seconds. Nothing is recorded.'
$script:BusyStrip.Margin = Get-Thick '0,0,0,14'
[void]$healthLeft.Children.Add($script:BusyStrip)

# What a whole session cost, for anyone who wants to know how their PC held up while they worked.
$script:SessionBox = New-Object System.Windows.Controls.Border
Set-CardLook $script:SessionBox '14,12'
$script:SessionBox.Margin = Get-Thick '0,0,12,12'
$sessionStack = New-Object System.Windows.Controls.StackPanel
[void]$sessionStack.Children.Add((New-Text 'THIS SESSION' 11.5 'SemiBold' '#4B5B5C' '0,0,0,6'))
$script:SessionHead = New-Text 'Quietpane can keep an eye on how your PC holds up while you work.' 13.5 'Normal' '#0F1B1C' '0,0,0,2'
[void]$sessionStack.Children.Add($script:SessionHead)
$script:SessionChart = New-Object System.Windows.Controls.StackPanel
[void]$sessionStack.Children.Add($script:SessionChart)
$script:SessionLines = New-Object System.Windows.Controls.StackPanel
$script:SessionLines.Margin = Get-Thick '0,10,0,0'
[void]$sessionStack.Children.Add($script:SessionLines)
$sessionButtons = New-Object System.Windows.Controls.StackPanel
$sessionButtons.Orientation = 'Horizontal'
$sessionButtons.Margin = Get-Thick '0,10,0,0'
$script:BtnSession = New-Button 'Watch this session'
$script:BtnSession.Add_Click({ Switch-SessionWatch })
[void]$sessionButtons.Children.Add($script:BtnSession)
# A session lives in this window and goes when it closes - unless you ask for it on paper.
$script:BtnSessionSave = New-Button 'Save it to my Desktop' '6,0,0,0'
$script:BtnSessionSave.Visibility = 'Collapsed'
Set-MoreInfo $script:BtnSessionSave 'Writes one page to your Desktop that you can keep, open without Quietpane, or send to whoever is asking why the PC is slow. It opens no connections and holds nothing but what was measured here.'
$script:BtnSessionSave.Add_Click({ Save-SessionReport })
[void]$sessionButtons.Children.Add($script:BtnSessionSave)
[void]$sessionStack.Children.Add($sessionButtons)
Set-MoreInfo $script:BtnSession 'It watches only while Quietpane is open, and forgets everything when you close it. Nothing is installed, nothing is scheduled and nothing is written down. It keeps reading while Quietpane is minimised, which is the whole point, and checks about every 10 seconds while you are not looking at this tab.'
$script:SessionBox.Child = $sessionStack
$script:SessionBox.Margin = Get-Thick '0,0,0,12'
[void]$healthLeft.Children.Add($script:SessionBox)
[void]$healthColumns.Children.Add($healthLeft)

# Everything else, as one list in boxes: the name on the left, the value on the right. A box with nothing
# to say - no battery on a desktop, say - is not shown at all.
$healthRight = New-Object System.Windows.Controls.StackPanel
$healthRight.Width = 460
$script:Details = [ordered]@{
    Processor = New-DetailsBox 'Processor'
    Graphics  = New-DetailsBox 'Graphics'
    Memory    = New-DetailsBox 'Memory'
    Drive     = New-DetailsBox 'The drive Windows is on'
    Battery   = New-DetailsBox 'Battery'
    Network   = New-DetailsBox 'Network'
    Power     = New-DetailsBox 'Power and fans'
    ThisPC    = New-DetailsBox 'This PC'
}
foreach ($box in $script:Details.Values) { [void]$healthRight.Children.Add($box.Border) }
[void]$healthColumns.Children.Add($healthRight)
[void]$healthPanel.Children.Add($healthColumns)

# 1. Safety scan - Microsoft Defender's detections plus Quietpane's own checks
Set-MoreInfo $scanPanel.Children[0] 'Odd startup entries, hidden tasks, browser add-ons and tampered programs. Threat names come from Defender; anything Quietpane spots itself is marked as its own check - a warning sign, not proof.'
$scanButtons = New-Object System.Windows.Controls.StackPanel
$scanButtons.Orientation = 'Horizontal'
$scanButtons.Margin = Get-Thick '0,0,0,10'
$btnScan = New-Button 'Check this PC' -Primary
$btnScanDeep = New-Button 'Check and ask Defender to scan'
$btnOpenReport = New-Button 'Open last report'
$btnOpenReport.IsEnabled = $false
# Stop stays enabled while everything else is greyed out - it is the one button a busy app must keep.
$btnStopScan = New-Button 'Stop'
$btnStopScan.Visibility = 'Collapsed'
$btnStopScan.ToolTip = 'Stop looking. Nothing on your PC is changed either way.'
foreach ($b in $btnScan, $btnScanDeep, $btnOpenReport, $btnStopScan) { [void]$scanButtons.Children.Add($b) }
[void]$scanPanel.Children.Add($scanButtons)
$scanSummary = New-Text 'No check yet.' 15 'SemiBold' '#0F1B1C' '0,6,0,6' 'Segoe UI Variable Display, Segoe UI'
[void]$scanPanel.Children.Add($scanSummary)
$script:ScanProgress = New-Text '' 12.5 'Normal' '#4B5B5C' '0,0,0,6'
[void]$scanPanel.Children.Add($script:ScanProgress)

# What happened, in full, once the check has finished: looked at, found, dealt with, what next.
$script:SummaryPanel = New-Object System.Windows.Controls.Border
$script:SummaryPanel.Visibility = 'Collapsed'
$script:SummaryPanel.Background = Get-Brush '#EAF5F1'
$script:SummaryPanel.BorderBrush = Get-Brush '#117A68'
$script:SummaryPanel.BorderThickness = Get-Thick '4,0,0,0'
$script:SummaryPanel.Padding = Get-Thick '16,12'
$script:SummaryPanel.Margin = Get-Thick '0,2,0,12'
$script:SummaryStack = New-Object System.Windows.Controls.StackPanel
$script:SummaryPanel.Child = $script:SummaryStack
[void]$scanPanel.Children.Add($script:SummaryPanel)

# Severity doughnut: colour, label and count, so it never depends on colour alone.
# Each is dark enough for white text on it to pass WCAG AA (Low was a lighter grey that didn't).
$script:SevColours = [ordered]@{ Critical = '#7B1D1D'; High = '#A83232'; Medium = '#9A6700'; Low = '#6E695C'; Info = '#117A68' }
$script:SevMeaning = @{ Critical = 'act now'; High = 'act on it'; Medium = 'worth a look'; Low = 'minor'; Info = 'just so you know' }
$script:SevCounts = [ordered]@{ Critical = 0; High = 0; Medium = 0; Low = 0; Info = 0 }
$script:SevFilter = 'All'
$script:ScanFindings = @()

$script:ChartPanel = New-Object System.Windows.Controls.Border
$script:ChartPanel.Visibility = 'Collapsed'
Set-CardLook $script:ChartPanel '16,14'
$script:ChartPanel.Margin = Get-Thick '0,4,0,12'
$chartRow = New-Object System.Windows.Controls.StackPanel
$chartRow.Orientation = 'Horizontal'
$script:ChartCanvas = New-Object System.Windows.Controls.Canvas
$script:ChartCanvas.Width = 172; $script:ChartCanvas.Height = 172
$script:ChartCanvas.Margin = Get-Thick '0,0,22,0'
[void]$chartRow.Children.Add($script:ChartCanvas)
$script:LegendPanel = New-Object System.Windows.Controls.StackPanel
$script:LegendPanel.VerticalAlignment = 'Center'
$script:LegendPanel.MinWidth = 300
[void]$chartRow.Children.Add($script:LegendPanel)
$script:ChartPanel.Child = $chartRow
[void]$scanPanel.Children.Add($script:ChartPanel)

$script:FindingsPanel = New-Object System.Windows.Controls.StackPanel
[void]$scanPanel.Children.Add($script:FindingsPanel)

# Whatever Quietpane is holding in quarantine, with a way back out.
$script:QuarantineBox = New-Object System.Windows.Controls.Expander
$script:QuarantineBox.Header = New-Text 'In quarantine' 14.5 'SemiBold' '#117A68' '0' 'Segoe UI Variable Display, Segoe UI'
$script:QuarantineBox.Margin = Get-Thick '0,16,0,0'
$script:QuarantineBox.Visibility = 'Collapsed'
$script:QuarantinePanel = New-Object System.Windows.Controls.StackPanel
$script:QuarantinePanel.Margin = Get-Thick '8,6,0,8'
$script:QuarantineBox.Content = $script:QuarantinePanel
[void]$scanPanel.Children.Add($script:QuarantineBox)
[void]$scanPanel.Children.Add((New-Text 'A good start, not a guarantee. If your PC still feels wrong, also run a full antivirus scan.' 12.5 'Normal' '#9A6700' '0,14,0,0'))

# 2. Privacy & telemetry - one collapsed section per group, so nothing shouts at you
function New-Section([string]$Header) {
    $ex = New-Object System.Windows.Controls.Expander
    $ex.Header = New-Text $Header 14.5 'SemiBold' '#0F1B1C' '0' 'Segoe UI Variable Display, Segoe UI'
    $ex.Margin = Get-Thick '0,8,0,0'
    $ex.IsExpanded = $false
    $sp = New-Object System.Windows.Controls.StackPanel
    $sp.Margin = Get-Thick '8,2,0,10'
    $ex.Content = $sp
    return [pscustomobject]@{ Expander = $ex; Content = $sp }
}
[void]$privacyPanel.Children.Add((New-GlanceBox 'privacy'))

# Add-ons see more of your browsing than anything else on this PC, so they come first.
$script:AddonSection = New-Section 'Your browser add-ons'
$script:AddonSection.Expander.IsExpanded = $true
Set-MoreInfo $script:AddonSection.Expander 'What each one is allowed to read. Tick any you don''t want. Read from the browser''s own files: the add-on''s manifest says what it may do, and the browser''s settings say whether it is on. Switching one off is a policy under your own settings telling the browser not to load it - the browser then says an administrator blocked it, which is you, and Undo takes that away again. Close the browser and open it again to see it straight away.'
$script:AddonList = New-Object System.Windows.Controls.StackPanel
[void]$script:AddonList.Children.Add((New-Text 'Looking at your browsers...' 13 'Normal' '#4B5B5C'))
[void]$script:AddonSection.Content.Children.Add($script:AddonList)
[void]$privacyPanel.Children.Add($script:AddonSection.Expander)

$script:DeviceSection = New-Section 'Who used your camera, microphone and location'
Set-MoreInfo $script:DeviceSection.Expander 'Tick an app to switch it off - the same switch as in Settings.'
$script:DeviceList = New-Object System.Windows.Controls.StackPanel
[void]$script:DeviceList.Children.Add((New-Text 'Looking at who used them...' 13 'Normal' '#4B5B5C'))
[void]$script:DeviceSection.Content.Children.Add($script:DeviceList)
[void]$privacyPanel.Children.Add($script:DeviceSection.Expander)

# Live while it is open, and asleep the rest of the time.
$script:NetSection = New-Section 'What''s talking to the internet right now'
Set-MoreInfo $script:NetSection.Expander 'Programs connected right now, and where to. Most of it is normal - updates, syncing, your browser and games all connect - and nothing is blocked. Quietpane makes no connections of its own. This is Windows'' own list, named from the addresses Windows has already looked up; programs that use QUIC (some browsers and games) may not appear, because Windows doesn''t record where those go.'
$script:NetList = New-Object System.Windows.Controls.StackPanel
[void]$script:NetList.Children.Add((New-Text 'Having a look...' 13 'Normal' '#4B5B5C'))
[void]$script:NetSection.Content.Children.Add($script:NetList)
[void]$privacyPanel.Children.Add($script:NetSection.Expander)

# The tab reads in two parts: what is happening on this PC, then the settings you can change.
$privacySettingsHead = New-Text 'Settings you can switch off' 15 'SemiBold' '#0F1B1C' '0,22,0,2' 'Segoe UI Variable Display, Segoe UI'
Set-MoreInfo $privacySettingsHead 'Tick what you want, then Preview or Apply. Point at one to learn more.'
[void]$privacyPanel.Children.Add($privacySettingsHead)

foreach ($g in @((Get-QpCatalog privacy).Items | ForEach-Object { $_.Group } | Select-Object -Unique)) {
    $items = @((Get-QpCatalog privacy).Items | Where-Object { $_.Group -eq $g })
    $sec = New-Section ('{0}   ({1} settings)' -f $g, $items.Count)
    foreach ($item in $items) {
        Add-Option -Panel $sec.Content -Key 'privacy' -Id $item.Id -Title $item.Title -Description $item.Description -Recommended ([bool]$item.Recommended) -Short ([string]$item.Short) -Compact
    }
    [void]$privacyPanel.Children.Add($sec.Expander)
}

# 3. Telemetry - the brand and hardware software that came with this PC
Set-MoreInfo $vendorPanel.Children[0] 'Optional background tools from hardware and PC makers. The laptop maker, the graphics chip, the processor: most PCs arrive with helpers from each, and many quietly report home. Only what is actually on this PC is listed.'
[void]$vendorPanel.Children.Add((New-GlanceBox 'vendors'))
$script:VendorIntro = New-Text 'Having a look at what came with this PC...' 13 'SemiBold' '#0F1B1C' '0,0,0,6'
[void]$vendorPanel.Children.Add($script:VendorIntro)
$script:VendorList = New-Object System.Windows.Controls.StackPanel
[void]$vendorPanel.Children.Add($script:VendorList)

# 4. Apps - what starts when you sign in, and apps you could remove
[void]$appsPanel.Children.Add((New-GlanceBox 'apps'))

$script:StartupSection = New-Section 'Starts when you sign in'
$script:StartupSection.Expander.IsExpanded = $true
Set-MoreInfo $script:StartupSection.Expander 'Switched off the way Task Manager does it - the program still opens when you start it.'
$script:StartupList = New-Object System.Windows.Controls.StackPanel
[void]$script:StartupList.Children.Add((New-Text 'Looking at what starts when you sign in...' 13 'Normal' '#4B5B5C'))
[void]$script:StartupSection.Content.Children.Add($script:StartupList)
[void]$appsPanel.Children.Add($script:StartupSection.Expander)

$script:RemoveSection = New-Section 'Installed apps'
$script:RemoveSection.Expander.IsExpanded = $true
Set-MoreInfo $script:RemoveSection.Expander 'Apps reported by Windows. Nothing is preselected. Quietpane runs only the registered uninstaller. It never deletes an application folder as a substitute for uninstalling it.'
$script:DeprovisionCb = New-Object System.Windows.Controls.CheckBox
$script:DeprovisionCb.Content = New-Text 'Also keep them off new user accounts' 12.5 'Normal' '#0F1B1C' '2,0,0,0'
Set-MoreInfo $script:DeprovisionCb 'Stops removed apps being installed again for anyone who gets a new account on this PC.'
$script:DeprovisionCb.IsChecked = $true
$script:DeprovisionCb.Margin = Get-Thick '0,0,0,8'
$script:DeprovisionCb.Visibility = 'Collapsed'
[void]$script:RemoveSection.Content.Children.Add($script:DeprovisionCb)
$script:AppsList = New-Object System.Windows.Controls.StackPanel
[void]$script:AppsList.Children.Add((New-Text 'Looking for installed apps...' 13 'Normal' '#4B5B5C'))
[void]$script:RemoveSection.Content.Children.Add($script:AppsList)
[void]$appsPanel.Children.Add($script:RemoveSection.Expander)

# 4b. Personalize - the taskbar, Start, File Explorer and the rest, one section per part of Windows.
# Like Privacy, these go through Preview and Apply and into a restore point, so they are tick boxes.
[void]$customizePanel.Children.Add((New-GlanceBox 'customize'))
$script:CustomizeChoice = @{}
foreach ($g in @((Get-QpCatalog customize).Items | ForEach-Object { $_.Group } | Select-Object -Unique)) {
    $items = @((Get-QpCatalog customize).Items | Where-Object { $_.Group -eq $g })
    $sec = New-Section ('{0}   ({1})' -f $g, $items.Count)
    foreach ($item in $items) {
        Add-Option -Panel $sec.Content -Key 'customize' -Id $item.Id -Title $item.Title -Description $item.Description -Recommended ([bool]$item.Recommended) -Short ([string]$item.Short) -Compact
        if ($item.Choice) {
            # One answer to an either/or question: ticking it unticks the other answers.
            $script:CustomizeChoice[[string]$item.Id] = [string]$item.Choice
            $script:Options['customize'][$script:Options['customize'].Count - 1].CheckBox.Add_Checked({
                $mine = $script:CustomizeChoice[[string]$this.Tag]
                foreach ($o in @($script:Options['customize'])) {
                    if (-not [object]::ReferenceEquals($o.CheckBox, $this) -and $script:CustomizeChoice[[string]$o.Id] -eq $mine) { $o.CheckBox.IsChecked = $false }
                }
            })
        }
    }
    [void]$customizePanel.Children.Add($sec.Expander)
}

# 5. Clean-up
[void]$cleanupPanel.Children.Add((New-GlanceBox 'cleanup'))
$script:ProtectedCleanupSection = New-Section 'Protected items'
$script:ProtectedCleanupSection.Expander.IsExpanded = $true
$script:ProtectedCleanupList = New-Object System.Windows.Controls.StackPanel
[void]$script:ProtectedCleanupSection.Content.Children.Add($script:ProtectedCleanupList)
[void]$cleanupPanel.Children.Add($script:ProtectedCleanupSection.Expander)
$script:CleanupGroups = @{}
$script:CleanupGroupOrder = @('Temporary files and crash dumps', 'Application and automation caches', 'Docker storage', 'Windows system storage')
foreach ($groupName in $script:CleanupGroupOrder) {
    $section = New-Section $groupName
    $section.Expander.IsExpanded = $true
    $list = New-Object System.Windows.Controls.StackPanel
    [void]$list.Children.Add((New-Text 'Measuring sizes...' 13 'Normal' '#4B5B5C'))
    [void]$section.Content.Children.Add($list)
    [void]$cleanupPanel.Children.Add($section.Expander)
    $script:CleanupGroups[$groupName] = [pscustomobject]@{ Section = $section; List = $list }
}
$script:CleanupList = $script:CleanupGroups['Temporary files and crash dumps'].List
$script:StorageFindingsById = @{}

# Where the space went: only when asked, because adding up a whole drive takes a few seconds.
$script:SpaceSection = New-Section 'Where your space went'
$script:SpaceSection.Expander.IsExpanded = $true
$script:SpaceSection.Expander.Margin = Get-Thick '0,22,0,0'
Set-MoreInfo $script:SpaceSection.Expander 'Your biggest folders and files. Click a folder to look inside.'
$script:SpaceSection.Content.Margin = Get-Thick '8,8,0,10'
$spaceButtons = New-Object System.Windows.Controls.StackPanel
$spaceButtons.Orientation = 'Horizontal'
$script:SpaceDrive = New-Object System.Windows.Controls.ComboBox
$script:SpaceDrive.Margin = Get-Thick '0,0,8,0'
[System.Windows.Automation.AutomationProperties]::SetName($script:SpaceDrive, 'Drive to look at')
$script:SpaceDrive.MinWidth = 70
foreach ($d in @([IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady })) { [void]$script:SpaceDrive.Items.Add($d.Name) }
$script:SpaceDrive.SelectedItem = @($script:SpaceDrive.Items | Where-Object { $_ -like "$env:SystemDrive*" })[0]
if ($script:SpaceDrive.Items.Count -lt 2) { $script:SpaceDrive.Visibility = 'Collapsed' }
$btnSpaceLook = New-Button 'Look' -Primary
$btnSpaceStop = New-Button 'Stop'
$btnSpaceStop.Visibility = 'Collapsed'
$btnSpaceStop.ToolTip = 'Stop looking. Nothing on your PC is changed either way.'
$btnSpaceBack = New-Button 'Back'
$btnSpaceBack.Visibility = 'Collapsed'
foreach ($b in $script:SpaceDrive, $btnSpaceLook, $btnSpaceStop, $btnSpaceBack) { [void]$spaceButtons.Children.Add($b) }
[void]$script:SpaceSection.Content.Children.Add($spaceButtons)
$script:SpaceStatus = New-Text '' 12.5 'Normal' '#4B5B5C' '0,8,0,0'
$script:SpaceCrumb = New-Text '' 14 'SemiBold' '#0F1B1C' '0,10,0,2'
$script:SpaceBanner = New-Text '' 12.5 'Normal' '#117A68' '0,0,0,4'
$script:SpaceRows = New-Object System.Windows.Controls.StackPanel
$script:SpaceFilesHead = New-Text 'Your biggest files' 14 'SemiBold' '#0F1B1C' '0,18,0,0'
$script:SpaceFilesNote = New-Text 'Only files that are yours to move.' 12.5 'Normal' '#4B5B5C' '0,0,0,4'
Set-MoreInfo $script:SpaceFilesHead 'Only files that are yours to move. Big game and program files are in the folders above, each with where to remove it properly.'
$script:SpaceFiles = New-Object System.Windows.Controls.StackPanel
# The easy wins, above the folder list: the room most people can clear without thinking about it.
$script:SpaceWinsHead = New-Text 'Worth clearing first' 14 'SemiBold' '#0F1B1C' '0,16,0,0'
$script:SpaceWinsNote = New-Text 'Go by the date on the file, not by when it was last opened.' 12.5 'Normal' '#4B5B5C' '0,0,0,2'
Set-MoreInfo $script:SpaceWinsHead 'Go by the date on the file, not by when it was last opened. Windows does note when a file was last opened, but anything that reads it updates that too - your antivirus, Windows Search, a backup - so on most PCs every file looks as though it was opened this morning. Quietpane goes by the date written on the file instead.'
$script:SpaceWins = New-Object System.Windows.Controls.StackPanel
foreach ($e in $script:SpaceStatus, $script:SpaceWinsHead, $script:SpaceWinsNote, $script:SpaceWins, $script:SpaceCrumb, $script:SpaceBanner, $script:SpaceRows, $script:SpaceFilesHead, $script:SpaceFilesNote, $script:SpaceFiles) { [void]$script:SpaceSection.Content.Children.Add($e) }
foreach ($e in $script:SpaceWinsHead, $script:SpaceWinsNote, $script:SpaceCrumb, $script:SpaceBanner, $script:SpaceFilesHead, $script:SpaceFilesNote) { $e.Visibility = 'Collapsed' }
[void]$cleanupPanel.Children.Add($script:SpaceSection.Expander)

# 6. Undo
Set-MoreInfo $undoPanel.Children[0] 'Settings go back exactly as they were. Cleaned-up files are waiting in your Recycle Bin, and removed apps come back from the Microsoft Store.'
[void]$undoPanel.Children.Add((New-GlanceBox 'undo'))
$script:UndoList = New-Object System.Windows.Controls.ListBox
$script:UndoList.MinHeight = 160
[System.Windows.Automation.AutomationProperties]::SetName($script:UndoList, 'Restore points, newest first')
$script:UndoList.Margin = Get-Thick '0,6,0,8'
$script:UndoList.BorderBrush = Get-Brush '#E6DFCC'
[void]$undoPanel.Children.Add($script:UndoList)
$undoButtons = New-Object System.Windows.Controls.StackPanel
$undoButtons.Orientation = 'Horizontal'
$btnUndo = New-Button 'Undo selected restore point' -Primary
$btnUndoRefresh = New-Button 'Refresh list'
[void]$undoButtons.Children.Add($btnUndo)
[void]$undoButtons.Children.Add($btnUndoRefresh)
# Changes made with administrator rights are kept in the locked machine store, which an ordinary window
# never opens - not even to count them. This button is always here, and asks for the rights to look.
$script:BtnMachineUndo = New-Button 'Changes made with admin rights' '8,0,0,0'
$script:BtnMachineUndo.Visibility = $(if ($script:Elevated) { 'Collapsed' } else { 'Visible' })
$script:BtnMachineUndo.Add_Click({ [void](Request-Elevation 'undo' 'undo') })
[void]$undoButtons.Children.Add($script:BtnMachineUndo)
[void]$undoPanel.Children.Add($undoButtons)

# 7. Settings - how Quietpane looks and starts, updates, our promise, and who made it. Laid out like a
# settings page: what each setting is on the left, its switch or choice on the right, a hairline between.
# A switch is used only where flipping it changes things there and then; it shows "on" only once that
# has worked. The version and the small print sit at the bottom.

function New-ChoiceRow([string]$Group, [string]$Label, [object[]]$Choices, [string]$Current, [scriptblock]$OnPick) {
    <# A row of round buttons for one choice. Applies the moment one is picked. Returns the buttons by value. #>
    $row = New-Object System.Windows.Controls.StackPanel
    $row.Orientation = 'Horizontal'
    $buttons = @{}
    foreach ($opt in $Choices) {
        $rb = New-Object System.Windows.Controls.RadioButton
        $rb.GroupName = $Group
        $rb.Content = New-Text $opt[1] 13 'Normal' '#0F1B1C' '2,0,0,0'
        $rb.Margin = Get-Thick '16,0,0,0'
        $rb.VerticalContentAlignment = 'Center'
        $rb.Tag = $opt[0]
        $rb.FocusVisualStyle = $window.FindResource('FocusRing')
        [System.Windows.Automation.AutomationProperties]::SetName($rb, $Label + ': ' + $opt[1])
        $rb.IsChecked = ($Current -eq $opt[0])
        $rb.Add_Checked($OnPick)
        $buttons[$opt[0]] = $rb
        [void]$row.Children.Add($rb)
    }
    return [pscustomobject]@{ Panel = $row; Buttons = $buttons }
}

# Light or dark: follows Windows unless someone would rather it didn't.
$appear = New-ChoiceRow 'Appearance' 'Appearance' @(@('System', 'Match Windows'), @('Light', 'Light'), @('Dark', 'Dark')) $script:AppearanceChoice {
    param($s) if ($s.Tag -ne $script:AppearanceChoice) { Set-AppearanceChoice $s.Tag } }
$script:AppearButtons = $appear.Buttons
$appearRow = New-SettingRow 'Appearance' '' $appear.Panel 0xE790
Set-MoreInfo $appearRow.Label 'Match Windows follows Settings > Personalisation > Colours, and changes with it while Quietpane is open. Light or Dark stays put whatever Windows does.'
[void]$aboutPanel.Children.Add($appearRow.Border)

# Celsius or Fahrenheit, for every temperature Quietpane shows.
$deg = [char]0x00B0
$temp = New-ChoiceRow 'Temperature' 'Temperatures' @(@('C', "${deg}C"), @('F', "${deg}F")) (Get-QpTempUnit) { param($s) Set-TemperatureChoice $s.Tag }
$script:TempButtons = $temp.Buttons
$tempRow = New-SettingRow 'Temperatures' '' $temp.Panel 0xE9CA
[void]$aboutPanel.Children.Add($tempRow.Border)

# Folders a person never wants a storage action to touch. Keep the saved paths visible rather than
# hiding them in a drop-down, so success is obvious and a folder can be removed deliberately.
$protectedPanel = New-Object System.Windows.Controls.StackPanel
$protectedPanel.MinWidth = 500
$script:ProtectedFolderStatus = New-Text '' 12.5 'SemiBold' '#117A68' '0,0,0,5'
$script:ProtectedFolderList = New-Object System.Windows.Controls.ListBox
$script:ProtectedFolderList.MinWidth = 500
$script:ProtectedFolderList.MaxHeight = 130
$script:ProtectedFolderList.Margin = Get-Thick '0,0,0,7'
[System.Windows.Automation.AutomationProperties]::SetName($script:ProtectedFolderList, 'Folders protected from cleanup')
$protectedButtons = New-Object System.Windows.Controls.StackPanel
$protectedButtons.Orientation = 'Horizontal'
$btnProtectFiles = New-Button 'Add files'
$btnProtectAdd = New-Button 'Add folder' '8,0,0,0'
$btnProtectRemove = New-Button 'Remove selected' '8,0,0,0'
function Update-ProtectedFolderList {
    $paths = @(Get-QpProtectedPaths)
    $script:ProtectedFolderList.Items.Clear()
    foreach ($p in $paths) { [void]$script:ProtectedFolderList.Items.Add($p) }
    if ($paths.Count) {
        $script:ProtectedFolderList.SelectedIndex = 0
        $script:ProtectedFolderList.Visibility = 'Visible'
        $script:ProtectedFolderStatus.Text = if ($paths.Count -eq 1) { '1 item protected' } else { "$($paths.Count) items protected" }
        $btnProtectRemove.IsEnabled = $true
    } else {
        $script:ProtectedFolderList.Visibility = 'Collapsed'
        $script:ProtectedFolderStatus.Text = 'No protected items'
        $btnProtectRemove.IsEnabled = $false
    }
}
function Add-ProtectedItems([string[]]$NewPaths) {
    $before = @(Get-QpProtectedPaths)
    $combined = @($before + @($NewPaths | Where-Object { $_ }) | Sort-Object -Unique)
    if (-not (Set-QpProtectedPaths -Paths $combined)) { throw 'The protected list could not be saved.' }
    Update-ProtectedFolderList
    $added = $combined.Count - $before.Count
    $ui.Status.Text = if ($added -eq 1) { '1 protected item added.' } else { "$added protected items added." }
    Update-StateAfterChange
}
$btnProtectFiles.Add_Click({
    try {
        $pick = New-Object Microsoft.Win32.OpenFileDialog
        $pick.Title = 'Choose files Quietpane must never clean'
        $pick.Multiselect = $true
        $pick.CheckFileExists = $true
        if ($pick.ShowDialog($window)) { Add-ProtectedItems @($pick.FileNames) }
    } catch { [void][System.Windows.MessageBox]::Show("Those files could not be protected:`n`n$($_.Exception.Message)", 'Quietpane') }
})
$btnProtectAdd.Add_Click({
    try {
        Add-Type -AssemblyName System.Windows.Forms
        $pick = New-Object System.Windows.Forms.FolderBrowserDialog
        $pick.Description = 'Choose a folder Quietpane must never clean'
        if ($pick.ShowDialog() -eq 'OK') { Add-ProtectedItems @($pick.SelectedPath) }
        $pick.Dispose()
    } catch { [void][System.Windows.MessageBox]::Show("That folder could not be protected:`n`n$($_.Exception.Message)", 'Quietpane') }
})
$btnProtectRemove.Add_Click({
    $selected = [string]$script:ProtectedFolderList.SelectedItem
    if (-not $selected) { return }
    $paths = @(Get-QpProtectedPaths | Where-Object { $_ -ne $selected })
    if (Set-QpProtectedPaths -Paths $paths) { Update-ProtectedFolderList; $ui.Status.Text = "Protection removed: $selected"; Update-StateAfterChange }
})
[void]$protectedButtons.Children.Add($btnProtectFiles)
[void]$protectedButtons.Children.Add($btnProtectAdd)
[void]$protectedButtons.Children.Add($btnProtectRemove)
[void]$protectedPanel.Children.Add($script:ProtectedFolderStatus)
[void]$protectedPanel.Children.Add($script:ProtectedFolderList)
[void]$protectedPanel.Children.Add($protectedButtons)
Update-ProtectedFolderList
$protectedRow = New-SettingRow 'Protected files and folders' '' $protectedPanel 0xE72E
Set-MoreInfo $protectedRow.Label 'Excluded from cleanup. Projects are protected automatically.'
[void]$aboutPanel.Children.Add($protectedRow.Border)

# Starting when you sign in, and checking once as it does. Both take effect the moment they are flipped.
$script:SignInBox = New-Switch 'Start Quietpane when I sign in'
# Greyed out until Windows has said whether it is on, so it never shows "off" for a setting that is on.
$script:SignInBox.IsEnabled = $false
$script:SignInBox.ToolTip = 'Checking whether this is on...'
[System.Windows.Controls.ToolTipService]::SetShowOnDisabled($script:SignInBox, $true)
function New-ShieldedControl($Control) {
    <# A switch with Windows' shield beside it, for a setting only an administrator can change. The shield goes when this window has the rights. #>
    $sp = New-Object System.Windows.Controls.StackPanel
    $sp.Orientation = 'Horizontal'
    $img = New-Object System.Windows.Controls.Image
    $img.Source = Get-ShieldImage
    $img.Width = 16; $img.Height = 16
    $img.Margin = Get-Thick '0,0,8,0'
    $img.VerticalAlignment = 'Center'
    $img.Visibility = $(if ($script:Elevated) { 'Collapsed' } else { 'Visible' })
    Set-MoreInfo $img $script:ShieldTip
    if (-not $script:Elevated) { [System.Windows.Automation.AutomationProperties]::SetHelpText($Control, $script:ShieldTip) }
    [void]$sp.Children.Add($img)
    [void]$sp.Children.Add($Control)
    return $sp
}
$signInRow = New-SettingRow 'Start at sign-in' '' (New-ShieldedControl $script:SignInBox) 0xE7E8
[void]$aboutPanel.Children.Add($signInRow.Border)
# Only makes sense with the one above, so it sits under it, indented, and waits until that is on.
$script:WatchBox = New-Switch 'Also tell me if Windows switches things back on'
$script:WatchBox.IsEnabled = $false
$script:WatchBox.ToolTip = 'Switch on "Start Quietpane when I sign in" first.'
[System.Windows.Controls.ToolTipService]::SetShowOnDisabled($script:WatchBox, $true)
$watchRow = New-SettingRow 'Tell me if settings come back' '' (New-ShieldedControl $script:WatchBox) 0xEA8F
$watchRow.Border.Margin = Get-Thick '24,0,0,0'
Set-MoreInfo $watchRow.Note 'About a second of work, just after you sign in. If nothing came back, you won''t notice it at all.'
[void]$aboutPanel.Children.Add($watchRow.Border)

# The way to reach Quietpane without hunting for the folder again.
$btnShortcut = New-Button 'Add to Start menu and desktop' '0'
$shortcutRow = New-SettingRow 'Start menu and desktop' '' $btnShortcut 0xE71B
Set-MoreInfo $shortcutRow.Note 'The copy lives in Program Files. To keep Quietpane on the taskbar, right-click it in the Start menu and choose "Pin to taskbar".'
Set-MoreInfo $btnShortcut 'To keep Quietpane on the taskbar afterwards, right-click it in the Start menu and choose "Pin to taskbar".'
[void]$aboutPanel.Children.Add($shortcutRow.Border)

# Updates. Quietpane never goes online to look for one; these are the two ways you can.
$updateButtons = New-Object System.Windows.Controls.StackPanel
$btnLookForUpdate = New-Button 'Look for a newer version' '0,0,0,6'
$btnUpdateFromFile = New-Button 'Install an update from a file...' '0'
foreach ($b in $btnLookForUpdate, $btnUpdateFromFile) { [void]$updateButtons.Children.Add($b) }
$updateRow = New-SettingRow 'Updates' ' ' $updateButtons 0xE895
$script:VersionLine = $updateRow.Note
Set-MoreInfo $btnLookForUpdate 'Opens the Quietpane page on GitHub in your web browser. Quietpane itself never connects to anything.'
Set-MoreInfo $btnUpdateFromFile 'Already downloaded a newer Quietpane.zip? Pick it here and Quietpane installs it for you.'
[void]$aboutPanel.Children.Add($updateRow.Border)
$btnLookForUpdate.Add_Click({ Open-ReleasePage })
$btnUpdateFromFile.Add_Click({
    $dlg = New-Object Microsoft.Win32.OpenFileDialog
    $dlg.Title = 'Pick the Quietpane download'
    $dlg.Filter = 'Quietpane download (*.zip)|*.zip'
    try { $dlg.InitialDirectory = Get-QpDownloadsFolder } catch { }
    if ($dlg.ShowDialog($window)) { Install-QuietpaneUpdate $dlg.FileName }
})
$btnUpdateNow.Add_Click({ if ($script:OfferedUpdate) { Install-QuietpaneUpdate $script:OfferedUpdate.Path } })
$btnUpdateLater.Add_Click({
    # "Not now" means not for this version; a newer one after it is offered again.
    [void](Write-QpTextFile -Path $script:UpdateDismissedFile -Text ([string]$script:OfferedUpdate.Version))
    $script:UpdatePanel.Visibility = 'Collapsed'
})

# Your choices in a file of your own: to tick the same boxes after a reinstall, or on another PC.
# Loading one only ticks boxes - Preview and Apply are still yours to press.
function Get-TickedChoices {
    <# What is ticked now, by list: the ids a choices file keeps. #>
    $c = [ordered]@{}
    foreach ($k in 'privacy', 'customize', 'vendors') { $c[$k] = @($script:Options[$k] | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { [string]$_.Id }) }
    return $c
}
function Set-TicksFromChoices($Read) {
    <#
        Ticks what a choices file names - only boxes really on screen - and unticks the rest of each list
        the file has. Anything else in it is left out and counted. Changes nothing on the PC.
    #>
    if (-not $Read.Ok) { $ui.Status.Text = "That file can't be used: $($Read.Reason). Nothing was ticked."; return }
    $ticked = 0
    $missing = @($Read.Unknown).Count
    foreach ($k in 'privacy', 'customize', 'vendors') {
        if (-not $Read.Choices.Contains($k)) { continue }
        $want = @($Read.Choices[$k])
        $here = @($script:Options[$k] | ForEach-Object { [string]$_.Id })
        foreach ($o in @($script:Options[$k])) {
            $on = $want -ccontains [string]$o.Id
            $o.CheckBox.IsChecked = $on
            if ($on) { $ticked++ }
        }
        $missing += @($want | Where-Object { $here -cnotcontains $_ }).Count
    }
    $note = "Ticked $ticked choice(s) from the file. Press Preview to see what they would change."
    if ($missing) { $note += " $missing in the file aren't on this PC's tabs, so they were left out." }
    $ui.Status.Text = $note
}
function Save-Choices {
    $dlg = New-Object Microsoft.Win32.SaveFileDialog
    $dlg.Title = 'Save what is ticked'
    $dlg.Filter = 'Quietpane choices (*.json)|*.json'
    $dlg.FileName = 'Quietpane choices.json'
    if (-not $dlg.ShowDialog($window)) { return }
    $c = Get-TickedChoices
    $n = @($c.Values | ForEach-Object { $_ }).Count
    if (Save-QpChoices -Path $dlg.FileName -Choices $c) { $ui.Status.Text = "Saved $n ticked choice(s) to $($dlg.FileName)." }
    else { $ui.Status.Text = "Quietpane couldn't save that file." }
}
function Open-Choices {
    $dlg = New-Object Microsoft.Win32.OpenFileDialog
    $dlg.Title = 'Tick choices from a file'
    $dlg.Filter = 'Quietpane choices (*.json)|*.json'
    if (-not $dlg.ShowDialog($window)) { return }
    Set-TicksFromChoices (Read-QpChoices -Path $dlg.FileName)
}
$choiceButtons = New-Object System.Windows.Controls.StackPanel
$btnSaveChoices = New-Button 'Save my ticks to a file...' '0,0,0,6'
$btnLoadChoices = New-Button 'Tick from a file...' '0'
foreach ($b in $btnSaveChoices, $btnLoadChoices) { [void]$choiceButtons.Children.Add($b) }
$choicesRow = New-SettingRow 'Your choices' ' ' $choiceButtons 0xE74E
Set-MoreInfo $btnSaveChoices 'Keeps which Privacy, Personalize and Telemetry boxes are ticked, to tick the same ones later or on another PC. Nothing else goes in the file.'
Set-MoreInfo $btnLoadChoices 'Ticks the boxes a saved file names. Nothing changes until you press Preview or Apply.'
[void]$aboutPanel.Children.Add($choicesRow.Border)
$btnSaveChoices.Add_Click({ Save-Choices })
$btnLoadChoices.Add_Click({ Open-Choices })

# Keep the longer safety explanation available without making it compete with the settings.
$promiseSection = New-Section 'Privacy and safety'
$promise = New-DetailsBox 'Our promise'
$promise.Border.Margin = Get-Thick '0,2,0,4'
foreach ($p in @(
        @('Collects', 'nothing - no accounts, tracking or ads', 'No accounts, analytics, telemetry, crash reports, ads, cookies or tracking of any kind.'),
        @('Connects to', 'nothing - links open only when you click them', 'The app makes no network requests at all.'),
        @('Changes', 'nothing without asking; reversible changes get a restore point', 'Every change is shown first and confirmed. Reversible settings changes go into a restore point you can undo; irreversible actions are labelled before confirmation.'),
        @('Tidying up', 'uses your Recycle Bin', 'Scheduled tasks are switched off, not deleted. Three things can''t be undone - removing an app (the Microsoft Store has it), uninstalling a brand extra, and deleting a threat for good - and the app says so before you confirm.'),
        @('The code', 'plain text you can read - no installer', 'Plain-text PowerShell you can read line by line, plus a few small pieces of C# - for the graphics card''s and the drive''s own readings, adding up folder sizes, and making shortcuts - compiled on your PC as it runs. It only copies itself to Program Files if you add shortcuts or start it when you sign in.'),
        @('Licence', 'free and open source (MIT)', 'MIT License. Not affiliated with Microsoft, NVIDIA, Intel, AMD, Google or any PC maker.'))) {
    [void](Add-DetailRow $promise $p[0] $p[1] -Tip $p[2])
}
[void]$promiseSection.Content.Children.Add($promise.Border)
[void]$aboutPanel.Children.Add($promiseSection.Expander)

$aboutButtons = New-Object System.Windows.Controls.WrapPanel
$aboutButtons.Margin = Get-Thick '0,4,0,8'
$btnSite = New-Button 'Visit KomodoWorks.com' -Primary
$btnMail = New-Button "Email $($info.BrandEmail)"
$btnRepo = New-Button 'Source code on GitHub'
$btnData = New-Button 'Open this app''s data folder'
foreach ($b in $btnSite, $btnMail, $btnRepo, $btnData) { $b.Margin = Get-Thick '0,0,8,8'; [void]$aboutButtons.Children.Add($b) }
[void]$aboutPanel.Children.Add($aboutButtons)

function Get-DocText([string]$File) {
    $p = Join-Path $PSScriptRoot $File
    if (-not (Test-Path $p)) { return "$File was not found next to the app. It is available in the GitHub repository." }
    $t = Get-Content -LiteralPath $p -Raw
    $t = $t -replace '\*\*', '' -replace '(?m)^#{1,6}\s*', '' -replace '\[([^\]]+)\]\(([^)]+)\)', '$1 ($2)' -replace '`', ''
    # A table reads as rows of pipes in plain text, so each row becomes its first cell, then the others
    # one to a line under their column names.
    $out = New-Object System.Collections.Generic.List[string]
    $head = $null
    foreach ($line in ($t -split "`r?`n")) {
        if ($line -notmatch '^\s*\|') { $head = $null; $out.Add($line); continue }
        if ($line -match '^\s*\|[\s:|-]+\|?\s*$') { continue }
        $cells = @($line.Trim().Trim('|') -split '\|' | ForEach-Object { $_.Trim() })
        if (-not $head) { $head = $cells; continue }
        $out.Add($cells[0])
        for ($i = 1; $i -lt $cells.Count; $i++) { $out.Add(('    {0}: {1}' -f $(if ($i -lt $head.Count) { $head[$i] } else { '' }), $cells[$i])) }
        $out.Add('')
    }
    return ($out -join "`r`n").Trim()
}
function New-DocExpander([string]$Header, [string]$File) {
    $ex = New-Object System.Windows.Controls.Expander
    $ex.Header = New-Text $Header 15 'SemiBold' '#117A68' '0' 'Segoe UI Variable Display, Segoe UI'
    $ex.Margin = Get-Thick '0,10,0,0'
    $tb = New-Object System.Windows.Controls.TextBox
    $tb.Text = Get-DocText $File
    $tb.IsReadOnly = $true
    $tb.TextWrapping = 'Wrap'
    $tb.BorderThickness = Get-Thick '0'
    $tb.Background = Get-Brush '#FFFDF8'
    $tb.Padding = Get-Thick '12,10'
    $tb.FontSize = 12.5
    $tb.Margin = Get-Thick '0,6,0,0'
    [System.Windows.Automation.AutomationProperties]::SetName($tb, $Header)
    $ex.Content = $tb
    return $ex
}
$script:PrivacyExpander = New-DocExpander 'Privacy Policy' 'PRIVACY.md'
$script:TermsExpander = New-DocExpander 'Terms of Use' 'TERMS.md'
$script:LicenseExpander = New-DocExpander 'License (MIT)' 'LICENSE'
$script:SecurityExpander = New-DocExpander 'Security & genuine copies' 'SECURITY.md'
foreach ($e in $script:PrivacyExpander, $script:TermsExpander, $script:LicenseExpander, $script:SecurityExpander) { [void]$aboutPanel.Children.Add($e) }

# At the bottom, like any settings page: which version this is, who made it, and the small print.
$aboutFoot = New-Object System.Windows.Controls.StackPanel
$aboutFoot.Margin = Get-Thick '0,26,0,0'
$footHead = New-Object System.Windows.Controls.StackPanel
$footHead.Orientation = 'Horizontal'
if ($logo) {
    $img = New-Object System.Windows.Controls.Image
    $img.Source = $logo; $img.Width = 40; $img.Height = 40; $img.Margin = Get-Thick '0,0,12,0'
    [void]$footHead.Children.Add($img)
}
$footWords = New-Object System.Windows.Controls.StackPanel
$footWords.VerticalAlignment = 'Center'
$script:VersionTitle = New-Text "Version $($info.Version)" 16 'SemiBold' '#9A6700' '0,0,0,2' 'Segoe UI Variable Display, Segoe UI'
[void]$footWords.Children.Add($script:VersionTitle)
[void]$footWords.Children.Add((New-Text 'Developed by KomodoWorks - an independent technology studio in Dublin, Ireland.' 12.5 'Normal' '#4B5B5C' '0'))
[void]$footWords.Children.Add((New-Text 'Free and open source. Nothing is collected, and nothing leaves this PC.' 12.5 'Normal' '#4B5B5C' '0,2,0,0'))
[void]$footHead.Children.Add($footWords)
[void]$aboutFoot.Children.Add($footHead)
$footLinks = New-Object System.Windows.Controls.TextBlock
$footLinks.Margin = Get-Thick '0,10,0,0'
$footLinks.FontSize = 12.5
$footLinks.Foreground = Get-Brush '#4B5B5C'
$footLinks.TextWrapping = 'Wrap'
function Add-FootLink([string]$Text, [scriptblock]$OnClick) {
    if ($footLinks.Inlines.Count) { $footLinks.Inlines.Add((New-Object System.Windows.Documents.Run '   |   ')) }
    $h = New-Object System.Windows.Documents.Hyperlink
    $h.Inlines.Add($Text)
    $h.Foreground = Get-Brush '#117A68'
    $h.Add_Click($OnClick)
    $footLinks.Inlines.Add($h)
}
Add-FootLink 'Privacy' { Show-Doc $script:PrivacyExpander }
Add-FootLink 'Terms' { Show-Doc $script:TermsExpander }
Add-FootLink 'Source' { Open-AsUser $info.RepoUrl }
Add-FootLink 'Licence' { Show-Doc $script:LicenseExpander }
Add-FootLink 'KomodoWorks.com' { Open-AsUser $info.BrandUrl }
Add-FootLink 'Contact' { Open-AsUser "mailto:$($info.BrandEmail)?subject=Quietpane" }
[void]$aboutFoot.Children.Add($footLinks)
[void]$aboutPanel.Children.Add($aboutFoot)

$script:ActionButtons = @($ui.BtnRecommended, $ui.BtnNone, $ui.BtnPreview, $ui.BtnApply, $btnScan, $btnUndo, $btnUndoRefresh, $btnOneClick, $btnHomeScan, $btnUndoAll, $btnRestart, $btnPutBack, $btnThatWasMe, $btnSpaceLook, $btnSpaceBack)

# ------------------------------------------------------------------ links
function Show-Doc($expander) {
    $ui.Tabs.SelectedIndex = $ui.Tabs.Items.Count - 1
    $expander.IsExpanded = $true
    $expander.BringIntoView()
}
function Show-Message([string]$Text) {
    <# A message you have to click away. The self-test keeps it instead of showing it, so it can read it and never waits. #>
    if ($SelfTest) { $script:LastMessage = $Text; return }
    [void][System.Windows.MessageBox]::Show($Text, 'Quietpane')
}

function Set-TemperatureChoice([string]$Unit) {
    <#
        Celsius or Fahrenheit, from Settings: saved as one letter, then every temperature on screen is written
        again at once. If it cannot be saved, the choice goes back and says why - never a choice that did not stick.
    #>
    if ($Unit -eq (Get-QpTempUnit)) { return }
    # A window working for another account writes nothing to anyone's own store: the choice lasts until it closes.
    $ok = if ($SelfTest -or $script:OtherAccount) { Set-QpTempUnit -Unit $Unit -SessionOnly } else { Set-QpTempUnit -Unit $Unit }
    if (-not $ok) {
        $script:TempButtons[(Get-QpTempUnit)].IsChecked = $true
        Show-Message 'That choice could not be saved, so temperatures stay as they were.'
        return
    }
    if ($script:LastReading) { Update-LiveTiles $script:LastReading } else { Update-HealthDetails }
    try { Update-SessionCard } catch { }
}

# The switches react to being flipped, however they are flipped - by mouse, by keyboard, or by a screen
# reader, which flips them without a click. When the window itself moves a switch to show how things are,
# it does so quietly, so that never counts as a person asking for a change.
$script:SwitchSync = $false
function Set-SwitchQuietly($Box, [bool]$Value) {
    $script:SwitchSync = $true
    try { $Box.IsChecked = $Value } finally { $script:SwitchSync = $false }
}

function Update-PlaceControls {
    # The button and the tick box always show how things really are. The one button does both jobs,
    # so there is only ever one thing to click.
    try {
        $s = Test-QpShortcuts
        $btnShortcut.Content = if ($s.StartMenu -or $s.Desktop) { 'Remove from Start menu and desktop' } else { 'Add to Start menu and desktop' }
        $task = Get-QpSignInTask
        $on = [bool]($task -and "$($task.State)" -ne 'Disabled')
        Set-SwitchQuietly $script:SignInBox $on
        $script:SignInBox.IsEnabled = $true
        $script:SignInBox.ToolTip = $null
        $script:WatchBox.IsEnabled = $on
        $script:WatchBox.ToolTip = $(if ($on) { $null } else { 'Switch on "Start Quietpane when I sign in" first.' })
        Set-SwitchQuietly $script:WatchBox ($on -and (Test-QpTaskWatches $task))
    } catch {
        # Windows would not say whether it is on, so the switch can't honestly show either way.
        $script:SignInBox.IsEnabled = $false
        $script:SignInBox.ToolTip = 'Quietpane could not read this setting from Task Scheduler.'
    }
}
# Taken away while this copy is the one open: it goes to the Recycle Bin once the window closes.
$script:RemoveCopyOnClose = $false
function Set-CopyFollowUp($Result) {
    if ($Result.Copy -eq 'Later') { $script:RemoveCopyOnClose = $true }
    elseif ($Result.Ok -and -not $Result.Copy) { $script:RemoveCopyOnClose = $false }   # added again: keep it
}
$btnShortcut.Add_Click({
    if (Test-Busy) { return }
    if (Request-Elevation 'shortcut' 'about') { return }
    $s = Test-QpShortcuts
    try {
        if ($s.StartMenu -or $s.Desktop) {
            $msg = "Remove Quietpane from your Start menu and desktop?`n`nThe shortcuts go to your Recycle Bin."
            if ([System.Windows.MessageBox]::Show($msg, 'Quietpane', 'YesNo', 'Question') -ne 'Yes') { return }
            $r = Remove-QpShortcuts
        } else {
            $r = New-QpShortcuts
        }
        Set-CopyFollowUp $r
        [void][System.Windows.MessageBox]::Show($r.Note, 'Quietpane')
    } catch {
        [void][System.Windows.MessageBox]::Show("That did not work: $($_.Exception.Message)", 'Quietpane')
    }
    Update-PlaceControls
})
# Only a person flipping a switch changes anything, never the window showing how things are (see above).
# A switch shows how things are, never how they are about to be: it goes back to that straight away, and
# only moves once the change has been made and read back.
$script:OnSignInSwitch = {
    if ($script:SwitchSync) { return }
    $want = [bool]$script:SignInBox.IsChecked
    Set-SwitchQuietly $script:SignInBox (-not $want)
    if (Test-Busy) { Update-PlaceControls; return }
    if (Request-Elevation 'signin' 'about') { return }
    try {
        $r = if ($want) { Enable-QpSignInStart } else { Disable-QpSignInStart }
        Set-CopyFollowUp $r
        Update-PlaceControls
        # The switch itself says it worked; only a problem, or something now in the Recycle Bin, needs words.
        if (-not $r.Ok -or $r.Copy -in 'Recycled', 'Later', 'Failed') { Show-Message $r.Note }
        else { $ui.Status.Text = $r.Note }
    } catch {
        Update-PlaceControls
        Show-Message "That did not work: $($_.Exception.Message)"
    }
    Update-PlaceControls
}
$script:SignInBox.Add_Checked($script:OnSignInSwitch)
$script:SignInBox.Add_Unchecked($script:OnSignInSwitch)
$script:OnWatchSwitch = {
    if ($script:SwitchSync) { return }
    $want = [bool]$script:WatchBox.IsChecked
    Set-SwitchQuietly $script:WatchBox (-not $want)
    if (Test-Busy) { Update-PlaceControls; return }
    if (Request-Elevation 'signin' 'about') { return }
    try {
        # The sign-in task carries this choice, so changing it means setting the task up again.
        $r = Enable-QpSignInStart -Watch:$want
        Update-PlaceControls
        if (-not $r.Ok) { Show-Message $r.Note }
        elseif ($want) { $ui.Status.Text = $r.Note }
        else { $ui.Status.Text = 'Quietpane will no longer check when you sign in. It still starts on the taskbar.' }
    } catch {
        Update-PlaceControls
        Show-Message "That did not work: $($_.Exception.Message)"
    }
    Update-PlaceControls
}
$script:WatchBox.Add_Checked($script:OnWatchSwitch)
$script:WatchBox.Add_Unchecked($script:OnWatchSwitch)

$btnSite.Add_Click({ Open-AsUser $info.BrandUrl })
$btnRepo.Add_Click({ Open-AsUser $info.RepoUrl })
$btnMail.Add_Click({ Open-AsUser "mailto:$($info.BrandEmail)?subject=Quietpane" })
$btnData.Add_Click({
    # Your own store. The machine store is locked to administrators and is not opened from here.
    if (Test-Path -LiteralPath $info.UserDataRoot) { Open-AsUser $info.UserDataRoot }
    else { [void][System.Windows.MessageBox]::Show('Nothing saved yet. Restore points show up here after your first change.', 'Quietpane') }
})

# ------------------------------------------------------------------ administrator rights, only when needed
#
# Quietpane opens with your own rights. An action that needs administrator rights carries Windows' own
# shield. Pressing it brings up Windows' permission prompt - nothing of Quietpane's first - and, if you
# say yes, a second Quietpane opens with those rights, on the same tab, with the same things ticked. It
# does nothing by itself: you press the action again there. If you say no, nothing changes and this
# window carries on. The shield is only a sign: the engine decides, on its own, what may be done.


function Get-ButtonLabel($Button) {
    $c = $Button.Content
    if ($c -is [System.Windows.Controls.StackPanel] -and [string]$c.Tag -eq 'shield') { return [string]$c.Children[1].Text }
    return [string]$c
}

function Set-ButtonLabel($Button, [string]$Text) {
    <# A button's words, kept beside its shield if it has one. #>
    $c = $Button.Content
    if ($c -is [System.Windows.Controls.StackPanel] -and [string]$c.Tag -eq 'shield') {
        $c.Children[1].Text = $Text
        [System.Windows.Automation.AutomationProperties]::SetName($Button, $Text)
    } else { $Button.Content = $Text }
}

function Set-ShieldState($Button, [bool]$NeedsAdmin) {
    <#
        Puts Windows' shield beside a button's words while it needs administrator rights this window
        doesn't have, and takes it away when it doesn't. Screen readers hear the same as the tooltip.
    #>
    if (-not $Button) { return }
    $show = $NeedsAdmin -and -not $script:Elevated
    $key = [System.Runtime.CompilerServices.RuntimeHelpers]::GetHashCode($Button)
    $has = ($Button.Content -is [System.Windows.Controls.StackPanel] -and [string]$Button.Content.Tag -eq 'shield')
    if ($show -and -not $has) {
        $text = Get-ButtonLabel $Button
        $sp = New-Object System.Windows.Controls.StackPanel
        $sp.Orientation = 'Horizontal'
        $sp.Tag = 'shield'
        $img = New-Object System.Windows.Controls.Image
        $img.Source = Get-ShieldImage
        $img.Width = 16; $img.Height = 16
        $img.Margin = Get-Thick '0,0,6,0'
        $img.VerticalAlignment = 'Center'
        $tb = New-Object System.Windows.Controls.TextBlock
        $tb.Text = $text
        $tb.VerticalAlignment = 'Center'
        [void]$sp.Children.Add($img)
        [void]$sp.Children.Add($tb)
        $script:ShieldPrev[$key] = @{ Tip = $Button.ToolTip; Help = [System.Windows.Automation.AutomationProperties]::GetHelpText($Button) }
        $Button.Content = $sp
        [System.Windows.Automation.AutomationProperties]::SetName($Button, $text)
        Set-MoreInfo $Button $script:ShieldTip
    } elseif (-not $show -and $has) {
        $text = Get-ButtonLabel $Button
        $Button.Content = $text
        [System.Windows.Automation.AutomationProperties]::SetName($Button, $text)
        $prev = $script:ShieldPrev[$key]
        $Button.ToolTip = $(if ($prev) { $prev.Tip } else { $null })
        [System.Windows.Automation.AutomationProperties]::SetHelpText($Button, $(if ($prev) { [string]$prev.Help } else { '' }))
    }
}

function Test-Shielded($Button) {
    return [bool]($Button -and $Button.Content -is [System.Windows.Controls.StackPanel] -and [string]$Button.Content.Tag -eq 'shield')
}

$script:Policy = @{}
function Test-OptionNeedsAdmin($Option) { return [bool]($Option -and $Option.NeedsAdmin) }

function Get-TickedPairs([string[]]$Lists) {
    <# What is ticked in these lists, as (list, id) pairs - what a window with administrator rights is asked to tick again. #>
    $pairs = @()
    foreach ($k in $Lists) {
        if ($k -eq 'junk') { foreach ($j in @($script:JunkBoxes | Where-Object { $_.CheckBox.IsChecked })) { $pairs += ,@('junk', [string]$j.Key) } }
        elseif ($k -eq 'deprovision') { $pairs += ,@('deprovision', $(if ($script:DeprovisionCb.IsChecked) { '1' } else { '0' })) }
        else { foreach ($o in @($script:Options[$k] | Where-Object { $_.CheckBox.IsChecked })) { $pairs += ,@($k, [string]$o.Id) } }
    }
    return ,$pairs
}

# Apply selected covers every page: these are the lists it reads, wherever you are.
$script:ApplyLists = @('privacy', 'devices', 'extensions', 'customize', 'vendors', 'startup', 'apps', 'cleanup')

function Get-ApplyNeedsAdmin {
    <# Whether pressing Apply, with what is ticked on every page, needs administrator rights. #>
    foreach ($k in $script:ApplyLists) { foreach ($o in @($script:Options[$k])) { if ($o.CheckBox.IsChecked -and $o.NeedsAdmin) { return $true } } }
    if ($script:DeprovisionCb.IsChecked -and @($script:Options['apps'] | Where-Object { $_.CheckBox.IsChecked }).Count) {
        $p = $script:Policy['deprovision']
        if (-not $p -or $p.NeedsAdmin) { return $true }
    }
    return $false
}

function Get-PutBackNeedsAdmin {
    $d = $script:CameBack
    if (-not $d -or -not $d.Count) { return $false }
    if (@($d.Apps).Count) { return $true }   # it keeps them off new accounts too, which is the PC's
    foreach ($x in @($d.Privacy)) { $p = $script:Policy["privacy|$($x.Id)"]; if (-not $p -or $p.NeedsAdmin) { return $true } }
    foreach ($x in @($d.Vendors)) { $p = $script:Policy["vendors|$($x.Id)"]; if (-not $p -or $p.NeedsAdmin) { return $true } }
    foreach ($x in @($d.Startup)) { $p = $script:Policy["startup|$($x.Id)"]; if (-not $p -or $p.NeedsAdmin) { return $true } }
    return $false
}

function Update-Shields {
    <# Every shield, worked out again from what is ticked right now. Called whenever ticks change or the PC is read again. #>
    if ($script:Elevated) { return }
    try {
        Set-ShieldState $ui.BtnApply (Get-ApplyNeedsAdmin)
        Set-ShieldState $btnOneClick $true
        Set-ShieldState $btnPutBack (Get-PutBackNeedsAdmin)
        Set-ShieldState $btnShortcut $true
        Set-ShieldState $script:BtnMachineUndo $true
        Set-ShieldState $script:BtnQuarantineOpen $true
        $junkNeeds = [bool]@($script:JunkBoxes | Where-Object { $_.CheckBox.IsChecked -and $_.NeedsAdmin }).Count
        foreach ($b in @($script:JunkButtons)) { Set-ShieldState $b $junkNeeds }
    } catch { }
}

$script:Handoff = $null
$script:HandoffTimer = $null
$script:HandedOver = $false
$script:HandoffTest = $false   # set by the self-test, which then drives the handoff with pretend windows
# How the second Quietpane is started: Windows' own permission prompt (RunAs), always -File, never a
# command built from text. The self-test swaps in pretend launches, so no prompt ever appears.
$script:LaunchElevated = {
    param([string]$ArgLine)
    Start-Process -FilePath (Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe') -Verb RunAs -ArgumentList $ArgLine -PassThru -ErrorAction Stop
}
function Complete-Handoff {
    <# This window's part is over: the other one is the Quietpane to use now. #>
    $script:HandedOver = $true
    if ($SelfTest) { $script:HandoffClosed = $true } else { $window.Close() }
}
function Request-Elevation {
    <#
        Asks Windows to open Quietpane again with administrator rights, on this tab, with these ticked,
        and with a note saying what to press. Returns $true when the click has been dealt with here (the
        request was made, or refused, or declined) - the caller then does nothing else.

        This window keeps the one-at-a-time mutex while Windows asks. If you say no, or Windows can't
        start it, this window simply carries on. If it starts, this window lets go of the mutex, waits
        for the new window to show itself - and only then closes. If the new one ends without showing,
        this one takes the mutex back and carries on.
    #>
    param([Parameter(Mandatory)][string]$PendingId, [string]$TabKey = '', [object[]]$Ticks = @())
    if ($script:Elevated) { return $false }
    if ($SelfTest -and -not $script:HandoffTest) { $script:LastElevationRequest = [pscustomobject]@{ Pending = $PendingId; Tab = $TabKey; Ticks = @($Ticks) }; return $true }
    if ($script:Handoff) { $ui.Status.Text = 'Already asking Windows for admin rights...'; return $true }
    # This window closes once the new one is open, which would end whatever is still running here.
    if (Test-Busy) { return $true }
    if (-not $TabKey) { $TabKey = [string]$ui.Tabs.SelectedItem.Tag }
    # The copy in Program Files, when it is this very version (only an administrator can change it);
    # otherwise this one.
    $target = $PSCommandPath
    try {
        $pf = (Get-QpShortcutPaths).InstallRoot
        if (-not (Test-QpSamePath $PSScriptRoot $pf) -and (Get-QpAppVersion $pf) -eq $info.Version -and (Test-QpCopyMatches $PSScriptRoot $pf)) { $target = Join-Path $pf 'Quietpane.ps1' }
    } catch { }
    $named = [ordered]@{ ForUser = $script:MySid.Value; Tab = $TabKey; Pending = $PendingId }
    try {
        $packed = ConvertTo-QpTickList @($Ticks)
        if ($packed.Length -gt 24000) { $packed = ''; $ui.LogBox.AppendText('Too many things are ticked to carry over; tick them again in the new window.' + [Environment]::NewLine) }
        if ($packed) { $named['Tick'] = $packed }
        $argLine = ConvertTo-QpArgumentString -Script $target -Named $named -Switches 'Elevated'
    } catch {
        $ui.Status.Text = "Quietpane couldn't ask for admin rights: $($_.Exception.Message) Nothing was changed."
        return $true
    }
    $script:LastArgLine = $argLine
    try {
        $child = & $script:LaunchElevated $argLine
        if (-not $child) { throw 'Windows did not say it had started it.' }
    } catch {
        $e = $_.Exception
        while ($e.InnerException -and -not ($e -is [System.ComponentModel.Win32Exception])) { $e = $e.InnerException }
        if ($e -is [System.ComponentModel.Win32Exception] -and $e.NativeErrorCode -eq 1223) { $ui.Status.Text = 'Nothing was changed.' }
        else { $ui.Status.Text = "Windows couldn't open Quietpane with admin rights ($($e.Message)). Nothing was changed." }
        return $true
    }
    # Started. Let go of the mutex so the new window can take it, and wait for it to show itself.
    $window.IsEnabled = $false
    $ui.Status.Text = 'Opening Quietpane with admin rights...'
    Exit-QuietpaneMutex
    $script:Handoff = @{ Child = $child; Started = Get-Date; Reenabled = $false }
    if (-not $script:HandoffTest) {
        $script:HandoffTimer = New-Object System.Windows.Threading.DispatcherTimer
        $script:HandoffTimer.Interval = [TimeSpan]::FromMilliseconds(250)
        $script:HandoffTimer.Add_Tick({ Watch-Handoff })
        $script:HandoffTimer.Start()
    }
    return $true
}

function Watch-Handoff {
    <#
        Four times a second, on this window's own thread: has the new window shown itself (then this one
        closes), or ended without doing so (then this one takes the mutex back and carries on)? Never
        waits, so nothing can hang on the other window. After a minute this window is usable again,
        and it still closes if the new one shows up later - so there is only ever one to use.
    #>
    $h = $script:Handoff
    if (-not $h) { if ($script:HandoffTimer) { $script:HandoffTimer.Stop() }; return }
    $stop = { if ($script:HandoffTimer) { $script:HandoffTimer.Stop() } }
    $c = $h.Child
    $gone = $false
    try { $gone = $c.HasExited } catch { $gone = $false }
    if (-not $gone) {
        $ready = $false
        try { $c.Refresh(); $ready = ($c.MainWindowHandle -ne [IntPtr]::Zero -and "$($c.MainWindowTitle)" -like 'Quietpane*') } catch { }
        if ($ready) {
            & $stop; $script:Handoff = $null
            Complete-Handoff
            return
        }
        if (-not $h.Reenabled -and ((Get-Date) - $h.Started).TotalSeconds -ge 60) {
            $h.Reenabled = $true
            $window.IsEnabled = $true
            $ui.Status.Text = 'The admin window is taking a long time. You can keep using this one.'
        }
        return
    }
    & $stop; $script:Handoff = $null
    if (Enter-QuietpaneMutex 0) {
        $window.IsEnabled = $true
        $ui.Status.Text = "The admin window didn't open. Nothing was changed."
    } else {
        # Another Quietpane took over in between. That one is the window to use now.
        if (-not $SelfTest) { [void](Show-OtherQuietpane) }
        Complete-Handoff
    }
}

# ---- in the window opened with administrator rights: what was asked for, shown, and nothing more

$script:PendingNotes = @{
    apply        = 'Admin rights on. Your choices are ticked - press Apply selected to go ahead.'
    oneclick     = 'Admin rights on. Press Quiet my PC now to go ahead.'
    undo         = 'Admin rights on. Pick the restore point below and press Undo to go ahead.'
    quarantine   = 'Admin rights on. Run the check again, then choose what to do with it.'
    scan         = 'Admin rights on. Run the check again to see everything.'
    shortcut     = 'Admin rights on. Press the Start menu and desktop button again to go ahead.'
    signin       = 'Admin rights on. Flip the switch again to go ahead.'
    putback      = 'Admin rights on. Press Switch them off again to go ahead.'
    vendorremove = 'Admin rights on. Your choices are ticked - press Remove the ticked extras to go ahead.'
}
$script:PendingTicks = $null

function Show-ElevatedNote {
    <# The mint note at the top of the tab that was asked for. #>
    if (-not $script:Elevated) { return }
    if ($script:ElevatedNote -and $script:ElevatedNote.Parent) { $script:ElevatedNote.Parent.Children.Remove($script:ElevatedNote) }
    $text = if ($script:OtherAccount) {
        "Admin rights on as $(Get-QpAccountName $script:MySid.Value). Only changes to Windows itself can be made here - your own settings stay with your normal Quietpane window."
    } elseif ($script:Asked.Pending) { $script:PendingNotes[$script:Asked.Pending] } else { 'Admin rights on until you close Quietpane.' }
    $note = New-Object System.Windows.Controls.Border
    $note.Background = Get-Brush '#EAF5F1'
    $note.BorderBrush = Get-Brush '#117A68'
    $note.BorderThickness = Get-Thick '4,0,0,0'
    $note.Padding = Get-Thick '14,10'
    $note.Margin = Get-Thick '0,0,0,12'
    $note.Child = New-Text $text 13.5 'SemiBold' '#0F1B1C' '0'
    [System.Windows.Automation.AutomationProperties]::SetName($note, $text)
    $panel = $script:TabPanels[$script:Asked.Tab]
    if ($panel) { $panel.Children.Insert(0, $note) }
    $script:ElevatedNote = $note
}

function Set-PendingTicks {
    <#
        Ticks what the other window had ticked - once, after the first read of the PC, and only choices
        that are really on this tab's lists right now. Anything else is dropped and noted in the details.
    #>
    $p = $script:PendingTicks
    if (-not $p) { return }
    # Free up space starts with only the quick hibernation row, then loads files and Docker on demand.
    # Keep the carried choices until that detailed list exists, or a shielded cleanup would reopen
    # with its selection silently dropped. Self-tests use their complete made-up state synchronously.
    if ($script:Asked.Tab -eq 'cleanup' -and -not $script:DockerStorageLoaded -and -not $SelfTest) { return }
    $script:PendingTicks = $null
    $lists = if ($script:Asked.Pending -eq 'apply') { @($script:ApplyLists) + 'deprovision' } else { @(switch ($script:Asked.Tab) { 'privacy' { 'privacy', 'devices', 'extensions' } 'vendors' { 'vendors', 'junk' } 'apps' { 'startup', 'apps', 'deprovision' } 'customize' { 'customize' } 'cleanup' { 'cleanup' } }) }
    foreach ($k in $lists) {
        if ($k -eq 'junk') { foreach ($j in @($script:JunkBoxes)) { $j.CheckBox.IsChecked = $false } }
        elseif ($k -ne 'deprovision') { foreach ($o in @($script:Options[$k])) { $o.CheckBox.IsChecked = $false } }
    }
    $dropped = [int]$script:Asked.Dropped
    foreach ($pair in @($p)) {
        $hit = $null
        if ($pair.List -eq 'deprovision') { $script:DeprovisionCb.IsChecked = ($pair.Id -eq '1'); continue }
        if ($pair.List -eq 'junk') { $hit = @($script:JunkBoxes | Where-Object { [string]$_.Key -ceq $pair.Id })[0] }
        elseif ($lists -contains $pair.List) { $hit = @($script:Options[$pair.List] | Where-Object { [string]$_.Id -ceq $pair.Id })[0] }
        if ($hit) { $hit.CheckBox.IsChecked = $true } else { $dropped++ }
    }
    if ($dropped) { $ui.LogBox.AppendText(("{0} choice(s) from the other window aren't on screen now, so they were left unticked." -f $dropped) + [Environment]::NewLine) }
    Update-TickCount
}

function Show-BatchSummary($Result) {
    <# What a batch did, counted, for the status line; anything not done also gets a message you have to click away. #>
    $s = @($Result | Where-Object { $_ -and $_.PSObject.Properties['QpSummary'] })[-1]
    if (-not $s) { return }
    $script:PendingStatus = $s.Text
    # The taskbar and File Explorer read some of their settings only when they start.
    if ($s.PSObject.Properties['ExplorerRestart'] -and $s.ExplorerRestart) { $script:PendingStatus += ' Some of it shows after you sign out and back in.' }
    if ($s.Refused -gt 0) {
        $why = @($s.Problems | Select-Object -First 5) -join "`n"
        $msg = "Some of that wasn't done:`n`n$why"
        if ($script:OtherAccount) { $msg = (Get-QpAccountMessage) + "`n`n" + $why }
        Show-Message $msg
    }
}

# ------------------------------------------------------------------ background worker
$script:Sync = [hashtable]::Synchronized(@{ Queue = New-Object 'System.Collections.Concurrent.ConcurrentQueue[string]'; Result = $null; Progress = $null; Cancel = $false })
$script:Job = $null
$script:FirstLoad = $true
$script:LastReport = $null
$script:LastRestorePoint = $null
$script:HomeCounts = $null
$script:LogVisible = $false
$script:ScanRunning = $false
$script:ScanStarted = Get-Date
$script:ScanSeconds = 0
$script:LastScanResult = $null
# What has actually been done to findings since the last check, for the summary at the end.
$script:ActionTally = [ordered]@{ Removed = 0; Quarantined = 0; Recycled = 0; Deleted = 0; Allowed = 0; Failed = 0 }

function Select-Tab([string]$Tag) {
    # Tabs are found by name, not position, so adding a tab never sends a button to the wrong place.
    foreach ($t in $ui.Tabs.Items) { if ([string]$t.Tag -eq $Tag) { $ui.Tabs.SelectedItem = $t; return } }
}

function Update-TickCount {
    <# The Apply button says how much it is about to do, on every page, so nothing is a surprise. #>
    try {
        $n = 0
        foreach ($k in $script:ApplyLists) { $n += @($script:Options[$k] | Where-Object { $_.CheckBox.IsChecked }).Count }
        Set-ButtonLabel $ui.BtnApply $(if ($n -gt 0) { "Apply $n selected" } else { 'Apply selected' })
    } catch { }
    Update-Shields
}

function Update-Buttons {
    $key = [string]$ui.Tabs.SelectedItem.Tag
    $optionTab = $key -in 'privacy', 'vendors', 'apps', 'customize', 'cleanup'
    $idle = -not $script:Job
    # The pick-and-choose buttons only appear on the tabs where they do something.
    $ui.AdvancedButtons.Visibility = if ($optionTab) { 'Visible' } else { 'Collapsed' }
    if ($optionTab) { Update-TickCount }
    foreach ($b in $ui.BtnRecommended, $ui.BtnNone, $ui.BtnPreview, $ui.BtnApply) { $b.IsEnabled = ($optionTab -and $idle) }
    foreach ($b in $btnScan, $btnUndo, $btnUndoRefresh, $btnOneClick, $btnHomeScan, $btnUndoAll, $btnRestart, $btnPutBack, $btnThatWasMe, $btnSpaceLook, $btnSpaceBack) { $b.IsEnabled = $idle }
    $btnUndoAll.IsEnabled = $idle -and [bool]$script:LastRestorePoint
    $btnOpenReport.IsEnabled = [bool]$script:LastReport
}

function Set-Busy([bool]$Busy, [string]$Text) {
    $ui.Status.Text = $Text
    if ($Busy) {
        foreach ($b in $script:ActionButtons) { $b.IsEnabled = $false }
        $window.Cursor = [System.Windows.Input.Cursors]::AppStarting
    } else {
        $window.Cursor = $null
        Update-Buttons
    }
}

function Test-Busy {
    <# One job at a time. Says so on screen, so a button never looks like it did nothing. #>
    if (-not $script:Job) { return $false }
    $ui.Status.Text = 'Something is already running - give it a moment, then try again.'
    return $true
}

function Start-Work {
    param([scriptblock]$Work, [hashtable]$Params = @{}, [scriptblock]$OnDone, [string]$StatusText = 'Working...')
    if (Test-Busy) { return }
    $script:Sync.Result = $null
    $script:Sync.Progress = $null
    $script:Sync.Cancel = $false
    $rs = [runspacefactory]::CreateRunspace()
    $rs.ApartmentState = 'STA'
    $rs.ThreadOptions = 'ReuseThread'
    $rs.Open()
    $rs.SessionStateProxy.SetVariable('Sync', $script:Sync)
    $rs.SessionStateProxy.SetVariable('ModulePath', $modulePath)
    $rs.SessionStateProxy.SetVariable('ActorSid', [string]$script:ActorSid)
    $ps = [powershell]::Create()
    $ps.Runspace = $rs
    $wrapper = {
        param($WorkText, $Params)
        try {
            Import-Module $ModulePath -Force
            # The worker works for the same account as the window - no more, no less.
            Set-QpActor -RequesterSid $ActorSid
            Set-QpLogSink { param($line) $Sync.Queue.Enqueue($line) }
            # Where the work says how far it has got, and how it asks whether Stop has been pressed.
            Set-QpProgressSink { param($p) $Sync.Progress = $p }
            Set-QpCancelCheck { [bool]$Sync.Cancel }
            $Sync.Result = & ([scriptblock]::Create($WorkText)) @Params
        } catch {
            $Sync.Queue.Enqueue(('[{0}] ERROR   {1}' -f (Get-Date -Format 'HH:mm:ss'), $_.Exception.Message))
        }
    }
    [void]$ps.AddScript($wrapper.ToString()).AddArgument($Work.ToString()).AddArgument($Params)
    $script:Job = @{ PS = $ps; RS = $rs; Handle = $ps.BeginInvoke(); OnDone = $OnDone }
    Set-Busy $true $StatusText
    Set-TimerQuick
}

# ------------------------------------------------------------------ live readings
# A small reader of its own, separate from Start-Work, so the Home tiles never block a button. It only
# reads while Home is on screen and the window isn't minimised; the rest of the time it sleeps. That
# also matters on gaming laptops: asking the graphics card how it is doing shouldn't keep it awake.
$script:Live = [hashtable]::Synchronized(@{ Reading = $null; Seq = 0; Active = $false; Slow = $false; Stop = $false; Health = $null; HealthSeq = 0; Net = $null; NetSeq = 0; NetActive = $false
    Wake = New-Object System.Threading.AutoResetEvent $false })   # rings the reader awake the moment it is needed
$script:SessionWatch = $null
$script:SessionLast = $null
$script:SessionLastWatch = $null
$script:SessionShownAt = [datetime]::MinValue
$script:AlertBadge = $false
$script:LiveWasActive = $false
$script:NetSeqShown = 0
$script:LiveSeqShown = 0
$script:HealthSeqShown = 0
$script:LiveJob = $null

function Start-LiveSampler {
    if ($script:LiveJob) { return }
    $rs = [runspacefactory]::CreateRunspace()
    $rs.Open()
    $rs.SessionStateProxy.SetVariable('Live', $script:Live)
    $rs.SessionStateProxy.SetVariable('ModulePath', $modulePath)
    $ps = [powershell]::Create()
    $ps.Runspace = $rs
    [void]$ps.AddScript({
        Import-Module $ModulePath -Force
        $monitor = $null
        $healthAt = [datetime]::MinValue
        $netAt = [datetime]::MinValue
        while (-not $Live.Stop) {
            # Who is talking to the internet: only while that section is open, and only every 5 seconds.
            if ($Live.NetActive -and ((Get-Date) - $netAt).TotalSeconds -ge 5) {
                try { $Live.Net = Get-QpConnections; $Live.NetSeq = $Live.NetSeq + 1 } catch { }
                $netAt = Get-Date
            }
            if ($Live.Active) {
                # A reading that goes wrong must never stop the ones after it.
                try {
                    # Nothing is set up until the Health tab is first opened.
                    if (-not $monitor) { $monitor = New-QpLiveMonitor; Start-Sleep -Milliseconds 1000 }   # load is measured between two moments
                    $Live.Reading = Get-QpLiveReading -Monitor $monitor
                    $Live.Seq = $Live.Seq + 1
                } catch { $monitor = $null }
                # Battery and drive health change slowly: read on opening, then every five minutes.
                if (((Get-Date) - $healthAt).TotalMinutes -ge 5) {
                    try {
                        # Free space is here too: it is what the "drive is filling up" warning needs, and
                        # it changes far too slowly to be worth asking about every two seconds.
                        $free = $null; $space = $null
                        try {
                            $d = New-Object IO.DriveInfo ($env:SystemDrive + '\')
                            if ($d.TotalSize -gt 0) { $free = 100 * $d.AvailableFreeSpace / $d.TotalSize; $space = @{ Free = [double]$d.AvailableFreeSpace; Total = [double]$d.TotalSize } }
                        } catch { }
                        $Live.Health = @{ Battery = Get-QpBatteryHealth; Drive = Get-QpDriveHealth; Steady = Get-QpReliability; FreePct = $free; Space = $space; Facts = Get-QpSystemFacts }
                        $Live.HealthSeq = $Live.HealthSeq + 1
                    } catch { }
                    $healthAt = Get-Date
                }
                # Two seconds while you are watching the tiles; ten while it is only keeping the record.
                $ticks = if ($Live.Slow) { 50 } else { 10 }
                for ($i = 0; $i -lt $ticks -and -not $Live.Stop; $i++) { Start-Sleep -Milliseconds 200 }
            } else {
                # Nothing to read: sleep until the window rings, rather than checking in every moment.
                [void]$Live.Wake.WaitOne(5000)
            }
        }
    }.ToString())
    $script:LiveJob = @{ PS = $ps; RS = $rs; Handle = $ps.BeginInvoke() }
}

function Stop-LiveSampler {
    if (-not $script:LiveJob) { return }
    $script:Live.Stop = $true
    try { [void]$script:Live.Wake.Set() } catch { }   # wake it, so it notices straight away
    $job = $script:LiveJob
    $script:LiveJob = $null
    try { [void]$job.Handle.AsyncWaitHandle.WaitOne(1500) } catch { }
    try { $job.PS.Dispose(); $job.RS.Dispose() } catch { }
}

$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(150)
# The clock only runs quickly while there is something to watch - a job, the Health readings or the
# internet list. Otherwise it slows right down, so a Quietpane that is just sitting there costs nothing.
function Set-TimerQuick { if ($timer.Interval.TotalMilliseconds -ne 150) { $timer.Interval = [TimeSpan]::FromMilliseconds(150) } }
$timer.Add_Tick({
    try { Sync-ThemeWithWindows } catch { }
    $line = $null
    $got = $false
    while ($script:Sync.Queue.TryDequeue([ref]$line)) { $ui.LogBox.AppendText($line + [Environment]::NewLine); $got = $true }
    if ($got) { $ui.LogBox.ScrollToEnd() }
    if ($script:Job -and $script:ScanRunning) { try { Update-ScanProgress } catch { } }
    if ($script:Job -and $script:SpaceRunning) { try { Update-SpaceProgress } catch { } }
    # Readings are taken while the Health tab is showing - and, if you asked it to watch the session,
    # while you are somewhere else as well, but then only every ten seconds.
    $onHealth = ([string]$ui.Tabs.SelectedItem.Tag -eq 'health') -and ($window.WindowState -ne 'Minimized')
    if ($script:AlertBadge -and $window.WindowState -ne 'Minimized') { Clear-AlertBadge }
    $script:Live.Active = $onHealth -or ($null -ne $script:SessionWatch)
    $script:Live.Slow = (-not $onHealth) -and ($null -ne $script:SessionWatch)
    $script:Live.NetActive = ([string]$ui.Tabs.SelectedItem.Tag -eq 'privacy') -and $script:NetSection.Expander.IsExpanded -and ($window.WindowState -ne 'Minimized')
    $liveNow = $script:Live.Active -or $script:Live.NetActive
    if ($liveNow -and -not $script:LiveWasActive) { [void]$script:Live.Wake.Set() }
    $script:LiveWasActive = $liveNow
    if ($script:Live.NetSeq -ne $script:NetSeqShown) {
        $script:NetSeqShown = $script:Live.NetSeq
        try { Update-NetList $script:Live.Net } catch { }   # a reading must never be able to break the window
    }
    if ($script:Live.HealthSeq -ne $script:HealthSeqShown) {
        $script:HealthSeqShown = $script:Live.HealthSeq
        try { $script:BatteryHealth = $script:Live.Health.Battery; $script:SpaceLast = $script:Live.Health.Space; $script:FactsLast = $script:Live.Health.Facts; Update-DriveCard $script:Live.Health.Drive } catch { }
        try { Update-SteadyCard $script:Live.Health.Steady } catch { }
    }
    if ($script:Live.Seq -ne $script:LiveSeqShown) {
        $script:LiveSeqShown = $script:Live.Seq
        # The record is kept whether or not the tab is in front: that is what makes it a session.
        if ($script:SessionWatch) {
            try {
                [void](Add-QpSessionSample -Watch $script:SessionWatch -Reading $script:Live.Reading)
                $free = if ($script:Live.Health) { $script:Live.Health.FreePct } else { $null }
                Show-SessionAlerts (Update-QpSessionAlerts -Watch $script:SessionWatch -Reading $script:Live.Reading -FreePct $free)
            } catch { }
        }
        try { Update-LiveTiles $script:Live.Reading } catch { }   # a reading must never be able to break the window
    }
    if ($script:SessionWatch -and ((Get-Date) - $script:SessionShownAt).TotalSeconds -ge 2) { try { Update-SessionCard } catch { } }
    if ($script:Job -and $script:Job.Handle.IsCompleted) {
        $job = $script:Job
        $script:Job = $null
        try { [void]$job.PS.EndInvoke($job.Handle) } catch { $ui.LogBox.AppendText("ERROR: $($_.Exception.Message)" + [Environment]::NewLine) }
        $job.PS.Dispose()
        $job.RS.Dispose()
        # Each job runs in its own worker that is thrown away afterwards; hand its memory back now rather
        # than whenever .NET gets round to it, so the app stays small between jobs.
        [GC]::Collect()
        while ($script:Sync.Queue.TryDequeue([ref]$line)) { $ui.LogBox.AppendText($line + [Environment]::NewLine) }
        $ui.LogBox.ScrollToEnd()
        Set-Busy $false 'All done - nothing running.'
        # A mistake in showing a result must not stop this clock: it also runs every job after this one.
        if ($job.OnDone) {
            try { & $job.OnDone $script:Sync.Result }
            catch {
                $ui.LogBox.AppendText(('[{0}] ERROR   {1}' -f (Get-Date -Format 'HH:mm:ss'), $_.Exception.Message) + [Environment]::NewLine)
                Set-Busy $false 'Something went wrong - Quietpane is still running.'
                if (-not $SelfTest) {
                    [void][System.Windows.MessageBox]::Show(
                        "Something went wrong inside Quietpane:`n`n$($_.Exception.Message)`n`nThe app is still running and nothing on your PC was changed by this. There is more under `"Show details`" at the bottom.",
                        'Quietpane')
                }
            }
        }
    }
    $wanted = if ($script:Job -or $script:Live.Active -or $script:Live.NetActive) { 150 } elseif ($window.WindowState -eq 'Minimized') { 2000 } else { 750 }
    if ($timer.Interval.TotalMilliseconds -ne $wanted) { $timer.Interval = [TimeSpan]::FromMilliseconds($wanted) }
})

# ------------------------------------------------------------------ refresh state from the PC
function Set-OptionStatus($opt, [string]$Status) {
    $opt.Status = $Status
    switch ($Status) {
        'Applied'       { $opt.Label.Text = "$($opt.Title)   [already applied]"; $opt.Label.Foreground = Get-Brush '#117A68' }
        'Partial'       { $opt.Label.Text = "$($opt.Title)   [partly applied]";  $opt.Label.Foreground = Get-Brush '#9A6700' }
        'NotApplicable' { $opt.Label.Text = "$($opt.Title)   [not on this PC]";  $opt.Label.Foreground = Get-Brush '#66706F' }
        # Windows hides part of it from an ordinary account: it may or may not be on, so it stays tickable.
        'NeedsAdmin'    { $opt.Label.Text = "$($opt.Title)   [needs admin rights to check]"; $opt.Label.Foreground = Get-Brush '#9A6700' }
        default         { $opt.Label.Text = $opt.Title;                          $opt.Label.Foreground = Get-Brush '#0F1B1C' }
    }
}

function Select-Recommended([string]$Key) {
    foreach ($o in $script:Options[$Key]) {
        $o.CheckBox.IsChecked = ($o.Recommended -and $o.Status -notin 'Applied', 'NotApplicable')
    }
}

function Update-FromState($state) {
    if (-not $state) {
        $ui.Status.Text = 'Could not read this PC. Press "Show details" to see why, then try again.'
        return
    }
    $script:LastState = $state
    if ($state.Policy) { $script:Policy = $state.Policy }
    # Each part draws on its own: a part that cannot be drawn must not stop the rest appearing.
    function Show-Part([string]$What, [scriptblock]$Body) {
        try { & $Body } catch { $ui.LogBox.AppendText(('[{0}] WARN    Could not show {1}: {2}' -f (Get-Date -Format 'HH:mm:ss'), $What, $_.Exception.Message) + [Environment]::NewLine) }
    }
    foreach ($o in $script:Options['privacy']) { Set-OptionStatus $o ([string]$state.Privacy[$o.Id]) }
    $privAll = @($script:Options['privacy'] | Where-Object { $_.Status -ne 'NotApplicable' })
    $privOff = @($privAll | Where-Object { $_.Status -eq 'Applied' })
    if ($privAll.Count) { Set-Glance 'privacy' 'settings' 'Settings already switched off' ('{0} of {1}' -f $privOff.Count, $privAll.Count) -Ratio ($privOff.Count / $privAll.Count) -Tip 'The tracking, ads and suggestions below that are already off on this PC. The bar is how many.' }
    $custStatus = if ($state.Customize) { $state.Customize } else { @{} }
    foreach ($o in $script:Options['customize']) { Set-OptionStatus $o ([string]$custStatus[$o.Id]) }
    $custAll = @($script:Options['customize'] | Where-Object { $_.Status -ne 'NotApplicable' })
    $custSet = @($custAll | Where-Object { $_.Status -eq 'Applied' })
    if ($custAll.Count) { Set-Glance 'customize' 'set' 'Already set this way' ('{0} of {1}' -f $custSet.Count, $custAll.Count) -Tip 'The choices below that this PC already has.' }
    Show-Part 'the brand extras' { Update-VendorTab @($state.Vendors) }
    Show-Part 'what starts at sign-in' { Update-StartupList @($state.Startup | Where-Object { $_ }) $state.SignIn }
    Show-Part 'camera, microphone and location use' { Update-DeviceList @($state.Devices | Where-Object { $_ }) }
    Show-Part 'your browser add-ons' { Update-AddonList @($state.Addons | Where-Object { $_ }) }
    if (@($state.Problems).Count) {
        $ui.Status.Text = 'Some of this PC could not be read: ' + (@($state.Problems) -join ', ') + '. The rest is up to date.'
    } elseif (@($state.Limited).Count -and -not $script:Elevated) {
        # Not a problem: what Windows keeps from an ordinary account, said precisely.
        $script:PendingStatus = 'Some checks need admin rights: ' + ((@($state.Limited) -join ', ') -replace ', ([^,]+)$', ' and $1') + '.'
    }
    $script:AppsList.Children.Clear()
    $script:Options['apps'].Clear()
    $apps = @($state.InstalledApps | Where-Object { $_ })
    $script:RemoveSection.Expander.Header = New-Text ('Installed apps   ({0} found)' -f $apps.Count) 14.5 'SemiBold' '#117A68' '0' 'Segoe UI Variable Display, Segoe UI'
    Set-Glance 'apps' 'remove' 'Installed apps' $(if ($apps.Count) { '{0} found' -f $apps.Count } else { 'none found' })
    if ($apps.Count -eq 0) { [void]$script:AppsList.Children.Add((New-Text 'Windows did not return an installed-app inventory.' 13 'SemiBold' '#9A6700')) }
    foreach ($a in $apps) {
        $size = if ($a.SizeKnown) { Format-QpBytes $a.SizeBytes } else { 'size unknown' }
        $publisher = if ($a.Publisher) { $a.Publisher } else { 'publisher not reported' }
        Add-Option -Panel $script:AppsList -Key 'apps' -Id $a.Id -Title ('{0}   ({1})' -f $a.Title, $size) -Short ('{0} | {1}' -f $publisher, $a.Source) -Description $a.Description -Recommended $false
        if ($a.Protected -or -not $a.CanUninstall) {
            $last = $script:Options['apps'][$script:Options['apps'].Count - 1]
            $last.CheckBox.IsEnabled = $false
            Set-OptionStatus $last 'NotApplicable'
        }
    }
    $protectedPaths = @(Get-QpProtectedPaths)
    $script:ProtectedCleanupList.Children.Clear()
    $script:ProtectedCleanupSection.Expander.Header = New-Text ('Protected items   ({0})' -f $protectedPaths.Count) 14.5 'SemiBold' '#117A68' '0' 'Segoe UI Variable Display, Segoe UI'
    if ($protectedPaths.Count) {
        foreach ($path in $protectedPaths) {
            $line = New-Text ('Protected   ' + $path) 12.5 'SemiBold' '#117A68' '0,5,0,5'
            Set-MoreInfo $line 'This folder and everything inside it are excluded from cleanup.'
            [void]$script:ProtectedCleanupList.Children.Add($line)
        }
    } else {
        [void]$script:ProtectedCleanupList.Children.Add((New-Text 'None added. Project folders are still detected automatically.' 12 'Normal' '#66706F' '0,4,0,4'))
    }
    foreach ($g in $script:CleanupGroups.Values) { $g.List.Children.Clear() }
    $script:Options['cleanup'].Clear()
    $script:StorageFindingsById = @{}
    $findings = @($state.Cleanup | Where-Object { $_ })
    # Older snapshots and the self-test use the 2.2 aggregate shape. Keep them readable while live
    # scans use the richer 2.3 finding shape.
    foreach ($c in $findings) {
        if (-not $c.PSObject.Properties['TotalBytes']) { $c | Add-Member NoteProperty TotalBytes ([int64]$c.SizeBytes) }
        if (-not $c.PSObject.Properties['EligibleBytes']) { $c | Add-Member NoteProperty EligibleBytes ([int64]$c.SizeBytes) }
        if (-not $c.PSObject.Properties['Category']) { $c | Add-Member NoteProperty Category 'Temporary files and crash dumps' }
        if (-not $c.PSObject.Properties['ActionType']) { $c | Add-Member NoteProperty ActionType 'FileCleanup' }
        if (-not $c.PSObject.Properties['DefaultSelected']) { $c | Add-Member NoteProperty DefaultSelected ([bool]$c.Recommended) }
        if (-not $c.PSObject.Properties['Protected']) { $c | Add-Member NoteProperty Protected $false }
        if (-not $c.PSObject.Properties['Availability']) { $c | Add-Member NoteProperty Availability 'Available' }
    }
    # Advisory host files such as Docker's VHDX are shown separately, not added to the logical
    # resources inside them. Adding both would double-count the same disk space.
    $countedFindings = @($findings | Where-Object { $_.ActionType -ne 'Advisory' })
    $visibleBytes = [double]($countedFindings | Measure-Object -Property TotalBytes -Sum).Sum
    $eligibleBytes = [double]($countedFindings | Measure-Object -Property EligibleBytes -Sum).Sum
    Set-Glance 'cleanup' 'leftovers' 'Visible / eligible now' ('{0} / {1}' -f (Format-QpBytes $visibleBytes), (Format-QpBytes $eligibleBytes)) -Tip 'The first number includes young and protected items. Only explicitly selected eligible items can be changed.'
    foreach ($category in $script:CleanupGroupOrder) {
        $group = $script:CleanupGroups[$category]
        # Empty, readable file-cache children reclaim no space and only create misleading zero-byte
        # choices. Keep unavailable/advisory/system rows visible because they explain a real state.
        $all = @($findings | Where-Object {
            $_.Category -eq $category -and ($_.TotalBytes -gt 0 -or $_.Availability -ne 'Available' -or $_.ActionType -ne 'FileCleanup')
        } | Sort-Object @{ Expression = { [int64]$_.TotalBytes }; Descending = $true }, Title)
        # Keep the first view useful: tiny file-cache fragments remain in the totals, while Docker,
        # protected, unavailable and advisory rows stay visible because their state matters.
        $essential = @($all | Where-Object { $_.TotalBytes -ge 1MB -or $_.Protected -or $_.Availability -ne 'Available' -or $_.ActionType -ne 'FileCleanup' })
        $shown = @($essential | Select-Object -First 20)
        $shown += @($all | Where-Object { $_.TotalBytes -ge 100MB -and $shown.Id -notcontains $_.Id })
        $shown += @($all | Where-Object { $_.Protected -and $shown.Id -notcontains $_.Id })
        $shown = @($shown | Sort-Object @{ Expression = { [int64]$_.TotalBytes }; Descending = $true }, Title -Unique)
        $counted = @($all | Where-Object { $_.ActionType -ne 'Advisory' })
        $visibleLabel = if ($category -eq 'Docker storage') { 'logical' } else { 'visible' }
        $group.Section.Expander.Header = New-Text ('{0}   ({1} {2}, {3} eligible)' -f $category, (Format-QpBytes ([double]($counted | Measure-Object TotalBytes -Sum).Sum)), $visibleLabel, (Format-QpBytes ([double]($counted | Measure-Object EligibleBytes -Sum).Sum))) 14.5 'SemiBold' '#117A68' '0' 'Segoe UI Variable Display, Segoe UI'
        if (-not $shown.Count) { [void]$group.List.Children.Add((New-Text 'Nothing found in this category.' 12.5 'Normal' '#66706F')); continue }
        foreach ($c in $shown) {
            $script:StorageFindingsById[$c.Id] = $c
            $age = if ($c.LastWriteTime -and $c.LastWriteTime -ne [datetime]::MinValue) { 'Last changed ' + (Format-QpWhen $c.LastWriteTime) + '. ' } else { '' }
            $note = $age + $c.Description
            if ($c.Protected) { $note += ' Protected: ' + $c.ProtectionReason }
            if ($c.ActionType -eq 'DockerVolume') { $note += ' Named volumes are never selected automatically.' }
            if ($c.NeedsPermanentDelete) { $note += ' This item is too large for the Recycle Bin; permanent deletion needs two confirmations.' }
            $sizeText = if ($c.TotalBytes -gt 0) { Format-QpBytes $c.TotalBytes } else { 'size unknown or none' }
            $short = if ($c.Protected) { 'Protected - excluded from cleanup' }
                elseif ($c.Availability -eq 'InUse') { 'In use' }
                elseif ($c.Availability -eq 'NeedsAdmin') { 'Needs administrator rights' }
                elseif ($c.Availability -ne 'Available') { 'Unavailable' }
                elseif ($c.NeedsPermanentDelete) { 'Permanent deletion requires confirmation' }
                elseif ($c.EligibleBytes -le 0) { 'Not eligible yet' }
                elseif ($c.ActionType -eq 'DockerVolume') { 'Review before removing' }
                else { '' }
            $displayTitle = if ($c.Protected) { '{0} - Protected' -f $c.Title } else { [string]$c.Title }
            Add-Option -Panel $group.List -Key 'cleanup' -Id $c.Id -Title ('{0}   ({1})' -f $displayTitle, $sizeText) -Short $short -Description $note -Recommended ([bool]$c.DefaultSelected) -Compact -ShortIsStatus
            $last = $script:Options['cleanup'][$script:Options['cleanup'].Count - 1]
            if ($c.Protected -or $c.Availability -notin 'Available', 'NeedsAdmin') {
                $last.CheckBox.IsEnabled = $false
                Set-OptionStatus $last 'NotApplicable'
            }
            if ($c.Protected) { $last.Label.Foreground = Get-Brush '#117A68' }
        }
        $hidden = $all.Count - $shown.Count
        if ($hidden -gt 0) { [void]$group.List.Children.Add((New-Text ("$hidden more items") 12 'Normal' '#66706F' '0,8,0,0')) }
    }
    Show-Part 'the restore points' { Update-UndoList @($state.Restore) }
    Show-Part 'the quarantine' { Update-QuarantineList }
    Show-Part 'the Home cards' { Update-HomeCards $state }
    # What switched itself back on since last time. Skipped in self-test, which must change nothing,
    # and skipped when part of the read failed: a part that came back empty would look like things
    # switching themselves back on, and that would be a lie.
    if (-not $SelfTest -and -not @($state.Problems).Count) {
        $drift = $null
        try { $drift = Update-QpQuietNote -State $state -Accept:$script:AcceptQuiet } catch { }
        $script:AcceptQuiet = $false
        Update-CameBack $drift
    }
    if ($script:FirstLoad) {
        foreach ($k in 'privacy', 'devices', 'extensions', 'vendors', 'apps', 'startup', 'cleanup') { Select-Recommended $k }
        $script:FirstLoad = $false
    } else {
        foreach ($k in 'devices', 'extensions', 'apps', 'startup', 'cleanup', 'vendors') { Select-Recommended $k }
        foreach ($o in $script:Options['privacy']) { if ($o.Status -in 'Applied', 'NotApplicable') { $o.CheckBox.IsChecked = $false } }
    }
    # Personalize is a matter of taste: nothing is ticked for you, and what is already so is unticked.
    foreach ($o in $script:Options['customize']) { if ($o.Status -in 'Applied', 'NotApplicable') { $o.CheckBox.IsChecked = $false } }
    # What needs administrator rights, from the engine's own rules - so the shields match what it allows.
    foreach ($k in @($script:Options.Keys)) {
        foreach ($o in @($script:Options[$k])) { $pol = $script:Policy["$k|$($o.Id)"]; $o.NeedsAdmin = [bool]($pol -and $pol.NeedsAdmin) }
    }
    foreach ($j in @($script:JunkBoxes)) { $pol = $script:Policy["junk|$($j.Key)"]; $j.NeedsAdmin = [bool](-not $pol -or $pol.NeedsAdmin) }
    # Opened with administrator rights: tick what the other window had ticked, once, now that it is drawn.
    Set-PendingTicks
    Update-TickCount
    Update-Shields
    if ($script:PendingStatus) { $ui.Status.Text = $script:PendingStatus; $script:PendingStatus = $null }
    if ([string]$ui.Tabs.SelectedItem.Tag -eq 'cleanup') { Load-DockerStorage }
}

$script:CameBack = $null
$script:LastState = $null

function New-BadgeImage([int]$Count) {
    # A small amber circle with the number in it, drawn here rather than shipped as a picture.
    $g = New-Object System.Windows.Controls.Grid
    $g.Width = 32; $g.Height = 32
    $dot = New-Object System.Windows.Shapes.Ellipse
    $dot.Fill = Get-Brush '#FFB627'; $dot.Stroke = Get-Brush '#0F1B1C'; $dot.StrokeThickness = 2
    [void]$g.Children.Add($dot)
    $t = New-Object System.Windows.Controls.TextBlock
    $t.Text = if ($Count -gt 9) { '9+' } else { "$Count" }
    $t.FontFamily = 'Segoe UI'; $t.FontWeight = 'Bold'; $t.FontSize = $(if ($Count -gt 9) { 14 } else { 19 })
    $t.Foreground = Get-Brush '#0F1B1C'; $t.HorizontalAlignment = 'Center'; $t.VerticalAlignment = 'Center'
    [void]$g.Children.Add($t)
    $size = [System.Windows.Size]::new(32, 32)
    $g.Measure($size); $g.Arrange([System.Windows.Rect]::new($size)); $g.UpdateLayout()
    $bmp = New-Object System.Windows.Media.Imaging.RenderTargetBitmap(32, 32, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
    $bmp.Render($g)
    $bmp.Freeze()
    return $bmp
}

function Update-TaskbarBadge($d) {
    <#
        While something that switched itself back on is waiting for you, Quietpane's taskbar icon carries
        a small badge with the number, and the window's name says what it is - which is also what a
        screen reader reads for the taskbar button. Dealt with, both go back to normal.
    #>
    try {
        if (-not $window.TaskbarItemInfo) { $window.TaskbarItemInfo = New-Object System.Windows.Shell.TaskbarItemInfo }
        if ($d -and $d.Count) {
            $what = if ($d.Count -eq 1) { '1 thing switched itself back on' } else { "$($d.Count) things switched themselves back on" }
            $window.TaskbarItemInfo.Overlay = New-BadgeImage ([int]$d.Count)
            $window.TaskbarItemInfo.Description = "Quietpane: $what"
            $window.Title = "Quietpane - $what"
        } else {
            $window.TaskbarItemInfo.Overlay = $null
            $window.TaskbarItemInfo.Description = ''
            $window.Title = $script:TitleBase
        }
    } catch { }
}

function Update-CameBack($d) {
    <# The "welcome back" panel: what switched itself back on, since when, and the likely reason. #>
    $script:CameBack = $d
    Update-TaskbarBadge $d
    if (-not $d -or -not $d.Count) { $script:BackPanel.Visibility = 'Collapsed'; return }
    $settings = @($d.Privacy).Count + @($d.Vendors).Count
    $what = @()
    if ($settings) { $what += $(if ($settings -eq 1) { '1 setting' } else { "$settings settings" }) }
    if (@($d.Apps).Count) { $what += $(if (@($d.Apps).Count -eq 1) { '1 app' } else { "$(@($d.Apps).Count) apps" }) }
    if (@($d.Startup).Count) { $what += $(if (@($d.Startup).Count -eq 1) { '1 startup item' } else { "$(@($d.Startup).Count) startup items" }) }
    $whatText = ($what -join ', ') -replace ', ([^,]+)$', ' and $1'
    $script:BackTitle.Text = if ($d.Count -eq 1) { 'Welcome back - one thing switched itself back on' } else { "Welcome back - $($d.Count) things switched themselves back on" }
    $since = if ($d.Since) { ' since {0}' -f $d.Since.ToString('d MMMM') } else { '' }
    $why = if ($d.WindowsUpdated) { " Windows has updated in between, $($d.WindowsChange), which is the usual reason." } else { ' Updates to Windows or to your apps are the usual reason.' }
    $script:BackText.Text = "$whatText came back on$since.$why"
    $names = @(@($d.Privacy) + @($d.Vendors) + @($d.Apps) + @($d.Startup) | ForEach-Object { if ($_.Title) { $_.Title } else { $_.Id } })
    $script:BackList.Text = ($names | Select-Object -First 8) -join ', '
    if ($names.Count -gt 8) { $script:BackList.Text += (' and {0} more' -f ($names.Count - 8)) }
    $script:BackPanel.Visibility = 'Visible'
}

$btnPutBack.Add_Click({
    $d = $script:CameBack
    if (-not $d -or -not $d.Count) { return }
    if ((Get-PutBackNeedsAdmin) -and (Request-Elevation 'putback' 'home')) { return }
    $msg = "Switch these off again?`n`n" + ((@(@($d.Privacy) + @($d.Vendors) + @($d.Apps) + @($d.Startup)) | ForEach-Object { '  - ' + $(if ($_.Title) { $_.Title } else { $_.Id }) }) -join "`n") + "`n`nOnly these change, a restore point is saved first, and Undo puts them back."
    if ([System.Windows.MessageBox]::Show($msg, 'Quietpane', 'YesNo', 'Question') -ne 'Yes') { return }
    $ui.LogBox.AppendText([Environment]::NewLine)
    $params = @{
        PrivacyIds = @($d.Privacy | ForEach-Object { $_.Id }); VendorIds = @($d.Vendors | ForEach-Object { $_.Id })
        AppNames = @($d.Apps | ForEach-Object { $_.Id }); StartupIds = @($d.Startup | ForEach-Object { $_.Id })
    }
    Start-Work -StatusText 'Switching them off again...' -Params $params -Work {
        param($PrivacyIds, $VendorIds, $AppNames, $StartupIds)
        Invoke-QpPutBack -PrivacyIds $PrivacyIds -VendorIds $VendorIds -AppNames $AppNames -StartupIds $StartupIds
    } -OnDone { param($r) Show-BatchSummary $r; Update-StateAfterChange }
})

$btnThatWasMe.Add_Click({
    # Your call: the note starts afresh from how things are now, and nothing is changed.
    if ($script:LastState) { try { [void](Update-QpQuietNote -State $script:LastState -Accept) } catch { } }
    Update-CameBack $null
})

function Update-StartupList($items, $signIn) {
    <#
        Only what is switched on can be ticked, worst first: what Windows timed at sign-in, then what is
        using the most memory. Everything else is summed up in a line, so the list stays short: what's
        already off, what's always left on (and why), and what a policy controls.
    #>
    $script:StartupList.Children.Clear()
    $script:Options['startup'].Clear()
    $costs = @{}
    foreach ($c in @($signIn.Costs | Where-Object { $_ })) { $costs[[string]$c.Id] = $c }
    $on     = @($items | Where-Object { $_.On -and -not $_.Keep -and -not $_.Locked } |
        Sort-Object -Property @{ Expression = { [double]($costs[[string]$_.Id].WindowsSeconds) }; Descending = $true },
                              @{ Expression = { [int]($costs[[string]$_.Id].MemoryMB) }; Descending = $true }, Name)
    $off    = @($items | Where-Object { -not $_.On -and -not $_.Keep } | Sort-Object Name)
    $kept   = @($items | Where-Object { $_.Keep })
    $locked = @($items | Where-Object { $_.Locked -and $_.On -and -not $_.Keep })
    $startOn = $on.Count + @($kept | Where-Object On).Count + $locked.Count
    $startOff = $off.Count + @($kept | Where-Object { -not $_.On }).Count
    $script:StartupSection.Expander.Header = New-Text ('Starts when you sign in   ({0} on, {1} off)' -f $startOn, $startOff) 14.5 'SemiBold' '#117A68' '0' 'Segoe UI Variable Display, Segoe UI'
    Set-Glance 'apps' 'startup' 'Start when you sign in' ('{0} on, {1} off' -f $startOn, $startOff) -Ratio $(if ($startOn + $startOff) { $startOn / ($startOn + $startOff) } else { $null }) -Tip 'The bar is how many of them still start when you sign in.'
    if (-not $on.Count) { [void]$script:StartupList.Children.Add((New-Text 'Nothing extra starts when you sign in.' 13 'SemiBold' '#117A68' '0,8,0,0')) }
    else {
        # What this is costing you, measured: memory in use now, and Windows' own timing where it has one.
        $mb = (@($on | ForEach-Object { $costs[[string]$_.Id] } | Where-Object { $_ -and $_.Running }) | Measure-Object -Property MemoryMB -Sum).Sum
        if ($mb) { [void]$script:StartupList.Children.Add((New-Text ('Together they are using {0} right now.' -f (Format-QpBytes ([double]$mb * 1MB))) 12.5 'SemiBold' '#0F1B1C' '0,8,0,0')) }
        $boot = $signIn.Record.Boot
        if (-not $boot -and "$($signIn.RecordStatus)" -eq 'NeedsAdmin') {
            [void]$script:StartupList.Children.Add((New-Text "Windows' own restart timing needs admin rights to read." 12.5 'Normal' '#66706F' '0,2,0,0'))
        }
        if ($boot) {
            $line = 'Windows timed your last restart at {0} seconds, {1}.' -f $boot.Seconds, (Format-QpWhen $boot.When)
            $t = New-Text $line 12.5 'Normal' '#4B5B5C' '0,2,0,0'
            Set-MoreInfo $t ('{0} seconds to the desktop, then {1} more finishing off in the background. Windows only times a full restart - not waking from sleep - so this can be weeks old.' -f $boot.ToDesktopSeconds, $boot.AfterDesktopSeconds)
            [void]$script:StartupList.Children.Add($t)
        }
    }
    foreach ($i in $on) {
        $bits = @()
        if ($i.Note) { $bits += $i.Note }
        if ($i.Missing) { $bits += 'The program it points to is gone, so this does nothing - switching it off just tidies up.' }
        $who = if ($i.Publisher) { "From $($i.Publisher)." } else { 'The publisher isn''t recorded.' }
        if ($i.Everyone) { $who += ' Starts for everyone who uses this PC.' }
        $bits += $who
        if ($i.Command) { $bits += $i.Command }
        $cost = $costs[[string]$i.Id]
        Add-Option -Panel $script:StartupList -Key 'startup' -Id $i.Id -Title $i.Name -Recommended $false `
            -Short (Format-QpSignInCost $cost) -Description ($bits -join ' ')
    }
    if ($locked.Count) {
        [void]$script:StartupList.Children.Add((New-Text ('Set by a policy on this PC, so they stay as they are: ' + (($locked | ForEach-Object { $_.Name }) -join ', ') + '.') 12.5 'Normal' '#4B5B5C' '0,12,0,0'))
    }
    if ($off.Count) {
        [void]$script:StartupList.Children.Add((New-Text ('Already off: ' + (($off | ForEach-Object { $_.Name }) -join ', ') + '.') 12.5 'Normal' '#66706F' '0,12,0,0'))
    }
    $keptOn = @($kept | Where-Object On)
    if ($keptOn.Count) {
        $t = New-Text ('Always left on: ' + (($keptOn | ForEach-Object { $_.Name }) -join ', ') + '. Windows or your drivers need these.') 12.5 'Normal' '#66706F' '0,6,0,0'
        $t.ToolTip = ($keptOn | ForEach-Object { "$($_.Name): $($_.KeepWhy)" }) -join "`n"
        [void]$script:StartupList.Children.Add($t)
    }
    # Something important switched off by someone else: say so kindly, and leave the choice with them.
    foreach ($k in @($kept | Where-Object { -not $_.On })) {
        [void]$script:StartupList.Children.Add((New-Text ('{0} is switched off at sign-in. {1} If that wasn''t on purpose, turn it back on in Task Manager > Startup apps.' -f $k.Name, $k.KeepWhy) 12.5 'Normal' '#9A6700' '0,6,0,0'))
    }
}

function Update-AddonList($addons) {
    <#
        One line per add-on, the ones that see the most first: what it may read, whether it is on, and
        when it arrived. The browser's own parts are summed up in a line instead of filling the list.
    #>
    $script:AddonList.Children.Clear()
    $script:Options['extensions'].Clear()
    $all = @($addons | Where-Object { $_ })
    # The ones that see the most, first, whatever order they arrived in.
    $rank = @{ 'Everything' = 0; 'Watching' = 1; 'Ordinary' = 2 }
    $yours = @($all | Where-Object { -not $_.BuiltIn } |
        Sort-Object @{ Expression = { $rank[[string]$_.Reach.Level] } }, @{ Expression = { -not $_.On } }, Name)
    $parts = @($all | Where-Object { $_.BuiltIn })
    $wide = @($yours | Where-Object { $_.On -and $_.Reach.Everywhere })
    $sum = if (-not $yours.Count) { 'none of your own' }
           elseif ($wide.Count -eq 1) { '{0}, 1 reads every site' -f $yours.Count }
           elseif ($wide.Count) { '{0}, {1} read every site' -f $yours.Count, $wide.Count }
           else { '{0}, none reads every site' -f $yours.Count }
    $script:AddonSection.Expander.Header = New-Text ("Your browser add-ons   ($sum)") 14.5 'SemiBold' $(if ($wide.Count) { '#9A6700' } else { '#117A68' }) '0' 'Segoe UI Variable Display, Segoe UI'
    Set-Glance 'privacy' 'addons' 'Browser add-ons' $sum -Tone $(if ($wide.Count) { 'warn' } else { '' }) -Tip 'An add-on that reads every site you visit sees more of your browsing than anything else on this PC.'
    if (-not $all.Count) {
        [void]$script:AddonList.Children.Add((New-Text 'No browser that Quietpane knows about is installed here.' 13 'Normal' '#4B5B5C' '0,6,0,0'))
        return
    }
    if (-not $yours.Count) {
        [void]$script:AddonList.Children.Add((New-Text 'You have no add-ons of your own - only the parts your browsers came with.' 13 'SemiBold' '#117A68' '0,6,0,0'))
    }
    foreach ($e in $yours) {
        $where = if ($e.Profile) { '{0}, {1}' -f $e.Browser, $e.Profile } else { $e.Browser }
        $title = '{0}   ({1})' -f $e.Name, $where
        $more = @("$($e.Source).")
        if (@($e.Reach.Can).Count -gt 1) { $more += 'It also ' + ((@($e.Reach.Can) | Select-Object -Skip 1) -join ', and ') + '.' }
        if (@($e.Reach.Sites).Count) { $more += 'Sites: ' + (@($e.Reach.Sites) -join ', ') + '.' }
        if ($e.Reach.Unnamed) { $more += '{0} other permission(s) Quietpane has no plain words for.' -f $e.Reach.Unnamed }
        if ($e.PolicyRoot) { $more += 'Ticking it tells the browser not to load it. The browser will say an administrator blocked it, which is you, and Undo takes that away.' }
        $more += "Id: $($e.ExtId)."
        Add-Option -Panel $script:AddonList -Key 'extensions' -Id $e.Id -Title $title -Recommended $false `
            -Short (Format-QpExtensionUse $e) -Description ($more -join ' ')
        $opt = $script:Options['extensions'][$script:Options['extensions'].Count - 1]
        if ($e.Blocked) {
            Set-OptionStatus $opt 'NotApplicable'
            $opt.Label.Text = "$title   [switched off already]"
        } elseif ($e.Locked) {
            Set-OptionStatus $opt 'NotApplicable'
            $opt.Label.Text = "$title   [a policy on this PC decides]"
        } elseif (-not $e.PolicyRoot) {
            Set-OptionStatus $opt 'NotApplicable'
            $opt.Label.Text = "$title   [switch this off in $($e.Browser) itself]"
        }
    }
    if ($parts.Count) {
        $names = @($parts | ForEach-Object { '{0} ({1})' -f $_.Name, $_.Browser })
        $t = New-Text ('{0} more are part of the browsers themselves, like their PDF viewer and their store.' -f $parts.Count) 12.5 'Normal' '#66706F' '0,12,0,0'
        Set-MoreInfo $t ($names -join "`n")
        [void]$script:AddonList.Children.Add($t)
    }
}

$script:DesktopSwitchNote = @{
    webcam     = 'video calls in your browser, Zoom, Teams and Discord'
    microphone = 'calls, voice chat in games and voice typing in your browser'
    location   = 'maps and weather sites in your browser'
}
function Update-DeviceList($devices) {
    <#
        One short block per device: a tick box for each Store app allowed to use it, what else used it
        and when, and Windows' single switch for all desktop programs. Everything else is one line.
    #>
    $script:DeviceList.Children.Clear()
    $script:Options['devices'].Clear()
    $users = @{}; $live = @()
    foreach ($d in @($devices | Where-Object { $_ })) {
        $apps = @($d.Apps | Where-Object { $_ })
        $used = @($apps | Where-Object { $_.LastUsed })
        foreach ($u in $used) { $users[$u.Name] = $true }
        if (@($used | Where-Object { $_.InUse }).Count) { $live += $d.Name }
        [void]$script:DeviceList.Children.Add((New-Text ($d.Name.Substring(0, 1).ToUpper() + $d.Name.Substring(1)) 14 'SemiBold' '#0F1B1C' '0,14,0,0'))
        if (-not $d.PcOn) { [void]$script:DeviceList.Children.Add((New-Text "Switched off for the whole PC, so nothing can use the $($d.Name) right now." 12.5 'Normal' '#117A68' '0,2,0,0')) }
        elseif (-not $d.UserOn) { [void]$script:DeviceList.Children.Add((New-Text "Switched off for your account, so none of your apps can use the $($d.Name) right now." 12.5 'Normal' '#117A68' '0,2,0,0')) }

        # Store apps have a switch each. While the device is off altogether there's nothing to switch.
        $open = $d.PcOn -and $d.UserOn
        $switchable = @($apps | Where-Object { $open -and $_.Type -eq 'App' -and -not $_.Locked -and $_.Setting -eq 'Allow' })
        foreach ($a in $switchable) {
            $when = if ($a.InUse) { "Using the $($d.Name) right now." } elseif ($a.LastUsed) { "Last used it $(Format-QpWhen $a.LastUsed)." } else { 'Allowed to, but has never used it.' }
            Add-Option -Panel $script:DeviceList -Key 'devices' -Id $a.Id -Title $a.Name -Description $when -Recommended $false
            $script:Options['devices'][$script:Options['devices'].Count - 1].CheckBox.ToolTip = "Store app: $($a.Path)"
        }

        # Desktop programs and Windows' own apps: listed, because Windows gives them no switch of their own.
        $others = @($used | Where-Object { $_.Type -eq 'Desktop' -or $_.Locked -or -not $open })
        if ($others.Count) {
            $shown = @($others | Select-Object -First 6 | ForEach-Object {
                $w = if ($_.InUse) { 'right now' } else { Format-QpWhen $_.LastUsed }
                if ($_.Missing) { $w += ', since moved or removed' }
                "$($_.Name) ($w)"
            })
            $more = if ($others.Count -gt 6) { " and $($others.Count - 6) more" } else { '' }
            $lead = if (@($switchable | Where-Object { $_.LastUsed }).Count) { 'Also used by' } else { 'Used by' }
            $t = New-Text ("$lead " + ($shown -join ', ') + "$more.") 12.5 'Normal' '#4B5B5C' '0,8,0,0'
            $t.ToolTip = ($others | ForEach-Object { "$($_.Name): $($_.Path)" }) -join "`n"
            [void]$script:DeviceList.Children.Add($t)
        }
        $desktop = @($used | Where-Object { $_.Type -eq 'Desktop' -and $_.Name -ne 'Windows itself' })
        if ($open -and $d.DesktopOn -and $desktop.Count) {
            Add-Option -Panel $script:DeviceList -Key 'devices' -Id $d.DesktopId -Title "Stop all desktop programs using the $($d.Name)" -Recommended $false `
                -Short ('Covers every one - {0} too.' -f $script:DesktopSwitchNote[$d.Kind]) `
                -Description ("Windows can't stop one desktop program at a time, so this covers every one of them - {0} too. Leave it unticked if you use those." -f $script:DesktopSwitchNote[$d.Kind])
        } elseif (-not $d.DesktopOn) {
            [void]$script:DeviceList.Children.Add((New-Text "Desktop programs are already blocked from the $($d.Name)." 12.5 'Normal' '#66706F' '0,6,0,0'))
        }

        $asks = @($apps | Where-Object { $open -and $_.Type -eq 'App' -and $_.Asks })
        if ($asks.Count) { [void]$script:DeviceList.Children.Add((New-Text ('Will ask you first: ' + (($asks | ForEach-Object { $_.Name }) -join ', ') + '.') 12.5 'Normal' '#66706F' '0,6,0,0')) }
        $off = @($apps | Where-Object { $_.Type -eq 'App' -and $_.Setting -eq 'Deny' })
        if ($off.Count) { [void]$script:DeviceList.Children.Add((New-Text ('Already switched off: ' + (($off | ForEach-Object { $_.Name }) -join ', ') + '.') 12.5 'Normal' '#66706F' '0,6,0,0')) }
        if (-not $apps.Count) { [void]$script:DeviceList.Children.Add((New-Text 'Nothing has used it or asked to.' 12.5 'Normal' '#66706F' '0,4,0,0')) }
    }
    $sum = if ($live.Count) { ($live -join ' and ') + ' in use right now' } elseif ($users.Count -eq 1) { '1 app has used them' } else { "$($users.Count) apps have used them" }
    $script:DeviceSection.Expander.Header = New-Text ("Who used your camera, microphone and location   ($sum)") 14.5 'SemiBold' $(if ($live.Count) { '#9A6700' } else { '#117A68' }) '0' 'Segoe UI Variable Display, Segoe UI'
    Set-Glance 'privacy' 'devices' 'Camera, microphone and location' $sum -Tone $(if ($live.Count) { 'warn' } else { '' })
}

function Update-NetList($c) {
    <# One line per program: what it is, how many connections, and where they go. #>
    $script:NetList.Children.Clear()
    if (-not $c) { [void]$script:NetList.Children.Add((New-Text 'Having a look...' 13 'Normal' '#4B5B5C')); return }
    $programs = @($c.Programs | Where-Object { $_ })
    $count = if ($programs.Count -eq 1) { '1 program' } else { "$($programs.Count) programs" }
    $script:NetSection.Expander.Header = New-Text ("What's talking to the internet right now   ($count)") 14.5 'SemiBold' '#117A68' '0' 'Segoe UI Variable Display, Segoe UI'
    if (-not $programs.Count) {
        [void]$script:NetList.Children.Add((New-Text 'Nothing has a connection open at the moment.' 13 'SemiBold' '#117A68' '0,4,0,0'))
    }
    foreach ($p in $programs) {
        $conns = if ($p.Count -eq 1) { '1 connection' } else { "$($p.Count) connections" }
        $head = New-Text ('{0}   -   {1}' -f $p.Name, $conns) 13.5 'SemiBold' '#0F1B1C' '0,10,0,0'
        $head.ToolTip = $(if ($p.Path) { $p.Path } else { "Process $($p.ProcessId)" })
        [void]$script:NetList.Children.Add($head)
        $shown = @($p.Destinations | Select-Object -First 3 | ForEach-Object { $_.Text })
        $more = @($p.Destinations).Count - $shown.Count
        $line = 'To ' + ($shown -join ', ') + $(if ($more -gt 0) { " and $more more" } else { '' }) + '.'
        if ($p.Owners.Count) { $line += ' ' + (($p.Owners | Select-Object -First 3) -join ', ') + '.' }
        [void]$script:NetList.Children.Add((New-Text $line 12.5 'Normal' '#4B5B5C' '0,1,0,0'))
        if ($p.Reporting.Count) {
            [void]$script:NetList.Children.Add((New-Text ('Includes ' + (($p.Reporting | Select-Object -First 2) -join '; ') + '. Judged by the name alone, so it is a hint, not proof.') 12 'Normal' '#9A6700' '0,1,0,0'))
        }
    }
    if ($c.LocalOnly.Count) {
        [void]$script:NetList.Children.Add((New-Text ('Talking only on your own network, not the internet: ' + (($c.LocalOnly | Select-Object -First 6) -join ', ') + '.') 12 'Normal' '#66706F' '0,12,0,0'))
    }
}

# ------------------------------------------------------------------ where the space went
$script:SpaceRunning = $false
$script:SpaceStarted = Get-Date
$script:SpaceResult = $null
$script:SpaceCurrent = $null
$script:SpacePending = $null
$script:SpaceMoved = [int64]0
$script:SpaceAdviceCache = @{}

$script:SpaceStops = $null
function Test-SpaceNearProgram($Node) {
    <#
        Does this hold a program's own files, or sit inside a folder that does? Your main folders are
        where you keep things, so a program somewhere inside one doesn't tie up everything else in it.
    #>
    if (-not $script:SpaceStops) {
        $userDir = [Environment]::GetFolderPath('UserProfile')
        $stops = New-Object System.Collections.ArrayList
        foreach ($f in 'Desktop', 'MyDocuments', 'MyMusic', 'MyPictures', 'MyVideos', 'UserProfile') { [void]$stops.Add([Environment]::GetFolderPath($f)) }
        foreach ($f in 'Downloads', 'OneDrive', 'Saved Games') { [void]$stops.Add((Join-Path $userDir $f)) }
        foreach ($f in (Split-Path $userDir -Parent), $env:OneDrive, $env:OneDriveConsumer, $env:OneDriveCommercial) { if ($f) { [void]$stops.Add($f) } }
        $script:SpaceStops = @($stops | Where-Object { $_ } | ForEach-Object { $_.TrimEnd('\') })
    }
    if (-not $Node.IsFile -and $Node.ContainsProgram) { return $true }
    $x = $Node.Parent
    while ($x -and $x.Parent) {
        if ($script:SpaceStops -contains $x.Path.TrimEnd('\')) { return $false }
        if ($x.ContainsProgram) { return $true }
        $x = $x.Parent
    }
    return $false
}

function Get-SpaceAdvice($Node) {
    $key = [string]$Node.Path
    if (-not $script:SpaceAdviceCache.ContainsKey($key)) {
        $script:SpaceAdviceCache[$key] = Get-QpSpaceAdvice -Path $key -Installed $script:SpaceResult.Installed -NearProgram (Test-SpaceNearProgram $Node)
    }
    return $script:SpaceAdviceCache[$key]
}

function New-SpaceRow {
    <# One line: the name (click a folder to look inside), a bar and size, then Open and Recycle Bin. #>
    param($Node, [int64]$Of, [string]$Name, [string]$Sub, [int64]$Size)
    $g = New-Object System.Windows.Controls.Grid
    $g.Margin = Get-Thick '0,7,0,0'
    foreach ($w in '*', '176', '92', '190') { $c = New-Object System.Windows.Controls.ColumnDefinition; $c.Width = $script:GridLength.ConvertFromInvariantString($w); [void]$g.ColumnDefinitions.Add($c) }
    $left = New-Object System.Windows.Controls.StackPanel
    $left.VerticalAlignment = 'Center'
    $title = New-Object System.Windows.Controls.TextBlock
    $title.FontSize = 13.5
    $title.TextTrimming = 'CharacterEllipsis'
    if ($Node -and -not $Node.IsFile -and $Node.Children.Count -gt 0) {
        $link = New-Object System.Windows.Documents.Hyperlink
        [void]$link.Inlines.Add($Name)
        $link.Foreground = Get-Brush '#117A68'
        $link.Tag = $Node
        $link.ToolTip = 'Look inside'
        $link.Add_Click({ $script:SpaceCurrent = $this.Tag; Show-SpaceLevel })
        [void]$title.Inlines.Add($link)
    } else { $title.Text = $Name }
    [void]$left.Children.Add($title)
    if ($Sub) { [void]$left.Children.Add((New-Text $Sub 11.5 'Normal' '#66706F' '0,1,0,0')) }
    [void]$g.Children.Add($left)

    $track = New-Object System.Windows.Controls.Border
    $track.Width = 160; $track.Height = 8; $track.HorizontalAlignment = 'Left'; $track.VerticalAlignment = 'Center'
    $track.Background = Get-Brush '#E6DFCC'
    $fill = New-Object System.Windows.Controls.Border
    $fill.HorizontalAlignment = 'Left'
    $fill.Background = Get-Brush '#1FA187'
    $fill.Width = [math]::Max([double]2, [double]160 * [math]::Min([double]1, [double]$Size / [math]::Max([double]1, [double]$Of)))
    $track.Child = $fill
    [System.Windows.Controls.Grid]::SetColumn($track, 1)
    [void]$g.Children.Add($track)

    $sz = New-Text (Format-QpBytes $Size) 13 'SemiBold' '#0F1B1C' '0,0,12,0'
    $sz.TextAlignment = 'Right'; $sz.VerticalAlignment = 'Center'
    [System.Windows.Controls.Grid]::SetColumn($sz, 2)
    [void]$g.Children.Add($sz)

    if ($Node) {
        $buttons = New-Object System.Windows.Controls.StackPanel
        $buttons.Orientation = 'Horizontal'; $buttons.VerticalAlignment = 'Center'
        $open = New-Button 'Open' '0,0,6,0'
        $open.Tag = $Node
        $open.ToolTip = $Node.Path
        $open.Add_Click({ Open-SpaceItem $this.Tag })
        [void]$buttons.Children.Add($open)
        $a = Get-SpaceAdvice $Node
        if ($a.CanRecycle) {
            if ($script:SpaceResult.BinLimit -gt 0 -and $Node.Size -le $script:SpaceResult.BinLimit) {
                $bin = New-Button 'Recycle Bin' '0'
                $bin.Tag = $Node
                $bin.Add_Click({ Move-SpaceItem $this.Tag })
                [void]$buttons.Children.Add($bin)
            } else {
                $big = New-Text 'Too big for the bin' 11.5 'Normal' '#9A6700' '0'
                $big.VerticalAlignment = 'Center'
                $big.ToolTip = "Bigger than your Recycle Bin can hold, so Windows would delete it for good. Quietpane won't. If you're sure, delete it yourself in File Explorer."
                [void]$buttons.Children.Add($big)
            }
        } elseif ($a.Why) { $title.ToolTip = $a.Why }
        [System.Windows.Controls.Grid]::SetColumn($buttons, 3)
        [void]$g.Children.Add($buttons)
    }
    return $g
}

function Open-SpaceItem($Node) {
    # File Explorer opens as you, not as administrator. A file is shown highlighted in its folder.
    if (-not (Test-Path -LiteralPath $Node.Path)) { [void][System.Windows.MessageBox]::Show('It is not there any more. Look again to bring the list up to date.', 'Quietpane'); return }
    if ($Node.IsFile) { Start-Process -FilePath 'explorer.exe' -ArgumentList "/select,`"$($Node.Path)`"" } else { Open-AsUser $Node.Path }
}

function Show-SpaceLevel {
    <# The folder you're looking at: its biggest parts first, the rest summed up in one line. #>
    $r = $script:SpaceResult; $n = $script:SpaceCurrent
    if (-not $r -or -not $n) { return }
    $script:SpaceRows.Children.Clear()
    $isRoot = [object]::ReferenceEquals($n, $r.Tree)
    $parts = New-Object System.Collections.ArrayList
    $x = $n
    while ($x) { $parts.Insert(0, $(if ($x.Parent) { $x.Name } else { $x.Path.TrimEnd('\') })); $x = $x.Parent }
    $script:SpaceCrumb.Text = $parts -join '  >  '
    $script:SpaceCrumb.Visibility = 'Visible'
    $btnSpaceBack.Visibility = if ($isRoot) { 'Collapsed' } else { 'Visible' }
    # Inside a place Quietpane won't move (a game, a program), say once where to remove it properly.
    $banner = ''
    if (-not $isRoot) { $a = Get-SpaceAdvice $n; if (-not $a.CanRecycle -and $a.Why -notmatch 'Open it to pick') { $banner = $a.Why } }
    $script:SpaceBanner.Text = $banner
    $script:SpaceBanner.Visibility = if ($banner) { 'Visible' } else { 'Collapsed' }

    $of = if ($isRoot) { $r.Used } else { $n.Size }
    $items = New-Object System.Collections.ArrayList
    foreach ($c in $n.Children) { [void]$items.Add([pscustomobject]@{ Node = $c; Size = [int64]$c.Size }) }
    if ($isRoot -and $r.Hidden -gt 0) { [void]$items.Add([pscustomobject]@{ Node = $null; Size = $r.Hidden }) }
    $sorted = @($items | Sort-Object Size -Descending)
    foreach ($i in ($sorted | Select-Object -First 15)) {
        if (-not $i.Node) {
            [void]$script:SpaceRows.Children.Add((New-SpaceRow -Node $null -Of $of -Name $r.HiddenLabel -Sub 'Windows itself, its restore points, and files no one is allowed to look at' -Size $i.Size))
            continue
        }
        $c = $i.Node
        $a = Get-SpaceAdvice $c
        $sub = if ($a.Note -and -not $banner) { $a.Note }
               elseif ($c.IsFile) { 'Changed ' + (Format-QpWhen $c.Modified) }
               else { '{0:N0} files' -f $c.Files }
        [void]$script:SpaceRows.Children.Add((New-SpaceRow -Node $c -Of $of -Name $c.Name -Sub $sub -Size $c.Size))
    }
    $restCount = [int64]$n.OtherCount + @($sorted | Select-Object -Skip 15).Count
    $restSize = [int64]$n.OtherSize + [int64](($sorted | Select-Object -Skip 15 | Measure-Object -Property Size -Sum).Sum)
    if ($restCount -gt 0) {
        [void]$script:SpaceRows.Children.Add((New-SpaceRow -Node $null -Of $of -Name ('{0:N0} smaller items' -f $restCount) -Sub 'Each under 50 MB' -Size $restSize))
    }
}

function Show-SpaceWins {
    <#
        The easy wins, biggest first: the ones that are yours to move carry a button, and the ones only
        Windows can clear say where to do it. Each row can show exactly which files it means.
    #>
    $script:SpaceWins.Children.Clear()
    $wins = @($script:SpaceResult.Wins | Where-Object { $_ })
    $script:SpaceWinsHead.Visibility = 'Visible'
    if (-not $wins.Count) {
        [void]$script:SpaceWins.Children.Add((New-Text 'Nothing obvious to clear - no old installers, no forgotten downloads.' 12.5 'Normal' '#117A68' '0,6,0,0'))
        return
    }
    foreach ($w in $wins) {
        $card = New-Object System.Windows.Controls.Border
        Set-CardLook $card '12,10'
        $card.Margin = Get-Thick '0,8,0,0'
        $sp = New-Object System.Windows.Controls.StackPanel

        $top = New-Object System.Windows.Controls.Grid
        foreach ($width in '*', '110') { $c = New-Object System.Windows.Controls.ColumnDefinition; $c.Width = $script:GridLength.ConvertFromInvariantString($width); [void]$top.ColumnDefinitions.Add($c) }
        $name = New-Text $w.Title 13.5 'SemiBold' '#0F1B1C' '0'
        [void]$top.Children.Add($name)
        $size = New-Text (Format-QpBytes $w.Bytes) 14 'SemiBold' '#117A68' '0'
        $size.TextAlignment = 'Right'
        [System.Windows.Controls.Grid]::SetColumn($size, 1)
        [void]$top.Children.Add($size)
        [void]$sp.Children.Add($top)

        $short = New-Text $w.Short 12.5 'Normal' '#4B5B5C' '0,3,0,0'
        Set-MoreInfo $short $w.Why
        [void]$sp.Children.Add($short)
        if ($w.Truncated) { [void]$sp.Children.Add((New-Text 'There may be more - Quietpane stopped looking after 20 seconds.' 11.5 'Normal' '#9A6700' '0,3,0,0')) }

        if ($w.CanRecycle -and $w.Count -gt 0) {
            $list = New-Object System.Windows.Controls.StackPanel
            $list.Visibility = 'Collapsed'
            $list.Margin = Get-Thick '0,6,0,0'
            foreach ($i in @($w.Items | Select-Object -First 12)) {
                $line = New-Text ('{0}   -   {1}, changed {2}' -f $i.Name, (Format-QpBytes $i.Bytes), (Format-QpWhen $i.When)) 12 'Normal' '#4B5B5C' '0,2,0,0'
                $line.ToolTip = $i.Path
                [void]$list.Children.Add($line)
            }
            if ($w.Count -gt 12) { [void]$list.Children.Add((New-Text ('and {0} more' -f ($w.Count - 12)) 12 'Normal' '#66706F' '0,2,0,0')) }

            $buttons = New-Object System.Windows.Controls.StackPanel
            $buttons.Orientation = 'Horizontal'
            $buttons.Margin = Get-Thick '0,8,0,0'
            $show = New-Button 'Show me which' '0,0,6,0'
            $show.Tag = $list
            $show.Add_Click({
                $panel = $this.Tag
                $panel.Visibility = if ($panel.Visibility -eq 'Visible') { 'Collapsed' } else { 'Visible' }
                $this.Content = if ($panel.Visibility -eq 'Visible') { 'Hide the list' } else { 'Show me which' }
            })
            [void]$buttons.Children.Add($show)
            $move = New-Button ('Move {0} to the Recycle Bin' -f $w.Count) '0'
            $move.Tag = $w
            $move.Add_Click({ Move-SpaceWin $this.Tag })
            [void]$buttons.Children.Add($move)
            [void]$sp.Children.Add($buttons)
            [void]$sp.Children.Add($list)
        } elseif ($w.Advice) {
            [void]$sp.Children.Add((New-Text $w.Advice 12.5 'Normal' '#9A6700' '0,6,0,0'))
        }
        $card.Child = $sp
        [void]$script:SpaceWins.Children.Add($card)
    }
}

function Move-SpaceWin($Win) {
    <# Everything in one suggestion, to the Recycle Bin, in a single restore point. #>
    if (Test-Busy) { return }
    $msg = "Move {0} file(s) to the Recycle Bin?`n`n{1}`n{2} in all.`n`nThey stay in the bin until you empty it, so you can still put them back." -f $Win.Count, $Win.Title, (Format-QpBytes $Win.Bytes)
    if ([System.Windows.MessageBox]::Show($msg, 'Quietpane', 'YesNo', 'Question') -ne 'Yes') { return }
    $ui.LogBox.AppendText([Environment]::NewLine)
    Set-LogVisible $true
    Start-Work -StatusText "Moving $($Win.Title.ToLower()) to the Recycle Bin..." -Params @{ Win = $Win } -Work {
        param($Win)
        Invoke-QpEasyWin -Win $Win
    } -OnDone {
        param($r)
        $r = @($r | Where-Object { $_ -and $_.PSObject.Properties['Moved'] })[-1]
        if (-not $r) { return }
        $script:SpaceMoved += [int64]$r.Bytes
        try { Update-UndoList @(Get-QpRestorePoints) } catch { }
        # Everything on screen was measured before that, so the drive is added up again.
        if ($r.Moved -gt 0) { Start-SpaceScan -Keep } else { Set-SpaceStatus }
    }
}

function Show-SpaceFiles {
    <# Your ten biggest files that are yours to move - not game or program files, which have their own way out. #>
    $script:SpaceFiles.Children.Clear()
    $files = New-Object System.Collections.ArrayList
    $stack = New-Object System.Collections.Stack
    $stack.Push($script:SpaceResult.Tree)
    while ($stack.Count) { $x = $stack.Pop(); foreach ($c in $x.Children) { if ($c.IsFile) { [void]$files.Add($c) } else { $stack.Push($c) } } }
    $shown = 0
    foreach ($f in @($files | Sort-Object Size -Descending)) {
        if (-not (Get-SpaceAdvice $f).CanRecycle) { continue }
        $where = Split-Path $f.Path -Parent
        if ($where.Length -gt 60) { $where = $where.Substring(0, 3) + '...' + $where.Substring($where.Length - 50) }
        [void]$script:SpaceFiles.Children.Add((New-SpaceRow -Node $f -Of $script:SpaceResult.Used -Name $f.Name -Sub ("In $where  -  changed $(Format-QpWhen $f.Modified)") -Size $f.Size))
        if (++$shown -ge 10) { break }
    }
    if (-not $shown) { [void]$script:SpaceFiles.Children.Add((New-Text 'None of your own files is bigger than 50 MB. Nice and tidy.' 12.5 'Normal' '#117A68' '0,6,0,0')) }
    $script:SpaceFilesHead.Visibility = 'Visible'
}

function Set-SpaceStatus {
    $r = $script:SpaceResult
    $text = '{0}  {1} used of {2}, {3} free. Looked at {4:N0} files in {5} s.' -f $r.Root.TrimEnd('\'), (Format-QpBytes $r.Used), (Format-QpBytes $r.Total), (Format-QpBytes $r.Free), $r.Files, [math]::Max(1, $r.Seconds)
    if ($r.Cloud -gt 0) { $text += " Another $(Format-QpBytes $r.Cloud) is online-only in OneDrive, taking no room here." }
    if ($script:SpaceMoved -gt 0) { $text += " Moved to the Recycle Bin: $(Format-QpBytes $script:SpaceMoved). The room comes back when you empty the bin." }
    $script:SpaceStatus.Text = $text
}

function Update-SpaceProgress {
    $secs = [int]((Get-Date) - $script:SpaceStarted).TotalSeconds
    $clock = '{0}:{1:00}' -f [int][math]::Floor($secs / 60), ($secs % 60)
    if ($script:Sync.Cancel) { $script:SpaceStatus.Text = "Stopping...   |   $clock"; return }
    $p = $script:Sync.Progress
    if (-not $p) { $script:SpaceStatus.Text = "Adding up folder sizes...   |   $clock"; return }
    $obj = [string]$p.Object
    if ($obj.Length -gt 70) { $obj = '...' + $obj.Substring($obj.Length - 67) }
    $script:SpaceStatus.Text = 'Looked in {0:N0} folders   |   {1}   |   {2}' -f $p.Scanned, $clock, $obj
}

function Start-SpaceScan {
    # -Keep carries the "moved to the Recycle Bin" total over a fresh look, after a tidy-up.
    param([switch]$Keep)
    if (Test-Busy) { return }
    $root = if ($script:SpaceDrive.SelectedItem) { [string]$script:SpaceDrive.SelectedItem } else { $env:SystemDrive + '\' }
    $script:SpaceRunning = $true
    $script:SpaceStarted = Get-Date
    if (-not $Keep) { $script:SpaceMoved = [int64]0 }
    $script:SpaceAdviceCache = @{}
    $btnSpaceStop.Visibility = 'Visible'
    $btnSpaceStop.IsEnabled = $true
    $script:SpaceStatus.Text = 'Adding up folder sizes...'
    # The clean-up sizes are already measured on this tab, so they are handed over rather than measured again.
    $cleanup = @()
    if ($script:LastState -and $script:LastState.Cleanup) { $cleanup = @($script:LastState.Cleanup | Where-Object { $_ }) }
    Start-Work -StatusText 'Adding up folder sizes...' -Params @{ Root = $root; Cleanup = $cleanup } -Work {
        param($Root, $Cleanup)
        $s = Get-QpSpaceUse -Root $Root
        $wins = @()
        if (-not $s.Cancelled) { $wins = @(Get-QpEasyWins -Space $s -Cleanup @($Cleanup | Where-Object { $_ })) }
        $s | Add-Member -NotePropertyName Wins -NotePropertyValue $wins -Force
        $s
    } -OnDone {
        param($r)
        $r = @($r | Where-Object { $_ -and $_.PSObject.Properties['Tree'] })[-1]
        $script:SpaceRunning = $false
        $btnSpaceStop.Visibility = 'Collapsed'
        if (-not $r -or $r.Cancelled) {
            $script:SpaceStatus.Text = $(if ($r) { 'Stopped. Nothing was changed.' } else { 'Could not look at that drive.' })
            return
        }
        $script:SpaceResult = $r
        $script:SpaceCurrent = $r.Tree
        Set-SpaceStatus
        Show-SpaceWins
        Show-SpaceLevel
        Show-SpaceFiles
    }
}

function Move-SpaceItem($Node) {
    if (Test-Busy) { return }
    $what = if ($Node.IsFile) { 'this file' } else { 'this folder and everything in it' }
    $msg = "Move $what to the Recycle Bin?`n`n$($Node.Path)`n$(Format-QpBytes $Node.Size)`n`nIt stays in the bin until you empty it, so you can still put it back."
    $a = Get-SpaceAdvice $Node
    if ($a.Note) { $msg += "`n`n$($a.Note)" }
    if ([System.Windows.MessageBox]::Show($msg, 'Quietpane', 'YesNo', 'Question') -ne 'Yes') { return }
    $script:SpacePending = $Node
    $ui.LogBox.AppendText([Environment]::NewLine)
    Start-Work -StatusText "Moving $($Node.Name) to the Recycle Bin..." -Params @{ Path = [string]$Node.Path; Size = [int64]$Node.Size; Near = [bool](Test-SpaceNearProgram $Node) } -Work {
        param($Path, $Size, $Near)
        Invoke-QpSpaceRecycle -Path $Path -SizeBytes $Size -NearProgram $Near
    } -OnDone {
        param($r)
        $r = @($r | Where-Object { $_ -and $_.PSObject.Properties['Ok'] })[-1]
        $n = $script:SpacePending
        $script:SpacePending = $null
        if ($r -and $r.Ok -and $n) {
            # Off the list and out of every total above it, without adding up the whole drive again.
            $p = $n.Parent
            if ($p) { [void]$p.Children.Remove($n) }
            while ($p) { $p.Size -= $n.Size; $p = $p.Parent }
            $script:SpaceMoved += [int64]$n.Size
            Set-SpaceStatus
            Show-SpaceLevel
            Show-SpaceFiles
            try { Update-UndoList @(Get-QpRestorePoints) } catch { }
        } elseif ($r -and $r.Note) {
            [void][System.Windows.MessageBox]::Show($r.Note, 'Quietpane')
        }
    }
}

$btnSpaceLook.Add_Click({ Start-SpaceScan })
$btnSpaceStop.Add_Click({ $script:Sync.Cancel = $true; $btnSpaceStop.IsEnabled = $false })
$btnSpaceBack.Add_Click({ if ($script:SpaceCurrent -and $script:SpaceCurrent.Parent) { $script:SpaceCurrent = $script:SpaceCurrent.Parent; Show-SpaceLevel } })

function Update-VendorTab($vendors) {
    # The Telemetry tab is built fresh each time: it only ever shows what is really on this PC.
    $script:VendorList.Children.Clear()
    $script:Options['vendors'].Clear()
    $script:JunkBoxes = New-Object System.Collections.ArrayList
    $script:JunkButtons = New-Object System.Collections.ArrayList
    $vendors = @($vendors | Where-Object { $_ })
    if ($vendors.Count -eq 0) {
        $script:VendorIntro.Text = 'Nothing to do here - no brand software that Quietpane recognises.'
        Set-Glance 'vendors' 'brands' 'Brand software found' 'none that Quietpane knows'
        Set-Glance 'vendors' 'open' 'Still switched on' 'nothing'
        return
    }
    $open = (@($vendors | ForEach-Object { $_.Open }) | Measure-Object -Sum).Sum
    $names = ($vendors | ForEach-Object { $_.Name }) -join ', '
    Set-Glance 'vendors' 'brands' 'Brand software found' $names
    Set-Glance 'vendors' 'open' 'Still switched on' $(if ($open -gt 0) { '{0} background extras' -f $open } else { 'nothing' }) -Tone $(if ($open -gt 0) { 'warn' } else { '' })
    $script:VendorIntro.Text = if ($open -gt 0) {
        'Found software from {0}. There are {1} background thing(s) still switched on.' -f $names, $open
    } else {
        'Found software from {0}. Everything Quietpane can switch off is already off.' -f $names
    }
    foreach ($v in $vendors) {
        $head = if ($v.Open -gt 0) { '{0} - {1} still switched on' -f $v.Name, $v.Open } else { '{0} - all quiet' -f $v.Name }
        $sec = New-Section $head
        $sec.Expander.IsExpanded = ($v.Open -gt 0)
        if ($v.Note) { [void]$sec.Content.Children.Add((New-Text $v.Note 12.5 'Normal' '#4B5B5C' '0,0,0,6')) }
        foreach ($item in $v.Items) {
            Add-Option -Panel $sec.Content -Key 'vendors' -Id $item.Id -Title $item.Title -Description $item.Description -Recommended $item.Recommended -Compact
            Set-OptionStatus $script:Options['vendors'][$script:Options['vendors'].Count - 1] $item.Status
        }
        if ($v.Junk.Count) {
            [void]$sec.Content.Children.Add((New-Text 'Extras you could remove (optional)' 13 'SemiBold' '#0F1B1C' '0,14,0,2' 'Segoe UI Variable Display, Segoe UI'))
            [void]$sec.Content.Children.Add((New-Text 'Ordinary programs, not drivers. Removing can''t be undone, but the maker''s website has them.' 12.5 'Normal' '#4B5B5C' '0,0,0,4'))
            foreach ($j in $v.Junk) {
                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.Margin = Get-Thick '0,8,0,0'
                $cb.VerticalContentAlignment = 'Center'
                $cb.Content = New-Text $j.Name 13.5 'SemiBold' '#0F1B1C' '2,0,0,0'
                $cb.Add_Checked({ Update-Shields })
                $cb.Add_Unchecked({ Update-Shields })
                [void]$sec.Content.Children.Add($cb)
                [void]$sec.Content.Children.Add((New-Text $j.Why 12.5 'Normal' '#4B5B5C' '22,2,0,0'))
                # Where it is registered says whose it is; whether its uninstaller needs administrator
                # rights is worked out from what would actually run (the engine's Get-QpUninstallPrivilege).
                $pol = $script:Policy["junk|$($j.Key)"]
                [void]$script:JunkBoxes.Add([pscustomobject]@{ Key = $j.Key; Name = $j.Name; CheckBox = $cb; NeedsAdmin = [bool](-not $pol -or $pol.NeedsAdmin) })
            }
            $btnJunk = New-Button 'Remove the ticked extras'
            $btnJunk.Margin = Get-Thick '0,10,0,0'
            $btnJunk.Add_Click({ Remove-TickedExtras })
            [void]$script:JunkButtons.Add($btnJunk)
            [void]$sec.Content.Children.Add($btnJunk)
        }
        [void]$script:VendorList.Children.Add($sec.Expander)
    }
}

function Remove-TickedExtras {
    if (Test-Busy) { return }
    $picked = @($script:JunkBoxes | Where-Object { $_.CheckBox.IsChecked })
    if ($picked.Count -eq 0) { [void][System.Windows.MessageBox]::Show('Tick the ones you want gone first.', 'Quietpane'); return }
    if (@($picked | Where-Object { $_.NeedsAdmin }).Count -and (Request-Elevation 'vendorremove' 'vendors' (Get-TickedPairs @('junk')))) { return }
    $list = ($picked | ForEach-Object { '  - ' + $_.Name }) -join [Environment]::NewLine
    $msg = "These programs will be removed using their own uninstallers:`n`n$list`n`n" +
           "This one CANNOT be undone by Quietpane. You can install them again from the maker's website any time.`n`n" +
           "Each uninstaller may show its own window. Go ahead?"
    if ([System.Windows.MessageBox]::Show($msg, 'Quietpane', 'YesNo', 'Warning') -ne 'Yes') { return }
    $keys = @($picked | ForEach-Object { $_.Key })
    $ui.LogBox.AppendText([Environment]::NewLine)
    Set-LogVisible $true
    Start-Work -StatusText 'Removing the extras you picked...' -Params @{ Keys = $keys } -Work { param($Keys) Invoke-QpVendorUninstall -Keys $Keys } -OnDone { param($r) Show-BatchSummary $r; Update-StateAfterChange }
}

function Update-HomeCards($state) {
    # Same rules as Get-QpRecommendedPlan in the engine: recommended items that are not done yet.
    $priv = @($script:Options['privacy'] | Where-Object { $_.Recommended -and $_.Status -in 'NotApplied', 'Partial' }).Count
    $apps = 0   # app removal is always a reviewed choice, never part of one-click
    $installedCount = @($state.InstalledApps | Where-Object { $_ }).Count
    $bytes = [int64](@($state.Cleanup | Where-Object { $_ -and $_.DefaultSelected -and $_.EligibleBytes -gt 0 }) | Measure-Object -Property EligibleBytes -Sum).Sum
    $vendors = @($state.Vendors | Where-Object { $_ })
    $brandOpen = [int](@($vendors | ForEach-Object { @($_.Items | Where-Object { $_.Recommended -and $_.Status -ne 'Applied' }).Count }) | Measure-Object -Sum).Sum
    $brandNames = ($vendors | ForEach-Object { $_.Name }) -join ', '
    $script:HomeCounts = [pscustomobject]@{ Privacy = $priv; Apps = $apps; Bytes = $bytes; Brands = $brandOpen; BrandNames = $brandNames; Total = $priv + $apps + [int]($bytes -gt 0) + [int]($brandOpen -gt 0) }

    $good = Get-Brush '#117A68'; $todo = Get-Brush '#0F1B1C'
    if ($priv) { $script:CardTracking.Value.Text = "$priv to switch off"; $script:CardTracking.Value.Foreground = $todo; $script:CardTracking.Caption.Text = 'Telemetry, ads and tips' }
    else { $script:CardTracking.Value.Text = 'All set'; $script:CardTracking.Value.Foreground = $good; $script:CardTracking.Caption.Text = 'Already switched off' }
    $script:CardApps.Value.Text = $(if ($installedCount) { [string]$installedCount } else { 'None found' })
    $script:CardApps.Value.Foreground = $(if ($installedCount) { $todo } else { $good })
    $script:CardApps.Caption.Text = 'Installed apps - review only'
    # Startup is never part of one-click (what you want at sign-in is personal), so just point to it.
    $starting = @($state.Startup | Where-Object { $_ -and $_.On -and -not $_.Keep -and -not $_.Locked }).Count
    if ($starting) { $script:CardApps.Caption.Text = ('{0} start when you sign in' -f $starting); Set-MoreInfo $script:CardApps.Border 'Choose what starts when you sign in on the Apps tab.' }
    else { $script:CardApps.Border.ToolTip = $null }
    if ($bytes -gt 0) { $script:CardSpace.Value.Text = Format-QpBytes $bytes; $script:CardSpace.Value.Foreground = $todo; $script:CardSpace.Caption.Text = 'Temp files and leftovers' }
    else { $script:CardSpace.Value.Text = 'Nothing to clean'; $script:CardSpace.Value.Foreground = $good; $script:CardSpace.Caption.Text = 'Already tidy' }
    if ($vendors.Count) {
        $script:CardBrands.Border.Visibility = 'Visible'
        if ($brandOpen) { $script:CardBrands.Value.Text = "$brandOpen to quieten"; $script:CardBrands.Value.Foreground = $todo }
        else { $script:CardBrands.Value.Text = 'All quiet'; $script:CardBrands.Value.Foreground = $good }
        $script:CardBrands.Caption.Text = $brandNames
    } else {
        $script:CardBrands.Border.Visibility = 'Collapsed'
    }
    if ($script:HomeCounts.Total -eq 0) { $btnOneClick.Content = 'Your PC looks quiet' } else { $btnOneClick.Content = 'Quiet my PC now' }
    Update-Meters
}

function Set-MeterFill($meter, [double]$Ratio) {
    <# How full a bar or a ring is, from nought to one. A ring with nothing to show is an empty track. #>
    if ($Ratio -lt 0) { $Ratio = 0 } elseif ($Ratio -gt 1) { $Ratio = 1 }
    if ($meter.Ring) {
        $g = $meter.Ring
        if ($Ratio -le 0) { $meter.Fill.Data = $null }
        elseif ($Ratio -ge 0.999) { $meter.Fill.Data = New-Object System.Windows.Media.EllipseGeometry([System.Windows.Point]::new($g.Cx, $g.Cy), $g.R, $g.R) }
        else { $meter.Fill.Data = New-RingArc $g.Cx $g.Cy $g.R -90 ([math]::Max(1.5, 360 * $Ratio)) }
        return
    }
    $meter.Fill.Width = [Math]::Max(6, [Math]::Round($meter.TrackWidth * $Ratio))
}

function Update-Meters {
    $u = Get-QpSystemUsage
    if ($u.DiskTotal -gt 0) {
        $script:MeterSpace.Value.Text = '{0} free' -f (Format-QpBytes $u.DiskFree)
        $script:MeterSpace.Caption.Text = 'of {0} on drive {1} - {2}% full' -f (Format-QpBytes $u.DiskTotal), $u.Drive, [int](100 * $u.DiskUsed / $u.DiskTotal)
        Set-Glance 'cleanup' 'drive' ('Drive {0}' -f $u.Drive) ('{0} free of {1}' -f (Format-QpBytes $u.DiskFree), (Format-QpBytes $u.DiskTotal)) -Ratio ($u.DiskUsed / $u.DiskTotal) -Tone $(if ($u.DiskFree / $u.DiskTotal -lt 0.1) { 'warn' } else { '' }) -Tip 'The bar is how full the drive is.'
        Set-MeterFill $script:MeterSpace ($u.DiskUsed / $u.DiskTotal)
    }
    if ($u.MemTotal -gt 0) { Set-MemoryTile $u.MemUsed $u.MemTotal }
    $t = Get-QpTotals
    if ($t.SpaceFreedBytes -gt 0 -or $t.MemoryFreedBytes -gt 0) {
        $parts = @()
        if ($t.SpaceFreedBytes -gt 0) { $parts += '{0} of space' -f (Format-QpBytes $t.SpaceFreedBytes) }
        if ($t.MemoryFreedBytes -gt 0) { $parts += '{0} of memory' -f (Format-QpBytes $t.MemoryFreedBytes) }
        $script:TotalsText.Text = 'Quietpane has freed ' + ($parts -join ' and ') + ' on this PC so far.'
        $script:TotalsText.Visibility = 'Visible'
    } else {
        $script:TotalsText.Visibility = 'Collapsed'
    }
}

function Get-ShortName([string]$Name) {
    # "13th Gen Intel(R) Core(TM) i7-13620H" -> "Intel Core i7-13620H"; "NVIDIA GeForce RTX 4060 Laptop GPU" -> "RTX 4060 Laptop GPU"
    $n = $Name -replace '\((R|TM)\)', '' -replace '^\s*\d+(st|nd|rd|th) Gen\s+', '' -replace '\s+CPU\s+@.*$', '' -replace '\s+with Radeon Graphics$', ''
    $n = $n -replace '^NVIDIA GeForce\s+', '' -replace '\s{2,}', ' '
    return $n.Trim()
}

function Set-MemoryTile([double]$Used, [double]$Total, $PromisedPct = $null) {
    <#
        Memory as one big number and a bar. Whichever is under more pressure - the memory in use, or
        what Windows has promised out to programs, which runs out first - decides the word, because
        either one can be what brings a PC to a crawl. The promised figure itself is in the list.
    #>
    if ($Total -le 0) { return }
    $t = $script:TileMemory
    $pct = 100 * $Used / $Total
    $t.Value.Text = '{0:N0}%' -f $pct
    Set-MeterFill $t ($Used / $Total)
    Set-TileMark $t 0.9
    $level = Get-MemoryLevel $pct $PromisedPct
    $t.Heat.Text = switch ($level) { 'high' { 'nearly full' } 'warn' { 'filling up' } default { 'plenty free' } }
    Set-TileState $t $level
    $t.Caption.Text = '{0} of {1} in use' -f (Format-QpBytes $Used), (Format-QpBytes $Total)
    $t.Heat.ToolTip = 'Memory in use is what the chips are holding. Promised is what Windows has undertaken to find if every program asks at once - it runs out first, and when it does the PC starts crawling however much memory is fitted.'
}

function Get-MemoryLevel([double]$Pct, $PromisedPct) {
    $worst = @(@($Pct, $PromisedPct) | Where-Object { $null -ne $_ } | ForEach-Object { [double]$_ } | Sort-Object -Descending)[0]
    if ($worst -ge 90) { 'high' } elseif ($worst -ge 80) { 'warn' } else { 'ok' }
}

function Get-HeatLine($Celsius, $MaxC = $null, [bool]$Stuck = $false, [string]$Kind = 'Chip') {
    <#
        A temperature as it is shown everywhere: the number, in the unit chosen in Settings, and a plain
        word, so heat never depends on colour alone. Nothing shared is "not shared", never a number.
    #>
    $dot = [char]0x00B7
    if ($null -eq $Celsius) { return [pscustomobject]@{ Text = 'not shared'; Level = 'none'; Shared = $false } }
    if ($Stuck) { return [pscustomobject]@{ Text = ('{0} {1} sensor not updating' -f (Format-QpTemp $Celsius), $dot); Level = 'none'; Shared = $true } }
    $h = if ($Kind -eq 'Drive') { Get-QpHeatWord -Celsius $Celsius -Kind Drive } else { Get-QpHeatWord -Celsius $Celsius -MaxC $MaxC }
    return [pscustomobject]@{ Text = ('{0} {1} {2}' -f (Format-QpTemp $Celsius), $dot, $h.Word); Level = $h.Level; Shared = $true }
}

function Set-HeatText($Block, $Celsius, $MaxC, [bool]$Stuck, [string]$Tip) {
    $h = Get-HeatLine $Celsius $MaxC $Stuck
    $Block.Text = if ($h.Shared) { $h.Text } else { 'temperature not shared' }
    $Block.Foreground = Get-Brush $script:HeatColours[$h.Level]
    if ($Stuck) { $Tip = 'This number has not changed at all for a while, so this PC''s sensor probably isn''t live. Treat it as unknown.' }
    $Block.ToolTip = $Tip
}

function Set-TileState($Tile, [string]$Level) {
    <#
        How this one reading stands, in two places at once: the bar turns red when something is actually
        wrong, and the line under it is coloured to match. Neither is ever alone - the line always says
        the same thing in words, so none of this depends on seeing colour.
    #>
    if (-not $Level) { $Level = 'none' }
    $brush = Get-Brush $script:StateBars[$Level]
    if ($Tile.Ring) { $Tile.Fill.Stroke = $brush } else { $Tile.Fill.Background = $brush }
    $Tile.Heat.Foreground = Get-Brush $script:HeatColours[$Level]
}

function Set-TileMark($Tile, $Ratio) {
    <# The notch on the bar or ring where this reading stops being ordinary. Hidden where there is no such point. #>
    if ($null -eq $Ratio) { $Tile.Mark.Visibility = 'Collapsed'; return }
    $r = [double]$Ratio
    if ($r -le 0 -or $r -ge 1) { $Tile.Mark.Visibility = 'Collapsed'; return }
    if ($Tile.Ring) {
        # A short line across the ring, at that point of the clock.
        $g = $Tile.Ring
        $a = (-90 + 360 * $r) * [Math]::PI / 180.0
        $inner = $g.R - $g.Thick / 2 - 3; $outer = $g.R + $g.Thick / 2 + 3
        $Tile.Mark.X1 = $g.Cx + $inner * [Math]::Cos($a); $Tile.Mark.Y1 = $g.Cy + $inner * [Math]::Sin($a)
        $Tile.Mark.X2 = $g.Cx + $outer * [Math]::Cos($a); $Tile.Mark.Y2 = $g.Cy + $outer * [Math]::Sin($a)
    } else {
        $Tile.Mark.Margin = Get-Thick ('{0},0,0,0' -f [math]::Round($Tile.TrackWidth * $r))
    }
    $Tile.Mark.Visibility = 'Visible'
}

function Show-BusyStrip($r) {
    <#
        One row of the programs working this PC hardest, drawn once for the whole panel.

        Each tile used to carry its own list, which meant the same three programs written out four
        times in four small columns - most of the reading on the tab, and none of it new. Merged, the
        processor and the graphics card are asked the same question and the loudest answer wins, so a
        game that is hammering the graphics card appears once with its real figure.
    #>
    $script:BusyRows.Children.Clear()
    $all = @()
    foreach ($p in @($r.CpuTop)) { if ($p) { $all += [pscustomobject]@{ Name = [string]$p.Name; Pct = [double]$p.Pct; What = 'processor' } } }
    foreach ($g in @($r.Gpus)) { foreach ($p in @($g.Top)) { if ($p) { $all += [pscustomobject]@{ Name = [string]$p.Name; Pct = [double]$p.Pct; What = 'graphics' } } } }
    # The same program can be busy on both; it is one program, so it is shown once, at its loudest.
    $top = @($all | Where-Object { $_.Name } | Group-Object Name | ForEach-Object {
            $best = @($_.Group | Sort-Object Pct -Descending)[0]
            [pscustomobject]@{ Name = $_.Name; Pct = $best.Pct; What = $best.What }
        } | Sort-Object Pct -Descending | Select-Object -First 3)
    if (-not $top.Count) { $script:BusyStrip.Visibility = 'Collapsed'; return }
    $script:BusyStrip.Visibility = 'Visible'
    foreach ($p in $top) {
        $row = New-Object System.Windows.Controls.StackPanel
        $row.Orientation = 'Horizontal'
        $row.Margin = Get-Thick '0,0,0,3'
        $name = New-Text (Get-ShortName $p.Name) 12 'Normal' '#0F1B1C' '0'
        $name.Width = 170
        $name.TextTrimming = 'CharacterEllipsis'
        $name.TextWrapping = 'NoWrap'
        $name.VerticalAlignment = 'Center'
        [void]$row.Children.Add($name)
        # A bar on the same scale for all three, so the gap between first and third is visible.
        $track = New-Object System.Windows.Controls.Border
        $track.Height = 8; $track.Width = 100
        $track.Background = Get-Brush '#EDE6D5'
        $track.CornerRadius = New-Object System.Windows.CornerRadius(4)
        $track.VerticalAlignment = 'Center'
        $bar = New-Object System.Windows.Controls.Border
        $bar.Height = 8
        $bar.Width = [math]::Max(4, [math]::Round(100 * [math]::Min(100, [math]::Max(0, $p.Pct)) / 100))
        $bar.HorizontalAlignment = 'Left'
        $bar.Background = Get-Brush $script:BarColours.ok
        $bar.CornerRadius = New-Object System.Windows.CornerRadius(4)
        $track.Child = $bar
        [void]$row.Children.Add($track)
        $what = if ($p.What -eq 'graphics') { 'the graphics card' } else { 'the processor' }
        $fig = New-Text ('{0:N0}% of {1}' -f $p.Pct, $what) 12 'Normal' '#4B5B5C' '10,0,0,0'
        $fig.VerticalAlignment = 'Center'
        [void]$row.Children.Add($fig)
        [void]$script:BusyRows.Children.Add($row)
    }
}

# What the Health tab last heard, kept in the window only. The slow ones (battery wear, the drive, Windows'
# stability record, free space) arrive every five minutes; the live reading every two seconds.
$script:BatteryHealth = $null   # how much the battery holds compared with new
$script:DriveLast = $null       # the last drive reading
$script:DriveRead = $false      # whether the drive has been asked yet at all - "not yet" is not "nothing to say"
$script:SteadyLast = $null      # Windows' own stability record
$script:SteadyRead = $false
$script:SpaceLast = $null       # free and total bytes on the drive Windows is on
$script:FactsLast = $null       # what the PC is: cores, memory, model, Windows, screens, power plan
$script:LastReading = $null     # the latest live reading

function Update-DriveCard($d) {
    <# The drive's slow story - Windows' verdict, wear, hours, how much written - into the list. #>
    $script:DriveLast = $d
    $script:DriveRead = $true
    Update-HealthDetails
}

# The last two minutes of readings, kept in the window and nowhere else. Nothing is drawn from it on the
# page any more; it answers "how high did it go just now?" when you point at a ring or a number.
$script:LiveHistory = New-Object System.Collections.ArrayList
$script:LiveHistoryMax = 60

function Add-LiveHistory($r) {
    if (-not $r) { return }
    $gpu = @($r.Gpus) | Select-Object -First 1
    [void]$script:LiveHistory.Add([pscustomobject]@{
        Cpu = $r.CpuUsage
        Gpu = $(if ($gpu) { $gpu.Usage } else { $null })
        Mem = $(if ($r.MemTotal -gt 0 -and $null -ne $r.MemUsed) { 100 * $r.MemUsed / $r.MemTotal } else { $null })
        Disk = $r.DiskBusyPct
    })
    while ($script:LiveHistory.Count -gt $script:LiveHistoryMax) { $script:LiveHistory.RemoveAt(0) }
    $h = @($script:LiveHistory)
    foreach ($pair in @(@($script:TileCpu, 'Cpu'), @($script:TileGpu, 'Gpu'), @($script:TileMemory, 'Mem'), @($script:TileDisk, 'Disk'))) {
        $vals = @($h | ForEach-Object { $_.($pair[1]) } | Where-Object { $null -ne $_ } | ForEach-Object { [double]$_ })
        if ($vals.Count -lt 2) { continue }
        $peak = ($vals | Measure-Object -Maximum).Maximum
        Set-MoreInfo $pair[0].Value ('Highest in the last {0}: {1:N0}%.' -f (Format-QpSpan ($vals.Count * 2)), $peak)
    }
}

function Update-HealthDetails {
    <#
        The list on the right of the Health tab, drawn afresh from what was last heard. A reading this
        PC does not share is left out, or says "not shared" where knowing that is useful - never a zero.
        The rings and big numbers say how hard things are working; the list adds what they cannot.
    #>
    if (-not $script:Details) { return }
    $r = $script:LastReading
    $f = $script:FactsLast
    $dot = [char]0x00B7
    $rate = { param($b) Format-QpRate $b }
    foreach ($box in $script:Details.Values) { Clear-DetailsBox $box }

    # Processor
    $b = $script:Details.Processor
    if ($r) {
        [void](Add-DetailRow $b 'Name' (Get-ShortName $r.CpuName))
        if ($f) {
            $ct = @($(if ($f.Cores) { '{0} cores' -f $f.Cores }), $(if ($f.Threads) { '{0} threads' -f $f.Threads }) | Where-Object { $_ })
            [void](Add-DetailRow $b 'Cores' ($ct -join ', ') -Tip 'Cores are the processor''s own workers; threads are how many things it can juggle at once. Windows calls threads logical processors.')
        }
        [void](Add-DetailRow $b 'Speed right now' $(if ($r.SpeedMhz) { '{0:N0} MHz' -f $r.SpeedMhz } else { $null }) -Tip 'How fast it is running this moment. It slows itself down when there is little to do, to save power - that is normal, not a fault.')
        $heat = Get-HeatLine $r.CpuTempC $null ([bool]$r.CpuTempStuck)
        $zone = if ($r.CpuTempSource) { " ($($r.CpuTempSource))" } else { '' }
        [void](Add-DetailRow $b 'Temperature' $(if ($heat.Shared) { $heat.Text } else { $null }) -Tone $heat.Level -ShowMissing -Tip "From Windows' own thermal sensor$zone. On some PCs that is the processor itself, on others a sensor close to it, so treat it as a guide.")
        if ($r.CpuThrottled) { [void](Add-DetailRow $b 'Held back to cool off' ('running at {0:N0}% of its speed' -f $r.CpuLimitPct) -Tone 'warn') }
    }

    # Graphics - one set of rows per card; with two, each card's rows sit under its own name.
    $b = $script:Details.Graphics
    $gpus = @($(if ($r) { $r.Gpus }) | Where-Object { $_ })
    foreach ($g in $gpus) {
        if ($gpus.Count -gt 1) { Add-DetailHeading $b (Get-ShortName $g.Name) }
        else { [void](Add-DetailRow $b 'Name' (Get-ShortName $g.Name)) }
        [void](Add-DetailRow $b 'Busy' $(if ($null -ne $g.Usage) { '{0:N0}%' -f $g.Usage } else { $null }) -Ratio $(if ($null -ne $g.Usage) { $g.Usage / 100 } else { $null }))
        [void](Add-DetailRow $b 'Graphics clock' $(if ($g.EngineClockMhz) { '{0:N0} MHz' -f $g.EngineClockMhz } else { $null }) -Tip 'How fast its graphics engine is running this moment, as the graphics driver reports it. It drops right down when there is little to draw.')
        [void](Add-DetailRow $b 'Video memory clock' $(if ($g.MemoryClockMhz) { '{0:N0} MHz' -f $g.MemoryClockMhz } else { $null }) -Tip 'The speed of its own memory this moment, as the graphics driver reports it.')
        if ($null -ne $g.FanRpm) { [void](Add-DetailRow $b 'Fan' $(if ($g.FanRpm -gt 0) { '{0:N0} RPM' -f $g.FanRpm } else { 'stopped' }) -Tip 'The graphics card''s own fan, as its driver reports it. Many cards stop the fan altogether when they are cool.') }
        $heat = Get-HeatLine $g.TempC $g.TempMaxC
        # Built-in graphics share the processor's cooling and never report their own heat, so saying
        # "not shared" there would only be noise. A graphics card that says nothing is worth knowing.
        [void](Add-DetailRow $b 'Temperature' $(if ($heat.Shared) { $heat.Text } else { $null }) -Tone $heat.Level -ShowMissing:([bool]$g.Discrete) -Tip 'From the graphics driver - the same reading Task Manager shows. On laptops the graphics card often sleeps when it isn''t needed, and then says nothing.')
        if ($g.Discrete -and $g.DedicatedTotal -gt 0) {
            [void](Add-DetailRow $b 'Video memory' ('{0:N0}% of {1}' -f (100 * $g.DedicatedUsed / $g.DedicatedTotal), (Format-QpBytes $g.DedicatedTotal)) -Ratio ($g.DedicatedUsed / $g.DedicatedTotal))
        } elseif ($g.SharedTotal -gt 0) {
            [void](Add-DetailRow $b 'Video memory' ('{0:N0}%, borrowed from memory' -f (100 * $g.SharedUsed / $g.SharedTotal)) -Ratio ($g.SharedUsed / $g.SharedTotal))
        }
    }

    # Memory
    $b = $script:Details.Memory
    if ($r -and $r.MemTotal -gt 0 -and $null -ne $r.MemUsed) {
        $level = Get-MemoryLevel (100 * $r.MemUsed / $r.MemTotal) $r.CommitPct
        [void](Add-DetailRow $b 'In use' ('{0} of {1}' -f (Format-QpBytes $r.MemUsed), (Format-QpBytes $r.MemTotal)) -Ratio ($r.MemUsed / $r.MemTotal) -Tone $(if ($level -eq 'ok') { '' } else { $level }))
    }
    if ($f) {
        [void](Add-DetailRow $b 'Type' $f.MemoryType)
        [void](Add-DetailRow $b 'Speed' $(if ($f.MemorySpeedMTs) { '{0:N0} MT/s' -f $f.MemorySpeedMTs } else { $null }) -Tip 'The speed the memory is set to run at, as Windows reports it - the same figure Task Manager shows.')
        if ($f.MemorySticks -and $f.MemorySlots) { [void](Add-DetailRow $b 'Slots used' ('{0} of {1}' -f $f.MemorySticks, $f.MemorySlots) -Tip 'How many of the memory slots on the board have a stick in them, as the board itself reports it.') }
        elseif ($f.MemorySticks) { [void](Add-DetailRow $b 'Sticks fitted' ('{0}' -f $f.MemorySticks)) }
    }
    if ($r -and $null -ne $r.CommitPct) {
        [void](Add-DetailRow $b 'Promised to programs' ('{0}%' -f $r.CommitPct) -Ratio ($r.CommitPct / 100) -Tone $(if ($r.CommitPct -ge 90) { 'high' } elseif ($r.CommitPct -ge 80) { 'warn' } else { '' }) -Tip 'What Windows has undertaken to find if every program asks for its share at once. It runs out before the memory does, and when it does the PC starts crawling.')
    }

    # The drive Windows is on: its slow story, and how full it is.
    $b = $script:Details.Drive
    $d = $script:DriveLast
    if ($d) {
        if ($d.Health -and $d.Health -ne 'Healthy') { [void](Add-DetailRow $b "Windows' verdict" 'Needs attention - back up your files soon' -Tone 'high') }
        elseif ($d.Health) { [void](Add-DetailRow $b "Windows' verdict" 'Healthy' -Tone 'good' -Tip "Windows' own verdict on the drive, from what the drive reports about itself.") }
        [void](Add-DetailRow $b 'Model' ((@($d.Name, $(if ($d.Media) { "($($d.Media))" })) | Where-Object { $_ }) -join ' '))
        $heat = Get-HeatLine $d.TempC $null $false 'Drive'
        # Missing only because Windows keeps its own record from ordinary accounts: say that, not "not shared".
        $needsAdmin = ("$($d.Availability)" -eq 'NeedsAdmin')
        if (-not $heat.Shared -and $needsAdmin) { [void](Add-DetailRow $b 'Temperature' 'needs admin rights to read' -Tone 'none' -Tip "This drive doesn't report its temperature itself, and Windows keeps its own record of it for administrators.") }
        else { [void](Add-DetailRow $b 'Temperature' $(if ($heat.Shared) { $heat.Text } else { $null }) -Tone $heat.Level -ShowMissing -Tip $(if ($d.FromDrive) { 'Asked of the drive itself, so it moves with what the drive is doing.' } else { "Windows' own figure for this drive. Some storage drivers report the same number whatever is happening, so treat it as a guide." })) }
        if ($null -ne $d.WearPct) { [void](Add-DetailRow $b 'Rated life used' ('{0}%' -f $d.WearPct) -Ratio ([math]::Min(100, $d.WearPct) / 100) -Tone $(if ($d.WearPct -ge 90) { 'warn' } else { '' }) -Tip 'How much of the writing the maker rates this drive for has been used. Under 100% is within that.') }
        elseif ($needsAdmin) { [void](Add-DetailRow $b 'Rated life used' 'needs admin rights to read' -Tone 'none') }
        if ($d.PowerOnHours) { [void](Add-DetailRow $b 'Switched on for' ('about {0:N0} hours' -f $d.PowerOnHours)) }
        if ($d.BytesWritten) { [void](Add-DetailRow $b 'Written to it so far' (Format-QpBytes $d.BytesWritten)) }
    } elseif ($script:DriveRead) {
        [void](Add-DetailRow $b "Windows' verdict" $null -ShowMissing)
    }
    if ($r) {
        $tipAll = 'Counted across all the drives in this PC, as the busy figure is. Windows'' own figure, the one Task Manager uses.'
        [void](Add-DetailRow $b 'Reading right now' (& $rate $r.DiskReadBps) -Tip $tipAll)
        [void](Add-DetailRow $b 'Writing right now' (& $rate $r.DiskWriteBps) -Tip $tipAll)
    }
    $s = $script:SpaceLast
    if ($s -and $s.Total -gt 0) {
        $freeRatio = $s.Free / $s.Total
        [void](Add-DetailRow $b 'Space' ('{0} free of {1}' -f (Format-QpBytes $s.Free), (Format-QpBytes $s.Total)) -Ratio (1 - $freeRatio) -Tone $(if ($freeRatio -lt 0.05) { 'high' } elseif ($freeRatio -lt 0.1) { 'warn' } else { '' }) -Tip 'The bar is how full the drive is.')
    }

    # Battery - laptops only. A desktop, or a battery that says nothing, has no box at all.
    $b = $script:Details.Battery
    $bat = if ($r) { $r.Battery } else { $null }
    if ($bat) {
        [void](Add-DetailRow $b 'Charge' ('{0}%' -f $bat.Percent) -Ratio ($bat.Percent / 100))
        [void](Add-DetailRow $b 'Power' $(if ($bat.Charging) { 'Charging' } elseif ($bat.PluggedIn) { 'Plugged in' } else { 'On battery' }))
        # What the cell itself says it is giving or taking, and how long that leaves. Worked out from the
        # charge and the draw just measured - Windows' own guess is not used, because on mains it is made up.
        if ($null -ne $bat.Watts) {
            [void](Add-DetailRow $b $(if ($bat.Direction -eq 'charging') { 'Going in' } else { 'Drawing' }) ('{0:N1} W' -f $bat.Watts))
            if ($bat.MinutesLeft) { [void](Add-DetailRow $b 'Time left at this rate' ('about ' + (Format-QpSpan ($bat.MinutesLeft * 60)))) }
        }
        $h = $script:BatteryHealth
        if ($h) {
            $tip = "Built to hold {0} Wh; it holds {1} Wh now. Every battery slowly loses capacity with age - below about 80% you may notice it runs out sooner. That's wear, not a fault." -f $h.DesignWh, $h.FullWh
            [void](Add-DetailRow $b 'Holds, compared with new' ('{0}%' -f $h.Percent) -Ratio ([math]::Min(100, $h.Percent) / 100) -Tone $(if ($h.Percent -lt 60) { 'warn' } else { '' }) -Tip $tip)
            if ($h.Cycles) { [void](Add-DetailRow $b 'Charge cycles' ('about {0:N0}' -f $h.Cycles)) }
        }
    }

    # Network - how fast this PC is sending and receiving, from Windows' own counters. Only real Wi-Fi and
    # wired cards are counted; virtual ones (VPNs, Hyper-V, WSL) would count the same traffic twice.
    $b = $script:Details.Network
    if ($r) {
        $netTip = 'Windows'' own count of what goes through the card - the figure Task Manager shows. Quietpane connects to nothing to measure it.'
        if ($null -eq $r.Network) { [void](Add-DetailRow $b 'Speed' $null -ShowMissing) }
        elseif (-not @($r.Network).Count) { [void](Add-DetailRow $b 'Connection' 'not connected' -Tone 'none') }
        else { foreach ($n in @($r.Network)) { [void](Add-DetailRow $b $n.Kind ('{0} down, {1} up' -f (& $rate $n.DownBps), (& $rate $n.UpBps)) -Tip $netTip) } }
    }

    # Power and fans
    $b = $script:Details.Power
    if ($f) { [void](Add-DetailRow $b 'Power plan' $f.PowerPlan -Tip 'Windows'' power plan, as powercfg reports it.') }
    if ($r -or $f) { [void](Add-DetailRow $b 'Fan speed' 'not shared by the maker' -Tone 'none' -Tip 'Your PC''s maker doesn''t share fan speed with Windows. The maker''s own app may show it, using a driver of its own - Quietpane installs no drivers, and won''t guess.') }

    # This PC - what it is, and Windows' own record of how steady it has been.
    $b = $script:Details.ThisPC
    if ($f) {
        [void](Add-DetailRow $b 'Maker and model' ((@($f.Maker, $f.Model) | Where-Object { $_ }) -join ' '))
        $win = (@($f.Windows, $f.WindowsVersion) | Where-Object { $_ }) -join ' '
        if ($win -and $f.WindowsBuild) { $win += ' (build ' + $f.WindowsBuild + ')' }
        [void](Add-DetailRow $b 'Windows' $win)
        $screens = @($f.Screens | Where-Object { $_ })
        [void](Add-DetailRow $b $(if ($screens.Count -gt 1) { 'Screens' } else { 'Screen' }) ($screens -join '; ') -Tip 'What each graphics adapter says it is showing right now: the picture''s size in dots, and how many times a second it is redrawn.')
    }
    $st = $script:SteadyLast
    if ($st -and $st.Available -and $null -ne $st.Score) {
        $when = if ($st.ScoreWhen) { ', as of ' + (Format-QpWhen $st.ScoreWhen) } else { '' }
        [void](Add-DetailRow $b "Windows' stability score" ('{0:N1} / 10 {1} {2}{3}' -f $st.Score, $dot, $st.Word, $when) -Ratio ([double]$st.Score / 10) -Tone $(if ($st.Score -lt 7) { 'warn' } else { '' }) -Tip "Windows' own score, out of ten, from the record behind Reliability Monitor - Quietpane does not work it out. It drops on a day something crashed and climbs back as quiet days pass, so it is a shape over weeks rather than a verdict on today.")
    } elseif ($script:SteadyRead) {
        [void](Add-DetailRow $b "Windows' stability score" $(if ($st -and $st.Available) { "Windows hasn't worked one out yet" } else { "Windows hasn't kept a record on this PC" }) -Tone 'none')
    }
    if ($st -and $st.Available) {
        $broke = [int]$st.Crashes + [int]$st.Hangs
        $worst = @($st.Programs | Select-Object -First 1)
        $what = if ($broke -eq 0) { 'none' } else {
            $x = if ($broke -eq 1) { '1 program' } else { "$broke programs" }
            if ($worst -and $worst[0].Count -gt 1) { "$x, most often $($worst[0].Name)" } elseif ($worst) { "$x, including $($worst[0].Name)" } else { $x }
        }
        [void](Add-DetailRow $b ('Stopped working, last {0} days' -f $st.Days) $what -Tip 'Programs that crashed or stopped responding, from the event log. Windows Update and installer entries are left out, because an update that installed is not a problem.')
        if ($st.SuddenStops -gt 0) { [void](Add-DetailRow $b 'PC stopped without warning' $(if ($st.SuddenStops -eq 1) { 'once' } else { "$($st.SuddenStops) times" }) -Tone 'warn') }
        if ($st.BlueScreens -gt 0) { [void](Add-DetailRow $b 'Blue screens' "$($st.BlueScreens)" -Tone 'warn') }
    }
    if ($st -and $st.Uptime) { [void](Add-DetailRow $b 'Awake for' (Format-QpSpan ([double]$st.Uptime.TotalSeconds))) }
}

# How hot it was, as one colour getting darker and one bar getting taller. Two encodings of the same
# thing, so it still reads without colour vision, and a legend names each step in words as well.
# Checked with the palette validator: one hue (14 degrees of spread), lightness steps of 0.06 or more,
# and the palest step still clears the card it sits on.
$script:SessionBandColours = @{
    quiet   = '#CFAB60'
    hot     = '#AB7409'
    veryhot = '#5E3A03'
    gap     = '#E6DFCC'
}
$script:SessionBandHeights = @{ quiet = 8; hot = 15; veryhot = 22; gap = 0 }
# Being held back to cool off is a different measurement, so it gets its own thin row underneath
# rather than pretending to be a fourth level of heat.
$script:SessionHeldColour = 'held'

function Draw-SessionTimeline($Panel, $Watch) {
    <#
        The session end to end: one column per slice of time, coloured by the worst the PC got in it.
        Worst, not average, because an average hides the very spell this exists to show. A slice nobody
        watched stays the colour of the track, so a gap looks like a gap.
    #>
    $Panel.Children.Clear()
    if (-not $Watch) { return }
    $bands = @(Get-QpSessionBands -Watch $Watch -Columns 96)
    if (-not $bands.Count) { return }
    # The heat row: a column per slice, growing taller and darker as it got hotter, on a quiet track.
    $strip = New-Object System.Windows.Controls.StackPanel
    $strip.Orientation = 'Horizontal'
    $strip.Margin = Get-Thick '0,8,0,0'
    # No track behind it: a stretch nobody watched is simply empty, which is what it means, and it
    # cannot then be mistaken for the palest step of the heat scale.
    $strip.Height = 22
    foreach ($b in $bands) {
        $cell = New-Object System.Windows.Controls.Border
        $cell.Width = 4
        $cell.Height = $script:SessionBandHeights[[string]$b.Heat]
        $cell.VerticalAlignment = 'Bottom'
        if ($cell.Height -gt 0) { $cell.Background = Get-Brush $script:SessionBandColours[[string]$b.Heat] }
        [void]$strip.Children.Add($cell)
    }
    [System.Windows.Automation.AutomationProperties]::SetName($strip, 'How hot the PC was, from the start of the session to the end')
    [void]$Panel.Children.Add($strip)
    # The second row: when the processor was being held back to cool off.
    if (@($bands | Where-Object { $_.Held }).Count) {
        $held = New-Object System.Windows.Controls.StackPanel
        $held.Orientation = 'Horizontal'
        $held.Margin = Get-Thick '0,2,0,0'
        foreach ($b in $bands) {
            $cell = New-Object System.Windows.Controls.Border
            $cell.Width = 4; $cell.Height = 6
            if ($b.Held) { $cell.Background = Get-Brush $script:SessionHeldColour }
            [void]$held.Children.Add($cell)
        }
        [System.Windows.Automation.AutomationProperties]::SetName($held, 'When the processor was held back to cool off')
        [void]$Panel.Children.Add($held)
    }
    $from = Get-QpStamp 'HH:mm' ([datetime]$Watch.Started)
    $to = if ($Watch.Ended) { Get-QpStamp 'HH:mm' ([datetime]$Watch.Ended) } else { 'now' }
    $axis = New-Object System.Windows.Controls.Grid
    foreach ($width in '*', 'Auto') { $c = New-Object System.Windows.Controls.ColumnDefinition; $c.Width = $script:GridLength.ConvertFromInvariantString($width); [void]$axis.ColumnDefinitions.Add($c) }
    $left = New-Text $from 11 'Normal' '#66706F' '0,3,0,0'
    $right = New-Text $to 11 'Normal' '#66706F' '0,3,0,0'
    [System.Windows.Controls.Grid]::SetColumn($right, 1)
    [void]$axis.Children.Add($left); [void]$axis.Children.Add($right)
    $axis.Width = $bands.Count * 4
    $axis.HorizontalAlignment = 'Left'
    [void]$Panel.Children.Add($axis)

    # The legend: only what this session actually had, each with its word beside its colour.
    $seen = @($bands | ForEach-Object { $_.Heat } | Select-Object -Unique)
    $legend = New-Object System.Windows.Controls.WrapPanel
    $legend.Margin = Get-Thick '0,6,0,0'
    function Add-Key([string]$Colour, [string]$Word, [int]$Height) {
        $item = New-Object System.Windows.Controls.StackPanel
        $item.Orientation = 'Horizontal'
        $item.Margin = Get-Thick '0,0,14,0'
        $key = New-Object System.Windows.Controls.Border
        $key.Width = 11; $key.Height = $Height
        # "Not watched" is drawn as nothing, so its key is an empty outline rather than a colour.
        if ($Colour) { $key.Background = Get-Brush $Colour }
        else { $key.BorderBrush = Get-Brush '#B9C0BE'; $key.BorderThickness = Get-Thick '1' }
        $key.VerticalAlignment = 'Center'
        $key.Margin = Get-Thick '0,0,5,0'
        [void]$item.Children.Add($key)
        [void]$item.Children.Add((New-Text $Word 11.5 'Normal' '#4B5B5C' '0'))
        [void]$legend.Children.Add($item)
    }
    foreach ($state in 'veryhot', 'hot', 'quiet', 'gap') {
        if ($seen -notcontains $state) { continue }
        $word = @($bands | Where-Object { $_.Heat -eq $state })[0].Word
        $colour = if ($state -eq 'gap') { '' } else { $script:SessionBandColours[$state] }
        # The key is the height of its own column, so the legend shows the shape as well as the colour.
        Add-Key $colour $word ([math]::Max(9, $script:SessionBandHeights[$state]))
    }
    if (@($bands | Where-Object { $_.Held }).Count) { Add-Key $script:SessionHeldColour 'held back to cool off' 6 }
    [void]$Panel.Children.Add($legend)
}

function Update-SteadyCard($r) {
    <#
        Windows' own record of how steady this PC has been - its score out of ten, what has crashed, how
        long the PC has been awake - into the This PC list. Where Windows kept no score, the list says so.
    #>
    $script:SteadyLast = $r
    $script:SteadyRead = $true
    Update-HealthDetails
}

function Show-SessionAlerts($alerts) {
    <#
        Something worth interrupting for, said once. It goes on the status line, and onto the taskbar
        icon while the window is out of sight - unless a "came back" badge is already there, which is
        about a choice you made and outranks a passing warm spell.
    #>
    $alerts = @($alerts | Where-Object { $_ })
    if (-not $alerts.Count) { return }
    $ui.Status.Text = $alerts[0].Text
    [System.Windows.Automation.AutomationProperties]::SetName($ui.Status, $ui.Status.Text)
    $ui.LogBox.AppendText(('[{0}] WARN    {1}' -f (Get-Date -Format 'HH:mm:ss'), $alerts[0].Text) + [Environment]::NewLine)
    if ($window.WindowState -eq 'Minimized' -and -not ($script:CameBack -and $script:CameBack.Count)) {
        try {
            if (-not $window.TaskbarItemInfo) { $window.TaskbarItemInfo = New-Object System.Windows.Shell.TaskbarItemInfo }
            $n = @($script:SessionWatch.Alerts).Count
            $window.TaskbarItemInfo.Overlay = New-BadgeImage ([int]$n)
            $window.TaskbarItemInfo.Description = 'Quietpane: ' + $alerts[0].Text
            $window.Title = 'Quietpane - ' + $alerts[0].Text
            $script:AlertBadge = $true
        } catch { }
    }
}

function Clear-AlertBadge {
    <# You have seen it, so the badge goes - putting back the "came back" one if that is waiting. #>
    if (-not $script:AlertBadge) { return }
    $script:AlertBadge = $false
    Update-TaskbarBadge $script:CameBack
}

function Update-SessionCard {
    <# The session card: what has been watched so far, in the same words as the summary at the end. #>
    $script:SessionShownAt = Get-Date
    $script:SessionLines.Children.Clear()
    Draw-SessionTimeline $script:SessionChart $(if ($script:SessionWatch) { $script:SessionWatch } else { $script:SessionLastWatch })
    # There is something worth writing up once there are two readings to compare.
    $enough = ($script:SessionWatch -and $script:SessionWatch.Samples -ge 2) -or ($script:SessionLastWatch -and $script:SessionLastWatch.Samples -ge 2)
    $script:BtnSessionSave.Visibility = if ($enough) { 'Visible' } else { 'Collapsed' }
    if (-not $script:SessionWatch) {
        $script:BtnSession.Content = 'Watch this session'
        $script:SessionHead.Text = 'Quietpane can keep an eye on how your PC holds up while you work.'
        $script:SessionHead.FontWeight = 'Normal'
        if ($script:SessionLast) {
            foreach ($line in @($script:SessionLast.Lines)) { [void]$script:SessionLines.Children.Add((New-Text $line 12.5 'Normal' '#4B5B5C' '0,2,0,0')) }
            $script:SessionHead.Text = $script:SessionLast.Headline
            $script:SessionHead.FontWeight = 'SemiBold'
        }
        return
    }
    $s = Get-QpSessionSummary -Watch $script:SessionWatch
    $script:BtnSession.Content = 'Stop watching'
    $script:SessionHead.Text = $s.Headline
    $script:SessionHead.FontWeight = 'SemiBold'
    # Anything worth interrupting for, at the top, in the colour that matches how much it matters.
    foreach ($a in @($script:SessionWatch.Alerts)) {
        $t = New-Text ('{0}   ({1})' -f $a.Text, (Get-QpStamp 'HH:mm' $a.At)) 12.5 'SemiBold' $script:HeatColours[$a.Level] '0,2,0,0'
        [void]$script:SessionLines.Children.Add($t)
    }
    foreach ($line in @($s.Lines)) { [void]$script:SessionLines.Children.Add((New-Text $line 12.5 'Normal' '#4B5B5C' '0,2,0,0')) }
}

function Switch-SessionWatch {
    <# Starts or stops the session record. Nothing is written down either way. #>
    if ($script:SessionWatch) {
        $script:SessionLastWatch = Stop-QpSessionWatch -Watch $script:SessionWatch
        $script:SessionLast = Get-QpSessionSummary -Watch $script:SessionLastWatch
        $script:SessionWatch = $null
        Clear-AlertBadge
        $ui.Status.Text = 'Stopped watching. ' + $script:SessionLast.Headline
    } else {
        $script:SessionWatch = New-QpSessionWatch -IntervalSeconds 10
        $script:SessionLast = $null
        $script:SessionLastWatch = $null
        [void]$script:Live.Wake.Set()   # start reading now rather than at the next turn of the loop
        $ui.Status.Text = 'Watching how this PC holds up. It stops when you close Quietpane.'
    }
    Update-SessionCard
}

function Save-SessionReport {
    <# One page on the Desktop, and then opened, so a session can outlive the window. #>
    if (Test-Busy) { return }
    $watch = if ($script:SessionWatch) { $script:SessionWatch } else { $script:SessionLastWatch }
    if (-not $watch -or $watch.Samples -lt 2) {
        [void][System.Windows.MessageBox]::Show('There is nothing to write up yet. Give it a minute of watching first.', 'Quietpane')
        return
    }
    $steady = if ($script:Live.Health) { $script:Live.Health.Steady } else { $null }
    $ui.LogBox.AppendText([Environment]::NewLine)
    Start-Work -StatusText 'Writing up this session...' -Params @{ Watch = $watch; Steady = $steady } -Work {
        param($Watch, $Steady)
        Save-QpSessionReport -Watch $Watch -Steady $Steady
    } -OnDone {
        param($r)
        $path = @($r | Where-Object { $_ -is [string] -and $_ -like '*.html' })[-1]
        if (-not $path) { return }
        $ui.Status.Text = 'Saved to your Desktop: ' + (Split-Path $path -Leaf)
        Open-AsUser $path
    }
}

function Update-LiveTiles($r) {
    <#
        Paints one reading onto the verdict, the two rings, the two big numbers, the busiest list and the
        details list. Each reading says how it stands in words as well as colour. Anything this PC doesn't
        share is shown as "not shared", never as a zero - a zero looks like an answer.
    #>
    if (-not $r) { return }
    $script:LastReading = $r
    Add-LiveHistory $r
    Show-BusyStrip $r

    $v = Get-QpLiveVerdict -Reading $r
    $script:VerdictText.Text = $v.Text
    $script:VerdictText.Foreground = Get-Brush $(if ($v.Level -eq 'ok' -or $v.Level -eq 'none') { '#0F1B1C' } else { $script:HeatColours[$v.Level] })
    $script:VerdictDot.Fill = Get-Brush $script:HeatColours[$v.Level]
    # Why, one step away: shown when you point at the sentence, and read out by screen readers.
    if ($v.Why) { Set-MoreInfo $script:VerdictText $v.Why } else { $script:VerdictText.ToolTip = $null; [System.Windows.Automation.AutomationProperties]::SetHelpText($script:VerdictText, '') }

    # PROCESSOR - how hard it is working, and how warm it got doing it.
    $t = $script:TileCpu
    if ($null -ne $r.CpuUsage) { $t.Value.Text = '{0:N0}%' -f $r.CpuUsage; Set-MeterFill $t ($r.CpuUsage / 100) } else { $t.Value.Text = 'not shared'; Set-MeterFill $t 0 }
    Set-TileMark $t 0.8
    $t.Caption.Text = Get-ShortName $r.CpuName
    $zone = if ($r.CpuTempSource) { " ($($r.CpuTempSource))" } else { '' }
    Set-HeatText $t.Heat $r.CpuTempC $null ([bool]$r.CpuTempStuck) ("From Windows' own thermal sensor$zone. On some PCs that is the processor itself, on others a sensor close to it, so treat it as a guide. Laptops often run hot when busy - it's only a worry if it stays very hot while the PC is doing nothing.")
    Set-TileState $t (Get-QpHeatWord -Celsius $(if ($r.CpuTempStuck) { $null } else { $r.CpuTempC })).Level
    # Windows holding the processor back to cool it: the moment a game suddenly stutters for no reason.
    # The only thing allowed to break the pattern, because it is the only one worth stopping for.
    if ($r.CpuThrottled) {
        $t.Extra.Text = 'Held back to cool off - running at {0:N0}% of its speed' -f $r.CpuLimitPct
        $t.Extra.Foreground = Get-Brush $script:HeatColours.warn
        $t.Extra.FontWeight = 'SemiBold'
        $t.Extra.ToolTip = 'Windows is holding the processor back to shed heat, so things can feel slower until it cools. Common on laptops during games. Clear vents and a hard, flat surface help. Slowing down done inside the chip itself is not visible to Windows, so this cannot catch every case.'
        $t.Extra.Visibility = 'Visible'
    } else {
        $t.Extra.Visibility = 'Collapsed'
    }

    # GRAPHICS - the same two questions. Its memory, and a second card's details, are in the list.
    $gpus = @($r.Gpus)
    $g = $gpus | Select-Object -First 1
    $t = $script:TileGpu
    if ($g) {
        $t.Value.Text = '{0:N0}%' -f $g.Usage
        Set-MeterFill $t ($g.Usage / 100)
        Set-TileMark $t 0.8
        $t.Caption.Text = Get-ShortName $g.Name
        $tip = if ($g.TempMaxC) { 'From the graphics driver - the same reading Task Manager shows. The driver says this card is built for up to {0}.' -f (Format-QpTemp $g.TempMaxC) } else { 'From the graphics driver - the same reading Task Manager shows.' }
        if ($null -eq $g.TempC -and -not $g.Discrete) { $tip = 'Built-in graphics share the processor''s cooling, so the driver doesn''t report its own temperature.' }
        elseif ($null -eq $g.TempC) { $tip = 'The driver isn''t sharing a temperature right now. On laptops the graphics card often sleeps when it isn''t needed.' }
        Set-HeatText $t.Heat $g.TempC $g.TempMaxC $false $tip
        Set-TileState $t (Get-QpHeatWord -Celsius $g.TempC -MaxC $g.TempMaxC).Level
        # Gaming laptops have two: say how busy the other one is, quietly.
        $other = $gpus | Select-Object -Skip 1 -First 1
        if ($other) {
            $t.Extra.Text = 'Also {0}: {1:N0}%' -f (Get-ShortName $other.Name), $other.Usage
            $t.Extra.Foreground = Get-Brush '#66706F'; $t.Extra.FontWeight = 'Normal'
            $t.Extra.Visibility = 'Visible'
        } else { $t.Extra.Visibility = 'Collapsed' }
    } else {
        $t.Value.Text = 'not shared'
        $t.Caption.Text = 'This PC keeps no graphics figures.'
        $t.Heat.Text = ''
        $t.Extra.Visibility = 'Collapsed'
        Set-MeterFill $t 0; Set-TileMark $t $null
    }

    if ($null -ne $r.MemUsed) { Set-MemoryTile $r.MemUsed $r.MemTotal $r.CommitPct }

    # THE DRIVE - how busy it is, and how warm. A drive flat out while the processor idles is what
    # "slow" almost always turns out to be.
    $t = $script:TileDisk
    if ($null -ne $r.DiskBusyPct) {
        $t.Value.Text = '{0:N0}%' -f $r.DiskBusyPct
        Set-MeterFill $t ($r.DiskBusyPct / 100)
        Set-TileMark $t 0.9
        $t.Caption.Text = 'of the time reading or writing'
    } else {
        $t.Value.Text = 'not shared'
        $t.Caption.Text = 'This PC keeps no figure for it.'
        Set-MeterFill $t 0; Set-TileMark $t $null
    }
    $d = $script:DriveLast
    if ($d -and $null -ne $d.TempC) {
        $h = Get-HeatLine $d.TempC $null $false 'Drive'
        $t.Heat.Text = $h.Text
        Set-TileState $t $h.Level
        $t.Heat.ToolTip = $(if ($d.FromDrive) { 'Asked of the drive itself, so it moves with what the drive is doing.' } else { "Windows' own figure for this drive. Some storage drivers report the same number whatever is happening, so treat it as a guide." })
    } elseif (-not $script:DriveRead) {
        $t.Heat.Text = 'asking the drive...'
        Set-TileState $t 'none'
    } else {
        $t.Heat.Text = 'temperature not shared'
        Set-TileState $t 'none'
    }
    $t.Extra.Visibility = 'Collapsed'

    Update-HealthDetails
}

function Show-MeterGains([int64]$SpaceFreed, [int64]$MemoryFreed) {
    # Green notes under each bar, showing what the run just gave back.
    if ($SpaceFreed -gt 0) {
        $script:MeterSpace.Delta.Text = '+{0} freed just now (in your Recycle Bin)' -f (Format-QpBytes $SpaceFreed)
        $script:MeterSpace.Delta.Visibility = 'Visible'
    } else { $script:MeterSpace.Delta.Visibility = 'Collapsed' }
    if ($MemoryFreed -gt 0) {
        $script:MeterMemory.Delta.Text = '+{0} of memory freed - a restart frees more' -f (Format-QpBytes $MemoryFreed)
    } else {
        $script:MeterMemory.Delta.Text = 'Memory is unchanged for now - a restart frees more'
    }
    $script:MeterMemory.Delta.Visibility = 'Visible'
}

function Set-LogVisible([bool]$Visible) {
    $ui.LogRow.Height = if ($Visible) { New-Object System.Windows.GridLength(170) } else { New-Object System.Windows.GridLength(0) }
    $ui.LogSplitter.Visibility = if ($Visible) { 'Visible' } else { 'Collapsed' }
    $ui.LinkDetails.Inlines.Clear()
    $ui.LinkDetails.Inlines.Add($(if ($Visible) { 'Hide details' } else { 'Show details' }))
    $script:LogVisible = $Visible
}

# One pass over the PC, sharing its slow lookups (see Get-QpState). Health is read by its own tab.
$script:ReadState = { Get-QpStateParallel }
$script:DockerStorageLoaded = $false
$script:DockerStorageLoading = $false
$script:CleanupLastRefresh = [datetime]::MinValue
$script:CleanupRestoreTicks = $false
$script:CleanupSelectedIds = @()

function Load-DockerStorage([switch]$Force) {
    if ($SelfTest -or ($script:DockerStorageLoaded -and -not $Force) -or $script:DockerStorageLoading -or -not $script:LastState -or (Test-Busy)) { return }
    $script:CleanupRestoreTicks = $script:DockerStorageLoaded
    $script:CleanupSelectedIds = if ($script:CleanupRestoreTicks) { @($script:Options['cleanup'] | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Id }) } else { @() }
    $script:DockerStorageLoading = $true
    Start-Work -StatusText 'Measuring temporary files, caches and Docker storage...' -Work { @(Get-QpStorageFindings -RefreshDocker) } -OnDone {
        param($storage)
        $script:DockerStorageLoading = $false
        if (-not $script:LastState) { return }
        $script:LastState.Cleanup = @($storage | Where-Object { $_ })
        $script:DockerStorageLoaded = $true
        Update-FromState $script:LastState
        if ($script:CleanupRestoreTicks) {
            foreach ($option in @($script:Options['cleanup'])) { $option.CheckBox.IsChecked = ($script:CleanupSelectedIds -contains $option.Id) }
            Update-TickCount
        }
        $script:CleanupRestoreTicks = $false
        $script:CleanupSelectedIds = @()
        $script:CleanupLastRefresh = Get-Date
    }
}

# Keep the visible inventory honest without continuously rescanning the PC. Missing or changed visible
# items refresh within two seconds; a full pass every minute catches nested cache and Docker changes.
$script:CleanupRefreshTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:CleanupRefreshTimer.Interval = [TimeSpan]::FromSeconds(2)
$script:CleanupRefreshTimer.Add_Tick({
    if ([string]$ui.Tabs.SelectedItem.Tag -ne 'cleanup' -or -not $script:DockerStorageLoaded -or $script:DockerStorageLoading -or (Test-Busy)) { return }
    $age = (Get-Date) - $script:CleanupLastRefresh
    if ($age.TotalSeconds -ge 60 -or (Test-QpStorageSnapshotChanged @($script:StorageFindingsById.Values))) { Load-DockerStorage -Force }
})
if (-not $SelfTest) { $script:CleanupRefreshTimer.Start() }

function Update-State {
    $script:DockerStorageLoaded = $false
    $script:DockerStorageLoading = $false
    Start-Work -StatusText 'Reading the current state of this PC...' -Work $script:ReadState -OnDone { param($s) Update-FromState $s }
}

$script:AcceptQuiet = $false
$script:RestoreLabels = @{
    'one-click' = 'Quiet my PC now'; 'privacy' = 'Privacy settings'; 'brands' = 'Brand extras'
    'apps' = 'Apps removed'; 'startup' = 'Startup items'; 'cleanup' = 'Clean-up'; 'space' = 'Moved to the Recycle Bin'
    'devices' = 'Camera, microphone and location'; 'shortcuts' = 'Shortcuts'; 'came-back' = 'Switched off again'
    'personalize' = 'Personalize'; 'command-line' = 'From the command line'; 'apply' = 'Apply selected'
}
function Format-RestoreName([string]$Name) {
    <# "20260921-180721-one-click" reads as "Today 18:07 - Quiet my PC now". #>
    if ($Name -notmatch '^(\d{8})-(\d{6})-(.+)$') { return $Name }
    $label = $script:RestoreLabels[$matches[3]]
    if (-not $label) { $label = $matches[3] }
    try {
        $when = [datetime]::ParseExact($matches[1] + $matches[2], 'yyyyMMddHHmmss', [Globalization.CultureInfo]::InvariantCulture)
        $days = ((Get-Date).Date - $when.Date).Days
        $day = if ($days -eq 0) { 'Today' } elseif ($days -eq 1) { 'Yesterday' } else { $when.ToString('d MMMM', [Globalization.CultureInfo]::InvariantCulture) }
        return '{0} {1}   -   {2}' -f $day, $when.ToString('HH:mm'), $label
    } catch { return $Name }
}
function Update-UndoList($points) {
    $script:UndoList.Items.Clear()
    foreach ($r in @($points | Where-Object { $_ })) {
        $li = New-Object System.Windows.Controls.ListBoxItem
        $kind = if ($r.PSObject.Properties['Kind']) { [string]$r.Kind } else { 'User' }
        $canUndo = -not $r.PSObject.Properties['CanUndo'] -or $r.CanUndo
        if ($kind -eq 'Legacy') {
            $li.Content = '{0}   -   made by an older Quietpane' -f (Format-RestoreName $r.Name)
        } elseif ($kind -eq 'User' -and $script:Elevated) {
            $li.Content = '{0}   -   undo from your normal window' -f (Format-RestoreName $r.Name)
        } else {
            $li.Content = '{0}   -   {1} change(s){2}' -f (Format-RestoreName $r.Name), $r.Changes, $(if ($r.Undone) { '   (already undone)' } elseif (-not $canUndo) { "   (can't be used)" } else { '' })
        }
        $li.Tag = $r.Path
        # Only a restore point this window can undo can be picked; the others say why when pointed at.
        if (-not $canUndo) {
            $li.IsEnabled = $false
            [System.Windows.Controls.ToolTipService]::SetShowOnDisabled($li, $true)
            $why = if ($kind -eq 'Legacy') { "Older versions kept undo records in a folder other accounts on this PC could change, so Quietpane can't be sure this one is genuine. You can still change these settings back in Windows yourself." } else { [string]$r.Note }
            Set-MoreInfo $li $why
        } else { $li.ToolTip = $r.Path }
        [void]$script:UndoList.Items.Add($li)
    }
    if ($script:UndoList.Items.Count -eq 0) { [void]$script:UndoList.Items.Add('No restore points yet.') }
    $pts = @($points | Where-Object { $_ -and (-not $_.PSObject.Properties['CanUndo'] -or $_.CanUndo) })
    Set-Glance 'undo' 'points' 'Restore points' $(if ($pts.Count) { '{0}' -f $pts.Count } else { 'none yet' }) -Tip 'Every change Quietpane makes is saved as one first.'
    # Restore points come newest first.
    if ($pts.Count) { Set-Glance 'undo' 'newest' 'Newest' (Format-RestoreName $pts[0].Name) }
}

function Update-StateAfterChange {
    # After something you did yourself (Apply, one-click, Undo...), the "came back" note starts afresh,
    # so your own choices are never reported as things that switched themselves back on.
    $script:AcceptQuiet = $true
    # The Undo list is quick to read, so it's brought up to date straight away rather than after the
    # full re-read - the new restore point is there the moment you look.
    try { Update-UndoList @(Get-QpRestorePoints) } catch { }
    Update-State
}

# ------------------------------------------------------------------ actions
function Get-SelectedIds([string]$Key) {
    @($script:Options[$Key] | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Id })
}

function Invoke-Selected([bool]$Preview) {
    if (Test-Busy) { return }
    $key = [string]$ui.Tabs.SelectedItem.Tag
    # What is ticked on every page, not only this one - one Apply, one restore point.
    $sel = @{}
    foreach ($k in $script:ApplyLists) { $sel[$k] = @(Get-SelectedIds $k) }
    $total = 0; foreach ($k in $script:ApplyLists) { $total += $sel[$k].Count }
    if ($total -eq 0) { [void][System.Windows.MessageBox]::Show('Pick at least one thing first.', 'Quietpane'); return }
    # Needs administrator rights: Windows' own prompt, then a window with them - nothing is changed here,
    # not even the parts that wouldn't need them, so one click is one decision. Clean-up ticks are carried
    # to its own page, which is where the window with admin rights can find them again.
    if (-not $Preview -and (Get-ApplyNeedsAdmin)) {
        $openOn = if ($sel['cleanup'].Count) { 'cleanup' } else { $key }
        if (Request-Elevation 'apply' $openOn (Get-TickedPairs (@($script:ApplyLists) + 'deprovision'))) { return }
    }
    $permanent = @()
    # Discovery runs in a short-lived worker. Carry only the selected rows' comparison facts
    # into the action worker; the engine still re-discovers every ID before doing anything.
    $expected = @($sel['cleanup'] | ForEach-Object { $script:StorageFindingsById[$_] } | Where-Object { $_ })
    if (-not $Preview) {
        $privacyCount = $sel['privacy'].Count + $sel['devices'].Count + $sel['extensions'].Count
        $lines = @()
        if ($privacyCount) { $lines += "  Privacy: $privacyCount" }
        if ($sel['vendors'].Count) { $lines += "  Telemetry: $($sel['vendors'].Count)" }
        if ($sel['startup'].Count -or $sel['apps'].Count) {
            $parts = @()
            if ($sel['startup'].Count) { $parts += "stop $($sel['startup'].Count) starting at sign-in" }
            if ($sel['apps'].Count) { $parts += "remove $($sel['apps'].Count) app(s)" }
            $lines += '  Apps: ' + ($parts -join ', ')
        }
        if ($sel['customize'].Count) { $lines += "  Personalize: $($sel['customize'].Count)" }
        if ($sel['cleanup'].Count) { $lines += "  Free up space: $($sel['cleanup'].Count)" }
        $msg = "Apply what is ticked on every page?`n`n" + ($lines -join "`n") + "`n`nA restore point is saved first, so you can undo the settings from the Undo tab."
        if ($sel['apps'].Count) { $msg += ' Removed apps come back from the Microsoft Store.' }
        if ($sel['extensions'].Count) { $msg += "`n`nFor the $($sel['extensions'].Count) add-on(s): the browser will say an administrator blocked them. That administrator is you, and Undo puts them back." }
        if ($sel['cleanup'].Count) { $msg += "`n`nFiles use the Recycle Bin when they fit. Docker, hibernation and oversized-file effects are stated separately before they run." }
        if ([System.Windows.MessageBox]::Show($msg, 'Quietpane', 'YesNo', 'Question') -ne 'Yes') { return }
        if ($sel['cleanup'].Count) {
            $large = @($expected | Where-Object { $_.NeedsPermanentDelete })
            if ($large.Count) {
                $list = ($large | ForEach-Object { '  - {0} ({1})' -f $_.Identity, (Format-QpBytes $_.TotalBytes) }) -join "`n"
                $first = "These selected items cannot fit in the Recycle Bin:`n`n$list`n`nDeleting them is permanent. Continue to a final confirmation?"
                if ([System.Windows.MessageBox]::Show($first, 'Quietpane - permanent deletion', 'YesNo', 'Warning') -ne 'Yes') { return }
                $second = "Final confirmation: permanently delete only the exact items listed above?`n`nProtected folders and changed targets will still be refused."
                if ([System.Windows.MessageBox]::Show($second, 'Quietpane - confirm permanent deletion', 'YesNo', 'Warning') -ne 'Yes') { return }
                $permanent = @($large | ForEach-Object { $_.Id })
            }
            $hib = @($expected | Where-Object { $_.ActionType -eq 'Hibernation' -and $_.Metadata.Enabled })
            if ($hib.Count -and [System.Windows.MessageBox]::Show('Disabling hibernation frees the shown space, disables Hibernate, and may affect Fast Startup. Continue?', 'Quietpane - hibernation', 'YesNo', 'Warning') -ne 'Yes') { return }
        }
    }
    $ui.LogBox.AppendText([Environment]::NewLine)
    Set-LogVisible $true   # preview/apply results are shown in the details log
    $after = if ($Preview) { $null } else { { param($r) Show-BatchSummary $r; Update-StateAfterChange } }
    $verb = if ($Preview) { 'Previewing' } else { 'Applying' }
    $params = @{ Preview = $Preview; Permanent = $permanent; Expected = $expected }
    foreach ($k in $script:ApplyLists) { $params[$k] = $sel[$k] }
    Start-Work -StatusText "$verb what is ticked on every page..." -Params $params -OnDone $after -Work {
        param($privacy, $devices, $extensions, $customize, $vendors, $startup, $apps, $cleanup, $Preview, $Permanent, $Expected)
        Invoke-QpSelection -Privacy $privacy -Devices $devices -Extensions $extensions -Customize $customize -Vendors $vendors `
            -Startup $startup -Apps $apps -Cleanup $cleanup -PermanentDeleteIds $Permanent -ExpectedFindings $Expected -Preview:$Preview
    }
}

$ui.BtnPreview.Add_Click({ Invoke-Selected $true })
$ui.BtnApply.Add_Click({ Invoke-Selected $false })
function Get-TabOptionKeys {
    # The Apps and Privacy tabs carry two lists; every other tab carries one.
    $tag = [string]$ui.Tabs.SelectedItem.Tag
    if ($tag -eq 'apps') { return @('startup', 'apps') }
    if ($tag -eq 'privacy') { return @('extensions', 'devices', 'privacy') }
    return @($tag)
}
$ui.BtnRecommended.Add_Click({ foreach ($k in Get-TabOptionKeys) { Select-Recommended $k } })
$ui.BtnNone.Add_Click({ foreach ($k in Get-TabOptionKeys) { foreach ($o in $script:Options[$k]) { $o.CheckBox.IsChecked = $false } } })

function Draw-SeverityChart {
    <# A doughnut drawn with arcs. Each slice is also a row in the legend, with its name and count. #>
    $script:ChartCanvas.Children.Clear()
    $cx = 86.0; $cy = 86.0; $r = 64.0; $thick = 24.0
    $total = 0; foreach ($k in $script:SevCounts.Keys) { $total += [int]$script:SevCounts[$k] }
    $ring = New-Object System.Windows.Shapes.Ellipse
    $ring.Width = $r * 2; $ring.Height = $r * 2
    $ring.Stroke = Get-Brush '#EDE6D5'; $ring.StrokeThickness = $thick; $ring.Fill = $null
    [System.Windows.Controls.Canvas]::SetLeft($ring, $cx - $r); [System.Windows.Controls.Canvas]::SetTop($ring, $cy - $r)
    [void]$script:ChartCanvas.Children.Add($ring)
    if ($total -gt 0) {
        $angle = -90.0
        foreach ($k in $script:SevCounts.Keys) {
            $n = [int]$script:SevCounts[$k]
            if ($n -le 0) { continue }
            $sweep = 360.0 * $n / $total
            if ($sweep -ge 359.99) {
                $full = New-Object System.Windows.Shapes.Ellipse
                $full.Width = $r * 2; $full.Height = $r * 2
                $full.Stroke = Get-Brush $script:SevColours[$k]; $full.StrokeThickness = $thick; $full.Fill = $null
                [System.Windows.Controls.Canvas]::SetLeft($full, $cx - $r); [System.Windows.Controls.Canvas]::SetTop($full, $cy - $r)
                [void]$script:ChartCanvas.Children.Add($full)
                break
            }
            $a1 = $angle * [Math]::PI / 180.0
            $a2 = ($angle + $sweep) * [Math]::PI / 180.0
            $p1 = [System.Windows.Point]::new($cx + $r * [Math]::Cos($a1), $cy + $r * [Math]::Sin($a1))
            $p2 = [System.Windows.Point]::new($cx + $r * [Math]::Cos($a2), $cy + $r * [Math]::Sin($a2))
            $fig = New-Object System.Windows.Media.PathFigure
            $fig.StartPoint = $p1
            $arc = New-Object System.Windows.Media.ArcSegment
            $arc.Point = $p2
            $arc.Size = [System.Windows.Size]::new($r, $r)
            $arc.SweepDirection = 'Clockwise'
            $arc.IsLargeArc = ($sweep -gt 180)
            [void]$fig.Segments.Add($arc)
            $geo = New-Object System.Windows.Media.PathGeometry
            [void]$geo.Figures.Add($fig)
            $path = New-Object System.Windows.Shapes.Path
            $path.Data = $geo
            $path.Stroke = Get-Brush $script:SevColours[$k]
            $path.StrokeThickness = $thick
            $path.ToolTip = '{0}: {1}' -f $k, $n
            [void]$script:ChartCanvas.Children.Add($path)
            $angle += $sweep
        }
    }
    $centre = New-Object System.Windows.Controls.StackPanel
    $centre.Width = 96
    [void]$centre.Children.Add((New-Text "$total" 30 'SemiBold' '#0F1B1C' '0' 'Segoe UI Variable Display, Segoe UI'))
    [void]$centre.Children.Add((New-Text $(if ($total -eq 1) { 'finding' } else { 'findings' }) 12 'Normal' '#4B5B5C' '0'))
    foreach ($c in $centre.Children) { $c.TextAlignment = 'Center' }
    [System.Windows.Controls.Canvas]::SetLeft($centre, $cx - 48); [System.Windows.Controls.Canvas]::SetTop($centre, $cy - 26)
    [void]$script:ChartCanvas.Children.Add($centre)
    # The chart in words, for anyone who can't see it. The buttons beside it say the same, one by one.
    $spoken = @(foreach ($k in $script:SevCounts.Keys) { '{0} {1}' -f $k, [int]$script:SevCounts[$k] }) -join ', '
    [System.Windows.Automation.AutomationProperties]::SetName($script:ChartCanvas, ('Findings chart: {0} in all. {1}.' -f $total, $spoken))

    $script:LegendPanel.Children.Clear()
    $allBtn = New-Object System.Windows.Controls.Button
    $allBtn.Content = New-Text $('Show everything ({0})' -f $total) 13 'SemiBold' '#0F1B1C' '0'
    $allBtn.Margin = Get-Thick '0,0,0,6'; $allBtn.Padding = Get-Thick '10,4'
    $allBtn.HorizontalContentAlignment = 'Left'; $allBtn.HorizontalAlignment = 'Left'
    $allBtn.Add_Click({ $script:SevFilter = 'All'; Show-Findings })
    [void]$script:LegendPanel.Children.Add($allBtn)
    foreach ($k in $script:SevCounts.Keys) {
        $n = [int]$script:SevCounts[$k]
        $row = New-Object System.Windows.Controls.Button
        $row.Margin = Get-Thick '0,1,0,1'; $row.Padding = Get-Thick '6,3'
        $row.HorizontalContentAlignment = 'Left'; $row.HorizontalAlignment = 'Left'
        $row.Background = $null; $row.BorderThickness = Get-Thick '0'
        $row.Cursor = 'Hand'
        $row.IsEnabled = ($n -gt 0)
        $row.Opacity = $(if ($n -gt 0) { 1.0 } else { 0.45 })
        $row.Tag = $k
        $inner = New-Object System.Windows.Controls.StackPanel
        $inner.Orientation = 'Horizontal'
        $key = New-Object System.Windows.Shapes.Rectangle
        $key.Width = 13; $key.Height = 13; $key.Fill = Get-Brush $script:SevColours[$k]
        $key.Margin = Get-Thick '0,0,8,0'; $key.VerticalAlignment = 'Center'
        [void]$inner.Children.Add($key)
        [void]$inner.Children.Add((New-Text ('{0} - {1}' -f $k, $script:SevMeaning[$k]) 13 'Normal' '#0F1B1C' '0,0,10,0'))
        [void]$inner.Children.Add((New-Text "$n" 13 'SemiBold' '#0F1B1C' '0'))
        $row.Content = $inner
        $row.ToolTip = "Show only $k findings"
        # Its content is a colour and two numbers, so say in words what it is and does.
        [System.Windows.Automation.AutomationProperties]::SetName($row, ('{0}: {1} finding{2} - {3}. Show only these.' -f $k, $n, $(if ($n -eq 1) { '' } else { 's' }), $script:SevMeaning[$k]))
        $row.Add_Click({ $script:SevFilter = [string]$this.Tag; Show-Findings })
        [void]$script:LegendPanel.Children.Add($row)
    }
}

function Show-ChoiceDialog {
    <# A small window offering several ways forward, safest first. Returns the chosen key, or $null. #>
    param([string]$Title, [string]$Message, [object[]]$Options)
    $dlg = New-Object System.Windows.Window
    $dlg.Title = $Title
    $dlg.SizeToContent = 'WidthAndHeight'
    $dlg.WindowStartupLocation = 'CenterOwner'
    $dlg.ResizeMode = 'NoResize'
    $dlg.Background = Get-Brush '#FAF6EC'
    if ($window -and $window.IsVisible) { $dlg.Owner = $window }
    if ($window) { $dlg.Icon = $window.Icon }
    $sp = New-Object System.Windows.Controls.StackPanel
    $sp.Margin = Get-Thick '22,18'
    $sp.MaxWidth = 560
    [void]$sp.Children.Add((New-Text $Message 13.5 'Normal' '#0F1B1C' '0,0,0,14'))
    $script:ChoiceResult = $null
    foreach ($o in $Options) {
        $b = if ($o.Primary) { New-Button $o.Label -Primary } else { New-Button $o.Label }
        $b.Margin = Get-Thick '0,0,0,4'
        $b.Padding = Get-Thick '16,10'
        $b.HorizontalContentAlignment = 'Left'
        $b.HorizontalAlignment = 'Stretch'
        $b.Tag = $o.Key
        $b.Add_Click({ $script:ChoiceResult = [string]$this.Tag; $script:ChoiceDialog.Close() })
        [void]$sp.Children.Add($b)
        if ($o.Note) { [void]$sp.Children.Add((New-Text $o.Note 12 'Normal' '#4B5B5C' '4,0,0,10')) }
    }
    $cancel = New-Button 'Cancel'
    $cancel.Margin = Get-Thick '0,6,0,0'
    $cancel.Add_Click({ $script:ChoiceResult = $null; $script:ChoiceDialog.Close() })
    [void]$sp.Children.Add($cancel)
    $dlg.Content = $sp
    $script:ChoiceDialog = $dlg
    # Keyboard: Esc means Cancel, and the first choice - always the safest - starts with the focus.
    $dlg.Add_PreviewKeyDown({ param($s, $e) if ($e.Key -eq 'Escape') { $e.Handled = $true; $script:ChoiceResult = $null; $script:ChoiceDialog.Close() } })
    $firstChoice = @($sp.Children | Where-Object { $_ -is [System.Windows.Controls.Button] })[0]
    if ($firstChoice) { $dlg.Add_ContentRendered({ [void]$firstChoice.Focus() }.GetNewClosure()) }
    [void]$dlg.ShowDialog()
    return $script:ChoiceResult
}

# ------------------------------------------------------------------ updates, without a connection
$script:UpdateDismissedFile = Join-Path $info.UserDataRoot 'update-dismissed.txt'
$script:OfferedUpdate = $null

function Get-VersionLineText {
    <# "You have Quietpane 1.22.0, from 29 September 2026." - and, once it is a few months old, a nudge. #>
    $text = "You have Quietpane $($info.Version)"
    $released = $null
    try { $released = [datetime]::ParseExact([string]$info.Released, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) } catch { }
    if (-not $released) { return $text + '.' }
    $text += ', from ' + $released.ToString('d MMMM yyyy', [Globalization.CultureInfo]::InvariantCulture)
    if (((Get-Date) - $released).TotalDays -gt 90) { return $text + ' - there may be a newer one.' }
    return $text + '.'
}
# Shown straight away; the look in Downloads for a newer one comes after the first read of the PC.
$script:VersionLine.Text = Get-VersionLineText

function Open-ReleasePage {
    <# Says first that this opens the browser, and that it is the browser - not Quietpane - that connects. #>
    $choice = Show-ChoiceDialog -Title 'Look for a newer version' -Message ("This opens the Quietpane page on GitHub in your web browser. The newest version is always at the top.`n`n" +
        "Quietpane itself doesn't connect to anything - your browser does.") -Options @(
        @{ Key = 'open'; Label = 'Open GitHub in my browser'; Primary = $true }
    )
    if ($choice -eq 'open') { Open-AsUser ($info.RepoUrl + '/releases/latest') }
}

function Update-UpdateOffer([string]$Folder = '') {
    <# The version line in Settings, and the Home offer when a newer download is sitting in Downloads. #>
    $script:VersionLine.Text = Get-VersionLineText
    $found = $null
    try { $found = Find-QpDownloadedUpdate -Folder $Folder } catch { }
    $dismissed = ''
    $d = Read-QpTextFile -Path $script:UpdateDismissedFile -MaxBytes 64
    if ($d) { $dismissed = $d.Trim() }
    if ($found -and $found.Version -ne $dismissed) {
        $script:OfferedUpdate = $found
        $script:UpdateText.Text = "Quietpane $($found.Version) is in your Downloads."
        $script:UpdatePanel.Visibility = 'Visible'
    } else {
        $script:OfferedUpdate = $null
        $script:UpdatePanel.Visibility = 'Collapsed'
    }
}

function Install-QuietpaneUpdate([string]$Zip) {
    <#
        Unpacks a newer Quietpane next to its ZIP and starts it the way a double-click would - as the
        signed-in user, with that user's own rights; then this window steps aside. Says what will happen first.
    #>
    if (Test-Busy) { return }
    $z = Get-QpZipVersion -Path $Zip
    if (-not $z) { [void][System.Windows.MessageBox]::Show($window, "That file isn't a Quietpane download, so nothing was done.", 'Quietpane'); return }
    if ((Compare-QpVersion $z.Version $info.Version) -le 0) {
        [void][System.Windows.MessageBox]::Show($window, "That is Quietpane $($z.Version), and you already have $($info.Version). Nothing was done.", 'Quietpane'); return
    }
    $hash = (Get-FileHash -LiteralPath $z.Path -Algorithm SHA256).Hash
    $choice = Show-ChoiceDialog -Title 'Install the update' -Message ("Quietpane $($z.Version) will be unpacked next to the file, into a folder called `"Quietpane $($z.Version)`", and started in place of this window. " +
        "It opens with your own rights, just like this one.`n`n" +
        "$($z.Name)`nSHA256 $hash`nIt matches the one on the release page if it is genuine.") -Options @(
        @{ Key = 'install'; Label = "Install Quietpane $($z.Version)"; Primary = $true }
    )
    if ($choice -ne 'install') { return }
    try { $x = Expand-QpUpdate -Zip $z.Path -Current $info.Version }
    catch { [void][System.Windows.MessageBox]::Show($window, $_.Exception.Message, 'Quietpane'); return }
    Write-QpLog "Updating to Quietpane $($x.Version) from $($z.Path)" 'STEP'
    # Step aside first, so the new window is not turned away as a second copy.
    try { if ($script:OnlyInstance) { Exit-QuietpaneMutex; $script:OnlyInstance.Dispose(); $script:OnlyInstance = $null } } catch { }
    Open-AsUser $x.Start
    $window.Close()
}

function Test-FindingActionable($f) {
    <#
        Whether there is anything left to do about a finding. Anything with a real file behind it can
        be acted on; findings about settings and signs are information only. "Failed" still counts:
        if an attempt did not work, the thing is still there to try again.
    #>
    if (-not $f) { return $false }
    # A card holding several files is actionable while any one of them still is.
    if ($f.PSObject.Properties['Items'] -and @($f.Items).Count) { return [bool](@($f.Items | Where-Object { Test-FindingActionable $_ }).Count) }
    if ($f.Status -notin 'Detected', 'Allowed', 'Failed') { return $false }
    if ($f.Source -eq 'Microsoft Defender') { return $true }
    return [bool]($f.Path -and (Test-Path -LiteralPath $f.Path -PathType Leaf))
}

function Get-FindingById([string]$Id) {
    # Findings, and the files listed under grouped ones.
    foreach ($f in @($script:ScanFindings)) {
        if ($f.Id -eq $Id) { return $f }
        if ($f.PSObject.Properties['Items']) { foreach ($i in @($f.Items)) { if ($i.Id -eq $Id) { return $i } } }
    }
    return $null
}

$script:StatusWords = @{ Quarantined = 'In quarantine'; Removed = 'Removed'; Allowed = 'Left in place'; Failed = 'Last try didn''t work' }
function New-FindingButtons($f, [switch]$Compact) {
    # Remove it (which asks how), Quarantine, and - for a whole finding - Leave it for now.
    $btns = New-Object System.Windows.Controls.WrapPanel
    $remove = New-Button 'Remove it'
    $remove.Tag = $f.Id
    $remove.Add_Click({ Invoke-FindingAction ([string]$this.Tag) 'Choose' })
    $quar = New-Button 'Quarantine'
    $quar.Tag = $f.Id
    Set-MoreInfo $quar 'Moves it somewhere it can''t run. You can put it back from this tab.'
    $quar.Add_Click({ Invoke-FindingAction ([string]$this.Tag) 'Quarantine' })
    Set-ShieldState $quar $true
    Set-ShieldState $remove $true
    $set = @($quar, $remove)
    if (-not $Compact) {
        $leave = New-Button 'Leave it for now'
        $leave.Tag = $f.Id
        $leave.Add_Click({ Invoke-FindingAction ([string]$this.Tag) 'Allow' })
        $set += $leave
    }
    foreach ($x in $set) {
        $x.Margin = Get-Thick '0,0,8,0'
        if ($Compact) { $x.Padding = Get-Thick '10,3' }
        [void]$btns.Children.Add($x)
    }
    return $btns
}

function New-FindingCard($f) {
    $b = New-Object System.Windows.Controls.Border
    Set-CardLook $b
    $b.Margin = Get-Thick '0,0,0,10'
    $b.Padding = Get-Thick '14,12'
    $sp = New-Object System.Windows.Controls.StackPanel
    $head = New-Object System.Windows.Controls.StackPanel
    $head.Orientation = 'Horizontal'
    $chip = New-Object System.Windows.Controls.Border
    $chip.Background = Get-Brush $script:SevColours[$f.Severity]
    $chip.Padding = Get-Thick '8,2'; $chip.Margin = Get-Thick '0,0,10,0'; $chip.VerticalAlignment = 'Center'
    $chipText = New-Text ($f.Severity.ToUpper()) 11 'SemiBold' '#FFFDF8' '0'
    $chip.Child = $chipText
    [void]$head.Children.Add($chip)
    [void]$head.Children.Add((New-Text $f.Title 16 'SemiBold' '#0F1B1C' '0' 'Segoe UI Variable Display, Segoe UI'))
    [void]$sp.Children.Add($head)
    # Who found it, in plain words; the rest of the fine print is under Technical details.
    $by = if ($f.Source -eq 'Microsoft Defender') { 'Found by Microsoft Defender' } else { 'Quietpane''s own check - a warning sign, not proof' }
    if ($f.Status -and $script:StatusWords[[string]$f.Status]) { $by += '   |   ' + $script:StatusWords[[string]$f.Status] }
    [void]$sp.Children.Add((New-Text $by 12 'Normal' '#4B5B5C' '0,6,0,0'))
    if ($f.What -and $f.What -ne $f.Title) { [void]$sp.Children.Add((New-Text $f.What 13.5 'Normal' '#0F1B1C' '0,8,0,0')) }
    if ($f.Why -and $f.Why -ne $f.Technical) { [void]$sp.Children.Add((New-Text $f.Why 13 'Normal' '#4B5B5C' '0,4,0,0')) }
    $grouped = $f.PSObject.Properties['Items'] -and @($f.Items).Count
    if ($f.Path -and -not $grouped) { [void]$sp.Children.Add((New-Text ('Where: ' + $f.Path) 12.5 'Normal' '#4B5B5C' '0,6,0,0')) }
    if ($f.Recommended) { [void]$sp.Children.Add((New-Text $f.Recommended 13 'SemiBold' '#117A68' '0,6,0,0')) }

    if ($grouped) {
        # A row per file, each with its own buttons (or what happened to it).
        foreach ($i in @($f.Items)) {
            $row = New-Object System.Windows.Controls.StackPanel
            $row.Margin = Get-Thick '0,8,0,0'
            $name = New-Text $i.Title 13 'SemiBold' '#0F1B1C' '0'
            Set-MoreInfo $name $i.Path
            [void]$row.Children.Add($name)
            [void]$row.Children.Add((New-Text (Split-Path $i.Path -Parent) 11.5 'Normal' '#66706F' '0,0,0,4'))
            if (Test-FindingActionable $i) { [void]$row.Children.Add((New-FindingButtons $i -Compact)) }
            elseif ($script:StatusWords[[string]$i.Status]) { [void]$row.Children.Add((New-Text $script:StatusWords[[string]$i.Status] 12.5 'SemiBold' '#117A68' '0')) }
            [void]$sp.Children.Add($row)
        }
    } elseif (Test-FindingActionable $f) {
        $btns = New-FindingButtons $f
        $btns.Margin = Get-Thick '0,10,0,0'
        [void]$sp.Children.Add($btns)
    }
    $fine = @()
    if ($f.Technical) { $fine += $f.Technical }
    if ($f.Confidence) { $fine += "How sure: $($f.Confidence)" + $(if ($f.Category) { "   |   $($f.Category)" } else { '' }) }
    if ($f.Sha256) { $fine += "SHA256: $($f.Sha256)" }
    if ($fine.Count) {
        $ex = New-Object System.Windows.Controls.Expander
        $ex.Header = New-Text 'Technical details' 12.5 'SemiBold' '#4B5B5C' '0'
        $ex.Margin = Get-Thick '0,8,0,0'
        $tech = New-Text ($fine -join "`n") 12 'Normal' '#4B5B5C' '0,6,0,0'
        $tech.FontFamily = New-Object System.Windows.Media.FontFamily('Consolas, Courier New')
        $ex.Content = $tech
        [void]$sp.Children.Add($ex)
    }
    $b.Child = $sp
    return $b
}

function Show-Findings {
    $script:FindingsPanel.Children.Clear()
    $list = @($script:ScanFindings)
    if ($script:SevFilter -ne 'All') { $list = @($list | Where-Object { $_.Severity -eq $script:SevFilter }) }
    if (-not $list.Count) {
        $msg = if ($script:SevFilter -eq 'All') { 'Nothing was found.' } else { "Nothing at $($script:SevFilter) level." }
        [void]$script:FindingsPanel.Children.Add((New-Text $msg 13.5 'SemiBold' '#117A68' '0,4,0,0'))
        return
    }
    $rank = @{ Critical = 0; High = 1; Medium = 2; Low = 3; Info = 4 }
    $shown = @($list | Sort-Object { $rank[$_.Severity] } | Select-Object -First 60)
    $heading = if ($script:SevFilter -eq 'All') { 'What we found' } else { "$($script:SevFilter) findings" }
    [void]$script:FindingsPanel.Children.Add((New-Text $heading 16 'SemiBold' '#117A68' '0,4,0,8' 'Segoe UI Variable Display, Segoe UI'))
    # Buttons only appear where there is a file left to act on. Say so once, rather than leaving
    # people wondering why a finding has no buttons.
    if (-not @($shown | Where-Object { Test-FindingActionable $_ }).Count) {
        [void]$script:FindingsPanel.Children.Add((New-Text 'None of these are files to remove. Each one says what to do.' 12.5 'Normal' '#4B5B5C' '0,0,0,8'))
    }
    foreach ($f in $shown) { [void]$script:FindingsPanel.Children.Add((New-FindingCard $f)) }
    if ($list.Count -gt $shown.Count) {
        [void]$script:FindingsPanel.Children.Add((New-Text ('...and {0} more in the full report.' -f ($list.Count - $shown.Count)) 12.5 'Normal' '#4B5B5C' '0,4,0,0'))
    }
}

function Invoke-FindingAction([string]$Id, [string]$Action) {
    if (Test-Busy) { return }   # ask nothing we cannot then carry out
    $f = Get-FindingById $Id
    if (-not $f) { return }
    # Removing, quarantining or deleting needs administrator rights. The findings don't travel - a window
    # with administrator rights runs the check again, and sees more while it does.
    if ($Action -ne 'Allow' -and (Request-Elevation 'quarantine' 'scan')) { return }
    $where = if ($f.Path) { "`n$($f.Path)" } else { '' }
    $force = $false
    if ($Action -eq 'Allow') {
        $msg = "Leave this on your PC?`n`n$($f.Title)$where`n`nIt stays exactly where it is and may still be a risk. Quietpane will keep showing it, and your antivirus is not changed in any way."
        if ([System.Windows.MessageBox]::Show($msg, 'Quietpane', 'YesNo', 'Warning') -ne 'Yes') { return }
    } elseif ($Action -eq 'Quarantine') {
        $msg = "Move this into Quietpane's quarantine?`n`n$($f.Title)$where`n`nThe file is moved somewhere it cannot run, and you can put it back from this tab whenever you like."
        if ([System.Windows.MessageBox]::Show($msg, 'Quietpane', 'YesNo', 'Question') -ne 'Yes') { return }
    } elseif ($Action -eq 'Choose') {
        $options = @()
        if ($f.Source -eq 'Microsoft Defender') {
            $options += @{ Key = 'Defender'; Label = 'Let Microsoft Defender handle it'; Primary = $true; Note = 'The safest choice. Defender keeps its own copy, and Windows Security can put it back.' }
        }
        $options += @{ Key = 'Quarantine'; Label = 'Quarantine it with Quietpane'; Primary = ($f.Source -ne 'Microsoft Defender'); Note = 'Moved somewhere it cannot run. You can restore it from this tab.' }
        $options += @{ Key = 'RecycleBin'; Label = 'Move it to the Recycle Bin'; Note = 'Stays on your PC until you empty the bin.' }
        # Quietpane's own checks can be wrong, so say so where it matters most.
        $deleteNote = if ($f.Source -eq 'Microsoft Defender') { 'Gone for good. Quietpane cannot undo this one.' } else { 'Gone for good - only if you''re sure. Quietpane''s checks can be wrong.' }
        $options += @{ Key = 'Delete'; Label = 'Delete it permanently'; Note = $deleteNote }
        $chosen = Show-ChoiceDialog -Title 'Quietpane' -Message "What should happen to this?`n`n$($f.Title)$where" -Options $options
        if (-not $chosen) { return }
        $Action = $chosen
        if ($Action -eq 'Delete') {
            $msg = "Delete this file permanently?`n`n$($f.Path)`n`nThis cannot be undone by Quietpane. It does not go to the Recycle Bin and there is no restore. Quarantine is safer if you are unsure."
            if ([System.Windows.MessageBox]::Show($msg, 'Delete for good?', 'YesNo', 'Warning') -ne 'Yes') { return }
            $force = $true
        }
    }
    $ui.LogBox.AppendText([Environment]::NewLine)
    Set-LogVisible $true
    # The result arrives on the window's clock, long after this function has returned: keep the finding where
    # it can still be found then (as Move-SpaceItem does), not in a variable that will be gone.
    $script:FindingPending = $f
    Start-Work -StatusText 'Dealing with it...' -Params @{ Finding = $f; Action = $Action; Force = $force } -Work { param($Finding, $Action, $Force) Invoke-QpRemediate -Finding $Finding -Action $Action -Force:$Force } -OnDone {
        param($r)
        $r = @($r)[-1]
        $f = $script:FindingPending
        $script:FindingPending = $null
        if ($r -and $f) {
            $f.Status = $r.Status
            [void][System.Windows.MessageBox]::Show($r.Note, 'Quietpane')
            Show-Findings
            Update-QuarantineList
            Add-ActionTally $r
        }
    }
}

$script:BtnQuarantineOpen = $null
function Update-QuarantineList {
    <#
        Everything Quietpane is currently holding, with a way back out. The quarantine is locked to
        administrators, and an ordinary window never looks inside it - not even to count - so without
        administrator rights there is one button, always, that asks for them.
    #>
    $script:QuarantinePanel.Children.Clear()
    if (-not $script:Elevated) {
        $script:QuarantineBox.Visibility = 'Visible'
        $script:QuarantineBox.Header = New-Text 'In quarantine' 14.5 'SemiBold' '#117A68' '0' 'Segoe UI Variable Display, Segoe UI'
        [void]$script:QuarantinePanel.Children.Add((New-Text 'Quietpane keeps quarantined files where only administrators can look.' 12.5 'Normal' '#4B5B5C' '0,0,0,8'))
        $script:BtnQuarantineOpen = New-Button "Open with admin rights to see what's in quarantine" '0'
        $script:BtnQuarantineOpen.HorizontalAlignment = 'Left'
        $script:BtnQuarantineOpen.Add_Click({ [void](Request-Elevation 'scan' 'scan') })
        Set-ShieldState $script:BtnQuarantineOpen $true
        [void]$script:QuarantinePanel.Children.Add($script:BtnQuarantineOpen)
        return
    }
    # The self-test must change nothing, and opening the quarantine checks and locks the machine store -
    # so a self-test with admin rights draws an empty quarantine instead of looking at the real one.
    $items = if ($SelfTest) { @() } else { @(Get-QpQuarantineItems) }
    if (-not $items.Count) {
        $script:QuarantineBox.Visibility = 'Collapsed'
        return
    }
    $script:QuarantineBox.Visibility = 'Visible'
    $script:QuarantineBox.Header = New-Text ('In quarantine ({0})' -f $items.Count) 14.5 'SemiBold' '#117A68' '0' 'Segoe UI Variable Display, Segoe UI'
    [void]$script:QuarantinePanel.Children.Add((New-Text 'Moved where they can''t run - still on this PC until you delete them.' 12.5 'Normal' '#4B5B5C' '0,0,0,8'))
    foreach ($i in $items) {
        $row = New-Object System.Windows.Controls.Border
        $row.BorderBrush = Get-Brush '#E6DFCC'; $row.BorderThickness = Get-Thick '0,0,0,1'
        $row.Padding = Get-Thick '0,8'
        $sp = New-Object System.Windows.Controls.StackPanel
        [void]$sp.Children.Add((New-Text $i.FileName 13.5 'SemiBold' '#0F1B1C' '0'))
        if (-not $i.Ok) {
            # Not what Quietpane puts there: listed, and left completely alone.
            [void]$sp.Children.Add((New-Text ("Can't be checked, so Quietpane leaves it alone: " + $i.Reason + '.') 12 'Normal' '#9A6700' '0,2,0,0'))
            $row.Child = $sp
            [void]$script:QuarantinePanel.Children.Add($row)
            continue
        }
        [void]$sp.Children.Add((New-Text ('{0}   |   was at {1}   |   quarantined {2}' -f $(if ($i.ThreatName) { $i.ThreatName } else { 'Quietpane check' }), $i.OriginalPath, $i.QuarantinedAt) 12 'Normal' '#4B5B5C' '0,2,0,0'))
        $btns = New-Object System.Windows.Controls.WrapPanel
        $btns.Margin = Get-Thick '0,6,0,0'
        $restore = New-Button 'Put it back'
        $restore.Tag = $i.Id
        $restore.Add_Click({ Invoke-QuarantineAction ([string]$this.Tag) 'Restore' })
        $del = New-Button 'Delete for good'
        $del.Tag = $i.Id
        $del.Add_Click({ Invoke-QuarantineAction ([string]$this.Tag) 'Delete' })
        foreach ($x in $restore, $del) { $x.Margin = Get-Thick '0,0,8,0'; [void]$btns.Children.Add($x) }
        [void]$sp.Children.Add($btns)
        $row.Child = $sp
        [void]$script:QuarantinePanel.Children.Add($row)
    }
}

function Invoke-QuarantineAction([string]$Id, [string]$What) {
    if (Test-Busy) { return }   # ask nothing we cannot then carry out
    $item = @(Get-QpQuarantineItems | Where-Object { $_.Id -eq $Id }) | Select-Object -First 1
    if (-not $item) { return }
    if ($What -eq 'Restore') {
        $msg = "Put this file back where it was?`n`n$($item.FileName)`nback to: $($item.OriginalPath)`n`nIf it really was a threat, it will be a threat again. Your antivirus may catch it straight away."
        if ([System.Windows.MessageBox]::Show($msg, 'Quietpane', 'YesNo', 'Warning') -ne 'Yes') { return }
        Start-Work -StatusText 'Putting it back...' -Params @{ Id = $Id } -Work { param($Id) Restore-QpQuarantineItem -Id $Id } -OnDone {
            param($r); $r = @($r)[-1]
            if ($r) { [void][System.Windows.MessageBox]::Show($r.Note, 'Quietpane') }
            Update-QuarantineList
        }
    } else {
        $msg = "Delete this permanently?`n`n$($item.FileName)`nfrom: $($item.OriginalPath)`n`nThis cannot be undone. The file does not go to the Recycle Bin and cannot be restored afterwards."
        if ([System.Windows.MessageBox]::Show($msg, 'Delete for good?', 'YesNo', 'Warning') -ne 'Yes') { return }
        Start-Work -StatusText 'Deleting it...' -Params @{ Id = $Id } -Work { param($Id) Remove-QpQuarantineItem -Id $Id -Force } -OnDone {
            param($r); $r = @($r)[-1]
            if ($r) { [void][System.Windows.MessageBox]::Show($r.Note, 'Quietpane') }
            Update-QuarantineList
        }
    }
}

function Update-ScanProgress {
    <# While a check runs: which step, what it is looking at, how much it has seen, how long so far. #>
    $secs = [int]((Get-Date) - $script:ScanStarted).TotalSeconds
    $clock = '{0}:{1:00}' -f [int][math]::Floor($secs / 60), ($secs % 60)
    if ($script:Sync.Cancel) { $script:ScanProgress.Text = "Stopping as soon as it is safe to...   |   $clock"; return }
    $p = $script:Sync.Progress
    if (-not $p) { $script:ScanProgress.Text = "Getting started...   |   $clock"; return }
    $bits = @()
    if ([int]$p.Of -gt 0) { $bits += 'Step {0} of {1}: {2}' -f $p.Step, $p.Of, $p.Stage } elseif ($p.Stage) { $bits += [string]$p.Stage }
    if ($p.Object) { $bits += [string]$p.Object }
    if ([int]$p.Scanned -gt 0) { $bits += '{0:N0} things looked at' -f [int]$p.Scanned }
    if ([int]$p.Found -gt 0) { $bits += '{0} worth attention so far' -f [int]$p.Found }
    $bits += $clock
    $script:ScanProgress.Text = $bits -join '   |   '
}

function Update-ScanSummary {
    <# The panel at the end of a check. Wording comes from the engine, so the log agrees with the window. #>
    if (-not $script:LastScanResult) { $script:SummaryPanel.Visibility = 'Collapsed'; return }
    $r = $script:LastScanResult
    # Something that failed to be dealt with is still there, so it still counts as outstanding.
    $outstanding = @($script:ScanFindings | Where-Object { $_.Severity -in 'Critical', 'High' -and $_.Status -in 'Detected', 'Failed' }).Count
    $s = New-QpScanSummary -Counts $r.Counts -Tally $script:ActionTally -Scanned ([int]$r.Scanned) `
        -Seconds ([int]$script:ScanSeconds) -Outstanding $outstanding -IsAdmin $script:Elevated -Cancelled ([bool]$r.Cancelled) `
        -NotVisible @($(if ($r.PSObject.Properties['NotVisible']) { $r.NotVisible } else { @() }))
    $script:SummaryStack.Children.Clear()
    [void]$script:SummaryStack.Children.Add((New-Text 'How it went' 16 'SemiBold' '#117A68' '0,0,0,6' 'Segoe UI Variable Display, Segoe UI'))
    foreach ($l in $s.Lines) { [void]$script:SummaryStack.Children.Add((New-Text $l 13.5 'Normal' '#0F1B1C' '0,0,0,3')) }
    [void]$script:SummaryStack.Children.Add((New-Text $s.NextStep 13.5 'SemiBold' '#117A68' '0,8,0,0'))
    $script:SummaryPanel.Visibility = 'Visible'
}

function Add-ActionTally($r) {
    <# Keeps count of what has been done to findings since this check started. #>
    if (-not $r) { return }
    $key = ''
    if ($r.Status -eq 'Failed') { $key = 'Failed' }
    elseif ($r.Action -eq 'Allow') { $key = 'Allowed' }
    elseif ($r.Action -eq 'Quarantine') { $key = 'Quarantined' }
    elseif ($r.Action -eq 'RecycleBin') { $key = 'Recycled' }
    elseif ($r.Action -eq 'Delete') { $key = 'Deleted' }
    elseif ($r.Action -eq 'Defender') { $key = 'Removed' }
    if ($key) { $script:ActionTally[$key] = [int]$script:ActionTally[$key] + 1 }
    Update-ScanSummary
}

function Start-SafetyScan([bool]$AskDefender = $false) {
    if (Test-Busy) { return }
    $ui.LogBox.AppendText([Environment]::NewLine)
    $script:ScanStarted = Get-Date
    $script:ScanRunning = $true
    $script:LastScanResult = $null
    foreach ($k in @($script:ActionTally.Keys)) { $script:ActionTally[$k] = 0 }
    $script:SummaryPanel.Visibility = 'Collapsed'
    $btnStopScan.Visibility = 'Visible'
    $btnStopScan.IsEnabled = $true
    $scanSummary.Text = 'Having a look around...'
    $script:ScanProgress.Text = if ($AskDefender) { 'Asking Microsoft Defender to scan first. This can take a few minutes - Stop works at any point.' } else { 'Getting started...' }
    $script:CardAdware.Value.Text = 'Checking...'
    $script:CardAdware.Caption.Text = 'Changing nothing'
    Start-Work -StatusText 'Looking for threats and problems (nothing is changed)...' -Params @{ Deep = $AskDefender } -Work {
        param($Deep)
        if ($Deep) { Invoke-QpThreatScan -Type Quick | Out-Null }
        Invoke-QpAudit
    } -OnDone {
        param($r)
        $r = @($r | Where-Object { $_ -and $_.PSObject.Properties['Report'] })[-1]
        $script:ScanRunning = $false
        $btnStopScan.Visibility = 'Collapsed'
        $script:ScanSeconds = [int]((Get-Date) - $script:ScanStarted).TotalSeconds
        if ($r -and $r.Cancelled) {
            $script:LastScanResult = $r
            $script:ScanFindings = @()
            $script:ChartPanel.Visibility = 'Collapsed'
            $script:FindingsPanel.Children.Clear()
            $scanSummary.Text = 'Stopped. Nothing on your PC was changed.'
            $script:ScanProgress.Text = ''
            $script:CardAdware.Value.Text = 'Stopped'
            $script:CardAdware.Value.Foreground = Get-Brush '#0F1B1C'
            $script:CardAdware.Caption.Text = 'Try again when you can'
            Update-ScanSummary
            Update-Buttons
            return
        }
        if ($r -and $r.Report) {
            $script:LastReport = $r.Report
            $script:LastScanResult = $r
            $script:ScanFindings = @($r.Findings)
            foreach ($k in @($script:SevCounts.Keys)) { $script:SevCounts[$k] = [int]$r.Counts[$k] }
            $script:SevFilter = 'All'
            $script:ChartPanel.Visibility = 'Visible'
            Draw-SeverityChart
            Show-Findings
            Update-ScanSummary
            $secs = $script:ScanSeconds
            $scanSummary.Text = ('Looked at {0:N0} things in {1} seconds, and found {2} worth reporting.' -f [int]$r.Scanned, $secs, $r.Total)
            $worst = @('Critical', 'High', 'Medium', 'Low', 'Info') | Where-Object { [int]$r.Counts[$_] -gt 0 } | Select-Object -First 1
            $script:ScanProgress.Text = if ($r.Defender -and $r.Defender.Note) { $r.Defender.Note } else { 'The full report also opened in your browser and is saved on your Desktop.' }
            if ($worst -in 'Critical', 'High') {
                $script:CardAdware.Value.Text = ('{0} to deal with' -f ([int]$r.Critical + [int]$r.High))
                $script:CardAdware.Value.Foreground = Get-Brush '#A83232'
                $script:CardAdware.Caption.Text = 'Open the Safety scan tab'
            } else {
                $script:CardAdware.Value.Text = 'Nothing serious'
                $script:CardAdware.Value.Foreground = Get-Brush '#117A68'
                $script:CardAdware.Caption.Text = ('{0} thing(s) worth a look' -f ([int]$r.Medium + [int]$r.Low))
            }
            Open-AsUser $r.Report
            Update-Buttons
        } else {
            $scanSummary.Text = 'The check did not finish. Click "Show details" at the bottom to see why.'
            $script:ScanProgress.Text = ''
            $script:CardAdware.Value.Text = 'Did not finish'
        }
    }
}
$btnStopScan.Add_Click({
    # Stop is a request, not a kill: the check finishes the step it is on and then stops cleanly.
    $script:Sync.Cancel = $true
    $btnStopScan.IsEnabled = $false
    $script:ScanProgress.Text = 'Stopping as soon as it is safe to...'
})
$btnScan.Add_Click({ Start-SafetyScan $false })
$btnScanDeep.Add_Click({ Start-SafetyScan $true })
$btnHomeScan.Add_Click({ Select-Tab 'scan'; Start-SafetyScan $false })
$btnHomeDebloat.Add_Click({ Select-Tab 'customize' })

# ---- One click
function Show-HomeResult($r) {
    $r = @($r)[-1]
    $script:ResultPanel.Visibility = 'Visible'
    if (-not $r) {
        $script:ResultTitle.Text = 'Something went wrong'
        $script:ResultText.Text = 'Click "Show details" at the bottom to see what happened. Anything that was changed can be undone in the Undo tab.'
        return
    }
    if ($r.PSObject.Properties['Refused'] -and $r.Refused) {
        $script:ResultTitle.Text = 'Nothing was changed'
        $script:ResultText.Text = $(if ($script:OtherAccount) { Get-QpAccountMessage } else { 'Some of it needs admin rights. Press Quiet my PC now again and say yes when Windows asks.' })
        $btnRestart.Visibility = 'Collapsed'; $btnUndoAll.Visibility = 'Collapsed'
        return
    }
    if ($r.Nothing) {
        $script:ResultTitle.Text = 'Already clean!'
        $script:ResultText.Text = 'This PC already has every recommended setting. Nothing needed changing.'
        $btnRestart.Visibility = 'Collapsed'; $btnUndoAll.Visibility = 'Collapsed'
        return
    }
    $lines = @()
    if ($r.Settings)      { $lines += "Switched off $($r.Settings) tracking and ads setting(s)." }
    if (@($r.BrandsQuieted).Count) { $lines += ('Quietened the extras from {0}. Their apps still work.' -f (@($r.BrandsQuieted) -join ', ')) }
    if ($r.AppsRemoved)   { $lines += "Removed $($r.AppsRemoved) unneeded app(s)." }
    if ($r.BytesFreed -gt 0) { $lines += "Freed about $(Format-QpBytes $r.BytesFreed) of space - it is in your Recycle Bin, empty it whenever you like." }
    if ($r.MemoryFreed -gt 0) { $lines += "Memory in use dropped by about $(Format-QpBytes $r.MemoryFreed)." }
    if ($r.PSObject.Properties['Failed'] -and ([int]$r.Failed + [int]$r.RefusedCount) -gt 0) { $lines += "Not everything worked: $($r.Text)" }
    $lines += ''
    $lines += 'Restart your PC to finish. Changed your mind? "Undo everything" restores settings; cleared files stay in your Recycle Bin, and removed apps reinstall from the Microsoft Store.'
    Show-MeterGains ([int64]$r.BytesFreed) ([int64]$r.MemoryFreed)
    $script:ResultTitle.Text = 'All done!'
    $script:ResultText.Text = $lines -join [Environment]::NewLine
    $script:LastRestorePoint = $r.RestorePoint
    $btnRestart.Visibility = 'Visible'; $btnUndoAll.Visibility = 'Visible'
    Update-Buttons
}

$btnOneClick.Add_Click({
    $s = $script:HomeCounts
    if ($s -and $s.Total -eq 0 -and $script:Elevated) {
        [void][System.Windows.MessageBox]::Show('Your PC is already in great shape. Nothing left for me to do.', 'Quietpane')
        return
    }
    # It always includes changes to Windows itself, so it always needs administrator rights.
    if (Request-Elevation 'oneclick' 'home') { return }
    $lines = @()
    if ($s.Privacy) { $lines += "  - switch off $($s.Privacy) tracking and ads setting(s)" }
    if ($s.Brands)  { $lines += ('  - quieten {0} background item(s) from {1}' -f $s.Brands, $s.BrandNames) }
    if ($s.Apps)    { $lines += "  - remove $($s.Apps) unneeded app(s)" }
    if ($s.Bytes -gt 0) { $lines += "  - free about $(Format-QpBytes $s.Bytes) (files go to your Recycle Bin)" }
    $msg = "Here is what I will do:`n`n" + ($lines -join "`n") + "`n`nAll of it can be undone afterwards. Close your games and browsers first, please.`n`nShall I go ahead?"
    if ([System.Windows.MessageBox]::Show($msg, 'Quietpane', 'YesNo', 'Question') -ne 'Yes') { return }
    $script:ResultPanel.Visibility = 'Collapsed'
    $ui.LogBox.AppendText([Environment]::NewLine)
    Start-Work -StatusText 'Cleaning your PC... this usually takes less than a minute.' -Work { Invoke-QpRecommended } -OnDone { param($r) Show-HomeResult $r; Update-StateAfterChange }
})

$btnRestart.Add_Click({
    if ([System.Windows.MessageBox]::Show('Restart now? Save anything you have open first.', 'Quietpane', 'YesNo', 'Question') -ne 'Yes') { return }
    Start-Process -FilePath 'shutdown.exe' -ArgumentList '/r', '/t', '5' -WindowStyle Hidden
})

$btnUndoAll.Add_Click({
    if (-not $script:LastRestorePoint) { return }
    if ([System.Windows.MessageBox]::Show('Put everything back exactly as it was before you pressed "Quiet my PC now"?', 'Quietpane', 'YesNo', 'Question') -ne 'Yes') { return }
    $ui.LogBox.AppendText([Environment]::NewLine)
    Start-Work -StatusText 'Putting everything back...' -Params @{ Path = $script:LastRestorePoint } -Work { param($Path) Invoke-QpUndo -Path $Path } -OnDone {
        param($result)
        $r = Get-UndoResult $result
        if ($r.Failed) {
            # Say so, and keep the button: whatever didn't come back can be tried again.
            $script:ResultTitle.Text = 'Most things are back - a few are not'
            $script:ResultText.Text = "$($r.Failed) change(s) could not be put back; everything else is as it was. Press Undo everything to try those again, or see Show details for what Windows said."
        } else {
            $script:ResultTitle.Text = 'Everything is back as it was'
            $script:ResultText.Text = "All settings were restored. Files are still in your Recycle Bin, and removed apps can be reinstalled from the Microsoft Store.`nRestart your PC to finish."
            $script:LastRestorePoint = $null
            $btnUndoAll.Visibility = 'Collapsed'
            $script:MeterSpace.Delta.Visibility = 'Collapsed'
            $script:MeterMemory.Delta.Visibility = 'Collapsed'
        }
        Update-StateAfterChange
    }
})

function Get-UndoResult($Result) {
    # What Invoke-QpUndo reported; anything unexpected counts as "couldn't tell", never as success.
    $r = @($Result) | Where-Object { $_ -and $_.PSObject.Properties['Failed'] } | Select-Object -Last 1
    if ($r) { return $r }
    return [pscustomobject]@{ Restored = 0; Failed = 1; Readable = $false }
}

$btnShowDetails.Add_Click({ Set-LogVisible $true })
$ui.LinkDetails.Add_Click({ Set-LogVisible (-not $script:LogVisible) })
$btnOpenReport.Add_Click({ if ($script:LastReport) { Open-AsUser $script:LastReport } })

$btnUndoRefresh.Add_Click({ Update-State })
$btnUndo.Add_Click({
    $sel = $script:UndoList.SelectedItem
    if (-not ($sel -is [System.Windows.Controls.ListBoxItem])) { [void][System.Windows.MessageBox]::Show('Pick a restore point from the list first.', 'Quietpane'); return }
    if ([System.Windows.MessageBox]::Show("Undo all changes from:`n$($sel.Content)?", 'Quietpane', 'YesNo', 'Question') -ne 'Yes') { return }
    $ui.LogBox.AppendText([Environment]::NewLine)
    Set-LogVisible $true
    Start-Work -StatusText 'Undoing...' -Params @{ Path = [string]$sel.Tag } -Work { param($Path) Invoke-QpUndo -Path $Path } -OnDone {
        param($result)
        $r = Get-UndoResult $result
        Update-StateAfterChange
        if ($r.PSObject.Properties['Refused'] -and $r.Refused) {
            [void][System.Windows.MessageBox]::Show("Nothing was undone. $($r.Reason)", 'Quietpane')
        } elseif ($r.Failed) {
            [void][System.Windows.MessageBox]::Show("$($r.Failed) change(s) could not be put back; everything else is as it was.`n`nThe restore point stays in the list, so you can try again. The details below say what Windows said.", 'Quietpane')
        }
    }
})

$ui.Tabs.Add_SelectionChanged({
    param($s, $e)
    if ($e.OriginalSource -eq $ui.Tabs) {
        Update-Buttons; Set-TimerQuick
        if ([string]$ui.Tabs.SelectedItem.Tag -eq 'cleanup') { Load-DockerStorage -Force }
    }
})
# F5 reads the PC again, as in most Windows apps. (If something is already running, the status line says so.)
$window.Add_PreviewKeyDown({ param($s, $e) if ($e.Key -eq 'F5') { $e.Handled = $true; Update-State } })

$window.Add_Closing({
    param($s, $e)
    if ($script:Job) {
        if ([System.Windows.MessageBox]::Show('Something is still running. Close anyway?', 'Quietpane', 'YesNo', 'Warning') -ne 'Yes') { $e.Cancel = $true; return }
    }
    $timer.Stop()
    $script:CleanupRefreshTimer.Stop()
    Stop-LiveSampler
})

$ui.Tabs.SelectedIndex = 0
if ($script:Elevated -and -not $SelfTest) {
    Show-ElevatedNote
    Select-Tab $script:Asked.Tab
    $script:PendingTicks = @($script:Asked.Ticks)
    # Settings from 2.0 are carried into your own store here, once the machine store has been checked -
    # never from an ordinary window, which doesn't open that folder at all.
    try { [void](Get-QpMachineStorePath); [void](Invoke-QpPreferenceMigration) } catch { $ui.LogBox.AppendText("$($_.Exception.Message)" + [Environment]::NewLine) }
    if ($script:OtherAccount) {
        # Nothing here is written to anyone's own store; choices last until this window closes.
        foreach ($row in $appearRow, $tempRow) { if ($row.Note) { $row.Note.Text = 'Changes here last until you close this window.'; $row.Note.Visibility = 'Visible' } }
    }
}

# ------------------------------------------------------------------ self-test / snapshot
function Get-UnnamedControls {
    <#
        Every control you can reach with the keyboard that a screen reader would have no name for. Used
        by the self-test, so a control added later without a name is caught rather than shipped.
    #>
    $found = New-Object System.Collections.ArrayList
    $stack = New-Object System.Collections.Stack
    $stack.Push($window)
    while ($stack.Count) {
        $el = $stack.Pop()
        $reachable = ($el -is [System.Windows.Controls.Primitives.ButtonBase] -or $el -is [System.Windows.Controls.Expander] -or
                      $el -is [System.Windows.Controls.TabItem] -or $el -is [System.Windows.Controls.ComboBox] -or
                      $el -is [System.Windows.Controls.ListBox] -or $el -is [System.Windows.Controls.TextBox] -or
                      ($el -is [System.Windows.Controls.ScrollViewer] -and $el.Focusable))
        if ($reachable) {
            $name = ''
            try { $name = [System.Windows.Automation.Peers.UIElementAutomationPeer]::CreatePeerForElement($el).GetName() } catch { }
            if (-not "$name".Trim()) { [void]$found.Add($el.GetType().Name) }
        } elseif ($el -is [System.Windows.Documents.Hyperlink]) {
            $name = ''
            try { $name = [System.Windows.Automation.Peers.ContentElementAutomationPeer]::CreatePeerForElement($el).GetName() } catch { }
            if (-not "$name".Trim()) { [void]$found.Add('Hyperlink') }
        }
        foreach ($child in [System.Windows.LogicalTreeHelper]::GetChildren($el)) { if ($child -is [System.Windows.DependencyObject]) { $stack.Push($child) } }
    }
    return @($found)
}
function Get-TabWords {
    <#
        How many words each tab shows - its text, labels and buttons, not the details log. Used by the
        self-test (QP_WORDS=1) to keep the window from filling up with words again.
    #>
    foreach ($tab in $ui.Tabs.Items) {
        $words = 0
        $stack = New-Object System.Collections.Stack
        $stack.Push($tab.Content)
        while ($stack.Count) {
            $el = $stack.Pop()
            $text = ''
            if ($el -is [System.Windows.Controls.TextBlock] -and $el.Visibility -eq 'Visible') { $text = $el.Text }
            elseif ($el -is [System.Windows.Controls.ContentControl] -and $el.Content -is [string]) { $text = $el.Content }
            elseif ($el -is [System.Windows.Controls.HeaderedContentControl] -and $el.Header -is [string]) { $text = $el.Header }
            if ($el -is [System.Windows.Controls.TextBox]) { $text = '' }   # the policy documents, read on demand
            $words += @("$text" -split '\s+' | Where-Object { $_ -match '\w' }).Count
            if ($el -is [System.Windows.UIElement] -and $el.Visibility -ne 'Visible') { continue }
            foreach ($child in [System.Windows.LogicalTreeHelper]::GetChildren($el)) { if ($child -is [System.Windows.DependencyObject]) { $stack.Push($child) } }
        }
        '{0}={1}' -f [System.Windows.Automation.AutomationProperties]::GetName($tab), $words
    }
}
function Test-FindingCards {
    <#
        A Medium file, a Low file, one card holding two files, and a setting. Every file gets Quarantine
        and Remove; the setting gets neither. Returns how many Quarantine buttons were drawn (4 is right)
        and how many controls on those cards have no name. The test files are its own, in Temp.
    #>
    $dir = Join-Path $env:TEMP ('qp-cards-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    [void][IO.Directory]::CreateDirectory($dir)
    try {
        $files = foreach ($n in 'one.exe', 'two.exe', 'three.exe', 'four.exe') { $p = Join-Path $dir $n; [IO.File]::WriteAllText($p, 'test'); $p }
        $medium = New-QpFinding -Severity Medium -Title 'Medium file' -Path $files[0] -Confidence Heuristic
        $low = New-QpFinding -Severity Low -Title 'Low file' -Path $files[1] -Confidence Heuristic
        $group = New-QpFinding -Severity Medium -Title '2 unsigned programs' -Confidence Heuristic
        $group | Add-Member -NotePropertyName Items -NotePropertyValue @((New-QpFinding -Severity Medium -Title 'three.exe' -Path $files[2]), (New-QpFinding -Severity Medium -Title 'four.exe' -Path $files[3]))
        $setting = New-QpFinding -Severity Medium -Title 'A proxy is configured' -Confidence Heuristic
        $script:ScanFindings = @($medium, $low, $group, $setting)
        $script:SevFilter = 'All'
        Show-Findings
        $quarantine = 0
        $stack = New-Object System.Collections.Stack
        $stack.Push($script:FindingsPanel)
        while ($stack.Count) {
            $el = $stack.Pop()
            if ($el -is [System.Windows.Controls.Button] -and (Get-ButtonLabel $el) -eq 'Quarantine') { $quarantine++ }
            foreach ($child in [System.Windows.LogicalTreeHelper]::GetChildren($el)) { if ($child -is [System.Windows.DependencyObject]) { $stack.Push($child) } }
        }
        return [pscustomobject]@{ Quarantine = $quarantine; Unnamed = @(Get-UnnamedControls).Count }
    } finally {
        [IO.Directory]::Delete($dir, $true)   # the four test files made above
        $script:ScanFindings = @()
        $script:FindingsPanel.Children.Clear()
    }
}
function Get-ListTexts($Panel) {
    <# Every line of words in a list, in order - the rows' names and notes included - for the self-test to read. #>
    $out = New-Object System.Collections.ArrayList
    function Walk($el) {
        if ($el -is [System.Windows.Controls.CheckBox] -and $el.Content -is [System.Windows.Controls.TextBlock]) { [void]$out.Add($el.Content.Text); return }
        if ($el -is [System.Windows.Controls.TextBlock]) { [void]$out.Add($el.Text); return }
        foreach ($c in [System.Windows.LogicalTreeHelper]::GetChildren($el)) { if ($c -is [System.Windows.DependencyObject]) { Walk $c } }
    }
    foreach ($c in $Panel.Children) { Walk $c }
    return @($out)
}
function Test-SignInCosts {
    <#
        Three startup programs with known costs: one Windows timed, one heavy, one not running. The
        worst must come first, each line must say its cost, and the total must add up.
    #>
    $items = @(
        [pscustomobject]@{ Id = 'a'; Name = 'Idle helper'; On = $true; Keep = $false; Locked = $false; Publisher = 'Test'; Command = 'a.exe'; Note = ''; Missing = $false; Everyone = $false },
        [pscustomobject]@{ Id = 'b'; Name = 'Heavy app'; On = $true; Keep = $false; Locked = $false; Publisher = 'Test'; Command = 'b.exe'; Note = ''; Missing = $false; Everyone = $false },
        [pscustomobject]@{ Id = 'c'; Name = 'Slow starter'; On = $true; Keep = $false; Locked = $false; Publisher = 'Test'; Command = 'c.exe'; Note = ''; Missing = $false; Everyone = $false }
    )
    $signIn = [pscustomobject]@{
        Times = [pscustomobject]@{ Logon = (Get-Date); Boot = (Get-Date) }
        Record = [pscustomobject]@{ Boot = [pscustomobject]@{ When = (Get-Date).AddDays(-2); Seconds = 35.5; ToDesktopSeconds = 18.5; AfterDesktopSeconds = 17 }; Slow = @{}; Stale = $false }
        Costs = @(
            [pscustomobject]@{ Id = 'a'; Name = 'Idle helper'; Running = $false; MemoryMB = 0; Copies = 0; StartedAfterSeconds = $null; WindowsSeconds = $null; WindowsWhen = $null },
            [pscustomobject]@{ Id = 'b'; Name = 'Heavy app'; Running = $true; MemoryMB = 500; Copies = 2; StartedAfterSeconds = 6.5; WindowsSeconds = $null; WindowsWhen = $null },
            [pscustomobject]@{ Id = 'c'; Name = 'Slow starter'; Running = $true; MemoryMB = 80; Copies = 1; StartedAfterSeconds = 2; WindowsSeconds = 3.2; WindowsWhen = (Get-Date).AddDays(-2) }
        )
    }
    Update-StartupList $items $signIn
    $order = @($script:Options['startup'] | ForEach-Object { $_.Title }) -join ','
    $all = (Get-ListTexts $script:StartupList) -join ' | '
    $result = '{0}; total line: {1}; restart line: {2}; windows timing: {3}; copies: {4}' -f $order,
        [bool]($all -match 'using 580\.0 MB right now'), [bool]($all -match 'timed your last restart at 35\.5 seconds'),
        [bool]($all -match 'Windows timed it at 3.2 seconds'), [bool]($all -match 'in 2 copies')
    $script:StartupList.Children.Clear()
    $script:Options['startup'].Clear()
    return $result
}
function New-TestAddon($Name, $Browser, $On, $BuiltIn, $Perms, $Policy, $Blocked = $false) {
    [pscustomobject]@{
        Id = "$Browser|Default|$Name"; ExtId = 'abcdefghijklmnopabcdefghijklmnop'; Browser = $Browser; BrowserKey = $Browser.ToLower()
        Profile = ''; Name = $Name; Version = '1.0'; On = $On; BuiltIn = $BuiltIn; Locked = $false; Blocked = $Blocked; BlockedByMe = $Blocked
        Source = 'You added it yourself'; Reach = (Get-QpExtensionReach -Permissions $Perms); Added = (Get-Date).AddDays(-400)
        Folder = ''; PolicyRoot = $Policy
    }
}
function Test-AddonList {
    <#
        Four add-ons: one that reads every site, one that only works on two, one that is part of the
        browser, and a Firefox one Quietpane cannot switch off. The widest reach must come first, the
        browser's own parts must not fill the list, and Firefox must say where to do it instead.
    #>
    $addons = @(
        (New-TestAddon 'Docs Offline' 'Edge' $false $false @('https://docs.google.com/*', 'https://drive.google.com/*') 'HKCU:\SOFTWARE\Policies\Microsoft\Edge'),
        (New-TestAddon 'Coupon Helper' 'Edge' $true $false @('<all_urls>', 'webRequest', 'history', 'storage') 'HKCU:\SOFTWARE\Policies\Microsoft\Edge'),
        (New-TestAddon 'Edge PDF Viewer' 'Edge' $true $true @('tabs') 'HKCU:\SOFTWARE\Policies\Microsoft\Edge'),
        (New-TestAddon 'Old Toolbar' 'Firefox' $true $false @('<all_urls>') '')
    )
    Update-AddonList $addons
    $order = @($script:Options['extensions'] | ForEach-Object { ($_.Title -split '   ')[0] }) -join ','
    $all = ((Get-ListTexts $script:AddonList) -join ' | ') + ' | ' + [string]$script:AddonSection.Expander.Header.Text
    $result = '{0}; reads every site: {1}; count: {2}; parts summed up: {3}; firefox: {4}' -f $order,
        [bool]($all -match 'Reads and changes everything on every site you visit'), [bool]($all -match '3, 2 read every site'),
        [bool]($all -match '1 more are part of the browsers themselves'), [bool]($all -match 'switch this off in Firefox itself')
    $script:AddonList.Children.Clear()
    $script:Options['extensions'].Clear()
    return $result
}
function Test-SpaceWins {
    <#
        Three suggestions drawn into the real window: one to move, one only Windows can clear, and one
        that had to stop looking. The ones you can act on get a button; the other says where to go.
    #>
    $before = $script:SpaceResult
    $script:SpaceResult = [pscustomobject]@{ Wins = @(
        [pscustomobject]@{ Id = 'installers'; Title = 'Installers you have already used'; Short = '3 of them, the newest from 7 March.'
            Why = 'An installer is only needed once.'; Bytes = [int64]3670016; Count = 3; CanRecycle = $true; Advice = ''; Truncated = $true
            Items = @(
                [pscustomobject]@{ Path = 'C:\Users\Someone\Downloads\setup.exe'; Name = 'setup.exe'; Bytes = [int64]2097152; When = (Get-Date).AddDays(-200) },
                [pscustomobject]@{ Path = 'C:\Users\Someone\Downloads\office.msi'; Name = 'office.msi'; Bytes = [int64]1048576; When = (Get-Date).AddDays(-700) },
                [pscustomobject]@{ Path = 'C:\Users\Someone\Desktop\driver.exe'; Name = 'driver.exe'; Bytes = [int64]524288; When = (Get-Date).AddDays(-400) }
            ) },
        [pscustomobject]@{ Id = 'windows.old'; Title = 'Your previous version of Windows'; Short = 'Kept after a Windows upgrade so you could go back.'
            Why = 'Windows removes this by itself.'; Bytes = [int64]12884901888; Count = 0; CanRecycle = $false; Truncated = $false
            Advice = 'Remove it in Settings > System > Storage > Temporary files, which does it safely. Quietpane will not touch it.'; Items = @() }
    ) }
    Show-SpaceWins
    $text = @()
    $buttons = @()
    $stack = New-Object System.Collections.Stack
    $stack.Push($script:SpaceWins)
    while ($stack.Count) {
        $el = $stack.Pop()
        # Anything hidden is skipped, so this is what a person actually sees on the card.
        if ($el -is [System.Windows.UIElement] -and $el.Visibility -ne 'Visible') { continue }
        if ($el -is [System.Windows.Controls.TextBlock]) { $text += $el.Text }
        if ($el -is [System.Windows.Controls.Button]) { $buttons += [string]$el.Content }
        foreach ($child in [System.Windows.LogicalTreeHelper]::GetChildren($el)) { if ($child -is [System.Windows.DependencyObject]) { $stack.Push($child) } }
    }
    $all = $text -join ' | '
    $result = 'rows: {0}; move button: {1}; size: {2}; windows only: {3}; stopped looking: {4}; files hidden: {5}' -f
        $script:SpaceWins.Children.Count, [bool]($buttons -contains 'Move 3 to the Recycle Bin'), [bool]($all -match '12\.00 GB'),
        [bool]($all -match 'Settings > System > Storage'), [bool]($all -match 'stopped looking after 20 seconds'),
        [bool]($all -notmatch 'setup\.exe')
    $script:SpaceWins.Children.Clear()
    $script:SpaceResult = $before
    return $result
}
function Test-SessionCard {
    <#
        A made-up session drawn into the real card: a quiet start, a hot spell that was held back, and a
        stretch where the PC slept. The card must name the worst of it, count the minutes, and own up to
        the gap - and the extra vitals line must show the three numbers the tiles have no room for.
    #>
    $t0 = (Get-Date).AddMinutes(-41)
    function New-Sample($mins, $cpu, $temp, $throttled, $speed, $commit, $mem, $top) {
        [pscustomobject]@{
            At = $t0.AddMinutes($mins); CpuUsage = $cpu; CpuTempC = $temp; CpuThrottled = $throttled; SpeedPct = $speed
            CpuTempSource = 'TZ'; CpuTempStuck = $false; CpuLimitPct = $(if ($throttled) { 61 } else { 100 }); CpuName = 'Test processor'
            CommitPct = $commit; CommitUsed = [double]24GB; CommitLimit = [double]27GB; MemUsed = [double]$mem; MemTotal = [double]16GB
            DiskBusyPct = 26; DiskQueue = 0.8; SpeedMhz = 2400
            CpuTop = @([pscustomobject]@{ Name = $top; Pct = $cpu }); Gpus = @(); Battery = $null
        }
    }
    $script:SessionWatch = New-QpSessionWatch -IntervalSeconds 10 -Now $t0
    [void](Add-QpSessionSample -Watch $script:SessionWatch -Reading (New-Sample 0 12 55 $false 100 40 3GB 'Windows Explorer'))
    # Seven readings ten seconds apart: over a minute very hot and held back, so both are worth saying.
    foreach ($i in 1..7) { [void](Add-QpSessionSample -Watch $script:SessionWatch -Reading (New-Sample (0.166 * $i) 96 96 $true 61 91 14GB 'A game')) }
    [void](Add-QpSessionSample -Watch $script:SessionWatch -Reading (New-Sample 40 20 60 $false 100 45 4GB 'A game'))
    # An alert that has to fire (memory at 91%) and the same one again, which must not fire twice.
    $hot = New-Sample 40 20 60 $false 100 91 4GB 'A game'
    $raised = @(Update-QpSessionAlerts -Watch $script:SessionWatch -Reading $hot -FreePct 4)
    $again = @(Update-QpSessionAlerts -Watch $script:SessionWatch -Reading $hot -FreePct 4)
    Show-SessionAlerts $raised
    Update-SessionCard
    $head = [string]$script:SessionHead.Text
    $lines = @(foreach ($child in $script:SessionLines.Children) { if ($child -is [System.Windows.Controls.TextBlock]) { $child.Text } }) -join ' | '
    $button = [string]$script:BtnSession.Content
    Switch-SessionWatch   # stop it again: the self-test must leave nothing running
    $after = [string]$script:BtnSession.Content
    $canSave = [string]$script:BtnSessionSave.Visibility
    # The timeline, as drawn: how many columns, and how many of them the gap swallowed.
    $bands = @(Get-QpSessionBands -Watch $script:SessionLastWatch -Columns 96)
    $legend = @($script:SessionChart.Children | Where-Object { $_ -is [System.Windows.Controls.WrapPanel] })
    $drawn = '{0} columns, {1} a gap, {2} held back, {3} legend words' -f $bands.Count,
        @($bands | Where-Object { $_.Heat -eq 'gap' }).Count,
        @($bands | Where-Object { $_.Held }).Count,
        $(if ($legend.Count) { $legend[0].Children.Count } else { 0 })
    # The report itself, built but never written to disk: the self-test changes nothing.
    $html = New-QpSessionReportHtml -Watch $script:SessionLastWatch
    $script:SessionWatch = $null; $script:SessionLast = $null; $script:SessionLastWatch = $null
    Update-SessionCard
    '{0}; very hot: {1}; held back: {2}; gap owned up to: {3}; busiest: {4}; stops: {5}; alerts: {6}; said once: {7}; report: {8}; timeline: {9}' -f
        $button, [bool]($head -match 'It ran very hot for'), [bool]($lines -match 'Held back to cool off for \d+ seconds, once'),
        [bool]($lines -match 'One stretch went unwatched'), [bool]($lines -match 'Busiest: A game'),
        [bool]($after -eq 'Watch this session'),
        (@($raised | ForEach-Object { $_.Id }) -join ','), ($again.Count -eq 0),
        ('{0} offered, {1} characters, {2} scripts' -f $canSave, $html.Length, [regex]::Matches($html, '<script').Count),
        $drawn
}
function Test-SteadyCard {
    <#
        Windows' own steadiness record, drawn into the real This PC list: a scored PC, then one where
        Windows has kept nothing, which must say so rather than show a zero.
    #>
    Update-SteadyCard ([pscustomobject]@{
        Score = 8.5; ScoreWhen = (Get-Date).AddHours(-1); Word = 'mostly steady'; Days = 30
        Crashes = 7; Hangs = 1; BlueScreens = 0; SuddenStops = 2; Available = $true
        Programs = @([pscustomobject]@{ Name = 'DCv2'; Count = 3 }); Uptime = [timespan]::FromHours(3)
    })
    $scored = Get-DetailsText $script:Details.ThisPC
    Update-SteadyCard ([pscustomobject]@{ Score = $null; Word = 'not scored'; Days = 30; Crashes = 0; Hangs = 0
        BlueScreens = 0; SuddenStops = 0; Available = $false; Programs = @(); Uptime = $null })
    $blank = Get-DetailsText $script:Details.ThisPC
    $script:SteadyLast = $null; $script:SteadyRead = $false
    'score: {0}; crashes named: {1}; sudden stops: {2}; awake: {3}; unscored says so: {4}' -f
        [bool]($scored -match "Windows' stability score: 8\.5 / 10"), [bool]($scored -match 'Stopped working, last 30 days: 8 programs, most often DCv2'),
        [bool]($scored -match 'PC stopped without warning: 2 times'), [bool]($scored -match 'Awake for: 3 hours'),
        [bool](($blank -match "stability score: Windows hasn't kept a record") -and ($blank -notmatch '0 / 10|: 0\b'))
}
function Test-LiveTiles {
    <#
        The Health tab, drawn into the real window several times.

        First a PC in trouble - hot, held back, nearly out of memory, with a game on top - which has to
        reach the one verdict that matters most rather than the biggest number. Then a PC that shares
        almost nothing, which has to say "not shared" in every empty place instead of drawing a zero,
        because a zero looks like an answer. Then two graphics cards, and built-in graphics alone.
    #>
    $busy = [pscustomobject]@{
        CpuName = 'Test processor'; CpuUsage = 96; CpuTempC = 97; CpuTempStuck = $false; CpuTempSource = 'TZ'
        CpuThrottled = $true; CpuLimitPct = 61; SpeedPct = 61; SpeedMhz = 1400
        CpuTop = @([pscustomobject]@{ Name = 'A game'; Pct = 74 }, [pscustomobject]@{ Name = 'Windows Explorer'; Pct = 6 })
        MemUsed = [double]14GB; MemTotal = [double]16GB; CommitPct = 93; CommitUsed = [double]25GB; CommitLimit = [double]27GB
        DiskBusyPct = 44; DiskQueue = 1.2; Battery = $null
        Gpus = @([pscustomobject]@{ Name = 'Test card'; Usage = 88; TempC = 71; TempMaxC = 95; Discrete = $true
                DedicatedUsed = [double]6GB; DedicatedTotal = [double]8GB; SharedUsed = 0; SharedTotal = 0
                Top = @([pscustomobject]@{ Name = 'A game'; Pct = 88 }) })
    }
    Update-DriveCard ([pscustomobject]@{ Name = 'Test SSD'; Media = 'SSD'; Health = 'Healthy'; WearPct = 4
            TempC = 47; WarnAtC = 87; PowerOnHours = 861; BytesWritten = [int64]9TB; FromDrive = $true })
    Update-LiveTiles $busy
    $hot = '{0} | {1} | {2} | {3} | {4} | {5}' -f $script:VerdictText.Text, $script:TileCpu.Value.Text, $script:TileCpu.Extra.Text,
        $script:TileMemory.Heat.Text, $script:TileDisk.Heat.Text, (Get-DetailsText $script:Details.Graphics)
    # The drive's slow story is in the list: its wear, hours and writing.
    $card = Get-DetailsText $script:Details.Drive
    # The busiest row: one line per program, and a game busy on both chips counted once, at its loudest.
    $rows = @(foreach ($row in $script:BusyRows.Children) { (@(foreach ($c in $row.Children) { if ($c -is [System.Windows.Controls.TextBlock]) { $c.Text } }) -join ' ') })
    $merged = '{0} rows: {1}' -f $rows.Count, ($rows -join ' / ')
    $noBattery = ($script:Details.Battery.Border.Visibility -eq 'Collapsed')

    $bare = [pscustomobject]@{
        CpuName = 'Test processor'; CpuUsage = 4; CpuTempC = $null; CpuTempStuck = $false; CpuThrottled = $false
        CpuTop = @(); MemUsed = [double]4GB; MemTotal = [double]16GB; CommitPct = $null
        DiskBusyPct = $null; Gpus = @(); Battery = $null
    }
    Update-DriveCard ([pscustomobject]@{ Name = 'Test HDD'; Media = 'HDD'; Health = 'Healthy'; WearPct = $null
            TempC = $null; WarnAtC = $null; PowerOnHours = $null; BytesWritten = $null; FromDrive = $false })
    Update-LiveTiles $bare
    $quiet = '{0} | {1} | {2} | {3}' -f $script:VerdictText.Text, $script:TileGpu.Value.Text, $script:TileDisk.Value.Text, $script:TileMemory.Heat.Text
    $bareList = (@(foreach ($box in $script:Details.Values) { Get-DetailsText $box }) -join ' | ')
    $driveQuiet = Get-DetailsText $script:Details.Drive

    # Two graphics cards: one list, each card's rows under its own name. Then built-in graphics alone,
    # which never report their own heat - so the list must not fill up with "not shared" for it.
    $two = $bare.PSObject.Copy()
    $two.Gpus = @(
        [pscustomobject]@{ Name = 'NVIDIA GeForce Test 4060'; Usage = 30; TempC = 55; TempMaxC = 95; Discrete = $true; DedicatedUsed = [double]1GB; DedicatedTotal = [double]8GB; SharedUsed = 0; SharedTotal = 0; Top = @() },
        [pscustomobject]@{ Name = 'Intel Test Graphics'; Usage = 12; TempC = $null; TempMaxC = $null; Discrete = $false; DedicatedUsed = 0; DedicatedTotal = [double]128MB; SharedUsed = [double]1GB; SharedTotal = [double]8GB; Top = @() })
    Update-LiveTiles $two
    $twoList = Get-DetailsText $script:Details.Graphics
    $twoCards = ($twoList -match '\[Test 4060\]') -and ($twoList -match '\[Intel Test Graphics\]') -and ($script:TileGpu.Extra.Text -match 'Also Intel Test Graphics: 12%')
    $one = $bare.PSObject.Copy()
    $one.Gpus = @($two.Gpus[1])
    Update-LiveTiles $one
    $builtIn = Get-DetailsText $script:Details.Graphics
    $builtInQuiet = ($builtIn -notmatch 'Temperature') -and ($builtIn -match 'borrowed from memory')

    Update-DriveCard $null
    $script:DriveRead = $false; $script:DriveLast = $null; $script:LastReading = $null
    'verdict worst first: {0}; held back named: {1}; memory word: {2}; drive heat: {3}; video memory folded in: {4}; {5}; drive life: {6}; calm: {7}; nothing invented: {8}; two cards: {9}; built-in graphics quiet: {10}; no battery box: {11}; drive temperature not shared: {12}' -f
        [bool]($hot -match 'held back to cool off'), [bool]($hot -match 'running at 61%'),
        [bool]($hot -match 'nearly full'), [bool]($hot -match '47.C'), [bool]($hot -match 'Video memory: 75% of'),
        $merged,
        [bool](($card -match 'Rated life used: 4%') -and ($card -match 'Switched on for: about 861 hours') -and ($card -match 'Written to it so far: ')),
        [bool]($quiet -match 'calm'),
        [bool](($quiet -match 'not shared') -and ($quiet -notmatch '\| 0%') -and ($bareList -match 'Temperature: not shared') -and ($bareList -notmatch ': 0%|: 0 MHz|: 0\.0 W')),
        [bool]$twoCards, [bool]$builtInQuiet, [bool]$noBattery,
        [bool](($driveQuiet -match 'Temperature: not shared') -and ($driveQuiet -notmatch 'Rated life|Switched on|Written'))
}
function Test-HealthFacts {
    <#
        The new rows, drawn from made-up PCs: one that shares everything (with a graphics fan that has
        stopped), one that shares nothing, and one that is offline. Temperatures follow the unit chosen.
    #>
    $script:FactsLast = [pscustomobject]@{ Cores = 10; Threads = 16; MemoryType = 'DDR5'; MemorySpeedMTs = 5200; MemorySticks = 2; MemorySlots = 4
        Maker = 'Test Maker'; Model = 'Book 15'; Windows = 'Windows 11 Home'; WindowsVersion = '25H2'; WindowsBuild = '26200.1'
        Screens = @('1920 x 1080, 144 Hz', '3840 x 2160, 60 Hz'); PowerPlan = 'Balanced' }
    $r = [pscustomobject]@{
        CpuName = 'Test processor'; CpuUsage = 20; CpuTempC = 47; CpuTempStuck = $false; CpuThrottled = $false; SpeedMhz = 2400
        CpuTop = @(); MemUsed = [double]8GB; MemTotal = [double]16GB; CommitPct = 50; DiskBusyPct = 3; DiskReadBps = 541; DiskWriteBps = 2048; Battery = $null
        Network = @([pscustomobject]@{ Kind = 'Wi-Fi'; DownBps = 44032; UpBps = 512 })
        Gpus = @([pscustomobject]@{ Name = 'Test card'; Usage = 10; TempC = 50; TempMaxC = 95; Discrete = $true; DedicatedUsed = [double]1GB; DedicatedTotal = [double]8GB
            SharedUsed = 0; SharedTotal = 0; EngineClockMhz = 1905; MemoryClockMhz = 7001; FanRpm = 0; Top = @() }) }
    Update-LiveTiles $r
    $all = (@(foreach ($box in $script:Details.Values) { Get-DetailsText $box }) -join ' | ')
    # The same PC, but a driver that says nothing about clocks or fan, a network Windows won't describe,
    # and no facts at all.
    $script:FactsLast = $null
    $r2 = $r.PSObject.Copy(); $r2.Network = $null
    $r2.Gpus = @([pscustomobject]@{ Name = 'Test card'; Usage = 10; TempC = 50; TempMaxC = 95; Discrete = $true; DedicatedUsed = [double]1GB; DedicatedTotal = [double]8GB
        SharedUsed = 0; SharedTotal = 0; EngineClockMhz = $null; MemoryClockMhz = $null; FanRpm = $null; Top = @() })
    Update-LiveTiles $r2
    $bare = (@(foreach ($box in $script:Details.Values) { Get-DetailsText $box }) -join ' | ')
    $r3 = $r2.PSObject.Copy(); $r3.Network = @()
    Update-LiveTiles $r3
    $offline = Get-DetailsText $script:Details.Network
    # Fahrenheit, for this window only: nothing is written.
    [void](Set-QpTempUnit -Unit F -SessionOnly)
    Update-LiveTiles $r
    $fahrenheit = (Get-DetailsText $script:Details.Processor) + ' | ' + $script:TileCpu.Heat.Text
    [void](Set-QpTempUnit -Unit C -SessionOnly)
    $script:LastReading = $null
    Update-HealthDetails
    'cores: {0}; memory: {1}; clocks: {2}; fan stopped: {3}; no clock or fan noise: {4}; network: {5}; not connected: {6}; network not shared: {7}; power plan: {8}; fans not shared: {9}; this pc: {10}; drive speeds: {11}; fahrenheit: {12}' -f
        [bool]($all -match 'Cores: 10 cores, 16 threads'),
        [bool](($all -match 'Type: DDR5') -and ($all -match 'Speed: 5,200 MT/s') -and ($all -match 'Slots used: 2 of 4')),
        [bool](($all -match 'Graphics clock: 1,905 MHz') -and ($all -match 'Video memory clock: 7,001 MHz')),
        [bool]($all -match 'Fan: stopped'),
        [bool](($bare -notmatch 'Graphics clock|Video memory clock|Fan:') -and ($bare -cnotmatch 'Cores:|Type:|Slots used|Power plan|Maker and model|Windows:')),
        [bool]($all -match 'Wi-Fi: 43\.0 KB/s down, 512 B/s up'),
        [bool]($offline -match 'Connection: not connected'),
        [bool]($bare -match 'Speed: not shared'),
        [bool]($all -match 'Power plan: Balanced'),
        [bool]($all -match "Fan speed: not shared by the maker"),
        [bool](($all -match 'Maker and model: Test Maker Book 15') -and ($all -match 'Windows: Windows 11 Home 25H2 \(build 26200\.1\)') -and ($all -match 'Screens: 1920 x 1080, 144 Hz; 3840 x 2160, 60 Hz')),
        [bool](($all -match 'Reading right now: 541 B/s') -and ($all -match 'Writing right now: 2\.0 KB/s')),
        [bool](($fahrenheit -match '117.F') -and ($fahrenheit -notmatch '47.C'))
}
function Test-Switches {
    <#
        The two switches in Settings, flipped the way a person flips them, against a pretend sign-in task
        (nothing on this PC is touched). A switch may show "on" only once the change has been made and read
        back: while it is being made it still shows how things were, and a change that fails leaves it
        where it was, with a message.
    #>
    $script:FakeTask = $null; $script:FakeFail = $false; $script:SeenDuring = @()
    $names = 'Get-QpSignInTask', 'Test-QpTaskWatches', 'Test-QpShortcuts', 'Enable-QpSignInStart', 'Disable-QpSignInStart'
    $real = @{}; foreach ($n in $names) { $real[$n] = (Get-Command $n -CommandType Function).ScriptBlock }
    Set-Item function:script:Get-QpSignInTask { $script:FakeTask }
    Set-Item function:script:Test-QpTaskWatches { param($t) [bool]$t.Watch }
    Set-Item function:script:Test-QpShortcuts { [pscustomobject]@{ StartMenu = $false; Desktop = $false } }
    Set-Item function:script:Enable-QpSignInStart { param([switch]$Watch)
        $script:SeenDuring += [bool]$script:SignInBox.IsChecked
        if ($script:FakeFail) { return [pscustomobject]@{ Ok = $false; Note = 'Task Scheduler said no.'; Copy = $null } }
        $script:FakeTask = [pscustomobject]@{ State = 'Ready'; Watch = [bool]$Watch }
        [pscustomobject]@{ Ok = $true; Note = 'Quietpane will start when you sign in.'; Copy = $null } }
    Set-Item function:script:Disable-QpSignInStart {
        if ($script:FakeFail) { throw 'Access is denied.' }
        $script:FakeTask = $null
        [pscustomobject]@{ Ok = $true; Note = 'Quietpane will no longer start when you sign in.'; Copy = $null } }
    $flip = { param($box) ([System.Windows.Automation.Peers.CheckBoxAutomationPeer]::new($box)).Toggle() }
    $wasElevated = $script:Elevated
    try {
        # Without administrator rights, flipping it asks Windows for them and changes nothing here.
        $script:Elevated = $false
        Update-PlaceControls
        $script:LastElevationRequest = $null; $script:SeenDuring = @()
        & $flip $script:SignInBox
        $asks = [bool]($script:LastElevationRequest -and $script:LastElevationRequest.Pending -eq 'signin' -and $script:LastElevationRequest.Tab -eq 'about') -and
            (-not $script:SignInBox.IsChecked) -and ($script:SeenDuring.Count -eq 0)
        # With them, it does the job - the rest of this test.
        $script:Elevated = $true
        $script:SignInBox.IsEnabled = $false   # as the window starts: nothing known yet
        $greyedUntilKnown = -not $script:SignInBox.IsEnabled
        Update-PlaceControls
        $startsOff = (-not $script:SignInBox.IsChecked) -and (-not $script:WatchBox.IsEnabled) -and $script:SignInBox.IsEnabled
        & $flip $script:SignInBox
        $on = [bool]$script:SignInBox.IsChecked -and $script:WatchBox.IsEnabled
        $notEarly = ($script:SeenDuring.Count -eq 1 -and $script:SeenDuring[0] -eq $false)
        & $flip $script:WatchBox
        $watching = [bool]$script:WatchBox.IsChecked -and $script:FakeTask.Watch
        $script:FakeFail = $true; $script:LastMessage = $null
        & $flip $script:SignInBox                      # switching off fails: it must stay on, and say why
        $staysOn = [bool]$script:SignInBox.IsChecked -and ($script:LastMessage -match 'Access is denied')
        $script:FakeTask = $null; Update-PlaceControls; $script:LastMessage = $null
        & $flip $script:SignInBox                      # switching on fails: it must stay off, and say why
        $staysOff = (-not $script:SignInBox.IsChecked) -and ($script:LastMessage -match 'Task Scheduler said no')
        # Fahrenheit, picked in Settings: every temperature changes at once, and nothing is written here.
        $script:TempButtons['F'].IsChecked = $true
        $f = (Get-QpTempUnit) -eq 'F'
        $script:TempButtons['C'].IsChecked = $true
        $c = (Get-QpTempUnit) -eq 'C'
    } finally {
        # The real ones back, exactly as they were.
        foreach ($n in $names) { Set-Item "function:script:$n" $real[$n] }
        $script:FakeTask = $null; $script:LastMessage = $null; $script:Elevated = $wasElevated
    }
    'greyed until known: {7}; starts off: {0}; on only once done: {1}; not shown early: {2}; watch follows: {3}; a failed switch-off stays on: {4}; a failed switch-on stays off: {5}; unit: {6}; without admin rights it asks and changes nothing: {8}' -f
        $startsOff, $on, $notEarly, $watching, $staysOn, $staysOff, ($f -and $c), $greyedUntilKnown, $asks
}
function Test-Shields {
    <#
        The shield, in the real window as an ordinary one draws it: it follows what is ticked, only a choice
        that needs administrator rights brings it, every shielded button keeps its name and gets the help
        text, pressing Apply then asks Windows instead of changing anything, and a window that has the
        rights shows none. Two real Privacy choices are used, with what they need set by the test.
    #>
    $was = $script:Elevated
    $user = @($script:Options['privacy'] | Where-Object { $_.Id -eq 'priv.feedback' })[0]
    $admin = @($script:Options['privacy'] | Where-Object { $_.Id -eq 'tel.diagtrack' })[0]
    $look = @($script:Options['customize'])[0]
    $saved = @{ U = $user.NeedsAdmin; A = $admin.NeedsAdmin; L = $look.NeedsAdmin }
    # Apply covers every page, so every page starts clear, and is put back as it was afterwards.
    $before = @{}
    foreach ($k in $script:ApplyLists) { $before[$k] = @(Get-SelectedIds $k) }
    try {
        $script:Elevated = $false
        Select-Tab 'privacy'
        foreach ($k in $script:ApplyLists) { foreach ($o in $script:Options[$k]) { $o.CheckBox.IsChecked = $false } }
        $user.NeedsAdmin = $false; $admin.NeedsAdmin = $true
        $user.CheckBox.IsChecked = $true; Update-TickCount
        $plain = -not (Test-Shielded $ui.BtnApply)
        $admin.CheckBox.IsChecked = $true; Update-TickCount
        $follows = $plain -and (Test-Shielded $ui.BtnApply)
        $named = ([System.Windows.Automation.AutomationProperties]::GetName($ui.BtnApply) -eq 'Apply 2 selected') -and
            ([System.Windows.Automation.AutomationProperties]::GetHelpText($ui.BtnApply) -eq $script:ShieldTip)
        $admin.CheckBox.IsChecked = $false; Update-TickCount
        $only = -not (Test-Shielded $ui.BtnApply) -and (Get-ButtonLabel $ui.BtnApply) -eq 'Apply 1 selected'
        $admin.CheckBox.IsChecked = $true; Update-TickCount
        # A tick on another page counts on this page's Apply, and goes to the admin window with the rest.
        $look.NeedsAdmin = $false; $look.CheckBox.IsChecked = $true; Update-TickCount
        $every = (Get-ButtonLabel $ui.BtnApply) -eq 'Apply 3 selected'
        $script:LastElevationRequest = $null
        Invoke-Selected $false
        $req = $script:LastElevationRequest
        $asked = [bool]($req -and $req.Pending -eq 'apply' -and $req.Tab -eq 'privacy' -and -not $script:Job -and
            @($req.Ticks | Where-Object { $_[0] -eq 'privacy' -and $_[1] -eq 'tel.diagtrack' }).Count -eq 1)
        $every = $every -and [bool]($req -and @($req.Ticks | Where-Object { $_[0] -eq 'customize' -and $_[1] -eq [string]$look.Id }).Count -eq 1)
        $look.CheckBox.IsChecked = $false; Update-TickCount
        $others = (Test-Shielded $btnOneClick) -and (Test-Shielded $btnShortcut) -and (Test-Shielded $script:BtnMachineUndo)
        $unnamed = @(Get-UnnamedControls).Count
        $script:Elevated = $true
        Set-ShieldState $ui.BtnApply $true
        $none = -not (Test-Shielded $ui.BtnApply) -and (Get-ButtonLabel $ui.BtnApply) -eq 'Apply 2 selected'
    } finally {
        $script:Elevated = $was
        $user.NeedsAdmin = $saved.U; $admin.NeedsAdmin = $saved.A; $look.NeedsAdmin = $saved.L
        foreach ($k in $script:ApplyLists) { foreach ($o in $script:Options[$k]) { $o.CheckBox.IsChecked = ($before[$k] -contains $o.Id) } }
        Update-TickCount
        Select-Tab 'home'
    }
    'follows the ticks: {0}; only for what needs it: {1}; named with help: {2}; asks instead of changing: {3}; one-click, shortcuts and machine undo: {4}; none with admin rights: {5}; unnamed controls: {6}; every page in one Apply: {7}' -f
        $follows, $only, $named, $asked, $others, $none, $unnamed, $every
}

function Test-ChoicesFile {
    <#
        A choices file saved from what is ticked, read back and loaded into the window: only boxes really
        on screen are ticked, anything else in the file is left out and counted, a broken file ticks
        nothing, and nothing on the PC is changed. The files are its own, in Temp.
    #>
    $names = 'Invoke-QpPrivacy', 'Invoke-QpVendor', 'Invoke-QpCustomize', 'Invoke-QpRecommended', 'Invoke-QpUndo'
    $script:ChangeCalls = New-Object System.Collections.ArrayList
    foreach ($n in $names) { Set-Item "function:script:$n" ([scriptblock]::Create("[void]`$script:ChangeCalls.Add('$n')")) }
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('qp-choices-' + [guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($dir)
    $ticked = { (@($script:Options['privacy'] | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Id }) -join ',') }
    try {
        foreach ($o in @($script:Options['privacy'])) { $o.CheckBox.IsChecked = ($o.Id -ceq 'priv.feedback') }
        $file = Join-Path $dir 'mine.json'
        $saved = Save-QpChoices -Path $file -Choices (Get-TickedChoices)
        foreach ($o in @($script:Options['privacy'])) { $o.CheckBox.IsChecked = $false }
        Set-TicksFromChoices (Read-QpChoices -Path $file)
        $back = (& $ticked) -eq 'priv.feedback'
        $mixed = Join-Path $dir 'mixed.json'
        [IO.File]::WriteAllText($mixed, '{"Quietpane":"choices","Version":1,"Choices":{"privacy":["tel.diagtrack","no.such.setting"],"customize":["fe.extensions"]}}')
        Set-TicksFromChoices (Read-QpChoices -Path $mixed)
        # Personalize is on screen now, so its choice is ticked too; only the unknown one is counted.
        $custom = (@($script:Options['customize'] | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Id }) -join ',') -eq 'fe.extensions'
        $only = ((& $ticked) -eq 'tel.diagtrack') -and $custom
        $counted = $ui.Status.Text -match ' 1 in the file '
        $broken = Join-Path $dir 'broken.json'
        [IO.File]::WriteAllText($broken, '{"Quietpane":"choices","Version":1,"Choices":{"privacy":["priv.feedback"]},"Run":"calc"}')
        Set-TicksFromChoices (Read-QpChoices -Path $broken)
        $refused = ($ui.Status.Text -match 'Nothing was ticked') -and ((& $ticked) -eq 'tel.diagtrack')
        $nothing = $script:ChangeCalls.Count -eq 0
    } finally {
        foreach ($n in $names) { Remove-Item "function:script:$n" -ErrorAction SilentlyContinue }
        foreach ($o in @($script:Options['privacy']) + @($script:Options['customize'])) { $o.CheckBox.IsChecked = $false }
        [IO.Directory]::Delete($dir, $true)
    }
    'saved: {0}; read back: {1}; only what is on screen: {2}; the rest counted: {3}; a broken file ticks nothing: {4}; nothing changed: {5}' -f $saved, $back, $only, $counted, $refused, $nothing
}

function Test-RelaunchView {
    <#
        What a window opened with administrator rights is asked to show - the tab, the ticks and the note -
        drawn from real arguments, with every function that changes anything replaced by one that only
        notes it was called. The view has to come back exactly, the choices that aren't really on that
        tab have to be dropped, hostile values have to be ignored, and nothing at all may be changed.
    #>
    $names = 'Invoke-QpPrivacy', 'Invoke-QpVendor', 'Invoke-QpStartup', 'Invoke-QpRemoveApps', 'Invoke-QpCleanup', 'Invoke-QpDeviceAccess', 'Invoke-QpExtension',
        'Invoke-QpRecommended', 'Invoke-QpUndo', 'Invoke-QpVendorUninstall', 'Invoke-QpPutBack', 'Enable-QpSignInStart', 'Disable-QpSignInStart', 'New-QpShortcuts', 'Remove-QpShortcuts', 'Invoke-QpRemediate'
    $script:ChangeCalls = New-Object System.Collections.ArrayList
    foreach ($n in $names) { Set-Item "function:script:$n" ([scriptblock]::Create("[void]`$script:ChangeCalls.Add('$n')")) }
    $wasAsked = $script:Asked; $wasElevated = $script:Elevated
    try {
        $pairs = @()
        $pairs += ,@('privacy', 'tel.diagtrack')
        $pairs += ,@('privacy', 'no.such.setting')
        $pairs += ,@('startup', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run|Chat app')
        $script:Asked = Test-QpElevationArguments -ForUser $script:MySid.Value -Tab 'privacy' -Tick (ConvertTo-QpTickList $pairs) -Pending 'apply'
        $script:Elevated = $true
        Show-ElevatedNote
        Select-Tab $script:Asked.Tab
        $script:PendingTicks = @($script:Asked.Ticks)
        Update-FromState @{ Privacy = @{}; Vendors = @(); Apps = @(); Startup = @(); Devices = @(); Addons = @(); Cleanup = @(); Restore = @(); Problems = @(); Policy = @{} }
        $tabOk = [string]$ui.Tabs.SelectedItem.Tag -eq 'privacy'
        $ticked = @(foreach ($k in 'privacy', 'devices', 'extensions') { $script:Options[$k] | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Id } })
        $ticksOk = ($ticked -join ',') -eq 'tel.diagtrack'
        $noteOk = [bool]($script:ElevatedNote -and [object]::ReferenceEquals($script:TabPanels['privacy'].Children[0], $script:ElevatedNote) -and
            ([System.Windows.Automation.AutomationProperties]::GetName($script:ElevatedNote) -match 'press Apply selected'))
        $bad = Test-QpElevationArguments -ForUser 'S-1-5-21-x' -Tab 'nowhere' -Tick 'AAAA"' -Pending 'apply;calc'
        $hostile = ($bad.RequesterSid -eq '') -and ($bad.Tab -eq 'home') -and (@($bad.Ticks).Count -eq 0) -and ($bad.Pending -eq '')
        $nothing = ($script:ChangeCalls.Count -eq 0)
    } finally {
        foreach ($n in $names) { Remove-Item "function:script:$n" -ErrorAction SilentlyContinue }
        if ($script:ElevatedNote -and $script:ElevatedNote.Parent) { $script:ElevatedNote.Parent.Children.Remove($script:ElevatedNote) }
        $script:ElevatedNote = $null
        $script:Asked = $wasAsked; $script:Elevated = $wasElevated
        foreach ($o in $script:Options['privacy']) { $o.CheckBox.IsChecked = $false }
        Select-Tab 'home'
    }
    'tab: {0}; ticks, and only real ones: {1}; note: {2}; hostile values ignored: {3}; nothing changed: {4}' -f $tabOk, $ticksOk, $noteOk, $hostile, $nothing
}

function Test-Handoff {
    <#
        Asking for administrator rights, with pretend windows instead of real ones - no prompt ever
        appears. Windows' prompt declined, or a launch that fails: this window stays, usable, and still
        holds the one-at-a-time mutex. A new window that ends straight away: this one takes the mutex back.
        One that shows itself: this one closes. The console flashing up first doesn't count as the window.
        Slow: this one is usable again after a minute and still closes if the other turns up. Another
        Quietpane taking the mutex in between: that one is the window to use. A mutex left behind by a
        crash counts as free; one this window may not open means Quietpane is already open. The mutex is
        only ever taken and let go on this window's own thread, and the command line uses -File.
    #>
    function New-FakeChild([bool]$Exited, [int64]$Handle, [string]$Title) {
        $c = [pscustomobject]@{ HasExited = $Exited; MainWindowHandle = [IntPtr]$Handle; MainWindowTitle = $Title }
        $c | Add-Member -MemberType ScriptMethod -Name Refresh -Value { }
        return $c
    }
    $r = [ordered]@{}
    $wasLaunch = $script:LaunchElevated
    $realEnter = (Get-Command Enter-QuietpaneMutex -CommandType Function).ScriptBlock
    $wasName = $script:MutexName
    $reset = { $script:Handoff = $null; $script:HandoffClosed = $false; $script:HandedOver = $false; $window.IsEnabled = $true; $ui.Status.Text = '' }
    # Asking only ever happens from a window without admin rights, so the test is that window, whoever runs it.
    $wasElevated = $script:Elevated
    $script:Elevated = $false
    $script:HandoffTest = $true
    try {
        $script:MutexThreads.Clear()
        [void](Enter-QuietpaneMutex 0)
        & $reset
        $script:LaunchElevated = { param($a) throw (New-Object System.ComponentModel.Win32Exception 1223) }
        [void](Request-Elevation 'apply' 'privacy')
        $r.declined = (-not $script:Handoff) -and $window.IsEnabled -and $ui.Status.Text -eq 'Nothing was changed.' -and -not $script:HandoffClosed -and $script:MutexThreads.Count -eq 1
        & $reset
        $script:LaunchElevated = { param($a) throw 'The system cannot find the file specified.' }
        [void](Request-Elevation 'apply' 'privacy')
        $r.failure = (-not $script:Handoff) -and $window.IsEnabled -and $ui.Status.Text -match "couldn't open" -and $script:MutexThreads.Count -eq 1
        $argsOk = $script:LastArgLine -match '-File "[^"]+\.ps1"' -and $script:LastArgLine -match ' -Elevated$' -and $script:LastArgLine -match ' -ForUser S-1-' -and $script:LastArgLine -notmatch '-Command'
        & $reset
        $script:FakeChild = New-FakeChild $true 0 ''
        $script:LaunchElevated = { param($a) $script:FakeChild }
        [void](Request-Elevation 'apply' 'privacy')
        $wasDisabled = -not $window.IsEnabled
        Watch-Handoff
        $r.exits = $wasDisabled -and $window.IsEnabled -and $ui.Status.Text -match "didn't open" -and -not $script:HandoffClosed
        & $reset
        $script:FakeChild = New-FakeChild $false 5 'C:\WINDOWS\System32\WindowsPowerShell\v1.0\powershell.exe'
        [void](Request-Elevation 'apply' 'privacy')
        Watch-Handoff
        $r.flash = [bool]$script:Handoff -and -not $script:HandoffClosed -and -not $window.IsEnabled
        $script:FakeChild.MainWindowHandle = [IntPtr]7; $script:FakeChild.MainWindowTitle = 'Quietpane - by KomodoWorks (admin)'
        Watch-Handoff
        $r.ready = [bool]$script:HandoffClosed -and -not $script:Handoff
        & $reset
        [void](Enter-QuietpaneMutex 0)
        $script:FakeChild = New-FakeChild $false 0 ''
        [void](Request-Elevation 'apply' 'privacy')
        $script:Handoff.Started = (Get-Date).AddSeconds(-61)
        Watch-Handoff
        $slowUsable = $window.IsEnabled -and $ui.Status.Text -match 'taking a long time' -and [bool]$script:Handoff
        $script:FakeChild.MainWindowHandle = [IntPtr]9; $script:FakeChild.MainWindowTitle = 'Quietpane - by KomodoWorks (admin)'
        Watch-Handoff
        $r.slow = $slowUsable -and [bool]$script:HandoffClosed
        & $reset
        [void](Enter-QuietpaneMutex 0)
        $script:FakeChild = New-FakeChild $true 0 ''
        [void](Request-Elevation 'apply' 'privacy')
        Set-Item function:script:Enter-QuietpaneMutex { param([int]$WaitMs = 0) $false }
        Watch-Handoff
        Set-Item function:script:Enter-QuietpaneMutex $realEnter
        $r.third = [bool]$script:HandoffClosed -and $script:HandedOver
        $threads = @($script:MutexThreads | Sort-Object -Unique)
        $r.oneThread = ($threads.Count -eq 1 -and $threads[0] -eq [System.Threading.Thread]::CurrentThread.ManagedThreadId)
        # A mutex left behind by a Quietpane that crashed.
        Exit-QuietpaneMutex
        $script:OnlyInstance = $null
        $script:MutexName = "Local\Quietpane-selftest-abandoned-$PID"
        $ps = [powershell]::Create()
        [void]$ps.AddScript({ param($n) $m = New-Object System.Threading.Mutex($false, $n); [void]$m.WaitOne(); 'held' }).AddArgument($script:MutexName)
        [void]$ps.Invoke(); $ps.Dispose()
        $r.abandoned = [bool](Enter-QuietpaneMutex 0)
        Exit-QuietpaneMutex
        # One this window may not even open: another account's, or one with more rights.
        $script:OnlyInstance = $null
        $script:MutexName = "Local\Quietpane-selftest-foreign-$PID"
        $sec = New-Object System.Security.AccessControl.MutexSecurity
        $sec.AddAccessRule((New-Object System.Security.AccessControl.MutexAccessRule((New-Object System.Security.Principal.SecurityIdentifier('S-1-5-18')), 'FullControl', 'Allow')))
        $created = $false
        $foreign = New-Object System.Threading.Mutex($false, $script:MutexName, [ref]$created, $sec)
        $r.foreign = -not (Enter-QuietpaneMutex 0)
        $foreign.Dispose()
    } finally {
        $script:LaunchElevated = $wasLaunch
        Set-Item function:script:Enter-QuietpaneMutex $realEnter
        $script:HandoffTest = $false
        $script:Elevated = $wasElevated
        & $reset
        try { if ($script:OnlyInstance) { $script:OnlyInstance.Dispose() } } catch { }
        $script:OnlyInstance = $null
        $script:MutexName = $wasName
    }
    (($r.Keys | ForEach-Object { '{0}: {1}' -f $_, $r[$_] }) -join '; ') + ('; command line: {0}' -f $argsOk)
}

function Test-Glance {
    <#
        The "At a glance" boxes, filled from a made-up PC: a leftover to clear, a restore point, an app
        that starts at sign-in and nothing else. Each box sums up its tab; a box with nothing says so.
    #>
    Update-FromState @{
        Privacy = @{}; Vendors = @(); Apps = @(); InstalledApps = @(); Devices = @(); Addons = @(); Problems = @()
        Startup = @([pscustomobject]@{ Id = 'a'; Name = 'Chat app'; On = $true; Keep = $false; Locked = $false; Publisher = 'Test'; Command = 'a.exe'; Note = ''; Missing = $false; Everyone = $false },
                    [pscustomobject]@{ Id = 'b'; Name = 'Old helper'; On = $false; Keep = $false; Locked = $false; Publisher = 'Test'; Command = 'b.exe'; Note = ''; Missing = $false; Everyone = $false })
        Cleanup = @([pscustomobject]@{ Id = 'temp'; Title = 'Temporary files'; Description = 'Left behind by programs.'; SizeBytes = [int64]5MB; TotalBytes = [int64]5MB; EligibleBytes = [int64]5MB; Category = 'Temporary files and crash dumps'; ActionType = 'FileCleanup'; DefaultSelected = $true; Recommended = $true; Protected = $false; Availability = 'Available' })
        Restore = @([pscustomobject]@{ Name = '20260930-101500-one-click'; Path = 'C:\nowhere'; Changes = 3; Undone = $false })
    }
    $g = @{}
    foreach ($k in 'apps', 'cleanup', 'undo', 'vendors') { $g[$k] = Get-DetailsText $script:GlanceBoxes[$k] }
    'apps: {0}; leftovers: {1}; drive: {2}; restore points: {3}; brands: {4}' -f
        [bool](($g.apps -match 'Start when you sign in: 1 on, 1 off') -and ($g.apps -match 'Installed apps: none found')),
        [bool]($g.cleanup -match 'Visible / eligible now: 5\.0 MB / 5\.0 MB'), [bool]($g.cleanup -match 'Drive [A-Z]:: .+ free of '),
        [bool](($g.undo -match 'Restore points: 1') -and ($g.undo -match 'Newest: .*Quiet my PC now')),
        [bool](($g.vendors -match 'Brand software found: none that Quietpane knows') -and ($g.vendors -match 'Still switched on: nothing'))
}

function Test-HealthLayout {
    <#
        The two columns at the window's usual width and at its narrowest: side by side when there is
        room, the list underneath when there is not - and nothing cut off at the right either way. The
        pages stay in one column down the left at both widths.
    #>
    $was = $ui.Tabs.SelectedIndex
    $ui.Tabs.SelectedIndex = 1
    $wasWidth = $window.Width
    $result = foreach ($w in 1200, 760) {
        $window.Width = $w
        Update-TabIcons $w
        $root = $window.Content
        $size = [System.Windows.Size]::new([double]$w, 900)
        $root.Measure($size); $root.Arrange([System.Windows.Rect]::new($size)); $root.UpdateLayout()
        $at = $healthRight.TranslatePoint([System.Windows.Point]::new(0, 0), $healthLeft)
        $sv = $healthPanel.Parent
        $fits = ($healthLeft.ActualWidth + $healthLeft.Margin.Right -le $sv.ViewportWidth) -and ($healthRight.ActualWidth -le $sv.ViewportWidth)
        $side = ($at.X -gt 0 -and [math]::Abs($at.Y) -lt 1)
        $under = ($at.Y -ge $healthLeft.ActualHeight - 1)
        $at0 = @($ui.Tabs.Items | ForEach-Object { $_.TranslatePoint([System.Windows.Point]::new(0, 0), $ui.Tabs) })
        $column = (@($at0 | ForEach-Object { [math]::Round($_.X) } | Sort-Object -Unique).Count -eq 1) -and (@($at0 | ForEach-Object { [math]::Round($_.Y) } | Sort-Object -Unique).Count -eq $at0.Count)
        '{0}: {1}, fits {2}, pages in one column {3}' -f $w, $(if ($side) { 'side by side' } elseif ($under) { 'list underneath' } else { 'overlapping' }), $fits, $column
    }
    $window.Width = $wasWidth
    Update-TabIcons $wasWidth
    $ui.Tabs.SelectedIndex = $was
    $result -join '; '
}

function Test-Theme {
    <#
        Light and dark, switched live in the real window, and back again. The window's own background (from
        its XAML), a line of text built in code, and a tile's bar must all follow - because they all hold
        the same shared brushes - and every colour written anywhere in this file must have a dark partner.
    #>
    $was = $script:ActiveTheme
    $ink = $script:VerdictText.Foreground; $bar = $script:TileCpu.Fill.Stroke
    $shared = [object]::ReferenceEquals($ink, (Get-Brush '#0F1B1C')) -and [object]::ReferenceEquals($bar, (Get-Brush 'bar.ok'))
    $want = { param($k, $t) '#FF' + $script:Palette[$k][$t].Substring(1) }
    Set-Theme 'Dark'
    # The window background comes from its XAML by name, so it is read afresh rather than held.
    $dark = ("$($window.Background.Color)" -eq (& $want '#FAF6EC' 'Dark')) -and ("$($ink.Color)" -eq (& $want '#0F1B1C' 'Dark')) -and
        ("$($bar.Color)" -eq (& $want 'bar.ok' 'Dark'))
    Set-Theme 'Light'
    $light = ("$($window.Background.Color)" -eq (& $want '#FAF6EC' 'Light')) -and ("$($ink.Color)" -eq (& $want '#0F1B1C' 'Light')) -and
        ("$($bar.Color)" -eq (& $want 'bar.ok' 'Light'))
    # Following Windows: what Windows says is faked here, so this proves the logic without changing
    # anybody's settings. Match Windows follows it; a fixed choice ignores it.
    $wasChoice = $script:AppearanceChoice
    Set-Item function:script:Get-WindowsTheme { 'Dark' }
    $script:AppearanceChoice = 'System'; $script:ThemeCheckedAt = [datetime]::MinValue
    Sync-ThemeWithWindows
    $follows = ($script:ActiveTheme -eq 'Dark')
    Set-Theme 'Light'; $script:AppearanceChoice = 'Light'; $script:ThemeCheckedAt = [datetime]::MinValue
    Sync-ThemeWithWindows
    $holds = ($script:ActiveTheme -eq 'Light')
    $script:AppearanceChoice = $wasChoice
    Set-Theme $was
    $lines = @(Get-Content -LiteralPath $PSCommandPath | Where-Object { $_ -notmatch '= @\{ Light = ' })
    $used = @($lines | ForEach-Object { [regex]::Matches($_, '#[0-9A-Fa-f]{6}\b') | ForEach-Object { $_.Value.ToUpperInvariant() } } | Sort-Object -Unique)
    $missing = @($used | Where-Object { -not $script:Palette.Contains($_) })
    # A shared brush that something froze would quietly stop following the theme. There must be none.
    $frozen = @($script:BrushCache.Keys | Where-Object { $script:BrushCache[$_].IsFrozen })
    'live switch: {0}; back to light: {1}; shared: {2}; follows Windows: {7}; a fixed choice holds: {8}; frozen: {3}; every colour has a dark partner: {4} ({5} colours{6})' -f $dark, $light, $shared,
        $(if ($frozen.Count) { $frozen -join ',' } else { 'none' }),
        ($missing.Count -eq 0), $used.Count, $(if ($missing.Count) { ', missing ' + ($missing -join ',') } else { '' }), $follows, $holds
}

function Test-UpdateOffer {
    <#
        The Settings line and the Home offer, drawn into the real window from a made-up Downloads folder: a
        newer Quietpane ZIP must be offered by version, an older one must not, and nothing else is read.
    #>
    $t = Join-Path $env:TEMP ('qp-offer-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $t | Out-Null
    try {
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        function New-OfferZip([string]$Name, [string]$Version) {
            $src = Join-Path $t ('s' + [guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path (Join-Path $src 'src') -Force | Out-Null
            Set-Content -LiteralPath (Join-Path $src 'src\Quietpane.psm1') -Value ("`$script:AppVersion  = '$Version'")
            Set-Content -LiteralPath (Join-Path $src 'Quietpane.ps1') -Value '# window'
            [IO.Compression.ZipFile]::CreateFromDirectory($src, (Join-Path $t $Name))
            Remove-Item -LiteralPath $src -Recurse -Force
        }
        New-OfferZip 'Quietpane.zip' '99.0.0'
        New-OfferZip 'Quietpane (1).zip' '0.1.0'
        Update-UpdateOffer -Folder $t
        $offered = ($script:UpdatePanel.Visibility -eq 'Visible') -and ($script:UpdateText.Text -eq 'Quietpane 99.0.0 is in your Downloads.')
        Remove-Item -LiteralPath (Join-Path $t 'Quietpane.zip') -Force
        Update-UpdateOffer -Folder $t
        $quiet = ($script:UpdatePanel.Visibility -eq 'Collapsed')
    } finally { Remove-Item -LiteralPath $t -Recurse -Force -ErrorAction SilentlyContinue }
    'offered: {0}; older ignored: {1}; version line: {2}' -f $offered, $quiet, [bool]($script:VersionLine.Text -match "^You have Quietpane $([regex]::Escape($info.Version)), from \d+ \w+ 20\d\d")
}

function Test-Badge {
    # The taskbar badge draws and clears again.
    Update-TaskbarBadge ([pscustomobject]@{ Count = 3 })
    $drawn = $null -ne $window.TaskbarItemInfo.Overlay -and $window.Title -like '*3 things*'
    Update-TaskbarBadge $null
    return ($drawn -and $null -eq $window.TaskbarItemInfo.Overlay -and $window.Title -eq 'Quietpane - by KomodoWorks')
}

function Get-PageExpanders($Element) {
    <# Every section on a page, those inside other sections too, open or closed. #>
    foreach ($c in [System.Windows.LogicalTreeHelper]::GetChildren($Element)) {
        if ($c -is [System.Windows.Controls.Expander]) { $c }
        if ($c -is [System.Windows.DependencyObject]) { Get-PageExpanders $c }
    }
}

function Save-WindowPicture([string]$Path) {
    <# The window as it is now, laid out at its own size and saved as a PNG. Nothing is shown on screen. #>
    Update-TabIcons $window.Width
    $root = $window.Content
    $size = [System.Windows.Size]::new([double]$window.Width, [double]$window.Height - 40)
    $root.Measure($size)
    $root.Arrange([System.Windows.Rect]::new($size))
    $root.UpdateLayout()
    $rtb = New-Object System.Windows.Media.Imaging.RenderTargetBitmap([int]$size.Width, [int]$size.Height, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
    $bg = New-Object System.Windows.Media.DrawingVisual
    $dc = $bg.RenderOpen(); $dc.DrawRectangle((Get-Brush '#FAF6EC'), $null, [System.Windows.Rect]::new($size)); $dc.Close()
    $rtb.Render($bg)
    $rtb.Render($root)
    $enc = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($rtb))
    $fs = [IO.File]::Create($Path)
    try { $enc.Save($fs) } finally { $fs.Close() }
}

if ($SelfTest) {
    if ($env:QP_PAGES) {
        # Every page, in the light and in the dark, saved as a picture into that folder from this PC's real
        # state (read-only, as the snapshot does), and every control checked for a name in both.
        Update-FromState (& $script:ReadState)
        [void][IO.Directory]::CreateDirectory($env:QP_PAGES)
        $drawn = 0; $full = 0; $unnamed = @(); $menu = @()
        $choice0 = $script:AppearanceChoice
        foreach ($t in 'Light', 'Dark') {
            Set-Theme $t
            # Settings shows the theme being drawn as picked. The choice is set first, so ticking its button
            # changes nothing and writes nothing.
            $script:AppearanceChoice = $t
            $script:AppearButtons[$t].IsChecked = $true
            for ($i = 0; $i -lt $ui.Tabs.Items.Count; $i++) {
                $ui.Tabs.SelectedIndex = $i
                Update-Buttons
                $file = Join-Path $env:QP_PAGES ('{0}-{1:D2}-{2}.png' -f $t.ToLowerInvariant(), $i, [string]$ui.Tabs.SelectedItem.Tag)
                Save-WindowPicture $file
                if ((Get-Item -LiteralPath $file).Length -gt 1000) { $drawn++ }
            }
            $unnamed += @(Get-UnnamedControls | ForEach-Object { "$t/$_" })
            # The menu, closed and then open: open, it shows every name over the page, and the page stays put.
            $ui.Tabs.SelectedIndex = 0
            $page = $ui.Tabs.Template.FindName('PART_SelectedContentHost', $ui.Tabs)
            Set-NavOpen $false
            Save-WindowPicture (Join-Path $env:QP_PAGES ('{0}-menu-closed.png' -f $t.ToLowerInvariant()))
            $x0 = $page.TranslatePoint([System.Windows.Point]::new(0, 0), $window.Content).X; $w0 = $script:NavPane.ActualWidth
            Set-NavOpen $true
            Save-WindowPicture (Join-Path $env:QP_PAGES ('{0}-menu-open.png' -f $t.ToLowerInvariant()))
            $x1 = $page.TranslatePoint([System.Windows.Point]::new(0, 0), $window.Content).X; $w1 = $script:NavPane.ActualWidth
            $names = @($script:TabWordBlocks | Where-Object { $_.Visibility -eq 'Visible' }).Count
            Set-NavOpen $false
            $menu += ('{0}: closed {1}, open {2}, page moved {3}' -f $t, $(if ($w0 -le 64) { 'icons only' } else { "$w0 wide" }),
                $(if ($w1 -gt $w0 -and $names -eq $ui.Tabs.Items.Count) { 'every name' } else { "$names names" }), ([math]::Abs($x1 - $x0) -ge 0.5))
            # Every page once more at its full length with every section open, so nothing below the fold or
            # inside a closed section goes unchecked. The window is made as tall as the page, then put back.
            $h0 = $window.Height
            for ($i = 0; $i -lt $ui.Tabs.Items.Count; $i++) {
                $ui.Tabs.SelectedIndex = $i
                Update-Buttons
                $sv = $ui.Tabs.SelectedItem.Content
                $opened = @(Get-PageExpanders $sv.Content | Where-Object { -not $_.IsExpanded })
                foreach ($ex in $opened) { $ex.IsExpanded = $true }
                $size = [System.Windows.Size]::new([double]$window.Width, [double]$h0 - 40)
                $window.Content.Measure($size); $window.Content.Arrange([System.Windows.Rect]::new($size)); $window.Content.UpdateLayout()
                $window.Height = [math]::Min($h0 + [math]::Max(0, $sv.ExtentHeight - $sv.ViewportHeight) + 8, 16000)
                $file = Join-Path $env:QP_PAGES ('{0}-full-{1:D2}-{2}.png' -f $t.ToLowerInvariant(), $i, [string]$ui.Tabs.SelectedItem.Tag)
                Save-WindowPicture $file
                if ((Get-Item -LiteralPath $file).Length -gt 1000) { $full++ }
                foreach ($ex in $opened) { $ex.IsExpanded = $false }
                $window.Height = $h0
            }
        }
        $script:AppearanceChoice = $choice0
        Set-Theme 'Light'
        'pages: {0} of {1} drawn, unnamed controls: {2} {3}' -f $drawn, (2 * $ui.Tabs.Items.Count), $unnamed.Count, ($unnamed -join ',')
        'full pages: {0} of {1} drawn' -f $full, (2 * $ui.Tabs.Items.Count)
        'menu: ' + ($menu -join '; ')
        return
    }
    # A PC with nothing on it at all: every part of the window has to cope with empty lists and with
    # a part that could not be read, rather than leaving a blank tab behind.
    if ($env:QP_EMPTYSTATE) {
        Update-FromState @{
            Privacy = @{}; Vendors = @(); Apps = @(); Startup = @(); Devices = @(); Addons = @(); Cleanup = @(); Restore = @()
            Problems = @('the brand extras')
        }
        Update-NetList $null
        Update-NetList ([pscustomobject]@{ Programs = @(); LocalOnly = @(); Internet = 0; At = (Get-Date) })
        Show-Findings
        Update-TickCount
        $unnamed = @(Get-UnnamedControls)
        '{0} tabs, empty state drawn OK, unnamed controls: {1} {2}, status: {3}' -f $ui.Tabs.Items.Count, $unnamed.Count, ($unnamed -join ','), $ui.Status.Text
        return
    }
    if ($env:QP_WORDS) {
        # Words per tab, with this PC's real state drawn in (read-only, as the snapshot does).
        Update-FromState (& $script:ReadState)
        'words: ' + ((Get-TabWords) -join ', ')
        return
    }
    if ($Snapshot) {
        $snapshotState = & $script:ReadState
        Update-FromState $snapshotState
        $ui.LogBox.Text = "[12:00:00] STEP    Quietpane $($info.Version) - Developed by KomodoWorks.com`r`n[12:00:01] OK      Ready."
        $ui.Status.Text = 'Ready when you are.'
        $ui.Tabs.SelectedIndex = $SnapshotTab
        # The ordinary window loads the detailed storage inventory only when this tab is opened. A
        # self-test does not start background work, so collect it synchronously for the release image.
        if ([string]$ui.Tabs.SelectedItem.Tag -eq 'cleanup') {
            $snapshotState.Cleanup = @(Get-QpStorageFindings -RefreshDocker)
            Update-FromState $snapshotState
            $ui.Tabs.SelectedIndex = $SnapshotTab
        }
        if ([string]$ui.Tabs.SelectedItem.Tag -eq 'health') {
            # Real readings for the picture. The slow ones are read first, so the tiles have the drive's
            # temperature to show, and then several live ones a second apart, so the trends have a shape
            # rather than being a single dot.
            $monitor = New-QpLiveMonitor
            $script:BatteryHealth = Get-QpBatteryHealth
            try { $d = New-Object IO.DriveInfo ($env:SystemDrive + '\'); $script:SpaceLast = @{ Free = [double]$d.AvailableFreeSpace; Total = [double]$d.TotalSize } } catch { }
            $script:FactsLast = Get-QpSystemFacts
            Update-DriveCard (Get-QpDriveHealth)
            Update-SteadyCard (Get-QpReliability)
            foreach ($i in 1..8) {
                Start-Sleep -Milliseconds 1000
                Update-LiveTiles (Get-QpLiveReading -Monitor $monitor)
            }
        }
        Update-Buttons
        Update-PlaceControls   # read-only: shows the sign-in switches as they really are
        if ($SnapshotWidth -gt 0) { $window.Width = $SnapshotWidth }
        if ($SnapshotHeight -gt 0) { $window.Height = $SnapshotHeight }
        Save-WindowPicture $Snapshot
    }
    $iconSizes = if ($window.Icon.Decoder) { @($window.Icon.Decoder.Frames).Count } else { 0 }
    $unnamed = @(Get-UnnamedControls)
    $cards = Test-FindingCards
    '{0} tabs, {1} privacy items, logo loaded: {2}, icon sizes: {3}, unnamed controls: {4} {5}, badge: {6}, finding quarantine buttons: {7} (unnamed {8}), window built OK' -f $ui.Tabs.Items.Count, $script:Options['privacy'].Count, [bool]$logo, $iconSizes, $unnamed.Count, ($unnamed -join ','), $(if (Test-Badge) { 'OK' } else { 'failed' }), $cards.Quarantine, $cards.Unnamed
    'sign-in costs: ' + (Test-SignInCosts)
    'add-ons: ' + (Test-AddonList)
    'easy wins: ' + (Test-SpaceWins)
    'live tiles: ' + (Test-LiveTiles)
    'health layout: ' + (Test-HealthLayout)
    'health facts: ' + (Test-HealthFacts)
    'switches: ' + (Test-Switches)
    'shields: ' + (Test-Shields)
    'relaunch view: ' + (Test-RelaunchView)
    'handoff: ' + (Test-Handoff)
    'at a glance: ' + (Test-Glance)
    'session: ' + (Test-SessionCard)
    'holding up: ' + (Test-SteadyCard)
    'theme: ' + (Test-Theme)
    'updates: ' + (Test-UpdateOffer)
    'choices: ' + (Test-ChoicesFile)
    return
}

# ------------------------------------------------------------------ first run notice
$acceptFile = Join-Path $info.UserDataRoot 'welcome-accepted.txt'
function Show-Welcome {
    if (Test-Path -LiteralPath $acceptFile) { return $true }
    # A window with administrator rights was opened from a normal one, where the welcome was already seen.
    if ($Elevated -and $script:Elevated) { return $true }
    $msg = "Hello, and welcome to Quietpane $($info.Version).`n`n" +
           "Nothing leaves this PC, and nothing changes until you press a button.`n" +
           "Settings you change can be undone, and cleaned-up files go to the Recycle Bin.`n" +
           "Anything that can't be undone tells you so before you confirm it.`n" +
           "It is free, open source, and comes with no warranty - use it on PCs that are yours to look after.`n`n" +
           "The full privacy policy and terms are in the Settings tab. Sound good?"
    if ([System.Windows.MessageBox]::Show($window, $msg, 'Quietpane', 'YesNo', 'Information') -ne 'Yes') { return $false }
    [void](Write-QpTextFile -Path $acceptFile -Text ("Welcome notice acknowledged {0} (version {1})" -f (Get-Date).ToString('s'), $info.Version))
    return $true
}

$script:FirstShown = $false
$script:LastReadAt = $null
function Start-FirstRead([switch]$Gated) {
    # In the background, the first read of the PC. Before it: shortcuts and the sign-in start always open
    # Quietpane's own copy, so keep that copy current and point back any shortcut that still opens a
    # folder that may have moved (it does nothing if you have neither). After it, the About tab's button
    # and tick boxes are filled in, once that is settled.
    # -Gated, on the very first start: the PC is read (only read) while the welcome is on screen, and the
    # job then waits at a gate. Only once the welcome is accepted are the shortcuts looked after and the
    # result shown; if it is declined, the job is dropped and nothing has changed.
    if ($Gated) { $script:Sync.Go = New-Object System.Threading.ManualResetEvent $false }
    Start-Work -StatusText 'Reading the current state of this PC...' -Params @{ Gated = [bool]$Gated } -Work {
        param([bool]$Gated)
        if (-not $Gated) { try { [void](Sync-QpInstall) } catch { Write-QpLog "Could not check the shortcuts: $($_.Exception.Message)" 'WARN' } }
        $state = Get-QpStateParallel
        if ($Gated) {
            [void]$Sync.Go.WaitOne()
            if ($Sync.Cancel) { return $null }
            try { [void](Sync-QpInstall) } catch { Write-QpLog "Could not check the shortcuts: $($_.Exception.Message)" 'WARN' }
        }
        $state
    } -OnDone {
        param($s)
        Update-FromState $s; Update-PlaceControls; $script:LastReadAt = Get-Date
        try { Update-UpdateOffer } catch { }
        # The sign-in check is done and nobody has opened the window: back to doing nothing at all.
        if (-not $script:FirstShown) { $timer.Stop() }
    }
}
function Start-FirstShow {
    if ($script:FirstShown) { return }
    $script:FirstShown = $true
    $ui.LogBox.AppendText(('Quietpane {0} - Developed by KomodoWorks.com. Started {1}. Administrator: {2}. This app makes no network connections.' -f $info.Version, (Get-QpStamp 'yyyy-MM-dd HH:mm'), (Test-IsAdmin)) + [Environment]::NewLine)
    # The very first start: read while the welcome is being read, so Home is ready when it is accepted.
    $early = (-not $script:Elevated) -and (-not (Test-Path -LiteralPath $acceptFile)) -and (-not $script:Job)
    if ($early) { if (-not $timer.IsEnabled) { $timer.Start() }; Start-FirstRead -Gated }
    if (-not (Show-Welcome)) {
        if ($early -and $script:Job) {
            # Declined: let go of the read without waiting for it (it has changed nothing), so closing is instant.
            $script:Sync.Cancel = $true; [void]$script:Sync.Go.Set()
            $j = $script:Job; $script:Job = $null
            try { [void]$j.PS.BeginStop($null, $null) } catch { }
        }
        $window.Close(); return
    }
    if ($early) { [void]$script:Sync.Go.Set() }
    if (-not $timer.IsEnabled) { $timer.Start() }
    # A check made at sign-in a few minutes ago is still fresh, and one may still be under way;
    # otherwise read the PC now.
    $fresh = $script:LastReadAt -and ((Get-Date) - $script:LastReadAt).TotalMinutes -lt 10
    if (-not $script:Job -and -not $fresh) { Start-FirstRead }
    Start-LiveSampler
}
function Start-SignInCheck {
    <#
        Started at sign-in with "tell me if Windows switches things back on": read the PC once, quietly,
        exactly as opening Quietpane would. If anything came back, Update-CameBack puts the badge on the
        taskbar icon; if nothing did, nothing shows at all. Never before the welcome has been accepted.
    #>
    if (-not (Test-Path $acceptFile)) { return }
    if (-not $timer.IsEnabled) { $timer.Start() }
    Start-FirstRead
}
$window.Add_ContentRendered({ Start-FirstShow })
if ($Minimized -and $Watch) { $window.Add_Loaded({ Start-SignInCheck }) }
# Opened minimised at sign-in, Windows never sends ContentRendered - so start the first time it is opened.
$window.Add_StateChanged({ if ($window.WindowState -ne 'Minimized') { Start-FirstShow }; Set-TimerQuick })
# Opened minimised at sign-in, even the clock waits until Quietpane is first opened.
if (-not $Minimized) { $timer.Start() }
if ($script:EarlyShown) {
    # Already on screen: what ShowDialog would have done from here - the first show, then wait until it closes.
    $window.Cursor = $null
    Update-TabIcons $window.ActualWidth
    Start-FirstShow
    $script:WindowFrame = New-Object System.Windows.Threading.DispatcherFrame
    $window.Add_Closed({ $script:WindowFrame.Continue = $false })
    if ($window.IsVisible) { [System.Windows.Threading.Dispatcher]::PushFrame($script:WindowFrame) }
} else {
    [void]$window.ShowDialog()
}
Stop-LiveSampler   # in case the window went away without Closing firing
if ($script:RemoveCopyOnClose) { try { [void](Start-QpCopyRemoval) } catch { } }
