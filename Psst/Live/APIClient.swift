import Foundation

enum APIError: Error, Equatable {
    /// No connection, timeout or similar: nothing reached the server.
    case offline
    /// The request was cancelled (the app left the foreground, or its screen went away).
    /// Not a sign of being offline.
    case cancelled
    /// The server answered with an error code such as "not_connected".
    case server(status: Int, code: String)
    case signedOut
    case invalidResponse
}

/// Everything the app asks of the backend. Main-actor isolated: callers are UI state.
@MainActor
protocol PsstAPI: AnyObject {
    var isSignedIn: Bool { get }
    var accountID: UUID? { get }
    func activity(monthStart: Date) async throws -> [ActivitySummary]
    func superAllowance() async throws -> SuperAllowance
    func setSuperEffects(_ enabled: Bool) async throws
    func verifyPlus(signedTransaction: String) async throws
    func signUpAnonymously() async throws
    func setDisplayName(_ name: String) async throws
    func listConnections() async throws -> [ConnectionSummary]
    func listUnseen() async throws -> [UnseenSignal]
    func ackSignals(_ ids: [UUID]) async throws
    func sendSignal(eventID: UUID, connectionID: UUID, signal: Signal) async throws -> SendResult
    /// `prompt`: the daily prompt it answers (1.0.13, 1A), or nil.
    func sendDoodle(eventID: UUID, connectionID: UUID, strokes: DoodleStrokes, prompt: Int?) async throws -> SendResult
    func latestDoodle() async throws -> LatestDoodle?
    /// Psst+ for two (1.0.13, 4A 5A): who shares with whom, and choosing who gets yours.
    func plusStatus() async throws -> PlusStatus
    /// nil stops sharing. Refused unless you have your own Psst+, and at most once every 30 days.
    func setPlusShare(connectionID: UUID?) async throws -> PlusStatus
    /// Your Psst+ word (nil or "psst" = plain Psst), and what's saved now.
    func setPsstWord(_ word: String?) async throws
    func myPsstWord() async throws -> String?
    func createInvite() async throws -> CreatedInvite
    func createPsstInvite() async throws -> CreatedInvite
    /// A Psst link that holds a drawing, sealed until they join (doodle as the invite).
    /// `prompt`: the daily prompt it answers (1.0.14, 3A), or nil.
    func createDoodleInvite(strokes: DoodleStrokes, prompt: Int?) async throws -> CreatedInvite
    func previewInvite(code: String) async throws -> InvitePreview
    func acceptInvite(code: String) async throws -> AcceptedInvite
    func removeConnection(_ id: UUID) async throws
    func blockUser(_ id: UUID) async throws
    func unblockUser(_ id: UUID) async throws
    /// `eventID`: the doodle (or other Psst) being reported, kept as evidence (12A).
    func reportUser(_ id: UUID, eventID: UUID?) async throws
    func listBlocked() async throws -> [BlockedPerson]
    func listOpenInvites() async throws -> [OpenInvite]
    func inviteProgress() async throws -> InviteProgress?
    func revokeInvite(code: String) async throws
    func setNotificationSound(_ file: String) async throws
    func setNotificationStatus(_ enabled: Bool) async throws
    func registerDeviceToken(_ token: String, environment: String) async throws
    /// The widget's read pass (WidgetReadToken): lets it read widget_state without your session.
    func registerWidgetToken(_ token: String) async throws
    func appRequirements() async throws -> AppRequirements
    func reportAppVersion(_ version: String, build: Int) async throws
    func setTimeZone(_ identifier: String) async throws
    func weeklyRecap() async throws -> WeeklyRecap
    func weeklyRecapStatus() async throws -> WeeklyRecapStatus
    func setWeeklyRecap(_ enabled: Bool) async throws
    /// The streak saver (5A): one 8 PM reminder when a streak is about to go out.
    func streakSaverStatus() async throws -> StreakSaverStatus
    func setStreakReminders(_ enabled: Bool) async throws
    func deleteAccount() async throws
    func signOutLocally()
    /// Reads the saved session again: before the first unlock after a restart the
    /// keychain can't be read, so a launch then finds none (see LiveStore.start).
    func reloadSession()
}

