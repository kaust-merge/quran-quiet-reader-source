> Source snapshot: Third-party text, translation and font resources are not included. The project cannot be built or run as-is. Obtain the required assets separately under their applicable licenses before building or distributing.
>
# Quran Quiet Reader

Open `Quran.xcodeproj` in Xcode 27 or newer. Select your own signing team and bundle identifier before running on an iPhone or iPad with iOS 17 or later.

## Reading

The reader is portrait-only.

- Tap the diagonal arrows beside the page number to enter full screen. Tap anywhere on the page to bring the controls back.
- Swipe from left to right or tap the left arrow to advance. Swipe left or tap the right arrow to go back. Each of the 604 standard Quran pages fits into one or more screens, depending on the font and available space. The part counter shows your position within that page.
- Tap a verse and choose **Translation** to read it in French or English. The app remembers your choice separately from the interface language.
- Tap a verse, then choose **Add bookmark** or **Remove bookmark** at the bottom. Tap × to cancel. Undo is available for five seconds after either action. The bookmark button opens the saved verses, newest first.
- Tap the surah name or page number to search by Arabic name, transliteration or surah number, or jump to a page.
- Under **… → Language**, **Automatic** follows the iPhone’s preferred languages in order, supporting English, Arabic and French with English as the fallback. An explicit language choice, including one made in a previous version, stays in effect until you select **Automatic**. The Quran remains in Arabic.
- Use the same menu to change numeral style (123 or ١٢٣), text size or paper color.
- Choose **Fit page** in the appearance tab to fit each standard page to the available screen. Moving the text-size slider returns to manual sizing.
- Open the clock tab to see all 604 pages on one screen. Each row starts at the numbered edge and holds up to 20 pages. Tap or drag across the chart to see time on a page, then tap its name to reopen it. **Reset history** clears times, recent positions and the last jump after confirmation. It keeps bookmarks and the current reading position. **Before your last jump** also appears above the surah list when you jump to a different page.

The app saves bookmarks, preferences, full-screen mode, reading position and history locally. Time counts while the reader is visible and active, including idle time. It pauses when you open the library, settings or a translation, lock the device or leave the app. The app checkpoints time every 15 seconds and on navigation or pause. It uses no remote services. The source credit opens the Tanzil website only when selected.

## App resources (not included)

- [Tanzil Project](https://tanzil.net), Uthmani 1.1, 2007–2026. The original download and copyright notice are in `Resources/quran.txt`. See [terms](https://tanzil.net/docs/Text_License). Opening basmalas are laid out separately where present in the first verse after Al-Fatihah.
- [Tanzil metadata](https://tanzil.net/res/text/metadata/quran-data.xml), 2008–2009, CC BY. The index contains Arabic names, transliterations, counts and zero-based offsets for surahs and pages.
- [Tanzil translations](https://tanzil.net/trans/) by Muhammad Hamidullah (French, fr.hamidullah) and Saheeh International (English, en.sahih). These downloads are for non-commercial use. Commercial use requires permission from the translator or publisher. The original source notices are included in both files.
- [Amiri Quran](https://github.com/google/fonts/tree/main/ofl/amiriquran) under the SIL Open Font License in `Resources/OFL.txt`.

## Checks

Run `python3 Tests/verify_text.py` to verify the corpus checksum, verse sequence, opening words, page index and verse alignment in both translations. Run Product → Test in Xcode to check bookmarking, navigation, translation switching, full-screen page restoration and preference persistence across app launches on the iPhone simulator.


## License

Original source is licensed under the MIT License (see LICENSE). The omitted third-party resources remain subject to their own licenses.
