<#
    Compagnon USB - Optimiseur Windows 10/11
    -----------------------------------------
    Lancé depuis la clé USB par "Lancer-Optimisation.bat".
    Toutes les modifications du registre sont sauvegardées sur la clé
    (dossier Sauvegardes\<PC>_<date>) et un point de restauration est créé.

    Paramètres :
      -Profil Leger    : nettoyage + maintenance disque uniquement
      -Profil Standard : Leger + confidentialité/pubs + réglages de performance (défaut)
      -Profil Complet  : Standard + pilotes + réparation système (SFC/DISM, long)
      -Profil Pilotes  : uniquement sauvegarde + mise à jour des pilotes
      -Simulation      : affiche ce qui serait fait sans rien modifier
#>
[CmdletBinding()]
param(
    [ValidateSet('Leger', 'Standard', 'Complet', 'Pilotes')]
    [string]$Profil = 'Standard',
    [switch]$Simulation,
    [switch]$Pause          # attend Entrée à la fin (lancement depuis le robot)
)

$ErrorActionPreference = 'Continue'
$Racine      = Split-Path -Parent $PSScriptRoot          # racine de la clé
$Horodatage  = Get-Date -Format 'yyyy-MM-dd_HH-mm'
$DossierSave = Join-Path $Racine "Sauvegardes\$($env:COMPUTERNAME)_$Horodatage"
$Journal     = Join-Path $DossierSave 'journal.txt'
New-Item -ItemType Directory -Force -Path $DossierSave | Out-Null

# ---------------------------------------------------------------- utilitaires
function Write-Etape([string]$Texte) {
    Write-Host ''
    Write-Host "==> $Texte" -ForegroundColor Cyan
    Add-Content -Path $Journal -Value "`r`n[$(Get-Date -Format T)] == $Texte" -Encoding UTF8
}
function Write-Info([string]$Texte, [string]$Couleur = 'Gray') {
    Write-Host "    $Texte" -ForegroundColor $Couleur
    Add-Content -Path $Journal -Value "    $Texte" -Encoding UTF8
}
function Invoke-Action([string]$Description, [scriptblock]$Action) {
    if ($Simulation) { Write-Info "[SIMULATION] $Description" 'Yellow'; return }
    try   { & $Action; Write-Info "OK  $Description" 'Green' }
    catch { Write-Info "ERR $Description : $($_.Exception.Message)" 'Red' }
}

