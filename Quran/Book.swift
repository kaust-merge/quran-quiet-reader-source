import SwiftUI

enum InterfaceLanguage: String, CaseIterable {
  case automatic, en, ar, fr

  var resolved: InterfaceLanguage {
    guard self == .automatic else { return self }
    return InterfaceLanguage(rawValue: Bundle.main.preferredLocalizations.first ?? "en") ?? .en
  }

  var resources: Bundle {
    guard let url = Bundle.main.url(forResource: resolved.rawValue, withExtension: "lproj"),
      let bundle = Bundle(url: url)
    else { return .main }
    return bundle
  }
}

struct Chapter: Decodable {
  let name, english: String
  let start, count: Int
}

struct Book {
  private struct Index: Decodable {
    let chapters: [Chapter]
    let pages: [Int]
  }
  let chapters: [Chapter]
  let pages: [Int]
  let lines: [String]
  let french, english: [String]

  init() {
    let index = try! JSONDecoder().decode(
      Index.self,
      from: Data(contentsOf: Bundle.main.url(forResource: "index", withExtension: "json")!))
    chapters = index.chapters
    pages = index.pages
    func loadVerses(_ name: String) -> [String] {
      let source = try! String(
        contentsOf: Bundle.main.url(forResource: name, withExtension: "txt")!, encoding: .utf8)
      let verses = source.split(separator: "\n").compactMap { line -> String? in
        let parts = line.split(separator: "|", maxSplits: 2)
        return parts.count == 3 ? String(parts[2]) : nil
      }
      precondition(verses.count == 6236)
      return verses
    }
    lines = loadVerses("quran")
    french = loadVerses("Hamidullah")
    english = loadVerses("Saheeh")
    precondition(pages.count == 604 && chapters.count == 114)
  }

  func chapter(_ verse: Int) -> Chapter { chapters.last { $0.start <= verse }! }
  func page(_ verse: Int) -> Int { pages.lastIndex { $0 <= verse }! }
  func range(_ page: Int) -> Range<Int> {
    pages[page]..<(page == pages.count - 1 ? lines.count : pages[page + 1])
  }
}

enum Paper: Int, CaseIterable {
  case parchment, white, sage, night
  var scheme: ColorScheme { self == .night ? .dark : .light }
  var color: UIColor { UIColor(hex: [0xF4EAE0, 0xFFFEFB, 0xE3EDE4, 0x191E24][rawValue]) }
  var ink: UIColor { UIColor(hex: self == .night ? 0xF4EADF : 0x392E25) }
  var accent: Color { Color(hex: self == .night ? 0x83CEFF : 0x176799) }
}
extension UIColor {
  convenience init(hex: Int) {
    self.init(
      red: CGFloat(hex >> 16) / 255, green: CGFloat((hex >> 8) & 255) / 255,
      blue: CGFloat(hex & 255) / 255, alpha: 1)
  }
}
extension Color { init(hex: Int) { self.init(uiColor: UIColor(hex: hex)) } }

enum Numerals: Int {
  case western, eastern

  func format(_ value: Int) -> String {
    guard self == .eastern else { return String(value) }
    let digits = Array("٠١٢٣٤٥٦٧٨٩")
    return String(
      String(value).map { character in
        character.wholeNumberValue.map { digits[$0] } ?? character
      })
  }
}

// UTF-16 position in the formatted text of a standard Quran page.
struct ReadingAnchor: Codable {
  let page: Int
  let character: Int
}

struct ReadingPlace: Codable {
  let page: Int
  let character: Int?
  let verse: Int?
}

struct ReadingHistory: Codable {
  var seconds: [Int: Double] = [:]
  var recent: [ReadingPlace] = []
  var previous: ReadingPlace?
}

@Observable final class Reader {
  let book = Book()
  private let defaults: UserDefaults
  var page: Int { didSet { defaults.set(page, forKey: "page") } }
  private(set) var history = ReadingHistory()
  @ObservationIgnored private var started: ContinuousClock.Instant?
  private var place: ReadingPlace {
    ReadingPlace(page: page, character: anchor?.character, verse: focus)
  }

