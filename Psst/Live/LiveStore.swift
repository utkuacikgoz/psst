import Foundation
import Observation
import UIKit

/// What a person row may truthfully say. Mirrors DESIGN.md "Send feedback must be truthful".
enum LiveRowStatus: Equatable {
    case ready(Signal)
    case sending(Signal)
    /// The server accepted and stored it. Not proof the other phone showed it.
    case sent(Signal)
    case notSent(Signal)
    /// The server's pacing limit; tapping works again at `until`.
    case paused(Signal, until: Date)
    /// Their app reported displaying it.
    case seen(Signal)
    /// Stored on the server; no display report from them yet.
    case sentEarlier(Signal)
    case received(from: String, Signal)
}

enum SendFailure: Equatable {
    case retry
    case rateLimited
}

enum SendState: Equatable {
    case sending(eventID: UUID, signal: Signal)
    case sent(eventID: UUID, signal: Signal)
    case failed(eventID: UUID, signal: Signal, reason: SendFailure)
}

@MainActor
@Observable
final class LiveStore {
    enum Phase: Equatable {
        case loading
        case needsName
        case needsNotificationChoice
        case ready
    }

    static let minimumTapInterval: TimeInterval = 0.8
    static let refreshInterval: Duration = .seconds(15)
    /// The server allows 10 per rolling minute to one person, so a slot is free within a minute.
    static let pauseDuration: TimeInterval = 60
    static let welcomedKey = "psst.live.welcomedConnections"
    static let pinnedOrderKey = "psst.live.pinnedOrder"
    static let featureIntroKey = "psst.live.featureIntro.202610"
    static let superHintKey = "psst.live.superHint.202610"
    private(set) var featureIntroSeen = false
    private(set) var superHintSeen = false
    private(set) var isExistingUser = false

    static let coachKey = "psst.live.coachShown"
    static let doodleTipKey = "psst.live.doodleTipShown"
    /// Asked once at a happy moment (19 Oct 2026). Replaced in 1.0.10 by the keys
    /// below; kept only so it isn't reused.
    static let reviewAskedKey = "psst.live.reviewAsked.happy"
    /// When the rating prompt was requested (seconds since 1970), the last year's only,
    /// and the app version it was last requested in (owner go, 27 Nov 2026): at most
    /// once per version, 120 days apart, three a year. Apple may still not show it.
    static let reviewAsksKey = "psst.live.reviewAsks"
    static let reviewAskedVersionKey = "psst.live.reviewAskedVersion"
    /// When this phone's first Psst was accepted: the rating can be asked a day after
    /// it (owner, 27 Nov 2026). Installs from before 1.0.10 count from firstSeen.
    static let firstPsstKey = "psst.live.firstPsstAt"
    /// When this install first ran Psst (1.0.8 or later).
    static let firstSeenKey = "psst.live.firstSeen"
    /// The rating waits a day after your first Psst (two days after first launch until 1.0.10).
    static let reviewWait: TimeInterval = 86_400
    @ObservationIgnored private var firstSeen = Date.distantPast
    static let myNameKey = "psst.live.myName"
    /// The last list of people from the server, shown at launch while it refreshes.
    static let connectionsCacheKey = "psst.live.connectionsCache"
    /// The last leaderboard, so it opens instantly and survives a failed refresh.
    static let activityCacheKey = "psst.live.activityCache"

    private(set) var phase: Phase = .loading
    /// Your own name as last saved on this phone (ED1). Nil on installs from
    /// before it was kept; Settings then asks you to add it.
    private(set) var myName: String?
    /// Every update goes through here, so streak growth shows however the list
    /// changed (a poll, your own send, a seen report).
    private(set) var connections: [ConnectionSummary] = [] {
        didSet {
            noteStreaks(from: oldValue, to: connections)
            noteFirstExchange(from: oldValue, to: connections)
            noteExchangeForRating(from: oldValue, to: connections)
            reorder()
        }
    }
    private(set) var sendStates: [UUID: SendState] = [:]
    /// The effect currently playing on each row, keyed by connection. A new event ID replays it.
    private(set) var effects: [UUID: EffectTrigger] = [:]
    /// The most recent effect anywhere, for a single haptic per event.
    private(set) var latestEffect: EffectTrigger?
    /// A Psst that just arrived, shown full screen for a moment (R2).
    var arrival: Arrival? {
        didSet {
            if let arrival, arrival.id != oldValue?.id { arrivalShown(arrival) }
        }
    }
    /// A sender's unseen Pssts, reported seen only once their moment is on screen.
    @ObservationIgnored private var pendingAcks: [UUID: [UUID]] = [:]
    /// Moments already shown, so a failed "seen" report doesn't replay them.
    @ObservationIgnored private var displayed: Set<UUID> = []
    @ObservationIgnored private var ackTask: Task<Void, Never>?
    /// MA2: the senders still to show, oldest first, so the newest comes last.
    private(set) var arrivalQueue: [Arrival] = []
    /// Shown as "Offline" on home. True only when iOS says there's no network, or
    /// two requests in a row couldn't reach the server: one blip (a network handoff,
    /// the first request after coming back to the app) isn't being offline.
    private(set) var isOffline = false
    private(set) var networkAvailable = true
    @ObservationIgnored private var failedInARow = 0
    private(set) var hasLoadedConnections = false
    /// The private leaderboard, last known first; refreshActivity() replaces it.
    private(set) var activity: [ActivitySummary] = []
    private(set) var connectionsLoadFailed = false
    /// A short, factual message for the home screen (e.g. a connection that ended).
    var notice: String?
    /// The person a doodle couldn't reach (9A): home says so and offers a redraw.
    var failedDoodle: UUID?
    /// Set from an invite link (https://psstapp.fun/invite/CODE or psst://invite/CODE); the home screen opens the invite sheet with it.
    var pendingInviteCode: String?
    /// A Psst link to share again, from its day-5 reminder (3A).
    var reshareCode: String?
    /// What that link held ("doodle", "psst" or "code"), so it's shared with the
    /// same message as the first time (13A, 10 Nov 2026). Nil from older servers.
    var reshareKind: String?
    /// A person a push points at (the streak saver, a quiet week: 5A, 11A): home
    /// scrolls to their band, then clears this.
    var focusConnectionID: UUID?
    /// IF2: someone new opened an invite link. Their start leads with the
    /// inviter; once they've chosen a name, the invite is accepted for them.
    private(set) var invitedBy: String?
    private(set) var introInviteCode: String?
    var introSeen = false
    /// Set by the widget's Psst+ message (psst://plus); home opens Psst+.
    var plusRequested = false
    /// Set once, at the first happy moment (SAME MOMENT closing, a doodle's moment
    /// closing, or a streak reaching 7 days); home then shows Apple's rating prompt
    /// (which Apple may still choose not to show).
    var reviewDue = false
    /// True only while the home list is on screen in the foreground. Signals are
    /// acknowledged as seen only then, because only then were they displayed.
    var isHomeVisible = false