extension PsstAPI {
    var accountID: UUID? { nil }
    func reportUser(_ id: UUID) async throws { try await reportUser(id, eventID: nil) }
    func registerWidgetToken(_ token: String) async throws { throw APIError.server(status: 503, code: "feature_unavailable") }
    func reloadSession() {}
    func activity(monthStart: Date) async throws -> [ActivitySummary] { throw APIError.server(status: 503, code: "feature_unavailable") }
    func superAllowance() async throws -> SuperAllowance { throw APIError.server(status: 503, code: "feature_unavailable") }
    func setSuperEffects(_ enabled: Bool) async throws { throw APIError.server(status: 503, code: "feature_unavailable") }
    func verifyPlus(signedTransaction: String) async throws { throw APIError.server(status: 503, code: "feature_unavailable") }
    func appRequirements() async throws -> AppRequirements { AppRequirements(minBuild: 0, latestBuild: 0, latestVersion: nil) }
    func reportAppVersion(_ version: String, build: Int) async throws {}
    func setTimeZone(_ identifier: String) async throws {}
    func createPsstInvite() async throws -> CreatedInvite { throw APIError.server(status: 503, code: "feature_unavailable") }
    func createDoodleInvite(strokes: DoodleStrokes, prompt: Int?) async throws -> CreatedInvite {
        throw APIError.server(status: 503, code: "feature_unavailable")
    }
    func inviteProgress() async throws -> InviteProgress? { nil }
    func sendDoodle(eventID: UUID, connectionID: UUID, strokes: DoodleStrokes, prompt: Int?) async throws -> SendResult {
        throw APIError.server(status: 503, code: "feature_unavailable")
    }
    func latestDoodle() async throws -> LatestDoodle? { nil }
    func plusStatus() async throws -> PlusStatus { throw APIError.server(status: 503, code: "feature_unavailable") }
    func setPlusShare(connectionID: UUID?) async throws -> PlusStatus {
        throw APIError.server(status: 503, code: "feature_unavailable")
    }
    func setPsstWord(_ word: String?) async throws { throw APIError.server(status: 503, code: "feature_unavailable") }
    func myPsstWord() async throws -> String? { nil }
    func weeklyRecap() async throws -> WeeklyRecap { throw APIError.server(status: 503, code: "feature_unavailable") }
    func weeklyRecapStatus() async throws -> WeeklyRecapStatus { throw APIError.server(status: 503, code: "feature_unavailable") }
    func setWeeklyRecap(_ enabled: Bool) async throws { throw APIError.server(status: 503, code: "feature_unavailable") }
    func streakSaverStatus() async throws -> StreakSaverStatus { throw APIError.server(status: 503, code: "feature_unavailable") }
    func setStreakReminders(_ enabled: Bool) async throws { throw APIError.server(status: 503, code: "feature_unavailable") }
}

struct AuthSession: Codable, Equatable {
    var accessToken: String
    var refreshToken: String
    var userID: UUID
    var expiresAt: Date
}

/// Supabase Auth, PostgREST and Edge Functions over URLSession.
@MainActor
final class APIClient: PsstAPI {
    private let config: AppConfig
    private let urlSession: URLSession
    private let store: SessionStore
    private var session: AuthSession?

    init(config: AppConfig, urlSession: URLSession = .shared, store: SessionStore = KeychainSessionStore()) {
        self.config = config
        self.urlSession = urlSession
        self.store = store
        store.moveToSharedGroupIfNeeded()
        self.session = store.load()
    }

    var isSignedIn: Bool { session != nil }
    var accountID: UUID? { session?.userID }

    func reloadSession() {
        guard session == nil else { return }
        store.moveToSharedGroupIfNeeded()
        session = store.load()
    }

