param([string]$TemplatesDirectory)

$ErrorActionPreference = 'Stop'

if (-not $TemplatesDirectory) {
    $publicDocuments = [Environment]::GetFolderPath('CommonDocuments', 'DoNotVerify')
    if (-not $publicDocuments) {
        throw 'Could not locate Public Documents. Specify -TemplatesDirectory explicitly.'
    }

    $altiumDirectory = Join-Path $publicDocuments 'Altium'
    $latest = if (Test-Path -LiteralPath $altiumDirectory -PathType Container) {
        Get-ChildItem -LiteralPath $altiumDirectory -Directory | ForEach-Object {
            if ($_.Name -match '^AD([0-9]+)$') {
                $version = [int]$Matches[1]
                $directory = Join-Path $_.FullName 'Templates'
                if (Test-Path -LiteralPath $directory -PathType Container) {
                    [pscustomobject]@{ Directory = $directory; Version = $version }
                }
            }
        } | Sort-Object Version -Descending | Select-Object -First 1
    }
    if (-not $latest) {
        throw "No Altium versioned Templates folder found under '$altiumDirectory'. Specify -TemplatesDirectory explicitly."
    }
    $TemplatesDirectory = $latest.Directory
}

$TemplatesDirectory = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($TemplatesDirectory)
$blanksDirectory = Join-Path $PSScriptRoot 'Blanks'
$templates = @(Get-ChildItem -LiteralPath $blanksDirectory -Directory -Filter 'PewCB.*' | ForEach-Object {
    $name = $_.Name
    $source = Join-Path $_.FullName 'Altium'
    if (Test-Path -LiteralPath $source -PathType Container) {
        $files = foreach ($extension in '.PcbDoc', '.PrjPcb') {
            $file = Join-Path $source "$name$extension"
            if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
                throw "Template '$name' is missing '$name$extension'."
            }
            if ($file -eq (Join-Path $TemplatesDirectory "$name$extension")) {
                throw "Installation destination '$TemplatesDirectory' is also the template source."
            }
            $file
        }
        [pscustomobject]@{ Name = $name; Files = $files }
    }
})
if (-not $templates.Count) {
    throw "No Altium project templates found under '$blanksDirectory'."
}

[void][System.IO.Directory]::CreateDirectory($TemplatesDirectory)
foreach ($template in $templates) {
    foreach ($file in $template.Files) {
        $destination = Join-Path $TemplatesDirectory ([IO.Path]::GetFileName($file))
        if (Test-Path -LiteralPath $destination -PathType Container) {
            throw "Cannot install '$file': '$destination' is a directory."
        }
        Copy-Item -LiteralPath $file -Destination $destination -Force
    }
    Write-Host "[$($template.Name)] Installed to $TemplatesDirectory"
}