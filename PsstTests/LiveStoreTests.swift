import XCTest
@testable import Psst

@MainActor
final class FakeAPI: PsstAPI {
    var isSignedIn = true
    var connections: [ConnectionSummary] = []
    var activityRows: [ActivitySummary] = []
    var recapStatus: WeeklyRecapStatus?
    var recapSettings: [Bool] = []
    var activityError: Error?
    var unseen: [UnseenSignal] = []
    var sentEventIDs: [UUID] = []
    var sentSignals: [Signal] = []
    var acked: [UUID] = []
    var sendError: Error?
    var sameMoment = false
    var tokenError: Error?
    var registeredTokens: [String] = []
    var holdTokens = false
    private var heldTokens: [CheckedContinuation<Void, Never>] = []
    var pendingTokenCount: Int { heldTokens.count }
    func releaseToken() { heldTokens.removeFirst().resume() }
    var blockedPeople: [BlockedPerson] = []
    var openInvites: [OpenInvite] = []
    var blockedListError: Error?
    var invitesListError: Error?
    var listError: Error?
    var renameError: Error?
    var revokeError: Error?
    var unblockError: Error?
    var renamedNames: [String] = []
    var revokedCodes: [String] = []
    var unblockedIDs: [UUID] = []
    var holdRevokes = false
    private var heldRevokes: [CheckedContinuation<Void, Never>] = []
    var pendingRevokeCount: Int { heldRevokes.count }
    func releaseRevoke() { heldRevokes.removeFirst().resume() }
    /// When set, sends wait until `releaseSend()` is called.
    var holdSends = false
    private var held: [CheckedContinuation<Void, Never>] = []

    func weeklyRecapStatus() async throws -> WeeklyRecapStatus {
        guard let recapStatus else { throw APIError.offline }
        return recapStatus
    }
    func setWeeklyRecap(_ enabled: Bool) async throws { recapSettings.append(enabled) }
    var streakSaver: StreakSaverStatus?
    var streakReminderSettings: [Bool] = []
    func streakSaverStatus() async throws -> StreakSaverStatus {
        guard let streakSaver else { throw APIError.offline }
        return streakSaver
    }
    func setStreakReminders(_ enabled: Bool) async throws {
        streakReminderSettings.append(enabled)
        if let status = streakSaver {
            streakSaver = StreakSaverStatus(enabled: enabled, unlimited: status.unlimited, freezesLeft: status.freezesLeft)
        }
    }

    func activity(monthStart: Date) async throws -> [ActivitySummary] {
        if let activityError { throw activityError }
        return activityRows
    }

    var pendingSendCount: Int { held.count }
    func releaseSend() { held.removeFirst().resume() }

    func signUpAnonymously() async throws { isSignedIn = true }
    func setDisplayName(_ name: String) async throws {
        renamedNames.append(name)
        if let renameError { throw renameError }
    }
    var listCalls = 0
    func listConnections() async throws -> [ConnectionSummary] {
        listCalls += 1
        if let listError { throw listError }
        return connections
    }
    var unseenCalls = 0
    var requirements = AppRequirements(minBuild: 0, latestBuild: 0, latestVersion: nil)
    var requirementsError: Error?
    var reportedVersions: [String] = []
    func appRequirements() async throws -> AppRequirements {
        if let requirementsError { throw requirementsError }
        return requirements
    }
    func reportAppVersion(_ version: String, build: Int) async throws { reportedVersions.append("\(version) (\(build))") }
    func listUnseen() async throws -> [UnseenSignal] {
        unseenCalls += 1
        return unseen
    }
    func ackSignals(_ ids: [UUID]) async throws {
        acked += ids
        unseen.removeAll { ids.contains($0.id) }
    }
    func sendSignal(eventID: UUID, connectionID: UUID, signal: Signal) async throws -> SendResult {
        if holdSends { await withCheckedContinuation { held.append($0) } }
        sentEventIDs.append(eventID)
        sentSignals.append(signal)
        if let sendError { throw sendError }
        return SendResult(id: eventID, createdAt: Date(), pushStatus: "accepted", duplicate: false,
                          sameMoment: sameMoment)
    }
    /// Off by default: the fake server refuses doodles, as the protocol's default does.
    var acceptsDoodles = false
    var sentDoodlePrompts: [Int?] = []
    func sendDoodle(eventID: UUID, connectionID: UUID, strokes: DoodleStrokes, prompt: Int?) async throws -> SendResult {
        guard acceptsDoodles else { throw APIError.server(status: 503, code: "feature_unavailable") }
        sentEventIDs.append(eventID)
        sentDoodlePrompts.append(prompt)
        return SendResult(id: eventID, createdAt: Date(), pushStatus: "accepted", duplicate: false)
    }
    func createInvite() async throws -> CreatedInvite { CreatedInvite(code: "ABCDEFGH", expiresAt: Date()) }
    func previewInvite(code: String) async throws -> InvitePreview { InvitePreview(status: .pending, inviterName: "Ada") }
    func acceptInvite(code: String) async throws -> AcceptedInvite { AcceptedInvite(status: "accepted", connectionId: nil) }
    func removeConnection(_ id: UUID) async throws {}
    func blockUser(_ id: UUID) async throws {}
    func unblockUser(_ id: UUID) async throws {
        unblockedIDs.append(id)
        if let unblockError { throw unblockError }
    }
    var reports: [(user: UUID, event: UUID?)] = []
    func reportUser(_ id: UUID, eventID: UUID?) async throws { reports.append((id, eventID)) }
    func listBlocked() async throws -> [BlockedPerson] { if let blockedListError { throw blockedListError }; return blockedPeople }
    func listOpenInvites() async throws -> [OpenInvite] { if let invitesListError { throw invitesListError }; return openInvites }
    func revokeInvite(code: String) async throws {
        revokedCodes.append(code)
        if holdRevokes { await withCheckedContinuation { heldRevokes.append($0) } }
        if let revokeError { throw revokeError }
    }
    func setNotificationSound(_ file: String) async throws {}
    var reportedStatuses: [Bool] = []
    func setNotificationStatus(_ enabled: Bool) async throws { reportedStatuses.append(enabled) }
    func registerDeviceToken(_ token: String, environment: String) async throws {
        registeredTokens.append(token)
        if holdTokens { await withCheckedContinuation { heldTokens.append($0) } }
        if let tokenError { throw tokenError }
    }
    var accountID: UUID?
    var widgetTokens: [String] = []
    var widgetTokenError: Error?
    func registerWidgetToken(_ token: String) async throws {
        widgetTokens.append(token)
        if let widgetTokenError { throw widgetTokenError }
    }
    func deleteAccount() async throws { isSignedIn = false }
    func signOutLocally() { isSignedIn = false }
}

@MainActor
final class LiveStoreTests: XCTestCase {
    private var api: FakeAPI!
    private var store: LiveStore!
    private var defaults: UserDefaults!
    private var suite: String!
    private var clock = Date(timeIntervalSince1970: 1_000_000)