    func activity(monthStart: Date) async throws -> [ActivitySummary] {
        try await rpc("personal_activity_all", ["p_month_start": monthStart.ISO8601Format()])
    }
    func superAllowance() async throws -> SuperAllowance { try await rpc("super_allowance", [String: String]()) }
    func setSuperEffects(_ enabled: Bool) async throws { try await rpcVoid("set_super_effects", ["p_enabled": enabled]) }
    func verifyPlus(signedTransaction: String) async throws {
        let _: EmptyResponse = try await authorizedRequest(path: "functions/v1/verify-plus", body: ["signed_transaction": signedTransaction])
    }

    // MARK: Auth

    private struct AuthResponse: Decodable {
        struct User: Decodable { let id: UUID }
        let accessToken: String
        let refreshToken: String
        let expiresIn: Double
        let user: User

        var session: AuthSession {
            AuthSession(accessToken: accessToken, refreshToken: refreshToken, userID: user.id,
                        expiresAt: Date().addingTimeInterval(expiresIn))
        }
    }

    func signUpAnonymously() async throws {
        let response: AuthResponse = try await request(
            path: "auth/v1/signup", body: ["data": [String: String]()], authorized: false)
        setSession(response.session)
    }

    /// Callers that need a fresh token at the same moment share one refresh: the
    /// refresh token rotates, so two parallel refreshes would invalidate each other.
    private var refreshing: Task<AuthSession, Error>?

    private func refreshIfNeeded(force: Bool = false) async throws -> AuthSession {
        // None in memory can mean the keychain was still locked when the app started.
        if session == nil { session = store.load() }
        guard let current = session else { throw APIError.signedOut }
        guard force || current.expiresAt.timeIntervalSinceNow < 60 else { return current }
        if let refreshing { return try await refreshing.value }
        let task = Task { try await self.refresh(current) }
        refreshing = task
        defer { refreshing = nil }
        return try await task.value
    }

    private func refresh(_ current: AuthSession) async throws -> AuthSession {
        // The Control Center button (widget extension, 2A) refreshes the same session
        // when it sends. If it has rotated the token since, use its session instead.
        if let stored = newerStoredSession(than: current) {
            session = stored
            if stored.expiresAt.timeIntervalSinceNow >= 60 { return stored }
            return try await refreshFromServer(stored)
        }
        return try await refreshFromServer(current)
    }

    /// The stored session, when something else (the widget) saved a newer one for this account.
    private func newerStoredSession(than current: AuthSession) -> AuthSession? {
        guard let stored = store.load(), stored.userID == current.userID,
              stored.refreshToken != current.refreshToken else { return nil }
        return stored
    }

    private func refreshFromServer(_ current: AuthSession) async throws -> AuthSession {
        do {
            let response: AuthResponse = try await request(
                path: "auth/v1/token?grant_type=refresh_token",
                body: ["refresh_token": current.refreshToken], authorized: false)
            setSession(response.session)
            return response.session
        } catch APIError.server(let status, let code) {
            // Accounts are anonymous: signing out loses them for good. Only a session
            // the server says is gone ends it; rate limits and hiccups are temporary.
            guard Self.isDeadSession(status: status, code: code) else { throw APIError.offline }
            // "Already used" can just mean the widget rotated it a moment ago: never
            // sign out (anonymous accounts can't come back) while a newer one is stored.
            if let stored = newerStoredSession(than: current) {
                session = stored
                return stored
            }
            // The widget may have its reply but not have saved it yet: look once more.
            // If it's still the same, keep the session and try again later rather than
            // lose the account (1.0.9 audit). Other dead sessions still sign out.
            if code == "refresh_token_already_used" {
                try? await Task.sleep(for: .seconds(1))
                if let stored = newerStoredSession(than: current) {
                    session = stored
                    return stored
                }
                throw APIError.offline
            }
            signOutLocally()
            throw APIError.signedOut
        }
    }

