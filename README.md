<p align="center">
  <a href="https://apps.apple.com/app/id6852800587"><img src="Preview/Store/Masthead.svg" width="100%" alt="Quran Quiet Reader — free, offline and ad-free"></a>
</p>

<p align="center">
  <strong>Read the Quran in Arabic. Pick up where you left off.</strong><br>
  All 114 surahs on your iPhone or iPad, with no account, ads or subscription.
</p>

<p align="center">
  <a href="https://apps.apple.com/app/id6852800587"><img src="Preview/Store/AppStore.svg" height="52" alt="Download Quran Quiet Reader on the App Store"></a>
</p>

<p align="center">
  <a href="#العربية">العربية</a> &nbsp; · &nbsp; <a href="#français">Français</a> &nbsp; · &nbsp;
  <a href="https://kaust-merge.github.io/quran-quiet-reader-pages/support.html">Support</a> &nbsp; · &nbsp;
  <a href="https://kaust-merge.github.io/quran-quiet-reader-pages/privacy.html">Privacy</a> &nbsp; · &nbsp;
  <a href="#build-from-source">Source code</a>
</p>

<p align="center">
  <img src="Preview/Store/Opening.png" width="31%" alt="Al-Fatihah in Arabic on a warm parchment background">
  &nbsp;
  <img src="Preview/Store/Bookmarks.png" width="31%" alt="Saved verses with their surah names and verse numbers">
  &nbsp;
  <img src="Preview/Store/Night.png" width="31%" alt="Surah Ar-Rahman in night mode">
</p>

## A page that fits your eyes

Choose **Fit page** to see a complete page of the 604-page Madinah layout. For larger letters, move the text slider. The page splits into smaller parts, keeping the same page number. Words wrap to fit your screen.

Swipe right to turn the page. Tap the diagonal arrows to hide the controls. Tap again to bring them back. Choose parchment, white, sage or night, and switch between **123** and **١٢٣**.

## Find your way back

<img align="right" src="Preview/Store/History.png" width="25%" alt="French reading history showing time spent on each page with example data">

Imagine you’re on page 302. You jump to Al-Fatihah, then close the app. Even if you forgot to bookmark your place, open **Surahs → Before your last jump** to return to page 302.

**Keep a verse.** Tap it and choose **Add bookmark**. Your newest bookmarks appear first. Tapping a verse alone never saves it.

**See where you lingered.** Open the clock tab to see all 604 pages at once. Tap or drag across the chart to check a page’s time, then tap its name to reopen it.

**Read privately.** Bookmarks, preferences and history stay on your device. Time includes idle moments while the reader is active. Resetting history keeps your bookmarks and current position.

<br clear="right">

## Arabic on the page, translations on tap

Tap a verse and choose **Translation** for English by Saheeh International or French by Muhammad Hamidullah. Close the translation to return to the Arabic page. Both translations work in airplane mode.

The interface follows your device in English, Arabic or French. Change it anytime under **… → Language**. Your translation and numeral choices are independent.

<details>
<summary><strong>See the iPad edition</strong></summary>

<p align="center"><img src="Preview/Store/iPad.png" width="68%" alt="Al-Isra and Al-Kahf sharing page 293 on iPad"></p>
</details>

## العربية

<div dir="rtl">

اقرأ القرآن الكريم كاملًا دون اتصال بالإنترنت، بلا إعلانات أو اشتراك. كبّر الخط أو اعرض الصفحة كاملة، واحفظ آياتك المفضلة بعلامات. إذا انتقلت إلى صفحة أخرى، يمكنك العودة إلى موضعك السابق من قائمة السور حتى لو لم تضف علامة.

اضغط على أي آية لعرض ترجمة معانيها بالفرنسية أو الإنجليزية. تبقى العلامات وسجل القراءة على جهازك.

[حمّل التطبيق من متجر آبل](https://apps.apple.com/app/id6852800587)

</div>

## Français

Lisez le Coran en arabe, même sans connexion, sans publicité ni abonnement. Agrandissez le texte ou affichez une page entière. Si vous changez de page sans poser de signet, retrouvez votre place dans **Sourates → Avant votre dernier saut**.

Touchez un verset pour consulter la traduction française de Muhammad Hamidullah ou la traduction anglaise de Saheeh International. Vos signets et votre historique restent sur votre appareil.

[Télécharger sur l’App Store](https://apps.apple.com/app/id6852800587)

---

## Build from source

The repository includes the SwiftUI app, the Arabic text, both translations, the page index and the Amiri Quran font. No API keys, server or extra content downloads are needed.

```sh
git clone https://github.com/kaust-merge/quran-quiet-reader-source.git
cd quran-quiet-reader-source
python3 Tests/verify_text.py
open Quran.xcodeproj
```

Use Xcode 27 or later. Choose the **Quran** scheme and an iPhone or iPad simulator running iOS 17 or later. Press **⌘R** to run or **⌘U** for the UI tests. For a physical device, select your own signing team and a unique bundle identifier.

The verification script checks the source checksums, verse numbering, page index and translation alignment. If you spot a text or pagination issue, [open an issue](https://github.com/kaust-merge/quran-quiet-reader-source/issues) with the surah, verse and page number. Please omit personal reading history.

## Sources and permissions

The original app code is available under the [MIT License](LICENSE). The texts, metadata, font and Apple badge have their own terms.

| Included resource | Source and terms |
| --- | --- |
| [Arabic Quran](Resources/quran.txt) | [Tanzil Project](https://tanzil.net), Uthmani 1.1. Keep the text verbatim, retain the copyright notice and link to Tanzil. [Text license](https://tanzil.net/docs/Text_License) |
| [Surah and page index](Resources/index.json) | Derived from [Tanzil metadata](https://tanzil.net/res/text/metadata/quran-data.xml), © 2008–2009 Tanzil Project, CC BY. Page and surah starts use zero-based verse offsets. |
| [English](Resources/Saheeh.txt) and [French](Resources/Hamidullah.txt) | Saheeh International and Muhammad Hamidullah via [Tanzil translations](https://tanzil.net/trans/). **Non-commercial use only.** Obtain permission from the translator or publisher for commercial use. |
| [Amiri Quran](Resources/AmiriQuran.ttf) | [Amiri Quran Project](https://github.com/aliftype/amiri) · [SIL Open Font License 1.1](Resources/OFL.txt) |
| [App Store badge](https://developer.apple.com/app-store/marketing/guidelines/) | Apple Inc. App Store is a service mark of Apple Inc. |

<p align="center">
  <a href="https://apps.apple.com/app/id6852800587"><strong>Get Quran Quiet Reader for iPhone and iPad</strong></a>
</p>
