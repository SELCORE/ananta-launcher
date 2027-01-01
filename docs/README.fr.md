[English](../README.md) · [한국어](../README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · **Français** · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Español (España)](README.es-ES.md) · [Español (Latinoamérica)](README.es-419.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md) · [Polski](README.pl.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [العربية](README.ar.md)

# Lanceur ANANTA

Lanceur non officiel qui fait tourner la version Windows d'ANANTA avec Wine sur les Mac Apple Silicon. Sans lien avec NetEase Games ni Naked Rain.

**Le jeu sort le 15 janvier 2027 : personne ne sait encore s'il fonctionne. Ceci n'est que la base du lanceur.**

## Installation

Téléchargez `AnantaLauncher.dmg` depuis [Releases](https://github.com/SELCORE/ananta-launcher/releases) et glissez l'app dans Applications. Elle n'est pas notariée par Apple, le premier lancement est donc bloqué : ouvrez Réglages Système > Confidentialité et sécurité et cliquez sur « Ouvrir quand même ». Il faut un Mac Apple Silicon, macOS 14 ou plus récent et Rosetta 2.

## Ce qu'il fait

- Prépare les outils (Silver Wine, environ 300 Mo) et l'environnement Windows, et se rétablit après une interruption.
- Exécute l'installateur PC officiel que vous choisissez, démarre et arrête le lanceur officiel.
- Indique quel anti-triche accompagne le jeu, d'après les noms de fichiers. Il ne fait que regarder.
- Réglages pour Retina, le HUD Metal, la limite d'images, le plein écran, les touches, les arguments et les journaux.
- Télécharge D3DMetal d'Apple, nécessaire aux jeux DX12, une fois la licence d'Apple acceptée. MetalFX, ray tracing et Metal 4 au choix. Pas encore testé avec ANANTA.
- Il récupère lui-même ses nouvelles versions et rétablit l'ancienne si la nouvelle ne démarre pas. Il affiche aussi les actualités du site officiel.
- 16 langues, les mêmes que le jeu.
- La vidéo de fond est téléchargée depuis le site officiel au premier lancement. Elle n'est pas dans ce dépôt.

## Ce qu'il ne fait pas

Il ne modifie pas les fichiers du jeu, ne désactive, ne trompe ni n'évite l'anti-triche, et ne touche pas à vos identifiants. L'éditeur ne prend pas en charge le Mac : votre compte peut être banni. Utilisez un compte que vous pouvez perdre.

## Compilation

Xcode est nécessaire. La structure est décrite dans le [README anglais](../README.md).

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```
