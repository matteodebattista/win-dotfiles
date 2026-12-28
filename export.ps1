<#
.SYNOPSIS
    Aggiorna la repo con le configurazioni attualmente in uso su questo PC (PC -> repo).
.DESCRIPTION
    Da lanciare dopo aver modificato GlazeWM, Zebar o gli script AutoHotkey,
    poi fare commit delle differenze.
#>
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'paths.ps1')

Write-Host "`nExport configurazioni -> $PSScriptRoot" -ForegroundColor Cyan

# Le cartelle vengono ricreate da zero, cosi' i file cancellati sul PC spariscono anche dalla repo.
foreach ($entry in $DotfilesMap) {
    $repoPath = Join-Path $PSScriptRoot $entry.Repo
    if ((Test-Path -LiteralPath $entry.Live -PathType Container) -and (Test-Path -LiteralPath $repoPath)) {
        Remove-Item -LiteralPath $repoPath -Recurse -Force
    }
}

$copied = 0
foreach ($pair in Get-DotfilePairs -RepoRoot $PSScriptRoot -From Live) {
    if (Copy-IfDifferent -Source $pair.Live -Dest $pair.Repo) {
        Write-Host "  [OK] $($pair.Repo.Substring($PSScriptRoot.Length + 1))" -ForegroundColor Green
        $copied++
    }
}

Write-Host "`n$copied file aggiornati. Controlla con 'git status' e fai commit.`n" -ForegroundColor Cyan
