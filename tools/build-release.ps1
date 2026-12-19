#Requires -Version 5.1
<#
    Builds the user-friendly download: dist\Quietpane.zip

    Layout inside the zip (only four things at the top, so nobody gets lost):
        Quietpane\
            Start Quietpane.cmd
            Start Quietpane (no cmd).lnk    (same app, started without the Command Prompt)
            Safety scan only.cmd
            HOW TO USE.txt
            App files - no need to open\    (the app, its policies and license - plain text, readable;
                                             it has its own working start files in case someone opens it)

    The ZIP contains the release-selected repository files unchanged - nothing is compiled or added.
    Its entry order and metadata are fixed so the same source produces the same bytes.
    The build verifies that source-file timestamps cannot change the ZIP hash.
    Prints the SHA256 checksum to publish with the release.
#>
param([string]$OutDir = (Join-Path (Split-Path $PSScriptRoot -Parent) 'dist'))

$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
# The long spelling: %TEMP% can be 8.3-short (C:\Users\RUNNER~1\...), and the file names below are cut from
# the full paths Windows lists, which are always long.
$work = Join-Path ([IO.Path]::GetFullPath($env:TEMP).TrimEnd('\')) ('Qp-build-' + (Get-Date -Format 'yyyyMMddHHmmss'))
$stage = Join-Path $work 'Quietpane'
$app = Join-Path $stage 'App files - no need to open'
New-Item -ItemType Directory -Force -Path $app | Out-Null

# Top level: only what a person needs to see
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'release\Start Quietpane.cmd') -Destination $stage
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'release\Safety scan only.cmd') -Destination $stage
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'release\HOW TO USE.txt') -Destination $stage

# A shortcut that starts the app from PowerShell directly. Smart App Control can block the Command Prompt
# (cmd.exe) that Start Quietpane.cmd opens; this one never opens it. "Start in" is left empty on purpose:
# Windows then uses the folder the shortcut sits in, so the relative path below finds the app wherever the
# folder was unzipped. If it is started from somewhere else, it says so instead of failing out of sight.
$startCmd = @'
$p = 'App files - no need to open\Quietpane.ps1';
$w = New-Object -ComObject WScript.Shell;
if (-not (Test-Path -LiteralPath $p)) {
  [void]$w.Popup('Quietpane could not find its files.' + [char]10 + [char]10 + 'Unzip it first (right-click, Extract All), then start it from inside the Quietpane folder.', 0, 'Quietpane', 16)
} else {
  try { & (Resolve-Path -LiteralPath $p).ProviderPath } catch { [void]$w.Popup('Quietpane could not start: ' + $_.Exception.Message, 0, 'Quietpane', 16) }
}
'@
$startCmd = ($startCmd -replace '\s*\r?\n\s*', ' ').Replace('"', '\"')
$lnkPath = Join-Path $stage 'Start Quietpane (no cmd).lnk'
$sc = (New-Object -ComObject WScript.Shell).CreateShortcut($lnkPath)
$sc.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$sc.Arguments = '-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -Command "' + $startCmd + '"'
$sc.Description = 'Start Quietpane without opening a Command Prompt'
$sc.Save()
# Zero the header's creation, access and write times and target size, so they cannot vary between builds.
$lnk = [IO.File]::ReadAllBytes($lnkPath)
[Array]::Clear($lnk, 28, 28)
[IO.File]::WriteAllBytes($lnkPath, $lnk)

# App files folder: the program, its own start files and its documents
foreach ($f in 'Start Quietpane.cmd', 'Safety scan only.cmd', 'Quietpane.ps1', 'README.md', 'TRUST.md', 'PRIVACY.md', 'TERMS.md', 'SECURITY.md', 'LICENSE', 'THIRD-PARTY-NOTICES.md') {
    Copy-Item -LiteralPath (Join-Path $repo $f) -Destination $app
}
foreach ($d in 'src', 'assets', 'docs') {
    Copy-Item -LiteralPath (Join-Path $repo $d) -Destination $app -Recurse
}
Get-ChildItem -Path $app -Recurse -Filter '*.png' | Where-Object { $_.Name -like 'screenshot*' } | ForEach-Object { Remove-Item -LiteralPath $_.FullName }
# The README's pictures are for the GitHub page, not the download.
$pictures = Join-Path $app 'docs\images'
if (Test-Path -LiteralPath $pictures) { Remove-Item -LiteralPath $pictures -Recurse -Force }

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$zip = Join-Path $OutDir 'Quietpane.zip'
$checksum = Join-Path $OutDir 'Quietpane.zip.sha256'
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

# ZIP metadata must not depend on checkout time, locale or source-file timestamps.
# Stored (uncompressed) entries avoid compressor-version differences between Windows machines.
$zipTime = [DateTimeOffset]'2000-01-01T00:00:00Z'

function New-QpDeterministicZip([string]$SourceRoot, [string]$Destination) {
    if (Test-Path $Destination) { Remove-Item -LiteralPath $Destination }

    [string[]]$entries = @(Get-ChildItem -Path $SourceRoot -Recurse -File | ForEach-Object {
        'Quietpane/' + $_.FullName.Substring($SourceRoot.Length + 1).Replace('\', '/')
    })
    [Array]::Sort($entries, [StringComparer]::Ordinal)

    $stream = [System.IO.File]::Open($Destination, [System.IO.FileMode]::CreateNew)
    $archive = New-Object System.IO.Compression.ZipArchive($stream, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($entryName in $entries) {
            $relative = $entryName.Substring('Quietpane/'.Length).Replace('/', '\')
            $source = Join-Path $SourceRoot $relative
            $entry = $archive.CreateEntry($entryName, [System.IO.Compression.CompressionLevel]::NoCompression)
            $entry.LastWriteTime = $zipTime
            $entry.ExternalAttributes = 0

            $input = [System.IO.File]::OpenRead($source)
            $output = $entry.Open()
            try {
                $input.CopyTo($output)
            } finally {
                $output.Dispose()
                $input.Dispose()
            }
        }
    } finally {
        $archive.Dispose()
        $stream.Dispose()
    }
}

New-QpDeterministicZip -SourceRoot $stage -Destination $zip
$hash = (Get-FileHash -Path $zip -Algorithm SHA256).Hash

# Prove that source timestamps cannot leak into the archive. The second build uses the
# same bytes after deliberately changing every staged file's timestamp.
$probeTime = [DateTime]'2031-01-01T00:00:00Z'
$i = 0
Get-ChildItem -Path $stage -Recurse -File | ForEach-Object {
    $_.LastWriteTimeUtc = $probeTime.AddMinutes($i)
    $i++
}
$verifyZip = Join-Path $work 'Quietpane.verify.zip'
New-QpDeterministicZip -SourceRoot $stage -Destination $verifyZip
$verifyHash = (Get-FileHash -Path $verifyZip -Algorithm SHA256).Hash
if ($verifyHash -ne $hash) {
    throw "Release build is not reproducible: first SHA256 $hash, verification SHA256 $verifyHash"
}
Remove-Item -LiteralPath $verifyZip -Force

[System.IO.File]::WriteAllText($checksum, "$hash  Quietpane.zip`r`n", [System.Text.Encoding]::ASCII)
$size = (Get-Item $zip).Length
Write-Host ("Built {0}  ({1:N0} KB)" -f $zip, ($size / 1KB))
Write-Host "SHA256: $hash"
Write-Host "Reproducibility check: passed"
[pscustomobject]@{ Zip = $zip; Checksum = $checksum; SizeBytes = $size; Sha256 = $hash; Staging = $stage }
