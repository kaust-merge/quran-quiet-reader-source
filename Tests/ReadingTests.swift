import XCTest

final class ReadingTests: XCTestCase {
  func testBookmarkAndReturn() throws {
    let app = XCUIApplication()
    app.launchEnvironment["QURAN_TEST_SUITE"] = "com.aya.offlinequran.tests." + UUID().uuidString
    app.launchArguments = [
      "-AppleLanguages", "(en)", "-page", "149", "-size", "18", "-seenHint", "YES",
    ]
    app.launch()
    XCTAssertTrue(app.buttons["Bookmarks"].waitForExistence(timeout: 5))
    app.coordinate(withNormalizedOffset: CGVector(dx: 0.6, dy: 0.18)).tap()
    XCTAssertTrue(app.buttons["Add bookmark"].waitForExistence(timeout: 3))
    app.buttons["Translation"].tap()
    XCTAssertTrue(app.staticTexts["Muhammad Hamidullah"].waitForExistence(timeout: 3))
    XCTAssertTrue(app.staticTexts["frenchVerse"].exists)
    app.buttons["English"].tap()
    XCTAssertTrue(app.staticTexts["englishVerse"].waitForExistence(timeout: 3))
    XCTAssertTrue(app.staticTexts["Saheeh International"].exists)
    app.buttons["Close"].tap()
    XCTAssertFalse(app.buttons["Undo"].exists)
    app.buttons["Cancel"].tap()
    app.buttons["Bookmarks"].tap()
    XCTAssertTrue(app.staticTexts["No bookmarks yet"].waitForExistence(timeout: 3))
    app.buttons["Close"].tap()
    app.coordinate(withNormalizedOffset: CGVector(dx: 0.6, dy: 0.18)).tap()
    app.buttons["Add bookmark"].tap()
    app.buttons["Bookmarks"].tap()
    let mark = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "158")).firstMatch
    XCTAssertTrue(mark.waitForExistence(timeout: 3))
    mark.tap()
    app.buttons["Next page"].tap()
    XCTAssertTrue(app.buttons["Page 151 / 604"].waitForExistence(timeout: 3))
    app.terminate()
    app.launchArguments = ["-AppleLanguages", "(en)"]
    app.launch()
    XCTAssertTrue(app.buttons["Page 151 / 604"].waitForExistence(timeout: 5))
    app.buttons["Bookmarks"].tap()
    XCTAssertTrue(mark.waitForExistence(timeout: 3))
    mark.tap()
    XCTAssertTrue(app.buttons["Page 150 / 604"].waitForExistence(timeout: 3))
    app.coordinate(withNormalizedOffset: CGVector(dx: 0.6, dy: 0.18)).tap()
    app.buttons["Translation"].tap()
    XCTAssertTrue(app.staticTexts["englishVerse"].waitForExistence(timeout: 3))
    app.buttons["Close"].tap()
    app.buttons["Remove bookmark"].tap()
    app.buttons["Bookmarks"].tap()
    XCTAssertTrue(app.staticTexts["No bookmarks yet"].waitForExistence(timeout: 3))
  }

  func testNumbersAndUndo() {
    let app = XCUIApplication()
    app.launchEnvironment["QURAN_TEST_SUITE"] = "com.aya.offlinequran.tests." + UUID().uuidString
    app.launchArguments = ["-AppleLanguages", "(en)", "-page", "149", "-seenHint", "YES"]
    app.launch()
    app.buttons["Appearance"].tap()
    app.buttons["١٢٣"].tap()
    app.buttons["Close"].tap()
    XCTAssertTrue(app.buttons["Page ١٥٠ / ٦٠٤"].waitForExistence(timeout: 3))
    app.terminate()
    app.launch()
    XCTAssertTrue(app.buttons["Page ١٥٠ / ٦٠٤"].waitForExistence(timeout: 5))
    app.coordinate(withNormalizedOffset: CGVector(dx: 0.6, dy: 0.18)).tap()
    app.buttons["Add bookmark"].tap()
    app.buttons["Undo"].tap()
    app.buttons["Bookmarks"].tap()
    XCTAssertTrue(app.staticTexts["No bookmarks yet"].waitForExistence(timeout: 3))
  }

  func testFullScreenRestoresPart() throws {
    let app = XCUIApplication()
    app.launchEnvironment["QURAN_TEST_SUITE"] = "com.aya.offlinequran.tests." + UUID().uuidString
    app.launchArguments = [
      "-AppleLanguages", "(en)", "-page", "149", "-size", "34", "-seenHint", "YES",
    ]
    app.launch()
    let full = app.buttons["Full screen"]
    XCTAssertTrue(full.waitForExistence(timeout: 5))
    full.tap()
    XCTAssertFalse(app.buttons["Bookmarks"].exists)
    func readingArea() throws -> Data {
      let image = try XCTUnwrap(app.screenshot().image.cgImage)
      let crop = CGRect(x: 0, y: image.height / 4, width: image.width, height: image.height / 2)
      return try XCTUnwrap(UIImage(cgImage: XCTUnwrap(image.cropping(to: crop))).pngData())
    }
    let top = try readingArea()
    let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8))
    let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
    start.press(forDuration: 0.1, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.3)
    XCTAssertEqual(top, try readingArea())
    app.swipeRight()
    Thread.sleep(forTimeInterval: 0.8)
    let second = try readingArea()
    XCTAssertNotEqual(top, second)
    app.terminate()
    app.launch()
    XCTAssertFalse(full.exists)
    XCTAssertEqual(second, try readingArea())
    app.swipeLeft()
    Thread.sleep(forTimeInterval: 0.8)
    XCTAssertEqual(top, try readingArea())
    end.tap()
    XCTAssertTrue(
      app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "150")).firstMatch.exists)
    XCTAssertTrue(full.waitForExistence(timeout: 3))
    XCTAssertFalse(app.buttons["Add bookmark"].exists)
  }

  func testArabicPageTurnsAndPortraitLock() {
    let app = XCUIApplication()
    app.launchEnvironment["QURAN_TEST_SUITE"] = "com.aya.offlinequran.tests." + UUID().uuidString
    app.launchArguments = [
      "-AppleLanguages", "(ar)", "-page", "149", "-size", "18", "-seenHint", "YES",
    ]
    app.launch()
    func page(_ number: Int) -> Bool {
      app.buttons.matching(NSPredicate(format: "label CONTAINS %@", String(number))).firstMatch
        .waitForExistence(timeout: 4)
    }
    XCTAssertTrue(page(150))
    app.swipeRight()
    XCTAssertTrue(page(151))
    app.swipeLeft()
    XCTAssertTrue(page(150))
    XCUIDevice.shared.orientation = .landscapeLeft
    defer { XCUIDevice.shared.orientation = .portrait }
    XCTAssertTrue(page(150))
    Thread.sleep(forTimeInterval: 1)
    XCTAssertGreaterThan(app.frame.height, app.frame.width)
    app.buttons["الصفحة التالية"].tap()
    XCTAssertTrue(page(151))
  }

  func testAppearanceContrast() throws {
    let app = XCUIApplication()
    app.launchEnvironment["QURAN_TEST_SUITE"] = "com.aya.offlinequran.tests." + UUID().uuidString
    app.launchArguments = ["-AppleLanguages", "(en)", "-paper", "3", "-seenHint", "YES"]
    app.launch()
    app.buttons["Appearance"].tap()
    for name in ["White", "Night", "Sage", "Parchment"] {
      app.buttons[name].tap()
      // Check actual rendered pixels. A label can still be accessible when it is invisible.
      let label = app.staticTexts["Background"]
      let screenshot = label.screenshot()
      let attachment = XCTAttachment(screenshot: app.screenshot())
      attachment.name = name
      attachment.lifetime = .keepAlways
      add(attachment)
      let image = try XCTUnwrap(screenshot.image.cgImage)
      let w = image.width
      let h = image.height
      var pixels = [UInt8](repeating: 0, count: w * h)
      try pixels.withUnsafeMutableBytes { buffer in
        let context = try XCTUnwrap(
          CGContext(
            data: buffer.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w,
            space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
      }
      XCTAssertGreaterThan(Int(pixels.max()!) - Int(pixels.min()!), 120, name)
    }
  }

  func testFitPageAndReturnAfterJump() {
    let app = XCUIApplication()
    app.launchEnvironment["QURAN_TEST_SUITE"] = "com.aya.offlinequran.tests." + UUID().uuidString
    app.launchArguments = [
      "-AppleLanguages", "(en)", "-page", "301", "-size", "38", "-seenHint", "YES",
    ]
    app.launch()
    let split = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Part 1")).firstMatch
    XCTAssertTrue(split.waitForExistence(timeout: 5))
    app.buttons["Appearance"].tap()
    app.buttons["Fit page"].tap()
    app.buttons["Close"].tap()
    XCTAssertTrue(app.buttons["Page 302 / 604"].waitForExistence(timeout: 4))
    app.buttons["Next page"].tap()
    XCTAssertTrue(app.buttons["Page 303 / 604"].waitForExistence(timeout: 4))
    app.buttons["Surahs"].tap()
    app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Al-Faatiha")).firstMatch.tap()
    XCTAssertTrue(app.buttons["Page 1 / 604"].waitForExistence(timeout: 4))
    app.terminate()
    app.launchArguments = ["-AppleLanguages", "(en)", "-seenHint", "YES"]
    app.launch()
    XCTAssertTrue(app.buttons["Page 1 / 604"].waitForExistence(timeout: 5))
    app.buttons["Surahs"].tap()
    app.buttons["Reading history"].tap()
    XCTAssertTrue(app.staticTexts["Reading time"].waitForExistence(timeout: 4))
    let chart = app.descendants(matching: .any)["pageChart"]
    XCTAssertTrue(chart.waitForExistence(timeout: 3))
    chart.coordinate(withNormalizedOffset: CGVector(dx: 3.5 / 20, dy: 30.5 / 31)).tap()
    XCTAssertTrue(app.buttons["openHistoryPage"].label.contains("Page 604"))
    chart.coordinate(withNormalizedOffset: CGVector(dx: 1.5 / 20, dy: 15.5 / 31)).tap()
    XCTAssertTrue(app.buttons["openHistoryPage"].label.contains("Page 302"))
    let snapshot = XCTAttachment(screenshot: app.screenshot())
    snapshot.name = "History"
    snapshot.lifetime = .keepAlways
    add(snapshot)
    app.buttons["Reset history"].tap()
    app.alerts.buttons["Cancel"].tap()
    app.buttons["previousPlace"].tap()
    XCTAssertTrue(app.buttons["Page 303 / 604"].waitForExistence(timeout: 4))
  }

  func testArabicHistoryAndReset() {
    let app = XCUIApplication()
    app.launchEnvironment["QURAN_TEST_SUITE"] = "com.aya.offlinequran.tests." + UUID().uuidString
    app.launchArguments = [
      "-AppleLanguages", "(ar)", "-page", "149", "-paper", "3", "-numerals", "1", "-seenHint",
      "YES",
    ]
    app.launch()
    app.buttons["السور"].tap()
    app.buttons["سجل القراءة"].tap()
    let chart = app.descendants(matching: .any)["pageChart"]
    XCTAssertTrue(chart.waitForExistence(timeout: 3))
    chart.coordinate(withNormalizedOffset: CGVector(dx: 16.5 / 20, dy: 30.5 / 31)).tap()
    XCTAssertTrue(app.buttons["openHistoryPage"].label.contains("٦٠٤"))
    app.buttons["openHistoryPage"].tap()
    app.buttons["السور"].tap()
    app.buttons["سجل القراءة"].tap()
    XCTAssertTrue(app.buttons["previousPlace"].exists)
    app.buttons["مسح السجل"].tap()
    app.alerts.buttons["مسح"].tap()
    XCTAssertFalse(app.buttons["previousPlace"].exists)
    XCTAssertFalse(app.buttons["مسح السجل"].isEnabled)
    XCTAssertTrue(app.buttons["openHistoryPage"].label.contains("٦٠٤"))
    XCTAssertTrue(app.buttons["openHistoryPage"].label.contains("٠ ث"))
  }

  func testPreferredLanguageAndOverride() {
    let app = XCUIApplication()
    app.launchEnvironment["QURAN_TEST_SUITE"] = "com.aya.offlinequran.tests." + UUID().uuidString
    app.launchArguments = ["-AppleLanguages", "(de-DE,fr-CA,en)", "-seenHint", "YES"]
    app.launch()
    XCTAssertTrue(app.buttons["Sourates"].waitForExistence(timeout: 5))
    app.buttons["Apparence"].tap()
    XCTAssertTrue(app.buttons["Page entière"].waitForExistence(timeout: 3))
    app.buttons["interfaceLanguage"].tap()
    app.buttons["English"].tap()
    XCTAssertTrue(app.buttons["Fit page"].waitForExistence(timeout: 3))
    app.terminate()
    app.launch()
    app.buttons["Appearance"].tap()
    app.buttons["interfaceLanguage"].tap()
    app.buttons["Automatic"].tap()
    XCTAssertTrue(app.buttons["Page entière"].waitForExistence(timeout: 3))
    app.buttons["Historique de lecture"].tap()
    XCTAssertTrue(app.staticTexts["Temps de lecture"].waitForExistence(timeout: 3))
    app.terminate()
    app.launchArguments = ["-AppleLanguages", "(ar-SA,fr)"]
    app.launch()
    XCTAssertTrue(app.buttons["السور"].waitForExistence(timeout: 5))
  }

  func testSharedPageHeading() {
    let app = XCUIApplication()
    app.launchEnvironment["QURAN_TEST_SUITE"] = "com.aya.offlinequran.tests." + UUID().uuidString
    app.launchArguments = [
      "-AppleLanguages", "(fr)", "-page", "588", "-fitPage", "YES", "-seenHint", "YES",
    ]
    app.launch()
    XCTAssertTrue(app.buttons["Al-Mutaffifin · Al-Inshiqaaq"].waitForExistence(timeout: 5))
    app.buttons["Page suivante"].tap()
    XCTAssertTrue(app.buttons["Al-Burooj"].waitForExistence(timeout: 4))
    app.launchArguments = [
      "-AppleLanguages", "(ar)", "-page", "603", "-fitPage", "YES", "-seenHint", "YES",
    ]
    app.terminate()
    app.launch()
    XCTAssertTrue(app.buttons["الإخلاص · الفلق · الناس"].waitForExistence(timeout: 5))
  }
}
