import SwiftUI

/// A doodle (owner picks 1A 2A 3B 4A 5A, 15 Oct 2026): strokes of points from 0 to 1
/// in a square, drawn in white. The server checks the same limits.
typealias DoodleStrokes = [[[Double]]]

enum Doodle {
    static let maxStrokes = 60
    static let maxPoints = 2_000
}

/// The strokes as one path in a square of the given size.
struct DoodleShape: Shape {
    let strokes: DoodleStrokes

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for stroke in strokes {
            let points = stroke.compactMap { $0.count == 2 ? CGPoint(x: rect.minX + $0[0] * rect.width, y: rect.minY + $0[1] * rect.height) : nil }
            guard let first = points.first else { continue }
            path.move(to: first)
            if points.count == 1 { path.addLine(to: CGPoint(x: first.x + 0.5, y: first.y)) }
            for point in points.dropFirst() { path.addLine(to: point) }
        }
        return path
    }
}

/// 3B: the doodle as a little cream polaroid, slightly tilted, "from Mia" underneath.
struct DoodlePolaroid: View {
    let strokes: DoodleStrokes
    let name: String
    let color: Color
    var width: CGFloat = 220
    /// 2A (1.0.13): the daily prompt it answers, "your breakfast" → "from Mia · your breakfast".
    var caption: String? = nil

    private var line: String {
        guard let caption else { return String(localized: "from \(name)") }
        return String(localized: "from \(name) · \(caption)")
    }

    var body: some View {
        VStack(spacing: width * 0.04) {
            DoodleShape(strokes: strokes)
                .stroke(Color.white, style: StrokeStyle(lineWidth: max(2, width * 0.025), lineCap: .round, lineJoin: .round))
                .padding(width * 0.08)
                .frame(width: width * 0.88, height: width * 0.88)
                .background(color, in: RoundedRectangle(cornerRadius: width * 0.04))
            Text(line)
                .font(.psst(size: width * 0.075, weight: .bold))
                .foregroundStyle(Color(hex: 0x241B2C))
                .multilineTextAlignment(.center)
                .lineLimit(caption == nil ? 1 : 2)
                .minimumScaleFactor(0.6)
        }
        .padding(.top, width * 0.06)
        .padding(.horizontal, width * 0.06)
        .padding(.bottom, width * 0.09)
        .background(Color(hex: 0xFBF6EA), in: RoundedRectangle(cornerRadius: width * 0.06))
        .shadow(color: .black.opacity(0.3), radius: 10, y: 6)
        .rotationEffect(.degrees(-4))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(caption.map { String(localized: "A doodle from \(name): \($0)") } ?? String(localized: "A doodle from \(name)"))
    }
}

/// 1A: hold a band → Doodle for Mia. Draw with one finger in white on their colour,
/// then SEND DOODLE. Undo takes back the last stroke, or the last stamp (2A, 14 Dec 2026).
struct DoodleSheet: View {
    let title: String
    let sendTitle: String
    let color: Color
    /// 1A (1.0.13): today's prompt, while it's unanswered: a TODAY chip above the pad and
    /// the prompt where "Draw here" was. Sending answers it.
    let prompt: DailyPrompt?
    /// Sends the drawing; false keeps the pad open (nothing was sent).
    let send: @MainActor (DoodleStrokes) -> Bool

    init(title: String, sendTitle: String, color: Color, prompt: DailyPrompt? = nil,
         send: @escaping @MainActor (DoodleStrokes) -> Bool) {
        self.title = title
        self.sendTitle = sendTitle
        self.color = color
        self.prompt = prompt
        self.send = send
    }

