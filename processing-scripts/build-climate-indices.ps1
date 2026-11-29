[CmdletBinding()]
param(
    [switch]$Serve,
    [switch]$Clean
)

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Set-Location $RepoRoot

function Find-Quarto {
    $command = Get-Command quarto -ErrorAction SilentlyContinue
    if ($command) {
        return $command.Source
    }

    $candidates = @(
        $env:QUARTO_PATH,
        "C:\Program Files\Quarto\bin\quarto.exe",
        "C:\Users\$env:USERNAME\AppData\Local\Programs\Quarto\bin\quarto.exe",
        "C:\Program Files\RStudio\resources\app\bin\quarto\bin\quarto.exe"
    ) | Where-Object { $_ }

    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) {
            return (Resolve-Path $candidate).Path
        }
    }

    throw "Quarto CLI was not found. Install Quarto or set QUARTO_PATH."
}

$Quarto = Find-Quarto

$R43 = "C:\Program Files\R\R-4.3.3"
if (Test-Path $R43) {
    $env:R_HOME = $R43
    $env:QUARTO_R = Join-Path $R43 "bin\Rscript.exe"
    $env:PATH = (Join-Path $R43 "bin\x64") + ";" + $env:PATH
}

if ($Clean -and (Test-Path "docs")) {
    Remove-Item "docs" -Recurse -Force
}

& $Quarto render
if ($LASTEXITCODE -ne 0) {
    throw "Quarto rendering failed."
}

Write-Host "Quarto book created in: $(Join-Path $RepoRoot 'docs')"

if ($Serve) {
    & $Quarto preview --no-browser
}