    private func connection(
        id: UUID = UUID(), name: String = "Ada",
        last: Signal? = nil, fromMe: Bool? = nil, seen: Bool = false, unseen: Int = 0
    ) -> ConnectionSummary {
        ConnectionSummary(
            connectionId: id, otherId: UUID(), otherName: name,
            lastEventId: last == nil ? nil : UUID(), lastFromMe: fromMe, lastEffect: last?.rawValue,
            lastCreatedAt: last == nil ? nil : Date(), lastSeenAt: seen ? Date() : nil, unseenCount: unseen)
    }

    override func setUp() async throws {
        suite = "LiveStoreTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
        api = FakeAPI()
        store = LiveStore(api: api, defaults: defaults, now: { [unowned self] in self.clock }, sentDisplayDuration: .zero, sendBackRetryDelay: .zero)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suite)
    }

    func testConnectionFailureIsVisibleAndRetryClearsIt() async {
        api.listError = APIError.server(status: 500, code: "server_error")
        await store.refresh()
        XCTAssertTrue(store.connectionsLoadFailed)
        XCTAssertFalse(store.hasLoadedConnections)
        api.listError = nil
        api.connections = [connection()]
        await store.refresh()
        XCTAssertFalse(store.connectionsLoadFailed)
        XCTAssertTrue(store.hasLoadedConnections)
        let cached = store.connections
        api.listError = APIError.offline
        await store.refresh()
        XCTAssertTrue(store.connectionsLoadFailed)
        XCTAssertEqual(store.connections, cached)
    }

    func testPushRegistrationRetriesWithBackoffAndDeduplicatesSuccess() async throws {
        try await store.createProfile(name: "Ada")
        api.tokenError = APIError.offline
        await store.registerDeviceToken("current")
        await store.refresh()
        XCTAssertEqual(api.registeredTokens, ["current"])
        clock = clock.addingTimeInterval(15)
        await store.refresh()
        XCTAssertEqual(api.registeredTokens, ["current", "current"])
        api.tokenError = nil
        clock = clock.addingTimeInterval(29)
        await store.refresh()
        XCTAssertEqual(api.registeredTokens.count, 2)
        clock = clock.addingTimeInterval(1)
        await store.refresh()
        await store.registerDeviceToken("current")
        XCTAssertEqual(api.registeredTokens.count, 3)
    }

    func testDeletingAccountForgetsFailedPushToken() async throws {
        try await store.createProfile(name: "Ada")
        api.tokenError = APIError.offline
        await store.registerDeviceToken("old-account-token")
        try await store.deleteAccount()
        api.tokenError = nil
        try await store.createProfile(name: "New")
        clock = clock.addingTimeInterval(300)
        await store.refresh()
        XCTAssertEqual(api.registeredTokens, ["old-account-token"])
        await store.registerDeviceToken("fresh-token")
        XCTAssertEqual(api.registeredTokens, ["old-account-token", "fresh-token"])
    }

    func testReconnectRetriesPendingPushTokenImmediately() async throws {
        try await store.createProfile(name: "Ada")
        api.tokenError = APIError.offline
        await store.registerDeviceToken("current")
        store.networkPathChanged(available: false)
        api.tokenError = nil
        store.networkPathChanged(available: true)
        await store.refresh()
        XCTAssertEqual(api.registeredTokens, ["current", "current"])
    }

    func testPushTokenBeforeProfileIsRetainedAndNewestTokenWinsInFlight() async throws {
        await store.registerDeviceToken("first")
        XCTAssertTrue(api.registeredTokens.isEmpty)
        try await store.createProfile(name: "Ada")
        api.holdTokens = true
        let request = Task { await store.refresh() }
        while api.pendingTokenCount == 0 { await Task.yield() }
        await store.registerDeviceToken("newest")
        await store.registerDeviceToken("newest")
        XCTAssertEqual(api.registeredTokens, ["first"])
        api.holdTokens = false
        api.releaseToken()
        await request.value
        await store.refresh()
        XCTAssertEqual(api.registeredTokens, ["first", "newest"])
    }

    // MARK: Onboarding

    func testNewInstallAsksForName() async {
        api.isSignedIn = false
        await store.start()
        XCTAssertEqual(store.phase, .needsName)
    }

    func testProfileThenNotificationChoiceThenReady() async throws {
        api.isSignedIn = false
        try await store.createProfile(name: "Ada")
        XCTAssertEqual(store.phase, .needsNotificationChoice)
        store.finishNotificationChoice()
        XCTAssertEqual(store.phase, .ready)

        let restarted = LiveStore(api: api, defaults: defaults)
        await restarted.start()
        XCTAssertEqual(restarted.phase, .ready)
    }

    func testPeopleFromLastTimeShowAtLaunchAndAreForgottenOnDelete() async throws {
        api.isSignedIn = false
        try await store.createProfile(name: "Sam")
        api.connections = [connection(name: "Mia"), connection(name: "Zoe")]
        await store.refresh()

        // A relaunch shows them before any request finishes.
        let relaunched = LiveStore(api: api, defaults: defaults)
        XCTAssertEqual(relaunched.orderedConnections.map(\.otherName).sorted(), ["Mia", "Zoe"])
        XCTAssertFalse(relaunched.hasLoadedConnections, "Still refreshes from the server")

        try await store.deleteAccount()
        XCTAssertTrue(LiveStore(api: api, defaults: defaults).connections.isEmpty)
    }

    func testLeaderboardOpensFromTheLastResultAndKeepsItWhenRefreshFails() async throws {
        let row = ActivitySummary(connectionId: UUID(), otherName: "Mia", sentAll: 4, receivedAll: 2, sentMonth: 0, receivedMonth: 0)
        api.activityRows = [row]
        try await store.refreshActivity()
        XCTAssertEqual(LiveStore(api: api, defaults: defaults).activity, [row], "A relaunch shows it before any request")

        api.activityError = APIError.offline
        do { try await store.refreshActivity(); XCTFail("Should report the failure") } catch {}
        XCTAssertEqual(store.activity, [row], "A failed refresh keeps the last leaderboard")

        try await store.deleteAccount()
        XCTAssertTrue(LiveStore(api: api, defaults: defaults).activity.isEmpty, "Forgotten with the account")
    }

    func testTiedCountsShareARank() {
        XCTAssertEqual(ActivityView.ranks(for: [9, 5, 5, 2, 2, 2, 1]), [1, 2, 2, 4, 4, 4, 7])
        XCTAssertEqual(ActivityView.ranks(for: []), [])
    }

    func testWeeklyRecapFollowsTheServerAndTurnsOff() async {
        api.connections = [connection(name: "Kim")]
        api.recapStatus = WeeklyRecapStatus(enabled: true, weekTotal: 12)
        await store.refresh()
        XCTAssertEqual(store.recapEnabled, true, "on from the start (owner pick 2A)")
        await store.setWeeklyRecap(false)
        XCTAssertEqual(api.recapSettings, [false])
        XCTAssertEqual(store.recapEnabled, false)
    }

    func testRecapWeekLabel() {
        func recap(_ start: String, _ end: String) -> WeeklyRecap {
            WeeklyRecap(weekStart: start, weekEnd: end, total: 0, sent: 0, received: 0, top: nil, streak: nil)
        }
        XCTAssertEqual(recap("2026-10-05", "2026-10-11").rangeLabel, "Oct 5 – 11")
        XCTAssertEqual(recap("2026-09-29", "2026-10-05").rangeLabel, "Sep 29 – Oct 5")
    }

    func testAGrowingStreakShowsItsMomentFromThreeDays() async {
        var kim = connection(name: "Kim")
        kim.streakDays = 2
        api.connections = [kim]
        await store.refresh()
        XCTAssertTrue(store.streakMoments.isEmpty)
        kim.streakDays = 3
        api.connections = [kim]
        await store.refresh()
        XCTAssertEqual(store.streakMoments[kim.id], 3, "3 days in a row")
    }

    func testOverlappingRefreshesShareOneRequest() async {
        api.connections = [connection()]
        async let first: Void = store.refresh()
        async let second: Void = store.refresh()
        _ = await (first, second)
        XCTAssertEqual(api.listCalls, 1)
        XCTAssertEqual(store.connections.count, 1)
    }

    func testOverlappingUnseenChecksShareOneRequest() async {
        store.isHomeVisible = true
        async let first: Void = store.showUnseenIfVisible()
        async let second: Void = store.showUnseenIfVisible()
        _ = await (first, second)
        XCTAssertEqual(api.unseenCalls, 1)
    }

    func testUnseenIsNotCheckedWhileHomeIsHidden() async {
        store.isHomeVisible = false
        await store.showUnseenIfVisible()
        XCTAssertEqual(api.unseenCalls, 0)
    }

    func testYourNameIsKeptOnThisPhoneAndForgottenOnDelete() async throws {
        api.isSignedIn = false
        try await store.createProfile(name: "Sam")
        XCTAssertEqual(store.myName, "Sam")
        try await store.rename(to: "Sammy")
        XCTAssertEqual(LiveStore(api: api, defaults: defaults).myName, "Sammy", "Survives a relaunch")

        try await store.deleteAccount()
        XCTAssertNil(store.myName)
        XCTAssertNil(LiveStore(api: api, defaults: defaults).myName)
    }

    func testInviteLinkBeforeOnboardingLeadsWithTheInviterThenAccepts() async throws {
        api.isSignedIn = false
        await store.start()
        await store.prepareInvitedIntro(code: "ABCDEFGH")
        XCTAssertEqual(store.invitedBy, "Ada")
        XCTAssertTrue(api.isSignedIn, "Previewing needs an anonymous session")
        XCTAssertNil(store.pendingInviteCode)

        try await store.createProfile(name: "Jo")
        XCTAssertEqual(store.invitedBy, "Ada", "Not accepted until onboarding finishes")
        store.finishNotificationChoice()
        await store.acceptIntroInvite() // idempotent with the one finish started
        XCTAssertNil(store.invitedBy)
        XCTAssertNil(store.pendingInviteCode)
    }

    func testNotificationStatusIsReportedOnlyWhenItChanges() async {
        await store.reportNotificationStatus(enabled: true)
        await store.reportNotificationStatus(enabled: true)
        await store.reportNotificationStatus(enabled: false)
        XCTAssertEqual(api.reportedStatuses, [true, false])
    }

    func testExpiredSessionReturnsToName() async throws {
        try await store.createProfile(name: "Ada")
        store.finishNotificationChoice()
        api.listError = APIError.signedOut
        await store.refresh()
        XCTAssertEqual(store.phase, .needsName)
        XCTAssertFalse(api.isSignedIn)
    }

    // MARK: Sending

    func testTapSendsPsstAndPlaysEffectOnlyAfterAcceptance() async {
        let ada = connection()
        api.connections = [ada]
        await store.refresh()

        await store.tap(ada)?.value
        XCTAssertEqual(api.sentEventIDs.count, 1)
        XCTAssertEqual(store.effects[ada.id]?.signal, .psst)
        XCTAssertEqual(store.effects[ada.id]?.id, api.sentEventIDs.first)
        XCTAssertNil(store.sendStates[ada.id], "Sent clears after its display time")
    }

    func testRatingIsDueAfterAHappyMomentOncePerVersion() async {
        let ada = connection()
        api.connections = [ada]
        await store.refresh()
        await store.tap(ada)?.value
        XCTAssertFalse(store.reviewDue, "An ordinary Psst doesn't ask")

        api.sameMoment = true
        clock += 5
        await store.tap(ada)?.value
        store.nextArrival()
        XCTAssertFalse(store.reviewDue, "Not on the day of your first Psst")

        clock += LiveStore.reviewWait
        await store.tap(ada)?.value
        XCTAssertEqual(store.arrival?.kind, .sameMoment)
        XCTAssertFalse(store.reviewDue, "Not while the moment is on screen")
        store.nextArrival()
        XCTAssertTrue(store.reviewDue, "SAME MOMENT closing is a happy moment")

        store.didRequestReview()
        XCTAssertFalse(store.reviewDue)
        clock += 5
        await store.tap(ada)?.value
        store.nextArrival()
        XCTAssertFalse(store.reviewDue, "Not again in the same version")
    }

    func testRatingAsksAreSpacedAndCapped() {
        let day: TimeInterval = 86_400
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        func allowed(_ asks: [Double], _ askedVersion: String?, at days: Double) -> Bool {
            LiveStore.reviewAllowed(asks: asks.map { start.timeIntervalSince1970 + $0 * day }, askedVersion: askedVersion,
                                    version: "1.0.10", since: start, now: start.addingTimeInterval(days * day))
        }
        XCTAssertFalse(allowed([], nil, at: 0.5), "Not on the day of your first Psst")
        XCTAssertTrue(allowed([], nil, at: 1), "From a day after it")
        XCTAssertFalse(allowed([2], "1.0.10", at: 200), "Once per version")
        XCTAssertFalse(allowed([2], "1.0.9", at: 100), "120 days apart")
        XCTAssertTrue(allowed([2], "1.0.9", at: 123))
        XCTAssertFalse(allowed([2, 130, 260], "1.0.9", at: 365), "At most three a year")
        XCTAssertTrue(allowed([2, 130, 260], "1.0.9", at: 400), "The oldest falls out of the year")
    }

    func testClosingOrReportingADoodleDoesNotAskForARating() async {
        let ada = connection()
        api.connections = [ada]
        await store.refresh()
        clock += LiveStore.reviewWait
        store.arrival = Arrival(id: UUID(), connectionID: ada.id, senderName: "Ada", kind: .doodle)
        store.nextArrival()
        XCTAssertFalse(store.reviewDue, "Closing, blocking or reporting a doodle isn't a happy moment")

        let doodle = Arrival(id: UUID(), connectionID: ada.id, senderName: "Ada", kind: .doodle)
        store.arrival = doodle
        store.psstBack(doodle)
        XCTAssertTrue(store.reviewDue, "Pssting a doodle back is")
    }

    func testTapsDuringASendAreIgnored() async {
        let ada = connection()
        api.connections = [ada]
        api.holdSends = true
        let first = store.tap(ada)
        while api.pendingSendCount == 0 { await Task.yield() }
        XCTAssertEqual(store.status(for: ada), .sending(.psst))

        clock += 5
        XCTAssertNil(store.tap(ada), "In-flight send blocks another")
        api.releaseSend()
        await first?.value
        XCTAssertEqual(api.sentEventIDs.count, 1)
    }

    func testRapidRepeatTapIsCoalesced() async {
        let ada = connection()
        await store.tap(ada)?.value
        clock += 0.3
        XCTAssertNil(store.tap(ada))
        clock += 1
        await store.tap(ada)?.value
        XCTAssertEqual(api.sentEventIDs.count, 2)
    }

    func testFailedSendShowsRetryAndRetryReusesEventID() async {
        let ada = connection()
        api.sendError = APIError.offline
        await store.tap(ada)?.value
        XCTAssertEqual(store.status(for: ada), .notSent(.psst))
        XCTAssertFalse(store.isOffline, "One failed request is a blip, not offline")

        api.sendError = nil
        await store.tap(ada)?.value
        XCTAssertEqual(api.sentEventIDs.count, 2)
        XCTAssertEqual(api.sentEventIDs[0], api.sentEventIDs[1], "Retry must reuse the event ID")
        XCTAssertFalse(store.isOffline)
    }

    func testServerErrorsAlsoOfferRetry() async {
        let ada = connection()
        api.sendError = APIError.server(status: 500, code: "unknown")
        await store.tap(ada)?.value
        XCTAssertEqual(store.status(for: ada), .notSent(.psst))
    }

    func testRateLimitedPausesForAMinuteThenRetries() async {
        let ada = connection()
        api.sendError = APIError.server(status: 429, code: "rate_limited")
        await store.tap(ada)?.value
        XCTAssertEqual(store.status(for: ada), .paused(.psst, until: clock.addingTimeInterval(LiveStore.pauseDuration)))

        clock += 30
        XCTAssertNil(store.tap(ada), "Taps during the pause are ignored")
        XCTAssertEqual(api.sentEventIDs.count, 1)

        clock += 31
        api.sendError = nil
        await store.tap(ada)?.value
        XCTAssertEqual(api.sentEventIDs.count, 2)
        XCTAssertEqual(api.sentEventIDs[0], api.sentEventIDs[1], "The retry reuses the event ID")
    }

    func testPauseCountdownText() {
        XCTAssertEqual(LiveHomeView.countdown(42), "0:42")
        XCTAssertEqual(LiveHomeView.countdown(59.2), "1:00")
        XCTAssertEqual(LiveHomeView.countdown(-3), "0:00")
    }

    // MARK: Same moment (X2)

    func testSameMomentShowsForTheSecondSender() async {
        let ada = connection()
        api.connections = [ada]
        await store.refresh()
        api.sameMoment = true
        await store.tap(ada)?.value
        XCTAssertEqual(store.arrival?.kind, .sameMoment)
        XCTAssertEqual(store.arrival?.senderName, "Ada")

        // Tapping it closes without sending again.
        store.psstBack(store.arrival!)
        XCTAssertNil(store.arrival)
        XCTAssertEqual(api.sentEventIDs.count, 1)
    }

    func testSameMomentPayloadFlag() {
        let event = UUID(), connection = UUID()
        let payload = SignalPayload(userInfo: ["psst": [
            "event_id": event.uuidString, "connection_id": connection.uuidString,
            "effect_id": "psst", "same_moment": true]])
        XCTAssertEqual(payload?.sameMoment, true)
        XCTAssertEqual(SignalPayload(userInfo: ["psst": [
            "event_id": event.uuidString, "connection_id": connection.uuidString, "effect_id": "psst"]])?.sameMoment, false)
    }

    func testDoodleReplacesAFailedSendButNotOneStillGoing() async {
        let mia = connection(name: "Mia")
        api.connections = [mia]
        await store.refresh()
        let strokes: DoodleStrokes = [[[0.1, 0.1], [0.5, 0.5]]]
        await store.sendDoodle(mia, strokes: strokes)?.value // the fake server refuses doodles
        guard case .failed(_, .doodle, _)? = store.sendStates[mia.id] else { return XCTFail("expected a failed doodle") }
        XCTAssertNotNil(store.sendDoodle(mia, strokes: strokes), "a new doodle may replace a failed send")
        XCTAssertNil(store.sendDoodle(mia, strokes: strokes), "not one still sending: the pad stays open")
    }

    func testDoodleTipShowsOnceOnALaterLaunchThanTheFirstTip() async {
        api.connections = [connection(name: "Mia")]
        await store.refresh()
        XCTAssertTrue(store.showsCoach)
        store.dismissCoach()
        XCTAssertFalse(store.showsDoodleTip, "never straight after the first tip")

        let later = LiveStore(api: api, defaults: defaults)
        await later.refresh()
        XCTAssertTrue(later.showsDoodleTip)
        later.dismissDoodleTip()
        XCTAssertFalse(LiveStore(api: api, defaults: defaults).showsDoodleTip, "once")
    }

    func testYourWordRidesThePushAndOnlyListedWordsShow() {
        let event = UUID(), connection = UUID()
        let payload = SignalPayload(userInfo: ["psst": [
            "event_id": event.uuidString, "connection_id": connection.uuidString, "effect_id": "psst", "word": "boop"]])
        XCTAssertEqual(payload?.word, "boop")
        XCTAssertNil(PsstWord.shown("psst"), "psst is the plain default")
        XCTAssertNil(PsstWord.shown("anything else"))
        XCTAssertEqual(PsstWord.shown("mwah"), "mwah")
        XCTAssertNil(PsstWord.shown("pışt"), "English only since 17 Oct")
    }

    func testDoodlePayloadFlag() {
        let event = UUID(), connection = UUID()
        let payload = SignalPayload(userInfo: ["psst": [
            "event_id": event.uuidString, "connection_id": connection.uuidString,
            "effect_id": "psst", "doodle": true, "super_psst": false]])
        XCTAssertEqual(payload?.signal, .doodle)
    }

    // MARK: Order (O2 + drag)

    private func at(_ seconds: TimeInterval, _ name: String) -> ConnectionSummary {
        ConnectionSummary(connectionId: UUID(), otherId: UUID(), otherName: name,
                          lastEventId: UUID(), lastFromMe: true, lastEffect: "psst",
                          lastCreatedAt: Date(timeIntervalSince1970: seconds), lastSeenAt: nil, unseenCount: 0)
    }

    func testMostRecentFirstAndStillWhileTapping() async {
        let ada = at(100, "Ada"), emre = at(300, "Emre"), sam = connection(name: "Sam")
        api.connections = [ada, emre, sam]
        await store.refresh()
        XCTAssertEqual(store.orderedConnections.map(\.otherName), ["Emre", "Ada", "Sam"])

        // Ada becomes most recent, but home doesn't reshuffle until it reappears.
        api.connections = [at(500, "Ada").withID(ada.id), emre, sam]
        await store.refresh()
        XCTAssertEqual(store.orderedConnections.map(\.otherName), ["Emre", "Ada", "Sam"])
        store.reorderByRecency()
        XCTAssertEqual(store.orderedConnections.map(\.otherName), ["Ada", "Emre", "Sam"])
    }

    func testNewPeopleAppearAtTheTop() async {
        api.connections = [at(100, "Ada")]
        await store.refresh()
        api.connections.append(connection(name: "Kim"))
        await store.refresh()
        XCTAssertEqual(store.orderedConnections.map(\.otherName), ["Kim", "Ada"])
    }

    func testDraggedPeopleStayPutAndPersist() async {
        let ada = at(300, "Ada"), emre = at(200, "Emre"), sam = at(100, "Sam")
        api.connections = [ada, emre, sam]
        await store.refresh()
        store.move(sam.id, onto: ada.id)
        XCTAssertEqual(store.orderedConnections.map(\.otherName), ["Sam", "Ada", "Emre"])
        XCTAssertEqual(store.pinnedOrder, [sam.id])

        // Emre becomes most recent: he rises to just below the placed person.
        api.connections = [ada, at(900, "Emre").withID(emre.id), sam]
        await store.refresh()
        store.reorderByRecency()
        XCTAssertEqual(store.orderedConnections.map(\.otherName), ["Sam", "Emre", "Ada"])

        let restarted = LiveStore(api: api, defaults: defaults)
        await restarted.refresh()
        XCTAssertEqual(restarted.orderedConnections.first?.otherName, "Sam")

        store.move(sam.id, by: 1)
        XCTAssertEqual(store.orderedConnections.map(\.otherName), ["Emre", "Sam", "Ada"])
        store.resetOrder()
        XCTAssertEqual(store.orderedConnections.map(\.otherName), ["Emre", "Ada", "Sam"])
    }

    // MARK: Welcome (J2)

    func testPeopleThereOnFirstLaunchAreNotWelcomed() async {
        api.connections = [connection()]
        store.isHomeVisible = true
        await store.refresh()
        XCTAssertNil(store.arrival)
    }

    func testANewPersonIsWelcomedOnceWhileHomeIsVisible() async {
        let ada = connection()
        api.connections = [ada]
        await store.refresh()

        let kim = connection(name: "Kim")
        api.connections = [ada, kim]
        await store.refresh() // home hidden: wait
        XCTAssertNil(store.arrival)

        store.isHomeVisible = true
        await store.refresh()
        XCTAssertEqual(store.arrival, Arrival(id: kim.id, connectionID: kim.id, senderName: "Kim", kind: .joined))

        store.arrival = nil
        await store.refresh()
        XCTAssertNil(store.arrival, "A welcome shows once")
    }

    func testSomeoneWhoAlreadySentNeedsNoWelcome() async {
        api.connections = []
        await store.refresh()
        api.connections = [connection(name: "Kim", last: .psst, fromMe: true)]
        store.isHomeVisible = true
        await store.refresh()
        XCTAssertNil(store.arrival)
    }

    func testEndedConnectionIsRemovedWithANotice() async {
        let ada = connection()
        api.connections = [ada]
        await store.refresh()
        api.sendError = APIError.server(status: 403, code: "not_connected")
        await store.tap(ada)?.value
        XCTAssertTrue(store.connections.isEmpty)
        XCTAssertEqual(store.notice, "Ada isn't here any more.")
        XCTAssertNil(store.effects[ada.id])
    }

    // MARK: Status wording inputs

    func testRowStatusComesFromServerEvidence() {
        XCTAssertEqual(store.status(for: connection()), .ready(.psst))
        XCTAssertEqual(store.status(for: connection(last: .psst, fromMe: true)), .sentEarlier(.psst))
        XCTAssertEqual(store.status(for: connection(last: .psst, fromMe: true, seen: true)), .seen(.psst))
        XCTAssertEqual(store.status(for: connection(last: .psst, fromMe: false)), .received(from: "Ada", .psst))
    }

    // MARK: Receiving

    func testUnseenSignalsAreAckedOnlyWhenHomeIsVisible() async {
        let ada = connection()
        api.connections = [ada]
        let older = UnseenSignal(id: UUID(), connectionId: ada.id, senderId: UUID(), senderName: "Ada",
                                 effectId: "psst", createdAt: Date(timeIntervalSince1970: 1))
        let newer = UnseenSignal(id: UUID(), connectionId: ada.id, senderId: UUID(), senderName: "Ada",
                                 effectId: "psst", createdAt: Date(timeIntervalSince1970: 2))
        let stranger = UnseenSignal(id: UUID(), connectionId: UUID(), senderId: UUID(), senderName: "?",
                                    effectId: "psst", createdAt: Date())
        api.unseen = [newer, older, stranger]

        store.isHomeVisible = false
        await store.refresh()
        XCTAssertTrue(api.acked.isEmpty)
        XCTAssertNil(store.effects[ada.id])

        store.isHomeVisible = true
        await store.refresh()
        XCTAssertEqual(Set(api.acked), [older.id, newer.id], "Only signals for rows on screen")
        XCTAssertEqual(store.effects[ada.id], EffectTrigger(id: newer.id, signal: .psst))
        XCTAssertEqual(store.latestEffect?.id, newer.id)
    }

    func testSeveralSendersGetMomentsOneAfterAnotherNewestLast() async {
        let ada = connection(name: "Ada"), emre = connection(name: "Emre")
        api.connections = [ada, emre]
        await store.refresh() // first load, hidden
        func signal(_ c: ConnectionSummary, _ t: TimeInterval) -> UnseenSignal {
            UnseenSignal(id: UUID(), connectionId: c.id, senderId: UUID(), senderName: c.otherName,
                         effectId: "psst", createdAt: Date(timeIntervalSince1970: t))
        }
        api.unseen = [signal(emre, 5), signal(ada, 9)]
        store.isHomeVisible = true
        await store.showUnseenIfVisible()
        XCTAssertEqual(store.arrival?.senderName, "Emre")
        XCTAssertEqual(store.arrival?.position, 1)
        XCTAssertEqual(store.arrival?.total, 2)

        store.nextArrival()
        XCTAssertEqual(store.arrival?.senderName, "Ada")
        XCTAssertEqual(store.arrival?.position, 2)

        // Tapping the last one sends to Ada and ends the sequence.
        store.psstBack(store.arrival!)
        XCTAssertNil(store.arrival)
    }

    func testASingleSenderHasNoCount() async {
        let ada = connection()
        api.connections = [ada]
        await store.refresh()
        api.unseen = [UnseenSignal(id: UUID(), connectionId: ada.id, senderId: UUID(), senderName: "Ada",
                                   effectId: "psst", createdAt: Date())]
        store.isHomeVisible = true
        await store.showUnseenIfVisible()
        XCTAssertNil(store.arrival?.total)
    }

    func testWidgetKeepsWhenTheyLastPsstedYouAndTheStreak() throws {
        let suite = "WidgetTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let id = UUID(), other = UUID()
        let pssted = Date(timeIntervalSince1970: 1_800_000_000)
        let received = ConnectionSummary(connectionId: id, otherId: other, otherName: "Mia", lastEventId: UUID(), lastFromMe: false,
                                         lastEffect: "psst", lastCreatedAt: pssted, lastSeenAt: nil, unseenCount: 1, streakDays: 6)
        let shown = WidgetBridge.people(from: [received]) { _, _ in 0x5F61AE }
        XCTAssertEqual(shown.first?.lastPsstedYou, pssted)
        XCTAssertEqual(shown.first?.streakDays, 6)
        WidgetBridge.publish(shown, unlocked: false, everyone: WidgetBridge.everyone(from: [received]) { _, _ in 0x5F61AE }, to: defaults)

        // You psst back: the list now only says you sent last, but the widget keeps their time.
        let answered = ConnectionSummary(connectionId: id, otherId: other, otherName: "Mia", lastEventId: UUID(), lastFromMe: true,
                                         lastEffect: "psst", lastCreatedAt: pssted.addingTimeInterval(60), lastSeenAt: nil,
                                         unseenCount: 0, streakDays: 6)
        let after = WidgetBridge.people(from: [answered]) { _, _ in 0x5F61AE }
        XCTAssertNil(after.first?.lastPsstedYou)
        WidgetBridge.publish(after, unlocked: false, to: defaults)
        let stored = try JSONDecoder().decode([WidgetBridge.Person].self,
                                              from: XCTUnwrap(defaults.data(forKey: WidgetBridge.peopleKey)))
        XCTAssertEqual(stored.first?.lastPsstedYou, pssted)
        XCTAssertEqual(stored.first?.streakDays, 6)
    }

    func testSendBackIsIdempotentAndAcksTheOriginal() async {
        let payload = SignalPayload(eventID: UUID(), connectionID: UUID(), signal: .psst)
        let first = await store.sendBack(payload)
        let second = await store.sendBack(payload)
        XCTAssertTrue(first && second)
        XCTAssertEqual(api.acked, [payload.eventID, payload.eventID])
        XCTAssertEqual(api.sentEventIDs, [.reply(to: payload.eventID), .reply(to: payload.eventID)])
        XCTAssertNotEqual(UUID.reply(to: payload.eventID), payload.eventID)
        XCTAssertNotEqual(UUID.reply(to: .reply(to: payload.eventID)), payload.eventID,
                          "A reply to a reply never reuses the original's ID")
        XCTAssertEqual(UUID.reply(to: payload.eventID), UUID.reply(to: payload.eventID))
    }

    func testOfflineNeedsTwoFailuresInARowOrNoNetwork() async {
        api.listError = APIError.offline
        await store.refresh()
        XCTAssertFalse(store.isOffline)
        await store.refresh()
        XCTAssertTrue(store.isOffline)

        api.listError = nil
        await store.refresh()
        XCTAssertFalse(store.isOffline, "One success clears it")

        store.networkPathChanged(available: false)
        XCTAssertTrue(store.isOffline, "No network at all shows straight away")
        store.networkPathChanged(available: true)
        XCTAssertFalse(store.isOffline)
    }

    func testCancelledRequestsAreNotOffline() async {
        api.listError = APIError.cancelled
        await store.refresh()
        await store.refresh()
        XCTAssertFalse(store.isOffline)
    }

    func testPsstBackFromANotificationRetriesOnceWithTheSameID() async {
        api.sendError = APIError.offline
        let payload = SignalPayload(eventID: UUID(), connectionID: UUID(), signal: .psst)
        let sent = await store.sendBack(payload)
        XCTAssertFalse(sent)
        XCTAssertEqual(api.sentEventIDs, [.reply(to: payload.eventID), .reply(to: payload.eventID)])
    }

    func testSeenIsReportedWhenEachMomentIsShownNotWhenQueued() async {
        let ada = connection(), bo = connection()
        api.connections = [ada, bo]
        let fromAda = UnseenSignal(id: UUID(), connectionId: ada.id, senderId: UUID(), senderName: "Ada",
                                   effectId: "psst", createdAt: Date(timeIntervalSince1970: 1))
        let fromBo = UnseenSignal(id: UUID(), connectionId: bo.id, senderId: UUID(), senderName: "Bo",
                                  effectId: "psst", createdAt: Date(timeIntervalSince1970: 2))
        api.unseen = [fromAda, fromBo]
        store.isHomeVisible = true
        await store.refresh()
        XCTAssertEqual(api.acked, [fromAda.id], "Only the moment on screen")
        store.nextArrival()
        await store.waitForAcks()
        XCTAssertEqual(api.acked, [fromAda.id, fromBo.id])
    }

    func testOpeningANotificationDoesNotCutOffTheMomentOnScreen() async {
        let ada = connection(), bo = connection()
        api.connections = [ada, bo]
        api.unseen = [UnseenSignal(id: UUID(), connectionId: ada.id, senderId: UUID(), senderName: "Ada",
                                   effectId: "psst", createdAt: Date())]
        store.isHomeVisible = true
        await store.refresh()
        let onScreen = store.arrival
        XCTAssertNotNil(onScreen)
        let payload = SignalPayload(eventID: UUID(), connectionID: bo.id, signal: .psst)
        await store.openedNotification(payload)
        XCTAssertEqual(store.arrival?.id, onScreen?.id)
        store.nextArrival()
        XCTAssertEqual(store.arrival?.id, payload.eventID)
    }

    func testUpdateRequiredOnlyBelowTheMinimumAndNeverWhenUnreachable() async {
        api.requirements = AppRequirements(minBuild: 24, latestBuild: 25, latestVersion: "1.0.5")
        await store.checkForUpdate(build: 23, version: "1.0.4")
        XCTAssertTrue(store.updateRequired)
        await store.checkForUpdate(build: 24, version: "1.0.4")
        XCTAssertFalse(store.updateRequired)
        XCTAssertEqual(store.updateAvailable, "1.0.5")

        store.dismissUpdate()
        await store.checkForUpdate(build: 24, version: "1.0.4")
        XCTAssertNil(store.updateAvailable, "Dismissed for this version")

        api.requirementsError = APIError.offline
        api.requirements = AppRequirements(minBuild: 99, latestBuild: 99, latestVersion: "9")
        await store.checkForUpdate(build: 24, version: "1.0.4")
        XCTAssertFalse(store.updateRequired, "Can't reach the server: never lock anyone out")
    }

    func testFailedSendBackReportsFailure() async {
        api.sendError = APIError.offline
        let sent = await store.sendBack(SignalPayload(eventID: UUID(), connectionID: UUID(), signal: .psst))
        XCTAssertFalse(sent)
    }

    func testOpeningANotificationAcksAndPlaysIt() async {
        let payload = SignalPayload(eventID: UUID(), connectionID: UUID(), signal: .psst)
        await store.openedNotification(payload)
        XCTAssertEqual(api.acked, [payload.eventID])
        XCTAssertEqual(store.effects[payload.connectionID], EffectTrigger(id: payload.eventID, signal: .psst))
    }

    func testDeleteAccountResetsToOnboarding() async throws {
        try await store.createProfile(name: "Ada")
        store.finishNotificationChoice()
        try await store.deleteAccount()
        XCTAssertEqual(store.phase, .needsName)
        XCTAssertTrue(store.connections.isEmpty)
    }

    /// 12A: a report from a doodle's ••• menu says which doodle; from a band it doesn't.
    func testReportFromADoodleKeepsWhichDoodle() async throws {
        let doodler = connection(name: "Mia")
        let other = connection(name: "Kim")
        api.connections = [doodler, other]
        await store.refresh()
        let doodle = UUID()
        try await store.report(doodler, eventID: doodle)
        try await store.report(other)
        XCTAssertEqual(api.reports.map(\.user), [doodler.otherId, other.otherId])
        XCTAssertEqual(api.reports.map(\.event), [doodle, nil])
        XCTAssertTrue(store.connections.isEmpty)
    }
}