    /// For one of your people.
    @MainActor
    init(connection: ConnectionSummary, color: Color, store: LiveStore) {
        let prompt = store.todaysPrompt
        self.init(title: String(localized: "To \(connection.otherName)"), sendTitle: String(localized: "SEND DOODLE"), color: color,
                  prompt: prompt) { strokes in
            store.sendDoodle(connection, strokes: strokes, prompt: prompt?.number) != nil
        }
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(Purchases.self) private var purchases
    @State private var strokes: DoodleStrokes = []
    /// How many strokes each Undo takes back: 1 for a drawn line, all of a stamp's.
    @State private var undoSteps: [Int] = []
    /// 2A: the stamp a tap on the pad places; nil while drawing.
    @State private var selectedStamp: DoodleStamp? = nil
    /// 3B: a locked stamp opens Psst+; it's selected if they unlock.
    @State private var plusStamp: DoodleStamp? = nil
    @State private var showingPlus = false
    @State private var current: [[Double]] = []
    @State private var refused = 0
    @State private var atLimit = false
    /// 8A (owner pick, 10 Nov 2026): Cancel asks before throwing a drawing away.
    @State private var confirmingDiscard = false
    @AppStorage(SendHaptics.settingKey) private var hapticsEnabled = true

    private var pointCount: Int { strokes.reduce(0) { $0 + $1.count } + current.count }
    private var hasDrawing: Bool { !strokes.isEmpty || !current.isEmpty }

    /// Said at the ink limit, on screen and to VoiceOver (8A).
    static let inkLimitLine = String(localized: "That's all the ink. Send it, or undo a line.")

    var body: some View {
        VStack(spacing: Tokens.Space.m) {
            HStack {
                // 8A: only asks when something is drawn.
                Button("Cancel") { if hasDrawing { confirmingDiscard = true } else { dismiss() } }
                Spacer()
                Text(title).font(.psst(.body, weight: .bold))
                Spacer()
                Button("Undo") { undo() }
                    .disabled(strokes.isEmpty)
            }
            .font(.psst(.body, weight: .semibold))
            .frame(minHeight: Tokens.minTouch)

            if prompt != nil {
                // 1A: the drawing answers today's prompt.
                Text(verbatim: "\(String(localized: "TODAY")) · ✎")
                    .font(.psst(.caption, weight: .black))
                    .tracking(Tokens.Band.labelTracking * 2)
                    .padding(.horizontal, Tokens.Space.m)
                    .padding(.vertical, Tokens.Space.xs)
                    .background(Color.black.opacity(0.2), in: Capsule())
                    .accessibilityHidden(true)
            }

            GeometryReader { geometry in
                let side = min(geometry.size.width, geometry.size.height)
                ZStack {
                    RoundedRectangle(cornerRadius: 24).fill(Color.black.opacity(0.12))
                    DoodleShape(strokes: strokes + (current.isEmpty ? [] : [current]))
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
                    if strokes.isEmpty && current.isEmpty {
                        // 16A: brighter, to pass 4.5:1 on every band colour.
                        Group {
                            // 1A (1.0.13): today's prompt in place of "Draw here".
                            if let prompt { Text(prompt.text) } else { Text("Draw here") }
                        }
                        .font(.psst(.headline, weight: .semibold))
                        .foregroundStyle(Color.placeholderOnShade)
                        .multilineTextAlignment(.center)
                        .padding(Tokens.Space.l)
                        .allowsHitTesting(false)
                    }
                }
                // 8A: at the limit a line says why the pen stopped, besides the buzz.
                .overlay(alignment: .bottom) {
                    if atLimit {
                        Text(Self.inkLimitLine)
                            .font(.psst(.footnote, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, Tokens.Space.m)
                            .padding(.vertical, Tokens.Space.s)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
                            .padding(Tokens.Space.m)
                            .allowsHitTesting(false)
                            .transition(.opacity)
                    }
                }
                .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: atLimit)
                .frame(width: side, height: side)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in if selectedStamp == nil { add(value.location, side: side) } }
                        .onEnded { value in
                            if let stamp = selectedStamp {
                                // 2A: with a stamp selected, a tap places it there.
                                if side > 0 { place(stamp, at: CGPoint(x: value.location.x / side, y: value.location.y / side)) }
                            } else if !current.isEmpty, strokes.count < Doodle.maxStrokes {
                                strokes.append(current)
                                undoSteps.append(1)
                            }
                            current = []
                        }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel(prompt.map { String(localized: "Today's doodle: \($0.text)") } ?? String(localized: "Drawing area"))
                .accessibilityHint(padHint)
                // VoiceOver passes touches straight through, so the pad can be drawn on.
                .accessibilityAddTraits(.allowsDirectInteraction)
            }

            stampRow

            Button {
                // Nothing sent (a send to them is still going): keep the drawing open.
                if send(strokes) { dismiss() } else { refused += 1 }
            } label: {
                Text(sendTitle)
                    .font(.psst(.title3, weight: .black))
                    .tracking(Tokens.Band.labelTracking)
                    .foregroundStyle(Color.ink)
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background(Color.surface, in: RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.plain)
            .disabled(strokes.isEmpty)
            .opacity(strokes.isEmpty ? 0.5 : 1)
            // 2B (owner pick, 16 Oct 2026): nothing sent yet, so SEND gives a little
            // shake and an error buzz, and the drawing stays. No shake with Reduce Motion.
            .keyframeAnimator(initialValue: 0.0, trigger: refused) { content, x in
                content.offset(x: reduceMotion ? 0 : CGFloat(x))
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(-9, duration: 0.05)
                    LinearKeyframe(8, duration: 0.07)
                    LinearKeyframe(-6, duration: 0.07)
                    LinearKeyframe(4, duration: 0.06)
                    LinearKeyframe(0, duration: 0.05)
                }
            }
            // Both follow Settings → Haptic feedback, like every send haptic (7A).
            .sensoryFeedback(.error, trigger: refused) { _, _ in hapticsEnabled }
            .sensoryFeedback(.warning, trigger: atLimit) { _, new in hapticsEnabled && new }
        }
        .onChange(of: atLimit) { _, new in
            if new { AccessibilityNotification.Announcement(Self.inkLimitLine).post() }
        }
        .sheet(isPresented: $showingPlus, onDismiss: {
            if purchases.isUnlocked, let stamp = plusStamp { selectedStamp = stamp }
            plusStamp = nil
        }) { PsstPlusSheet() }
        .alert("Discard this doodle?", isPresented: $confirmingDiscard) {
            Button("Keep drawing", role: .cancel) {}
            Button("Discard", role: .destructive) { dismiss() }
        } message: {
            Text("Your drawing will be lost.")
        }
        .padding(Tokens.Space.l)
        .foregroundStyle(Color.onCanvas)
        .background(color.ignoresSafeArea())
        .presentationBackground(color)
    }

