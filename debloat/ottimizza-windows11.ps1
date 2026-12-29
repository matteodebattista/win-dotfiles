#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Script di ottimizzazione per Windows 11
.DESCRIPTION
    Disattiva servizi, funzionalità e impostazioni non essenziali per migliorare le prestazioni.
    IMPORTANTE: Eseguire come Amministratore. Creare un punto di ripristino prima dell'esecuzione.
.NOTES
    Autore: Matteo
    Versione: 1.0
    Testare su una macchina non di produzione prima dell'uso.
#>

# Colori per output
$Green = "Green"
$Yellow = "Yellow"
$Red = "Red"
$Cyan = "Cyan"

Write-Host "`n========================================" -ForegroundColor $Cyan
Write-Host "  OTTIMIZZAZIONE WINDOWS 11" -ForegroundColor $Cyan
Write-Host "========================================`n" -ForegroundColor $Cyan

# Verifica privilegi amministratore
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "ERRORE: Eseguire questo script come Amministratore!" -ForegroundColor $Red
    exit 1
}

# Crea punto di ripristino
Write-Host "[*] Creazione punto di ripristino..." -ForegroundColor $Yellow
try {
    Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
    Checkpoint-Computer -Description "Pre-Ottimizzazione Windows 11" -RestorePointType "MODIFY_SETTINGS" -ErrorAction SilentlyContinue
    Write-Host "[OK] Punto di ripristino creato" -ForegroundColor $Green
} catch {
    Write-Host "[!] Impossibile creare punto di ripristino, continuo comunque..." -ForegroundColor $Yellow
}

# ============================================
# SEZIONE 1: SERVIZI NON ESSENZIALI
# ============================================
Write-Host "`n[SEZIONE 1] Disattivazione servizi non essenziali..." -ForegroundColor $Cyan

$servizi = @(
    @{Nome="DiagTrack"; Descrizione="Telemetria e diagnostica"},
    @{Nome="dmwappushservice"; Descrizione="Push messaggi WAP"},
    @{Nome="SysMain"; Descrizione="Superfetch (utile solo su HDD)"},
    @{Nome="XblAuthManager"; Descrizione="Xbox Live Auth Manager"},
    @{Nome="XblGameSave"; Descrizione="Xbox Live Game Save"},
    @{Nome="XboxGipSvc"; Descrizione="Xbox Accessory Management"},
    @{Nome="XboxNetApiSvc"; Descrizione="Xbox Live Networking"},
    @{Nome="MapsBroker"; Descrizione="Mappe scaricate"},
    @{Nome="lfsvc"; Descrizione="Servizio di geolocalizzazione"},
    @{Nome="RetailDemo"; Descrizione="Servizio demo retail"},
    @{Nome="WalletService"; Descrizione="Wallet Service"},
    @{Nome="Fax"; Descrizione="Servizio Fax"},
    @{Nome="wisvc"; Descrizione="Windows Insider"},
    @{Nome="TabletInputService"; Descrizione="Input tablet (se non hai touch)"},
    @{Nome="PhoneSvc"; Descrizione="Servizio telefono"},
    @{Nome="HpTouchpointAnalyticsService"; Descrizione="Telemetria HP (HP Insights Analytics)"}
)
# NOTA: WSearch (Windows Search) NON va disattivato: serve alla ricerca di Outlook.

foreach ($servizio in $servizi) {
    try {
        $svc = Get-Service -Name $servizio.Nome -ErrorAction SilentlyContinue
        if ($svc) {
            Stop-Service -Name $servizio.Nome -Force -ErrorAction SilentlyContinue
            Set-Service -Name $servizio.Nome -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Host "  [OK] $($servizio.Nome) - $($servizio.Descrizione)" -ForegroundColor $Green
        }
    } catch {
        Write-Host "  [!] $($servizio.Nome) - Non trovato o errore" -ForegroundColor $Yellow
    }
}

# ============================================
# SEZIONE 2: TELEMETRIA E PRIVACY
# ============================================
Write-Host "`n[SEZIONE 2] Disattivazione telemetria e raccolta dati..." -ForegroundColor $Cyan