$script:ClesSauvegardees = @{}
function Backup-Cle([string]$Chemin) {
    # Exporte la clé (format reg.exe) une seule fois avant la première modification
    if ($script:ClesSauvegardees.ContainsKey($Chemin)) { return }
    $script:ClesSauvegardees[$Chemin] = $true
    $regPath = $Chemin -replace '^HKLM:\\', 'HKEY_LOCAL_MACHINE\' -replace '^HKCU:\\', 'HKEY_CURRENT_USER\'
    $fichier = Join-Path $DossierSave ("reg_{0:D3}.reg" -f $script:ClesSauvegardees.Count)
    if (Test-Path $Chemin) {
        if (-not $Simulation) { reg.exe export $regPath $fichier /y | Out-Null }
    } else {
        # La clé n'existait pas : on note qu'il faudra la supprimer pour annuler
        if (-not $Simulation) { Add-Content (Join-Path $DossierSave 'cles_creees.txt') $Chemin -Encoding UTF8 }
    }
}
function Set-Reg([string]$Chemin, [string]$Nom, $Valeur, [string]$Type = 'DWord') {
    Invoke-Action "Registre $Chemin\$Nom = $Valeur" {
        Backup-Cle $Chemin
        if (-not (Test-Path $Chemin)) { New-Item -Path $Chemin -Force | Out-Null }
        New-ItemProperty -Path $Chemin -Name $Nom -Value $Valeur -PropertyType $Type -Force | Out-Null
    }
}
function Get-EspaceLibre {
    (Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$($env:SystemDrive)'").FreeSpace
}

function Update-Pilotes {
    # 1. Copie des pilotes actuels sur la clé (retour arrière, ou réinstallation de Windows)
    Write-Etape 'Sauvegarde des pilotes actuels sur la clé'
    $dest = Join-Path $DossierSave 'Pilotes_origine'
    Invoke-Action "Export des pilotes installés vers $dest" {
        New-Item -ItemType Directory -Force -Path $dest | Out-Null
        Export-WindowsDriver -Online -Destination $dest -ErrorAction Stop | Out-Null
        $taille = [math]::Round((Get-ChildItem $dest -Recurse -File | Measure-Object Length -Sum).Sum / 1MB)
        Write-Info "$((Get-ChildItem $dest -Directory).Count) pilotes sauvegardés ($taille Mo)"
    }

    # 2. Recherche via Windows Update (pilotes signés et validés par Microsoft pour ce PC)
    Write-Etape 'Recherche des pilotes manquants ou plus récents (Windows Update)'
    try {
        $session  = New-Object -ComObject Microsoft.Update.Session
        $session.ClientApplicationID = 'Compagnon USB'
        $searcher = $session.CreateUpdateSearcher()
        $resultat = $searcher.Search("IsInstalled=0 and Type='Driver' and IsHidden=0")
    } catch {
        Write-Info "Recherche impossible : $($_.Exception.Message)" 'Red'
        Write-Info 'Vérifiez la connexion Internet et que le service Windows Update n''est pas désactivé.' 'Yellow'
        return
    }

    if ($resultat.Updates.Count -eq 0) { Write-Info 'Tous les pilotes sont à jour.' 'Green'; return }

    $aInstaller = New-Object -ComObject Microsoft.Update.UpdateColl
    foreach ($u in $resultat.Updates) {
        if (-not $u.EulaAccepted) { Write-Info "- $($u.Title)  (licence à accepter : ignoré, à faire dans Windows Update)" 'Yellow'; continue }
        Write-Info "- $($u.Title)" 'White'
        [void]$aInstaller.Add($u)
    }
    if ($aInstaller.Count -eq 0) { return }

    if ($Simulation) { Write-Info "[SIMULATION] $($aInstaller.Count) pilote(s) seraient téléchargés et installés" 'Yellow'; return }

    Write-Etape "Téléchargement de $($aInstaller.Count) pilote(s)"
    $dl = $session.CreateUpdateDownloader()
    $dl.Updates = $aInstaller
    [void]$dl.Download()

    Write-Etape 'Installation des pilotes'
    $aInstaller2 = New-Object -ComObject Microsoft.Update.UpdateColl
    foreach ($u in $aInstaller) { if ($u.IsDownloaded) { [void]$aInstaller2.Add($u) } else { Write-Info "ERR téléchargement : $($u.Title)" 'Red' } }
    if ($aInstaller2.Count -eq 0) { return }
    $inst = $session.CreateUpdateInstaller()
    $inst.Updates = $aInstaller2
    $res = $inst.Install()
    for ($i = 0; $i -lt $aInstaller2.Count; $i++) {
        $code = $res.GetUpdateResult($i).ResultCode       # 2 = réussi, 3 = réussi avec erreurs
        if ($code -in 2, 3) { Write-Info "OK  $($aInstaller2.Item($i).Title)" 'Green' }
        else                { Write-Info "ERR $($aInstaller2.Item($i).Title) (code $code)" 'Red' }
    }
    if ($res.RebootRequired) { $script:RedemarrageRequis = $true }
}

# ---------------------------------------------------------------- démarrage
Clear-Host
Write-Host '=============================================' -ForegroundColor Magenta
Write-Host '   COMPAGNON USB - Optimiseur Windows 10/11' -ForegroundColor Magenta
Write-Host '=============================================' -ForegroundColor Magenta

$os = Get-CimInstance Win32_OperatingSystem
$build = [int]$os.BuildNumber
if ($build -lt 10240) { Write-Host 'Windows 10 ou 11 requis. Arrêt.' -ForegroundColor Red; exit 1 }
$estWin11 = $build -ge 22000
$estPortable = [bool](Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue)

Write-Info "Système : $($os.Caption) (build $build) - $(if ($estPortable) {'portable'} else {'fixe'})" 'White'
Write-Info "Profil  : $Profil$(if ($Simulation) {'  [MODE SIMULATION]'})" 'White'
Write-Info "Sauvegardes et journal : $DossierSave" 'White'
$espaceAvant = Get-EspaceLibre

# ---------------------------------------------------------------- 1. sécurité
Write-Etape 'Création d''un point de restauration'
Invoke-Action 'Point de restauration "Avant Compagnon USB"' {
    Enable-ComputerRestore -Drive "$($env:SystemDrive)\" -ErrorAction SilentlyContinue
    # Windows limite à 1 point / 24 h par défaut : on lève la limite le temps de l'opération
    $cle = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
    $ancien = (Get-ItemProperty $cle -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue).SystemRestorePointCreationFrequency
    New-ItemProperty $cle -Name SystemRestorePointCreationFrequency -Value 0 -PropertyType DWord -Force | Out-Null
    try { Checkpoint-Computer -Description 'Avant Compagnon USB' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop }
    finally {
        if ($null -eq $ancien) { Remove-ItemProperty $cle -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue }
        else { Set-ItemProperty $cle -Name SystemRestorePointCreationFrequency -Value $ancien }
    }
}

if ($Profil -ne 'Pilotes') {
# ---------------------------------------------------------------- 2. nettoyage
Write-Etape 'Nettoyage des fichiers temporaires'
$dossiersTemp = @(
    $env:TEMP,
    "$env:SystemRoot\Temp",
    "$env:LOCALAPPDATA\Microsoft\Windows\INetCache",
    "$env:LOCALAPPDATA\CrashDumps",
    "$env:ProgramData\Microsoft\Windows\WER\ReportArchive",
    "$env:ProgramData\Microsoft\Windows\WER\ReportQueue"
) | Where-Object { $_ -and (Test-Path $_) }
foreach ($d in $dossiersTemp) {
    Invoke-Action "Vider $d (fichiers de plus de 1 jour)" {
        Get-ChildItem $d -Recurse -Force -ErrorAction SilentlyContinue |
            Where-Object { -not $_.PSIsContainer -and $_.LastWriteTime -lt (Get-Date).AddDays(-1) } |
            Remove-Item -Force -ErrorAction SilentlyContinue
    }
}

Invoke-Action 'Vider le cache de Windows Update' {
    Stop-Service wuauserv, bits -Force -ErrorAction SilentlyContinue
    Remove-Item "$env:SystemRoot\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue
    Start-Service bits, wuauserv -ErrorAction SilentlyContinue
}
Invoke-Action 'Vider le cache des miniatures' {
    Get-ChildItem "$env:LOCALAPPDATA\Microsoft\Windows\Explorer" -Filter 'thumbcache_*.db' -Force -ErrorAction SilentlyContinue |
        Remove-Item -Force -ErrorAction SilentlyContinue
}
Invoke-Action 'Vider le cache DNS' { Clear-DnsClientCache }
Invoke-Action 'Nettoyage du magasin de composants (DISM, quelques minutes)' {
    Dism.exe /Online /Cleanup-Image /StartComponentCleanup /Quiet | Out-Null
}

# ---------------------------------------------------------------- 3. disques
Write-Etape 'Maintenance des disques'
Get-Volume | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Fixed' -and $_.FileSystem -eq 'NTFS' } | ForEach-Object {
    $lettre = $_.DriveLetter
    $part = Get-Partition -DriveLetter $lettre -ErrorAction SilentlyContinue
    $media = if ($part) { (Get-PhysicalDisk | Where-Object DeviceId -eq $part.DiskNumber).MediaType } else { 'Unspecified' }
    if ($media -eq 'HDD') {
        Invoke-Action "Défragmentation de $($lettre): (disque dur)" { Optimize-Volume -DriveLetter $lettre -Defrag }
    } else {
        Invoke-Action "TRIM de $($lettre): (SSD)" { Optimize-Volume -DriveLetter $lettre -ReTrim }
    }
}

}

