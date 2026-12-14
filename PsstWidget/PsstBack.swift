import AppIntents
import Foundation
import SwiftUI
import WidgetKit

// 1A (owner pick, 14 Dec 2026): a "PSST BACK" pill on the Home Screen widgets
// (the free small widget, under a doodle's polaroid, and one per band on the
// Psst+ three-person widget). A tap sends a Psst without opening the app, with
// the Control Center button's sender (PsstSender) and its pause; the pill then
// reads "SENT ✓" (or "PAUSED") for a moment. Anywhere else on the widget still
// opens Psst through its link, as before.

/// The pill's action. Hidden from Shortcuts, which keeps "Send a Psst".
struct PsstBackIntent: AppIntent {
    static let title: LocalizedStringResource = "Psst back"
    static let description = IntentDescription("Sends a Psst from the widget without opening the app.")
    static let openAppWhenRun = false
    static let isDiscoverable = false
    /// Same as SendPsstIntent (7A, 18 Oct 2026): from a locked phone, iOS asks for Face ID first.
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    /// The connection's id (WidgetPerson.id), as text so it never needs looking up.
    @Parameter(title: "Person")
    var personID: String

    init() {}
    init(person: UUID) { self.personID = person.uuidString }

    func perform() async throws -> some IntentResult {
        guard let person = UUID(uuidString: personID) else { throw PsstSendError.nobody }
        do {
            try await PsstSender.send(to: person)
            PsstBackStatus.show(.sent, for: person)
        } catch PsstSendError.paused {
            PsstBackStatus.show(.paused, for: person)
        }
        return .result()
    }
}

/// What each person's pill shows right after a tap, kept in the App Group (like
/// PsstControlStatus, but one per person) so the widget's timeline can read it.
enum PsstBackStatus {
    enum Phase: String, Codable {
        case sent, paused

        var text: String {
            switch self {
            case .sent: String(localized: "SENT ✓")
            case .paused: String(localized: "PAUSED")
            }
        }

        /// What VoiceOver says, as the pill's value (no "check mark").
        var spoken: String {
            switch self {
            case .sent: String(localized: "Sent")
            case .paused: String(localized: "Paused, try in a minute")
            }
        }
    }

    /// A status the widget shows, and until when.
    struct Shown {
        let phase: Phase
        let until: Date
    }

    private struct Saved: Codable {
        let phase: Phase
        /// When the tap's result came in.
        let at: Date
        /// When a timeline first drew it; its moment runs from here.
        var shownAt: Date?
    }

    private static let key = "psst.widget.backStatus"
    /// How long "SENT ✓" or "PAUSED" stays on the pill, like the control (9A).
    static let shownFor: TimeInterval = PsstControlStatus.shownFor
    /// A result no timeline drew within this long is dropped instead of shown late.
    private static let staleAfter: TimeInterval = 30

    private static var defaults: UserDefaults? {
        (Bundle.main.object(forInfoDictionaryKey: "PSSTAppGroup") as? String).flatMap(UserDefaults.init(suiteName:))
    }

    private static func load() -> [String: Saved] {
        guard let data = defaults?.data(forKey: key),
              let saved = try? JSONDecoder().decode([String: Saved].self, from: data) else { return [:] }
        return saved
    }

    private static func store(_ saved: [String: Saved]) {
        if saved.isEmpty {
            defaults?.removeObject(forKey: key)
        } else if let data = try? JSONEncoder().encode(saved) {
            defaults?.set(data, forKey: key)
        }
    }

    /// Saves this person's result and redraws the Home Screen widgets.
    static func show(_ phase: Phase, for person: UUID) {
        var saved = load()
        saved[person.uuidString] = Saved(phase: phase, at: Date(), shownAt: nil)
        store(saved)
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetPerson.kind)
    }

    /// What each person's pill shows from `now`, and until when. The first timeline
    /// that draws a result starts its moment, so a slow widget reload doesn't eat it.
    static func claim(now: Date = Date()) -> [UUID: Shown] {
        var saved = load()
        var shown: [UUID: Shown] = [:]
        var changed = false
        for (key, status) in saved {
            let start = status.shownAt ?? now
            let until = start.addingTimeInterval(shownFor)
            let fresh = status.shownAt != nil || now.timeIntervalSince(status.at) < staleAfter
            if let person = UUID(uuidString: key), fresh, start <= now, until > now {
                shown[person] = Shown(phase: status.phase, until: until)
                if status.shownAt == nil {
                    saved[key]?.shownAt = now
                    changed = true
                }
            } else {
                saved[key] = nil
                changed = true
            }
        }
        if changed { store(saved) }
        return shown
    }
}

/// The pill: white with the colour behind it as its text; on tinted and clear
/// Home Screens (1A, 1.0.9) an outline in the tint instead of a white block.
struct PsstBackPill: View {
    let person: UUID
    let name: String
    /// The colour the pill sits on, used for its text in full colour.
    let color: Color
    let phase: PsstBackStatus.Phase?
    var width: CGFloat = 110
    var height: CGFloat = 30
    /// They've pssted you: PSST BACK. Not yet: PSST (1.0.11 details 1A, 14 Dec 2026).
    var reply = true

    var body: some View {
        Button(intent: PsstBackIntent(person: person)) {
            Text(phase?.text ?? (reply ? String(localized: "PSST BACK") : String(localized: "PSST")))
                .font(.custom("InterTight-Black", size: 11))
                .tracking(0.9)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 8)
                .frame(width: width, height: height)
                .modifier(PsstBackPillBackground(color: color))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(reply ? String(localized: "Psst \(name) back") : String(localized: "Psst \(name)"))
        .accessibilityValue(phase?.spoken ?? "")
        .accessibilityAddTraits(.isButton)
    }
}

private struct PsstBackPillBackground: ViewModifier {
    let color: Color
    @Environment(\.widgetRenderingMode) private var renderingMode

    @ViewBuilder func body(content: Content) -> some View {
        if renderingMode == .fullColor {
            content
                .foregroundStyle(color)
                .background(Color.white, in: Capsule())
        } else {
            content
                .foregroundStyle(Color.white)
                .widgetAccentable()
                .overlay {
                    Capsule()
                        .strokeBorder(Color.white.opacity(0.9), lineWidth: 1.5)
                        .widgetAccentable()
                }
        }
    }
}
