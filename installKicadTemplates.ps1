param([string]$TemplatesDirectory)

$ErrorActionPreference = 'Stop'

if (-not $TemplatesDirectory) {
    $documents = [Environment]::GetFolderPath('MyDocuments', 'DoNotVerify')
    if (-not $documents) {
        throw 'Could not locate Documents. Specify -TemplatesDirectory explicitly.'
    }

    $kicadDocsBase = Join-Path $documents 'KiCad'
    $latest = if (Test-Path -LiteralPath $kicadDocsBase -PathType Container) {
        Get-ChildItem -LiteralPath $kicadDocsBase -Directory | ForEach-Object {
            $version = $null
            if ([Version]::TryParse($_.Name, [ref]$version) -and $version.Major -ge 10) {
                [pscustomobject]@{ Directory = $_.FullName; Version = $version }
            }
        } | Sort-Object Version -Descending | Select-Object -First 1
    }
    if (-not $latest) {
        throw "No KiCad 10 or newer user directory found under '$kicadDocsBase'. Open KiCad first or specify -TemplatesDirectory."
    }
    $TemplatesDirectory = Join-Path $latest.Directory 'template'
}

$blanksDirectory = Join-Path $PSScriptRoot 'Blanks'
$templates = @(Get-ChildItem -LiteralPath $blanksDirectory -Directory -Filter 'PewCB.*' | ForEach-Object {
    $source = Join-Path $_.FullName 'KiCad'
    if (Test-Path -LiteralPath (Join-Path $source 'meta/info.html') -PathType Leaf) {
        [pscustomobject]@{ Name = $_.Name; Source = $source }
    }
})
if (-not $templates.Count) {
    throw "No KiCad project templates found under '$blanksDirectory'."
}

foreach ($template in $templates) {
    $name = $template.Name
    foreach ($file in "$name.kicad_pcb", "$name.kicad_pro", "$name.kicad_dru", 'meta/icon.png', 'meta/image.svg') {
        if (-not (Test-Path -LiteralPath (Join-Path $template.Source $file) -PathType Leaf)) {
            throw "Template '$name' is missing '$file'."
        }
    }
}

[void][System.IO.Directory]::CreateDirectory($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($TemplatesDirectory))
foreach ($template in $templates) {
    $dest = Join-Path $TemplatesDirectory $template.Name
    $sourcePath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($template.Source)
    $destPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($dest)
    if ($sourcePath -eq $destPath -or $sourcePath.StartsWith($destPath + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Installation destination '$dest' overlaps the template source."
    }
    if (Test-Path -LiteralPath $dest) {
        Remove-Item -LiteralPath $dest -Recurse -Force
    }
    Copy-Item -LiteralPath $template.Source -Destination $dest -Recurse
    Write-Host "[$($template.Name)] Installed to $dest"
}
