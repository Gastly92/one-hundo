@testable import OneHundo
import SwiftData
import SwiftUI
import TestSupport
import XCTest

/// A picture of every screen (`ScreenID`) in
/// light mode, dark mode and large text,
/// compared with the committed images in
/// `__Snapshots__/`. A screen that looks
/// different fails until its images are
/// recorded again (see CLAUDE.md).
///
/// Run again in each translation before a
/// release (`run-tests.sh test screens`,
/// docs/RELEASE.md), light and large text
/// are drawn to look at, not compared or
/// committed.
///
/// Pictures are drawn in the app's window:
/// iOS 26's glass bars only show their real
/// colors there (offscreen, small titles
/// came out white on white).
@MainActor
final class SnapshotTests: XCTestCase {
  /// The fixed "now": noon, Jan 15 2026,
  /// UTC, so dates on screen never change.
  private static let now = Date(
    timeIntervalSince1970: 1_768_478_400
  )

  /// Every screen's store, kept for the
  /// whole run: SwiftUI keeps a drawn
  /// screen's @Query listening for saves,
  /// and one whose store was freed crashes
  /// on the next save (`StoreTests`).
  private static var stores: [ModelContainer]
    = []

  /// An iPhone 13-sized screen.
  private static let phone =
    SwiftUISnapshotLayout.device(
      config: .iPhone13
    )

  /// The same width, three times as tall:
  /// large text runs long, and a phone-sized
  /// picture cut off whatever scrolled past
  /// the bottom.
  private static let tall = {
    let base = ViewImageConfig.iPhone13
    let size = base.size.map {
      CGSize(
        width: $0.width,
        height: $0.height * 3
      )
    }
    return SwiftUISnapshotLayout.device(
      config: ViewImageConfig(
        safeArea: base.safeArea,
        size: size,
        traits: base.traits
      )
    )
  }()

  /// The iPhone Duo open (`Duo`), where
  /// wide layouts get checked; closed,
  /// it's about as wide as a phone.
  private static let duo =
    SwiftUISnapshotLayout.device(
      config: ViewImageConfig(
        safeArea: Duo.innerInsets,
        size: Duo.inner,
        traits: ViewImageConfig.iPhone13
          .traits
      )
    )

  /// Each look's name, traits and screen.
  /// 2x scale keeps the images small but
  /// readable.
  private static let looks = [
    ("light", traits(.light), phone),
    ("dark", traits(.dark), phone),
    (
      "large",
      traits(.light, large: true),
      tall
    ),
    ("duo", traits(.light), duo),
  ]

  /// The app's language in this run:
  /// English, or a translation when
  /// run-tests.sh draws the screens with
  /// the app launched in it.
  private static let language = Bundle.main
    .preferredLocalizations.first ?? "en"

  /// The looks drawn in another language,
  /// to see its text fit; the others only
  /// change colors and width.
  private static let translated: Set = [
    "light", "large",
  ]

  /// Where another language's pictures
  /// are saved (run-tests.sh sets it).
  private static let previews = ProcessInfo
    .processInfo
    .environment["SCREEN_PREVIEWS"]

  /// An image's name: "tabs-light", or
  /// "tabs-ko-light" in Korean.
  private static func name(
    _ screen: ScreenID,
    _ look: String
  ) -> String {
    let lang = language == "en"
      ? nil : language
    return [screen.rawValue, lang, look]
      .compactMap(\.self)
      .joined(separator: "-")
  }

  /// sRGB color: in the app's window images
  /// are otherwise wide color (Display P3),
  /// which compares unreliably once saved.
  /// The text size is always set: left
  /// unset, sizes scaled with text (like
  /// @ScaledMetric) drift from the standard
  /// size.
  private static func traits(
    _ style: UIUserInterfaceStyle,
    large: Bool = false
  ) -> UITraitCollection {
    UITraitCollection {
      $0.userInterfaceStyle = style
      $0.displayScale = 2
      $0.displayGamut = .SRGB
      $0.preferredContentSizeCategory = large
        ? .accessibilityExtraLarge : .large
    }
  }

  func testEveryScreen() throws {
    guard try SnapshotOS.matches() else {
      return
    }
    // Launched in a language the app
    // lacks, it falls back to English.
    let asked = Locale.preferredLanguages
      .first ?? "en"
    XCTAssert(
      asked.hasPrefix(Self.language),
      "The app has no \(asked) strings"
    )
    for screen in ScreenID.allCases {
      let view = try page(screen)
      for (look, traits, layout)
        in Self.looks
        where Self.language == "en"
          || Self.translated.contains(look) {
        draw(
          view,
          named: Self.name(screen, look),
          layout: layout,
          traits: traits
        )
      }
    }
  }

  /// Draws one look of a screen: compared
  /// with its committed image in English,
  /// or saved to `previews` in another
  /// language.
  private func draw<Page: View>(
    _ view: Page,
    named name: String,
    layout: SwiftUISnapshotLayout,
    traits: UITraitCollection
  ) {
    // Nearly every pixel must match: 0.01%
    // (~130 on a phone) may differ, as
    // runners now and then draw up to ~36
    // pixels a shade off. 1% (0.99) let a
    // changed date format pass.
    let image = Snapshotting<Page, UIImage>
      .image(
        drawHierarchyInKeyWindow: true,
        precision: 0.9999,
        perceptualPrecision: 0.98,
        layout: layout,
        traits: traits
      )
    let test = "testEveryScreen"
    guard Self.language != "en" else {
      assertSnapshot(
        of: view,
        as: image,
        named: name,
        testName: test
      )
      return
    }
    guard let folder = Self.previews else {
      XCTFail("No SCREEN_PREVIEWS folder")
      return
    }
    // Always saved; its "recorded" note
    // isn't a failure.
    _ = verifySnapshot(
      of: view,
      as: image,
      named: name,
      record: .all,
      snapshotDirectory: folder,
      testName: test
    )
  }

  /// The screen as `ScreenHost` shows it,
  /// with the sample challenges where it
  /// needs them, on the fixed day.
  private func page(
    _ screen: ScreenID
  ) throws -> some View {
    let store = try AppStore.open(
      inMemory: true
    )
    Self.stores.append(store)
    let seeded = AppLaunch.seededScreens
    if seeded.contains(screen) {
      let variant = AppLaunch.sample(
        for: screen
      )
      SampleData.insert(
        into: store.mainContext,
        now: Self.now,
        variant: variant
      )
    }
    // No animations (the goal's confetti
    // falls on appear), so every picture
    // shows where they end.
    return ScreenHost(screen: screen)
      .modelContainer(store)
      .environment(\.now, Self.now)
      .transaction { $0.animation = nil }
  }
}
