# NADIR · Secteur 07

**FPS solo en 3D pour Windows x64** · [Télécharger l’installateur](https://github.com/eldex0/NADIR/releases/latest/download/NADIR-Setup-1.1.0.exe) · [Version portable](https://github.com/eldex0/NADIR/releases/latest/download/NADIR.exe) · [Toutes les versions](https://github.com/eldex0/NADIR/releases)

Sur une plateforme orbitale, affronte cinq vagues de drones et détruis Némésis. Entre les vagues, choisis comment améliorer tes dégâts, ton armure ou ton esquive. Les parties se jouent hors ligne, avec trois niveaux de difficulté et un record local.

![Combat sur la plateforme orbitale](docs/combat.png)

## Pourquoi ce jeu existe

**Le seul objectif de NADIR est de démontrer la puissance du modèle.** Le jeu initial a été créé à partir d’un seul prompt. L’auteur du test désigne le modèle sous le nom de **GPT-6.3 Astra**. Les traductions, l’installateur et la publication GitHub ont fait l’objet d’une demande supplémentaire.

> [!WARNING]
> **Cette démo peut contenir des bugs.** Les traductions peuvent aussi comporter des erreurs. Des mises à jour sont envisagées, sans calendrier annoncé.

## Configuration pour laquelle le jeu a été optimisé

| Composant | Machine de référence |
| --- | --- |
| **Carte graphique** | **NVIDIA GeForce RTX 3050 Laptop GPU · 4 Go de VRAM** |
| **Processeur** | **Intel Core i5-12450H · 8 cœurs, 12 threads** |
| **Mémoire vive** | **16 Go de RAM** |
| **Écran** | **1 920 × 1 080 · 144 Hz** |

Le préréglage initial utilise le rendu Vulkan mobile de Godot en qualité **Ultra**, à la résolution native, avec anticrénelage MSAA 2× et un plafond de **144 FPS**. Le décor fixe est regroupé en maillages pour limiter les appels de rendu. Sur batterie, essaie le profil Équilibré à 60 FPS.

Ces composants décrivent la machine de test. La configuration minimale n’a pas été établie.

## Installer et jouer

1. Lance [NADIR-Setup-1.1.0.exe](https://github.com/eldex0/NADIR/releases/download/v1.1.0/NADIR-Setup-1.1.0.exe), sélectionne ta langue et choisis si tu veux un raccourci sur le bureau.
2. Clique sur **Installer**, puis sur **Lancer le jeu**. L’installation se fait dans `%LOCALAPPDATA%\Programs\NADIR` pour ton compte Windows.
3. Pour jouer sans installation, ouvre simplement [NADIR.exe](https://github.com/eldex0/NADIR/releases/download/v1.1.0/NADIR.exe).

Les exécutables ne sont pas signés numériquement. Les empreintes SHA-256 figurent dans la release. La désinstallation depuis les paramètres Windows conserve les préférences et le record dans `%APPDATA%\Godot\app_userdata\NADIR`.

<details>
<summary>Aperçu de l’installateur et des langues</summary>

![Installateur personnalisé](docs/installation.png)

![Sélection de la langue](docs/langues.png)

</details>

## Commandes

| Action | Touche |
| --- | --- |
| Se déplacer | ZQSD ou WASD selon le clavier |
| Tirer / viser | Clic gauche / clic droit |
| Sauter / double saut | Espace une ou deux fois |
| Esquiver | Maj |
| Changer d’arme / recharger | E ou molette / R |
| Choisir un module | 1, 2 ou 3 |
| Pause et aide | Échap |
| Compteur FPS / plein écran | F3 / F11 |
| Choisir une langue | L depuis le menu principal ou les paramètres |

## 21 langues

Français, anglais, allemand, espagnol, italien, portugais du Brésil, néerlandais, polonais, suédois, danois, finnois, tchèque, hongrois, roumain, turc, indonésien, russe, ukrainien, japonais, chinois simplifié et coréen. La langue choisie dans le jeu est mémorisée et a priorité sur la préférence initiale de l’installateur.

## Sources et compilation

Ouvre `game/project.godot` dans **Godot 4.4.1 Standard** et appuie sur F5. Les modèles, l’arène et le HUD sont générés en GDScript. Les sons sont fournis, et `node synth.cjs` permet de les régénérer depuis la racine du dépôt.

Avec les modèles d’export de Godot 4.4.1, le compilateur .NET Framework 4.x et NSIS 3.11 dans le PATH, exécute ces commandes PowerShell à la racine.

```powershell
New-Item -ItemType Directory -Force dist
godot --headless --path game --import
godot --headless --path game --export-release Windows
Copy-Item Licences.txt,Lisez-moi.txt -Destination dist
./installer/Build.ps1
```

Le modèle Windows de la release porte en plus l’icône du projet et le numéro de version 1.1.0. Pour vérifier le jeu, les commandes suivantes simulent une partie complète, parcourent les écrans traduits puis mesurent le rendu en combat.

```powershell
godot --headless --path game --fixed-fps 90 --quit-after 17000 -- --test
godot --path game --script ../tests/locale-test.gd -- --bench
godot --path game --windowed --resolution 1920x1080 -- --bench
```

Le dictionnaire partagé se trouve dans [game/locales.txt](game/locales.txt). Les polices NadirUI sont des sous-ensembles renommés des familles Noto Sans. Consulte les [mentions de Godot et des polices](Licences.txt) et la [licence de NSIS](installer/NSIS-LICENSE.txt).

