[English](../README.md) · [한국어](../README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · **Español (España)** · [Español (Latinoamérica)](README.es-419.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md) · [Polski](README.pl.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [العربية](README.ar.md)

# Launcher de ANANTA

Launcher no oficial que ejecuta la versión de Windows de ANANTA con Wine en Mac con chip de Apple. Sin relación con NetEase Games ni Naked Rain.

**El juego sale el 15 de enero de 2027, así que nadie sabe todavía si funciona. Por ahora es solo la base.**

## Instalación

Descarga `AnantaLauncher.dmg` de [Releases](https://github.com/SELCORE/ananta-launcher/releases) y arrastra la app a Aplicaciones. No está certificada por Apple, así que el primer inicio se bloquea: ve a Ajustes del Sistema > Privacidad y seguridad y pulsa «Abrir igualmente». Necesitas un chip de Apple, macOS 14 o posterior y Rosetta 2.

## Qué hace

- Prepara las herramientas (Silver Wine, unos 300 MB) y el entorno de Windows, y se recupera tras una interrupción.
- Ejecuta el instalador oficial para PC que elijas, y abre y cierra el launcher oficial.
- Indica qué antitrampas trae el juego por el nombre de los archivos. Solo mira.
- Ajustes para Retina, HUD de Metal, límite de fotogramas, pantalla completa, teclas, argumentos de inicio y registros.
- Descarga D3DMetal de Apple, que necesitan los juegos DX12, cuando aceptas la licencia de Apple. También puedes elegir MetalFX, trazado de rayos y Metal 4. Aún sin probar con ANANTA.
- Descarga sus nuevas versiones por sí mismo y vuelve a la anterior si la nueva no se inicia. También muestra las noticias de la web oficial.
- 16 idiomas, los mismos que el juego.
- El vídeo de fondo se descarga de la web oficial en el primer inicio. No está en este repositorio.

## Qué no hace

No modifica los archivos del juego, no desactiva, engaña ni esquiva el antitrampas y no toca tus datos de acceso. La compañía no es compatible con Mac, así que podrían suspender tu cuenta. Usa una que puedas perder.

## Compilación

Necesitas Xcode. La estructura está en el [README en inglés](../README.md).

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```
