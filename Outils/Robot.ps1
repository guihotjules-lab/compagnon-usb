<#
    BIP - le robot du Compagnon USB
    Fenêtre animée avec laquelle on discute et qui lance les optimisations.
    -Cle          : racine de la clé USB (par défaut : dossier parent de ce script)
    -FermerApres  : ferme la fenêtre après N secondes (tests)
#>
param(
    [string]$Cle = (Split-Path -Parent $PSScriptRoot),
    [int]$FermerApres = 0
)
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$Optimiseur = Join-Path $Cle 'Outils\Optimiseur.ps1'
$Annuleur   = Join-Path $Cle 'Outils\Annuler.ps1'

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Bip - Compagnon USB" Width="860" Height="560" WindowStartupLocation="CenterScreen"
        Background="#151A24" ResizeMode="CanMinimize" Topmost="True" FontFamily="Segoe UI">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Background" Value="#262E40"/>
      <Setter Property="Foreground" Value="#E2E8F0"/>
      <Setter Property="BorderBrush" Value="#38425A"/>
      <Setter Property="Padding" Value="8,9"/>
      <Setter Property="Margin" Value="4"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="1" CornerRadius="10" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#0E7490"/></Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.35"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Grid Margin="18">
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="250"/>
      <ColumnDefinition Width="*"/>
    </Grid.ColumnDefinitions>

    <!-- ============ LE ROBOT ============ -->
    <StackPanel VerticalAlignment="Center">
    <Canvas x:Name="Robot" Width="220" Height="310" Cursor="Hand" Background="Transparent" ToolTip="Clique sur moi !">
      <Canvas.RenderTransform><TranslateTransform x:Name="Flotte"/></Canvas.RenderTransform>
      <Canvas.Triggers>
        <EventTrigger RoutedEvent="Canvas.Loaded">
          <BeginStoryboard>
            <Storyboard>
              <DoubleAnimation Storyboard.TargetName="Flotte" Storyboard.TargetProperty="Y" From="-7" To="7"
                               Duration="0:0:1.7" AutoReverse="True" RepeatBehavior="Forever">
                <DoubleAnimation.EasingFunction><SineEase EasingMode="EaseInOut"/></DoubleAnimation.EasingFunction>
              </DoubleAnimation>
              <DoubleAnimation Storyboard.TargetName="Lumiere" Storyboard.TargetProperty="Opacity" From="1" To="0.2"
                               Duration="0:0:0.9" AutoReverse="True" RepeatBehavior="Forever"/>
              <DoubleAnimation Storyboard.TargetName="Ombre" Storyboard.TargetProperty="Width" From="120" To="90"
                               Duration="0:0:1.7" AutoReverse="True" RepeatBehavior="Forever"/>
            </Storyboard>
          </BeginStoryboard>
        </EventTrigger>
      </Canvas.Triggers>

      <!-- antenne -->
      <Rectangle Canvas.Left="107" Canvas.Top="24" Width="6" Height="30" Fill="#94A3B8"/>
      <Ellipse x:Name="Lumiere" Canvas.Left="97" Canvas.Top="6" Width="26" Height="26" Fill="#22D3EE">
        <Ellipse.Effect><DropShadowEffect Color="#22D3EE" BlurRadius="18" ShadowDepth="0"/></Ellipse.Effect>
      </Ellipse>
      <!-- oreilles -->
      <Rectangle Canvas.Left="26" Canvas.Top="88" Width="16" Height="40" RadiusX="6" RadiusY="6" Fill="#94A3B8"/>
      <Rectangle Canvas.Left="178" Canvas.Top="88" Width="16" Height="40" RadiusX="6" RadiusY="6" Fill="#94A3B8"/>
      <!-- tête -->
      <Rectangle Canvas.Left="38" Canvas.Top="52" Width="144" Height="112" RadiusX="30" RadiusY="30" Fill="#E2E8F0" Stroke="#64748B" StrokeThickness="3"/>
      <Rectangle Canvas.Left="54" Canvas.Top="68" Width="112" Height="66" RadiusX="18" RadiusY="18" Fill="#0B1120"/>
      <!-- yeux -->
      <Ellipse Canvas.Left="74" Canvas.Top="84" Width="24" Height="24" Fill="#22D3EE" RenderTransformOrigin="0.5,0.5">
        <Ellipse.RenderTransform><ScaleTransform x:Name="ClignG"/></Ellipse.RenderTransform>
        <Ellipse.Effect><DropShadowEffect Color="#22D3EE" BlurRadius="12" ShadowDepth="0"/></Ellipse.Effect>
      </Ellipse>
      <Ellipse Canvas.Left="122" Canvas.Top="84" Width="24" Height="24" Fill="#22D3EE" RenderTransformOrigin="0.5,0.5">
        <Ellipse.RenderTransform><ScaleTransform x:Name="ClignD"/></Ellipse.RenderTransform>
        <Ellipse.Effect><DropShadowEffect Color="#22D3EE" BlurRadius="12" ShadowDepth="0"/></Ellipse.Effect>
      </Ellipse>
      <!-- joues -->
      <Ellipse Canvas.Left="60" Canvas.Top="138" Width="16" Height="9" Fill="#F9A8D4" Opacity="0.7"/>
      <Ellipse Canvas.Left="144" Canvas.Top="138" Width="16" Height="9" Fill="#F9A8D4" Opacity="0.7"/>
      <!-- bouche -->
      <Rectangle x:Name="Bouche" Canvas.Left="92" Canvas.Top="140" Width="36" Height="6" RadiusX="3" RadiusY="3" Fill="#475569"/>
      <!-- cou + corps -->
      <Rectangle Canvas.Left="96" Canvas.Top="163" Width="28" Height="14" Fill="#94A3B8"/>
      <Rectangle x:Name="BrasG" Canvas.Left="26" Canvas.Top="182" Width="22" Height="72" RadiusX="11" RadiusY="11" Fill="#94A3B8" RenderTransformOrigin="0.5,0.1">
        <Rectangle.RenderTransform><RotateTransform x:Name="RotBrasG" Angle="12"/></Rectangle.RenderTransform>
      </Rectangle>
      <Rectangle x:Name="BrasD" Canvas.Left="172" Canvas.Top="182" Width="22" Height="72" RadiusX="11" RadiusY="11" Fill="#94A3B8" RenderTransformOrigin="0.5,0.1">
        <Rectangle.RenderTransform><RotateTransform x:Name="RotBrasD" Angle="-12"/></Rectangle.RenderTransform>
      </Rectangle>
      <Rectangle Canvas.Left="48" Canvas.Top="174" Width="124" Height="100" RadiusX="24" RadiusY="24" Fill="#E2E8F0" Stroke="#64748B" StrokeThickness="3"/>
      <Ellipse x:Name="Coeur" Canvas.Left="95" Canvas.Top="204" Width="30" Height="30" Fill="#F472B6" RenderTransformOrigin="0.5,0.5">
        <Ellipse.RenderTransform><ScaleTransform x:Name="Battement"/></Ellipse.RenderTransform>
      </Ellipse>
      <Rectangle Canvas.Left="70" Canvas.Top="246" Width="80" Height="6" RadiusX="3" RadiusY="3" Fill="#CBD5E1"/>
      <!-- jambes -->
      <Rectangle Canvas.Left="70" Canvas.Top="272" Width="26" Height="26" RadiusX="7" RadiusY="7" Fill="#94A3B8"/>
      <Rectangle Canvas.Left="124" Canvas.Top="272" Width="26" Height="26" RadiusX="7" RadiusY="7" Fill="#94A3B8"/>
    </Canvas>
    <Ellipse x:Name="Ombre" Width="120" Height="12" Fill="#000000" Opacity="0.35" Margin="0,6,0,0"/>
    <TextBlock x:Name="Etat" Text="● en ligne" Foreground="#4ADE80" HorizontalAlignment="Center" Margin="0,10,0,0" FontSize="12"/>
    </StackPanel>

    <!-- ============ DISCUSSION ============ -->
    <Grid Grid.Column="1" Margin="14,0,0,0">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="Auto"/>
      </Grid.RowDefinitions>
      <StackPanel Orientation="Horizontal" Margin="4,0,0,10">
        <TextBlock Text="BIP" Foreground="#22D3EE" FontSize="24" FontWeight="Bold"/>
        <TextBlock Text="  ton compagnon d'optimisation Windows" Foreground="#94A3B8" FontSize="14" VerticalAlignment="Bottom" Margin="0,0,0,4"/>
      </StackPanel>
      <Border Grid.Row="1" Background="#F8FAFC" CornerRadius="16" Padding="18,14" Margin="4">
        <ScrollViewer x:Name="Defile" VerticalScrollBarVisibility="Auto">
          <TextBlock x:Name="Bulle" TextWrapping="Wrap" FontSize="15" Foreground="#0F172A" LineHeight="23"/>
        </ScrollViewer>
      </Border>
      <UniformGrid Grid.Row="2" Columns="3" Margin="0,10,0,0">
        <Button x:Name="BtnAnalyse"  Content="Analyser mon PC"/>
        <Button x:Name="BtnStandard" Content="Optimiser (recommandé)"/>
        <Button x:Name="BtnComplet"  Content="Optimisation complète"/>
        <Button x:Name="BtnPilotes"  Content="Mettre à jour les pilotes"/>
        <Button x:Name="BtnLeger"    Content="Nettoyage rapide"/>
        <Button x:Name="BtnSimu"     Content="Simulation (sans risque)"/>
        <Button x:Name="BtnAnnuler"  Content="Annuler une optimisation"/>
        <Button x:Name="BtnBlague"   Content="Raconte une blague"/>
        <Button x:Name="BtnQuitter"  Content="Au revoir"/>
      </UniformGrid>
      <DockPanel Grid.Row="3" Margin="4,10,4,0">
        <Button x:Name="BtnEnvoyer" DockPanel.Dock="Right" Content="Envoyer" Width="90" Margin="8,0,0,0" Background="#0E7490"/>
        <TextBox x:Name="Question" FontSize="14" Padding="10,8" Background="#1E2533" Foreground="#F1F5F9"
                 BorderBrush="#38425A" CaretBrush="#22D3EE" VerticalContentAlignment="Center"/>
      </DockPanel>
    </Grid>
  </Grid>
