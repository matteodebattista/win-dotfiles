# Mappa condivisa tra install.ps1 (repo -> PC) ed export.ps1 (PC -> repo).
# Repo = percorso relativo alla repo, Live = percorso sul PC.
# Una voce puo' essere un file oppure una cartella (copiata ricorsivamente).

$Docs    = [Environment]::GetFolderPath('MyDocuments')
$Startup = [Environment]::GetFolderPath('Startup')
$Glzr    = Join-Path $env:USERPROFILE '.glzr'
$ZebarPack = 'eqekewn.simplicity@1.0.0'

$DotfilesMap = @(
    @{ Repo = 'glazewm\config.yaml';          Live = Join-Path $Glzr 'glazewm\config.yaml' }
    @{ Repo = 'zebar\settings.json';          Live = Join-Path $Glzr 'zebar\settings.json' }
    @{ Repo = 'zebar\.marketplace';           Live = Join-Path $Glzr 'zebar\.marketplace' }
    @{ Repo = "zebar\packs\$ZebarPack";       Live = Join-Path $env:APPDATA "zebar\downloads\$ZebarPack" }
    @{ Repo = 'windows-terminal\settings.json'; Live = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json' }
    @{ Repo = 'autohotkey\mouse_tastiera.ahk'; Live = Join-Path $Docs 'mouse_tastiera.ahk' }
    @{ Repo = 'autohotkey\script.ahk';        Live = Join-Path $Docs 'AutoHotkey\script.ahk' }
    @{ Repo = 'autohotkey\adjust-pointer.exe'; Live = Join-Path $Docs 'AutoHotkey\adjust-pointer.exe' }
    @{ Repo = 'startup\glazewm-zebar.bat';    Live = Join-Path $Startup 'glazewm-zebar.bat' }
)

# File da non versionare (backup manuali dentro al pack di Zebar e l'anteprima
# del marketplace, 14 MB, che non serve al widget).
$DotfilesExclude = '\.bak\d*$|^Preview\.png$'

# Espande la mappa in coppie di file { Repo; Live } partendo dal lato indicato.
function Get-DotfilePairs {
    param([string]$RepoRoot, [ValidateSet('Repo', 'Live')][string]$From)

    foreach ($entry in $DotfilesMap) {
        $repoPath = Join-Path $RepoRoot $entry.Repo
        $livePath = $entry.Live
        $source = if ($From -eq 'Repo') { $repoPath } else { $livePath }

        if (-not (Test-Path -LiteralPath $source)) {
            Write-Host "  [!] Non trovato, salto: $source" -ForegroundColor Yellow
            continue
        }

        if (Test-Path -LiteralPath $source -PathType Container) {
            $base = (Resolve-Path -LiteralPath $source).Path.TrimEnd('\')
            Get-ChildItem -LiteralPath $base -Recurse -File -Force |
                Where-Object { $_.Name -notmatch $DotfilesExclude } |
                ForEach-Object {
                    $rel = $_.FullName.Substring($base.Length + 1)
                    @{ Repo = Join-Path $repoPath $rel; Live = Join-Path $livePath $rel }
                }
        } else {
            @{ Repo = $repoPath; Live = $livePath }
        }
    }
}

# Copia $Source su $Dest solo se diverso. Se $BackupRoot e' indicato, il file
# sovrascritto viene prima salvato li'. Ritorna $true se ha copiato.
function Copy-IfDifferent {
    param([string]$Source, [string]$Dest, [string]$BackupRoot)

    if (Test-Path -LiteralPath $Dest) {
        $same = (Get-FileHash -LiteralPath $Source).Hash -eq (Get-FileHash -LiteralPath $Dest).Hash
        if ($same) { return $false }
        if ($BackupRoot) {
            $backup = Join-Path $BackupRoot ($Dest -replace '^([A-Za-z]):', '$1')
            New-Item -ItemType Directory -Force -Path (Split-Path $backup) | Out-Null
            Copy-Item -LiteralPath $Dest -Destination $backup -Force
        }
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $Dest) | Out-Null
    Copy-Item -LiteralPath $Source -Destination $Dest -Force
    return $true
}
