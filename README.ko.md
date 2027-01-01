# 무한대 런처 (기반)

[English](README.md) · **한국어** · [日本語](docs/README.ja.md) · [简体中文](docs/README.zh-Hans.md) · [繁體中文](docs/README.zh-Hant.md) · [Français](docs/README.fr.md) · [Deutsch](docs/README.de.md) · [Italiano](docs/README.it.md) · [Español (España)](docs/README.es-ES.md) · [Español (Latinoamérica)](docs/README.es-419.md) · [Português (Brasil)](docs/README.pt-BR.md) · [Русский](docs/README.ru.md) · [Polski](docs/README.pl.md) · [Tiếng Việt](docs/README.vi.md) · [ไทย](docs/README.th.md) · [العربية](docs/README.ar.md)

Windows용 무한대(ANANTA)를 Apple Silicon 맥에서 Wine으로 켜기 위한 비공식 런처의 뼈대예요. 게임이 아직 나오지 않아서 실제로 켜지는지는 아무도 몰라요.

## 설치
[Releases](https://github.com/SELCORE/ananta-launcher/releases)에서 `AnantaLauncher.dmg`를 받아 앱을 응용 프로그램 폴더로 옮겨요. 애플 공증을 받지 않은 앱이라 처음에는 막혀요. 시스템 설정 > 개인정보 보호 및 보안에서 "그래도 열기"를 눌러 주세요. Apple Silicon, macOS 14 이상, Rosetta 2가 필요해요.

## 지금 되는 것
- 실버 와인 sp17 받기(체크섬 확인), 교체, 중간에 끊겼을 때 되돌리기
- Windows 환경 만들기, 만들다 끊긴 환경은 비켜 두고 다시 만들기
- 공식 설치 파일(.exe)을 골라 설치하고, 공식 런처를 골라 켜고 끄기
- 설치된 게임에 어떤 안티치트가 들어 있는지 파일 이름으로 확인해서 알려 주기 (보기만 해요)
- 공식 사이트 첫 화면 느낌의 화면과 출시일까지 남은 날. 배경 영상(10MB)은 처음 켤 때 공식 사이트에서 사용자 맥으로 받아요
- 화면을 창 없이 그림으로 뽑기: `ANANTA_SNAPSHOT=<폴더>`로 앱 실행 파일을 켜요
- 무한대가 지원하는 16개 언어. 맥 언어를 따라가고 설정 > 일반에서 바꿀 수 있어요
- 자동 업데이트: 새 버전을 미리 받아 확인해 두고 런처를 끌 때 바꿔요. 켜지지 않으면 원래 버전으로 되돌리고, 직접 되돌릴 수도 있어요
- 공식 소식, 메뉴 막대 아이콘, Wine 다시 설치와 되돌리기, 문제 보고 파일(내 맥에만 만들어요)
- 설정: Retina, Metal HUD, 게임이 안 보일 때 FPS, 프레임 제한, 맥 전체 화면, 왼쪽 Command를 Ctrl로, 실행 인자, 환경 변수, 게임 중 화면 켜 두기, 자세한 Wine 기록, 기본값으로 되돌리기
- 그래픽 엔진: DXMT(DX11)가 기본이고, DX12 게임에 필요한 Apple의 D3DMetal은 Apple 사용권에 동의하면 받아요. MetalFX, 레이 트레이싱, Metal 4는 꺼진 채 시작해요. 무한대로는 아직 아무것도 확인하지 못했어요
- 같은 일을 하는 터미널 명령 `anantactl`

## 게임 정보를 알게 되면 채울 곳
`Sources/AnantaCore/GameProfile.swift`의 `ananta` 하나예요. 비어 있는 값은 추측하지 않고 사용자에게 파일을 고르게 해요.
지금까지 찾은 값, 안티치트 조사, 출시 날 확인할 것은 [docs/GAME-FACTS.ko.md](docs/GAME-FACTS.ko.md)에 있어요.

## 아직 없는 것
충돌 진단, 플레이 시간, 디스코드 "플레이 중" 표시는 없어요. 뒤의 둘은 게임 실행 파일 이름을 알아야 만들 수 있어요. 실버팰리스 런처에서 필요한 것만 나중에 옮기면 돼요.

## 구조
- `Sources/AnantaCore` 실제 일을 하는 코드. 시작점은 `Launcher.swift`
- `Sources/AnantaLauncher` 앱 화면, `Sources/anantactl` 터미널 명령
- `Sources/AnantaCore/Translations` 언어별 문구. 코드의 한국어가 열쇠고, 빠지거나 남는 문구가 있으면 테스트가 실패해요.
- `Tests` 가짜 Wine으로 도는 테스트

데이터는 `~/Library/Application Support/Ananta Launcher`에 따로 둬서 실버팰리스 런처와 섞이지 않아요. `ANANTA_HOME`으로 바꿀 수 있어요.

## 들어 있는 다른 것
- [실버 와인](https://github.com/SELCORE/silver-wine)과 [DXMT](https://github.com/3Shain/dxmt)
- D3DMetal은 Apple의 Game Porting Toolkit에 든 파일이에요. 고치지 않고 무료로 나누고, Apple 사용권을 받기 전에 보여 주고 파일 옆에 같이 둬요. 상업적으로는 쓸 수 없어요

## 빌드
```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh   # dmg와 zip
```

## 하지 않는 것
게임 파일 수정, 안티치트를 끄거나 속이거나 피하기, 로그인 값 읽기나 넘기기는 하지 않아요. 게임은 늘 공식 런처에서 사용자가 시작해요.
실버 와인의 tpshell은 꺼 둬요.