</Window>
'@

$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
foreach ($n in 'Robot','Bulle','Defile','Bouche','ClignG','ClignD','RotBrasD','RotBrasG','Battement','Lumiere','Etat','Question',
               'BtnAnalyse','BtnStandard','BtnComplet','BtnPilotes','BtnLeger','BtnSimu','BtnAnnuler','BtnBlague','BtnQuitter','BtnEnvoyer') {
    Set-Variable -Name $n -Value $win.FindName($n) -Scope Script
}
$BoutonsAction = @($BtnStandard, $BtnComplet, $BtnPilotes, $BtnLeger, $BtnSimu, $BtnAnnuler)

# ======================================================== animations
function New-Anim([double]$De, [double]$A, [int]$Ms, [bool]$Retour = $true, [double]$Repete = 1) {
    $an = New-Object Windows.Media.Animation.DoubleAnimation($De, $A, [TimeSpan]::FromMilliseconds($Ms))
    $an.AutoReverse = $Retour
    $an.RepeatBehavior = New-Object Windows.Media.Animation.RepeatBehavior($Repete)
    $an
}
function Invoke-Clignement {
    $an = New-Anim 1 0.1 90
    $ClignG.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $an)
    $ClignD.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $an)
}
function Invoke-Coucou {
    # lève le bras droit et fait coucou
    $an = New-Object Windows.Media.Animation.DoubleAnimationUsingKeyFrames
    $an.Duration = [TimeSpan]::FromMilliseconds(1600)
    foreach ($k in @(@(-12,0),@(-150,250),@(-120,450),@(-150,650),@(-120,850),@(-150,1050),@(-12,1600))) {
        [void]$an.KeyFrames.Add((New-Object Windows.Media.Animation.EasingDoubleKeyFrame($k[0], [Windows.Media.Animation.KeyTime]::FromTimeSpan([TimeSpan]::FromMilliseconds($k[1])))))
    }
    $RotBrasD.BeginAnimation([Windows.Media.RotateTransform]::AngleProperty, $an)
}
function Invoke-Joie {
    $an = New-Anim 1 1.35 180 $true 3
    $Battement.BeginAnimation([Windows.Media.ScaleTransform]::ScaleXProperty, $an)
    $Battement.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $an)
    $bras = New-Anim 12 160 300 $true 2
    $RotBrasG.BeginAnimation([Windows.Media.RotateTransform]::AngleProperty, $bras)
    $RotBrasD.BeginAnimation([Windows.Media.RotateTransform]::AngleProperty, (New-Anim -12 -160 300 $true 2))
}
function Get-Pinceau([string]$C) { New-Object Windows.Media.SolidColorBrush ([Windows.Media.ColorConverter]::ConvertFromString($C)) }
function Set-Humeur([string]$Couleur) {
    $Lumiere.Fill = New-Object Windows.Media.SolidColorBrush ([Windows.Media.ColorConverter]::ConvertFromString($Couleur))
}

