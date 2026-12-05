@testable import OneHundo
import SwiftData
import SwiftUI
import TestSupport
import XCTest

/// The App Store screenshots: seven
/// screens (one in dark mode) on a 6.9-inch
/// iPhone, saved at the large and medium
/// sizes, and on the iPhone Duo's inner and
/// outer screens (`devices`), with a month
/// of sample training (`Showcase`).
/// Recorded and compared like
/// `SnapshotTests`; the images
/// in `__Snapshots__/AppStoreTests/` are the
/// ones to upload (docs/APPSTORE.md).
@MainActor
final class AppStoreTests: XCTestCase {
  /// Noon, Jan 28 2026, UTC: late in the
  /// month, so the calendar is full.
  private static let now = Date(
    timeIntervalSince1970: 1_769_601_600
  )

  /// Kept for the whole run (see
  /// `SnapshotTests.stores`).
  private static var stores: [ModelContainer]
    = []

  /// One screenshot: its file name, caption,
  /// screen and light or dark mode.
  private struct Shot {
    let name: String
    let caption: String
    let screen: ScreenID
    var style = UIUserInterfaceStyle.light
    /// The screen on the Duo's outer
    /// screen, if another: there, iOS puts
    /// the tab bar down the side, and ours
    /// would cover the list's last card.
    var closed: ScreenID?
  }

  /// A screenshot and its screen's view.
  private struct Page {
    let shot: Shot
    let view: AnyView
  }

  /// The screenshots, in the listing's
  /// order. Search results show the first
  /// three, so they show three different
  /// things: progress, the habit, variety.
  private static let shots = [
    Shot(
      name: "1-challenge",
      caption: "One more than last time",
      screen: .challengeDetail
    ),
    Shot(
      name: "2-calendar",
      caption: "Every day you trained",
      screen: .calendar
    ),
    Shot(
      name: "3-list",
      caption:
        "Get to 100,\none day at a time",
      screen: .tabs,
      closed: .challengeList
    ),
    Shot(
      name: "4-plan",
      caption: "Set your goal and pace",
      screen: .enrollGoal
    ),
    Shot(
      name: "5-log",
      caption: "Log what you actually did",
      screen: .logAttempt
    ),
    Shot(
      name: "6-goal",
      caption: "Reach 100, then aim higher",
      screen: .goalReached
    ),
    Shot(
      name: "7-dark",
      caption: "Light or dark, your choice",
      screen: .challengeDetail,
      style: .dark
    ),
  ]

  /// `style`, standard text, 3x, sRGB.
  private static func traits(
    _ style: UIUserInterfaceStyle
  ) -> UITraitCollection {
    UITraitCollection {
      $0.userInterfaceStyle = style
      $0.displayScale = 3
      $0.displayGamut = .SRGB
      $0.preferredContentSizeCategory =
        .large
    }
  }

  /// `device`'s screen with its safe area,
  /// drawn in the app's window like the
  /// snapshots, compared as strictly.
  private static func screen(
    _ style: UIUserInterfaceStyle,
    on device: Device
  ) -> Snapshotting<AnyView, UIImage> {
    let look = traits(style)
    return .image(
      drawHierarchyInKeyWindow: true,
      precision: 0.9999,
      perceptualPrecision: 0.98,
      layout: .device(
        config: ViewImageConfig(
          safeArea: device.insets,
          size: device.phone.size,
          traits: look
        )
      ),
      traits: look
    )
  }

  /// Draws the screen on `device`, then the
  /// `Poster` around it, at `output`'s size
  /// (the medium iPhone one scaled down
  /// from the large; their shapes differ by
  /// 0.07%; the Duo's are 3x their points),
  /// saved without an alpha channel (App
  /// Store Connect turns those down).
  private static func poster(
    _ output: Output,
    on device: Device
  ) -> Snapshotting<Page, UIImage> {
    Snapshotting(
      pathExtension: "png",
      diffing: screen(.light, on: device)
        .diffing
    ) { page in
      let shot = page.shot
      return screen(shot.style, on: device)
        .snapshot(page.view)
        .map {
          opaque(
            frame(
              $0,
              for: shot,
              on: device.phone
            ),
            pixels: output.pixels
          )
        }
    }
  }

  /// `image` in `shot`'s `Poster`, drawn off
  /// screen by SwiftUI (it's only shapes,
  /// text and the picture, so it comes out
  /// the same every time; a second pass in
  /// the window sometimes caught the screen
  /// before the poster appeared).
  private static func frame(
    _ image: UIImage,
    for shot: Shot,
    on phone: Poster.Phone
  ) -> UIImage {
    let dark = shot.style == .dark
    let framed = Poster(
      caption: shot.caption,
      screen: image,
      dark: dark,
      phone: phone
    )
    .frame(
      width: phone.size.width,
      height: phone.size.height
    )
    .environment(\.colorScheme, .light)
    .environment(\.dynamicTypeSize, .large)
    let renderer = ImageRenderer(
      content: framed
    )
    renderer.scale = 3
    renderer.isOpaque = true
    return renderer.uiImage ?? image
  }

