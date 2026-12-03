# Compagnon USB 🤖

Une clé USB qui optimise Windows 10 et 11. Elle est pilotée par **Bip**, un petit robot animé avec qui on peut discuter.

Rien à installer : on copie le dossier sur une clé, on la branche, on double-clique sur `Bip.bat`.

## Ce que fait Bip

- **Analyser le PC** : espace disque, mémoire, durée depuis le dernier redémarrage, programmes au démarrage, fichiers temporaires, avec des conseils.
- **Optimiser** en choisissant un profil :

| Profil | Contenu |
|---|---|
| Nettoyage rapide | Fichiers temporaires, cache Windows Update, miniatures, DNS, nettoyage DISM, TRIM (SSD) ou défragmentation (HDD) |
| Optimiser (recommandé) | Nettoyage rapide, plus : télémétrie au minimum, publicités et suggestions coupées, Bing retiré du menu Démarrer, menus plus réactifs, Game DVR coupé, mode Performances élevées (PC fixe) |
| Optimisation complète | Optimiser, plus : pilotes et réparation de Windows (DISM /RestoreHealth + SFC) |
| Pilotes | Sauvegarde des pilotes sur la clé, puis téléchargement et installation des pilotes manquants ou plus récents depuis Windows Update |
| Simulation | Montre tout ce qui serait fait, sans rien modifier |

- **Discuter** : lenteur, espace disque, pilotes, son ou Wi-Fi, jeux, sécurité… et quelques blagues.
- **Tout annuler** si besoin.

## Sécurité

- Un point de restauration est créé avant chaque optimisation.
- Chaque clé de registre modifiée est sauvegardée sur la clé, dans `Sauvegardes\NOMDUPC_date\`, avec un journal complet.
- `Annuler-Optimisation.bat` remet le registre, le service de télémétrie, le plan d'alimentation et, si on le souhaite, les pilotes d'origine.
- Rien n'est désinstallé. Windows Defender et Windows Update restent actifs.

## Utilisation

1. Copiez tout le dossier à la racine d'une clé USB, nommée de préférence `COMPAGNON`.
2. Branchez la clé et double-cliquez sur **`Bip.bat`**.
3. Windows demande l'autorisation administrateur au lancement d'une optimisation.

Sans le robot : `Lancer-Optimisation.bat` ouvre un menu texte. Le profil Standard démarre tout seul au bout de 15 s.

La clé s'affiche avec l'icône de Bip grâce à `autorun.inf`. Windows bloque le lancement automatique depuis une clé USB, donc il faut double-cliquer.

### Facultatif : apparition au branchement

`Installer-Bip-Automatique.bat` installe sur le PC un petit détecteur, sans droits administrateur. Il ouvre Bip dès qu'une clé nommée `COMPAGNON` est branchée. Relancez-le et choisissez **D** pour le retirer.

## Contenu

```
Bip.bat                         lance le robot
Lancer-Optimisation.bat         menu texte (sans robot)
Annuler-Optimisation.bat        restauration
Installer-Bip-Automatique.bat   détecteur facultatif
autorun.inf, Bip.ico            icône de la clé
Outils/
  Robot.ps1                     le robot (WPF)
  Optimiseur.ps1                les optimisations
  Annuler.ps1                   l'annulation
  Detection.ps1                 détecteur de branchement
  Installer-Detection.ps1       installe ou retire le détecteur
```

Écrit en PowerShell 5.1, sans aucune dépendance : fonctionne sur tout Windows 10 ou 11.