$clign = New-Object Windows.Threading.DispatcherTimer
$clign.Interval = [TimeSpan]::FromSeconds(3.2)
$clign.Add_Tick({ Invoke-Clignement; $clign.Interval = [TimeSpan]::FromMilliseconds((Get-Random -Minimum 2000 -Maximum 5000)) })
$clign.Start()

# ======================================================== parole (effet machine à écrire)
$script:aEcrire = ''; $script:pos = 0
$plume = New-Object Windows.Threading.DispatcherTimer
$plume.Interval = [TimeSpan]::FromMilliseconds(14)
$plume.Add_Tick({
    if ($script:pos -ge $script:aEcrire.Length) { $plume.Stop(); $Bouche.Height = 6; return }
    $n = [Math]::Min(2, $script:aEcrire.Length - $script:pos)
    $Bulle.Text += $script:aEcrire.Substring($script:pos, $n)
    $script:pos += $n
    $Bouche.Height = if (([int][Math]::Floor($script:pos / 6)) % 2) { 14 } else { 5 }
    $Defile.ScrollToEnd()
})
function Say([string]$Texte, [string]$Avant = '') {
    $plume.Stop()
    $Bulle.Text = $Avant
    $script:aEcrire = $Texte
    $script:pos = 0
    $plume.Start()
}
function Invoke-PlusTard([int]$Ms, [scriptblock]$Action) {
    $t = New-Object Windows.Threading.DispatcherTimer
    $t.Interval = [TimeSpan]::FromMilliseconds($Ms)
    $t.Tag = $Action
    $t.Add_Tick({ param($s) $s.Stop(); & $s.Tag })
    $t.Start()
}