if ($Profil -in 'Standard', 'Complet') {
    # ------------------------------------------------------------ 4. confidentialité / pubs
    Write-Etape 'Confidentialité et suppression des publicités'
    $cdm = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
    Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' 'AllowTelemetry' 1    # minimum autorisé (Home/Pro)
    Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled' 0
    Set-Reg $cdm 'SilentInstalledAppsEnabled' 0          # apps installées sans demander
    Set-Reg $cdm 'SystemPaneSuggestionsEnabled' 0        # suggestions menu Démarrer
    Set-Reg $cdm 'SubscribedContent-338388Enabled' 0
    Set-Reg $cdm 'SubscribedContent-338389Enabled' 0     # astuces et conseils
    Set-Reg $cdm 'SubscribedContent-353694Enabled' 0
    Set-Reg $cdm 'SubscribedContent-353696Enabled' 0
    Set-Reg $cdm 'SoftLandingEnabled' 0
    Set-Reg $cdm 'RotatingLockScreenOverlayEnabled' 0    # pubs écran de verrouillage
    Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowSyncProviderNotifications' 0
    Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement' 'ScoobeSystemSettingEnabled' 0
    Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' 'EnableActivityFeed' 0
    Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' 'PublishUserActivities' 0
    Set-Reg 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' 'DisableSearchBoxSuggestions' 1   # pas de Bing dans Démarrer

    Invoke-Action 'Service de télémétrie (DiagTrack) en démarrage manuel' {
        $svc = Get-Service DiagTrack -ErrorAction Stop
        Add-Content (Join-Path $DossierSave 'services.txt') "DiagTrack=$($svc.StartType)" -Encoding UTF8
        Stop-Service DiagTrack -Force -ErrorAction SilentlyContinue
        Set-Service DiagTrack -StartupType Manual
    }

    # ------------------------------------------------------------ 5. performance
    Write-Etape 'Réglages de performance'
    Set-Reg 'HKCU:\Control Panel\Desktop' 'MenuShowDelay' '100' 'String'           # menus plus réactifs
    Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize' 'StartupDelayInMSec' 0
    Set-Reg 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled' 1             # mode Jeu actif
    Set-Reg 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled' 0                     # enregistrement en arrière-plan
    Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR' 'AllowGameDVR' 0

    if ($estPortable) {
        Write-Info 'PC portable détecté : plan d''alimentation conservé (autonomie).'
    } else {
        Invoke-Action 'Plan d''alimentation "Performances élevées"' {
            if ("$(powercfg /getactivescheme)" -match '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}') {
                Add-Content (Join-Path $DossierSave 'alimentation.txt') $Matches[0] -Encoding UTF8
            }
            powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
            if ($LASTEXITCODE -ne 0) { throw 'Plan indisponible sur ce PC (laissé tel quel)' }
        }
    }

    Write-Etape 'Programmes lancés au démarrage (pour information)'
    Get-CimInstance Win32_StartupCommand -ErrorAction SilentlyContinue | ForEach-Object {
        Write-Info "- $($_.Name)  [$($_.Location)]"
    }
    Write-Info 'Désactivez ceux inutiles dans Gestionnaire des tâches > Démarrage.' 'Yellow'
}

