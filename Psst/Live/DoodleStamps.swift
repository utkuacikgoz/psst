import SwiftUI

/// 2A (owner pick, 14 Dec 2026): ready-made shapes above SEND on the doodle pad. Tap one,
/// then tap the pad to place it. A placed stamp becomes ordinary strokes in the doodle, so
/// the doodle format, the server's `private.valid_doodle` check and the widget don't change.
/// 3B (owner pick, 14 Dec 2026): heart and star are free; the other four come with Psst+.
enum DoodleStamp: String, CaseIterable, Identifiable {
    case heart, star, snowflake, smile, flower, sparkle

    var id: String { rawValue }

    var name: String {
        switch self {
        case .heart: return String(localized: "Heart")
        case .star: return String(localized: "Star")
        case .snowflake: return String(localized: "Snowflake")
        case .smile: return String(localized: "Smile")
        case .flower: return String(localized: "Flower")
        case .sparkle: return String(localized: "Sparkle")
        }
    }

    /// 3B: heart and star for everyone, the rest with Psst+.
    var isFree: Bool { self == .heart || self == .star }

    /// A placed stamp's side, as a fraction of the pad.
    static let placedSize = 0.3

    /// The shape in the approved mock's 100 × 100 box (the preview's `stamp()` SVG paths),
    /// curves and circles sampled into straight segments.
    var outline: [[CGPoint]] { Self.outlines[self] ?? [] }

    var strokeCount: Int { outline.count }
    var pointCount: Int { outline.reduce(0) { $0 + $1.count } }

    /// The shape in a 0...1 square, for the stamp buttons.
    var unitStrokes: DoodleStrokes {
        outline.map { stroke in stroke.map { [Double($0.x) / 100, Double($0.y) / 100] } }
    }

    /// The strokes for a stamp centred on `center` (0...1 on the pad) and `size` wide. Near
    /// an edge it moves in so it stays whole; points are rounded to 3 decimals like drawn ones.
    func strokes(at center: CGPoint, size: Double = DoodleStamp.placedSize) -> DoodleStrokes {
        let size = min(max(size, 0), 1)
        let half = size / 2
        let cx = min(max(Double(center.x), half), 1 - half)
        let cy = min(max(Double(center.y), half), 1 - half)
        return outline.map { stroke in
            stroke.map { point in
                [Self.unit(cx + (Double(point.x) - 50) / 100 * size),
                 Self.unit(cy + (Double(point.y) - 50) / 100 * size)]
            }
        }
    }

    /// Whether the stamp still fits the ink limit (`Doodle.maxStrokes`, `Doodle.maxPoints`,
    /// the same as the server's) on top of what's drawn.
    func fits(on strokes: DoodleStrokes) -> Bool {
        let points = strokes.reduce(0) { $0 + $1.count }
        return strokes.count + strokeCount <= Doodle.maxStrokes && points + pointCount <= Doodle.maxPoints
    }

    private static func unit(_ value: Double) -> Double {
        (min(max(value, 0), 1) * 1000).rounded() / 1000
    }

    // MARK: - Geometry

    private static let outlines: [DoodleStamp: [[CGPoint]]] =
        Dictionary(uniqueKeysWithValues: allCases.map { ($0, $0.makeOutline()) })