    nonisolated static func isDeadSession(status: Int, code: String) -> Bool {
        let dead: Set<String> = ["refresh_token_not_found", "refresh_token_already_used", "session_not_found",
                                 "session_expired", "user_not_found", "user_banned", "invalid_grant", "bad_jwt"]
        return [400, 401, 403].contains(status) && dead.contains(code)
    }

    private func setSession(_ new: AuthSession?) {
        session = new
        store.save(new)
    }

    func signOutLocally() {
        setSession(nil)
    }

    // MARK: Calls

    func setDisplayName(_ name: String) async throws {
        try await rpcVoid("set_display_name", ["p_name": name])
    }

    func listConnections() async throws -> [ConnectionSummary] {
        try await rpc("list_connections", [String: String]())
    }

    func listUnseen() async throws -> [UnseenSignal] {
        try await rpc("list_unseen", [String: String]())
    }

    func ackSignals(_ ids: [UUID]) async throws {
        guard !ids.isEmpty else { return }
        let _: Int = try await rpc("ack_signals", ["p_event_ids": ids])
    }

    func sendSignal(eventID: UUID, connectionID: UUID, signal: Signal) async throws -> SendResult {
        try await authorizedRequest(path: "functions/v1/send-signal", body: [
            "event_id": eventID.uuidString.lowercased(),
            "connection_id": connectionID.uuidString.lowercased(),
            "effect_id": signal.rawValue,
        ])
    }

    private struct DoodleBody: Encodable {
        let event_id: String
        let connection_id: String
        let effect_id = "doodle"
        let doodle: DoodleStrokes
        /// Left out when nil, so older servers see the same body as before.
        let prompt: Int?
    }

    func sendDoodle(eventID: UUID, connectionID: UUID, strokes: DoodleStrokes, prompt: Int?) async throws -> SendResult {
        try await authorizedRequest(path: "functions/v1/send-signal", body: DoodleBody(
            event_id: eventID.uuidString.lowercased(), connection_id: connectionID.uuidString.lowercased(), doodle: strokes,
            prompt: prompt))
    }

    func latestDoodle() async throws -> LatestDoodle? {
        try await rpc("latest_doodle", [String: String]())
    }

    func setPsstWord(_ word: String?) async throws {
        try await rpcVoid("set_psst_word", ["p_word": word ?? "psst"])
    }

    func plusStatus() async throws -> PlusStatus {
        try await rpc("plus_status", [String: String]())
    }