# ======================================================== cerveau
function Get-Analyse {
    $os  = Get-CimInstance Win32_OperatingSystem
    $dq  = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$($env:SystemDrive)'"
    $libre = [math]::Round($dq.FreeSpace / 1GB, 1)
    $pct   = [math]::Round(100 * $dq.FreeSpace / $dq.Size)
    $ramT  = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
    $ramU  = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1MB, 1)
    $jours = [math]::Floor(((Get-Date) - $os.LastBootUpTime).TotalDays)
    $demar = @(Get-CimInstance Win32_StartupCommand -ErrorAction SilentlyContinue).Count
    $temp  = [math]::Round(((Get-ChildItem $env:TEMP -Recurse -Force -File -ErrorAction SilentlyContinue |
                Measure-Object Length -Sum).Sum) / 1MB)

    $conseils = @()
    if ($pct -lt 15)  { $conseils += "Ton disque est presque plein : lance « Optimiser », je vais faire de la place." }
    if ($temp -gt 500) { $conseils += "Il y a $temp Mo de fichiers temporaires inutiles : je peux les supprimer." }
    if ($jours -ge 7) { $conseils += "Ton PC n'a pas redémarré depuis $jours jours : fais « Redémarrer » (pas « Arrêter »)." }
    if ($demar -gt 8) { $conseils += "$demar programmes se lancent au démarrage : c'est beaucoup, ça ralentit l'allumage." }
    if (($ramU / $ramT) -gt 0.85) { $conseils += 'Ta mémoire est presque pleine : ferme les applis que tu n''utilises pas.' }
    if (-not $conseils) { $conseils += 'Ton PC est en bonne forme ! Un petit « Optimiser » de temps en temps suffit.' }

    "Voici ce que j'ai trouvé :`n`n" +
    "  • Système : $($os.Caption)`n" +
    "  • Disque $($env:SystemDrive) : $libre Go libres ($pct %)`n" +
    "  • Mémoire : $ramU Go utilisés sur $ramT Go`n" +
    "  • Allumé depuis : $jours jour(s)`n" +
    "  • Programmes au démarrage : $demar`n" +
    "  • Fichiers temporaires : $temp Mo`n`n" +
    "Mes conseils :`n" + (($conseils | ForEach-Object { "  → $_" }) -join "`n")
}

