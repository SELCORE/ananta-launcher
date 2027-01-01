[English](../README.md) · [한국어](../README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Español (España)](README.es-ES.md) · [Español (Latinoamérica)](README.es-419.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md) · **Polski** · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [العربية](README.ar.md)

# Launcher ANANTA

Nieoficjalny launcher, który uruchamia windowsową wersję ANANTA przez Wine na Macach z układem Apple. Niezwiązany z NetEase Games ani Naked Rain.

**Gra wychodzi 15 stycznia 2027 r., więc nikt jeszcze nie wie, czy działa. Na razie to tylko podstawa.**

## Instalacja

Pobierz `AnantaLauncher.dmg` z [Releases](https://github.com/SELCORE/ananta-launcher/releases) i przeciągnij aplikację do folderu Aplikacje. Nie jest poświadczona przez Apple, więc pierwsze uruchomienie zostanie zablokowane: otwórz Ustawienia systemowe > Prywatność i ochrona i kliknij „Otwórz mimo to”. Wymagany jest układ Apple, macOS 14 lub nowszy i Rosetta 2.

## Co robi

- Przygotowuje narzędzia (Silver Wine, około 300 MB) i środowisko Windows oraz wraca do działania po przerwaniu.
- Uruchamia wybrany przez ciebie oficjalny instalator na PC, włącza i zamyka oficjalny launcher.
- Pokazuje po nazwach plików, jaki anti-cheat jest w grze. Tylko patrzy.
- Ustawienia Retina, Metal HUD, limitu klatek, pełnego ekranu, klawiszy, argumentów uruchamiania i dzienników.
- Pobiera D3DMetal od Apple, potrzebny grom DX12, gdy zaakceptujesz licencję Apple. Do wyboru są też MetalFX, ray tracing i Metal 4. Jeszcze niesprawdzone z ANANTA.
- Sam pobiera nowe wersje i wraca do poprzedniej, jeśli nowa się nie uruchomi. Pokazuje też wiadomości z oficjalnej strony.
- 16 języków, te same co w grze.
- Film w tle jest pobierany z oficjalnej strony przy pierwszym uruchomieniu. Nie ma go w tym repozytorium.

## Czego nie robi

Nie zmienia plików gry, nie wyłącza, nie oszukuje i nie omija anti-cheata, nie rusza danych logowania. Wydawca nie obsługuje Maców, więc konto może zostać zablokowane. Używaj takiego, które możesz stracić.

## Budowanie

Wymagany jest Xcode. Strukturę opisuje [angielskie README](../README.md).

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```
