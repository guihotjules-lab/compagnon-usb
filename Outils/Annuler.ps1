<#
    Compagnon USB - Annulation
    Restaure le registre, le service DiagTrack et le plan d'alimentation
    à partir d'une sauvegarde faite sur la clé pour CE PC.
#>
param([switch]$Pause)
$Racine = Split-Path -Parent $PSScriptRoot
$saves = @(Get-ChildItem (Join-Path $Racine 'Sauvegardes') -Directory -Filter "$($env:COMPUTERNAME)_*" -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending)

if ($saves.Count -eq 0) {
    Write-Host "Aucune sauvegarde pour $($env:COMPUTERNAME) sur cette clé." -ForegroundColor Red
    Write-Host 'Vous pouvez aussi utiliser le point de restauration "Avant Compagnon USB" (rstrui.exe).'
    if ($Pause) { Read-Host 'Entrée pour fermer' | Out-Null }; exit 1
}

Write-Host "Sauvegardes disponibles pour $($env:COMPUTERNAME) :" -ForegroundColor Cyan
for ($i = 0; $i -lt $saves.Count; $i++) { Write-Host "  [$($i + 1)] $($saves[$i].Name)" }
$choix = Read-Host "Numéro à restaurer (Entrée = 1, la plus récente)"
if (-not $choix) { $choix = 1 }
$save = $saves[[int]$choix - 1]
if (-not $save) { Write-Host 'Choix invalide.' -ForegroundColor Red; if ($Pause) { Read-Host 'Entrée pour fermer' | Out-Null }; exit 1 }
$d = $save.FullName

# 1. Clés créées par l'optimiseur -> suppression
$creees = Join-Path $d 'cles_creees.txt'
if (Test-Path $creees) {
    Get-Content $creees | Sort-Object Length -Descending | ForEach-Object {
        Remove-Item -Path $_ -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "Supprimée : $_" -ForegroundColor Green
    }
}

# 2. Clés existantes -> réimport de l'état d'origine
Get-ChildItem $d -Filter 'reg_*.reg' | ForEach-Object {
    # On efface d'abord la clé pour retirer les valeurs ajoutées, puis on réimporte l'original
    $ligne = Get-Content $_.FullName | Where-Object { $_ -match '^\[(.+)\]$' } | Select-Object -First 1
    if ($ligne -match '^\[(.+)\]$') {
        $cle = $Matches[1] -replace '^HKEY_LOCAL_MACHINE\\', 'HKLM:\' -replace '^HKEY_CURRENT_USER\\', 'HKCU:\'
        foreach ($nom in 'AllowTelemetry','Enabled','SilentInstalledAppsEnabled','SystemPaneSuggestionsEnabled',
                         'SubscribedContent-338388Enabled','SubscribedContent-338389Enabled','SubscribedContent-353694Enabled',
                         'SubscribedContent-353696Enabled','SoftLandingEnabled','RotatingLockScreenOverlayEnabled',
                         'ShowSyncProviderNotifications','ScoobeSystemSettingEnabled','EnableActivityFeed',
                         'PublishUserActivities','DisableSearchBoxSuggestions','MenuShowDelay','StartupDelayInMSec',
                         'AutoGameModeEnabled','GameDVR_Enabled','AllowGameDVR') {
            Remove-ItemProperty -Path $cle -Name $nom -ErrorAction SilentlyContinue
        }
    }
    reg.exe import $_.FullName 2>$null
    Write-Host "Restaurée : $($_.Name)" -ForegroundColor Green
}

# 3. Service de télémétrie
$svc = Join-Path $d 'services.txt'
if (Test-Path $svc) {
    $type = ((Get-Content $svc | Select-Object -First 1) -split '=')[1]
    Set-Service DiagTrack -StartupType $type
    if ($type -eq 'Automatic') { Start-Service DiagTrack -ErrorAction SilentlyContinue }
    Write-Host "DiagTrack remis en $type" -ForegroundColor Green
}

# 4. Plan d'alimentation
$alim = Join-Path $d 'alimentation.txt'
if (Test-Path $alim) {
    powercfg /setactive (Get-Content $alim | Select-Object -First 1)
    Write-Host 'Plan d''alimentation d''origine réactivé' -ForegroundColor Green
}

# 5. Pilotes d'origine
$pilotes = Join-Path $d 'Pilotes_origine'
if (Test-Path $pilotes) {
    Write-Host ''
    Write-Host 'Des pilotes d''origine sont sauvegardés dans cette sauvegarde.' -ForegroundColor Cyan
    Write-Host 'Le plus sûr pour revenir aux anciens pilotes est le point de restauration "Avant Compagnon USB" (rstrui.exe).'
    if ((Read-Host 'Réinstaller quand même les pilotes sauvegardés ? (o/N)') -match '^[oO]') {
        pnputil.exe /add-driver "$pilotes\*.inf" /subdirs /install
        Write-Host 'Pilotes sauvegardés réinstallés (Windows garde le plus adapté si plusieurs versions).' -ForegroundColor Green
    }
}

Write-Host ''
Write-Host 'Annulation terminée. Redémarrez le PC.' -ForegroundColor Cyan
Write-Host '(Les fichiers temporaires supprimés ne sont pas récupérables, ils étaient inutiles.)'

if ($Pause) { Read-Host 'Entrée pour revenir à Bip' | Out-Null }
