<#
.SYNOPSIS
    Applica i dotfiles su questo PC (repo -> PC).
.DESCRIPTION
    1. Installa GlazeWM (che include Zebar), AutoHotkey, Windows Terminal, PowerShell 7
       e il font FiraCode Nerd Font Mono
    2. Copia le configurazioni al loro posto (i file sovrascritti vengono salvati in ~\.dotfiles-backup)
    3. Configura l'avvio automatico
    4. Opzionale: esegue il debloat di Windows 11 (chiede conferma, richiede UAC)
.PARAMETER Debloat
    Esegue il debloat senza chiedere.
.PARAMETER SkipDebloat
    Non esegue il debloat e non chiede.
.PARAMETER SkipPackages
    Non installa nulla con winget.
#>
param(
    [switch]$Debloat,
    [switch]$SkipDebloat,
    [switch]$SkipPackages
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'paths.ps1')

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  WIN-DOTFILES - INSTALLAZIONE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# --- 1. Programmi -----------------------------------------------------------
Write-Host "`n[1/4] Programmi (winget)" -ForegroundColor Cyan
$packages = @(
    'glzr-io.glazewm'        # GlazeWM + Zebar
    'AutoHotkey.AutoHotkey'  # richiesto dal pack Zebar e da mouse_tastiera.ahk
    'Microsoft.WindowsTerminal'
    'Microsoft.PowerShell'   # pwsh, profilo predefinito di Windows Terminal
)
if ($SkipPackages) {
    Write-Host "  Saltato (-SkipPackages)"
} elseif (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "  [!] winget non trovato: installa a mano $($packages -join ', ')" -ForegroundColor Yellow
} else {
    foreach ($id in $packages) {
        winget list --id $id -e --accept-source-agreements --disable-interactivity | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] $id gia' installato" -ForegroundColor Green
            continue
        }
        Write-Host "  Installo $id..."
        winget install --id $id -e --accept-source-agreements --accept-package-agreements --disable-interactivity
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] $id installato" -ForegroundColor Green
        } else {
            Write-Host "  [!] Installazione di $id fallita (codice $LASTEXITCODE)" -ForegroundColor Yellow
        }
    }
}

# Font di Windows Terminal: non e' su winget, si scarica dalle release di Nerd Fonts
# e si installa solo per l'utente corrente.
$fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
$fontPattern = 'FiraCodeNerdFontMono-*.ttf'
$fontInstalled = @($fontDir, "$env:WINDIR\Fonts") |
    Where-Object { Test-Path (Join-Path $_ $fontPattern) }
if ($fontInstalled) {
    Write-Host "  [OK] FiraCode Nerd Font Mono gia' installato" -ForegroundColor Green
} elseif (-not $SkipPackages) {
    Write-Host "  Scarico FiraCode Nerd Font Mono..."
    $tmp = Join-Path $env:TEMP ('firacode-' + [guid]::NewGuid())
    try {
        New-Item -ItemType Directory -Force -Path $tmp, $fontDir | Out-Null
        $ProgressPreference = 'SilentlyContinue'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest 'https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.zip' -OutFile "$tmp\FiraCode.zip" -UseBasicParsing
        Expand-Archive "$tmp\FiraCode.zip" "$tmp\x" -Force
        $regKey = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
        if (-not (Test-Path $regKey)) { New-Item -Path $regKey -Force | Out-Null }
        foreach ($font in Get-ChildItem "$tmp\x" -Filter $fontPattern) {
            $dest = Join-Path $fontDir $font.Name
            Copy-Item -LiteralPath $font.FullName -Destination $dest -Force
            Set-ItemProperty -Path $regKey -Name "$($font.BaseName) (TrueType)" -Value $dest -Type String
        }
        Write-Host "  [OK] FiraCode Nerd Font Mono installato" -ForegroundColor Green
    } catch {
        Write-Host "  [!] Font non installato: $($_.Exception.Message)" -ForegroundColor Yellow
    } finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# --- 2. Configurazioni ------------------------------------------------------
Write-Host "`n[2/4] Configurazioni" -ForegroundColor Cyan
$backupRoot = Join-Path $env:USERPROFILE ('.dotfiles-backup\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
$copied = 0
foreach ($pair in Get-DotfilePairs -RepoRoot $PSScriptRoot -From Repo) {
    if (Copy-IfDifferent -Source $pair.Repo -Dest $pair.Live -BackupRoot $backupRoot) {
        Write-Host "  [OK] $($pair.Live)" -ForegroundColor Green
        $copied++
    }
}
Write-Host "  $copied file copiati (gli altri erano gia' identici)"
if (Test-Path -LiteralPath $backupRoot) {
    Write-Host "  File sovrascritti salvati in: $backupRoot" -ForegroundColor Yellow
}

# --- 3. Avvio automatico ----------------------------------------------------
# glazewm-zebar.bat e' gia' stato copiato nella cartella Esecuzione automatica.
Write-Host "`n[3/4] Avvio automatico" -ForegroundColor Cyan
$exe = Join-Path $Docs 'AutoHotkey\adjust-pointer.exe'
$lnk = Join-Path $Startup 'adjust-pointer.exe.lnk'
if (Test-Path -LiteralPath $lnk) {
    Write-Host "  [OK] adjust-pointer gia' in avvio automatico" -ForegroundColor Green
} elseif (Test-Path -LiteralPath $exe) {
    $shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
    $shortcut.TargetPath = $exe
    $shortcut.WorkingDirectory = Split-Path $exe
    $shortcut.Save()
    Write-Host "  [OK] adjust-pointer aggiunto all'avvio automatico" -ForegroundColor Green
}

# --- 4. Debloat -------------------------------------------------------------
Write-Host "`n[4/4] Debloat Windows 11" -ForegroundColor Cyan
if (-not $Debloat -and -not $SkipDebloat) {
    Write-Host "  Disattiva servizi (inclusa la ricerca di Windows), telemetria, effetti visivi"
    Write-Host "  e rimuove le app preinstallate. Crea prima un punto di ripristino."
    $Debloat = (Read-Host "  Eseguire il debloat su questo PC? (S/N)") -match '^[sS]'
}
if ($Debloat) {
    $script = Join-Path $PSScriptRoot 'debloat\ottimizza-windows11.ps1'
    Start-Process powershell.exe -Verb RunAs -Wait -ArgumentList @(
        '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$script`""
    )
    Write-Host "  [OK] Debloat eseguito" -ForegroundColor Green
} else {
    Write-Host "  Saltato"
}

Write-Host "`nFatto. GlazeWM e Zebar partiranno al prossimo accesso" -ForegroundColor Green
Write-Host "(oppure lancia subito '$Startup\glazewm-zebar.bat').`n" -ForegroundColor Green