$Blagues = @(
    "Pourquoi les robots ne paniquent jamais ? Parce qu'ils ont toujours une sauvegarde !",
    "J'ai essayé un régime : j'ai perdu 2 Go de fichiers temporaires en une soirée.",
    "Mon plat préféré ? Les cookies. Mais je les nettoie quand même après.",
    "Un PC lent, c'est comme un lundi matin : il lui faut juste un bon redémarrage.",
    "Je ne dors jamais… mais je fais des mises en veille très profondes.",
    "Toc toc. — Qui est là ? — Windows Update. — Windows Update qui ? — Redémarrage dans 10 minutes."
)

function Get-Reponse([string]$Q) {
    $q = $Q.ToLower().Normalize([Text.NormalizationForm]::FormD) -replace '\p{Mn}', ''
    switch -Regex ($q) {
        'bonjour|salut|coucou|hello|yo\b|bonsoir'      { Invoke-Coucou; return "Salut ! Je suis Bip. Dis-moi ce qui ne va pas avec ton PC, ou clique sur « Analyser mon PC »." }
        'merci'                                         { Invoke-Joie;   return 'Avec plaisir ! Je suis là pour ça. Bip bip !' }
        'blague|drole|rigol'                            { return ($Blagues | Get-Random) }
        'qui es|ton nom|t.appelle|tu es qui'            { return "Je suis Bip, le robot qui vit sur cette clé USB. Je nettoie, j'accélère et je mets à jour les pilotes de Windows 10 et 11, toujours avec une sauvegarde." }
        'lent|rame|lag|ralenti|lourd|freeze|bloque'     { return "Un PC lent, je connais ! Commence par « Analyser mon PC » pour que je trouve la cause, puis « Optimiser (recommandé) »." }
        'pilote|driver|\bson\b|wifi|wi-fi|bluetooth|imprim' { return "Pour un souci de matériel (son, Wi-Fi, Bluetooth, imprimante…), clique sur « Mettre à jour les pilotes ». Je sauvegarde d'abord tes pilotes actuels sur la clé, puis je télécharge les bons sur Windows Update." }
        'espace|disque|plein|stockage|place|go\b'       { $d = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$($env:SystemDrive)'"
                                                          return "Il te reste $([math]::Round($d.FreeSpace/1GB,1)) Go libres sur $($env:SystemDrive). « Nettoyage rapide » supprime les fichiers temporaires et les vieux caches." }
        'annul|restaur|revenir|retour|defaire'          { return "Pas de panique : avant chaque optimisation je crée un point de restauration et je sauvegarde le registre sur la clé. Clique sur « Annuler une optimisation » pour tout remettre comme avant." }
        'risque|danger|dangereux|securi|virus'          { return "Je ne désinstalle rien, je ne touche pas à l'antivirus ni à Windows Update, et tout est sauvegardé avant. Si tu veux voir sans rien changer, essaie « Simulation (sans risque) »." }
        'jeu|gaming|fps|game'                           { return "Pour les jeux : « Optimiser » active le mode Jeu, coupe l'enregistrement Game DVR et passe en Performances élevées sur un PC fixe. Pour la carte graphique, prends aussi le dernier pilote sur le site NVIDIA/AMD." }
        'difference|profil|complet|standard|leger'      { return "• Nettoyage rapide : fichiers inutiles + disque.`n• Optimiser : en plus, coupe les pubs et la télémétrie, accélère les menus.`n• Complète : en plus, met à jour les pilotes et répare Windows (long, 30 min environ)." }
        'analys|scan|diagnost|etat|sante'               { Start-Analyse; return $null }
        'optimis|nettoi|accel'                          { return "Clique sur « Optimiser (recommandé) » et je m'occupe de tout. Windows va te demander l'autorisation administrateur : c'est normal." }
        'ca va|comment vas|tu vas bien'                 { Invoke-Joie; return 'Mes circuits vont très bien, merci ! Et ton PC, il va comment ?' }
        'aide|help|quoi faire|que fais|tu sais'         { return "Je sais :`n  • analyser ton PC`n  • le nettoyer et l'accélérer`n  • mettre à jour les pilotes`n  • tout annuler si besoin`n  • raconter des blagues (nulles)`n`nPose-moi une question ou clique sur un bouton !" }
        'revoir|bye|ciao|quitter'                       { Invoke-Coucou; Invoke-PlusTard 1700 { $win.Close() }; return 'À la prochaine ! Bip bip !' }
        default { return "Hmm, je n'ai pas bien compris. Tu peux me parler de lenteur, d'espace disque, de pilotes, de jeux… ou taper « aide »." }
    }
}

