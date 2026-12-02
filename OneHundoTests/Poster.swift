import SwiftUI

/// An App Store screenshot
/// (`AppStoreTests`): `caption` on the
/// icon's violet-to-blue gradient, over
/// `screen` in `phone`'s frame with a 9:41
/// status bar.
struct Poster: View {
  /// A phone's screen in points, its
  /// corners, and what's drawn over it.
  struct Phone {
    let size: CGSize
    let corners: RectangleCornerRadii
    var island = true
    /// The status and home bars (the Duo's
    /// outer screen has them down the
    /// side, which isn't drawn).
    var bars = true

    /// A 6.9-inch iPhone (e.g. 17 Pro Max).
    @MainActor
    static let proMax = Self(
      size: CGSize(width: 440, height: 956),
      corners: round(56)
    )

    /// The Duo open. Where its Dynamic
    /// Island sits isn't known, so none.
    @MainActor
    static let duo = Self(
      size: Duo.inner,
      corners: round(55),
      island: false
    )

    /// The Duo closed: square-ish corners
    /// on the hinge side (the simulator's
    /// profile).
    @MainActor
    static let duoOuter = Self(
      size: Duo.outer,
      corners: RectangleCornerRadii(
        topLeading: 8,
        bottomLeading: 8,
        bottomTrailing: 59,
        topTrailing: 59
      ),
      island: false,
      bars: false
    )

    private static func round(
      _ radius: CGFloat
    ) -> RectangleCornerRadii {
      RectangleCornerRadii(
        topLeading: radius,
        bottomLeading: radius,
        bottomTrailing: radius,
        topTrailing: radius
      )
    }

    /// The bezel's corners, `width` out.
    func around(
      _ width: CGFloat
    ) -> RectangleCornerRadii {
      RectangleCornerRadii(
        topLeading: corners.topLeading
          + width,
        bottomLeading: corners.bottomLeading
          + width,
        bottomTrailing:
          corners.bottomTrailing + width,
        topTrailing: corners.topTrailing
          + width
      )
    }
  }

  let caption: String
  /// The screen as drawn on `phone`.
  let screen: UIImage
  /// Dark mode: a white status bar and home
  /// bar.
  let dark: Bool
  let phone: Phone

  /// The bezel's width.
  private static let bezel: CGFloat = 14

  /// The phone's size on the poster.
  private static let scale = 0.76

  /// The icon's gradient (#8B2CF5 into
  /// #00B4F0), violet at the top so white
  /// text on it is easy to read.
  private static let gradient =
    LinearGradient(
      colors: [
        Color(
          red: 0.545,
          green: 0.173,
          blue: 0.961
        ),
        Color(
          red: 0,
          green: 0.706,
          blue: 0.941
        ),
      ],
      startPoint: .top,
      endPoint: .bottom
    )

  var body: some View {
    VStack(spacing: 0) {
      Text(caption)
        .font(.largeTitle.bold())
        .foregroundStyle(.white)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 32)
        .frame(maxHeight: .infinity)
      framed
        .scaleEffect(Self.scale)
        .frame(
          width: outside(phone.size.width),
          height: outside(phone.size.height)
        )
    }
    .padding(.bottom, 40)
    .frame(
      maxWidth: .infinity,
      maxHeight: .infinity
    )
    .background(Self.gradient)
    .ignoresSafeArea()
  }

  /// `length` with the bezel, on the
  /// poster.
  private func outside(
    _ length: CGFloat
  ) -> CGFloat {
    (length + 2 * Self.bezel) * Self.scale
  }

  /// The status and home bars' color.
  private var ink: Color {
    dark ? .white : .black
  }

  /// The screen at full size, with a status
  /// bar, home bar and black bezel, and a
  /// grey rim like the phone's metal edge
  /// (so it shows around a dark screen).
  private var framed: some View {
    let corners = phone.around(Self.bezel)
    let rim = UnevenRoundedRectangle(
      cornerRadii: corners
    )
    return Image(uiImage: screen)
      .resizable()
      .accessibilityLabel(caption)
      .frame(
        width: phone.size.width,
        height: phone.size.height
      )
      .overlay(alignment: .top) {
        if phone.bars {
          StatusBar(
            ink: ink,
            island: phone.island
          )
        }
      }
      .overlay(alignment: .bottom) {
        if phone.bars {
          Capsule()
            .fill(ink)
            .frame(width: 150, height: 5)
            .padding(.bottom, 8)
        }
      }
      .clipShape(
        UnevenRoundedRectangle(
          cornerRadii: phone.corners
        )
      )
      .padding(Self.bezel)
      .background(.black, in: rim)
      .overlay {
        // Circular, as the rim has always
        // been drawn.
        UnevenRoundedRectangle(
          cornerRadii: corners,
          style: .circular
        )
        .strokeBorder(
          Color(white: 0.5),
          lineWidth: 4
        )
      }
  }
}

/// A tidy status bar, as in Apple's own
/// pictures: 9:41, full signal and battery,
/// either side of the Dynamic Island (if
/// `island`).
private struct StatusBar: View {
  let ink: Color
  let island: Bool

  private static let icons = [
    "cellularbars",
    "wifi",
    "battery.100percent",
  ]

  var body: some View {
    HStack(spacing: 0) {
      Text(verbatim: "9:41")
        .frame(maxWidth: .infinity)
      Capsule()
        .fill(island ? Color.black : .clear)
        .frame(width: 126, height: 37)
      HStack(spacing: 6) {
        ForEach(Self.icons, id: \.self) {
          Image(systemName: $0)
            .accessibilityHidden(true)
        }
      }
      .frame(maxWidth: .infinity)
    }
    .font(.body.weight(.semibold))
    .foregroundStyle(ink)
    .padding(.top, 11)
  }
}
