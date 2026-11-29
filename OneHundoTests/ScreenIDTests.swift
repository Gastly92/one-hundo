@testable import OneHundo
import XCTest

final class ScreenIDTests: XCTestCase {
  /// Rows hold every screen once, in order,
  /// none longer than asked.
  func testRows() {
    let rows = ScreenID.rows(of: 10)
    XCTAssertEqual(
      rows.flatMap(\.self),
      ScreenID.allCases
    )
    XCTAssertTrue(
      rows.allSatisfy { $0.count <= 10 }
    )
    XCTAssertEqual(
      rows.first?.count,
      10
    )
  }
}
