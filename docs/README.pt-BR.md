[English](../README.md) · [한국어](../README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Español (España)](README.es-ES.md) · [Español (Latinoamérica)](README.es-419.md) · **Português (Brasil)** · [Русский](README.ru.md) · [Polski](README.pl.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [العربية](README.ar.md)

# Launcher do ANANTA

Launcher não oficial que executa a versão Windows de ANANTA com Wine em Macs com chip Apple. Sem relação com a NetEase Games ou a Naked Rain.

**O jogo sai em 15 de janeiro de 2027, então ninguém sabe ainda se ele funciona. Por enquanto, esta é só a base.**

## Instalação

Baixe `AnantaLauncher.dmg` em [Releases](https://github.com/SELCORE/ananta-launcher/releases) e arraste o app para Aplicativos. Ele não é autenticado pela Apple, então a primeira abertura é bloqueada: vá em Ajustes do Sistema > Privacidade e Segurança e clique em "Abrir Mesmo Assim". É preciso ter chip Apple, macOS 14 ou posterior e Rosetta 2.

## O que ele faz

- Prepara as ferramentas (Silver Wine, cerca de 300 MB) e o ambiente Windows, e se recupera após uma interrupção.
- Executa o instalador oficial para PC que você escolher, e abre e encerra o launcher oficial.
- Mostra qual anti-cheat vem com o jogo, pelo nome dos arquivos. Ele só olha.
- Ajustes para Retina, HUD do Metal, limite de quadros, tela cheia, teclas, argumentos de inicialização e registros.
- Baixa o D3DMetal da Apple, necessário para jogos DX12, depois que você aceita a licença da Apple. Também dá para escolher MetalFX, ray tracing e Metal 4. Ainda não testado com ANANTA.
- Baixa as novas versões sozinho e volta à anterior se a nova não abrir. Também mostra as notícias do site oficial.
- 16 idiomas, os mesmos do jogo.
- O vídeo de fundo é baixado do site oficial na primeira abertura. Ele não está neste repositório.

## O que ele não faz

Não altera arquivos do jogo, não desativa, engana ou burla o anti-cheat e não mexe nos seus dados de login. A empresa não oferece suporte ao Mac, então sua conta pode ser banida. Use uma que você possa perder.

## Compilação

É preciso ter o Xcode. A estrutura está no [README em inglês](../README.md).

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```
