import SwiftUI

struct Library: View {
  @Bindable var r: Reader
  @State var panel: Panel
  @State private var search = ""
  @State private var page = ""
  var body: some View {
    VStack(spacing: 16) {
      HStack {
        Picker("", selection: $panel) {
          Text(r.label("Surahs")).tag(Panel.chapters)
          Text(r.label("Bookmarks")).tag(Panel.marks)
          Image(systemName: "clock.arrow.circlepath").tag(Panel.history)
            .accessibilityLabel(r.label("Reading history"))
          Text(verbatim: "ᴀA").tag(Panel.settings).accessibilityLabel(
            r.label("Appearance"))
        }.pickerStyle(.segmented)
        Button {
          r.sheet = nil
        } label: {
          Image(systemName: "xmark.circle.fill").font(.title2)
        }
        .accessibilityLabel(r.label("Close"))
      }.padding(.horizontal)
      if panel == .settings {
        settings
      } else if panel == .history {
        history
      } else {
        if panel == .chapters && search.isEmpty { previousPlace }
        if panel == .chapters {
          HStack {
            TextField(r.label("Find a surah"), text: $search)
              .autocorrectionDisabled().textFieldStyle(.roundedBorder)
            TextField(r.label("Page"), text: $page).keyboardType(.numberPad)
              .frame(width: 64).textFieldStyle(.roundedBorder)
            Button(r.label("Go")) { if let n = number(page) { r.open(n - 1) } }
              .disabled(!(1...604).contains(number(page) ?? 0))
          }.padding(.horizontal)
        }
        if panel == .marks && r.marks.isEmpty {
          ContentUnavailableView(
            r.label("No bookmarks yet"), systemImage: "bookmark",
            description: Text(
              r.label("Tap a verse, then tap Add bookmark to save it here.")))
        } else {
          List {
            if panel == .chapters {
              ForEach(r.book.chapters.indices, id: \.self) { i in
                let c = r.book.chapters[i]
                if search.isEmpty || c.english.localizedCaseInsensitiveContains(search)
                  || c.name.contains(search) || number(search) == i + 1
                {
                  Button {
                    r.open(r.book.page(c.start), verse: c.start)
                  } label: {
                    HStack {
                      Text(r.numerals.format(i + 1)).font(.footnote.monospacedDigit()).frame(
                        width: 32)
                      Text(c.english).font(.body.weight(.medium))
                      Spacer()
                      Text(c.name).font(.custom("AmiriQuran-Regular", size: 21))
                    }.contentShape(Rectangle())
                  }
                }
              }.listRowBackground(Color.clear)
            } else {
              ForEach(r.marks, id: \.self) { id in
                Button {
                  r.open(r.book.page(id), verse: id)
                } label: {
                  VStack(alignment: .leading, spacing: 6) {
                    Label(r.title(id), systemImage: "bookmark.fill").font(.subheadline.bold())
                      .foregroundStyle(r.paper.accent)
                    Text(r.book.lines[id]).font(.custom("AmiriQuran-Regular", size: 21)).lineLimit(
                      2
                    )
                    .frame(maxWidth: .infinity, alignment: .leading).environment(
                      \.layoutDirection, .rightToLeft)
                  }.contentShape(Rectangle())
                }.swipeActions {
                  Button(role: .destructive) {
                    r.toggle(id)
                  } label: {
                    Image(systemName: "trash").accessibilityLabel(r.label("Remove bookmark"))
                  }
                }
              }.listRowBackground(Color.clear)
            }
          }.listStyle(.plain).scrollDismissesKeyboard(.immediately).foregroundStyle(
            Color(r.paper.ink))
        }
      }
    }.padding(.top, 24)
      .safeAreaInset(edge: .bottom) {
        if panel == .marks { BookmarkNotice(r: r) }
      }
  }

