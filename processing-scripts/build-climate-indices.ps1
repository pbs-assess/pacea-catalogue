[CmdletBinding()]
param(
    [switch]$Serve,
    [switch]$Clean
)

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Set-Location $RepoRoot

function Find-Rscript {
    $command = Get-Command Rscript.exe -ErrorAction SilentlyContinue
    if ($command) {
        return $command.Source
    }

    $rRoots = @("C:\Program Files\R", "C:\Program Files (x86)\R")
    foreach ($rRoot in $rRoots) {
        if (Test-Path $rRoot) {
            $candidate = Get-ChildItem $rRoot -Filter Rscript.exe -Recurse -File -ErrorAction SilentlyContinue |
                Sort-Object FullName -Descending |
                Select-Object -First 1
            if ($candidate) {
                return $candidate.FullName
            }
        }
    }

    throw "Rscript.exe was not found. Install R and add Rscript.exe to PATH."
}

$Rscript = Find-Rscript

if ($Clean -and (Test-Path "docs")) {
    Remove-Item "docs" -Recurse -Force
}

& $Rscript -e "required <- c('pacea', 'bookdown', 'dplyr', 'knitr'); missing <- required[!vapply(required, requireNamespace, logical(1), quietly=TRUE)]; if(length(missing)) stop(paste('Missing R package(s):', paste(missing, collapse=', ')))"
if ($LASTEXITCODE -ne 0) {
    throw "Required R packages are missing or could not be loaded."
}

& $Rscript -e "bookdown::render_book('.', quiet=FALSE)"
if ($LASTEXITCODE -ne 0) {
    throw "Bookdown rendering failed."
}

Write-Host "Bookdown created in: $(Join-Path $RepoRoot 'docs')"

if ($Serve) {
    & $Rscript -e "bookdown::serve_book('.')"
}
