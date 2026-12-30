import StoreKit
import SwiftUI

/// Psst+ (owner decision): one optional, non-consumable unlock with personal
/// extras only. Sending, receiving, Psst back and invites never depend on it.
///
/// The entitlement comes only from StoreKit's verified transactions, re-read at
/// launch and whenever a transaction changes (purchase on another device,
/// Ask to Buy approval, refund or revocation).
@MainActor
@Observable
final class Purchases {
    nonisolated static let productID = "psstplus.unlock"

    enum State: Equatable {
        case idle
        case purchasing
        /// Ask to Buy or a payment that needs attention; it finishes later.
        case pending
        case failed(String)
    }

    private(set) var product: Product?
    /// Your own verified purchase on this Apple Account.
    private(set) var ownsPlus = false
    /// Psst+ for two (1.0.13, owner picks 4A 5A): who shares with whom, from the
    /// server's plus_status(). Kept on this phone, so a Psst+ shared with you still
    /// works offline as last known.
    private(set) var share: PlusStatus? = nil
    private(set) var signedTransaction: String?
    private(set) var state: State = .idle
    private(set) var loadFailed = false

    @ObservationIgnored private var updates: Task<Void, Never>?
    @ObservationIgnored private let defaults: UserDefaults

    static let shareKey = "psst.plus.share"

    /// Psst+ is unlocked: your own purchase, or someone's shared with you (4A).
    var isUnlocked: Bool { Self.unlocks(own: ownsPlus, share: share) }

    /// The person whose Psst+ you have, when it isn't your own: "Psst+ from Mia".
    var sharedBy: String? { ownsPlus ? nil : share?.sharedBy }

    nonisolated static func unlocks(own: Bool, share: PlusStatus?) -> Bool {
        own || share?.isSharedWithMe == true
    }

    /// 2A (1.0.14): Psst+ shared with you and none of your own, so the sheet offers
    /// your own. Once bought, `ownsPlus` is true and the sheet shows Psst+ for two.
    var offersOwnPurchase: Bool { Self.offersOwnPurchase(own: ownsPlus, share: share) }

    nonisolated static func offersOwnPurchase(own: Bool, share: PlusStatus?) -> Bool {
        !own && share?.isSharedWithMe == true
    }

    /// The price to show: the App Store's, or a sample in screenshot runs.
    var displayPrice: String? { product?.displayPrice ?? Self.sampleUITestPrice }

    #if DEBUG
    /// Screenshot runs have no App Store connection: -PsstUITestPlusPrice shows
    /// a sample price, and -PsstUITestPlusUnlocked shows the unlocked sheet.
    private static let sampleUITestPrice: String? =
        ProcessInfo.processInfo.arguments.contains("-PsstUITestPlusPrice") ? "$2.99" : nil
    private static let uiTestUnlocked = ProcessInfo.processInfo.arguments.contains("-PsstUITestPlusUnlocked")
    #else
    private static let sampleUITestPrice: String? = nil
    private static let uiTestUnlocked = false
    #endif
    private static let isUITest = ProcessInfo.processInfo.arguments.contains { $0.hasPrefix("-PsstUITest") }