  @ViewBuilder var previousPlace: some View {
    if let last = r.history.previous, last.page != r.page {
      Button {
        r.resume(last)
      } label: {
        HStack(spacing: 12) {
          Image(systemName: "arrow.uturn.backward.circle.fill").font(.title2)
          VStack(alignment: .leading, spacing: 3) {
            Text(r.label("Before your last jump")).font(.caption)
            Text(r.pageName(last.page)).font(.subheadline.bold())
          }
          Spacer()
          Image(systemName: "chevron.forward").font(.caption.bold())
        }.padding(12).foregroundStyle(r.paper.accent)
          .background(r.paper.accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 16))
      }.padding(.horizontal).accessibilityIdentifier("previousPlace")
    }
  }
  var history: some View {
    VStack(spacing: 14) {
      previousPlace
      PageTimeChart(r: r, selection: r.page)
    }
  }

  func number(_ value: String) -> Int? {
    guard value.allSatisfy({ $0.wholeNumberValue != nil }) else { return nil }
    return Int(value.compactMap { $0.wholeNumberValue.map(String.init) }.joined())
  }
  var settings: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 26) {
        Text(r.book.lines[0]).font(.custom("AmiriQuran-Regular", size: r.displayedSize)).frame(
          maxWidth: .infinity, minHeight: 100)
        HStack {
          Text(r.label("Text size")).font(.headline)
          Spacer()
          Button {
            r.fitPage = true
          } label: {
            Label(
              r.label("Fit page"),
              systemImage: r.fitPage ? "checkmark.circle.fill" : "arrow.counterclockwise"
            )
            .font(.subheadline.weight(.semibold)).padding(.horizontal, 12).frame(minHeight: 44)
            .background(r.paper.accent.opacity(0.10), in: Capsule())
            .foregroundStyle(r.paper.accent)
          }.accessibilityAddTraits(r.fitPage ? .isSelected : [])
        }
        HStack {
          Text("A").font(.caption)
          Slider(
            value: Binding(
              get: { max(12, r.displayedSize) },
              set: { value in
                r.size = value
                r.fitPage = false
              }), in: 12...38, step: 1
          )
          .accessibilityLabel(r.label("Text size"))
          Text("A").font(.title)
        }
        Text(r.label("Background")).font(.headline)
        HStack(spacing: 22) {
          ForEach(Paper.allCases, id: \.rawValue) { p in
            Button {
              r.paper = p
            } label: {
              Circle().fill(Color(p.color)).frame(width: 48, height: 48)
                .overlay(Circle().stroke(.secondary, lineWidth: 0.6))
                .overlay {
                  if r.paper == p { Image(systemName: "checkmark").foregroundStyle(Color(p.ink)) }
                }
            }.accessibilityLabel(
              r.label(["Parchment", "White", "Sage", "Night"][p.rawValue]))
          }
        }
        VStack(alignment: .leading, spacing: 10) {
          Text(r.label("Numbers")).font(.headline)
          Picker(r.label("Numbers"), selection: $r.numerals) {
            Text(verbatim: "123").tag(Numerals.western)
            Text(verbatim: "١٢٣").tag(Numerals.eastern)
          }.pickerStyle(.segmented)
        }
        HStack {
          Label(r.label("Language"), systemImage: "globe").font(.headline)
          Spacer()
          Picker(r.label("Language"), selection: $r.language) {
            Text(r.label("Automatic")).tag(InterfaceLanguage.automatic)
            Text(verbatim: "English").tag(InterfaceLanguage.en)
            Text(verbatim: "العربية").tag(InterfaceLanguage.ar)
            Text(verbatim: "Français").tag(InterfaceLanguage.fr)
          }.pickerStyle(.menu).labelsHidden().accessibilityIdentifier("interfaceLanguage")
        }
        Divider()
        Link(
          r.label("Quran text and page index · Tanzil Project ↗"),
          destination: URL(string: "https://tanzil.net")!
        ).font(.footnote)
        Link(
          r.label("Privacy Policy"),
          destination: URL(string: "https://kaust-merge.github.io/quran-quiet-reader-pages/privacy.html")!
        )
      }.padding(24)
    }
  }
}

private struct PageTimeChart: View {
  let r: Reader
  @State var selection: Int
  @State private var confirmingReset = false
  private let columns = 20
  private var rows: Int { (r.book.pages.count + columns - 1) / columns }
  private var ink: Color { Color(r.paper.ink) }
  private var selectedTime: String { r.duration(r.history.seconds[selection] ?? 0) }

  private func legend(_ seconds: Int) -> String {
    if seconds == 0 { return r.numerals.format(0) }
    let minute = r.label("legend.minutes")
    if seconds < 60 { return "<" + r.numerals.format(1) + minute }
    return r.numerals.format(seconds / 60) + minute + "+"
  }

  private func shade(_ seconds: Double) -> Color {
    switch seconds {
    case ...0: return ink.opacity(0.10)
    case ..<60: return r.paper.accent.opacity(0.32)
    case ..<300: return r.paper.accent.opacity(0.53)
    case ..<900: return r.paper.accent.opacity(0.76)
    default: return r.paper.accent
    }
  }

