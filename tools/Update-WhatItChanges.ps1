<#
    Writes docs\WHAT-IT-CHANGES.md from the catalogs in src\catalog, so the list of settings
    Quietpane can change is always the one the app actually reads.

      .\tools\Update-WhatItChanges.ps1          rewrite the file
      .\tools\Update-WhatItChanges.ps1 -Check   change nothing; exit 1 if the file is out of date
#>
[CmdletBinding()]
param([switch]$Check)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$catalog = Join-Path $root 'src\catalog'
$target = Join-Path $root 'docs\WHAT-IT-CHANGES.md'

function Clean([string]$s) { ($s -replace '[^\x20-\x7E]', '-') -replace '\|', '/' -replace '\s+', ' ' }

function Format-Action($a) {
    switch ($a.Type) {
        'Service' { "service $($a.Name) set to $($a.StartType)" }
        'Task' { "scheduled task $($a.Path)$($a.Name) disabled" }
        'Reg' { "registry $($a.Path)\$($a.Name) = $($a.Value)" }
        'RegDelete' { "registry value $($a.Path)\$($a.Name) removed" }
        'WindowsFeature' { "Windows feature $($a.Name) set to $($a.State)" }
        'Env' { "environment variable $($a.Name) = $($a.Value)" }
        'VSCodeTelemetry' { 'VS Code telemetry setting turned off' }
        'Hosts' { 'tracking addresses added to the hosts file' }
        'StartPins' { 'Start menu pins' }
        default { [string]$a.Type }
    }
}

function Format-Section([string]$Title, $Items) {
    $out = New-Object System.Collections.Generic.List[string]
    $out.Add("## $Title"); $out.Add('')
    foreach ($g in ($Items | Group-Object { if ($_.Group) { $_.Group } else { 'Other' } })) {
        $out.Add('### ' + (Clean $g.Name)); $out.Add('')
        $out.Add('| Setting | What it changes |'); $out.Add('|---|---|')
        foreach ($i in $g.Group) {
            $changes = (@($i.Actions) | ForEach-Object { '`' + (Clean (Format-Action $_)) + '`' }) -join '<br>'
            $out.Add("| **$(Clean $i.Title)** - $(Clean $i.Short) | $changes |")
        }
        $out.Add('')
    }
    $out
}

$privacy = (Import-PowerShellDataFile (Join-Path $catalog 'privacy.psd1')).Items
$customize = (Import-PowerShellDataFile (Join-Path $catalog 'customize.psd1')).Items
$brands = foreach ($v in (Import-PowerShellDataFile (Join-Path $catalog 'vendors.psd1')).Vendors) {
    foreach ($i in $v.Items) { $i | Add-Member -NotePropertyName Group -NotePropertyValue $v.Name -Force -PassThru }
}

$lines = @(
    '# What Quietpane changes', '',
    'Everything Quietpane can change on your PC from its Privacy, Personalize and Brands pages, in plain terms. Nothing is changed until you tick it and press **Apply**, and every change is saved first so you can put it back from the **Undo** page.', '',
    'This list is written from the same files the app reads (`src/catalog`), so you can check it against the source. Apps, Startup, Free up space, Safety scan and Network choose from what is actually on your PC, so they are not listed here.', ''
)
$lines += Format-Section 'Privacy' $privacy
$lines += Format-Section 'Personalize' $customize
$lines += Format-Section 'Brand software' $brands
$text = ($lines -join "`r`n") + "`r`n"

if ($Check) {
    $current = if (Test-Path -LiteralPath $target) { [IO.File]::ReadAllText($target) } else { '' }
    if ($current -ne $text) {
        Write-Host 'docs\WHAT-IT-CHANGES.md is out of date. Run .\tools\Update-WhatItChanges.ps1 and commit the result.'
        exit 1
    }
    Write-Host 'docs\WHAT-IT-CHANGES.md is up to date.'
    exit 0
}

[IO.File]::WriteAllText($target, $text, (New-Object Text.ASCIIEncoding))
Write-Host "Wrote $target"