  private func persistHistory() {
    defaults.set(try? JSONEncoder().encode(history), forKey: "readingHistory")
  }
  func resetHistory() {
    history = ReadingHistory()
    persistHistory()
    if started != nil { started = .now }
  }
  func recordTime() {
    guard let started else { return }
    let now = ContinuousClock.now
    let elapsed = started.duration(to: now).components
    history.seconds[page, default: 0] +=
      Double(elapsed.seconds) + Double(elapsed.attoseconds) / 1e18
    self.started = now
    history.recent.removeAll { $0.page == page }
    history.recent.insert(place, at: 0)
    persistHistory()
  }
  func reading(_ active: Bool) {
    if active {
      if started == nil { started = .now }
    } else {
      recordTime()
      started = nil
    }
  }
  func resume(_ saved: ReadingPlace) {
    open(saved.page, verse: saved.verse)
    if let character = saved.character { saveCharacter(character) }
  }
  var pageHeading: String {
    let verses = book.range(page)
    return book.chapters
      .filter { verses.overlaps($0.start..<($0.start + $0.count)) }
      .map(chapterName)
      .joined(separator: " · ")
  }
  func pageName(_ page: Int) -> String {
    let chapter = book.chapter(book.pages[page])
    return chapterName(chapter) + " · " + label("Page") + " "
      + numerals.format(page + 1)
  }
  func duration(_ seconds: Double) -> String {
    let total = Int(seconds)
    let h = total / 3600
    let m = total / 60 % 60
    let s = total % 60
    if h > 0 {
      return numerals.format(h) + label("duration.hours") + numerals.format(m)
        + label("duration.minutes")
        + numerals.format(s) + label("duration.seconds")
    }
    if m > 0 {
      return numerals.format(m) + label("duration.minutes") + numerals.format(s)
        + label("duration.seconds")
    }
    return numerals.format(s) + label("duration.seconds")
  }
  var marks: [Int] { didSet { defaults.set(marks, forKey: "marks") } }
  var size: Double { didSet { defaults.set(size, forKey: "size") } }
  var fitPage: Bool { didSet { defaults.set(fitPage, forKey: "fitPage") } }
  var fittedSize = 18.0
  var displayedSize: Double { fitPage ? fittedSize : size }
  var paper: Paper { didSet { defaults.set(paper.rawValue, forKey: "paper") } }
  var language: InterfaceLanguage {
    didSet { defaults.set(language.rawValue, forKey: "interfaceLanguage") }
  }
  var arabic: Bool { language.resolved == .ar }
  var numerals: Numerals { didSet { defaults.set(numerals.rawValue, forKey: "numerals") } }
  var englishTranslation: Bool {
    didSet { defaults.set(englishTranslation, forKey: "englishTranslation") }
  }
  var fullScreen: Bool { didSet { defaults.set(fullScreen, forKey: "fullScreen") } }
  var focus: Int? { didSet { defaults.set(focus, forKey: "focus") } }
  var anchor: ReadingAnchor? {
    guard let data = defaults.data(forKey: "anchor"),
      let saved = try? JSONDecoder().decode(ReadingAnchor.self, from: data),
      saved.page == page
    else { return nil }
    return saved
  }
  var part = 0
  var parts = 1
  var turnDirection = 0
  @ObservationIgnored var turn: ((Int) -> Void)?
  func canTurn(_ step: Int) -> Bool {
    (0..<parts).contains(part + step) || book.pages.indices.contains(page + step)
  }
  func show(_ target: Int, character: Int, direction: Int) {
    open(target, turning: true)
    turnDirection = direction
    saveCharacter(character)
  }
  func saveCharacter(_ character: Int) {
    let anchor = ReadingAnchor(page: page, character: character)
    defaults.set(try? JSONEncoder().encode(anchor), forKey: "anchor")
  }
  func enterFullScreen() {
    change = nil
    selectedVerse = nil
    fullScreen = true
  }
  var position = UUID()
  var selectedVerse: Int?
  var sheet: Panel? { didSet { selectedVerse = nil } }
  func select(_ verse: Int) {
    timer?.cancel()
    change = nil
    selectedVerse = selectedVerse == verse ? nil : verse
  }
  struct BookmarkChange {
    let verse: Int
    let previous: [Int]
  }
  private(set) var change: BookmarkChange?
  var toast: String? {
    guard let change else { return nil }
    return
      (marks.contains(change.verse) ? label("Saved") : label("Removed"))
      + " · " + title(change.verse)
  }
  private var timer: Task<Void, Never>?

