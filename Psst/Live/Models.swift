import CryptoKit
import Foundation

struct ConnectionSummary: Codable, Identifiable, Equatable {
    let connectionId: UUID
    let otherId: UUID
    let otherName: String
    let lastEventId: UUID?
    let lastFromMe: Bool?
    let lastEffect: String?
    let lastCreatedAt: Date?
    let lastSeenAt: Date?
    let unseenCount: Int
    /// Days in a row you've both pssted (3A); 0 or absent when there's no live streak.
    var streakDays: Int? = nil

    var id: UUID { connectionId }
    var lastSignal: Signal? { lastEffect.flatMap(Signal.init(rawValue:)) }
}

struct UnseenSignal: Decodable, Identifiable, Equatable {
    let id: UUID
    let connectionId: UUID
    let senderId: UUID
    let senderName: String
    let effectId: String
    let createdAt: Date
    /// Both people pssted within 10 seconds, by the server's clock.
    var sameMoment: Bool? = nil
    /// A doodle's strokes (effect "doodle").
    var doodle: DoodleStrokes? = nil
    /// The sender's Psst+ word for a plain Psst ("boop"); nil = "psst".
    var word: String? = nil
    /// The daily prompt a doodle answers (1.0.13, 2A); see DailyPrompt.numbered.
    var prompt: Int? = nil

    var signal: Signal { Signal(rawValue: effectId) ?? .psst }
}

/// The newest doodle sent to you that you haven't answered: what the widget shows.
struct LatestDoodle: Codable, Equatable {
    let eventId: UUID
    let connectionId: UUID
    let senderName: String
    let createdAt: Date
    let doodle: DoodleStrokes
    /// The daily prompt it answers (1.0.13, 2A); absent from older servers.
    var prompt: Int? = nil
}

/// Psst+ for two (1.0.13, owner picks 4A 5A, 22 Dec 2026): plus_status(). Someone
/// with their own Psst+ chooses one connected person who gets it too, and can
/// change who once every 30 days.
struct PlusStatus: Codable, Equatable {
    struct Partner: Codable, Equatable {
        let connectionId: UUID
        let name: String
    }
    /// Your own verified purchase, as the server last saw it.
    let own: Bool
    /// The person sharing their Psst+ with you, or nil.
    let sharedBy: String?
    /// Who you share yours with, or nil.
    let sharedWith: Partner?
    /// When you may choose someone else; nil = now.
    let canChangeAt: Date?

    /// Shared with you: Psst+ is unlocked on this phone too.
    var isSharedWithMe: Bool { !(sharedBy ?? "").isEmpty }
}

struct SendResult: Decodable, Equatable {
    let id: UUID
    let createdAt: Date
    let pushStatus: String
    let duplicate: Bool
    /// This send answered theirs within 10 seconds, by the server's clock.
    var sameMoment: Bool? = nil
}

struct CreatedInvite: Decodable, Equatable {
    let code: String
    let expiresAt: Date
    /// How many people the code can join (10 since 13 Oct 2026); absent from older servers, so once.
    var maxUses: Int?

    /// "Works for up to 10 people", or "Works once" for a single-use code.
    var usesLine: String {
        let uses = maxUses ?? 1
        return uses > 1 ? String(localized: "Works for up to \(uses) people") : String(localized: "Works once")
    }

    /// A web link, so it works for people who don't have Psst yet: with the app
    /// installed it opens the app (universal link); without, a page on
    /// psstapp.fun shows the code and where to get Psst.
    /// "psst" for a Psst that is the invite (5A); its link says "Utku pssted you".
    var kind: String? = nil

    var link: URL { URL(string: "https://\(InviteLink.webHost)/\(kind == "psst" ? "p" : "invite")/\(code)")! }
    /// "ABCD EFGH" for reading aloud or typing.
    var displayCode: String { code.count == 8 ? "\(code.prefix(4)) \(code.suffix(4))" : code }
}

/// Your open group code filling up (owner pick 1C, 15 Oct 2026): "3 of 10 joined",
/// who joined (only people still connected to you), and how long it has left.
struct InviteProgress: Decodable, Equatable {
    let code: String
    let expiresAt: Date
    let uses: Int
    let maxUses: Int
    let joined: [String]

    var invite: CreatedInvite { CreatedInvite(code: code, expiresAt: expiresAt, maxUses: maxUses) }

    /// "3 of 10 joined · 6 days left".
    func summary(now: Date = Date()) -> String {
        let days = max(1, Int((expiresAt.timeIntervalSince(now) / 86_400).rounded(.up)))
        return String(localized: "\(uses) of \(maxUses) joined") + " · " + String(localized: "\(days) days left")
    }
}

