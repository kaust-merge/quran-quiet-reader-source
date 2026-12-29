import SwiftUI

struct VerseView: UIViewControllerRepresentable {
  let reader: Reader
  let page: Int
  var size: Double
  let fitPage: Bool
  let paper: Paper
  let marks: [Int]
  let numerals: Numerals
  let fullScreen: Bool
  let selection: Int?
  let position: UUID

  func makeUIViewController(context: Context) -> ReaderPager {
    let pager = ReaderPager(
      transitionStyle: UIAccessibility.isReduceMotionEnabled ? .scroll : .pageCurl,
      navigationOrientation: .horizontal)
    // Keep UIKit's physical directions fixed in both interface languages.
    // Reverse curls from the left edge toward the right for the next Quran page.
    pager.view.semanticContentAttribute = .forceLeftToRight
    reader.turn = { [weak pager] step in pager?.turn(step) }
    return pager
  }

  func updateUIViewController(_ pager: ReaderPager, context: Context) {
    pager.input = self
    pager.refresh()
  }

  func formattedPage() -> (NSAttributedString, [Int: NSRange]) {
    let book = reader.book
    let range = book.range(page)
    let saved = marks.filter(range.contains)
    let font =
      UIFont(name: "AmiriQuran-Regular", size: size) ?? UIFont(name: "AmiriQuran", size: size)!
    let result = NSMutableAttributedString()
    var ranges = [Int: NSRange]()
    func append(_ string: String, center: Bool = false, heading: Bool = false) {
      let style = NSMutableParagraphStyle()
      style.baseWritingDirection = .rightToLeft
      style.alignment = center ? .center : .justified
      style.lineHeightMultiple = 0.83
      style.paragraphSpacing = center ? 10 : 0
      style.paragraphSpacingBefore = heading ? 12 : 0
      result.append(
        NSAttributedString(
          string: string,
          attributes: [
            .font: heading ? font.withSize(size + 6) : font,
            .foregroundColor: paper.ink, .paragraphStyle: style,
          ]))
    }
    for id in range {
      let chapter = book.chapter(id)
      var text = book.lines[id]
      if chapter.start == id {
        if id != range.lowerBound { append("\n") }
        append("﴿ " + chapter.name + " ﴾\n", center: true, heading: true)
        if id != 0 && id != book.chapters[8].start {
          let parts = text.split(separator: " ", maxSplits: 4)
          append(parts.prefix(4).joined(separator: " ") + "\n", center: true)
          text = String(parts[4])
        }
      }
      let start = result.length
      append(text + "\u{00a0}")
      let badge = NSTextAttachment()
      let width = size * 0.93
      badge.bounds = CGRect(x: 0, y: -size * 0.26, width: width, height: width * 1.28)
      badge.image = marker(id - chapter.start + 1, width, saved.contains(id))
      result.append(NSAttributedString(attachment: badge))
      let segment = NSRange(location: start, length: result.length - start)
      ranges[id] = segment
      if selection == id || saved.contains(id) {
        result.addAttribute(
          .backgroundColor,
          value: UIColor.systemBlue.withAlphaComponent(selection == id ? 0.25 : 0.12),
          range: segment)
      }
      if id + 1 < range.upperBound { append(" ") }
    }
    return (result, ranges)
  }

  func marker(_ number: Int, _ w: CGFloat, _ saved: Bool) -> UIImage {
    let h = w * 1.28
    return UIGraphicsImageRenderer(size: CGSize(width: w, height: h)).image { ctx in
      let path = UIBezierPath()
      for i in 0..<24 {
        let a = CGFloat(i) * .pi / 12
        let radius: CGFloat = i % 2 == 0 ? 0.49 : 0.402
        let point = CGPoint(x: w * (0.5 + sin(a) * radius), y: h * (0.5 - cos(a) * radius))
        if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
      }
      UIColor(hex: saved ? 0x155889 : 0x64BBFA).setFill()
      path.fill()
      UIColor.white.withAlphaComponent(0.75).setStroke()
      ctx.cgContext.setLineWidth(w * 0.026)
      ctx.cgContext.strokeEllipse(
        in: CGRect(x: w * 0.12, y: h * 0.18, width: w * 0.76, height: h * 0.64))
      let digits = numerals.format(number)
      let label = NSAttributedString(
        string: digits,
        attributes: [
          .font: UIFont.systemFont(
            ofSize: w * (number > 99 ? (numerals == .western ? 0.41 : 0.45) : 0.54),
            weight: .semibold),
          .foregroundColor: saved ? UIColor.white : UIColor(hex: 0x093653),
        ])
      label.draw(at: CGPoint(x: (w - label.size().width) / 2, y: (h - label.size().height) / 2))
    }
  }
}

