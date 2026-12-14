import CoreGraphics
import XCTest
@testable import Psst

/// 2A / 3B (owner picks, 14 Dec 2026): doodle stamps become ordinary strokes, so they
/// must pass the same limits as `private.valid_doodle` (≤ 60 strokes, ≤ 2,000 points,
/// no empty stroke, every coordinate in 0...1).
final class DoodleStampTests: XCTestCase {
    private func points(_ strokes: DoodleStrokes) -> [[Double]] { strokes.flatMap { $0 } }

    private func assertValidDoodle(_ strokes: DoodleStrokes, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertFalse(strokes.isEmpty, file: file, line: line)
        XCTAssertLessThanOrEqual(strokes.count, Doodle.maxStrokes, file: file, line: line)
        XCTAssertLessThanOrEqual(points(strokes).count, Doodle.maxPoints, file: file, line: line)
        for stroke in strokes { XCTAssertFalse(stroke.isEmpty, file: file, line: line) }
        for point in points(strokes) {
            XCTAssertEqual(point.count, 2, file: file, line: line)
            for value in point {
                XCTAssertTrue((0...1).contains(value), "\(value) is off the pad", file: file, line: line)
                XCTAssertEqual(value, (value * 1000).rounded() / 1000, accuracy: 1e-12, file: file, line: line)
            }
        }
    }

    func testSixStampsInTheApprovedOrder() {
        XCTAssertEqual(DoodleStamp.allCases.map(\.name), ["Heart", "Star", "Snowflake", "Smile", "Flower", "Sparkle"])
    }

    func testHeartAndStarAreFreeTheRestNeedPsstPlus() {
        XCTAssertEqual(DoodleStamp.allCases.filter(\.isFree), [.heart, .star])
    }

    func testEveryStampIsAValidDoodleWithRoomToSpare() {
        for stamp in DoodleStamp.allCases {
            let strokes = stamp.strokes(at: CGPoint(x: 0.5, y: 0.5))
            assertValidDoodle(strokes)
            XCTAssertEqual(strokes.count, stamp.strokeCount, stamp.name)
            XCTAssertEqual(points(strokes).count, stamp.pointCount, stamp.name)
            // A stamp is a small part of the ink: at least ten of any fit in one doodle.
            XCTAssertLessThanOrEqual(stamp.pointCount * 10, Doodle.maxPoints, stamp.name)
            XCTAssertGreaterThanOrEqual(stamp.pointCount, 2, stamp.name)
        }
    }

    func testAllSixTogetherStayWithinTheServerLimits() {
        let all = DoodleStamp.allCases.flatMap { $0.strokes(at: CGPoint(x: 0.5, y: 0.5)) }
        assertValidDoodle(all)
    }

    func testStampsInTheCornersStayWholeOnThePad() {
        let corners = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: -0.5, y: 2), CGPoint(x: 1, y: 0)]
        for stamp in DoodleStamp.allCases {
            let centred = stamp.strokes(at: CGPoint(x: 0.5, y: 0.5))
            for corner in corners {
                let placed = stamp.strokes(at: corner)
                assertValidDoodle(placed)
                // Moved in, not squashed: the same shape as in the middle.
                let width = { (s: DoodleStrokes) -> Double in
                    let xs = s.flatMap { $0 }.map { $0[0] }
                    return (xs.max() ?? 0) - (xs.min() ?? 0)
                }
                XCTAssertEqual(width(placed), width(centred), accuracy: 0.003, stamp.name)
            }
        }
    }

    func testStampScalesAndCentresOnTheTap() {
        // The snowflake's upright line runs from 12 to 88 in the 100-point box.
        let line = DoodleStamp.snowflake.strokes(at: CGPoint(x: 0.4, y: 0.6), size: 0.3)[0]
        XCTAssertEqual(line[0][0], 0.4, accuracy: 0.0005)
        XCTAssertEqual(line[0][1], 0.6 - 0.38 * 0.3, accuracy: 0.0005)
        XCTAssertEqual(line[1][1], 0.6 + 0.38 * 0.3, accuracy: 0.0005)

        let small = DoodleStamp.snowflake.strokes(at: CGPoint(x: 0.5, y: 0.5), size: 0.1)[0]
        XCTAssertEqual(small[1][1] - small[0][1], 0.076, accuracy: 0.0005)
    }

    func testTapNearTheEdgeMovesTheStampIn() {
        let size = DoodleStamp.placedSize
        let line = DoodleStamp.snowflake.strokes(at: CGPoint(x: 0, y: 1))[0]
        XCTAssertEqual(line[0][0], size / 2, accuracy: 0.0005)
        XCTAssertEqual(line[1][1], 1 - size / 2 + 0.38 * size, accuracy: 0.0005)
    }

    func testButtonGlyphFillsTheUnitSquare() {
        for stamp in DoodleStamp.allCases {
            for value in stamp.unitStrokes.flatMap({ $0 }).flatMap({ $0 }) {
                XCTAssertTrue((0...1).contains(value), stamp.name)
            }
        }
    }

    func testStampRespectsTheInkLimit() {
        let heart = DoodleStamp.heart
        XCTAssertTrue(heart.fits(on: []))
        // Points: just room, then one too many.
        let room = Doodle.maxPoints - heart.pointCount
        XCTAssertTrue(heart.fits(on: [Array(repeating: [0.5, 0.5], count: room)]))
        XCTAssertFalse(heart.fits(on: [Array(repeating: [0.5, 0.5], count: room + 1)]))
        // Strokes: the flower's five need five free strokes.
        let flower = DoodleStamp.flower
        let dots = { (n: Int) in DoodleStrokes(repeating: [[0.5, 0.5]], count: n) }
        XCTAssertTrue(flower.fits(on: dots(Doodle.maxStrokes - flower.strokeCount)))
        XCTAssertFalse(flower.fits(on: dots(Doodle.maxStrokes - flower.strokeCount + 1)))
    }

    func testStampingUntilFullNeverPassesTheLimits() {
        var strokes: DoodleStrokes = []
        var placed = 0
        while true {
            let next = DoodleStamp.allCases[placed % DoodleStamp.allCases.count]
            guard next.fits(on: strokes) else { break }
            strokes += next.strokes(at: CGPoint(x: 0.3, y: 0.7))
            placed += 1
        }
        XCTAssertGreaterThan(placed, 10)
        assertValidDoodle(strokes)
    }
}