@MainActor
final class LiveParsingTests: XCTestCase {
    func testPostgresTimestamps() throws {
        let micro = try XCTUnwrap(APIClient.parseTimestamp("2026-09-24T06:10:12.123456+00:00"))
        XCTAssertEqual(micro.timeIntervalSince1970, 1_790_230_212.123, accuracy: 0.001)
        XCTAssertNotNil(APIClient.parseTimestamp("2026-09-24T06:10:12+00:00"))
        XCTAssertNotNil(APIClient.parseTimestamp("2026-09-24T06:10:12.5Z"))
        XCTAssertNotNil(APIClient.parseTimestamp("2026-09-24 06:10:12.5+02:00"))
        XCTAssertNil(APIClient.parseTimestamp("yesterday"))
    }

    func testDecodesListConnectionsRow() throws {
        let json = """
        [{"connection_id":"6f1c2d3e-4b5a-4c6d-8e7f-1a2b3c4d5e6f","other_id":"7f1c2d3e-4b5a-4c6d-8e7f-1a2b3c4d5e6f",
          "other_name":"Ada","my_favorite":"duck","last_event_id":null,"last_from_me":null,"last_effect":null,
          "last_created_at":null,"last_seen_at":null,"unseen_count":0},
         {"connection_id":"8f1c2d3e-4b5a-4c6d-8e7f-1a2b3c4d5e6f","other_id":"9f1c2d3e-4b5a-4c6d-8e7f-1a2b3c4d5e6f",
          "other_name":"Emre","my_favorite":"psst","last_event_id":"af1c2d3e-4b5a-4c6d-8e7f-1a2b3c4d5e6f",
          "last_from_me":true,"last_effect":"psst","last_created_at":"2026-09-24T06:10:12.123456+00:00",
          "last_seen_at":"2026-09-24T06:11:00+00:00","unseen_count":2}]
        """
        let rows = try APIClient.decoder.decode([ConnectionSummary].self, from: Data(json.utf8))
        XCTAssertEqual(rows.map(\.otherName), ["Ada", "Emre"])
        XCTAssertNil(rows[0].lastSignal)
        XCTAssertEqual(rows[1].lastSignal, .psst)
        XCTAssertEqual(rows[1].unseenCount, 2)
        XCTAssertNotNil(rows[1].lastSeenAt)
    }