if ($Profil -in 'Complet', 'Pilotes') {
    # ------------------------------------------------------------ 6. pilotes
    Update-Pilotes
}

if ($Profil -eq 'Complet') {
    # ------------------------------------------------------------ 7. réparation
    Write-Etape 'Réparation de l''image système (DISM + SFC, 10-30 min)'
    Invoke-Action 'DISM /RestoreHealth' { Dism.exe /Online /Cleanup-Image /RestoreHealth | Out-Null }
    Invoke-Action 'SFC /scannow'        { sfc.exe /scannow | Out-Null }
}

# ---------------------------------------------------------------- bilan
Write-Etape 'Bilan'
$gain = [math]::Round(((Get-EspaceLibre) - $espaceAvant) / 1MB)
Write-Info "Espace libéré sur $($env:SystemDrive) : $gain Mo" 'White'
Write-Info "Journal et sauvegardes : $DossierSave" 'White'
Write-Info 'Pour annuler : lancer "Annuler-Optimisation.bat" sur la clé.' 'White'
if ($script:RedemarrageRequis) {
    Write-Info 'Des pilotes ont été installés : REDÉMARRAGE NÉCESSAIRE.' 'Red'
} else {
    Write-Info 'Un redémarrage est conseillé pour appliquer tous les réglages.' 'Yellow'
}

if ($Pause) {
    Write-Host ""
    Read-Host "Terminé ! Appuyez sur Entrée pour revenir à Bip" | Out-Null
}
