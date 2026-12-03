<#
    Compagnon USB - détection du branchement
    Tourne discrètement en arrière-plan (lancé à l'ouverture de session).
    Quand une clé nommée COMPAGNON contenant le compagnon est branchée,
    ouvre Bip (copie locale de Robot.ps1, rien n'est exécuté depuis la clé).
#>
$ici = Split-Path -Parent $MyInvocation.MyCommand.Path

# Une seule détection à la fois
$mutex = New-Object System.Threading.Mutex($false, 'Local\CompagnonUSB-Detection')
if (-not $mutex.WaitOne(0)) { exit }

$present = @{}
# Clé déjà branchée à l'ouverture de session : on ne surgit pas, on attend le prochain branchement
foreach ($d in [IO.DriveInfo]::GetDrives()) { if ($d.DriveType -eq 'Removable' -and $d.IsReady -and $d.VolumeLabel -eq 'COMPAGNON') { $present[$d.Name] = $true } }

while ($true) {
    Start-Sleep -Seconds 2
    $vus = @{}
    foreach ($d in [IO.DriveInfo]::GetDrives()) {
        try {
            if ($d.DriveType -ne 'Removable' -or -not $d.IsReady -or $d.VolumeLabel -ne 'COMPAGNON') { continue }
            if (-not (Test-Path (Join-Path $d.RootDirectory.FullName 'Outils\Optimiseur.ps1'))) { continue }
        } catch { continue }
        $vus[$d.Name] = $true
        if (-not $present[$d.Name]) {
            Start-Process powershell.exe -WindowStyle Hidden -ArgumentList @(
                '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden',
                '-File', "`"$ici\Robot.ps1`"", '-Cle', "`"$($d.RootDirectory.FullName.TrimEnd('\'))`"")
        }
    }
    $present = $vus
}
