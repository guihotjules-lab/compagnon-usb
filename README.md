<p align="center">
  <img src="docs/bip-icone.png" width="110" alt="Bip">
</p>

<h1 align="center">Compagnon USB</h1>

<p align="center">
  <b>Une clé USB qui optimise Windows 10 et 11, pilotée par Bip, un petit robot avec qui on discute.</b><br>
  Rien à installer. 100 % PowerShell. Tout est sauvegardé et annulable.
</p>

<p align="center">
  <a href="../../releases/latest"><img src="https://img.shields.io/github/v/release/guihotjules-lab/compagnon-usb?label=t%C3%A9l%C3%A9charger&color=0e7490" alt="Télécharger"></a>
  <img src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?logo=windows" alt="Windows 10 | 11">
  <img src="https://img.shields.io/badge/PowerShell-5.1-5391FE?logo=powershell&logoColor=white" alt="PowerShell 5.1">
  <img src="https://img.shields.io/badge/d%C3%A9pendances-aucune-4ade80" alt="Aucune dépendance">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/guihotjules-lab/compagnon-usb" alt="Licence"></a>
</p>

<p align="center">
  <a href="#english">🇬🇧 English version below</a>
</p>

<p align="center">
  <img src="docs/bip-accueil.png" width="760" alt="Bip, le robot du Compagnon USB">
</p>

## Pourquoi ?

Quand on dépanne le PC d'un proche, on refait toujours les mêmes choses : vider les fichiers temporaires, couper les pubs de Windows, mettre à jour les pilotes… Le Compagnon USB fait tout ça depuis une clé, en quelques clics. Un robot sympa explique ce qu'il fait, et tout peut être annulé.

## En 30 secondes

1. **[Téléchargez la dernière version](../../releases/latest)** (`CompagnonUSB.zip`).
2. Décompressez-la à la racine d'une clé USB, idéalement nommée `COMPAGNON`.
3. Branchez la clé sur le PC à optimiser et double-cliquez sur **`Bip.bat`**.

## Ce que fait Bip

<img align="right" src="docs/bip-discussion.png" width="420" alt="Discussion avec Bip">

- 🔍 **Analyse le PC** : espace disque, mémoire, redémarrages, programmes au démarrage, fichiers inutiles, avec des conseils.
- 🧹 **Nettoie** : fichiers temporaires, cache Windows Update, miniatures, DNS, composants Windows (DISM).
- ⚡ **Accélère** : menus plus réactifs, aucun délai au démarrage, mode Jeu, Performances élevées (PC fixe).
- 🙈 **Coupe les pubs** : suggestions du menu Démarrer, pubs de l'écran de verrouillage, Bing dans la recherche, télémétrie au minimum.
- 🔧 **Met à jour les pilotes** depuis Windows Update, après les avoir sauvegardés sur la clé.
- 🩺 **Répare Windows** avec DISM /RestoreHealth et SFC /scannow.
- 💬 **Discute** : lenteur, pilotes, son, Wi-Fi, jeux, sécurité… et des blagues (nulles).

<br clear="right">

| Profil | Contenu |
|---|---|
| Nettoyage rapide | Nettoyage + TRIM (SSD) ou défragmentation (HDD) |
| **Optimiser** (recommandé) | Nettoyage rapide + confidentialité, pubs et performance |
| Optimisation complète | Optimiser + pilotes + réparation de Windows |
| Pilotes | Sauvegarde, puis mise à jour des pilotes uniquement |
| Simulation | Montre tout ce qui serait fait, sans rien modifier |

## Sécurité d'abord

- ✅ **Point de restauration** créé avant chaque optimisation.
- ✅ **Chaque clé de registre modifiée est sauvegardée** sur la clé USB, avec un journal complet.
- ✅ **Annulation en un clic** : registre, service de télémétrie, plan d'alimentation et pilotes d'origine.
- ✅ **Rien n'est désinstallé.** Windows Defender et Windows Update restent actifs.
- ✅ **Code lisible** : quelques scripts PowerShell commentés, aucun exécutable.

> Windows bloque le lancement automatique depuis une clé USB. Il faut donc double-cliquer sur `Bip.bat`. Pour que Bip apparaisse au branchement, `Installer-Bip-Automatique.bat` installe un petit détecteur facultatif, sans droits administrateur et désinstallable.

## Contenu

```
Bip.bat                         lance le robot
Lancer-Optimisation.bat         menu texte, sans robot
Annuler-Optimisation.bat        restauration
Installer-Bip-Automatique.bat   détecteur de branchement (facultatif)
autorun.inf, Bip.ico            icône de la clé
Outils/
  Robot.ps1                     le robot (WPF)
  Optimiseur.ps1                les optimisations
  Annuler.ps1                   l'annulation
  Detection.ps1                 le détecteur
  Installer-Detection.ps1       installe ou retire le détecteur
```

## Contribuer

Les idées, rapports de bug et contributions sont les bienvenus : ouvrez une [issue](../../issues) ou une pull request.
Nouvelles réponses pour Bip, nouveaux réglages sûrs, traductions… Et si le projet vous a été utile, une ⭐ fait toujours plaisir !

---

<a id="english"></a>

## 🇬🇧 English

**Compagnon USB** is a USB stick toolkit that optimizes Windows 10 and 11. It is driven by **Bip**, a small animated robot you can chat with. The interface is currently in French.

- **No install.** Copy it to a USB stick, plug it in and double-click `Bip.bat`.
- **Cleans** temp files and caches, trims SSDs and defrags HDDs.
- **Removes ads and suggestions**, keeps telemetry at its minimum and makes menus snappier.
- **Updates drivers** through Windows Update, after backing them up to the stick.
- **Repairs Windows** with DISM and SFC.
- **Safe by design.** It creates a restore point, backs up every registry key it changes and has a one-click undo. Nothing is uninstalled, and Defender and Windows Update stay on.
- **Plain PowerShell 5.1**, no dependencies and no binaries: easy to audit.

Contributions are welcome, including an English translation of Bip.

## Licence

[MIT](LICENSE) : libre d'utilisation, de modification et de partage.