    private func makeOutline() -> [[CGPoint]] {
        typealias P = CGPoint
        switch self {
        case .heart:
            // M50 82 C 20 62, 8 44, 20 28 C 30 15, 46 20, 50 33 C 54 20, 70 15, 80 28 C 92 44, 80 62, 50 82
            var points = [P(x: 50, y: 82)]
            points += Self.cubic(P(x: 50, y: 82), P(x: 20, y: 62), P(x: 8, y: 44), P(x: 20, y: 28), steps: 10)
            points += Self.cubic(P(x: 20, y: 28), P(x: 30, y: 15), P(x: 46, y: 20), P(x: 50, y: 33), steps: 8)
            points += Self.cubic(P(x: 50, y: 33), P(x: 54, y: 20), P(x: 70, y: 15), P(x: 80, y: 28), steps: 8)
            points += Self.cubic(P(x: 80, y: 28), P(x: 92, y: 44), P(x: 80, y: 62), P(x: 50, y: 82), steps: 10)
            return [points]
        case .star:
            // M50 12 L61 38 L89 40 L67 58 L74 86 L50 71 L26 86 L33 58 L11 40 L39 38 Z
            let corners: [(CGFloat, CGFloat)] = [(50, 12), (61, 38), (89, 40), (67, 58), (74, 86),
                                                 (50, 71), (26, 86), (33, 58), (11, 40), (39, 38), (50, 12)]
            return [corners.map { P(x: $0.0, y: $0.1) }]
        case .snowflake:
            // M50 12 V88 M17 31 L83 69 M17 69 L83 31
            return [[P(x: 50, y: 12), P(x: 50, y: 88)],
                    [P(x: 17, y: 31), P(x: 83, y: 69)],
                    [P(x: 17, y: 69), P(x: 83, y: 31)]]
        case .smile:
            // circle 50,50 r36; M36 58 Q50 70 64 58; M38 40 L38 42 M62 40 L62 42
            let mouth = [P(x: 36, y: 58)] + Self.quad(P(x: 36, y: 58), P(x: 50, y: 70), P(x: 64, y: 58), steps: 8)
            return [Self.circle(P(x: 50, y: 50), radius: 36, steps: 32),
                    mouth,
                    [P(x: 38, y: 40), P(x: 38, y: 42)],
                    [P(x: 62, y: 40), P(x: 62, y: 42)]]
        case .flower:
            // circle 50,50 r10; petals r14 at 50,24 · 50,76 · 24,50 · 76,50
            return [Self.circle(P(x: 50, y: 50), radius: 10, steps: 16),
                    Self.circle(P(x: 50, y: 24), radius: 14, steps: 20),
                    Self.circle(P(x: 50, y: 76), radius: 14, steps: 20),
                    Self.circle(P(x: 24, y: 50), radius: 14, steps: 20),
                    Self.circle(P(x: 76, y: 50), radius: 14, steps: 20)]
        case .sparkle:
            // M50 14 Q54 46 86 50 Q54 54 50 86 Q46 54 14 50 Q46 46 50 14 Z
            var points = [P(x: 50, y: 14)]
            points += Self.quad(P(x: 50, y: 14), P(x: 54, y: 46), P(x: 86, y: 50), steps: 8)
            points += Self.quad(P(x: 86, y: 50), P(x: 54, y: 54), P(x: 50, y: 86), steps: 8)
            points += Self.quad(P(x: 50, y: 86), P(x: 46, y: 54), P(x: 14, y: 50), steps: 8)
            points += Self.quad(P(x: 14, y: 50), P(x: 46, y: 46), P(x: 50, y: 14), steps: 8)
            return [points]
        }
    }

    /// Points along a cubic Bézier after its start, ending on `p3`.
    private static func cubic(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint, steps: Int) -> [CGPoint] {
        (1...steps).map { step in
            let t = CGFloat(step) / CGFloat(steps), u = 1 - t
            let a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t
            return CGPoint(x: a * p0.x + b * p1.x + c * p2.x + d * p3.x,
                           y: a * p0.y + b * p1.y + c * p2.y + d * p3.y)
        }
    }

    /// Points along a quadratic Bézier after its start, ending on `p2`.
    private static func quad(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, steps: Int) -> [CGPoint] {
        (1...steps).map { step in
            let t = CGFloat(step) / CGFloat(steps), u = 1 - t
            // Weights first: one long mixed-literal expression is too slow to type-check
            // on slower Macs (Intel CI runners time out on it).
            let a: CGFloat = u * u, b: CGFloat = 2 * u * t, c: CGFloat = t * t
            let x: CGFloat = a * p0.x + b * p1.x + c * p2.x
            let y: CGFloat = a * p0.y + b * p1.y + c * p2.y
            return CGPoint(x: x, y: y)
        }
    }

