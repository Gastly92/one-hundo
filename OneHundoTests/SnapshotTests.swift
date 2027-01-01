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
/// recorded again (see AGENTS.md).
///
/// The template's CI runs it again in each
/// translation, recording, to draw the
/// screens to look over (docs/RELEASE.md);
/// those are not compared or committed.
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
    for screen in ScreenID.allCases {
      let view = try page(screen)
      let id = screen.rawValue
      for (look, traits, layout)
        in Self.looks {
        draw(
          view,
          named: "\(id)-\(look)",
          layout: layout,
          traits: traits
        )
      }
    }
  }

  /// Draws one look of a screen and
  /// compares it with its committed image.
  /// In another language the template's CI
  /// records them instead, to look over
  /// (`screens.sh`); nothing here is for it.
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
    assertSnapshot(
      of: view,
      as: image,
      named: name,
      testName: "testEveryScreen"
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