    let api: PsstAPI
    private let defaults: UserDefaults
    private let now: () -> Date
    private let sentDisplayDuration: Duration
    private let sendBackRetryDelay: Duration
    @ObservationIgnored private var lastTapAt: [UUID: Date] = [:]
    private var pausedUntil: [UUID: Date] = [:]
    /// People the user placed by dragging, top first. Kept on this device only.
    private(set) var pinnedOrder: [UUID] = [] { didSet { reorder() } }
    /// Everyone else, most recent first, as of the last time home appeared. Not
    /// re-sorted while you're tapping, so a band never moves under your finger.
    private var recencyOrder: [UUID] = [] { didSet { reorder() } }
    @ObservationIgnored private var lastRegisteredToken: String?
    @ObservationIgnored private var pendingDeviceToken: String?
    @ObservationIgnored private var registeringToken = false
    @ObservationIgnored private var tokenRetryAt = Date.distantPast
    @ObservationIgnored private var tokenFailures = 0
    @ObservationIgnored private var accountGeneration = 0

    static let profileKey = "psst.live.profileCreated"
    /// Screenshot runs never show the rating prompt.
    static let isUITest = ProcessInfo.processInfo.arguments.contains { $0.hasPrefix("-PsstUITest") }
    static let notificationChoiceKey = "psst.live.notificationChoiceMade"

    init(api: PsstAPI, defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init,
         sentDisplayDuration: Duration = .seconds(2), sendBackRetryDelay: Duration = .seconds(2)) {
        self.api = api
        self.sendBackRetryDelay = sendBackRetryDelay
        self.defaults = defaults
        self.now = now
        self.sentDisplayDuration = sentDisplayDuration
        readSavedState()
    }

    /// What this phone remembers. Read at launch, and again in start() if Psst was
    /// launched before the first unlock, when none of it could be read yet.
    private func readSavedState() {
        if let seen = defaults.object(forKey: Self.firstSeenKey) as? Date {
            firstSeen = seen
        } else {
            firstSeen = now()
            defaults.set(firstSeen, forKey: Self.firstSeenKey)
        }
        isExistingUser = api.isSignedIn && defaults.bool(forKey: Self.profileKey)
        featureIntroSeen = defaults.bool(forKey: Self.featureIntroKey)
        superHintSeen = defaults.bool(forKey: Self.superHintKey)
        coachDismissed = defaults.bool(forKey: Self.coachKey)
        doodleTipDismissed = defaults.bool(forKey: Self.doodleTipKey)
        // Never right after the first tip: someone who just met Psst sees this one
        // on a later launch.
        doodleTipEligible = coachDismissed
        whatsNewSeen = defaults.bool(forKey: Self.whatsNewKey)
        notificationAskDue = defaults.bool(forKey: Self.notificationAskPendingKey)
        widgetTip = WidgetTipPerson(saved: defaults.string(forKey: Self.widgetTipPendingKey))
        streakSaverOffer = defaults.string(forKey: Self.streakSaverPendingKey).flatMap(UUID.init(uuidString:))
        myName = defaults.string(forKey: Self.myNameKey)
        promptAnsweredDay = defaults.object(forKey: DailyPrompt.answeredKey) as? Int
        pinnedOrder = (defaults.stringArray(forKey: Self.pinnedOrderKey) ?? []).compactMap(UUID.init(uuidString:))
        // Show the people from last time straight away; refresh() replaces them.
        if defaults.bool(forKey: Self.profileKey),
           let data = defaults.data(forKey: Self.connectionsCacheKey),
           let cached = try? JSONDecoder().decode([ConnectionSummary].self, from: data) {
            connections = cached
            reorderByRecency()
        }
        reorder()
        if let data = defaults.data(forKey: Self.activityCacheKey),
           let cached = try? JSONDecoder().decode([ActivitySummary].self, from: data) {
            activity = cached
        }
    }

    /// Fetches the leaderboard and keeps it for next time. On failure the last
    /// known one stays, and the error tells the screen to offer Try again.
    func refreshActivity() async throws {
        let monthStart = Calendar.current.dateInterval(of: .month, for: now())?.start ?? now()
        let rows = try await api.activity(monthStart: monthStart)
        activity = rows
        if let data = try? JSONEncoder().encode(rows) { defaults.set(data, forKey: Self.activityCacheKey) }
    }

    // MARK: Onboarding

    func start() async {
        // Launched before the first unlock after a restart (iOS may launch Psst early
        // for a push or to prewarm it), the keychain and saved settings can't be read:
        // finding no session then doesn't mean signed out. Wait, then read them again.
        if !UIApplication.shared.isProtectedDataAvailable {
            for await _ in NotificationCenter.default.notifications(named: UIApplication.protectedDataDidBecomeAvailableNotification) {
                break
            }
            guard !Task.isCancelled else { return }
            api.reloadSession()
            readSavedState()
        }
        guard api.isSignedIn, defaults.bool(forKey: Self.profileKey) else {
            phase = .needsName
            return
        }
        phase = defaults.bool(forKey: Self.notificationChoiceKey) ? .ready : .needsNotificationChoice
        await refresh()
    }

    /// Creates the anonymous account if needed, then saves the name.
    func createProfile(name: String) async throws {
        if !api.isSignedIn {
            try await api.signUpAnonymously()
        }
        try await api.setDisplayName(name)
        remember(name: name)
        // A new account: no "New in Psst" (4A); the widget tip comes after the first exchange instead.
        if !defaults.bool(forKey: Self.profileKey) {
            whatsNewSeen = true
            defaults.set(true, forKey: Self.whatsNewKey)
            defaults.set(true, forKey: Self.widgetTipEligibleKey)
        }
        defaults.set(true, forKey: Self.profileKey)
        phase = defaults.bool(forKey: Self.notificationChoiceKey) ? .ready : .needsNotificationChoice
        await acceptIntroInvite()
    }

    func finishNotificationChoice() {
        defaults.set(true, forKey: Self.notificationChoiceKey)
        phase = .ready
        Task { await acceptIntroInvite() }
    }

    /// Looks up an invite link opened before onboarding. Only a usable invite
    /// gets the intro; anything else waits for the invite sheet to explain it.
    func prepareInvitedIntro(code: String) async {
        guard phase == .needsName, introInviteCode != code else { return }
        do {
            if !api.isSignedIn { try await api.signUpAnonymously() }
            let preview = try await api.previewInvite(code: code)
            guard preview.status == .pending, let name = preview.inviterName else { return }
            invitedBy = name
            introInviteCode = code
            pendingInviteCode = nil
        } catch {
            // Keep the code; the invite sheet will try again after onboarding.
        }
    }

    /// Accepts the intro's invite once onboarding is done. If it can't be
    /// accepted any more, the invite sheet opens to say why.
    func acceptIntroInvite() async {
        guard phase == .ready, let code = introInviteCode else { return }
        introInviteCode = nil
        invitedBy = nil
        // Make sure the inviter counts as new, so their welcome (J2) plays.
        if defaults.stringArray(forKey: Self.welcomedKey) == nil {
            defaults.set(connections.map(\.id.uuidString), forKey: Self.welcomedKey)
        }
        do {
            _ = try await acceptInvite(code: code)
        } catch {
            pendingInviteCode = code
        }
    }

    func rename(to name: String) async throws {
        try await api.setDisplayName(name)
        remember(name: name)
    }

    private func remember(name: String) {
        myName = name
        defaults.set(name, forKey: Self.myNameKey)
    }

    // MARK: App version

    /// Below the server's minimum build: Psst asks for an update and nothing else.
    private(set) var updateRequired = false
    /// A newer version is out (its version text), until dismissed for that build.
    private(set) var updateAvailable: String?
    @ObservationIgnored private var latestBuild = 0
    @ObservationIgnored private var reportedVersion = false
    static let updateDismissedKey = "psst.updateDismissedBuild"
    static let appStoreURL = URL(string: "https://apps.apple.com/app/id6815764359")!

