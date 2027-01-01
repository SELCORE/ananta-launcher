[English](../README.md) · [한국어](../README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · **繁體中文** · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Español (España)](README.es-ES.md) · [Español (Latinoamérica)](README.es-419.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md) · [Polski](README.pl.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [العربية](README.ar.md)

# 無限大啟動器

非官方啟動器，在Apple晶片Mac上透過Wine執行《無限大》（ANANTA）的Windows版。與網易遊戲及Naked Rain無關。

**遊戲將於2027年1月15日上線，目前還沒有人知道它能否執行。現在只是啟動器的基礎。**

## 安裝

從[Releases](https://github.com/SELCORE/ananta-launcher/releases)下載`AnantaLauncher.dmg`，把應用程式拖到「應用程式」檔案夾。此應用程式未經Apple公證，第一次開啟會被阻擋：請到「系統設定」>「隱私權與安全性」點選「強制打開」。需要Apple晶片、macOS 14或以上版本以及Rosetta 2。

## 功能

- 準備執行工具（Silver Wine，約300MB）和Windows環境，中斷後可以恢復。
- 執行你選擇的官方PC安裝檔，開啟和關閉官方啟動器。
- 透過檔名辨識遊戲附帶的反作弊，僅檢視。
- 可設定Retina、Metal HUD、幀率限制、全螢幕、按鍵、啟動參數和記錄。
- 同意 Apple 授權協議後，可下載 DX12 遊戲需要的 Apple D3DMetal。也可以選擇 MetalFX、光線追蹤和 Metal 4。尚未在 ANANTA 中驗證。
- 啟動器會自動取得新版本，無法啟動時還原為原版本。也會顯示官方網站的新聞。
- 支援與遊戲相同的16種語言。
- 背景影片在第一次啟動時從官方網站下載，不包含在此儲存庫中。

## 不做的事

不修改遊戲檔案，不關閉、欺騙或躲避反作弊，也不碰你的登入資訊。遊戲公司不支援Mac，帳號可能遭到停權，請使用失去也無妨的帳號。

## 建置

需要Xcode。專案結構請見[英文README](../README.md)。

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```