function Start-Analyse {
    Set-Humeur '#FACC15'
    Say 'Je scanne ton PC… bip… bip…'
    Invoke-PlusTard 400 { $r = Get-Analyse; Set-Humeur '#22D3EE'; Say $r }
}

# ======================================================== lancement des optimisations
$script:Travail = $null
$suivi = New-Object Windows.Threading.DispatcherTimer
$suivi.Interval = [TimeSpan]::FromSeconds(1)
$suivi.Add_Tick({
    $fini = $true
    try { $fini = $script:Travail.HasExited } catch { }
    if (-not $fini) { return }
    $suivi.Stop(); $script:Travail = $null
    $BoutonsAction | ForEach-Object { $_.IsEnabled = $true }
    $Etat.Text = '● en ligne'; $Etat.Foreground = (Get-Pinceau '#4ADE80')
    Set-Humeur '#22D3EE'; Invoke-Joie
    if ($script:MessageFin) { Say $script:MessageFin } else { Say (Get-Bilan) }
})

function Get-Bilan {
    $dossier = Get-ChildItem (Join-Path $Cle 'Sauvegardes') -Directory -Filter "$($env:COMPUTERNAME)_*" -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending | Select-Object -First 1
    $j = if ($dossier) { Join-Path $dossier.FullName 'journal.txt' }
    if (-not $j -or -not (Test-Path $j)) { return "C'est terminé ! (Je n'ai pas trouvé le journal, mais tout s'est lancé.)" }
    $lignes = Get-Content $j -Encoding UTF8
    $ok  = @($lignes | Where-Object { $_ -match '^\s+OK ' }).Count
    $err = @($lignes | Where-Object { $_ -match '^\s+ERR ' }).Count
    $i = -1
    for ($k = 0; $k -lt $lignes.Count; $k++) { if ($lignes[$k] -match '== Bilan') { $i = $k } }
    $bilan = if ($i -ge 0) { ($lignes[($i + 1)..($lignes.Count - 1)] | ForEach-Object { '  ' + $_.Trim() }) -join "`n" } else { '' }
    "Mission accomplie !`n`n  ✔ $ok action(s) réussie(s)" + $(if ($err) { "`n  ✖ $err erreur(s) (détails dans le journal)" } else { '' }) + "`n`n$bilan"
}