    nonisolated static var currentBuild: Int { Int(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "") ?? 0 }
    nonisolated static var currentVersion: String { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "" }

    /// Under a Psst that waited for them to join: "Sent yesterday, before you had Psst".
    nonisolated static func heldNote(doodle: Bool, when: String) -> String {
        doodle ? String(localized: "Drawn \(when), before you had Psst") : String(localized: "Sent \(when), before you had Psst")
    }

    /// Compares this build with the server's requirements, and reports the version
    /// once per launch. If the server can't be reached, nothing changes: an
    /// unreachable check never locks anyone out.
    func checkForUpdate(build: Int = LiveStore.currentBuild, version: String = LiveStore.currentVersion) async {
        guard build > 0, let requirements = try? await api.appRequirements() else { return }
        updateRequired = build < requirements.minBuild
        latestBuild = requirements.latestBuild
        let dismissed = defaults.integer(forKey: Self.updateDismissedKey)
        updateAvailable = requirements.latestBuild > build && requirements.latestBuild > dismissed
            ? (requirements.latestVersion ?? "") : nil
        if api.isSignedIn, defaults.bool(forKey: Self.profileKey), !reportedVersion {
            reportedVersion = (try? await api.reportAppVersion(version, build: build)) != nil
        }
    }

    func dismissUpdate() {
        defaults.set(latestBuild, forKey: Self.updateDismissedKey)
        updateAvailable = nil
    }

    // MARK: Reachability

    /// iOS's own network status (NWPathMonitor, wired in PsstApp).
    func networkPathChanged(available: Bool) {
        networkAvailable = available
        if available {
            failedInARow = 0
            if isOffline {
                isOffline = false
                tokenRetryAt = .distantPast
                Task { await refresh() }
            }
        } else {
            isOffline = true
        }
    }

    private func noteReachable() {
        failedInARow = 0
        isOffline = false
    }

    private func noteUnreachable() {
        failedInARow += 1
        isOffline = !networkAvailable || failedInARow >= 2
    }

    // MARK: Loading

    /// Loads the people from the server. Calls that overlap (launch, foregrounding,
    /// pull to refresh) share one request instead of each making their own.
    func refresh() async {
        if let inFlight = refreshTask { return await inFlight.value }
        let task = Task { await load() }
        refreshTask = task
        await task.value
        refreshTask = nil
    }

    @ObservationIgnored private var refreshTask: Task<Void, Never>?

    // MARK: Doodles on the widget (2A, 4A, 5A)

    /// Puts the newest unanswered doodle on the widget (free, Psst+ or not), and
    /// takes it off once you've pssted that person back.
    /// "Hide doodle" (1B): off your widget without pssting back.
    func hideDoodle(_ arrival: Arrival) {
        WidgetBridge.hideDoodle(eventID: arrival.id)
        // Hiding one isn't a happy moment, so no rating prompt after it.
        self.arrival = arrivalQueue.isEmpty ? nil : arrivalQueue.removeFirst()
    }

    @ObservationIgnored private var publishedDoodle = false

    func publishDoodle() async {
        do { WidgetBridge.publishDoodle(try await api.latestDoodle()) } catch {}
    }

    // MARK: Streaks (3A)

    /// "7 days in a row" shows on a band for a moment when its streak grows (3+).
    private(set) var streakMoments: [UUID: Int] = [:]
    @ObservationIgnored private var reportedTimeZone: String?
    static let streakMomentDuration: Duration = .seconds(3)

    private func noteStreaks(from old: [ConnectionSummary], to new: [ConnectionSummary]) {
        let before = Dictionary(old.map { ($0.id, $0.streakDays ?? 0) }, uniquingKeysWith: { first, _ in first })
        for connection in new {
            let days = connection.streakDays ?? 0
            guard days >= 3, let previous = before[connection.id], days > previous else { continue }
            if previous < 3 { offerStreakSaver(connection.id) }
            streakMoments[connection.id] = days
            noteHappyMoment()  // a streak growing past 3 days (1.0.10; was 7+)
            // 6A: a streak reaching 7 days can bring the Psst+ for two card.
            if days >= 7, previous < 7 { notePlusPromoMoment(connectionID: connection.id, name: connection.otherName) }
            Task { [weak self] in
                try? await Task.sleep(for: Self.streakMomentDuration)
                if self?.streakMoments[connection.id] == days { self?.streakMoments[connection.id] = nil }
            }
        }
    }

    // MARK: Weekly recap (4A; on from the start since owner pick 2A, 16 Oct 2026)

    /// On or off on the server; nil until known. On unless you turned it off.
    private(set) var recapEnabled: Bool?
    /// The recap sheet, opened from the Sunday push.
    var showingRecap = false
    @ObservationIgnored private var loadedRecapStatus = false

    private func loadRecapStatus() async {
        guard !loadedRecapStatus, let status = try? await api.weeklyRecapStatus() else { return }
        loadedRecapStatus = true
        recapEnabled = status.enabled
    }

    /// Turns the recap on or off. Returns false if the server didn't take it.
    @discardableResult
    func setWeeklyRecap(_ enabled: Bool) async -> Bool {
        do {
            try await api.setWeeklyRecap(enabled)
            recapEnabled = enabled
            return true
        } catch {
            return false
        }
    }

    /// A day is the person's own day, so the server keeps the phone's time zone. Once per
    /// launch, and again if it changes (travel).
    private func reportTimeZone() async {
        let zone = TimeZone.current.identifier
        guard zone != reportedTimeZone else { return }
        if (try? await api.setTimeZone(zone)) != nil { reportedTimeZone = zone }
    }

    private func load() async {
        do {
            let latest = try await api.listConnections()
            let changed = latest != connections
            // Unchanged polls leave the list alone, so home doesn't redraw and the cache isn't rewritten.
            if changed {
                connections = latest
                if let data = try? JSONEncoder().encode(latest) {
                    defaults.set(data, forKey: Self.connectionsCacheKey)
                }
            }
            if !hasLoadedConnections { reorderByRecency() }
            hasLoadedConnections = true
            connectionsLoadFailed = false
            noteReachable()
            // What someone sent you first; housekeeping after.
            await showUnseenIfVisible()
            await retryDeviceToken()
            await registerWidgetToken()
            await reportTimeZone()
            await loadRecapStatus()
            // A new doodle changes the list (its last Psst), so an unchanged poll
            // doesn't need to download the drawing again.
            if changed || !publishedDoodle {
                await publishDoodle()
                publishedDoodle = true
            }
        } catch APIError.offline {
            connectionsLoadFailed = true
            noteUnreachable()
        } catch APIError.signedOut {
            // Before the first unlock the keychain can't be read: that isn't signed out.
            guard UIApplication.shared.isProtectedDataAvailable else { connectionsLoadFailed = true; return }
            resetLocalAccount()
        } catch {
            connectionsLoadFailed = true
            // Preserve the cached list while showing that it could not refresh.
        }
    }

    /// Plays each connection's newest unseen signal on its row, then reports them seen.
    /// Then welcomes anyone new.
    /// Overlapping calls (first load and home appearing) share one request.
    func showUnseenIfVisible() async {
        guard isHomeVisible else { return welcomeNewConnections() }
        if let inFlight = unseenTask { return await inFlight.value }
        let task = Task {
            if isHomeVisible, let unseen = try? await api.listUnseen(), !unseen.isEmpty { await show(unseen) }
            welcomeNewConnections()
        }
        unseenTask = task
        await task.value
        unseenTask = nil
    }

