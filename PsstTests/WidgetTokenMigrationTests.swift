import XCTest
@testable import Psst

/// The Keychain in tests: one token in memory. `writable = false` is a phone that
/// hasn't been unlocked since it started, when the Keychain can't be written.
final class MemoryTokenVault: WidgetTokenVault {
    var token: String?
    var writable = true

    func read() -> String? { token }

    @discardableResult
    func write(_ token: String) -> Bool {
        guard writable else { return false }
        self.token = token
        return true
    }

    func delete() { token = nil }
}

/// 30 Dec 2026: the widget's read token moves from the App Group to the shared Keychain.
@MainActor
final class WidgetTokenMigrationTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!

    override func setUp() async throws {
        suite = "WidgetTokenMigrationTests.\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suite)
    }

    func testMigrationMovesTheTokenAndDeletesTheOldCopy() {
        let vault = MemoryTokenVault()
        defaults.set("old-token", forKey: WidgetReadToken.tokenKey)
        defaults.set(UUID().uuidString, forKey: WidgetReadToken.accountKey)

        WidgetReadToken.migrateIfNeeded(from: defaults, to: vault)

        XCTAssertEqual(vault.token, "old-token")
        XCTAssertNil(defaults.string(forKey: WidgetReadToken.tokenKey))
        XCTAssertNotNil(defaults.string(forKey: WidgetReadToken.accountKey), "still registered: no new token needed")
    }

    func testMigrationKeepsTheOldCopyWhenTheKeychainCantBeWritten() {
        let vault = MemoryTokenVault()
        vault.writable = false
        defaults.set("old-token", forKey: WidgetReadToken.tokenKey)

        WidgetReadToken.migrateIfNeeded(from: defaults, to: vault)

        XCTAssertNil(vault.token)
        XCTAssertEqual(defaults.string(forKey: WidgetReadToken.tokenKey), "old-token", "tried again next launch")
    }

    func testTheAppGroupCopyWinsBecauseOnlyAnOlderAppWritesIt() {
        let vault = MemoryTokenVault()
        vault.token = "stale"
        defaults.set("newer", forKey: WidgetReadToken.tokenKey)

        WidgetReadToken.migrateIfNeeded(from: defaults, to: vault)

        XCTAssertEqual(vault.token, "newer")
        XCTAssertNil(defaults.string(forKey: WidgetReadToken.tokenKey))
    }

    func testNothingToMigrateLeavesTheKeychainAlone() {
        let vault = MemoryTokenVault()
        vault.token = "current"

        WidgetReadToken.migrateIfNeeded(from: defaults, to: vault)

        XCTAssertEqual(vault.token, "current")
    }

    func testARegisteredTokenIsNotSentAgainAfterMigration() async {
        let vault = MemoryTokenVault()
        let api = FakeAPI()
        let account = UUID()
        api.accountID = account
        defaults.set("old-token", forKey: WidgetReadToken.tokenKey)
        defaults.set(account.uuidString, forKey: WidgetReadToken.accountKey)

        await WidgetReadToken.register(for: account, api: api, in: defaults, vault: vault)

        XCTAssertEqual(vault.token, "old-token")
        XCTAssertTrue(api.widgetTokens.isEmpty, "the server already has it")
        XCTAssertNil(defaults.string(forKey: WidgetReadToken.tokenKey))
    }

    func testNoNewTokenWhileTheKeychainCantBeWritten() async {
        let vault = MemoryTokenVault()
        vault.writable = false
        let api = FakeAPI()
        let account = UUID()
        api.accountID = account

        await WidgetReadToken.register(for: account, api: api, in: defaults, vault: vault)

        XCTAssertTrue(api.widgetTokens.isEmpty)
        XCTAssertNil(defaults.string(forKey: WidgetReadToken.accountKey))
        XCTAssertNil(defaults.string(forKey: WidgetReadToken.tokenKey), "never falls back to the App Group")
    }

    func testClearRemovesBothCopies() {
        let vault = MemoryTokenVault()
        vault.token = "current"
        defaults.set("old-token", forKey: WidgetReadToken.tokenKey)
        defaults.set(UUID().uuidString, forKey: WidgetReadToken.accountKey)

        WidgetReadToken.clear(in: defaults, vault: vault)

        XCTAssertNil(vault.token)
        XCTAssertNil(defaults.string(forKey: WidgetReadToken.tokenKey))
        XCTAssertNil(defaults.string(forKey: WidgetReadToken.accountKey))
    }

    /// Sign-out leaves none of what the widget saved itself about your people.
    func testForgetWidgetStateClearsTheWidgetsOwnKeys() {
        for key in WidgetBridge.widgetOwnKeys { defaults.set(Data([1]), forKey: key) }
        defaults.set("link", forKey: WidgetLink.tokenKey)

        WidgetBridge.forgetWidgetState(in: defaults)

        for key in WidgetBridge.widgetOwnKeys { XCTAssertNil(defaults.object(forKey: key), key) }
        XCTAssertTrue(WidgetBridge.widgetOwnKeys.contains("psst.widget.back.shownDoodle"))
        XCTAssertEqual(defaults.string(forKey: WidgetLink.tokenKey), "link", "the install's link token isn't an account's")
    }
}