    /// A closed circle from the top, clockwise: `steps + 1` points, the last back at the start.
    private static func circle(_ center: CGPoint, radius: CGFloat, steps: Int) -> [CGPoint] {
        (0...steps).map { step in
            let angle = -CGFloat.pi / 2 + 2 * CGFloat.pi * CGFloat(step % steps) / CGFloat(steps)
            return CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
        }
    }
}

/// 2A: the row of six stamps above SEND. Scrolls sideways when it doesn't fit (largest
/// text sizes); every stamp is a 44 pt or larger target.
struct DoodleStampRow: View {
    @Binding var selected: DoodleStamp?
    /// Psst+ (3B): without it the four extra stamps show a lock and open Psst+.
    let unlocked: Bool
    /// The pad's colour, for the selected stamp's glyph.
    let color: Color
    let openPlus: (DoodleStamp) -> Void
    /// VoiceOver: places the stamp in the middle of the pad, no aiming needed.
    let placeInCentre: (DoodleStamp) -> Void

    @ScaledMetric(relativeTo: .body) private var scaledSide: CGFloat = 44

    private var side: CGFloat { min(max(scaledSide, Tokens.minTouch), 64) }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            row
            ScrollView(.horizontal, showsIndicators: false) { row }
        }
    }

    private var row: some View {
        HStack(spacing: Tokens.Space.s) {
            ForEach(DoodleStamp.allCases) { stamp in
                stampButton(stamp)
            }
        }
    }

    private func isLocked(_ stamp: DoodleStamp) -> Bool { !unlocked && !stamp.isFree }

    private func tap(_ stamp: DoodleStamp) {
        if isLocked(stamp) {
            openPlus(stamp)
        } else {
            // Tapping the selected stamp again goes back to drawing.
            selected = selected == stamp ? nil : stamp
        }
    }

    private func hint(for stamp: DoodleStamp) -> String {
        if isLocked(stamp) { return String(localized: "Comes with Psst+.") }
        if selected == stamp { return String(localized: "Tap the drawing to place it. Activate again to go back to drawing.") }
        return String(localized: "Then tap the drawing to place it.")
    }

    private func stampButton(_ stamp: DoodleStamp) -> some View {
        let locked = isLocked(stamp)
        return Button { tap(stamp) } label: {
            DoodleStampGlyph(stamp: stamp, selected: selected == stamp, locked: locked, color: color, side: side)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(stamp.name) stamp")
        .accessibilityValue(locked ? String("Psst+") : String(""))
        .accessibilityHint(hint(for: stamp))
        .accessibilityAddTraits(selected == stamp ? .isSelected : [])
        .accessibilityActions {
            if !locked {
                Button("Place in the centre") { placeInCentre(stamp) }
            }
        }
    }
}

/// One stamp in the row: the shape in white on a soft circle, or in the pad's colour on
/// white when selected; a small lock badge when it needs Psst+.
private struct DoodleStampGlyph: View {
    let stamp: DoodleStamp
    let selected: Bool
    let locked: Bool
    let color: Color
    let side: CGFloat

    var body: some View {
        DoodleShape(strokes: stamp.unitStrokes)
            .stroke(selected ? color : Color.white,
                    style: StrokeStyle(lineWidth: max(1.5, side * 0.05), lineCap: .round, lineJoin: .round))
            .frame(width: side * 0.6, height: side * 0.6)
            .frame(width: side, height: side)
            .background(Circle().fill(selected ? Color.white : Color.white.opacity(0.2)))
            .overlay(alignment: .topTrailing) {
                if locked { lockBadge }
            }
            .contentShape(Rectangle())
    }

    private var lockBadge: some View {
        Image(systemName: "lock.fill")
            .font(.system(size: side * 0.2, weight: .bold))
            .foregroundStyle(Color.ink)
            .frame(width: side * 0.38, height: side * 0.38)
            .background(Circle().fill(Color.white))
            .offset(x: side * 0.04, y: -side * 0.04)
    }
}
