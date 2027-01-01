# 무한대 (ANANTA) 정보

2027-01-01에 찾은 것. 출시 전이라 모르는 값이 많아요. 모르는 값은 코드에도 비워 뒀어요.

| 항목 | 찾은 값 | 확인 정도 |
| --- | --- | --- |
| 출시 | 2027-01-15 글로벌 | [공식 사이트](https://www.anantagame.com/kr/index.html) |
| 플랫폼 | PC, PS5, iOS, Android | 공식 사이트 |
| Steam | Windows만, 무료. 사양은 TBD | [Steam](https://store.steampowered.com/app/4814120/ANANTA) (맥, Linux 표시 없음) |
| 지원 언어 | 영어, 프랑스어, 이탈리아어, 독일어, 스페인어(스페인, 중남미), 러시아어, 일본어, 폴란드어, 중국어(간체, 번체), 베트남어, 아랍어, 한국어, 태국어, 포르투갈어(브라질). 음성은 영어, 일본어, 중국어, 한국어 | Steam 상점 정보. 공식 사이트 첫 화면은 한국어, 영어, 일본어, 중국어 간체와 번체 주소만 확인 |
| 공식 디스코드 | 한국어, 영어 discord.gg/ananta, 일본어 discord.gg/ananta-jp, 번체 discord.gg/KedJu9DWay | 각 언어 공식 사이트에 적힌 주소. 간체 사이트 것은 못 찾아서 영어와 같은 곳으로 보내요 |
| 공식 맥 버전 | 맥 전용은 없음. **대만 App Store에는 iOS판이 Apple Silicon 맥(macOS 12 이상)에서도 된다고 적혀 있음** | [대만 (id 6780335064)](https://apps.apple.com/tw/app/id6780335064). 미국, 한국, 중국 페이지(id 6776533126, 6761252217)에는 맥이 없음. 출시 전에 바뀔 수 있고, 글로벌판과 계정을 같이 쓰는지는 모름 |
| PC 설치 파일, 공식 런처, 설치 폴더, 실행 파일 이름 | 아직 안 나옴 | 공식 사이트에서 못 찾음 |
| 엔진 | Unity | [위키백과](https://en.wikipedia.org/wiki/Ananta_(video_game)). 공식 확인은 아님 |
| DirectX 버전 | 모름 | DX12면 D3DMetal이 필요해요. 중국 공식 사이트 2026-08-27 소식에 DLSS 4.5를 지원한다고 나와요 |
| 안티치트 | **이름은 모름.** 쓴다는 것은 [약관](https://www.anantagame.com/news/official/terms.html)에 나옴 | Steam 페이지에도 표시 없음 |

## 안티치트

**추정:** 넷이즈 게임이라 넷이즈의 NEAC Protect가 들어갈 가능성이 있어요. 확인된 것은 아니에요.

### 약관 (2026-12-28)
허락받지 않은 외부 프로그램으로 "operating environment"(실행 환경)를 바꾸는 것을 부정행위의 예로 들어요. Wine을 콕 집은 말은 없지만 Wine에도 적용될 수 있는 글이에요. 정지되면 한 달 안에 고객지원에 이의를 낼 수 있어요. Wine, CrossOver, Proton을 써도 된다거나 안 된다는 넷이즈의 일반적인 발표는 못 찾았어요.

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

- 마블 라이벌즈 팀은 그때 호환 프로그램 사용자를 잘못 정지했다고 했고, 정당하게 하는 사람은 정지하지 않는다고 했어요 ([GamingOnLinux](https://www.gamingonlinux.com/2025/01/marvel-rivals-team-issue-a-statement-on-recent-bans-for-steam-deck-and-macos-players/)). 그 게임 하나에 대한 말이에요.
- Parallels에서는 마블 라이벌즈의 안티치트가 막아요 (AppleGamingWiki).

### 넷이즈 게임을 켜는 다른 맥 런처가 하는 것
코드와 문서를 읽어 봤어요 (2027-01-01). 넷이즈 안티치트만을 위한 레지스트리 값, 커널 함수, Wine 패치를 쓰는 곳은 하나도 못 찾았어요. 보통의 그래픽, 동기화, AVX 설정뿐이에요.

| 런처 | 게임 | 쓰는 것 | 여기서 |
| --- | --- | --- | --- |
| [Darkhold](https://github.com/tbuettgen/Darkhold) | 마블 라이벌즈 | D3DMetal, msync, AVX 알리기, MetalFX(선택). 안티치트를 건드리지 않고 Wine을 숨기지 않는다고 적음 | 모두 있음 |
| [yanyun-on-mac](https://github.com/novak037/yanyun-on-mac) | 연운(중국판), Sea of Remnants, 제5인격 | DXMT, msync, AVX 알리기. 넷이즈 런처의 빈 로그인 창과 멈춤을 고치는 부품 | 앞의 셋은 있음. 부품은 무한대 런처가 나온 뒤 필요하면 |
| [Highball](https://github.com/gauthierpiarrette/highball-db) | 마블 라이벌즈, Once Human, 연운(글로벌판) | D3DMetal이나 DXMT, msync, AVX 알리기 | 모두 있음 |

넷이즈의 Qt 런처가 하얗거나 안 그려지면 환경 변수에 `QMLSCENE_DEVICE=softwarecontext`를 넣어 볼 수 있어요 (yanyun-on-mac이 쓰는 값).

### 실버팰리스에 들어 있는 것과 여기서 어떻게 했는지
| 실버팰리스 | 하는 일 | 무한대 |
| --- | --- | --- |
| 실버 와인의 `ace-core`, `em-backports` 패치 | Wine에 없는 Windows 커널 함수를 채워서 안티치트 드라이버가 올라오게 함. 텐센트 ACE를 보고 만들었음 | 같은 Wine을 써서 들어 있음. NEAC에도 충분한지는 모름 |
| `tpshell` (`WINE_SILVER_TPSHELL`) | 텐센트 보호 모듈에 함수 두 개를 가짜로 돌려줌. 실버팰리스 실행 파일에서만 작동 | 안 씀. 늘 0 |
| 레이 트레이싱용 RTX 5090 표시 | 그래픽 카드를 속임 | 안 씀 |

`SteamDeck=1`도 게임에 스팀덱이라고 거짓으로 알리는 값이라 넣지 않았어요. 이것과 그래픽 카드 이름을 바꾸는 값(`D3DM_VENDOR_ID`, `D3DM_DEVICE_…`, `dxgi.custom…`)은 환경 변수 칸에 적어도 쓰지 않아요. 우리가 정한 규칙이에요.

그래픽 엔진을 바꿀 때도 Wine 안의 DLL만 바꾸고 게임 폴더에는 아무것도 넣지 않아요. 게임 파일 검사에 걸리지 않게요.

### 이 런처가 하는 것
설치된 파일 이름만 보고 어떤 안티치트인지 알려 줘요 (`Sources/AnantaCore/AntiCheat.swift`). NEAC 파일 이름은 [BinaryObjectScanner](https://github.com/SabreTools/BinaryObjectScanner) 같은 공개 도구에서 가져왔고 실제 게임 파일로 확인하지는 않았어요. "찾은 것 없음"이 안티치트가 없다는 뜻은 아니에요.

## 성능 설정
무한대로 확인한 것은 하나도 없어요.

| 설정 | 처음 값 | 근거 |
| --- | --- | --- |
| msync (`WINEMSYNC=1`) | 켬 | [만든 사람의 측정](https://github.com/marzent/wine-msync): 다른 게임에서 esync보다 빠름 |
| AVX 알리기 (`ROSETTA_ADVERTISE_AVX=1`) | 켬 | Apple 문서. AVX가 있는지 보는 게임이 켜지게. 빨라진다는 말은 없음 |
| D3DMetal (`engine`) | 받으면 켬 | DX12는 이것만 됨. DX11은 DXMT와 견줘 봐야 함 |
| MetalFX로 DLSS 돌리기 (`D3DM_ENABLE_METALFX`) | 끔 | Apple 문서. 게임에 DLSS가 있고 켰을 때만 이득 |
| 레이 트레이싱 (`D3DM_SUPPORT_DXR`) | 끔 | M3부터 저절로 켜지는데, 실버팰리스가 이것 때문에 꺼진 적이 있음 |
| Metal 4 (`D3DM_MTL4`) | 끔 | 실버팰리스에서 GPU가 멈춘 적이 있음 |
| 화면 키우기 (`DXMT_METALFX_SPATIAL_SWAPCHAIN`) | 끔 | DXMT 문서. 게임 안 해상도를 낮췄을 때만 이득 |
| 프레임 제한 | 없음 | DXMT와 Apple 문서. 열을 줄이고 간격을 고르게 함 |

Unity 게임이면 게임 실행 파일에 `-force-d3d11`이나 `-force-d3d12`를 줘서 DirectX를 고를 수 있을지도 몰라요 (NARAKA 사용자들이 씀). 공식 런처가 이 인자를 게임에 넘기는지는 나와 봐야 알아요.

## 출시 날 확인할 것
1. 공식 PC 설치 파일 주소와 도메인, 설치 폴더, 공식 런처와 게임 실행 파일 이름 → `GameProfile.swift`
2. `anantactl anti-cheat` 결과
3. Wine 로그에서 안티치트 드라이버가 못 찾은 커널 함수. 있으면 실버 와인에 그 함수를 제대로 구현
4. DirectX 버전. 둘 다 되면 D3DMetal과 DXMT를 같은 자리에서 견주기
5. 잃어도 되는 계정으로 먼저 로그인
