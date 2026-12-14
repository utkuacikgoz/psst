import UIKit
import XCTest
@testable import Psst

/// 4A (owner pick, 14 Dec 2026): the invite link as a QR code.
final class InviteQRTests: XCTestCase {
    func testQRIsMadeForAnInviteLink() throws {
        let link = try XCTUnwrap(URL(string: "https://psstapp.fun/invite/K7QX4MPA"))
        let image = try XCTUnwrap(InviteQR.image(for: link))
        // Square, one pixel per module: at least a version 1 code (21) plus the quiet zone on both sides.
        XCTAssertEqual(image.size.width, image.size.height)
        XCTAssertGreaterThanOrEqual(image.size.width, 21 + 2 * InviteQR.quietZone)
    }

    func testScanLineNamesYouOnlyWhenThereIsAName() {
        XCTAssertEqual(InviteQR.scanLine(name: "Kim"), "Point your camera here to psst with Kim")
        XCTAssertEqual(InviteQR.scanLine(name: "  Kim \n"), "Point your camera here to psst with Kim")
        XCTAssertEqual(InviteQR.scanLine(name: nil), "Point your camera here to psst")
        XCTAssertEqual(InviteQR.scanLine(name: "   "), "Point your camera here to psst")
    }
}
