# 무한대 (ANANTA) 정보

2027-01-01에 찾은 것. 출시 전이라 모르는 값이 많아요. 모르는 값은 코드에도 비워 뒀어요.

| 항목 | 찾은 값 | 확인 정도 |
| --- | --- | --- |
| 출시 | 2027-01-15 글로벌 | [공식 사이트](https://www.anantagame.com/kr/index.html) |
| 플랫폼 | PC, PS5, iOS, Android | 공식 사이트 |
| Steam | Windows만, 무료. 사양은 TBD | [Steam](https://store.steampowered.com/app/4814120/ANANTA) (맥, Linux 표시 없음) |
| 지원 언어 | 영어, 프랑스어, 이탈리아어, 독일어, 스페인어(스페인, 중남미), 러시아어, 일본어, 폴란드어, 중국어(간체, 번체), 베트남어, 아랍어, 한국어, 태국어, 포르투갈어(브라질). 음성은 영어, 일본어, 중국어, 한국어 | Steam 상점 정보. 공식 사이트 첫 화면은 한국어, 영어, 일본어, 중국어 간체와 번체 주소만 확인 |
| 공식 디스코드 | 한국어, 영어 discord.gg/ananta, 일본어 discord.gg/ananta-jp, 번체 discord.gg/KedJu9DWay | 각 언어 공식 사이트에 적힌 주소. 간체 사이트 것은 못 찾아서 영어와 같은 곳으로 보내요 |
| 공식 맥 버전 | 없음. App Store 지원 기기에 맥이 없음 | App Store 정보 (id 6776533126) |
| PC 설치 파일, 공식 런처, 설치 폴더, 실행 파일 이름 | 아직 안 나옴 | 공식 사이트에서 못 찾음 |
| 엔진 | Unity | [위키백과](https://en.wikipedia.org/wiki/Ananta_(video_game)). 공식 확인은 아님 |
| DirectX 버전 | 모름 | DX12면 D3DMetal이 필요해요. 중국 공식 사이트 2026-08-27 소식에 DLSS 4.5를 지원한다고 나와요 |
| 안티치트 | **모름** | 공식 발표를 못 찾음. Steam 페이지에도 표시 없음 |

## 안티치트

**추정:** 넷이즈 게임이라 넷이즈의 NEAC Protect가 들어갈 가능성이 있어요. 확인된 것은 아니에요.

### NEAC가 들어간 다른 게임 (Linux, Proton)
| 게임 | 상태 |
| --- | --- |
| NARAKA: BLADEPOINT | 됨 (GamingOnLinux, AreWeAntiCheatYet은 "지원") |
| FragPunk | 됨 (두 곳 모두) |
| Marvel Rivals | 됨. 데스크톱 Linux는 `SteamDeck=1`을 붙여야 한다고 적혀 있음 |
| Once Human 글로벌판, BLOODSTRIKE | 됨 (AreWeAntiCheatYet) |
| SUPERVIVE | 두 목록이 서로 다름 |
| Once Human 중국판, Sword of Justice | 안 됨 (AreWeAntiCheatYet) |

출처: [GamingOnLinux](https://www.gamingonlinux.com/anticheat/), [AreWeAntiCheatYet](https://areweanticheatyet.com/). 항목마다 확인한 때가 다르고 오래된 것도 있어요.

### 맥
- Marvel Rivals는 CrossOver의 D3DMetal로 켜진다는 사용자 보고가 있어요 ([AppleGamingWiki](https://www.applegamingwiki.com/wiki/Marvel_Rivals)). 특별한 안티치트 설정은 적혀 있지 않아요.
- 넷이즈가 2025년 1월에 CrossOver로 하던 맥 사용자를 정지했다가 풀어 줬어요 ([AppleInsider](https://appleinsider.com/articles/25/01/04/netease-reverses-bans-on-macos-linux-players-of-marvel-rivals/amp/)). 돌아가도 계정은 위험할 수 있어요.

### 실버팰리스에 들어 있는 것과 여기서 어떻게 했는지
| 실버팰리스 | 하는 일 | 무한대 |
| --- | --- | --- |
| 실버 와인의 `ace-core`, `em-backports` 패치 | Wine에 없는 Windows 커널 함수를 채워서 안티치트 드라이버가 올라오게 함. 텐센트 ACE를 보고 만들었음 | 같은 Wine을 써서 들어 있음. NEAC에도 충분한지는 모름 |
| `tpshell` (`WINE_SILVER_TPSHELL`) | 텐센트 보호 모듈에 함수 두 개를 가짜로 돌려줌. 실버팰리스 실행 파일에서만 작동 | 안 씀. 늘 0 |
| 레이 트레이싱용 RTX 5090 표시 | 그래픽 카드를 속임 | 안 씀 |

`SteamDeck=1`도 게임에 스팀덱이라고 거짓으로 알리는 값이라 넣지 않았어요.

### 이 런처가 하는 것
설치된 파일 이름만 보고 어떤 안티치트인지 알려 줘요 (`Sources/AnantaCore/AntiCheat.swift`). NEAC 파일 이름은 [BinaryObjectScanner](https://github.com/SabreTools/BinaryObjectScanner) 같은 공개 도구에서 가져왔고 실제 게임 파일로 확인하지는 않았어요. "찾은 것 없음"이 안티치트가 없다는 뜻은 아니에요.

## 출시 날 확인할 것
1. 공식 PC 설치 파일 주소와 도메인, 설치 폴더, 공식 런처와 게임 실행 파일 이름 → `GameProfile.swift`
2. `anantactl anti-cheat` 결과
3. Wine 로그에서 안티치트 드라이버가 못 찾은 커널 함수. 있으면 실버 와인에 그 함수를 제대로 구현
4. DirectX 버전
5. 잃어도 되는 계정으로 먼저 로그인
