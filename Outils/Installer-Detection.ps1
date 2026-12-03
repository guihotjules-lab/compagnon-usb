<#
    Compagnon USB - installe (ou retire) l'apparition automatique de Bip sur CE PC.
    Pas besoin des droits administrateur : tout est dans le profil de l'utilisateur.
      - copie Robot.ps1 et Detection.ps1 dans %LOCALAPPDATA%\CompagnonUSB
      - ajoute un raccourci "Compagnon USB" dans le dossier Démarrage
#>
param([switch]$Desinstaller)

$Dest      = Join-Path $env:LOCALAPPDATA 'CompagnonUSB'
$Raccourci = Join-Path ([Environment]::GetFolderPath('Startup')) 'Compagnon USB.lnk'

function Stop-Detection {
    Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
        Where-Object { $_.CommandLine -like '*CompagnonUSB\Detection.ps1*' } |
        ForEach-Object { Invoke-CimMethod -InputObject $_ -MethodName Terminate | Out-Null }
}

$dejaInstalle = Test-Path $Raccourci
if (-not $Desinstaller -and $dejaInstalle) {
    Write-Host 'L''apparition automatique de Bip est déjà installée sur ce PC.' -ForegroundColor Cyan
    $r = Read-Host '[M]ettre à jour, [D]ésinstaller, ou Entrée pour quitter'
    if ($r -match '^[dD]') { $Desinstaller = $true }
    elseif ($r -notmatch '^[mM]') { exit }
}

Stop-Detection

if ($Desinstaller) {
    Remove-Item $Raccourci -Force -ErrorAction SilentlyContinue
    Remove-Item $Dest -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host 'Bip n''apparaîtra plus au branchement. (Vous pouvez toujours lancer Bip.bat sur la clé.)' -ForegroundColor Green
    exit
}

New-Item -ItemType Directory -Force -Path $Dest | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'Robot.ps1'), (Join-Path $PSScriptRoot 'Detection.ps1') $Dest -Force

$sh  = New-Object -ComObject WScript.Shell
$lnk = $sh.CreateShortcut($Raccourci)
$lnk.TargetPath       = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$lnk.Arguments        = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Dest\Detection.ps1`""
$lnk.WindowStyle      = 7      # réduit
$lnk.Description      = 'Compagnon USB : affiche Bip quand la clé est branchée'
$lnk.WorkingDirectory = $Dest
$lnk.Save()

# Démarre la détection tout de suite (sans attendre la prochaine session)
Start-Process powershell.exe -WindowStyle Hidden -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Dest\Detection.ps1`""

Write-Host ''
Write-Host 'Installé ! Débranchez puis rebranchez la clé : Bip va apparaître.' -ForegroundColor Green
Write-Host "Fichiers : $Dest"
Write-Host 'Pour retirer : relancez "Installer-Bip-Automatique.bat" et choisissez D.'