  init() {
    #if DEBUG
      if let suite = ProcessInfo.processInfo.environment["QURAN_TEST_SUITE"],
        suite.hasPrefix("com.aya.offlinequran.tests.")
      {
        defaults = UserDefaults(suiteName: suite)!
      } else {
        defaults = .standard
      }
    #else
      defaults = .standard
    #endif
    defaults.register(defaults: ["size": 18.0])
    if let data = defaults.data(forKey: "readingHistory"),
      let saved = try? JSONDecoder().decode(ReadingHistory.self, from: data)
    {
      history = saved
    }
    page = min(603, max(0, defaults.integer(forKey: "page")))
    marks = (defaults.array(forKey: "marks") as? [Int] ?? []).filter { (0..<6236).contains($0) }
    size = min(38, max(12, defaults.double(forKey: "size")))
    fitPage = defaults.bool(forKey: "fitPage")
    paper = Paper(rawValue: defaults.integer(forKey: "paper")) ?? .parchment
    numerals = Numerals(rawValue: defaults.integer(forKey: "numerals")) ?? .western
    if let value = defaults.string(forKey: "interfaceLanguage") {
      language = InterfaceLanguage(rawValue: value) ?? .automatic
    } else if let legacy = defaults.object(forKey: "arabic") as? Bool {
      // Only explicit choices from earlier versions were persisted.
      language = legacy ? .ar : .en
    } else {
      language = .automatic
    }
    englishTranslation = defaults.bool(forKey: "englishTranslation")
    fullScreen = defaults.bool(forKey: "fullScreen")
    if let verse = defaults.object(forKey: "focus") as? Int, book.range(page).contains(verse) {
      focus = verse
    }
  }
  func label(_ key: String) -> String {
    language.resources.localizedString(forKey: key, value: nil, table: "Interface")
  }
  func chapterName(_ chapter: Chapter) -> String {
    arabic ? chapter.name : chapter.english
  }
  func title(_ verse: Int) -> String {
    let c = book.chapter(verse)
    return chapterName(c) + " · " + numerals.format(verse - c.start + 1)
  }
  func open(_ target: Int, verse: Int? = nil, turning: Bool = false) {
    guard book.pages.indices.contains(target) else { return }
    recordTime()
    if !turning && target != page {
      history.previous = place
      persistHistory()
    }
    sheet = nil
    change = nil
    defaults.removeObject(forKey: "anchor")
    turnDirection = 0
    page = target
    focus = verse
    position = UUID()
  }
  func toggle(_ verse: Int) {
    selectedVerse = nil
    timer?.cancel()
    change = BookmarkChange(verse: verse, previous: marks)
    if marks.contains(verse) { marks.removeAll { $0 == verse } } else { marks.insert(verse, at: 0) }
    timer = Task { @MainActor in
      try? await Task.sleep(for: .seconds(5))
      if !Task.isCancelled { change = nil }
    }
  }
  func undoBookmark() {
    guard let change else { return }
    timer?.cancel()
    marks = change.previous
    self.change = nil
  }
}
enum Panel: Int, Identifiable {
  case chapters, marks, history, settings
  var id: Int { rawValue }
}
