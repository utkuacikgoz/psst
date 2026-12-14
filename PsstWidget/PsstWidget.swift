import CoreText
import SwiftUI
import WidgetKit

/// The widgets. Home screen: your first people as colour bands; the small one
/// (your #1 person) is free since 7A, the medium one is Psst+. Lock Screen (Psst+):
/// your first person. Tapping a person opens Psst and sends them a Psst, just like
/// tapping their band at home. The app writes the list to the shared App Group
/// (see WidgetBridge). Names and doodles are hidden on a locked phone (11A).
@main
struct PsstWidgetBundle: WidgetBundle {
    init() {
        // Uses the app's own copy of the font (5A, 14 Oct 2026): the widget sits
        // inside Psst.app/PlugIns, so the app bundle is two folders up.
        let app = Bundle.main.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
        for path in ["InterTight-Black.ttf", "Fonts/InterTight-Black.ttf"] {
            let url = app.appendingPathComponent(path)
            if FileManager.default.fileExists(atPath: url.path) {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
                break
            }
        }
    }

    var body: some Widget {
        PeopleWidget()
        FavouriteWidget()
        if #available(iOS 18.0, *) {
            PsstControl()
        }
    }
}

/// Lock Screen: one tap on your first person (the top of home).
struct FavouriteWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PsstFavourite", provider: Provider(fetchesDoodle: false)) { entry in
            FavouriteView(entry: entry)
                .containerBackground(for: .widget) { AccessoryWidgetBackground() }
        }
        .configurationDisplayName("Your person")
        .description("One tap sends a Psst to the person at the top of Psst.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular])
    }
}

