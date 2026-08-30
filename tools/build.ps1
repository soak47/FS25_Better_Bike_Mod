[CmdletBinding()]
param(
    [switch]$Install,
    [string]$ModsDirectory = "G:\MyDocumentsRelocate\My Games\FarmingSimulator2025\mods"
)

$ErrorActionPreference = "Stop"

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$packageRoot = Join-Path $repositoryRoot "FS25_BetterBikeHandling"
$modDescPath = Join-Path $packageRoot "modDesc.xml"
$runtimePath = Join-Path $packageRoot "scripts\BetterBikeHandling.lua"
$installerPath = Join-Path $packageRoot "scripts\main.lua"

$modDescText = Get-Content -LiteralPath $modDescPath -Raw
$runtimeText = Get-Content -LiteralPath $runtimePath -Raw
$installerText = Get-Content -LiteralPath $installerPath -Raw

$versionMatch = [regex]::Match($modDescText, '<version>([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+)</version>')
if (-not $versionMatch.Success) {
    throw "modDesc.xml does not contain a four-part numeric version"
}

$packageVersion = $versionMatch.Groups[1].Value
$markers = @(
    @{ Name = "BetterBikeHandling.lua"; Text = $runtimeText; Pattern = "BetterBikeHandling.VERSION = `"$packageVersion`"" },
    @{ Name = "main.lua"; Text = $installerText; Pattern = "local MOD_VERSION = `"$packageVersion`"" }
)

foreach ($marker in $markers) {
    if (-not $marker.Text.Contains($marker.Pattern)) {
        throw "$($marker.Name) is not synchronized with package version $packageVersion"
    }
}

$packageFileName = "FS25_BetterBikeHandlingBeta.zip"
$outputPath = Join-Path $repositoryRoot $packageFileName
$temporaryPath = Join-Path $repositoryRoot "$packageFileName.build.zip"

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

if (Test-Path -LiteralPath $temporaryPath) {
    Remove-Item -LiteralPath $temporaryPath -Force
}

$stream = [System.IO.File]::Open(
    $temporaryPath,
    [System.IO.FileMode]::CreateNew,
    [System.IO.FileAccess]::ReadWrite,
    [System.IO.FileShare]::None
)

try {
    $archive = [System.IO.Compression.ZipArchive]::new(
        $stream,
        [System.IO.Compression.ZipArchiveMode]::Create,
        $false
    )

    try {
        Get-ChildItem -LiteralPath $packageRoot -File -Recurse |
            Sort-Object FullName |
            ForEach-Object {
                $relativePath = $_.FullName.Substring($packageRoot.Length + 1)
                $entryName = $relativePath.Replace("\", "/")

                [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $archive,
                    $_.FullName,
                    $entryName,
                    [System.IO.Compression.CompressionLevel]::Optimal
                ) | Out-Null
            }
    }
    finally {
        $archive.Dispose()
    }
}
finally {
    $stream.Dispose()
}

$validationArchive = [System.IO.Compression.ZipFile]::OpenRead($temporaryPath)
try {
    $entryNames = @($validationArchive.Entries | ForEach-Object FullName)
    $requiredEntries = @(
        "modDesc.xml",
        "icon.dds",
        "scripts/BetterBikeHandling.lua",
        "scripts/main.lua"
    )

    foreach ($requiredEntry in $requiredEntries) {
        if ($entryNames -notcontains $requiredEntry) {
            throw "Required ZIP entry '$requiredEntry' is missing"
        }
    }

    if ($entryNames | Where-Object { $_.Contains("\") }) {
        throw "ZIP contains Windows-style entry separators"
    }
}
finally {
    $validationArchive.Dispose()
}

Move-Item -LiteralPath $temporaryPath -Destination $outputPath -Force
Write-Output "Built Better Bike Handling $packageVersion at $outputPath"

if ($Install) {
    if (-not (Test-Path -LiteralPath $ModsDirectory -PathType Container)) {
        throw "Mods directory does not exist: $ModsDirectory"
    }
    $installedPath = Join-Path $ModsDirectory $packageFileName
    Copy-Item -LiteralPath $outputPath -Destination $installedPath -Force
    Write-Output "Installed test package at $installedPath"
}