    @ObservationIgnored private var unseenTask: Task<Void, Never>?

    /// Option J2: a person who just became tappable gets a full-screen welcome,
    /// once, while home is on screen. People already there on first launch don't.
    func welcomeNewConnections() {
        guard hasLoadedConnections else { return }
        let ids = connections.map(\.id.uuidString)
        guard var welcomed = defaults.stringArray(forKey: Self.welcomedKey).map(Set.init) else {
            defaults.set(ids, forKey: Self.welcomedKey)
            return
        }
        // Anyone who already exchanged a signal needs no welcome.
        for connection in connections where connection.lastEventId != nil {
            welcomed.insert(connection.id.uuidString)
        }
        if isHomeVisible, arrival == nil,
           let new = connections.last(where: { !welcomed.contains($0.id.uuidString) }) {
            welcomed.insert(new.id.uuidString)
            arrival = Arrival(id: new.id, connectionID: new.id, senderName: new.otherName, kind: .joined)
        }
        defaults.set(Array(welcomed), forKey: Self.welcomedKey)
    }

    private func show(_ unseen: [UnseenSignal]) async {
        var newest: [UUID: UnseenSignal] = [:]
        for signal in unseen where newest[signal.connectionId].map({ signal.createdAt > $0.createdAt }) ?? true {
            newest[signal.connectionId] = signal
        }
        for (connectionID, signal) in newest where connections.contains(where: { $0.id == connectionID }) {
            play(EffectTrigger(id: signal.id, signal: signal.signal), on: connectionID)
        }
        // MA2: one full-screen moment per sender, one after another, newest last.
        let senders = newest.values
            .filter { s in connections.contains { $0.id == s.connectionId } }
            .sorted { $0.createdAt < $1.createdAt }
        let many = senders.count > 1
        let moments = senders.enumerated().map { index, s in
            Arrival(id: s.id, connectionID: s.connectionId, senderName: s.senderName,
                    kind: s.signal == .superPsst ? .superPsst : s.signal == .doodle ? .doodle : (s.sameMoment == true ? .sameMoment : .signal),
                    doodle: s.doodle,
                    position: many ? index + 1 : nil, total: many ? senders.count : nil,
                    note: heldPsstConnections.remove(s.connectionId) == nil ? nil
                        : Self.heldNote(doodle: s.signal == .doodle, when: PersonRow.lowercasedStart(ExchangeTime.label(s.createdAt, now: now()))),
                    word: PsstWord.shown(s.word),
                    prompt: s.signal == .doodle ? s.prompt : nil)
        }
        // "Seen" is reported when each sender's moment is actually on screen, not
        // when it's queued: three senders at once aren't all seen in the first second.
        for sender in senders {
            pendingAcks[sender.id] = unseen.filter { $0.connectionId == sender.connectionId }.map(\.id)
        }
        // Already shown (its "seen" report failed): report it now, don't show it twice.
        let alreadyShown = moments.filter { displayed.contains($0.id) }
        for moment in alreadyShown {
            if let ids = pendingAcks.removeValue(forKey: moment.id) { await ack(ids) }
        }
        let waiting = Set(arrivalQueue.map(\.id) + [arrival?.id].compactMap { $0 })
        let fresh = moments.filter { !displayed.contains($0.id) && !waiting.contains($0.id) }
        if arrival == nil, let first = fresh.first {
            arrival = first
            arrivalQueue = Array(fresh.dropFirst())
        } else {
            arrivalQueue += fresh
        }
        await ackTask?.value
    }

    private func arrivalShown(_ shown: Arrival) {
        displayed.insert(shown.id)
        guard let ids = pendingAcks.removeValue(forKey: shown.id) else { return }
        ackTask = Task { await ack(ids) }
    }

    /// Waits for the latest "seen" report (tests).
    func waitForAcks() async { await ackTask?.value }

    private func ack(_ ids: [UUID]) async {
        if (try? await api.ackSignals(ids)) != nil, let updated = try? await api.listConnections(),
           updated != connections {
            connections = updated
        }
    }

    private func play(_ trigger: EffectTrigger, on connectionID: UUID) {
        effects[connectionID] = trigger
        latestEffect = trigger
    }

    // MARK: Tap-and-hold tip (Y3)

    /// Shown once, over home, the first time there's someone to tap and no
    /// full-screen moment is playing.
    var showsCoach: Bool {
        !coachDismissed && !connections.isEmpty && arrival == nil
    }

    private(set) var coachDismissed = false

    // MARK: Doodle tip (owner pick 1B, 16 Oct 2026)

    /// "Hold a band to doodle", once, over home, like the first tip.
    var showsDoodleTip: Bool {
        doodleTipEligible && !doodleTipDismissed && !connections.isEmpty && arrival == nil
    }

    private(set) var doodleTipDismissed = false
    @ObservationIgnored private var doodleTipEligible = false

    func dismissDoodleTip() {
        promptedThisVisit = true
        doodleTipDismissed = true
        defaults.set(true, forKey: Self.doodleTipKey)
    }

    func dismissFeatureIntro() {
        featureIntroSeen = true
        defaults.set(true, forKey: Self.featureIntroKey)
    }

    func dismissSuperHint() {
        superHintSeen = true
        defaults.set(true, forKey: Self.superHintKey)
    }

    func dismissCoach() {
        if !isExistingUser { dismissSuperHint(); dismissFeatureIntro() }
        promptedThisVisit = true
        coachDismissed = true
        defaults.set(true, forKey: Self.coachKey)
    }

    // MARK: One-time asks, one at a time (1.0.9 picks 3A, 4A, 5A; 10 Nov 2026)

    static let whatsNewKey = "psst.live.whatsNew.109"
    static let joinedByInviteKey = "psst.live.joinedByInvite"
    static let firstExchangeKey = "psst.live.firstTwoWayExchange"
    static let notificationAskPendingKey = "psst.live.notificationAsk.pending"
    static let widgetTipEligibleKey = "psst.live.widgetTip.eligible"
    static let widgetTipPendingKey = "psst.live.widgetTip.pending"
    static let widgetTipShownKey = "psst.live.widgetTip.shown"
    static let streakSaverOfferedKey = "psst.live.streakSaver.offered"
    static let streakSaverPendingKey = "psst.live.streakSaver.pending"

    /// "New in Psst" (4A): seen, or not needed (an account made on this version).
    private(set) var whatsNewSeen = false
    /// Something one-time (a tip, an ask, What's new) already showed since Psst last
    /// came to the front. The next one waits for a later visit, so two never stack.
    private(set) var promptedThisVisit = false
    /// 3A: a joiner just had their first two-way Psst; home asks about notifications
    /// once (the same card as after sharing a Psst link), if iOS still has no answer.
    private(set) var notificationAskDue = false
    /// 4A: the person of your first two-way Psst, for the one-time widget tip.
    private(set) var widgetTip: WidgetTipPerson?
    /// 5A: a streak just reached 3 for the first time; home offers the streak saver once.
    private(set) var streakSaverOffer: UUID?
    /// The streak saver on the server (5A); nil until known.
    private(set) var streakSaver: StreakSaverStatus?

    /// Existing users see "New in Psst" once after updating (4A). Never in UI test
    /// runs, whose made-up accounts all look like existing ones.
    var whatsNewDue: Bool { isExistingUser && !whatsNewSeen && !Self.isUITest }

    /// A one-time thing is on screen now; nothing else one-time shows this visit.
    func notePrompted() { promptedThisVisit = true }