// TextKit flows one continuous attributed string through screen-sized containers.
// Keeping the same storage for all parts preserves Arabic shaping and verse hit ranges.
final class PageLayout {
  let storage: NSTextStorage
  let manager = NSLayoutManager()
  let ranges: [Int: NSRange]
  let inset: CGPoint
  var starts = [Int]()

  init(input: VerseView, viewport: CGSize) {
    let (text, spans) = input.formattedPage()
    storage = NSTextStorage(attributedString: text)
    ranges = spans
    inset = CGPoint(x: max(26, (viewport.width - 588) / 2), y: 10)
    let area = CGSize(width: viewport.width - 2 * inset.x, height: viewport.height - 2 * inset.y)
    storage.addLayoutManager(manager)
    var end = 0
    while end < manager.numberOfGlyphs {
      let container = NSTextContainer(size: area)
      manager.addTextContainer(container)
      manager.ensureLayout(for: container)
      var glyphs = manager.glyphRange(for: container)
      // A short landscape viewport can be smaller than a single decorated heading.
      if glyphs.length == 0 {
        container.size.height = max(area.height, input.size * 4)
        manager.ensureLayout(for: container)
        glyphs = manager.glyphRange(for: container)
      }
      guard NSMaxRange(glyphs) > end else { break }
      starts.append(manager.characterIndexForGlyph(at: glyphs.location))
      end = NSMaxRange(glyphs)
    }
    assert(end == manager.numberOfGlyphs)
  }

  // Measure rendered glyphs, including headings and verse markers, rather than
  // estimating from word counts. The chosen size follows the current viewport.
  static func fitted(_ input: VerseView, viewport: CGSize) -> (PageLayout, Double) {
    var candidate = input
    var low = 8 * 4
    var high = 38 * 4
    var best: PageLayout?
    while low <= high {
      let middle = (low + high) / 2
      candidate.size = Double(middle) / 4
      let trial = PageLayout(input: candidate, viewport: viewport)
      if trial.starts.count == 1 {
        best = trial
        low = middle + 1
      } else {
        high = middle - 1
      }
    }
    if let best { return (best, Double(high) / 4) }
    candidate.size = 8
    return (PageLayout(input: candidate, viewport: viewport), 8)
  }

  func part(containing character: Int) -> Int {
    starts.lastIndex(where: { $0 <= character }) ?? 0
  }
}

final class ReaderPager: UIPageViewController {
  var input: VerseView?
  private var layout: PageLayout?
  private var part = 0
  private var renderedKey = ""
  private var token: UUID?
  private var turning = false