$regTelemetria = @(
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"; Name="AllowTelemetry"; Value=0},
    @{Path="HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection"; Name="AllowTelemetry"; Value=0},
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"; Name="DoNotShowFeedbackNotifications"; Value=1},
    @{Path="HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy"; Name="TailoredExperiencesWithDiagnosticDataEnabled"; Value=0},
    @{Path="HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo"; Name="Enabled"; Value=0},
    @{Path="HKCU:\SOFTWARE\Microsoft\InputPersonalization"; Name="RestrictImplicitInkCollection"; Value=1},
    @{Path="HKCU:\SOFTWARE\Microsoft\InputPersonalization"; Name="RestrictImplicitTextCollection"; Value=1},
    @{Path="HKCU:\SOFTWARE\Microsoft\InputPersonalization\TrainedDataStore"; Name="HarvestContacts"; Value=0},
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat"; Name="DisableInventory"; Value=1},
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat"; Name="AITEnable"; Value=0}
)

foreach ($reg in $regTelemetria) {
    try {
        if (!(Test-Path $reg.Path)) {
            New-Item -Path $reg.Path -Force | Out-Null
        }
        Set-ItemProperty -Path $reg.Path -Name $reg.Name -Value $reg.Value -Type DWord -Force
        Write-Host "  [OK] $($reg.Name)" -ForegroundColor $Green
    } catch {
        Write-Host "  [!] Errore: $($reg.Name)" -ForegroundColor $Yellow
    }
}

# ============================================
# SEZIONE 3: CORTANA E RICERCA WEB
# ============================================
Write-Host "`n[SEZIONE 3] Disattivazione Cortana e ricerca web..." -ForegroundColor $Cyan

$regCortana = @(
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search"; Name="AllowCortana"; Value=0},
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search"; Name="DisableWebSearch"; Value=1},
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search"; Name="ConnectedSearchUseWeb"; Value=0},
    @{Path="HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search"; Name="BingSearchEnabled"; Value=0},
    @{Path="HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search"; Name="CortanaConsent"; Value=0}
)

foreach ($reg in $regCortana) {
    try {
        if (!(Test-Path $reg.Path)) {
            New-Item -Path $reg.Path -Force | Out-Null
        }
        Set-ItemProperty -Path $reg.Path -Name $reg.Name -Value $reg.Value -Type DWord -Force
        Write-Host "  [OK] $($reg.Name)" -ForegroundColor $Green
    } catch {
        Write-Host "  [!] Errore: $($reg.Name)" -ForegroundColor $Yellow
    }
}

# ============================================
# SEZIONE 4: EFFETTI VISIVI (per prestazioni)
# ============================================
Write-Host "`n[SEZIONE 4] Ottimizzazione effetti visivi..." -ForegroundColor $Cyan