    /// Psst went to the background: the next visit may show the next one-time thing.
    func startNewVisit() {
        promptedThisVisit = false
        reviewRequestedThisVisit = false
        // An unanswered card doesn't come back on a later visit: it was its one showing.
        if plusPromo != nil, defaults.bool(forKey: Self.plusPromoKey) { plusPromo = nil }
    }

    func dismissWhatsNew() {
        whatsNewSeen = true
        defaults.set(true, forKey: Self.whatsNewKey)
    }

    /// The card was shown (or iOS already has an answer): never asked this way again.
    func finishNotificationAsk() {
        notificationAskDue = false
        defaults.removeObject(forKey: Self.notificationAskPendingKey)
    }

    func dismissWidgetTip() {
        widgetTip = nil
        defaults.removeObject(forKey: Self.widgetTipPendingKey)
        defaults.set(true, forKey: Self.widgetTipShownKey)
    }

    /// Offered once ever, whatever the answer.
    func finishStreakSaverOffer() {
        streakSaverOffer = nil
        defaults.removeObject(forKey: Self.streakSaverPendingKey)
        defaults.set(true, forKey: Self.streakSaverOfferedKey)
    }

    @discardableResult
    func loadStreakSaver() async -> StreakSaverStatus? {
        if let status = try? await api.streakSaverStatus() { streakSaver = status }
        return streakSaver
    }

    /// Turns the 8 PM streak reminder on or off. Returns false if the server didn't take it.
    @discardableResult
    func setStreakReminders(_ enabled: Bool) async -> Bool {
        do {
            try await api.setStreakReminders(enabled)
            if let status = streakSaver {
                streakSaver = StreakSaverStatus(enabled: enabled, unlimited: status.unlimited, freezesLeft: status.freezesLeft)
            }
            await loadStreakSaver()
            return true
        } catch {
            return false
        }
    }

    private func offerStreakSaver(_ connectionID: UUID) {
        guard !Self.isUITest, !defaults.bool(forKey: Self.streakSaverOfferedKey), streakSaverOffer == nil else { return }
        streakSaverOffer = connectionID
        defaults.set(connectionID.uuidString, forKey: Self.streakSaverPendingKey)
    }

    /// The first time this phone sees a two-way Psst (one of you pssted, the other
    /// pssted back, or a streak day began): 3A and 4A wait for this moment.
    private func noteFirstExchange(from old: [ConnectionSummary], to new: [ConnectionSummary]) {
        guard !Self.isUITest, !defaults.bool(forKey: Self.firstExchangeKey),
              let exchange = Self.firstTwoWayExchange(from: old, to: new) else { return }
        defaults.set(true, forKey: Self.firstExchangeKey)
        if defaults.bool(forKey: Self.joinedByInviteKey) {
            notificationAskDue = true
            defaults.set(true, forKey: Self.notificationAskPendingKey)
        }
        if defaults.bool(forKey: Self.widgetTipEligibleKey), !defaults.bool(forKey: Self.widgetTipShownKey) {
            let tip = WidgetTipPerson(connectionID: exchange.connectionID, theirLastPsst: exchange.theirLastPsst ?? now())
            widgetTip = tip
            defaults.set(tip.saved, forKey: Self.widgetTipPendingKey)
        }
    }

