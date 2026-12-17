# Lethalmon: source code / code source

*(Version française plus bas)*

## English

This repository holds the **Lethalmon** project, an unofficial, non-commercial Pokémon fangame made with Pokémon SDK (PSDK) and Pokémon Studio: scripts, maps, events, Studio data, texts and graphics.

**Not included:** the online features and Mystery Gift. They rely on the official game's server, so they do not work in this version.

### 1. The `audio` folder (required)

Music and sound effects are **not** in the repository, because of their size (about 410 MB).

1. Download the `audio` folder here: **https://drive.google.com/file/d/17FJ2Nx7hhvaa9ltmnlIMNj9H2iMHJ0x_/view?usp=sharing**
2. Put it at the root of the project, next to `project.studio`:

```
lethalmon-public/
├── audio/
│   ├── bgm/
│   ├── bgs/
│   ├── me/
│   ├── particles/
│   └── se/
├── Data/
├── graphics/
├── project.studio
└── ...
```

The `audio/` folder is in `.gitignore`, so it can never be pushed by mistake.

### 2. Dependencies

| Tool | Version | Purpose |
|---|---|---|
| **Pokémon Studio** | 2.12.0 | Opens the project (`project.studio`), edits the database (Pokémon, moves, items, trainers, encounter groups…) and runs the game. |
| **Pokémon SDK (PSDK)** | 26.62 (commit `70327fcd` on the `development` branch) | Game engine. Pokémon Studio 2.12.0 already comes with this version, so there is nothing to install. |
| **RPG Maker XP** | 1.05 (an official license is required) | Map and event editing (`Lethalmon.rxproj`). |
| **Tiled** *(optional)* | | Editing the source maps in `Data/Tiled`, converted by Pokémon Studio. |

### 3. Setup

```
git clone <this repository's url>
```

Then:

1. Add the `audio` folder (see above).
2. Open `project.studio` with Pokémon Studio 2.12.0.
3. Run the game from Studio. On the first run, PSDK rebuilds the compiled files (`.dat` texts, `psdk.dat`…) by itself.

Keep PSDK on the version above: another version may break the project's scripts, which change how the engine behaves.

If your Pokémon Studio comes with another PSDK version, or if you want to read the engine's source, put the right version in a `pokemonsdk` folder at the root of the project. The game uses that folder first when it exists:

```
git clone https://gitlab.com/pokemonsdk/pokemonsdk.git pokemonsdk
git -C pokemonsdk checkout 70327fcd
```

### 4. Scripts layout

The game's own scripts are in `scripts/`, grouped by topic and loaded in alphabetical order. PSDK itself is never edited: every engine change is made by a script in `scripts/` (mostly `scripts/0 Temporaire`, which gathers the engine fixes).

### 5. License and credits

- **Code written for Lethalmon** is under the [MIT license](LICENSE): you can use, change and share it, as long as you keep the license notice.
- **Everything else is not covered by the MIT license**: graphics, music, sounds, fonts, Pokémon texts and data, shaders, and the plugins and scripts made by other people. They belong to their authors and keep their own terms. Check those terms before reusing them elsewhere.
- **Always keep the credits.** If you release a mod or a game based on this project, keep all of Lethalmon's original credits (`Data/configs/credits_config.json`, shown in the game's credits) and add your own after them. If you reuse a resource on its own, credit its author.

### 6. Legal notice

Pokémon and all related names are the property of Nintendo, Game Freak and The Pokémon Company. Lethalmon is a free fan project with no affiliation to them.

---

## Français

Ce dépôt contient le projet **Lethalmon**, un fangame Pokémon non officiel et non commercial réalisé avec Pokémon SDK (PSDK) et Pokémon Studio : scripts, maps, events, données Studio, textes et graphismes.

**Non inclus :** les fonctionnalités en ligne et le Cadeau Mystère. Ils dépendent du serveur du jeu officiel et ne fonctionnent donc pas dans cette version.

### 1. Le dossier `audio` (obligatoire)

Les musiques et les sons ne sont **pas** dans le dépôt, à cause de leur poids (environ 410 Mo).

1. Télécharge le dossier `audio` ici : **https://drive.google.com/file/d/17FJ2Nx7hhvaa9ltmnlIMNj9H2iMHJ0x_/view?usp=sharing**
2. Place-le à la racine du projet, à côté de `project.studio` (voir l'arborescence plus haut) : `audio/bgm`, `audio/bgs`, `audio/me`, `audio/particles`, `audio/se`.

Le dossier `audio/` est dans le `.gitignore` : il ne sera jamais envoyé sur le dépôt par erreur.

### 2. Dépendances

| Outil | Version | Rôle |
|---|---|---|
| **Pokémon Studio** | 2.12.0 | Ouvre le projet (`project.studio`), gère la base de données (Pokémon, attaques, objets, dresseurs, groupes de rencontres…) et lance le jeu. |
| **Pokémon SDK (PSDK)** | 26.62 (commit `70327fcd` de la branche `development`) | Moteur du jeu. Pokémon Studio 2.12.0 est déjà fourni avec cette version : il n'y a rien à installer. |
| **RPG Maker XP** | 1.05 (une licence officielle est nécessaire) | Édition des maps et des events (`Lethalmon.rxproj`). |
| **Tiled** *(facultatif)* | | Édition des maps sources dans `Data/Tiled`, converties par Pokémon Studio. |

### 3. Installation

```
git clone <url de ce dépôt>
```

Ensuite :

1. Ajoute le dossier `audio` (voir plus haut).
2. Ouvre `project.studio` avec Pokémon Studio 2.12.0.
3. Lance le jeu depuis Studio. Au premier lancement, PSDK régénère tout seul les fichiers compilés (textes `.dat`, `psdk.dat`…).

Garde PSDK sur la version indiquée : une autre version peut casser des scripts du projet, qui modifient le comportement du moteur.

Si ton Pokémon Studio est fourni avec une autre version de PSDK, ou si tu veux lire le code source du moteur, place la bonne version dans un dossier `pokemonsdk` à la racine du projet. Le jeu utilise ce dossier en priorité quand il existe :

```
git clone https://gitlab.com/pokemonsdk/pokemonsdk.git pokemonsdk
git -C pokemonsdk checkout 70327fcd
```

### 4. Organisation des scripts

Les scripts propres au jeu sont dans `scripts/`, rangés par thème et chargés par ordre alphabétique. PSDK lui-même n'est jamais modifié : toutes les modifications du moteur passent par des scripts de `scripts/` (en particulier `scripts/0 Temporaire`, qui regroupe les correctifs du moteur).

### 5. Licence et crédits

- **Le code écrit pour Lethalmon** est sous [licence MIT](LICENSE) : tu peux l'utiliser, le modifier et le partager, à condition de conserver la notice de licence.
- **Tout le reste n'est pas couvert par la licence MIT** : graphismes, musiques, sons, polices, textes et données Pokémon, shaders, ainsi que les plugins et scripts réalisés par d'autres personnes. Ils appartiennent à leurs auteurs et gardent leurs propres conditions. Vérifie-les avant de les réutiliser ailleurs.
- **Garde toujours les crédits.** Si tu publies un mod ou un jeu basé sur ce projet, conserve tous les crédits d'origine de Lethalmon (`Data/configs/credits_config.json`, affichés dans les crédits du jeu) et ajoute les tiens à la suite. Si tu réutilises une ressource seule, crédite son auteur.

### 6. Mentions légales

Pokémon et tous les noms associés sont la propriété de Nintendo, Game Freak et The Pokémon Company. Lethalmon est un projet de fan gratuit, sans aucun lien avec eux.