    func testDecodesInvitePreviewStatuses() throws {
        let preview = try APIClient.decoder.decode(
            InvitePreview.self, from: Data(#"{"status":"already_connected","inviter_name":"Ada"}"#.utf8))
        XCTAssertEqual(preview, InvitePreview(status: .alreadyConnected, inviterName: "Ada"))
    }

    func testErrorCodes() {
        XCTAssertEqual(APIClient.errorCode(from: Data(#"{"code":"PT403","message":"not_connected"}"#.utf8)), "not_connected")
        XCTAssertEqual(APIClient.errorCode(from: Data(#"{"error":"rate_limited"}"#.utf8)), "rate_limited")
        XCTAssertEqual(APIClient.errorCode(from: Data(#"{"error_code":"refresh_token_not_found","msg":"x"}"#.utf8)),
                       "refresh_token_not_found")
        XCTAssertEqual(APIClient.errorCode(from: Data("<html>".utf8)), "unknown")
    }

    func testNotificationPayload() {
        let payload = SignalPayload(userInfo: [
            "aps": ["alert": ["title": "Ada", "body": "Oi"]],
            "psst": ["event_id": "6f1c2d3e-4b5a-4c6d-8e7f-1a2b3c4d5e6f",
                     "connection_id": "7f1c2d3e-4b5a-4c6d-8e7f-1a2b3c4d5e6f",
                     "effect_id": "psst"],
        ])
        XCTAssertEqual(payload?.signal, .psst)
        XCTAssertEqual(payload?.eventID, UUID(uuidString: "6f1c2d3e-4b5a-4c6d-8e7f-1a2b3c4d5e6f"))
        XCTAssertNil(SignalPayload(userInfo: ["psst": ["event_id": "x", "connection_id": "y", "effect_id": "psst"]]))
        XCTAssertNil(SignalPayload(userInfo: ["aps": [:]]))
        // Signals removed from the app (Squeeze, Oi, Duck) are ignored, not misread.
        XCTAssertNil(SignalPayload(userInfo: ["psst": ["event_id": "6f1c2d3e-4b5a-4c6d-8e7f-1a2b3c4d5e6f",
                                                      "connection_id": "7f1c2d3e-4b5a-4c6d-8e7f-1a2b3c4d5e6f",
                                                      "effect_id": "duck"]]))
    }

    func testReusableInviteSaysHowManyPeople() throws {
        let reusable = try APIClient.decoder.decode(CreatedInvite.self, from: Data(
            #"{"code": "ABCDEFGH", "expires_at": "2026-10-20T10:00:00+00:00", "max_uses": 10}"#.utf8))
        XCTAssertEqual(reusable.usesLine, "Works for up to 10 people")
        // An older server sends no max_uses: those codes work once.
        let single = try APIClient.decoder.decode(CreatedInvite.self, from: Data(
            #"{"code": "ABCDEFGH", "expires_at": "2026-10-20T10:00:00+00:00"}"#.utf8))
        XCTAssertEqual(single.usesLine, "Works once")
    }

    func testInviteLinks() {
        XCTAssertEqual(InviteLink.code(from: URL(string: "psst://invite/abcd-efgh")!), "ABCDEFGH")
        XCTAssertEqual(CreatedInvite(code: "ABCDEFGH", expiresAt: Date()).link.absoluteString, "https://psstapp.fun/invite/ABCDEFGH")
        XCTAssertEqual(InviteLink.code(from: URL(string: "https://psstapp.fun/invite/k7qx4mpa")!), "K7QX4MPA")
        XCTAssertEqual(InviteLink.code(from: URL(string: "https://psstapp.fun/p/k7qx4mpa")!), "K7QX4MPA", "a Psst that is the invite")
        XCTAssertEqual(CreatedInvite(code: "ABCDEFGH", expiresAt: Date(), kind: "psst").link.absoluteString, "https://psstapp.fun/p/ABCDEFGH")
        XCTAssertEqual(InviteLink.code(from: URL(string: "https://www.psstapp.fun/invite/K7QX-4MPA")!), "K7QX4MPA")
        XCTAssertNil(InviteLink.code(from: URL(string: "https://psstapp.fun/privacy")!))
        XCTAssertNil(InviteLink.code(from: URL(string: "https://example.com/invite/ABCD")!))
        XCTAssertEqual(CreatedInvite(code: "ABCDEFGH", expiresAt: Date()).displayCode, "ABCD EFGH")
        XCTAssertNil(InviteLink.code(from: URL(string: "psst://other/ABCD")!))
        XCTAssertNil(InviteLink.code(from: URL(string: "https://invite/ABCD")!))
        XCTAssertNil(InviteLink.code(from: URL(string: "psst://invite")!))
    }
}

private extension ConnectionSummary {
    func withID(_ id: UUID) -> ConnectionSummary {
        ConnectionSummary(connectionId: id, otherId: otherId, otherName: otherName, lastEventId: lastEventId,
                          lastFromMe: lastFromMe, lastEffect: lastEffect, lastCreatedAt: lastCreatedAt,
                          lastSeenAt: lastSeenAt, unseenCount: unseenCount)
    }
}

@MainActor
final class PsstPlusTests: XCTestCase {
    func testOnlyAnUnrevokedPsstPlusTransactionUnlocks() {
        XCTAssertTrue(Purchases.grants(productID: Purchases.productID, revocationDate: nil))
        XCTAssertFalse(Purchases.grants(productID: Purchases.productID, revocationDate: Date()), "refunds lock again")
        XCTAssertFalse(Purchases.grants(productID: "something.else", revocationDate: nil))
    }

    func testChosenColoursStayOnThisPhone() {
        let suite = "PsstPlusTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let ada = UUID()
        let personalization = Personalization(defaults: defaults)
        XCTAssertNil(personalization.colors[ada])

        personalization.setColor(0xC2185B, for: ada)
        let reloaded = Personalization(defaults: defaults)
        XCTAssertEqual(reloaded.colors[ada], 0xC2185B)

        reloaded.setColor(nil, for: ada)
        XCTAssertNil(Personalization(defaults: defaults).colors[ada])
    }
}

@MainActor
final class WidgetTests: XCTestCase {
    func testWidgetLinks() {
        let id = UUID()
        guard case .psst(let parsed)? = WidgetLink(URL(string: "psst://psst/\(id.uuidString)?t=abc")!, token: "abc") else {
            return XCTFail("psst link")
        }
        XCTAssertEqual(parsed, id)
        // 8A: only links carrying this install's token send.
        XCTAssertNil(WidgetLink(URL(string: "psst://psst/\(id.uuidString)")!, token: "abc"))
        XCTAssertNil(WidgetLink(URL(string: "psst://psst/\(id.uuidString)?t=xyz")!, token: "abc"))
        XCTAssertNil(WidgetLink(URL(string: "psst://psst/\(id.uuidString)?t=")!, token: nil))
        let suite = "WidgetTokenTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertTrue(WidgetLink.makeToken(in: defaults))
        XCTAssertFalse(WidgetLink.makeToken(in: defaults), "made once per install")
        XCTAssertEqual(defaults.string(forKey: WidgetLink.tokenKey)?.count, 48)
        guard case .plus? = WidgetLink(URL(string: "psst://plus")!) else { return XCTFail("plus link") }
        XCTAssertNil(WidgetLink(URL(string: "psst://psst/not-a-uuid")!))
        XCTAssertNil(WidgetLink(URL(string: "psst://invite/ABCDEFGH")!), "invites are handled elsewhere")
    }

    func testWidgetGetsTheFirstThreePeopleAndOnlyChangesOnChange() throws {
        let suite = "WidgetTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let people = ["Zoe", "Mia", "Ava", "Lily"].map {
            ConnectionSummary(connectionId: UUID(), otherId: UUID(), otherName: $0, lastEventId: nil, lastFromMe: nil,
                              lastEffect: nil, lastCreatedAt: nil, lastSeenAt: nil, unseenCount: 0)
        }
        let shown = WidgetBridge.people(from: people) { _, name in name == "Mia" ? 0xC2185B : 0x2476AA }
        XCTAssertEqual(shown.map(\.name), ["Zoe", "Mia", "Ava"])
        XCTAssertEqual(shown[1].color, 0xC2185B)

        WidgetBridge.publish(shown, unlocked: true, to: defaults)
        let stored = try JSONDecoder().decode([WidgetBridge.Person].self,
                                              from: XCTUnwrap(defaults.data(forKey: WidgetBridge.peopleKey)))
        XCTAssertEqual(stored, shown)
        XCTAssertTrue(defaults.bool(forKey: WidgetBridge.unlockedKey))
    }

    func testHiddenDoodleStaysOffTheWidgetUntilANewerOne() throws {
        let suite = "WidgetTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let mia = UUID()
        let first = LatestDoodle(eventId: UUID(), connectionId: mia, senderName: "Mia", createdAt: Date(), doodle: [[[0.1, 0.1]]])
        WidgetBridge.publishDoodle(first, to: defaults)
        XCTAssertTrue(WidgetBridge.showsDoodle(from: mia, in: defaults))
        WidgetBridge.hideDoodle(eventID: first.eventId, in: defaults)
        XCTAssertFalse(WidgetBridge.showsDoodle(from: mia, in: defaults))
        WidgetBridge.publishDoodle(first, to: defaults) // the app's next load still finds it unanswered
        XCTAssertFalse(WidgetBridge.showsDoodle(from: mia, in: defaults))
        let newer = LatestDoodle(eventId: UUID(), connectionId: mia, senderName: "Mia", createdAt: Date(), doodle: [[[0.2, 0.2]]])
        WidgetBridge.publishDoodle(newer, to: defaults)
        XCTAssertTrue(WidgetBridge.showsDoodle(from: mia, in: defaults))
    }

    /// 1.0.9 read pass: a 43-character token, registered once per account and tried
    /// again until the server has it.
    func testWidgetReadTokenIsRegisteredOncePerAccount() async throws {
        let suite = "WidgetReadTokenTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let vault = MemoryTokenVault()
        let api = FakeAPI()
        let account = UUID()
        api.accountID = account

        api.widgetTokenError = APIError.offline
        await WidgetReadToken.register(for: account, api: api, in: defaults, vault: vault)
        let token = try XCTUnwrap(vault.token)
        XCTAssertEqual(token.count, 43)
        XCTAssertNil(token.rangeOfCharacter(from: CharacterSet(charactersIn: "+/=")), "base64url, unpadded")
        XCTAssertNil(defaults.string(forKey: WidgetReadToken.tokenKey), "kept in the Keychain, not the App Group")
        XCTAssertNil(defaults.string(forKey: WidgetReadToken.accountKey), "not registered yet")

        api.widgetTokenError = nil
        await WidgetReadToken.register(for: account, api: api, in: defaults, vault: vault)
        XCTAssertEqual(api.widgetTokens, [token, token], "the same token is tried again")
        XCTAssertEqual(defaults.string(forKey: WidgetReadToken.accountKey), account.uuidString)

        await WidgetReadToken.register(for: account, api: api, in: defaults, vault: vault)
        XCTAssertEqual(api.widgetTokens.count, 2, "not sent again once the server has it")

        let next = UUID()
        api.accountID = next
        await WidgetReadToken.register(for: next, api: api, in: defaults, vault: vault)
        XCTAssertEqual(api.widgetTokens.count, 3)
        XCTAssertNotEqual(api.widgetTokens.last, token, "a new account gets a new token")
        XCTAssertEqual(defaults.string(forKey: WidgetReadToken.accountKey), next.uuidString)

        WidgetReadToken.clear(in: defaults, vault: vault)
        XCTAssertNil(vault.token)
        XCTAssertNil(defaults.string(forKey: WidgetReadToken.tokenKey))
        XCTAssertNil(defaults.string(forKey: WidgetReadToken.accountKey))
    }
}