    /// The server's answer (launch, foreground, after a change), kept for next time.
    /// nil forgets it (signed out, account deleted).
    func applyShare(_ status: PlusStatus?) {
        share = status
        if let status, let data = try? JSONEncoder().encode(status) {
            defaults.set(data, forKey: Self.shareKey)
        } else {
            defaults.removeObject(forKey: Self.shareKey)
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if Self.uiTestUnlocked {
            ownsPlus = true
            return
        }
        // Screenshot runs start from nothing: a share left from a real launch never shows.
        // Accepted risk (owner, 30 Dec 2026): this cached flag is editable only on a jailbroken phone and unlocks on-device extras only.
        if !Self.isUITest, let data = defaults.data(forKey: Self.shareKey) {
            share = try? JSONDecoder().decode(PlusStatus.self, from: data)
        }
        updates = Task { [weak self] in
            for await update in StoreKit.Transaction.updates {
                await self?.handle(update)
            }
        }
        Task { await load() }
    }

    func load() async {
        loadFailed = false
        do {
            product = try await Product.products(for: [Self.productID]).first
            if product == nil { loadFailed = true }
        } catch {
            loadFailed = true
        }
        await refreshEntitlement()
    }

    func buy(accountID: UUID? = nil) async {
        guard let product, state != .purchasing else { return }
        state = .purchasing
        do {
            switch try await product.purchase(options: accountID.map { [.appAccountToken($0)] } ?? []) {
            case .success(let result):
                await handle(result)
                state = .idle
            case .pending:
                state = .pending
            case .userCancelled:
                state = .idle
            @unknown default:
                state = .idle
            }
        } catch {
            state = .failed(String(localized: "The purchase didn't go through. You haven't been charged."))
        }
    }

    /// Restore purchase: asks the App Store to sync, then re-reads entitlements.
    /// Returns false when the App Store couldn't be reached (the reason is in `state`).
    @discardableResult
    func restore() async -> Bool {
        do {
            try await AppStore.sync()
        } catch StoreKitError.userCancelled {
            return false  // they closed the Apple Account sign-in: nothing went wrong
        } catch {
            state = .failed(String(localized: "Couldn't reach the App Store. Try again."))
            await refreshEntitlement()
            return false
        }
        await refreshEntitlement()
        return true
    }

    private func handle(_ result: VerificationResult<StoreKit.Transaction>) async {
        // Unverified transactions never unlock anything.
        if case .verified(let transaction) = result {
            await transaction.finish()
        }
        await refreshEntitlement()
    }

    private func refreshEntitlement() async {
        var unlocked = false
        var proof: String?
        for await result in StoreKit.Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               Self.grants(productID: transaction.productID, revocationDate: transaction.revocationDate) {
                unlocked = true
                proof = result.jwsRepresentation
            }
        }
        signedTransaction = proof
        ownsPlus = unlocked
        if unlocked, case .pending = state { state = .idle }
    }

    /// A refunded or revoked purchase stops unlocking.
    nonisolated static func grants(productID: String, revocationDate: Date?) -> Bool {
        productID == Self.productID && revocationDate == nil
    }
}

/// Personal Psst+ choices. They live on this phone only; nobody else sees them.
@MainActor
@Observable
final class Personalization {
    static let colorsKey = "psst.plus.bandColors"
    static let slotsKey = "psst.usualBandSlots"

    /// The band colours on offer (BC1), the default palette first. All keep
    /// white names readable (3:1 or better for band-size text).
    static let palette: [UInt32] = [0x5F61AE, 0xAC3E68, 0x2476AA, 0x187F69, 0xB34F2B, 0x8A6500, 0x2B2B38, 0xC2185B,
                                    0x1F4E8C, 0x2E6B3A, 0x0E6E78, 0xA22B3A]
    /// What VoiceOver calls each palette colour.
    static let colourNames: [UInt32: String] = [
        0x5F61AE: String(localized: "Indigo"), 0xAC3E68: String(localized: "Rose"),
        0x2476AA: String(localized: "Blue"), 0x187F69: String(localized: "Emerald"),
        0xB34F2B: String(localized: "Rust"), 0x8A6500: String(localized: "Ochre"),
        0x2B2B38: String(localized: "Charcoal"), 0xC2185B: String(localized: "Raspberry"),
        0x1F4E8C: String(localized: "Navy"), 0x2E6B3A: String(localized: "Forest"),
        0x0E6E78: String(localized: "Teal"), 0xA22B3A: String(localized: "Crimson"),
    ]

    /// Alternate app icons: display name and asset name (nil is the default).
    static let icons: [(title: String, name: String?, preview: UInt32)] = [
        (String(localized: "Purple"), nil, 0x713F93), (String(localized: "Night"), "AppIcon-Night", 0x1C1726),
        (String(localized: "Mischief"), "AppIcon-Cat", 0x713F93), (String(localized: "Gold"), "AppIcon-Gold", 0xB87500),
        (String(localized: "Pink"), "AppIcon-Pink", 0xAC3E68),
    ]