struct FavouriteView: View {
    let entry: Entry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if !entry.unlocked {
            label(big: "psst", small: String(localized: "Psst+ puts your person here"))
                .widgetURL(URL(string: "psst://plus"))
        } else if let person = entry.people.first {
            label(big: family == .accessoryCircular ? initials(person.name) : person.name.uppercased(),
                  small: String(localized: "Tap to psst"), sensitive: true)
                .widgetURL(WidgetPerson.link(to: person.id))
                .accessibilityLabel("Send \(person.name) a Psst")
        } else {
            label(big: "psst", small: String(localized: "Invite someone to psst"))
                .widgetURL(URL(string: "psst://home"))
        }
    }

    private func initials(_ name: String) -> String {
        String(name.split(separator: " ").prefix(2).compactMap(\.first)).uppercased()
    }

    /// `sensitive`: a person's name, hidden on a locked phone (11A).
    @ViewBuilder private func label(big: String, small: String, sensitive: Bool = false) -> some View {
        if family == .accessoryCircular {
            Text(big)
                .font(.custom("InterTight-Black", size: big.count > 2 ? 15 : 24))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .privacySensitive(sensitive)
                .padding(4)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                Text(big)
                    .font(.custom("InterTight-Black", size: 22))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .privacySensitive(sensitive)
                Text(small)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct PeopleWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetPerson.kind, provider: Provider()) { entry in
            PeopleView(entry: entry)
                .containerBackground(Color(hex: 0x713F93), for: .widget)
        }
        .configurationDisplayName("Your people")
        .description("Tap someone to send them a Psst.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

/// Mirrors WidgetBridge.Person in the app.
struct WidgetPerson: Codable, Hashable {
    static let kind = "PsstPeople"
    let id: UUID
    let name: String
    let color: UInt32
    /// When they last pssted you (7A); nil if never, or not known yet.
    var lastPsstedYou: Date? = nil
    /// Days in a row you've both pssted; the flame shows from 3, like home.
    var streakDays: Int? = nil

    /// Sends this person a Psst, with this install's link token (8A, see WidgetLink).
    static func link(to id: UUID) -> URL {
        let group = Bundle.main.object(forInfoDictionaryKey: "PSSTAppGroup") as? String
        let token = group.flatMap(UserDefaults.init(suiteName:))?.string(forKey: "psst.widget.linkToken") ?? ""
        return URL(string: "psst://psst/\(id.uuidString)?t=\(token)")!
    }

    /// With the server's numbers from widget_state: the later of the two "pssted you"
    /// times, and the streak as it is now.
    func updated(from state: PsstSender.WidgetState) -> WidgetPerson {
        guard let server = state.people?.first(where: { $0.connectionId == id }) else { return self }
        var person = self
        if let received = server.lastReceivedAt { person.lastPsstedYou = max(lastPsstedYou ?? received, received) }
        if let streak = server.streakDays { person.streakDays = streak }
        return person
    }
}

struct Entry: TimelineEntry {
    var date = Date()
    let people: [WidgetPerson]
    let unlocked: Bool
    /// The newest doodle sent to you that you haven't answered (free, 4A).
    var doodle: WidgetDoodle? = nil
    /// 1A (14 Dec 2026): what each person's PSST BACK pill reads right after a tap.
    var back: [UUID: PsstBackStatus.Phase] = [:]
}

/// Mirrors LatestDoodle in the app, with the sender's colour looked up.
struct WidgetDoodle: Hashable {
    /// Who drew it, so PSST BACK under the polaroid can psst them (1A, 14 Dec 2026).
    let connectionId: UUID
    let senderName: String
    let color: UInt32
    let strokes: [[[Double]]]
}

struct Provider: TimelineProvider {
    /// The Lock Screen widget never shows a doodle, so it never asks the server.
    var fetchesDoodle = true

    private var defaults: UserDefaults? {
        (Bundle.main.object(forInfoDictionaryKey: "PSSTAppGroup") as? String).flatMap(UserDefaults.init(suiteName:))
    }

    private struct StoredDoodle: Codable {
        let connectionId: UUID
        let senderName: String
        let doodle: [[[Double]]]
    }

    /// The doodle the widget last showed (1A, 14 Dec 2026). Pssting its sender back
    /// answers it, so the server stops sending it; it stays up while the pill says
    /// "SENT ✓", then goes.
    private static let shownDoodleKey = "psst.widget.back.shownDoodle"

    private func shownDoodle() -> StoredDoodle? {
        defaults?.data(forKey: Self.shownDoodleKey).flatMap { try? JSONDecoder().decode(StoredDoodle.self, from: $0) }
    }

    private func remember(_ doodle: WidgetDoodle?) {
        if let doodle,
           let data = try? JSONEncoder().encode(StoredDoodle(connectionId: doodle.connectionId,
                                                             senderName: doodle.senderName, doodle: doodle.strokes)) {
            defaults?.set(data, forKey: Self.shownDoodleKey)
        } else {
            defaults?.removeObject(forKey: Self.shownDoodleKey)
        }
    }

    /// `held`: a doodle to show if there's none now (see shownDoodleKey).
    private func read(doodle fetched: PsstSender.FetchedDoodle?? = nil, state: PsstSender.WidgetState? = nil,
                      holding held: StoredDoodle? = nil) -> Entry {
        let saved = defaults?.data(forKey: "psst.widget.people")
            .flatMap { try? JSONDecoder().decode([WidgetPerson].self, from: $0) } ?? []
        let everyone = defaults?.data(forKey: "psst.widget.everyone")
            .flatMap { try? JSONDecoder().decode([WidgetPerson].self, from: $0) } ?? saved
        // Newer times and streaks from the server, when the widget could ask it.
        let people = state.map { state in saved.map { $0.updated(from: state) } } ?? saved
        // What the app saved, unless the widget just asked the server itself.
        let stored = defaults?.data(forKey: "psst.widget.doodle").flatMap { try? JSONDecoder().decode(StoredDoodle.self, from: $0) }
        let hidden = defaults?.string(forKey: "psst.widget.doodle.hidden").flatMap(UUID.init(uuidString:))
        let source: (UUID, String, [[[Double]]])? = switch fetched {
        case .some(.some(let doodle)) where doodle.eventId != nil && doodle.eventId == hidden: nil
        case .some(.some(let doodle)): (doodle.connectionId, doodle.senderName, doodle.doodle)
        case .some(.none): nil
        case .none: stored.map { ($0.connectionId, $0.senderName, $0.doodle) }
        }
        let shown: (UUID, String, [[[Double]]])? = source ?? held.map { ($0.connectionId, $0.senderName, $0.doodle) }
        let doodle = shown.map { id, name, strokes in
            WidgetDoodle(connectionId: id, senderName: name,
                         color: everyone.first { $0.id == id }?.color ?? 0x713F93, strokes: strokes)
        }
        return Entry(people: people, unlocked: defaults?.bool(forKey: "psst.widget.unlocked") ?? false, doodle: doodle)
    }

    /// Three people (11A), so the medium widget's gallery preview shows three bands.
    func placeholder(in context: Context) -> Entry {
        Entry(people: [
            WidgetPerson(id: UUID(), name: "Mia", color: 0x5F61AE, lastPsstedYou: Date().addingTimeInterval(-2 * 3600), streakDays: 6),
            WidgetPerson(id: UUID(), name: "Kim", color: 0x187F69),
            WidgetPerson(id: UUID(), name: "Ada", color: 0xB34F2B),
        ], unlocked: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : read())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        // The app reloads the widget whenever the people or the doodle change. While
        // the app is closed, the widget also checks for a new doodle now and then.
        guard fetchesDoodle else { return completion(Timeline(entries: [read()], policy: .never)) }
        Task {
            // nil: couldn't ask (keep what the app saved); .some(nil): no doodle now.
            // The read pass (widget_state) first; without one, the saved session as before.
            let fetched: PsstSender.FetchedDoodle??
            let state = try? await PsstSender.widgetState()
            if let state {
                fetched = .some(state.doodle)
            } else {
                do { fetched = .some(try await PsstSender.latestDoodle()) } catch { fetched = nil }
            }
            let now = Date()
            // 1A: "SENT ✓" or "PAUSED" on a pill right after a tap, for a moment.
            let back = PsstBackStatus.claim(now: now)
            let entry = read(doodle: fetched, state: state)
            // The doodle just pssted back stays up while its pill says "SENT ✓".
            let held: (entry: Entry, until: Date)?
            if entry.doodle == nil, let last = shownDoodle(),
               let status = back[last.connectionId], status.phase == .sent {
                held = (read(doodle: fetched, state: state, holding: last), status.until)
            } else {
                held = nil
            }
            if held == nil { remember(entry.doodle) }
            // One entry every 5 minutes until the next check, so "pssted you 2h ago" keeps up,
            // and one as each pill's moment ends.
            let end = now.addingTimeInterval(30 * 60)
            let steps = stride(from: 0, to: 30, by: 5).map { now.addingTimeInterval(Double($0) * 60) }
            let dates = Set(steps + back.values.map(\.until).filter { $0 < end }).sorted()
            let entries = dates.map { date -> Entry in
                var later = entry
                if let held, held.until > date { later = held.entry }
                later.date = date
                later.back = back.filter { $0.value.until > date }.mapValues(\.phase)
                return later
            }
            completion(Timeline(entries: entries, policy: .after(end)))
        }
    }
}

struct PeopleView: View {
    let entry: Entry
    @Environment(\.widgetFamily) private var family
    /// 1A (owner pick, 10 Nov 2026): tinted and clear Home Screens (.accented), and
    /// .vibrant, get outlines in the tint instead of solid colour. Full colour is as before.
    @Environment(\.widgetRenderingMode) private var renderingMode

    private var tinted: Bool { renderingMode != .fullColor }

    private var shown: [WidgetPerson] {
        Array(entry.people.prefix(family == .systemSmall ? 1 : 3))
    }

    var body: some View {
        if let doodle = entry.doodle, family == .systemSmall || family == .systemMedium {
            // 3B: a doodle someone drew for you, as a polaroid, until you psst them back.
            polaroidWithPill(doodle).widgetURL(URL(string: "psst://home"))
        } else if !entry.unlocked && family != .systemSmall {
            // 7A: the small widget is free; three people stay Psst+.
            message(String(localized: "Psst+ puts your people here"), url: "psst://plus")
        } else if shown.isEmpty {
            message(String(localized: "Invite someone to psst"), url: "psst://home")
        } else if family == .systemSmall, let person = shown.first {
            firstPerson(person).widgetURL(url(for: person))
        } else {
            VStack(spacing: 0) {
                ForEach(shown, id: \.self) { person in
                    // 1A (14 Dec 2026): the pill sits beside the link, not inside it.
                    Link(destination: url(for: person)) { band(person) }
                        .overlay(alignment: .trailing) {
                            pill(person.id, name: person.name, on: person.color, width: Self.bandPillWidth, height: 26,
                                 reply: person.lastPsstedYou != nil)
                                .padding(.trailing, 14)
                        }
                }
            }
            .padding(.vertical, tinted ? 3 : 0)
        }
    }

    private func url(for person: WidgetPerson) -> URL {
        WidgetPerson.link(to: person.id)
    }

    /// 1A (owner pick, 14 Dec 2026): PSST BACK, on `color` (its text in full colour).
    private func pill(_ id: UUID, name: String, on color: UInt32, width: CGFloat = 110, height: CGFloat = 30,
                      reply: Bool = true) -> some View {
        PsstBackPill(person: id, name: name, color: Color(hex: color), phase: entry.back[id], width: width, height: height,
                     reply: reply)
    }

    /// The medium widget's pill, at the trailing end of each band.
    private static let bandPillWidth: CGFloat = 96

    private func band(_ person: WidgetPerson) -> some View {
        Text(person.name.uppercased())
            .font(.custom("InterTight-Black", size: family == .systemSmall ? 30 : 24))
            .tracking(-1)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .privacySensitive()
            .foregroundStyle(.white)
            .widgetAccentable()
            // Centred in the room the PSST BACK pill leaves (1A, 14 Dec 2026).
            .padding(.leading, 12)
            .padding(.trailing, 14 + Self.bandPillWidth + 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .modifier(BandBackground(color: Color(hex: person.color), cornerRadius: 12,
                                     inset: EdgeInsets(top: 3, leading: 6, bottom: 3, trailing: 6)))
            .accessibilityLabel("Send \(person.name) a Psst")
    }

    /// 7A (owner pick, 20 Oct 2026): your #1 person, free. Their band in home's
    /// colour, when they last pssted you, and the streak flame from 3 days, like home.
    private func firstPerson(_ person: WidgetPerson) -> some View {
        let streak = person.streakDays ?? 0
        let status = line(for: person)
        return VStack(spacing: 2) {
            Text(person.name.uppercased())
                .font(.custom("InterTight-Black", size: 30))
                .tracking(-1)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .privacySensitive()
            Text(status)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .foregroundStyle(.white)
        .widgetAccentable()
        .padding(.horizontal, 12)
        // Room for the PSST BACK pill below (1A, 14 Dec 2026).
        .padding(.bottom, 36)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // 1A (14 Dec 2026): top left, clear of the PSST BACK pill.
        .overlay(alignment: .topLeading) {
            if streak >= 3 {
                HStack(spacing: 3) {
                    Image(systemName: "flame.fill")
                    Text("\(streak)").monospacedDigit()
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.white)
                .widgetAccentable()
                .padding(12)
            }
        }
        .modifier(BandBackground(color: Color(hex: person.color), cornerRadius: 16,
                                 inset: EdgeInsets(top: 6, leading: 6, bottom: 6, trailing: 6)))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Send \(person.name) a Psst")
        .accessibilityValue(streak >= 3 ? status + ", " + String(localized: "\(streak) days in a row") : status)
        // 1A (owner pick, 14 Dec 2026): its own button and VoiceOver element.
        .overlay(alignment: .bottom) {
            pill(person.id, name: person.name, on: person.color, reply: person.lastPsstedYou != nil)
                .padding(.bottom, 12)
        }
    }

    /// "pssted you 2h ago" (their last Psst to you), or "Tap to psst" if they never have.
    private func line(for person: WidgetPerson) -> String {
        guard let date = person.lastPsstedYou else { return String(localized: "Tap to psst") }
        let elapsed = max(0, entry.date.timeIntervalSince(date))
        if elapsed < 60 { return String(localized: "pssted you just now") }
        if elapsed < 3600 { return String(localized: "pssted you \(Int(elapsed / 60))m ago") }
        if elapsed < 24 * 3600 { return String(localized: "pssted you \(Int(elapsed / 3600))h ago") }
        return String(localized: "pssted you \(Int(elapsed / (24 * 3600)))d ago")
    }

    /// 1A (owner pick, 14 Dec 2026): PSST BACK under the polaroid pssts whoever drew it.
    /// The pill's text is the widget's own colour, the one it sits on.
    private func polaroidWithPill(_ doodle: WidgetDoodle) -> some View {
        VStack(spacing: 6) {
            polaroid(doodle)
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            pill(doodle.connectionId, name: doodle.senderName, on: 0x713F93, height: 26)
                .padding(.bottom, 8)
        }
    }

    @ViewBuilder private func polaroid(_ doodle: WidgetDoodle) -> some View {
        if tinted {
            clearPolaroid(doodle)
        } else {
            fullColorPolaroid(doodle)
        }
    }

    /// 1A: tinted and clear modes. The doodle in the tint on a clear card, outlined,
    /// instead of a solid block; same size, tilt and words as the polaroid.
    private func clearPolaroid(_ doodle: WidgetDoodle) -> some View {
        VStack(spacing: 4) {
            WidgetDoodleShape(strokes: doodle.strokes)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .widgetAccentable()
                .privacySensitive()
                .padding(10)
                .aspectRatio(1, contentMode: .fit)
                .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 6))
            Text("from \(doodle.senderName)")
                .font(.custom("InterTight-Black", size: 12))
                .foregroundStyle(Color.white)
                .widgetAccentable()
                .lineLimit(1)
                .privacySensitive()
        }
        .padding(EdgeInsets(top: 8, leading: 8, bottom: 6, trailing: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Color.white.opacity(0.7), lineWidth: 2)
                .widgetAccentable()
        }
        .rotationEffect(.degrees(-4))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("A doodle from \(doodle.senderName). Opens Psst.")
    }

    private func fullColorPolaroid(_ doodle: WidgetDoodle) -> some View {
        VStack(spacing: 4) {
            WidgetDoodleShape(strokes: doodle.strokes)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .privacySensitive()
                .padding(10)
                .aspectRatio(1, contentMode: .fit)
                .background(Color(hex: doodle.color), in: RoundedRectangle(cornerRadius: 6))
            Text("from \(doodle.senderName)")
                .font(.custom("InterTight-Black", size: 12))
                .foregroundStyle(Color(hex: 0x241B2C))
                .lineLimit(1)
                .privacySensitive()
        }
        .padding(EdgeInsets(top: 8, leading: 8, bottom: 6, trailing: 8))
        .background(Color(hex: 0xFBF6EA), in: RoundedRectangle(cornerRadius: 10))
        .rotationEffect(.degrees(-4))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("A doodle from \(doodle.senderName). Opens Psst.")
    }

    private func message(_ text: String, url: String) -> some View {
        VStack(spacing: 6) {
            Text("psst")
                .font(.custom("InterTight-Black", size: 28))
                .tracking(-1)
            Text(text)
                .font(.system(size: 13, weight: .semibold))
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(.white)
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .widgetURL(URL(string: url))
    }
}

/// 1A (owner pick, 10 Nov 2026): a person's band. Full colour: their solid colour,
/// as always. Tinted, clear or vibrant: an outline in the tint on a faint fill, set in
/// by `inset` so it isn't clipped by the widget's corners and bands don't touch.
private struct BandBackground: ViewModifier {
    let color: Color
    let cornerRadius: CGFloat
    let inset: EdgeInsets
    @Environment(\.widgetRenderingMode) private var renderingMode

    @ViewBuilder func body(content: Content) -> some View {
        if renderingMode == .fullColor {
            content.background(color)
        } else {
            content.background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(0.12))
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.7), lineWidth: 2)
                    }
                    .widgetAccentable()
                    .padding(inset)
            }
        }
    }
}

private extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

/// A doodle's strokes (points from 0 to 1) in a square. Mirrors DoodleShape in the app.
struct WidgetDoodleShape: Shape {
    let strokes: [[[Double]]]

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