/// One of your own invites nobody has used yet (Settings → Open invites).
struct OpenInvite: Decodable, Identifiable, Equatable {
    let code: String
    let createdAt: Date
    let expiresAt: Date
    /// "psst" for a Psst waiting for someone new (5A); absent or "code" otherwise.
    var kind: String? = nil

    var id: String { code }
    var displayCode: String { code.count == 8 ? "\(code.prefix(4)) \(code.suffix(4))" : code }
}

struct InvitePreview: Decodable, Equatable {
    enum Status: String, Decodable {
        case pending, own, used, revoked, expired, invalid
        case alreadyConnected = "already_connected"
    }
    let status: Status
    let inviterName: String?
}

struct AcceptedInvite: Decodable, Equatable {
    let status: String
    let connectionId: UUID?
    /// They joined through a Psst that was the invite (5A): it arrives as their first.
    var heldPsst: Bool? = nil
}

struct BlockedPerson: Decodable, Identifiable, Equatable {
    let userId: UUID
    let displayName: String
    let blockedAt: Date

    var id: UUID { userId }
}

/// The routing data carried in a push payload's "psst" dictionary.
struct SignalPayload: Equatable {
    let eventID: UUID
    let connectionID: UUID
    let signal: Signal
    var sameMoment = false
    /// The sender's Psst+ word ("boop"), when they chose one.
    var word: String? = nil

    init(eventID: UUID, connectionID: UUID, signal: Signal, sameMoment: Bool = false, word: String? = nil) {
        self.eventID = eventID
        self.connectionID = connectionID
        self.signal = signal
        self.sameMoment = sameMoment
        self.word = word
    }

    init?(userInfo: [AnyHashable: Any]) {
        guard let psst = userInfo["psst"] as? [String: Any],
              let event = (psst["event_id"] as? String).flatMap(UUID.init(uuidString:)),
              let connection = (psst["connection_id"] as? String).flatMap(UUID.init(uuidString:)),
              let signal = (psst["effect_id"] as? String).flatMap(Signal.init(rawValue:))
        else { return nil }
        self.init(eventID: event, connectionID: connection,
                  signal: psst["super_psst"] as? Bool == true ? .superPsst
                      : psst["doodle"] as? Bool == true ? .doodle : signal,
                  sameMoment: psst["same_moment"] as? Bool ?? false,
                  word: PsstWord.shown(psst["word"] as? String))
    }
}

extension UUID {
    /// A stable ID for replying to `original`, so a repeated notification action
    /// can't send two replies. One-way, so a reply to a reply never comes back
    /// round to the original's ID (which the server would drop as a duplicate).
    static func reply(to original: UUID) -> UUID {
        var input = withUnsafeBytes(of: original.uuid) { Data($0) }
        input.append(contentsOf: Array("psst.reply".utf8))
        var bytes = Array(SHA256.hash(data: input).prefix(16))
        bytes[6] = (bytes[6] & 0x0F) | 0x50  // version 5 (name-based)
        bytes[8] = (bytes[8] & 0x3F) | 0x80  // RFC 4122 variant
        return UUID(uuid: (bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
                           bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]))
    }
}

enum InviteLink {
    static let webHost = "psstapp.fun"

    /// Reads the code from https://psstapp.fun/invite/ABCDEFGH or /p/ABCDEFGH (a Psst
    /// that is the invite; universal links) or the older psst://invite/ABCDEFGH.
    static func code(from url: URL) -> String? {
        let scheme = url.scheme?.lowercased(), host = url.host?.lowercased()
        var parts = url.pathComponents.filter { $0 != "/" }
        if scheme == "psst", host == "invite" {
            // psst://invite/CODE: the code is the whole path.
        } else if scheme == "https", host == webHost || host == "www.\(webHost)",
                  ["invite", "p"].contains(parts.first?.lowercased() ?? "") {
            parts.removeFirst()
        } else {
            return nil
        }
        let code = parts.first?
            .uppercased()
            .filter { $0.isLetter || $0.isNumber }
        guard let code, !code.isEmpty else { return nil }
        return code
    }

    /// A code from pasted text: a whole message with a psstapp.fun link in it, a
    /// bare link, or just the code ("K7QX-4MPA"). nil when it doesn't look like one.
    static func code(inPasted text: String) -> String? {
        if let code = code(linkedIn: text) { return code }
        let bare = text.uppercased().filter { $0.isASCII && ($0.isLetter || $0.isNumber) }
        return (6...16).contains(bare.count) && text.count <= 24 ? bare : nil
    }