function Start-Tache([string]$Script, [string]$Arguments, [string]$Annonce, [string]$Fin = $null) {
    $script:MessageFin = $Fin
    if (-not (Test-Path $Script)) { Say "Je ne trouve plus mes outils sur la clé ($Script). La clé est-elle toujours branchée ?"; return }
    try {
        $script:Travail = Start-Process powershell.exe -Verb RunAs -PassThru -ErrorAction Stop `
            -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$Script`" $Arguments"
    } catch {
        Set-Humeur '#F87171'
        Say "Tu as refusé l'autorisation administrateur, alors je ne fais rien. Reclique quand tu veux !"
        Invoke-PlusTard 3000 { Set-Humeur '#22D3EE' }
        return
    }
    $BoutonsAction | ForEach-Object { $_.IsEnabled = $false }
    $Etat.Text = '● au travail…'; $Etat.Foreground = (Get-Pinceau '#FACC15')
    Set-Humeur '#FACC15'
    Say $Annonce
    $suivi.Start()
}

$BtnAnalyse.Add_Click({ Start-Analyse })
$BtnStandard.Add_Click({ Start-Tache $Optimiseur '-Profil Standard -Pause' "C'est parti ! Je nettoie et j'accélère ton PC.`nUne fenêtre bleue montre ce que je fais : ne la ferme pas, je te préviens quand c'est fini." })
$BtnComplet.Add_Click({ Start-Tache $Optimiseur '-Profil Complet -Pause' "Optimisation complète lancée : nettoyage, réglages, pilotes et réparation de Windows.`nÇa peut prendre 30 minutes, tu peux aller boire un café ☕" })
$BtnPilotes.Add_Click({ Start-Tache $Optimiseur '-Profil Pilotes -Pause' "Je sauvegarde tes pilotes sur la clé, puis je cherche les nouveaux sur Windows Update. Il faut être connecté à Internet." })
$BtnLeger.Add_Click({ Start-Tache $Optimiseur '-Profil Leger -Pause' 'Nettoyage rapide en cours : fichiers temporaires, caches et disque.' })
$BtnSimu.Add_Click({ Start-Tache $Optimiseur '-Profil Complet -Simulation -Pause' "Mode simulation : je te montre tout ce que je ferais, sans rien modifier." })
$BtnAnnuler.Add_Click({ Start-Tache $Annuleur '-Pause' "Je t'ouvre l'outil d'annulation : choisis la sauvegarde à restaurer dans la fenêtre bleue." "Annulation terminée ! Redémarre le PC pour que tout revienne comme avant." })
$BtnBlague.Add_Click({ Invoke-Joie; Say ($Blagues | Get-Random) })
$BtnQuitter.Add_Click({ Invoke-Coucou; Say 'À la prochaine ! Bip bip !'; Invoke-PlusTard 1700 { $win.Close() } })

$Robot.Add_MouseLeftButtonDown({
    Invoke-Joie
    Say (@('Hé, ça chatouille !', 'Bip bip ! Je suis prêt à travailler.', 'Tu veux que j''analyse ton PC ?',
           'Mon antenne capte du Wi-Fi… et de bonnes ondes !', ($Blagues | Get-Random)) | Get-Random)
})

$envoyer = {
    $q = $Question.Text.Trim()
    if (-not $q) { return }
    $Question.Text = ''
    $r = Get-Reponse $q
    if ($r) { Say $r "Toi : $q`n`n" }
}
$BtnEnvoyer.Add_Click($envoyer)
$Question.Add_KeyDown({ param($s, $e) if ($e.Key -eq 'Return') { & $envoyer } })

# ======================================================== accueil
$win.Add_ContentRendered({
    $win.Topmost = $false; $win.Activate(); $Question.Focus() | Out-Null
    $h = (Get-Date).Hour
    $salut = if ($h -lt 6 -or $h -ge 18) { 'Bonsoir' } else { 'Bonjour' }
    Invoke-Coucou
    Say "$salut ! Je suis Bip, le robot de ta clé USB 🤖`n`nJe peux analyser ton PC, le nettoyer, l'accélérer et mettre à jour ses pilotes. Tout est sauvegardé avant, donc rien à craindre.`n`nPar quoi on commence ? Clique sur un bouton ou pose-moi une question."
    if ($FermerApres -gt 0) { Invoke-PlusTard ($FermerApres * 1000) { $win.Close() } }
})

[void]$win.ShowDialog()
