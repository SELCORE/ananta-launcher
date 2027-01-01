[English](../README.md) · [한국어](../README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · **Italiano** · [Español (España)](README.es-ES.md) · [Español (Latinoamérica)](README.es-419.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md) · [Polski](README.pl.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [العربية](README.ar.md)

# Launcher di ANANTA

Launcher non ufficiale che esegue la versione Windows di ANANTA con Wine sui Mac con chip Apple. Nessun legame con NetEase Games o Naked Rain.

**Il gioco esce il 15 gennaio 2027, quindi nessuno sa ancora se funziona. Per ora è solo la base.**

## Installazione

Scarica `AnantaLauncher.dmg` da [Releases](https://github.com/SELCORE/ananta-launcher/releases) e trascina l'app in Applicazioni. Non è autenticata da Apple, quindi il primo avvio viene bloccato: apri Impostazioni di Sistema > Privacy e sicurezza e premi «Apri comunque». Servono un chip Apple, macOS 14 o successivo e Rosetta 2.

## Cosa fa

- Prepara gli strumenti (Silver Wine, circa 300 MB) e l'ambiente Windows, e si riprende dopo un'interruzione.
- Esegue l'installer ufficiale per PC che scegli, avvia e chiude il launcher ufficiale.
- Indica quale anti-cheat accompagna il gioco, in base ai nomi dei file. Si limita a guardare.
- Impostazioni per Retina, HUD Metal, limite di fotogrammi, schermo intero, tasti, argomenti di avvio e registri.
- Scarica D3DMetal di Apple, necessario ai giochi DX12, dopo che hai accettato la licenza di Apple. Puoi scegliere anche MetalFX, ray tracing e Metal 4. Non ancora provato con ANANTA.
- Scarica da solo le nuove versioni e torna alla precedente se quella nuova non si avvia. Mostra anche le notizie del sito ufficiale.
- 16 lingue, le stesse del gioco.
- Il video di sfondo viene scaricato dal sito ufficiale al primo avvio. Non si trova in questo repository.

## Cosa non fa

Non modifica i file del gioco, non disattiva, inganna o aggira l'anti-cheat e non tocca i dati di accesso. L'editore non supporta il Mac, quindi l'account potrebbe essere bloccato. Usane uno che puoi perdere.

## Compilazione

Serve Xcode. La struttura è descritta nel [README inglese](../README.md).

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```