    /// A person whose latest Psst changed direction (theirs, then yours, or the other
    /// way round) or whose streak began, between two lists; with when they last
    /// pssted you, if known.
    nonisolated static func firstTwoWayExchange(from old: [ConnectionSummary], to new: [ConnectionSummary])
        -> (connectionID: UUID, theirLastPsst: Date?)? {
        let before = Dictionary(old.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for connection in new {
            guard let previous = before[connection.id] else { continue }
            let flipped = previous.lastEventId != nil && connection.lastEventId != previous.lastEventId
                && previous.lastFromMe != nil && connection.lastFromMe != nil
                && previous.lastFromMe != connection.lastFromMe
            let streakBegan = (connection.streakDays ?? 0) > 0 && (previous.streakDays ?? 0) == 0
            guard flipped || streakBegan else { continue }
            let theirs = connection.lastFromMe == false ? connection.lastCreatedAt
                : previous.lastFromMe == false ? previous.lastCreatedAt : nil
            return (connection.id, theirs)
        }
        return nil
    }

    // MARK: Order (O2, plus dragging)

    /// Pinned people first in the order placed, then new people, then everyone
    /// else most recent first.
    /// Worked out when the people or their order change, not on every read, so a
    /// long list isn't re-sorted each time home redraws.
    private(set) var orderedConnections: [ConnectionSummary] = []

    private func reorder() {
        let byID = Dictionary(connections.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let pinnedIDs = Set(pinnedOrder)
        let pinned = pinnedOrder.compactMap { byID[$0] }
        let known = recencyOrder.filter { byID[$0] != nil && !pinnedIDs.contains($0) }
        let knownIDs = Set(known)
        let new = Self.byRecency(connections.filter { !pinnedIDs.contains($0.id) && !knownIDs.contains($0.id) })
        orderedConnections = pinned + new + known.compactMap { byID[$0] }
    }

    /// Called when home appears, never mid-tapping.
    func reorderByRecency() {
        recencyOrder = Self.byRecency(connections).map(\.id)
    }

    static func byRecency(_ list: [ConnectionSummary]) -> [ConnectionSummary] {
        list.sorted { a, b in
            let (x, y) = (a.lastCreatedAt ?? .distantPast, b.lastCreatedAt ?? .distantPast)
            return x != y ? x > y : a.otherName.localizedStandardCompare(b.otherName) == .orderedAscending
        }
    }

    /// Dropping one band onto another takes that band's place. The moved person,
    /// and everyone above the lowest placed person, stays where they are.
    func move(_ id: UUID, onto target: UUID) {
        var ids = orderedConnections.map(\.id)
        guard id != target, let from = ids.firstIndex(of: id), let to = ids.firstIndex(of: target) else { return }
        ids.remove(at: from)
        ids.insert(id, at: to)
        let placed = Set(pinnedOrder).union([id])
        let lowest = ids.lastIndex { placed.contains($0) } ?? to
        pinnedOrder = Array(ids.prefix(through: lowest))
        defaults.set(pinnedOrder.map(\.uuidString), forKey: Self.pinnedOrderKey)
    }

    /// VoiceOver's Move up / Move down.
    func move(_ id: UUID, by offset: Int) {
        let ids = orderedConnections.map(\.id)
        guard let index = ids.firstIndex(of: id), ids.indices.contains(index + offset) else { return }
        move(id, onto: ids[index + offset])
    }

    func resetOrder() {
        pinnedOrder = []
        defaults.removeObject(forKey: Self.pinnedOrderKey)
        defaults.removeObject(forKey: Self.coachKey)
        coachDismissed = false
        reorderByRecency()
    }

    // MARK: Sending

    func status(for connection: ConnectionSummary) -> LiveRowStatus {
        switch sendStates[connection.id] {
        case .sending(_, let signal): return .sending(signal)
        case .sent(_, let signal): return .sent(signal)
        case .failed(_, let signal, .retry): return .notSent(signal)
        case .failed(_, let signal, .rateLimited):
            if let until = pausedUntil[connection.id], until > now() { return .paused(signal, until: until) }
        case nil: break
        }
        guard let last = connection.lastSignal, let fromMe = connection.lastFromMe else {
            return .ready(.psst)
        }
        if !fromMe { return .received(from: connection.otherName, last) }
        return connection.lastSeenAt == nil ? .sentEarlier(last) : .seen(last)
    }

    /// The row tap. Ignored while a send is in flight; a failed send is retried
    /// with its original event ID so the server can't store it twice.
    @discardableResult
    func tap(_ connection: ConnectionSummary) -> Task<Void, Never>? {
        let id = connection.id
        switch sendStates[id] {
        case .sending:
            return nil
        case .failed(let eventID, let signal, let reason):
            if reason == .rateLimited, let until = pausedUntil[id], until > now() { return nil }
            lastTapAt[id] = now()
            return Task { await send(connectionID: id, eventID: eventID, signal: signal) }
        case .sent, nil:
            if let last = lastTapAt[id], now().timeIntervalSince(last) < Self.minimumTapInterval {
                return nil
            }
            lastTapAt[id] = now()
            return Task { await send(connectionID: id, eventID: UUID(), signal: .psst) }
        }
    }

    @discardableResult
    func sendSuper(_ connection: ConnectionSummary) -> Task<Void, Never>? {
        // A pending/failed send must be resolved first; never replace its retry ID.
        guard sendStates[connection.id] == nil || {
            if case .sent = sendStates[connection.id] { return true }; return false
        }() else { return nil }
        if let until = pausedUntil[connection.id], until > now() { return nil }
        let eventID = UUID()
        sendStates[connection.id] = .sending(eventID: eventID, signal: .superPsst)
        return Task { await send(connectionID: connection.id, eventID: eventID, signal: .superPsst) }
    }

    /// A doodle (1A): sent like a Super Psst, with its strokes kept for a retry.
    /// nil when nothing was sent (a send to them is still going, or they're paused):
    /// the pad stays open so the drawing isn't lost. It may replace a failed send.
    /// `prompt`: today's prompt shown on the pad (1.0.13, 1A); the doodle answers it.
    @discardableResult
    func sendDoodle(_ connection: ConnectionSummary, strokes: DoodleStrokes, prompt: Int? = nil) -> Task<Void, Never>? {
        guard !strokes.isEmpty, sendStates[connection.id] == nil || {
            switch sendStates[connection.id] {
            case .sent, .failed: return true
            default: return false
            }
        }() else { return nil }
        if let until = pausedUntil[connection.id], until > now() { return nil }
        if case .failed(let failedID, .doodle, _) = sendStates[connection.id] {
            doodleStrokes[failedID] = nil
            doodlePrompts[failedID] = nil
        }
        let eventID = UUID()
        doodleStrokes[eventID] = strokes
        doodlePrompts[eventID] = prompt
        sendStates[connection.id] = .sending(eventID: eventID, signal: .doodle)
        return Task { await send(connectionID: connection.id, eventID: eventID, signal: .doodle) }
    }

    /// Strokes of doodles not yet accepted, so a retry sends the same drawing.
    @ObservationIgnored private var doodleStrokes: [UUID: DoodleStrokes] = [:]
    /// The daily prompt each of those answers, if any (1.0.13).
    @ObservationIgnored private var doodlePrompts: [UUID: Int] = [:]

    func send(connectionID: UUID, eventID: UUID, signal: Signal) async {
        sendStates[connectionID] = .sending(eventID: eventID, signal: signal)
        do {
            let result: SendResult
            if signal == .doodle, let strokes = doodleStrokes[eventID] {
                let prompt = doodlePrompts[eventID]
                result = try await api.sendDoodle(eventID: eventID, connectionID: connectionID, strokes: strokes, prompt: prompt)
                doodleStrokes[eventID] = nil
                doodlePrompts[eventID] = nil
                // Answering today's prompt (to anyone) puts it away for the day (1A).
                if let prompt, prompt == DailyPrompt.number(for: now()) { notePromptAnswered() }
            } else {
                result = try await api.sendSignal(eventID: eventID, connectionID: connectionID, signal: signal == .doodle ? .psst : signal)
            }
            noteReachable()
            // Acceptance includes the authoritative timestamp, even if the
            // subsequent list refresh fails. Never synthesize a sent time.
            connections = connections.map { connection in
                guard connection.id == connectionID,
                      connection.lastCreatedAt.map({ $0 <= result.createdAt }) ?? true else { return connection }
                return ConnectionSummary(connectionId: connection.id, otherId: connection.otherId,
                    otherName: connection.otherName, lastEventId: result.id, lastFromMe: true,
                    lastEffect: signal.rawValue, lastCreatedAt: result.createdAt, lastSeenAt: nil,
                    unseenCount: connection.unseenCount, streakDays: connection.streakDays)
            }
            if result.sameMoment == true, let name = connections.first(where: { $0.id == connectionID })?.otherName {
                let moment = Arrival(id: eventID, connectionID: connectionID, senderName: name, kind: .sameMoment)
                // Never cut off a moment that's on screen (it was already reported seen): this one plays next.
                if arrival == nil { arrival = moment } else { arrivalQueue.insert(moment, at: 0) }
            }
            sendStates[connectionID] = .sent(eventID: eventID, signal: signal)
            if defaults.object(forKey: Self.firstPsstKey) == nil { defaults.set(now(), forKey: Self.firstPsstKey) }
            play(EffectTrigger(id: eventID, signal: signal), on: connectionID)
            if let updated = try? await api.listConnections() { connections = updated }
            // Pssting someone back takes their doodle off your widget (5A).
            if WidgetBridge.showsDoodle(from: connectionID) { await publishDoodle() }
            try? await Task.sleep(for: sentDisplayDuration)
            if sendStates[connectionID] == .sent(eventID: eventID, signal: signal) {
                sendStates[connectionID] = nil
            }
        } catch APIError.server(_, "not_connected") {
            let name = connections.first { $0.id == connectionID }?.otherName
            sendStates[connectionID] = nil
            connections.removeAll { $0.id == connectionID }
            notice = name.map { String(localized: "\($0) isn't here any more.") } ?? String(localized: "That person isn't here any more.")
        } catch APIError.server(_, "super_daily_limit") {
            noteReachable()
            sendStates[connectionID] = nil
            notice = String(localized: "Today's Super Psst is used. Tap the cat on a band to see when it resets.")
        } catch APIError.server(_, "invalid_doodle") {
            // The same strokes would fail again; never offer a retry that can't work.
            doodleStrokes[eventID] = nil
            doodlePrompts[eventID] = nil
            sendStates[connectionID] = nil
            failedDoodle = connectionID
        } catch APIError.server(429, _) {
            noteReachable()
            pausedUntil[connectionID] = now().addingTimeInterval(Self.pauseDuration)
            sendStates[connectionID] = .failed(eventID: eventID, signal: signal, reason: .rateLimited)
        } catch APIError.signedOut {
            doodleStrokes[eventID] = nil
            doodlePrompts[eventID] = nil
            sendStates[connectionID] = nil
            resetLocalAccount()
        } catch {
            if case APIError.offline? = error as? APIError { noteUnreachable() }
            sendStates[connectionID] = .failed(eventID: eventID, signal: signal, reason: .retry)
        }
    }

    // MARK: Connections

    func remove(_ connection: ConnectionSummary) async throws {
        try await api.removeConnection(connection.id)
        connections.removeAll { $0.id == connection.id }
        sendStates[connection.id] = nil
        if WidgetBridge.showsDoodle(from: connection.id) { await publishDoodle() }
    }

    func block(_ connection: ConnectionSummary) async throws {
        try await api.blockUser(connection.otherId)
        connections.removeAll { $0.id == connection.id }
        sendStates[connection.id] = nil
        if WidgetBridge.showsDoodle(from: connection.id) { await publishDoodle() }
    }

    /// Reporting also blocks, on the server. `eventID`: the doodle reported from its
    /// ••• menu, kept with the report as evidence (12A); nil from a band or Settings.
    func report(_ connection: ConnectionSummary, eventID: UUID? = nil) async throws {
        try await api.reportUser(connection.otherId, eventID: eventID)
        connections.removeAll { $0.id == connection.id }
        sendStates[connection.id] = nil
        if WidgetBridge.showsDoodle(from: connection.id) { await publishDoodle() }
    }

    func acceptInvite(code: String) async throws -> UUID? {
        let result = try await api.acceptInvite(code: code)
        // A joiner (3A): after their first two-way Psst, Psst asks once about notifications.
        defaults.set(true, forKey: Self.joinedByInviteKey)
        if result.heldPsst == true, let id = result.connectionId { heldPsstConnections.insert(id) }
        await refresh()
        return result.connectionId
    }

    /// Joined through a Psst that was the invite (5A): its arrival says it was sent
    /// before they had Psst.
    @ObservationIgnored private var heldPsstConnections: Set<UUID> = []

    // MARK: Notifications

    @ObservationIgnored private var reportedNotificationStatus: Bool?

    /// Measurement (docs/METRICS.md): tells the server whether notifications
    /// are on, only when it changes. Nothing else about the device is sent.
    func reportNotificationStatus(enabled: Bool) async {
        guard enabled != reportedNotificationStatus, api.isSignedIn else { return }
        if (try? await api.setNotificationStatus(enabled)) != nil {
            reportedNotificationStatus = enabled
        }
    }

    func registerDeviceToken(_ token: String) async {
        if token != pendingDeviceToken {
            pendingDeviceToken = token
            tokenFailures = 0
            tokenRetryAt = .distantPast
        }
        await retryDeviceToken()
    }

    private func retryDeviceToken() async {
        guard !registeringToken, networkAvailable, api.isSignedIn,
              defaults.bool(forKey: Self.profileKey), now() >= tokenRetryAt,
              let token = pendingDeviceToken, token != lastRegisteredToken else { return }
        registeringToken = true
        let generation = accountGeneration
        do {
            try await api.registerDeviceToken(token, environment: AppConfig.pushEnvironment)
            guard generation == accountGeneration else { registeringToken = false; return }
            lastRegisteredToken = token
            tokenFailures = 0
            tokenRetryAt = .distantPast
        } catch {
            if generation == accountGeneration, pendingDeviceToken == token {
                tokenFailures += 1
                tokenRetryAt = now().addingTimeInterval(min(300, 15 * pow(2, Double(min(tokenFailures - 1, 5)))))
            }
        }
        registeringToken = false
        // A newer APNs token may have arrived while this request was suspended.
        if generation == accountGeneration, pendingDeviceToken != token { await retryDeviceToken() }
    }

    // MARK: Widget read pass

    @ObservationIgnored private var triedWidgetToken = false

    /// Registers the widget's read token once per launch (and again for a new
    /// account) until the server has it; WidgetReadToken remembers success.
    private func registerWidgetToken() async {
        guard !triedWidgetToken, defaults.bool(forKey: Self.profileKey), let account = api.accountID else { return }
        triedWidgetToken = true
        await WidgetReadToken.register(for: account, api: api)
    }

    /// The person opened a notification: it was displayed, so it counts as seen.
    func openedNotification(_ payload: SignalPayload) async {
        try? await api.ackSignals([payload.eventID])
        let signal: Signal = payload.signal == .superPsst && defaults.object(forKey: "psst.superEffectsEnabled") as? Bool == false ? .psst : payload.signal
        play(EffectTrigger(id: payload.eventID, signal: signal), on: payload.connectionID)
        await refresh()
        guard !displayed.contains(payload.eventID) else { return }
        if let sender = connections.first(where: { $0.id == payload.connectionID }) {
            var drawing: DoodleStrokes?
            var prompt: Int?
            if signal == .doodle, let latest = try? await api.latestDoodle(), latest.eventId == payload.eventID {
                drawing = latest.doodle
                prompt = latest.prompt
            }
            let opened = Arrival(id: payload.eventID, connectionID: sender.id, senderName: sender.otherName,
                                 kind: signal == .superPsst ? .superPsst : signal == .doodle ? .doodle : (payload.sameMoment ? .sameMoment : .signal),
                                 doodle: drawing, word: payload.word, prompt: prompt)
            // Never cut off a moment that's on screen: the opened one plays next.
            if arrival == nil {
                arrival = opened
            } else if arrival?.id != opened.id {
                arrivalQueue.removeAll { $0.id == opened.id }
                arrivalQueue.insert(opened, at: 0)
            }
        }
    }

    /// A band tapped on the home-screen widget: send that person a Psst, the
    /// same as tapping their band at home (same pacing and retry rules).
    func psstFromWidget(_ connectionID: UUID) async {
        if !connections.contains(where: { $0.id == connectionID }) { await refresh() }
        if let connection = connections.first(where: { $0.id == connectionID }) {
            await tap(connection)?.value
        }
    }

    /// The current moment finished (or was tapped): show the next sender, if any.
    func nextArrival() {
        if let closing = arrival, closing.kind == .sameMoment {
            noteHappyMoment()
            // 6A: so can a SAME MOMENT.
            if let id = closing.connectionID { notePlusPromoMoment(connectionID: id, name: closing.senderName) }
        }
        arrival = arrivalQueue.isEmpty ? nil : arrivalQueue.removeFirst()
    }

    /// Psst asks for a rating after something that felt good, never in someone's
    /// first days (a newcomer's first moment is often a doodle), and only as often as
    /// reviewAllowed says. Home requests it, then calls didRequestReview().
    private func noteHappyMoment() {
        let firstPsst = defaults.object(forKey: Self.firstPsstKey) as? Date
        guard Self.reviewAllowed(asks: defaults.array(forKey: Self.reviewAsksKey) as? [Double] ?? [],
                                 askedVersion: defaults.string(forKey: Self.reviewAskedVersionKey),
                                 version: Self.currentVersion, since: firstPsst ?? firstSeen, now: now())
        else { return }
        reviewDue = !Self.isUITest
    }

    /// A two-way Psst (one of you pssted, the other pssted back, or a streak day began).
    private func noteExchangeForRating(from old: [ConnectionSummary], to new: [ConnectionSummary]) {
        guard !old.isEmpty, Self.firstTwoWayExchange(from: old, to: new) != nil else { return }
        noteHappyMoment()
    }

    /// Home has just requested the rating prompt: remember when and in which version.
    func didRequestReview() {
        reviewDue = false
        reviewRequestedThisVisit = true
        let time = now().timeIntervalSince1970
        let asks = (defaults.array(forKey: Self.reviewAsksKey) as? [Double] ?? []).filter { time - $0 < 365 * 86_400 }
        defaults.set(asks + [time], forKey: Self.reviewAsksKey)
        defaults.set(Self.currentVersion, forKey: Self.reviewAskedVersionKey)
    }

    /// Whether the rating may be asked for now: a day since `since` (your first Psst),
    /// not yet in this version, at least 120 days since the last ask, under three a year.
    nonisolated static func reviewAllowed(asks: [Double], askedVersion: String?, version: String,
                                          since: Date, now: Date) -> Bool {
        guard now.timeIntervalSince(since) >= 86_400, askedVersion != version else { return false }
        let time = now.timeIntervalSince1970
        guard asks.filter({ time - $0 < 365 * 86_400 }).count < 3 else { return false }
        if let last = asks.max(), time - last < 120 * 86_400 { return false }
        return true
    }

    /// Tapping the arrival sends a Psst back to that person. Tapping a same
    /// moment just closes it: you've both already pssted.
    func psstBack(_ arrival: Arrival) {
        // Pssting back a doodle is the happy moment; closing, hiding, blocking or reporting one isn't.
        if arrival.kind == .doodle { noteHappyMoment() }
        nextArrival()
        guard arrival.kind != .sameMoment else { return }
        if let connection = connections.first(where: { $0.id == arrival.connectionID }) {
            tap(connection)
        }
    }

    /// "Psst back" from a notification. The reply's ID derives from the original,
    /// so a repeated action can't send twice. Returns false if it wasn't sent.
    func sendBack(_ payload: SignalPayload) async -> Bool {
        try? await api.ackSignals([payload.eventID])
        let reply = UUID.reply(to: payload.eventID)
        for attempt in 0..<2 {
            do {
                _ = try await api.sendSignal(eventID: reply, connectionID: payload.connectionID, signal: .psst)
                if WidgetBridge.showsDoodle(from: payload.connectionID) { await publishDoodle() }
                return true
            } catch APIError.offline where attempt == 0 {
                // One more try shortly: the reply ID is fixed, so it can't send twice.
                try? await Task.sleep(for: sendBackRetryDelay)
            } catch APIError.server(let status, _) where status >= 500 && attempt == 0 {
                try? await Task.sleep(for: sendBackRetryDelay)
            } catch {
                return false
            }
        }
        return false
    }

    // MARK: Daily doodle prompt (1.0.13, owner picks 1A 2A 3A, 22 Dec 2026)

    /// Shows the prompt in screenshot and UI test runs, which otherwise never show it.
    static let showsPromptInUITest = ProcessInfo.processInfo.arguments.contains("-PsstUITestPrompt")

    /// The day (DailyPrompt.day) today's prompt was last answered on this phone.
    private(set) var promptAnsweredDay: Int?

    /// Today's prompt while it's unanswered on this phone: home's TODAY strip and the
    /// doodle pad show it. Never in screenshot or UI test runs unless they ask.
    var todaysPrompt: DailyPrompt? {
        guard !Self.isUITest || Self.showsPromptInUITest else { return nil }
        let today = now()
        guard promptAnsweredDay != DailyPrompt.day(for: today) else { return nil }
        return DailyPrompt.today(today)
    }

    /// A doodle carrying today's prompt was accepted: the strip goes away until tomorrow.
    func notePromptAnswered() {
        DailyPrompt.markAnswered(on: now(), defaults: defaults)
        promptAnsweredDay = DailyPrompt.day(for: now())
    }

    // MARK: Psst+ for two card (1.0.13, owner pick 6A, 22 Dec 2026)

    /// Set once the card has shown (or been closed): at most once ever per install.
    static let plusPromoKey = "psst.plus.promoShown"

    /// The person of the happy moment the card names ("for you and Mia").
    struct PlusPromo: Equatable {
        let connectionID: UUID
        let name: String
    }

    /// The card waiting to show on home; nil for none.
    private(set) var plusPromo: PlusPromo?
    /// Home keeps this current: no card for anyone with Psst+, their own or shared.
    @ObservationIgnored var hasPlus = false
    /// The rating prompt was requested on this visit: the card waits for a later moment.
    @ObservationIgnored private var reviewRequestedThisVisit = false

    /// Whether a happy moment may bring the card: never shown before, no Psst+, not in
    /// screenshot runs, not when the rating prompt is (or just was) being asked, and
    /// never on a visit that already had a one-time thing.
    nonisolated static func plusPromoAllowed(shownBefore: Bool, hasPlus: Bool, uiTest: Bool,
                                             ratingAsked: Bool, promptedThisVisit: Bool) -> Bool {
        !shownBefore && !hasPlus && !uiTest && !ratingAsked && !promptedThisVisit
    }

    /// A streak reached 7 days, or a SAME MOMENT closed.
    private func notePlusPromoMoment(connectionID: UUID, name: String) {
        guard plusPromo == nil,
              Self.plusPromoAllowed(shownBefore: defaults.bool(forKey: Self.plusPromoKey), hasPlus: hasPlus,
                                    uiTest: Self.isUITest, ratingAsked: reviewDue || reviewRequestedThisVisit,
                                    promptedThisVisit: promptedThisVisit)
        else { return }
        plusPromo = PlusPromo(connectionID: connectionID, name: name)
    }

    /// The card is on screen: that was its one showing.
    func plusPromoShown() {
        guard !defaults.bool(forKey: Self.plusPromoKey) else { return }
        defaults.set(true, forKey: Self.plusPromoKey)
        promptedThisVisit = true
    }

    /// See Psst+ or Not now: the card goes, for good.
    func dismissPlusPromo() {
        defaults.set(true, forKey: Self.plusPromoKey)
        plusPromo = nil
    }

    // MARK: Account

    func deleteAccount() async throws {
        try await api.deleteAccount()
        resetLocalAccount()
    }

    private func resetLocalAccount() {
        api.signOutLocally()
        defaults.removeObject(forKey: Self.profileKey)
        defaults.removeObject(forKey: Self.welcomedKey)
        defaults.removeObject(forKey: Self.pinnedOrderKey)
        defaults.removeObject(forKey: Self.myNameKey)
        defaults.removeObject(forKey: Self.connectionsCacheKey)
        defaults.removeObject(forKey: Self.activityCacheKey)
        for key in [Self.joinedByInviteKey, Self.firstExchangeKey, Self.notificationAskPendingKey,
                    Self.widgetTipEligibleKey, Self.widgetTipPendingKey, Self.widgetTipShownKey,
                    Self.streakSaverOfferedKey, Self.streakSaverPendingKey] {
            defaults.removeObject(forKey: key)
        }
        notificationAskDue = false
        widgetTip = nil
        streakSaverOffer = nil
        streakSaver = nil
        focusConnectionID = nil
        activity = []
        streakMoments = [:]
        reportedTimeZone = nil
        recapEnabled = nil
        showingRecap = false
        loadedRecapStatus = false
        myName = nil
        pinnedOrder = []
        recencyOrder = []
        isExistingUser = false
        defaults.removeObject(forKey: Self.coachKey)
        coachDismissed = false
        defaults.removeObject(forKey: Self.doodleTipKey)
        doodleTipDismissed = false
        doodleTipEligible = false
        arrival = nil
        arrivalQueue = []
        pendingAcks = [:]
        displayed = []
        failedDoodle = nil
        defaults.removeObject(forKey: "psst.plus.word")
        pausedUntil = [:]
        connections = []
        sendStates = [:]
        effects = [:]
        hasLoadedConnections = false
        lastRegisteredToken = nil
        pendingDeviceToken = nil
        tokenFailures = 0
        tokenRetryAt = .distantPast
        accountGeneration += 1
        triedWidgetToken = false
        connectionsLoadFailed = false
        phase = .needsName
        // No names left behind on the Home Screen or Lock Screen.
        WidgetBridge.forgetWidgetState()
        WidgetBridge.publish([], unlocked: false, everyone: [])
        WidgetBridge.publishDoodle(nil)
        WidgetReadToken.clear()
    }
}