    private(set) var colors: [UUID: UInt32]
    /// Each person's usual colour, given in the order they joined so the first
    /// five people never share one (a name hash could match after two).
    private(set) var usualSlots: [UUID: Int]
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let slots = defaults.dictionary(forKey: Self.slotsKey) as? [String: Int] ?? [:]
        usualSlots = Dictionary(uniqueKeysWithValues: slots.compactMap { key, value in
            UUID(uuidString: key).map { ($0, value) }
        })
        let stored = defaults.dictionary(forKey: Self.colorsKey) as? [String: Int] ?? [:]
        colors = Dictionary(uniqueKeysWithValues: stored.compactMap { key, value in
            UUID(uuidString: key).map { ($0, UInt32(truncatingIfNeeded: value)) }
        })
    }

    /// Someone's band colour: your choice if you made one, else the usual one.
    func color(for id: UUID, name: String) -> Color {
        Color(hex: colorHex(for: id, name: name))
    }

    func colorHex(for id: UUID, name: String) -> UInt32 {
        if let chosen = colors[id] { return chosen }
        if let slot = usualSlots[id] { return Color.personBandPalette[slot % Color.personBandPalette.count] }
        return Color.personBandHex(name)
    }

    /// Gives anyone new a usual colour: the one their name always gave them if
    /// nobody else has it yet (so updating recolours no one needlessly), otherwise
    /// the least-used one among the people you have now.
    func assignUsualColors(to people: [(id: UUID, name: String)]) {
        let palette = Color.personBandPalette.count
        var counts = Array(repeating: 0, count: palette)
        for person in people { if let slot = usualSlots[person.id] { counts[slot % palette] += 1 } }
        var changed = false
        for person in people where usualSlots[person.id] == nil {
            let id = person.id
            let named = Color.personBandPalette.firstIndex(of: Color.personBandHex(person.name))
            let slot = named.flatMap { counts[$0] == 0 ? $0 : nil }
                ?? counts.indices.min { counts[$0] < counts[$1] } ?? 0
            usualSlots[id] = slot
            counts[slot] += 1
            changed = true
        }
        guard changed else { return }
        defaults.set(Dictionary(uniqueKeysWithValues: usualSlots.map { ($0.key.uuidString, $0.value) }),
                     forKey: Self.slotsKey)
    }

    /// Home's colours, top to bottom. A usual colour that would match the band above
    /// it moves to the next usual colour, so two neighbours never merge into one block.
    /// Colours you chose yourself are never changed.
    func bandColors(for people: [(id: UUID, name: String)]) -> [UUID: UInt32] {
        var result: [UUID: UInt32] = [:]
        var above: UInt32?
        for person in people {
            var hex = colorHex(for: person.id, name: person.name)
            if colors[person.id] == nil, hex == above {
                let palette = Color.personBandPalette
                let start = palette.firstIndex(of: hex) ?? 0
                hex = (1..<palette.count).map { palette[(start + $0) % palette.count] }.first { $0 != above } ?? hex
            }
            result[person.id] = hex
            above = hex
        }
        return result
    }

    /// The colour home shows this person in now, so the Super Psst card, activity,
    /// the recap and the widget never show them in another one (11A, 20 Oct 2026).
    func homeColorHex(for id: UUID, name: String, among people: [ConnectionSummary]) -> UInt32 {
        bandColors(for: people.map { ($0.id, $0.otherName) })[id] ?? colorHex(for: id, name: name)
    }

    func setColor(_ hex: UInt32?, for id: UUID) {
        colors[id] = hex
        defaults.set(Dictionary(uniqueKeysWithValues: colors.map { ($0.key.uuidString, Int($0.value)) }),
                     forKey: Self.colorsKey)
    }
}