$regVisual = @(
    @{Path="HKCU:\Control Panel\Desktop"; Name="MenuShowDelay"; Value="0"},
    @{Path="HKCU:\Control Panel\Desktop\WindowMetrics"; Name="MinAnimate"; Value="0"},
    @{Path="HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="TaskbarAnimations"; Value=0},
    @{Path="HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"; Name="VisualFXSetting"; Value=2},
    @{Path="HKCU:\SOFTWARE\Microsoft\Windows\DWM"; Name="EnableAeroPeek"; Value=0}
)

foreach ($reg in $regVisual) {
    try {
        if (!(Test-Path $reg.Path)) {
            New-Item -Path $reg.Path -Force | Out-Null
        }
        if ($reg.Value -is [int]) {
            Set-ItemProperty -Path $reg.Path -Name $reg.Name -Value $reg.Value -Type DWord -Force
        } else {
            Set-ItemProperty -Path $reg.Path -Name $reg.Name -Value $reg.Value -Type String -Force
        }
        Write-Host "  [OK] $($reg.Name)" -ForegroundColor $Green
    } catch {
        Write-Host "  [!] Errore: $($reg.Name)" -ForegroundColor $Yellow
    }
}

# ============================================
# SEZIONE 5: APP PREINSTALLATE (Bloatware)
# ============================================
Write-Host "`n[SEZIONE 5] Rimozione app preinstallate non essenziali..." -ForegroundColor $Cyan

$appDaRimuovere = @(
    "Microsoft.BingNews",
    "Microsoft.BingWeather",
    "Microsoft.GetHelp",
    "Microsoft.Getstarted",
    "Microsoft.MicrosoftSolitaireCollection",
    "Microsoft.People",
    "Microsoft.PowerAutomateDesktop",
    "Microsoft.Todos",
    "Microsoft.WindowsAlarms",
    "Microsoft.WindowsFeedbackHub",
    "Microsoft.WindowsMaps",
    "Microsoft.WindowsSoundRecorder",
    "Microsoft.Xbox.TCUI",
    "Microsoft.XboxGameOverlay",
    "Microsoft.XboxGamingOverlay",
    "Microsoft.XboxIdentityProvider",
    "Microsoft.XboxSpeechToTextOverlay",
    "Microsoft.YourPhone",
    "Microsoft.ZuneMusic",
    "Microsoft.ZuneVideo",
    "Clipchamp.Clipchamp",
    "Microsoft.MicrosoftOfficeHub",
    "Microsoft.SkypeApp",
    "Microsoft.Office.OneNote",
    "MicrosoftCorporationII.QuickAssist",
    "Microsoft.549981C3F5F10",  # Cortana
    "Microsoft.BingSearch",
    "Microsoft.GamingApp",                  # app Xbox
    "Microsoft.Windows.DevHome",
    "microsoft.windowscommunicationsapps",  # Posta e Calendario (legacy)
    "MicrosoftWindows.CrossDevice",
    "MicrosoftWindows.Client.WebExperience", # Widgets
    "Microsoft.WidgetsPlatformRuntime",
    "Microsoft.StartExperiencesApp"
)

foreach ($app in $appDaRimuovere) {
    try {
        $package = Get-AppxPackage -Name $app -AllUsers -ErrorAction SilentlyContinue
        if ($package) {
            Get-AppxPackage -Name $app -AllUsers | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
            Write-Host "  [OK] Rimossa: $app" -ForegroundColor $Green
        }
    } catch {
        Write-Host "  [!] $app - Non trovata o errore" -ForegroundColor $Yellow
    }
}

# ============================================
# SEZIONE 6: TASK SCHEDULATI NON NECESSARI
# ============================================
Write-Host "`n[SEZIONE 6] Disattivazione task schedulati..." -ForegroundColor $Cyan

$taskDaDisattivare = @(
    "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser",
    "\Microsoft\Windows\Application Experience\ProgramDataUpdater",
    "\Microsoft\Windows\Autochk\Proxy",
    "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator",
    "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip",
    "\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector",
    "\Microsoft\Windows\Feedback\Siuf\DmClient",
    "\Microsoft\Windows\Maps\MapsUpdateTask",
    "\Microsoft\Windows\Windows Error Reporting\QueueReporting"
)

foreach ($task in $taskDaDisattivare) {
    try {
        Disable-ScheduledTask -TaskName $task -ErrorAction SilentlyContinue | Out-Null
        Write-Host "  [OK] Disattivato: $($task.Split('\')[-1])" -ForegroundColor $Green
    } catch {
        Write-Host "  [!] $($task.Split('\')[-1]) - Non trovato" -ForegroundColor $Yellow
    }
}

# ============================================
# SEZIONE 7: OTTIMIZZAZIONI VARIE
# ============================================
Write-Host "`n[SEZIONE 7] Ottimizzazioni aggiuntive..." -ForegroundColor $Cyan

# Disattiva Game Bar
try {
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0 -Type DWord -Force
    Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0 -Type DWord -Force
    Write-Host "  [OK] Game Bar/DVR disattivato" -ForegroundColor $Green
} catch {
    Write-Host "  [!] Errore Game Bar" -ForegroundColor $Yellow
}

# Disattiva suggerimenti e tips
try {
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338389Enabled" -Value 0 -Type DWord -Force
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-310093Enabled" -Value 0 -Type DWord -Force
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SoftLandingEnabled" -Value 0 -Type DWord -Force
    Write-Host "  [OK] Suggerimenti Windows disattivati" -ForegroundColor $Green
} catch {
    Write-Host "  [!] Errore suggerimenti" -ForegroundColor $Yellow
}

# Disattiva OneDrive all'avvio (non lo rimuove)
try {
    Remove-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "OneDrive" -ErrorAction SilentlyContinue
    Write-Host "  [OK] OneDrive rimosso dall'avvio automatico" -ForegroundColor $Green
} catch {
    Write-Host "  [!] OneDrive non in avvio automatico" -ForegroundColor $Yellow
}

# Imposta piano energetico su Prestazioni elevate
try {
    powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
    Write-Host "  [OK] Piano energetico: Prestazioni elevate" -ForegroundColor $Green
} catch {
    Write-Host "  [!] Piano energetico non modificato" -ForegroundColor $Yellow
}

# ============================================
# SEZIONE 8: ALTRI TASK E CRITERI WINDOWS
# ============================================
Write-Host "`n[SEZIONE 8] Altri task e criteri Windows..." -ForegroundColor $Cyan

$altriTask = @(
    @{Path="\Microsoft\Windows\Application Experience\"; Nome="Microsoft Compatibility Appraiser Exp"},
    @{Path="\Microsoft\Windows\Maps\"; Nome="MapsToastTask"},
    @{Path="\Microsoft\Windows\PerformanceTrace\"; Nome="ShowFeedbackToast"},
    @{Path="\Microsoft\Windows\Shell\"; Nome="FamilySafetyMonitor"},
    @{Path="\Microsoft\Windows\Shell\"; Nome="FamilySafetyRefreshTask"},
    @{Path="\Microsoft\Windows\Sustainability\"; Nome="SustainabilityTelemetry"},
    @{Path="\Microsoft\XblGameSave\"; Nome="XblGameSaveTask"},
    @{Path="\SoftLanding\*"; Nome="*"}   # suggerimenti/promozioni, un sottoalbero per utente
)

foreach ($task in $altriTask) {
    $trovati = Get-ScheduledTask -TaskPath $task.Path -TaskName $task.Nome -ErrorAction SilentlyContinue
    foreach ($trovato in $trovati) {
        try {
            $trovato | Disable-ScheduledTask -ErrorAction Stop | Out-Null
            Write-Host "  [OK] Disattivato: $($trovato.TaskName)" -ForegroundColor $Green
        } catch {
            Write-Host "  [!] $($trovato.TaskName) - $($_.Exception.Message)" -ForegroundColor $Yellow
        }
    }
}

$regCriteri = @(
    # Niente installazione automatica delle app "suggerite"
    @{Path="HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name="SilentInstalledAppsEnabled"; Value=0},
    # Copilot e Recall
    @{Path="HKCU:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot"; Name="TurnOffWindowsCopilot"; Value=1},
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI"; Name="DisableAIDataAnalysis"; Value=1},
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI"; Name="AllowRecallEnablement"; Value=0},
    # Edge: niente processi in background a browser chiuso
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Edge"; Name="StartupBoostEnabled"; Value=0},
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Edge"; Name="BackgroundModeEnabled"; Value=0},
    # Aggiornamenti: solo download diretto, niente P2P con altri PC
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization"; Name="DODownloadMode"; Value=0}
)

foreach ($reg in $regCriteri) {
    try {
        if (!(Test-Path $reg.Path)) {
            New-Item -Path $reg.Path -Force | Out-Null
        }
        Set-ItemProperty -Path $reg.Path -Name $reg.Name -Value $reg.Value -Type DWord -Force
        Write-Host "  [OK] $($reg.Name)" -ForegroundColor $Green
    } catch {
        Write-Host "  [!] Errore: $($reg.Name)" -ForegroundColor $Yellow
    }
}

# ============================================
# SEZIONE 9: RESIDUI DI PROGRAMMI DISINSTALLATI
# ============================================
# Ogni voce viene toccata solo se corrisponde davvero al residuo atteso
# (percorso dell'eseguibile, file mancante), quindi su un PC pulito non fa nulla.
Write-Host "`n[SEZIONE 9] Residui di programmi disinstallati..." -ForegroundColor $Cyan

# Servizi Wondershare (dr.fone, UniConverter, ...): il programma non c'e' piu'.
$serviziWondershare = "DFWSIDService", "WsAppService3", "ElevationService", "Wondershare InstallAssist", "WirelessBackupService"
foreach ($nome in $serviziWondershare) {
    $svc = Get-CimInstance Win32_Service -Filter "Name='$nome'" -ErrorAction SilentlyContinue
    if ($svc -and $svc.PathName -match 'Wondershare') {
        Stop-Service -Name $nome -Force -ErrorAction SilentlyContinue
        sc.exe delete "$nome" | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] Servizio rimosso: $nome" -ForegroundColor $Green
        } else {
            Write-Host "  [!] Servizio non rimosso: $nome (codice $LASTEXITCODE)" -ForegroundColor $Yellow
        }
    }
}

# Cartelle dei programmi rimossi. Le cartelle Wondershare con possibili dati
# (ProgramData\Wondershare\dr.fone ecc., AppData) NON vengono toccate.
$cartelleResidue = @(
    "${env:ProgramFiles(x86)}\Wondershare",
    "$env:ProgramData\Wondershare\wsServices",
    "$env:ProgramData\Wondershare\Service",
    "${env:ProgramFiles(x86)}\NortonInstaller"
)
foreach ($cartella in $cartelleResidue) {
    if (Test-Path -LiteralPath $cartella) {
        try {
            Remove-Item -LiteralPath $cartella -Recurse -Force -ErrorAction Stop
            Write-Host "  [OK] Cartella rimossa: $cartella" -ForegroundColor $Green
        } catch {
            Write-Host "  [!] Cartella non rimossa: $cartella - $($_.Exception.Message)" -ForegroundColor $Yellow
        }
    }
}

# Servizi rimasti senza utilita': solo disattivati, cosi' si possono riattivare.
#  - gupdate/gupdatem: vecchio Google Update, sostituito da GoogleUpdater (e fallisce all'avvio)
#  - XTU3SERVICE: Intel Extreme Tuning Utility, inutile su CPU non overcloccabili
$serviziResidui = @(
    @{Nome="gupdate"; Percorso='Google\\Update\\GoogleUpdate\.exe'; Descrizione="Google Update (vecchio)"},
    @{Nome="gupdatem"; Percorso='Google\\Update\\GoogleUpdate\.exe'; Descrizione="Google Update (vecchio)"},
    @{Nome="XTU3SERVICE"; Percorso='XtuService\.exe'; Descrizione="Intel Extreme Tuning Utility"}
)
foreach ($servizio in $serviziResidui) {
    $svc = Get-CimInstance Win32_Service -Filter "Name='$($servizio.Nome)'" -ErrorAction SilentlyContinue
    if ($svc -and $svc.PathName -match $servizio.Percorso) {
        Stop-Service -Name $servizio.Nome -Force -ErrorAction SilentlyContinue
        Set-Service -Name $servizio.Nome -StartupType Disabled -ErrorAction SilentlyContinue
        Write-Host "  [OK] $($servizio.Nome) - $($servizio.Descrizione)" -ForegroundColor $Green
    }
}

# Task pianificati che puntano a un eseguibile che non esiste piu' (es. MSI Afterburner).
foreach ($nomeTask in @("MSIAfterburner")) {
    $residuo = Get-ScheduledTask -TaskPath "\" -TaskName $nomeTask -ErrorAction SilentlyContinue
    if ($residuo) {
        $exe = [Environment]::ExpandEnvironmentVariables(($residuo.Actions | Select-Object -First 1).Execute).Trim('"')
        if ($exe -and -not (Test-Path -LiteralPath $exe)) {
            Unregister-ScheduledTask -TaskPath "\" -TaskName $nomeTask -Confirm:$false
            Write-Host "  [OK] Task rimosso: $nomeTask" -ForegroundColor $Green
        }
    }
}

# ============================================
# FINE
# ============================================
Write-Host "`n========================================" -ForegroundColor $Cyan
Write-Host "  OTTIMIZZAZIONE COMPLETATA!" -ForegroundColor $Green
Write-Host "========================================" -ForegroundColor $Cyan
Write-Host "`nRiavvia il computer per applicare tutte le modifiche." -ForegroundColor $Yellow
Write-Host "Se riscontri problemi, usa il punto di ripristino creato.`n" -ForegroundColor $Yellow

$riavvia = Read-Host "Vuoi riavviare ora? (S/N)"
if ($riavvia -eq "S" -or $riavvia -eq "s") {
    Restart-Computer -Force
}