  func testScreenshots() throws {
    guard try SnapshotOS.matches() else {
      return
    }
    try warmUp()
    for shot in Self.shots {
      let open = try page(shot.screen)
      for device in Self.devices {
        let page = Page(
          shot: shot,
          view: try view(
            shot,
            on: device,
            open: open
          )
        )
        for output in device.outputs {
          try save(page, output, on: device)
        }
      }
    }
  }

  /// The screen as `ScreenHost` shows it,
  /// with the showcase data, on the fixed
  /// day.
  private func page(
    _ screen: ScreenID
  ) throws -> AnyView {
    let store = try AppStore.open(
      inMemory: true
    )
    Self.stores.append(store)
    Showcase.insert(
      into: store.mainContext,
      now: Self.now
    )
    let host = ScreenHost(screen: screen)
      .modelContainer(store)
      .environment(\.now, Self.now)
      .transaction { $0.animation = nil }
    return AnyView(host)
  }

  /// The saved image is what App Store
  /// Connect takes: `pixels`' size, 8-bit
  /// RGB (read from the PNG's header).
  private func check(
    _ name: String,
    _ pixels: (width: Int, height: Int)
  ) throws {
    let file = URL(filePath: #filePath)
      .deletingLastPathComponent()
      .appending(path: "__Snapshots__")
      .appending(path: "AppStoreTests")
      .appending(
        path: "testScreenshots.\(name).png"
      )
    let data = try Data(contentsOf: file)
    let head = [UInt8](data.prefix(26))
    guard head.count == 26 else {
      XCTFail("\(name): not a PNG")
      return
    }
    func number(at start: Int) -> Int {
      head[start..<start + 4].reduce(0) {
        $0 << 8 | Int($1)
      }
    }
    let width = number(at: 16)
    let height = number(at: 20)
    XCTAssertEqual(width, pixels.width, name)
    XCTAssertEqual(
      height,
      pixels.height,
      name
    )
    // 8 bits a channel; color type 2 is RGB
    // (6 would be RGB with alpha).
    XCTAssertEqual(head[24], 8, name)
    XCTAssertEqual(head[25], 2, name)
  }

  /// `image` drawn again at `pixels`' size
  /// with no alpha channel (and so saved
  /// without one).
  nonisolated private static func opaque(
    _ image: UIImage,
    pixels: (width: Int, height: Int)
  ) -> UIImage {
    guard let source = image.cgImage,
      let space = source.colorSpace,
      let context = CGContext(
        data: nil,
        width: pixels.width,
        height: pixels.height,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: space,
        bitmapInfo: CGImageAlphaInfo
          .noneSkipLast.rawValue
      )
    else { return image }
    let rect = CGRect(
      x: 0,
      y: 0,
      width: pixels.width,
      height: pixels.height
    )
    context.interpolationQuality = .high
    context.draw(source, in: rect)
    guard let drawn = context.makeImage()
    else { return image }
    return UIImage(
      cgImage: drawn,
      scale: image.scale,
      orientation: .up
    )
  }
}

extension AppStoreTests {
  /// `shot`'s view on `device`: `open`
  /// unless it shows another screen there.
  private func view(
    _ shot: Shot,
    on device: Device,
    open: AnyView
  ) throws -> AnyView {
    guard device.closed,
      let screen = shot.closed
    else { return open }
    return try page(screen)
  }

  /// Compares (or records) `page` on
  /// `device` at `output`'s size, and
  /// checks the file App Store Connect
  /// gets.
  private func save(
    _ page: Page,
    _ output: Output,
    on device: Device
  ) throws {
    let name = page.shot.name + output.suffix
    // Named for the test, not this helper
    // (the library's default), as the
    // files always were.
    assertSnapshot(
      of: page,
      as: Self.poster(output, on: device),
      named: name,
      testName: "testScreenshots"
    )
    try check(name, output.pixels)
  }

  /// Draws the first screenshot once and
  /// throws it away. The first poster
  /// (`ImageRenderer`) on CI's GPU-less
  /// runners builds its shaders (over a
  /// second) and sometimes timed out,
  /// coming out all black. It checks
  /// nothing: `assertSnapshot` does.
  private func warmUp() throws {
    let shot = Self.shots[0]
    let first = Page(
      shot: shot,
      view: try page(shot.screen)
    )
    let drawn = XCTestExpectation()
    let device = Self.devices[0]
    let draw = Self.poster(
      device.outputs[0],
      on: device
    ).snapshot
    draw(first).run { _ in drawn.fulfill() }
    _ = XCTWaiter()
      .wait(for: [drawn], timeout: 5)
  }
}
