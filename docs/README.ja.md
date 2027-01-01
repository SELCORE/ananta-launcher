[English](../README.md) · [한국어](../README.ko.md) · **日本語** · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Español (España)](README.es-ES.md) · [Español (Latinoamérica)](README.es-419.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md) · [Polski](README.pl.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [العربية](README.ar.md)

# ANANTA ランチャー

Windows版『ANANTA』をAppleシリコンのMacでWineを使って動かすための非公式ランチャーです。NetEase GamesおよびNaked Rainとは関係ありません。

**ゲームの発売は2027年1月15日のため、実際に動くかどうかはまだ誰にもわかりません。今はランチャーの土台です。**

## インストール

[Releases](https://github.com/SELCORE/ananta-launcher/releases)から`AnantaLauncher.dmg`をダウンロードし、アプリを「アプリケーション」フォルダへ移してください。Appleの公証を受けていないため、最初はブロックされます。「システム設定」>「プライバシーとセキュリティ」で「このまま開く」を押してください。Appleシリコン、macOS 14以降、Rosetta 2が必要です。

## できること

- 実行ツール（Silver Wine、約300MB）とWindows環境を準備します。途中で止まっても続きから直せます。
- 選んだ公式PC版インストーラーを実行し、公式ランチャーを起動・終了します。
- ゲームに入っているアンチチートをファイル名で確認します。見るだけです。
- Retina、Metal HUD、フレーム制限、フルスクリーン、キー、起動引数、ログを設定できます。
- DX12ゲームに必要なAppleのD3DMetalを、Appleの使用許諾に同意するとダウンロードします。MetalFX、レイトレーシング、Metal 4も選べます。ANANTAではまだ確認していません。
- ランチャーが新しいバージョンを自動で受け取り、起動しなければ元に戻します。公式サイトのニュースも表示します。
- ゲームと同じ16言語に対応しています。
- 背景動画は初回起動時に公式サイトからダウンロードします。このリポジトリには含まれていません。

## しないこと

ゲームファイルの変更、アンチチートの無効化・欺瞞・回避、ログイン情報への干渉は行いません。運営会社はMacに対応していないため、アカウントが停止される可能性があります。失っても困らないアカウントを使ってください。

## ビルド

Xcodeが必要です。構成は[英語版README](../README.md)をご覧ください。

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```
