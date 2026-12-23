import XCTest
@testable import Psst

/// The daily doodle prompt (1.0.13, owner picks 1A 2A 3A, 22 Dec 2026).
@MainActor
final class DailyPromptTests: XCTestCase {
    private var api: FakeAPI!
    private var defaults: UserDefaults!
    private var suite: String!

    override func setUp() async throws {
        suite = "DailyPromptTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
        api = FakeAPI()
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suite)
    }

    private let istanbul = TimeZone(identifier: "Europe/Istanbul")!
    private let losAngeles = TimeZone(identifier: "America/Los_Angeles")!

    /// A wall-clock time in a time zone.
    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0, in zone: TimeZone) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    func testSixtyPromptsNumberedInOrderEachWithACaption() {
        XCTAssertEqual(DailyPrompt.all.count, 60)
        XCTAssertEqual(DailyPrompt.all.map(\.number), Array(0..<60), "a prompt's number is its place in the list")
        XCTAssertEqual(Set(DailyPrompt.all.map(\.text)).count, 60, "no prompt twice")
        for prompt in DailyPrompt.all {
            XCTAssertFalse(prompt.text.isEmpty)
            XCTAssertFalse(prompt.caption.isEmpty)
        }
    }

    func testTheSamePromptAllDayAndTheNextOneTomorrow() {
        let morning = DailyPrompt.number(for: date(2026, 12, 22, 0, 1, in: istanbul), timeZone: istanbul)
        XCTAssertEqual(DailyPrompt.number(for: date(2026, 12, 22, 12, in: istanbul), timeZone: istanbul), morning)
        XCTAssertEqual(DailyPrompt.number(for: date(2026, 12, 22, 23, 59, in: istanbul), timeZone: istanbul), morning)
        XCTAssertEqual(DailyPrompt.number(for: date(2026, 12, 23, 0, 1, in: istanbul), timeZone: istanbul), (morning + 1) % 60)
    }

    func testDayZeroIsTheFirstPromptAndTheListComesRound() {
        XCTAssertEqual(DailyPrompt.day(for: date(2026, 1, 1, 9, in: istanbul), timeZone: istanbul), 0)
        XCTAssertEqual(DailyPrompt.number(for: date(2026, 1, 1, 9, in: istanbul), timeZone: istanbul), 0)
        XCTAssertEqual(DailyPrompt.number(for: date(2026, 3, 2, 9, in: istanbul), timeZone: istanbul), 0, "60 days later")
        XCTAssertEqual(DailyPrompt.number(for: date(2025, 12, 31, 9, in: istanbul), timeZone: istanbul), 59, "before day 0 too")
    }

    func testFollowsThePhonesOwnCalendarDay() {
        // 22:30 UTC on 22 Dec: already the 23rd in Istanbul, still the 22nd in Los Angeles.
        let instant = date(2026, 12, 22, 22, 30, in: TimeZone(identifier: "UTC")!)
        let there = DailyPrompt.number(for: instant, timeZone: istanbul)
        let here = DailyPrompt.number(for: instant, timeZone: losAngeles)
        XCTAssertEqual(there, (here + 1) % 60)
        XCTAssertEqual(here, DailyPrompt.number(for: date(2026, 12, 22, 9, in: losAngeles), timeZone: losAngeles))
        // Everyone on the same calendar day gets the same prompt, wherever they are.
        XCTAssertEqual(DailyPrompt.number(for: date(2026, 12, 22, 9, in: istanbul), timeZone: istanbul), here)
    }

    func testAKnownNumberGivesItsPromptAndAnUnknownOneNothing() {
        XCTAssertEqual(DailyPrompt.numbered(3)?.number, 3)
        XCTAssertNil(DailyPrompt.numbered(nil))
        XCTAssertNil(DailyPrompt.numbered(-1))
        XCTAssertNil(DailyPrompt.numbered(60), "from a newer version with more prompts")
    }

    func testAnsweredTodayLastsUntilMidnight() {
        let today = date(2026, 12, 22, 10, in: istanbul)
        XCTAssertFalse(DailyPrompt.isAnswered(on: today, timeZone: istanbul, defaults: defaults))
        DailyPrompt.markAnswered(on: today, timeZone: istanbul, defaults: defaults)
        XCTAssertTrue(DailyPrompt.isAnswered(on: date(2026, 12, 22, 23, 59, in: istanbul), timeZone: istanbul, defaults: defaults))
        XCTAssertFalse(DailyPrompt.isAnswered(on: date(2026, 12, 23, 0, 1, in: istanbul), timeZone: istanbul, defaults: defaults))
    }

    func testHomeShowsTodaysPromptUntilItIsAnswered() {
        var clock = Date()
        let store = LiveStore(api: api, defaults: defaults, now: { clock })
        XCTAssertEqual(store.todaysPrompt, DailyPrompt.today(clock))
        store.notePromptAnswered()
        XCTAssertNil(store.todaysPrompt, "answered to anyone: gone for the day")
        XCTAssertNil(LiveStore(api: api, defaults: defaults, now: { clock }).todaysPrompt, "kept on this phone")
        clock = clock.addingTimeInterval(86_400)
        XCTAssertEqual(store.todaysPrompt, DailyPrompt.today(clock), "a new prompt tomorrow")
    }

    func testADoodleSentForThePromptCarriesItsNumberAndAnswersIt() async {
        let mia = ConnectionSummary(connectionId: UUID(), otherId: UUID(), otherName: "Mia", lastEventId: nil, lastFromMe: nil,
                                    lastEffect: nil, lastCreatedAt: nil, lastSeenAt: nil, unseenCount: 0)
        api.connections = [mia]
        api.acceptsDoodles = true
        let store = LiveStore(api: api, defaults: defaults, sentDisplayDuration: .zero)
        await store.refresh()
        let strokes: DoodleStrokes = [[[0.1, 0.1], [0.5, 0.5]]]
        await store.sendDoodle(mia, strokes: strokes)?.value
        XCTAssertNotNil(store.todaysPrompt, "an ordinary doodle doesn't answer it")
        let prompt = store.todaysPrompt?.number
        await store.sendDoodle(mia, strokes: strokes, prompt: prompt)?.value
        XCTAssertEqual(api.sentDoodlePrompts, [nil, prompt])
        XCTAssertNil(store.todaysPrompt)
    }

    func testAFailedPromptDoodleLeavesThePromptUp() async {
        let mia = ConnectionSummary(connectionId: UUID(), otherId: UUID(), otherName: "Mia", lastEventId: nil, lastFromMe: nil,
                                    lastEffect: nil, lastCreatedAt: nil, lastSeenAt: nil, unseenCount: 0)
        api.connections = [mia]
        let store = LiveStore(api: api, defaults: defaults, sentDisplayDuration: .zero)
        await store.refresh()
        await store.sendDoodle(mia, strokes: [[[0.1, 0.1]]], prompt: store.todaysPrompt?.number)?.value
        XCTAssertNotNil(store.todaysPrompt, "not sent, not answered")
    }

    func testTheServerSendsThePromptWithTheDoodle() throws {
        let unseen = try APIClient.decoder.decode([UnseenSignal].self, from: Data("""
            [{"id": "\(UUID().uuidString)", "connection_id": "\(UUID().uuidString)", "sender_id": "\(UUID().uuidString)",
              "sender_name": "Mia", "effect_id": "doodle", "created_at": "2026-12-22T09:00:00.123456+00:00",
              "same_moment": false, "doodle": [[[0.1, 0.2]]], "word": null, "prompt": 17}]
            """.utf8))
        XCTAssertEqual(unseen.first?.prompt, 17)
        let latest = try APIClient.decoder.decode(LatestDoodle.self, from: Data("""
            {"event_id": "\(UUID().uuidString)", "connection_id": "\(UUID().uuidString)", "sender_name": "Mia",
             "created_at": "2026-12-22T09:00:00+00:00", "doodle": [[[0.1, 0.2]]]}
            """.utf8))
        XCTAssertNil(latest.prompt, "older servers leave it out")
    }
}
