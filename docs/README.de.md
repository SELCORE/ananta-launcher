[English](../README.md) · [한국어](../README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [Français](README.fr.md) · **Deutsch** · [Italiano](README.it.md) · [Español (España)](README.es-ES.md) · [Español (Latinoamérica)](README.es-419.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md) · [Polski](README.pl.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [العربية](README.ar.md)

# ANANTA Launcher

Inoffizieller Launcher, der die Windows-Version von ANANTA mit Wine auf Macs mit Apple-Chip ausführt. Keine Verbindung zu NetEase Games oder Naked Rain.

**Das Spiel erscheint am 15. Januar 2027, noch weiß also niemand, ob es läuft. Das hier ist erst die Grundlage.**

## Installation

Lade `AnantaLauncher.dmg` aus den [Releases](https://github.com/SELCORE/ananta-launcher/releases) und ziehe die App in den Ordner „Programme“. Sie ist nicht von Apple notarisiert, der erste Start wird daher blockiert: Öffne Systemeinstellungen > Datenschutz & Sicherheit und klicke auf „Dennoch öffnen“. Benötigt werden ein Apple-Chip, macOS 14 oder neuer und Rosetta 2.

## Was er kann

- Richtet die Werkzeuge (Silver Wine, ca. 300 MB) und die Windows-Umgebung ein und erholt sich nach einer Unterbrechung.
- Führt den offiziellen PC-Installer aus, den du auswählst, und startet und beendet den offiziellen Launcher.
- Zeigt anhand der Dateinamen, welcher Anti-Cheat beim Spiel dabei ist. Er schaut nur nach.
- Einstellungen für Retina, Metal-HUD, Bildratenlimit, Vollbild, Tasten, Startargumente und Protokolle.
- Lädt Apples D3DMetal für DX12-Spiele, sobald du Apples Lizenz zustimmst. MetalFX, Raytracing und Metal 4 sind wählbar. Mit ANANTA noch nicht getestet.
- Er holt sich neue Versionen selbst und kehrt zur alten zurück, wenn die neue nicht startet. Außerdem zeigt er die News der offiziellen Seite.
- 16 Sprachen, dieselben wie im Spiel.
- Das Hintergrundvideo wird beim ersten Start von der offiziellen Seite geladen. Es liegt nicht in diesem Repository.

## Was er nicht tut

Er ändert keine Spieldateien, schaltet den Anti-Cheat nicht ab, täuscht und umgeht ihn nicht und rührt deine Anmeldedaten nicht an. Der Anbieter unterstützt den Mac nicht, dein Konto kann gesperrt werden. Nimm eines, auf das du verzichten kannst.

## Bauen

Xcode wird benötigt. Der Aufbau steht in der [englischen README](../README.md).

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```
