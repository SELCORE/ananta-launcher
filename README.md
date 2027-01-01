# Ananta Launcher

**English** · [한국어](README.ko.md) · [日本語](docs/README.ja.md) · [简体中文](docs/README.zh-Hans.md) · [繁體中文](docs/README.zh-Hant.md) · [Français](docs/README.fr.md) · [Deutsch](docs/README.de.md) · [Italiano](docs/README.it.md) · [Español (España)](docs/README.es-ES.md) · [Español (Latinoamérica)](docs/README.es-419.md) · [Português (Brasil)](docs/README.pt-BR.md) · [Русский](docs/README.ru.md) · [Polski](docs/README.pl.md) · [Tiếng Việt](docs/README.vi.md) · [ไทย](docs/README.th.md) · [العربية](docs/README.ar.md)

unofficial mac launcher for ANANTA (apple silicon), runs the windows version with wine. not affiliated with netease games or naked rain.

**the game isn't out yet (january 15, 2027), so nobody knows if it runs.** this is the base: everything around the game works, the game itself is untested.

## install

grab `AnantaLauncher.dmg` from [releases](https://github.com/SELCORE/ananta-launcher/releases) and drag the app to Applications. it isn't notarized by apple, so the first start gets blocked: go to System Settings > Privacy & Security and hit "Open Anyway". needs macOS 14+ and Rosetta 2.

## what it does

- downloads silver wine sp17 (checksum checked), swaps it safely, recovers if it gets interrupted
- makes the windows environment, redoes a half-made one
- installs the official pc installer you pick, starts and stops the official launcher
- tells you which anti-cheat came with the game, by file name. it only looks
- updates itself when you quit it, and goes back if the new version doesn't start. you can go back yourself too
- official news, menu bar icon, reinstall or go back to the previous wine, problem report (a local zip, nothing gets sent)
- gets apple's D3DMetal for dx12 games once you agree to apple's license, or stays on DXMT (dx11). metalfx, ray tracing and metal 4 are switches, off at first. none of it is tested with ananta yet
- settings for retina, metal hud, frame limits, full screen, keys, launch arguments and logs
- 16 languages, the same ones as the game
- background video comes from the official site on first start, it's not in this repo

## what it doesn't do

it doesn't change game files, doesn't turn off, trick or hide from the anti-cheat, and doesn't touch your login. the publisher doesn't support macs, and its terms forbid "changing the operating environment" with outside software, which could be read as wine too. so your account could still get banned. use one you can lose.

## third party

- [silver wine](https://github.com/SELCORE/silver-wine) with [DXMT](https://github.com/3Shain/dxmt)
- D3DMetal is apple's, from the game porting toolkit. it's passed on unchanged and for free, under apple's own license, which the app shows before the download and keeps next to the files. not for commercial use

## build

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./smoke.sh   # opens the app 40 times, run it before a release
./package.sh
```

- `Sources/AnantaCore` does the work, start at `Launcher.swift`. everything about the game is in `GameProfile.swift`, unknown values stay empty
- `Sources/AnantaLauncher` is the app, `Sources/anantactl` the same thing for the terminal
- `AppUpdate.swift` only takes `AnantaLauncher.zip` from a release here, with the checksum github shows for it
- the icon is drawn by `Icon/draw.swift`
- `Tests` run against a fake wine and fake apps
- what's known about the game and its anti-cheat: [docs/GAME-FACTS.ko.md](docs/GAME-FACTS.ko.md) (korean)

data lives in `~/Library/Application Support/Ananta Launcher`, `ANANTA_HOME` moves it.