  override func viewDidLoad() {
    super.viewDidLoad()
    for direction in [UISwipeGestureRecognizer.Direction.right, .left] {
      let swipe = UISwipeGestureRecognizer(target: self, action: #selector(swipe(_:)))
      swipe.direction = direction
      view.addGestureRecognizer(swipe)
    }
    view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tap(_:))))
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    refresh()
  }

  func refresh() {
    guard let input, !turning, view.bounds.width > 100, view.bounds.height > 50 else { return }
    let reader = input.reader
    let bounds = view.bounds.size
    let key =
      "\(bounds)-\(input.position)-\(input.size)-\(input.fitPage)-\(input.paper)-\(input.numerals)-\(input.selection ?? -1)-\(input.marks)"
    guard key != renderedKey else { return }
    renderedKey = key
    let (newLayout, fontSize) =
      input.fitPage
      ? PageLayout.fitted(input, viewport: bounds)
      : (PageLayout(input: input, viewport: bounds), input.size)
    guard !newLayout.starts.isEmpty else { return }
    layout = newLayout
    let character =
      reader.anchor?.character ?? reader.focus.flatMap { newLayout.ranges[$0]?.location } ?? 0
    part = newLayout.part(containing: character)
    // A backward turn requests the last part. Remember its first character
    // before any rotation or font change can alter the part boundaries.
    if character == Int.max { reader.saveCharacter(newLayout.starts[part]) }
    let index = part
    let count = newLayout.starts.count
    DispatchQueue.main.async { [weak self] in
      guard self?.renderedKey == key else { return }
      if input.fitPage && reader.fittedSize != fontSize { reader.fittedSize = fontSize }
      if reader.parts != count { reader.parts = count }
      if reader.part != index { reader.part = index }
    }

    let animate =
      token != nil && token != input.position && reader.turnDirection != 0 && view.window != nil
      && !UIAccessibility.isReduceMotionEnabled
    token = input.position
    view.backgroundColor = input.paper.color
    let controller = UIViewController()
    let sheet = PaperView(frame: view.bounds)
    sheet.contentMode = .redraw
    sheet.backgroundColor = input.paper.color
    sheet.layout = newLayout
    sheet.part = part
    sheet.isAccessibilityElement = true
    sheet.accessibilityTraits = .staticText
    let shown = newLayout.manager.glyphRange(for: newLayout.manager.textContainers[part])
    let characters = newLayout.manager.characterRange(forGlyphRange: shown, actualGlyphRange: nil)
    sheet.accessibilityLabel = newLayout.storage.attributedSubstring(from: characters).string
      .replacingOccurrences(of: "\u{fffc}", with: " ")
    controller.view = sheet
    turning = animate
    setViewControllers(
      [controller], direction: reader.turnDirection > 0 ? .reverse : .forward, animated: animate
    ) { [weak self] _ in
      guard animate else { return }
      self?.turning = false
      self?.refresh()
    }
  }

  func turn(_ step: Int) {
    guard !turning, let input, let layout else { return }
    let reader = input.reader
    if layout.starts.indices.contains(part + step) {
      reader.show(input.page, character: layout.starts[part + step], direction: step)
    } else if reader.book.pages.indices.contains(input.page + step) {
      reader.show(input.page + step, character: step > 0 ? 0 : Int.max, direction: step)
    }
  }

  @objc private func swipe(_ gesture: UISwipeGestureRecognizer) {
    turn(gesture.direction == .right ? 1 : -1)
  }

  @objc private func tap(_ gesture: UITapGestureRecognizer) {
    guard !turning, let input, let layout else { return }
    if input.fullScreen {
      input.reader.fullScreen = false
      return
    }
    let p = gesture.location(in: view)
    let point = CGPoint(x: p.x - layout.inset.x, y: p.y - layout.inset.y)
    let container = layout.manager.textContainers[part]
    let manager = layout.manager
    let glyph = manager.glyphIndex(for: point, in: container)
    guard NSLocationInRange(glyph, manager.glyphRange(for: container)),
      manager.lineFragmentUsedRect(forGlyphAt: glyph, effectiveRange: nil).contains(point)
    else { return }
    let index = manager.characterIndexForGlyph(at: glyph)
    if let id = layout.ranges.first(where: { NSLocationInRange(index, $0.value) })?.key {
      input.reader.select(id)
    }
  }
}

final class PaperView: UIView {
  var layout: PageLayout?
  var part = 0
  override func draw(_ rect: CGRect) {
    guard let layout else { return }
    let manager = layout.manager
    let glyphs = manager.glyphRange(for: manager.textContainers[part])
    manager.drawBackground(forGlyphRange: glyphs, at: layout.inset)
    manager.drawGlyphs(forGlyphRange: glyphs, at: layout.inset)
  }
}