    /// 2A / 3B: six stamps above SEND; four of them with Psst+.
    private var stampRow: some View {
        DoodleStampRow(selected: $selectedStamp,
                       unlocked: purchases.isUnlocked,
                       color: color,
                       openPlus: { stamp in
                           plusStamp = stamp
                           showingPlus = true
                       },
                       placeInCentre: { stamp in
                           if place(stamp, at: CGPoint(x: 0.5, y: 0.5)) {
                               let line: String = String(localized: "\(stamp.name) placed.")
                               AccessibilityNotification.Announcement(line).post()
                           }
                       })
    }

    private var padHint: String {
        guard let stamp = selectedStamp else { return String(localized: "Draw with one finger.") }
        return String(localized: "Tap to place the \(stamp.name.lowercased()) stamp.")
    }

    /// Takes back the last line, or the whole of the last stamp.
    private func undo() {
        guard !strokes.isEmpty else { return }
        let count = min(max(undoSteps.popLast() ?? 1, 1), strokes.count)
        strokes.removeLast(count)
        atLimit = false
    }

    /// 2A: a stamp becomes ordinary strokes, within the same ink limit as drawing.
    @discardableResult
    private func place(_ stamp: DoodleStamp, at center: CGPoint) -> Bool {
        guard stamp.isFree || purchases.isUnlocked else { return false }
        guard stamp.fits(on: strokes) else {
            atLimit = true
            return false
        }
        let placed = stamp.strokes(at: center)
        strokes += placed
        undoSteps.append(placed.count)
        return true
    }

    /// Keeps points at least ~1% apart, within the limits, rounded to 3 decimals.
    private func add(_ location: CGPoint, side: CGFloat) {
        guard side > 0 else { return }
        guard pointCount < Doodle.maxPoints, strokes.count < Doodle.maxStrokes else {
            // The pen stops at the limit: one tap of feedback says so.
            atLimit = true
            return
        }
        let x = Double(min(max(location.x / side, 0), 1)), y = Double(min(max(location.y / side, 0), 1))
        let point: [Double] = [(x * 1000).rounded() / 1000, (y * 1000).rounded() / 1000]
        if let last = current.last, abs(last[0] - point[0]) + abs(last[1] - point[1]) < 0.01 { return }
        current.append(point)
    }
}
