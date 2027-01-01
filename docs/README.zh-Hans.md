[English](../README.md) · [한국어](../README.ko.md) · [日本語](README.ja.md) · **简体中文** · [繁體中文](README.zh-Hant.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Español (España)](README.es-ES.md) · [Español (Latinoamérica)](README.es-419.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md) · [Polski](README.pl.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [العربية](README.ar.md)

# 无限大启动器

非官方启动器，在Apple芯片Mac上通过Wine运行《无限大》（ANANTA）的Windows版。与网易游戏及Naked Rain无关。

**游戏将于2027年1月15日上线，目前还没有人知道它能否运行。现在只是启动器的基础。**

## 安装

从[Releases](https://github.com/SELCORE/ananta-launcher/releases)下载`AnantaLauncher.dmg`，把应用拖到“应用程序”文件夹。应用未经Apple公证，首次打开会被阻止：请到“系统设置”>“隐私与安全性”点击“仍要打开”。需要Apple芯片、macOS 14或更高版本以及Rosetta 2。

## 功能

- 准备运行工具（Silver Wine，约300MB）和Windows环境，中断后可以恢复。
- 运行你选择的官方PC安装文件，启动和关闭官方启动器。
- 通过文件名识别游戏附带的反作弊，仅查看。
- 可设置Retina、Metal HUD、帧率限制、全屏、按键、启动参数和日志。
- 同意 Apple 许可协议后，可下载 DX12 游戏需要的 Apple D3DMetal。还可以选择 MetalFX、光线追踪和 Metal 4。尚未在 ANANTA 中验证。
- 启动器会自动获取新版本，无法启动时恢复原版本。还会显示官方网站的新闻。
- 支持与游戏相同的16种语言。
- 背景视频在首次启动时从官方网站下载，不包含在本仓库中。

## 不做的事

不修改游戏文件，不关闭、欺骗或躲避反作弊，也不接触你的登录信息。游戏公司不支持Mac，账号可能会被封禁，请使用丢失也无妨的账号。

## 构建

需要Xcode。项目结构见[英文README](../README.md)。

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```