    /// {"p_connection_id": "…"} or {"p_connection_id": null} to stop sharing.
    private struct PlusShareBody: Encodable {
        let connectionID: UUID?
        enum CodingKeys: String, CodingKey { case connectionID = "p_connection_id" }
        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(connectionID?.uuidString.lowercased(), forKey: .connectionID)
        }
    }

    func setPlusShare(connectionID: UUID?) async throws -> PlusStatus {
        try await rpc("set_plus_share", PlusShareBody(connectionID: connectionID))
    }

    func myPsstWord() async throws -> String? {
        try await rpc("my_psst_word", [String: String]())
    }

    func createInvite() async throws -> CreatedInvite {
        try await rpc("create_invite", [String: String]())
    }
    func createPsstInvite() async throws -> CreatedInvite {
        try await rpc("create_psst_invite", [String: String]())
    }

    private struct DoodleInviteBody: Encodable {
        let p_doodle: DoodleStrokes
        /// Left out when nil, so the call is the same as before 1.0.14.
        let p_prompt: Int?
    }

    func createDoodleInvite(strokes: DoodleStrokes, prompt: Int?) async throws -> CreatedInvite {
        try await rpc("create_psst_invite", DoodleInviteBody(p_doodle: strokes, p_prompt: prompt))
    }

    func previewInvite(code: String) async throws -> InvitePreview {
        try await rpc("preview_invite", ["p_code": code])
    }

    /// Through the accept-invite function, which also tells the inviter "Kim is in".
    /// Falls back to the plain RPC if that function isn't deployed yet.
    func acceptInvite(code: String) async throws -> AcceptedInvite {
        do {
            return try await authorizedRequest(path: "functions/v1/accept-invite", body: ["code": code])
        } catch APIError.server(404, let error) where !error.hasPrefix("invite_") {
            return try await rpc("accept_invite", ["p_code": code])
        }
    }

    func removeConnection(_ id: UUID) async throws {
        try await rpcVoid("remove_connection", ["p_connection_id": id.uuidString])
    }

    func blockUser(_ id: UUID) async throws {
        try await rpcVoid("block_user", ["p_user_id": id.uuidString])
    }

    func reportUser(_ id: UUID, eventID: UUID?) async throws {
        var params = ["p_user_id": id.uuidString]
        if let eventID { params["p_event_id"] = eventID.uuidString }
        try await rpcVoid("report_user", params)
    }

    func unblockUser(_ id: UUID) async throws {
        try await rpcVoid("unblock_user", ["p_user_id": id.uuidString])
    }

    func listBlocked() async throws -> [BlockedPerson] {
        try await rpc("list_blocked", [String: String]())
    }

    func listOpenInvites() async throws -> [OpenInvite] {
        try await rpc("list_open_invites", [String: String]())
    }

    func inviteProgress() async throws -> InviteProgress? {
        try await rpc("invite_progress", [String: String]())
    }

    func revokeInvite(code: String) async throws {
        try await rpcVoid("revoke_invite", ["p_code": code])
    }

    func setNotificationSound(_ file: String) async throws {
        try await rpcVoid("set_notification_sound", ["p_sound": file])
    }

    func setNotificationStatus(_ enabled: Bool) async throws {
        try await rpcVoid("set_notification_status", ["p_enabled": enabled])
    }

    func registerDeviceToken(_ token: String, environment: String) async throws {
        try await rpcVoid("register_device_token", ["p_token": token, "p_environment": environment])
    }

    func registerWidgetToken(_ token: String) async throws {
        try await rpcVoid("register_widget_token", ["p_token": token])
    }

    /// Readable before sign-in (anon key only), so onboarding can ask for an update too.
    func appRequirements() async throws -> AppRequirements {
        try await request(path: "rest/v1/rpc/app_requirements", body: [String: String](), authorized: false)
    }

    func reportAppVersion(_ version: String, build: Int) async throws {
        struct Params: Encodable { let p_version: String; let p_build: Int }
        try await rpcVoid("report_app_version", Params(p_version: version, p_build: build))
    }

    func setTimeZone(_ identifier: String) async throws {
        try await rpcVoid("set_time_zone", ["p_time_zone": identifier])
    }

    func weeklyRecap() async throws -> WeeklyRecap { try await rpc("weekly_recap", [String: String]()) }
    func weeklyRecapStatus() async throws -> WeeklyRecapStatus { try await rpc("weekly_recap_status", [String: String]()) }
    func setWeeklyRecap(_ enabled: Bool) async throws { try await rpcVoid("set_weekly_recap", ["p_enabled": enabled]) }
    func streakSaverStatus() async throws -> StreakSaverStatus { try await rpc("streak_saver_status", [String: String]()) }
    func setStreakReminders(_ enabled: Bool) async throws { try await rpcVoid("set_streak_reminders", ["p_enabled": enabled]) }

    func deleteAccount() async throws {
        let _: EmptyResponse = try await authorizedRequest(path: "functions/v1/delete-account", body: [String: String]())
        signOutLocally()
    }

    // MARK: Plumbing

    private struct EmptyResponse: Decodable {}

    private func rpc<Params: Encodable, Response: Decodable>(_ name: String, _ params: Params) async throws -> Response {
        try await authorizedRequest(path: "rest/v1/rpc/\(name)", body: params)
    }

    private func rpcVoid<Params: Encodable>(_ name: String, _ params: Params) async throws {
        let _: EmptyResponse = try await authorizedRequest(path: "rest/v1/rpc/\(name)", body: params)
    }

    private func authorizedRequest<Body: Encodable, Response: Decodable>(path: String, body: Body) async throws -> Response {
        do {
            return try await request(path: path, body: body, authorized: true)
        } catch APIError.server(401, _) {
            // The access token may have been revoked or expired early: refresh once.
            _ = try await refreshIfNeeded(force: true)
            return try await request(path: path, body: body, authorized: true)
        }
    }

    private func request<Body: Encodable, Response: Decodable>(
        path: String, body: Body, authorized: Bool
    ) async throws -> Response {
        var request = URLRequest(url: URL(string: path, relativeTo: config.baseURL)!)
        request.httpMethod = "POST"
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(config.anonKey, forHTTPHeaderField: "apikey")
        if authorized {
            let current = try await refreshIfNeeded()
            request.setValue("Bearer \(current.accessToken)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await fetch(request, path: path)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            throw APIError.server(status: http.statusCode, code: Self.errorCode(from: data))
        }
        if data.isEmpty || http.statusCode == 204, let empty = EmptyResponse() as? Response {
            return empty
        }
        do {
            return try Self.decoder.decode(Response.self, from: data)
        } catch {
            if let empty = EmptyResponse() as? Response { return empty }
            throw APIError.invalidResponse
        }
    }

    /// One request, with one immediate retry when iOS reports the connection was lost:
    /// it drops idle connections while the app is in the background, so the first
    /// request after coming back often fails that way and succeeds on a second try.
    /// Calls that would duplicate something if repeated are never retried.
    private func fetch(_ request: URLRequest, path: String) async throws -> (Data, URLResponse) {
        do {
            return try await urlSession.data(for: request)
        } catch let error as URLError where error.code == .networkConnectionLost && Self.isRetryable(path) {
            do { return try await urlSession.data(for: request) } catch { throw Self.apiError(for: error) }
        } catch {
            throw Self.apiError(for: error)
        }
    }

    nonisolated static func apiError(for error: Error) -> APIError {
        if (error as? URLError)?.code == .cancelled || error is CancellationError { return .cancelled }
        return .offline
    }

    /// Creating an invite or reporting someone twice would make two; everything
    /// else is safe to repeat (sends reuse their event ID).
    nonisolated static func isRetryable(_ path: String) -> Bool {
        !["rest/v1/rpc/create_invite", "rest/v1/rpc/report_user"].contains(path)
    }

    /// PostgREST errors carry the code in "message"; functions use "error"; auth uses "error_code".
    nonisolated static func errorCode(from data: Data) -> String {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return "unknown" }
        // Older Auth servers say "invalid_grant" for any bad refresh token, with the reason in the description.
        if object["error_code"] == nil, object["error"] as? String == "invalid_grant",
           (object["error_description"] as? String)?.localizedCaseInsensitiveContains("already used") == true {
            return "refresh_token_already_used"
        }
        for key in ["error_code", "error", "message", "msg"] {
            if let value = object[key] as? String, !value.isEmpty { return value }
        }
        return "unknown"
    }

    static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .custom { decoder in
            let string = try decoder.singleValueContainer().decode(String.self)
            if let date = parseTimestamp(string) { return date }
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Unrecognized date \(string)"))
        }
        return decoder
    }()

    /// Postgres timestamps: "2026-09-24T06:10:12.123456+00:00", with 0–6 fractional digits.
    nonisolated static func parseTimestamp(_ string: String) -> Date? {
        var normalized = string.replacingOccurrences(of: " ", with: "T")
        if let dot = normalized.firstIndex(of: ".") {
            let fractionStart = normalized.index(after: dot)
            let fractionEnd = normalized[fractionStart...].firstIndex { !$0.isNumber } ?? normalized.endIndex
            var digits = String(normalized[fractionStart..<fractionEnd])
            digits = String((digits + "000").prefix(3))
            normalized.replaceSubrange(fractionStart..<fractionEnd, with: digits)
        }
        if let date = withFraction.date(from: normalized) { return date }
        return plain.date(from: normalized)
    }

    // Made once: formatters are costly to create, and safe to share for parsing.
    private nonisolated(unsafe) static let withFraction: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
    private nonisolated(unsafe) static let plain: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()
}

