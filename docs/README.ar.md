[English](../README.md) · [한국어](../README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Español (España)](README.es-ES.md) · [Español (Latinoamérica)](README.es-419.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md) · [Polski](README.pl.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · **العربية**

<div dir="rtl">

# مشغّل ANANTA

مشغّل غير رسمي يشغّل نسخة Windows من لعبة ANANTA عبر Wine على أجهزة Mac بشرائح Apple. لا علاقة له بشركة NetEase Games ولا Naked Rain.

**تصدر اللعبة في 15 يناير 2027، لذلك لا أحد يعرف بعد إن كانت ستعمل. هذا هو الأساس فقط في الوقت الحالي.**

## التثبيت

نزّل `AnantaLauncher.dmg` من [Releases](https://github.com/SELCORE/ananta-launcher/releases) واسحب التطبيق إلى مجلد التطبيقات. التطبيق غير موثّق من Apple، لذلك يُحظر عند أول فتح: انتقل إلى إعدادات النظام > الخصوصية والأمن واضغط على «فتح على أي حال». يلزم جهاز بشريحة Apple ونظام macOS 14 أو أحدث وRosetta 2.

## ما الذي يفعله

- يجهّز الأدوات (Silver Wine، حوالي 300 ميغابايت) وبيئة Windows، ويتعافى بعد أي انقطاع.
- يشغّل ملف التثبيت الرسمي للكمبيوتر الذي تختاره، ويفتح المشغّل الرسمي ويغلقه.
- يوضّح نظام مكافحة الغش المرفق باللعبة من أسماء الملفات. إنه ينظر فقط.
- إعدادات Retina وMetal HUD وحد الإطارات وملء الشاشة والمفاتيح ومعاملات التشغيل والسجلات.
- ينزّل D3DMetal من Apple الذي تحتاجه ألعاب DX12 بعد موافقتك على ترخيص Apple. ويمكنك اختيار MetalFX وتتبّع الأشعة وMetal 4. لم يُجرَّب بعد مع ANANTA.
- يجلب الإصدارات الجديدة بنفسه، ويعود إلى السابق إن لم يبدأ الجديد. ويعرض أيضًا أخبار الموقع الرسمي.
- 16 لغة، وهي نفسها لغات اللعبة.
- يُنزّل فيديو الخلفية من الموقع الرسمي عند أول تشغيل، وهو غير موجود في هذا المستودع.

## ما الذي لا يفعله

لا يغيّر ملفات اللعبة، ولا يعطّل نظام مكافحة الغش أو يخدعه أو يتحايل عليه، ولا يمس بيانات تسجيل الدخول. الشركة لا تدعم Mac، لذلك قد يُحظر حسابك. استخدم حسابًا يمكنك الاستغناء عنه.

## البناء

يلزم Xcode. البنية موضّحة في [README بالإنجليزية](../README.md).

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```

</div>
