import XCTest
@testable import Psst

/// Psst+ for two (1.0.13, owner picks 4A 5A) and its once-ever card on home (6A).
@MainActor
final class PlusForTwoTests: XCTestCase {
    private var api: FakeAPI!
    private var defaults: UserDefaults!
    private var suite: String!

    override func setUp() async throws {
        suite = "PlusForTwoTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
        api = FakeAPI()
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suite)
    }

    private func person(_ id: UUID, _ name: String, streak: Int) -> ConnectionSummary {
        ConnectionSummary(connectionId: id, otherId: id, otherName: name, lastEventId: nil, lastFromMe: nil,
                          lastEffect: nil, lastCreatedAt: nil, lastSeenAt: nil, unseenCount: 0, streakDays: streak)
    }

    private func status(own: Bool = false, sharedBy: String? = nil) -> PlusStatus {
        PlusStatus(own: own, sharedBy: sharedBy, sharedWith: nil, canChangeAt: nil)
    }

    // MARK: Unlocking (4A)

    func testPsstPlusIsYoursOrSharedWithYou() {
        XCTAssertFalse(Purchases.unlocks(own: false, share: nil))
        XCTAssertTrue(Purchases.unlocks(own: true, share: nil))
        XCTAssertTrue(Purchases.unlocks(own: false, share: status(sharedBy: "Mia")), "Mia shares hers")
        XCTAssertFalse(Purchases.unlocks(own: false, share: status()), "nobody shares with you")
        XCTAssertFalse(Purchases.unlocks(own: false, share: status(sharedBy: "")))
        // Sharing yours with someone doesn't unlock anything for you without your own.
        let sharing = PlusStatus(own: false, sharedBy: nil,
                                 sharedWith: PlusStatus.Partner(connectionId: UUID(), name: "Kim"), canChangeAt: nil)
        XCTAssertFalse(Purchases.unlocks(own: false, share: sharing))
    }

    /// 2A (1.0.14): Psst+ shared with you offers your own; your own purchase never does.
    func testSharedPsstPlusOffersYourOwn() {
        XCTAssertTrue(Purchases.offersOwnPurchase(own: false, share: status(sharedBy: "Mia")))
        XCTAssertFalse(Purchases.offersOwnPurchase(own: true, share: status(sharedBy: "Mia")), "bought: the share section instead")
        XCTAssertFalse(Purchases.offersOwnPurchase(own: false, share: nil), "no Psst+: the usual Unlock")
        XCTAssertFalse(Purchases.offersOwnPurchase(own: false, share: status()))
        XCTAssertFalse(Purchases.offersOwnPurchase(own: false, share: status(sharedBy: "")))
        let purchases = Purchases(defaults: defaults)
        purchases.applyShare(status(sharedBy: "Mia"))
        XCTAssertTrue(purchases.offersOwnPurchase)
        XCTAssertEqual(purchases.sharedBy, "Mia")
    }

    func testTheLastAnswerIsKeptForOfflineAndForgottenOnSignOut() {
        let purchases = Purchases(defaults: defaults)
        purchases.applyShare(status(sharedBy: "Mia"))
        XCTAssertTrue(purchases.isUnlocked)
        XCTAssertEqual(purchases.sharedBy, "Mia")
        let relaunched = Purchases(defaults: defaults)
        XCTAssertEqual(relaunched.share?.sharedBy, "Mia", "kept on this phone")
        XCTAssertTrue(relaunched.isUnlocked)
        relaunched.applyShare(nil)
        XCTAssertFalse(Purchases(defaults: defaults).isUnlocked)
    }

    func testPlusStatusDecodes() throws {
        let connection = UUID()
        let decoded = try APIClient.decoder.decode(PlusStatus.self, from: Data("""
            {"own": true, "shared_by": null,
             "shared_with": {"connection_id": "\(connection.uuidString)", "name": "Kim"},
             "can_change_at": "2027-01-21T10:00:00.123456+00:00"}
            """.utf8))
        XCTAssertTrue(decoded.own)
        XCTAssertNil(decoded.sharedBy)
        XCTAssertEqual(decoded.sharedWith, PlusStatus.Partner(connectionId: connection, name: "Kim"))
        XCTAssertNotNil(decoded.canChangeAt)
        let partner = try APIClient.decoder.decode(PlusStatus.self, from: Data(
            #"{"own": false, "shared_by": "Ada", "shared_with": null, "can_change_at": null}"#.utf8))
        XCTAssertTrue(partner.isSharedWithMe)
    }

    // MARK: The card (6A)

    func testCardRules() {
        XCTAssertTrue(LiveStore.plusPromoAllowed(shownBefore: false, hasPlus: false, uiTest: false, ratingAsked: false, promptedThisVisit: false))
        XCTAssertFalse(LiveStore.plusPromoAllowed(shownBefore: true, hasPlus: false, uiTest: false, ratingAsked: false, promptedThisVisit: false), "once ever")
        XCTAssertFalse(LiveStore.plusPromoAllowed(shownBefore: false, hasPlus: true, uiTest: false, ratingAsked: false, promptedThisVisit: false), "own or shared Psst+")
        XCTAssertFalse(LiveStore.plusPromoAllowed(shownBefore: false, hasPlus: false, uiTest: true, ratingAsked: false, promptedThisVisit: false), "screenshot runs")
        XCTAssertFalse(LiveStore.plusPromoAllowed(shownBefore: false, hasPlus: false, uiTest: false, ratingAsked: true, promptedThisVisit: false), "not with the rating prompt")
        XCTAssertFalse(LiveStore.plusPromoAllowed(shownBefore: false, hasPlus: false, uiTest: false, ratingAsked: false, promptedThisVisit: true), "one one-time thing a visit")
    }

    func testCardOnceEverAfterASevenDayStreak() async {
        defaults.set(true, forKey: LiveStore.profileKey)
        let store = LiveStore(api: api, defaults: defaults)
        let kim = UUID(), ada = UUID()
        api.connections = [person(kim, "Kim", streak: 6), person(ada, "Ada", streak: 5)]
        await store.refresh()
        XCTAssertNil(store.plusPromo)
        api.connections = [person(kim, "Kim", streak: 7), person(ada, "Ada", streak: 5)]
        await store.refresh()
        XCTAssertEqual(store.plusPromo, LiveStore.PlusPromo(connectionID: kim, name: "Kim"))
        store.plusPromoShown()
        XCTAssertTrue(store.promptedThisVisit, "it counts as this visit's one-time thing")
        store.dismissPlusPromo()
        XCTAssertNil(store.plusPromo)
        store.startNewVisit()
        api.connections = [person(kim, "Kim", streak: 8), person(ada, "Ada", streak: 7)]
        await store.refresh()
        XCTAssertNil(store.plusPromo, "never again on this install")
        XCTAssertTrue(defaults.bool(forKey: LiveStore.plusPromoKey))
    }

    func testNoCardWithPsstPlus() async {
        defaults.set(true, forKey: LiveStore.profileKey)
        let store = LiveStore(api: api, defaults: defaults)
        store.hasPlus = true
        let kim = UUID()
        api.connections = [person(kim, "Kim", streak: 6)]
        await store.refresh()
        api.connections = [person(kim, "Kim", streak: 7)]
        await store.refresh()
        XCTAssertNil(store.plusPromo)
        XCTAssertFalse(defaults.bool(forKey: LiveStore.plusPromoKey), "still unseen, for if Psst+ ends")
    }

    func testTheRatingPromptGoesFirstAndTheCardWaitsForALaterMoment() async {
        defaults.set(true, forKey: LiveStore.profileKey)
        // A day after the first Psst, so the rating may be asked.
        defaults.set(Date().addingTimeInterval(-2 * 86_400), forKey: LiveStore.firstPsstKey)
        let store = LiveStore(api: api, defaults: defaults)
        let kim = UUID(), ada = UUID(), sam = UUID()
        api.connections = [person(kim, "Kim", streak: 6), person(ada, "Ada", streak: 6), person(sam, "Sam", streak: 6)]
        await store.refresh()
        api.connections = [person(kim, "Kim", streak: 7), person(ada, "Ada", streak: 6), person(sam, "Sam", streak: 6)]
        await store.refresh()
        XCTAssertTrue(store.reviewDue)
        XCTAssertNil(store.plusPromo, "the rating prompt has this moment")
        store.didRequestReview()
        api.connections = [person(kim, "Kim", streak: 7), person(ada, "Ada", streak: 7), person(sam, "Sam", streak: 6)]
        await store.refresh()
        XCTAssertNil(store.plusPromo, "not on the same visit as the rating prompt")
        store.startNewVisit()
        api.connections = [person(kim, "Kim", streak: 7), person(ada, "Ada", streak: 7), person(sam, "Sam", streak: 7)]
        await store.refresh()
        XCTAssertEqual(store.plusPromo?.name, "Sam")
    }

    func testASameMomentBringsTheCard() {
        let store = LiveStore(api: api, defaults: defaults)
        let mia = UUID()
        store.arrival = Arrival(id: UUID(), connectionID: mia, senderName: "Mia", kind: .sameMoment)
        store.nextArrival()
        XCTAssertEqual(store.plusPromo, LiveStore.PlusPromo(connectionID: mia, name: "Mia"))
    }
}