// MARK: Session storage

protocol SessionStore {
    func load() -> AuthSession?
    func save(_ session: AuthSession?)
    /// Moves a session saved by an older version into the group shared with the widget.
    func moveToSharedGroupIfNeeded()
}

extension SessionStore {
    func moveToSharedGroupIfNeeded() {}
}

/// Stored so notification actions can use it after first unlock; never synced off the device.
/// Since 1.0.6 it lives in a keychain group shared with the widget extension, so the
/// Control Center button can send a Psst without opening the app (2A).
struct KeychainSessionStore: SessionStore {
    var sharedGroup: String? = KeychainSessionStore.configuredGroup

    /// "TEAMID.group.<bundle id>" from Info.plist; nil when the build isn't signed for it.
    static var configuredGroup: String? {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "PSSTKeychainGroup") as? String,
              !group.isEmpty, !group.contains("$("), !group.hasPrefix("group.") else { return nil }
        return group
    }

    private let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "app.psst.session",
        kSecAttrAccount as String: "session",
    ]

    func moveToSharedGroupIfNeeded() {
        guard let sharedGroup else { return }
        var inShared = query
        inShared[kSecAttrAccessGroup as String] = sharedGroup
        if SecItemCopyMatching(inShared as CFDictionary, nil) == errSecSuccess { return }
        var lookup = query
        lookup[kSecReturnData as String] = true
        lookup[kSecReturnAttributes as String] = true
        lookup[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        guard SecItemCopyMatching(lookup as CFDictionary, &result) == errSecSuccess,
              let found = result as? [String: Any], let data = found[kSecValueData as String] as? Data else { return }
        // Add the shared copy first; only then remove the old one, so the session is never lost.
        var shared = inShared
        shared[kSecValueData as String] = data
        shared[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        guard SecItemAdd(shared as CFDictionary, nil) == errSecSuccess else { return }
        if let oldGroup = found[kSecAttrAccessGroup as String] as? String, oldGroup != sharedGroup {
            var old = query
            old[kSecAttrAccessGroup as String] = oldGroup
            SecItemDelete(old as CFDictionary)
        }
    }

    /// The shared copy first (the one save writes and the widget reads), then any.
    func load() -> AuthSession? {
        if let sharedGroup {
            var shared = query
            shared[kSecAttrAccessGroup as String] = sharedGroup
            if let session = load(matching: shared) { return session }
        }
        return load(matching: query)
    }

    private func load(matching match: [String: Any]) -> AuthSession? {
        var lookup = match
        lookup[kSecReturnData as String] = true
        lookup[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        guard SecItemCopyMatching(lookup as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data
        else { return nil }
        return try? JSONDecoder().decode(AuthSession.self, from: data)
    }

    /// Updates the saved session in place: deleting it first would leave a moment
    /// (or, if the app is stopped there, for good) with no session at all.
    func save(_ session: AuthSession?) {
        guard let session else {
            SecItemDelete(query as CFDictionary)
            return
        }
        guard let data = try? JSONEncoder().encode(session) else { return }
        if let sharedGroup {
            var shared = query
            shared[kSecAttrAccessGroup as String] = sharedGroup
            if upsert(shared, data: data) { return }
        }
        upsert(query, data: data)
    }

    @discardableResult
    private func upsert(_ match: [String: Any], data: Data) -> Bool {
        let status = SecItemUpdate(match as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        guard status == errSecItemNotFound else { return status == errSecSuccess }
        var item = match
        item[kSecValueData as String] = data
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        return SecItemAdd(item as CFDictionary, nil) == errSecSuccess
    }
}