    /// The code from the first Psst link (/invite/, /p/ or psst://invite/) in some text.
    static func code(linkedIn text: String) -> String? {
        for word in text.split(whereSeparator: \.isWhitespace) {
            if let url = URL(string: String(word)), let code = code(from: url) { return code }
        }
        return nil
    }
}


/// One person on your private leaderboard: all-time counts (kept as two numbers
/// per pair) and this month's (from the Pssts kept for 30 days).
struct ActivitySummary: Codable, Identifiable, Equatable {
    let connectionId: UUID
    let otherName: String
    let sentAll: Int
    let receivedAll: Int
    let sentMonth: Int
    let receivedMonth: Int
    var id: UUID { connectionId }
}

struct SuperAllowance: Decodable, Equatable {
    let remaining: Int
    let unlimited: Bool
    let resetsAt: Date
    let effectsEnabled: Bool
}

/// The oldest build allowed to connect and the newest one out (server app_config).
struct AppRequirements: Decodable, Equatable {
    let minBuild: Int
    let latestBuild: Int
    let latestVersion: String?
}

/// Your week, Monday to Sunday by your own calendar (weekly recap, owner pick 4A).
struct WeeklyRecap: Decodable, Equatable {
    struct Top: Decodable, Equatable {
        let connectionId: UUID
        let name: String
        let count: Int
        let still: Bool
    }
    struct Streak: Decodable, Equatable {
        let connectionId: UUID
        let name: String
        let days: Int
    }
    /// "2026-10-05": plain dates, not timestamps.
    let weekStart: String
    let weekEnd: String
    let total: Int
    let sent: Int
    let received: Int
    let top: Top?
    let streak: Streak?

    /// "Oct 5 – 11", or "Sep 29 – Oct 5" across months.
    var rangeLabel: String {
        let parse = Date.ISO8601FormatStyle().year().month().day()
        guard let start = try? Date(weekStart, strategy: parse), let end = try? Date(weekEnd, strategy: parse) else {
            return ""
        }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let month = Date.FormatStyle(timeZone: calendar.timeZone).month(.abbreviated)
        let day = Date.FormatStyle(timeZone: calendar.timeZone).day()
        let sameMonth = calendar.component(.month, from: start) == calendar.component(.month, from: end)
        return "\(start.formatted(month)) \(start.formatted(day)) – " + (sameMonth ? "" : "\(end.formatted(month)) ") + end.formatted(day)
    }
}

struct WeeklyRecapStatus: Decodable, Equatable {
    let enabled: Bool
    let weekTotal: Int
}

/// The streak saver (owner pick 5A, 10 Nov 2026): streak_saver_status().
/// `freezesLeft` is this month's free freeze (0 or 1); unlimited with Psst+.
struct StreakSaverStatus: Decodable, Equatable {
    let enabled: Bool
    let unlimited: Bool
    let freezesLeft: Int
}

/// The person of your first two-way Psst, for the one-time widget tip (4A), and
/// when they last pssted you (what their widget would say).
struct WidgetTipPerson: Equatable {
    let connectionID: UUID
    let theirLastPsst: Date

    /// Kept on this phone until the tip has shown: "UUID|seconds".
    var saved: String { "\(connectionID.uuidString)|\(theirLastPsst.timeIntervalSince1970)" }

    /// The widget's own wording: "pssted you just now", "pssted you 2h ago".
    func line(now: Date = Date()) -> String {
        let elapsed = max(0, now.timeIntervalSince(theirLastPsst))
        if elapsed < 60 { return String(localized: "pssted you just now") }
        if elapsed < 3600 { return String(localized: "pssted you \(Int(elapsed / 60))m ago") }
        if elapsed < 24 * 3600 { return String(localized: "pssted you \(Int(elapsed / 3600))h ago") }
        return String(localized: "pssted you \(Int(elapsed / (24 * 3600)))d ago")
    }
}

extension WidgetTipPerson {
    init?(saved: String?) {
        let parts = saved?.split(separator: "|") ?? []
        guard parts.count == 2, let id = UUID(uuidString: String(parts[0])),
              let seconds = TimeInterval(String(parts[1])) else { return nil }
        self.init(connectionID: id, theirLastPsst: Date(timeIntervalSince1970: seconds))
    }
}

/// Your word (owner picks 1A 2A 3A, 16 Oct 2026; Psst+): what the people you psst
/// see instead of "psst". A fixed list (the server checks the same one); the name
/// and the verb stay Psst.
enum PsstWord {
    static let all = ["psst", "hey", "boop", "oi", "yo", "hiii", "mwah", "psst psst"]

    /// A word from the list to show, or nil for plain "psst" (and anything unknown).
    static func shown(_ word: String?) -> String? {
        guard let word, word != "psst", all.contains(word) else { return nil }
        return word
    }
}