  var body: some View {
    VStack(spacing: 12) {
      HStack {
        Text(r.label("Reading time")).font(.headline)
        Spacer()
        Text(r.duration(r.history.seconds.values.reduce(0, +))).font(
          .title3.monospacedDigit().bold())
      }
      HStack(spacing: 6) {
        ForEach([0, 1, 60, 300, 900], id: \.self) { seconds in
          if seconds != 0 { Spacer(minLength: 0) }
          RoundedRectangle(cornerRadius: 3).fill(shade(Double(seconds))).frame(
            width: 11, height: 11)
          Text(verbatim: legend(seconds))
        }
      }.font(.caption).lineLimit(1).minimumScaleFactor(0.7)
      HStack(spacing: 7) {
        Canvas { context, size in
          for row in stride(from: 0, to: rows, by: 5) {
            let label = Text(verbatim: r.numerals.format(row * columns + 1)).font(
              .system(size: 11).monospacedDigit()
            ).foregroundColor(ink)
            context.draw(
              label,
              at: CGPoint(x: size.width / 2, y: (CGFloat(row) + 0.5) * size.height / CGFloat(rows)))
          }
        }.frame(width: 23).accessibilityHidden(true)
        grid
      }
      Text(r.label("Tap or drag to check a page’s time."))
        .font(.footnote).foregroundStyle(.secondary)
      Button {
        if let saved = r.history.recent.first(where: { $0.page == selection }) {
          r.resume(saved)
        } else {
          r.open(selection)
        }
      } label: {
        HStack {
          Text(r.pageName(selection)).fontWeight(.semibold)
          Spacer()
          Text(selectedTime).monospacedDigit()
          Image(systemName: "chevron.forward").font(.caption.bold())
        }.font(.subheadline).padding(14).foregroundStyle(r.paper.accent)
          .background(r.paper.accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 16))
      }.accessibilityIdentifier("openHistoryPage")
      Button(role: .destructive) {
        confirmingReset = true
      } label: {
        Label(r.label("Reset history"), systemImage: "trash").font(.subheadline).frame(
          minHeight: 44)
      }.disabled(r.history.seconds.isEmpty && r.history.previous == nil && r.history.recent.isEmpty)
        .alert(r.label("Reset reading history?"), isPresented: $confirmingReset) {
          Button(r.label("Cancel"), role: .cancel) {}
          Button(r.label("Reset"), role: .destructive) {
            r.resetHistory()
            selection = r.page
          }
        } message: {
          Text(
            r.label(
              "This permanently clears all page times, recent visits and your last jump. Your bookmarks and current position will stay."
            ))
        }
    }.padding(.horizontal, 20).foregroundStyle(ink)
  }

  private var grid: some View {
    GeometryReader { proxy in
      let width = proxy.size.width / CGFloat(columns)
      let height = proxy.size.height / CGFloat(rows)
      let gap = min(width, height) * 0.10
      Canvas { context, _ in
        for page in r.book.pages.indices {
          let column = r.arabic ? columns - 1 - page % columns : page % columns
          let rect = CGRect(
            x: CGFloat(column) * width, y: CGFloat(page / columns) * height, width: width,
            height: height)
          let cell = Path(roundedRect: rect.insetBy(dx: gap, dy: gap), cornerRadius: 2.5)
          context.fill(cell, with: .color(shade(r.history.seconds[page] ?? 0)))
          if page == selection {
            context.stroke(cell, with: .color(ink), lineWidth: 2)
          }
        }
      }.contentShape(Rectangle())
        .gesture(
          DragGesture(minimumDistance: 0).onChanged { drag in
            guard width > 0, height > 0,
              CGRect(origin: .zero, size: proxy.size).contains(drag.location)
            else { return }
            let column = Int(drag.location.x / width)
            let page =
              Int(drag.location.y / height) * columns + (r.arabic ? columns - 1 - column : column)
            if r.book.pages.indices.contains(page) { selection = page }
          })
    }.accessibilityElement(children: .ignore)
      .accessibilityIdentifier("pageChart")
      .accessibilityLabel(r.label("Time per page"))
      .accessibilityValue(r.pageName(selection) + ", " + selectedTime)
      .accessibilityAdjustableAction { direction in
        switch direction {
        case .increment: selection = min(selection + 1, r.book.pages.count - 1)
        case .decrement: selection = max(selection - 1, 0)
        @unknown default: break
        }
      }
  }
}
