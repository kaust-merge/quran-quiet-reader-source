import SwiftUI

@main struct QuranApp: App {
  @State private var reader = Reader()
  var body: some Scene {
    WindowGroup {
      ReadingView(r: reader)
        .environment(
          \.locale,
          reader.language == .automatic
            ? .autoupdatingCurrent : Locale(identifier: reader.language.rawValue)
        )
        .environment(\.layoutDirection, reader.arabic ? .rightToLeft : .leftToRight)
        .preferredColorScheme(reader.paper.scheme)
        .tint(reader.paper.accent)
    }
  }
}

struct ReadingView: View {
  @Bindable var r: Reader
  private struct Translation: Identifiable { let id: Int }
  @State private var translation: Translation?
  @Environment(\.scenePhase) private var scenePhase
  @AppStorage("seenHint") var seenHint = false
  var body: some View {
    VStack(spacing: 0) {
      if !r.fullScreen {
        HStack {
          circle("chevron.down", r.label("Surahs"), .chapters)
          Button {
            r.sheet = .chapters
          } label: {
            Text(r.selectedVerse.map(r.title) ?? r.pageHeading)
              .font(.headline).lineLimit(2).minimumScaleFactor(0.75)
              .multilineTextAlignment(.center).frame(maxWidth: .infinity, minHeight: 44)
          }
          circle("ellipsis", r.label("Appearance"), .settings)
        }.padding(.horizontal, 16).padding(.vertical, 6)
      }
      VerseView(
        reader: r, page: r.page, size: r.size, fitPage: r.fitPage, paper: r.paper, marks: r.marks,
        numerals: r.numerals,
        fullScreen: r.fullScreen, selection: r.selectedVerse, position: r.position
      )
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .overlay(alignment: .bottom) {
        BookmarkNotice(r: r)
      }
      if !r.fullScreen {
        if let verse = r.selectedVerse {
          let saved = r.marks.contains(verse)
          HStack(spacing: 8) {
            Button {
              r.toggle(verse)
            } label: {
              Label(
                saved
                  ? r.label("Remove bookmark")
                  : r.label("Add bookmark"),
                systemImage: saved ? "bookmark.slash" : "bookmark"
              )
              .frame(maxWidth: .infinity, minHeight: 44)
              .background(r.paper.accent, in: Capsule())
              .foregroundStyle(Color(r.paper.color))
            }.keyboardShortcut(.defaultAction).accessibilitySortPriority(2)
            Button {
              translation = Translation(id: verse)
            } label: {
              Label(r.label("Translation"), systemImage: "character.book.closed")
                .frame(maxWidth: .infinity, minHeight: 44)
                .overlay(Capsule().stroke(r.paper.accent.opacity(0.35)))
                .foregroundStyle(r.paper.accent)
            }
            Button {
              r.selectedVerse = nil
            } label: {
              Image(systemName: "xmark").frame(width: 44, height: 44).background(
                .primary.opacity(0.06), in: Circle())
            }.accessibilityLabel(r.label("Cancel"))
          }.font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
            .padding(.horizontal, 12).padding(.vertical, 4)
        } else {
          if !seenHint && r.marks.isEmpty {
            Button {
              seenHint = true
            } label: {
              HStack {
                Text(
                  r.label("Tap a verse to bookmark or translate"))
                Image(systemName: "xmark").font(.caption)
              }
              .font(.footnote).padding(10)
            }.foregroundStyle(Color(r.paper.ink).opacity(0.78))
          }
          HStack(spacing: 4) {
            arrow(1)
            Spacer(minLength: 0)
            Button(action: r.enterFullScreen) {
              Image(systemName: "arrow.up.left.and.arrow.down.right").font(
                .system(size: 17, weight: .medium)
              )
              .frame(width: 44, height: 44)
              .background(.primary.opacity(0.06), in: Circle())
            }.accessibilityLabel(r.label("Full screen"))
            Button {
              r.sheet = .chapters
            } label: {
              VStack(spacing: 1) {
                Text(
                  r.label("Page")
                    + " \(r.numerals.format(r.page+1)) / \(r.numerals.format(r.book.pages.count))"
                ).font(.subheadline.monospacedDigit()).lineLimit(1).minimumScaleFactor(0.75)
                  .padding(
                    .horizontal, 4
                  )
                if r.parts > 1 {
                  Text(
                    r.label("Part") + " " + r.numerals.format(r.part + 1) + " / "
                      + r.numerals.format(r.parts)
                  )
                  .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                }
              }.frame(minHeight: 44)
            }
            circle(
              r.marks.contains(where: r.book.range(r.page).contains) ? "bookmark.fill" : "bookmark",
              r.label("Bookmarks"), .marks)
            Spacer(minLength: 0)
            arrow(-1)
          }.padding(.horizontal, 16).padding(.vertical, 4)
            .environment(\.layoutDirection, .leftToRight)
        }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .foregroundStyle(Color(r.paper.ink))
    .statusBarHidden(r.fullScreen)
    .persistentSystemOverlays(r.fullScreen ? .hidden : .automatic)
    .background(
      Color(r.paper.color).ignoresSafeArea().onTapGesture {
        if r.fullScreen { r.fullScreen = false }
      }
    )
    .sheet(item: $translation) { selection in
      VStack(spacing: 16) {
        HStack {
          Text(r.title(selection.id)).font(.headline)
          Spacer()
          Button {
            translation = nil
          } label: {
            Image(systemName: "xmark.circle.fill").font(.title2).frame(width: 44, height: 44)
          }.accessibilityLabel(r.label("Close"))
        }
        Picker(r.label("Translation language"), selection: $r.englishTranslation) {
          Text("Français").tag(false)
          Text("English").tag(true)
        }.pickerStyle(.segmented)
        ScrollView {
          Text(r.englishTranslation ? r.book.english[selection.id] : r.book.french[selection.id])
            .font(.system(size: max(18, r.size * 0.8), design: .serif))
            .lineSpacing(6).frame(maxWidth: .infinity, alignment: .leading)
            .textSelection(.enabled).accessibilityIdentifier(
              r.englishTranslation ? "englishVerse" : "frenchVerse")
        }.id(r.englishTranslation).environment(\.layoutDirection, .leftToRight)
        Text(r.englishTranslation ? "Saheeh International" : "Muhammad Hamidullah").font(.footnote)
          .foregroundStyle(.secondary)
      }.padding(22)
        .paperAppearance(r.paper)
        .presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
    }
    .sheet(item: $r.sheet) { panel in
      Library(r: r, panel: panel)
        .paperAppearance(r.paper)
        .presentationDragIndicator(.visible)
        .environment(\.layoutDirection, r.arabic ? .rightToLeft : .leftToRight)
    }
    .onChange(of: scenePhase == .active && r.sheet == nil && translation == nil, initial: true) {
      _, active in
      r.reading(active)
    }
    .onDisappear { r.reading(false) }
    .task {
      while !Task.isCancelled {
        do { try await Task.sleep(for: .seconds(15)) } catch { return }
        r.recordTime()
      }
    }
    .onChange(of: r.marks) { seenHint = true }
  }

  func circle(_ icon: String, _ name: String, _ panel: Panel) -> some View {
    Button {
      r.sheet = panel
    } label: {
      Image(systemName: icon).font(.system(size: 19, weight: .medium)).frame(width: 44, height: 44)
        .background(.white.opacity(r.paper == .night ? 0.08 : 0.4), in: Circle())
        .overlay(Circle().stroke(.primary.opacity(0.13), lineWidth: 0.7))
    }.accessibilityLabel(name)
  }
  func arrow(_ step: Int) -> some View {
    Button {
      r.turn?(step)
    } label: {
      Image(systemName: step == 1 ? "chevron.left" : "chevron.right").frame(width: 44, height: 44)
    }.disabled(!r.canTurn(step))
      .opacity(r.canTurn(step) ? 1 : 0.2)
      .accessibilityLabel(
        step == 1
          ? r.label("Next page") : r.label("Previous page"))
  }
}

struct BookmarkNotice: View {
  let r: Reader
  var body: some View {
    if let message = r.toast {
      HStack(spacing: 14) {
        Text(message).font(.callout.weight(.medium))
        Button(r.label("Undo"), action: r.undoBookmark)
          .font(.callout.bold()).foregroundStyle(r.paper.accent).frame(minHeight: 44)
      }.padding(.horizontal, 18).background(.regularMaterial, in: Capsule())
        .padding(.bottom, 6)
    }
  }
}

extension View {
  // A presented sheet can retain its initial system appearance when the reader changes theme.
  fileprivate func paperAppearance(_ paper: Paper) -> some View {
    self
      .foregroundStyle(Color(paper.ink))
      .tint(paper.accent)
      .environment(\.colorScheme, paper.scheme)
      .preferredColorScheme(paper.scheme)
      .presentationBackground(Color(paper.color))
  }
}
