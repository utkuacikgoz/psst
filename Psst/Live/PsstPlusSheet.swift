import AVFoundation
import StoreKit
import SwiftUI

/// Option PS1: the standard sheet. What Psst+ includes, one App Store price,
/// Unlock and Restore. Once unlocked, the same sheet holds the choices.
struct PsstPlusSheet: View {
    /// 12A (owner pick, 10 Nov 2026): opened from an arrival's "Pick yours" chip,
    /// the sheet starts scrolled to the word card.
    var scrollToWord = false

    @Environment(Purchases.self) private var purchases
    @Environment(LiveStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var restoreMessage: String?
    @State private var restoring = false
    @State private var redeeming = false

    private static let wordCardID = "wordCard"

    var body: some View {
        NavigationStack {
            ScrollViewReader { reader in
                Form {
                    Section {
                        VStack(spacing: Tokens.Space.xs) {
                            Text("Psst+")
                                .font(.psst(.largeTitle, weight: .black))
                                .tracking(Tokens.Band.titleTracking)
                                .foregroundStyle(Color.psstCanvas)
                            Group {
                                // 4A (1.0.13): someone's Psst+ shared with you says whose.
                                if let sharer = purchases.sharedBy, purchases.isUnlocked {
                                    Text("Psst+ from \(sharer)")
                                } else {
                                    Text(purchases.isUnlocked ? "Unlocked. Thank you!" : "One purchase. Yours for good.")
                                }
                            }
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                        .accessibilityElement(children: .combine)
                    }
                    .listRowInsets(EdgeInsets(top: 0, leading: Tokens.Space.l, bottom: Tokens.Space.s, trailing: Tokens.Space.l))

                    // 1A / 2A (owner picks, 18 Oct 2026): your word is the hero, before and
                    // after buying. Colours and app icons are a quiet extra.
                    Section {
                        WordHero(unlocked: purchases.isUnlocked)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.psstCanvas)
                            .id(Self.wordCardID)
                    }

                    // 4A / 5A (1.0.13): your own Psst+ also covers one person you choose.
                    if purchases.ownsPlus {
                        PlusShareSection()
                    } else if purchases.offersOwnPurchase, let sharer = purchases.sharedBy {
                        // 2A (1.0.14): Psst+ shared with you can become your own.
                        ownPlusSection(sharer: sharer)
                    }

                    if purchases.isUnlocked {
                        SoundSection()
                        Section {
                            NavigationLink {
                                Form { IconSection() }.navigationTitle("App icon")
                            } label: {
                                LabeledContent("App icon", value: Personalization.icons.first {
                                    $0.name == UIApplication.shared.alternateIconName
                                }?.title ?? String(localized: "Purple"))
                            }
                            Text("Band colours: hold someone's band → Colour…")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } header: {
                            Text("Looks")
                        }
                    } else {
                        Section {
                            perk("Unlimited Super Pssts", symbol: "sparkles", tint: Color.inviteGold)
                            perk("Your whisper sound", symbol: "speaker.wave.2.fill", tint: Color(hex: 0x187F69))
                            perk("Three-person and Lock Screen widgets", symbol: "rectangle.grid.1x2.fill", tint: Color(hex: 0x5F61AE))
                            // 3B (owner pick, 14 Dec 2026): heart and star are free, four more with Psst+.
                            perk("Four more doodle stamps", symbol: "scribble.variable", tint: Color(hex: 0xAC3E68))
                            // 4A (1.0.13): Psst+ for two.
                            perk("Also for one person you choose", symbol: "person.2.fill", tint: Color.psstCanvas)
                        }
                        Section {
                            Text("Also: band colours and app icons")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        buySection
                    }
                }
                .onAppear {
                    guard scrollToWord else { return }
                    // After the sheet has laid out, so the Form has rows to scroll to.
                    DispatchQueue.main.async { reader.scrollTo(Self.wordCardID, anchor: .top) }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("plus.done")
                }
            }
        }
        .tint(Color.psstCanvas)
        .preferredColorScheme(.light)
        .offerCodeRedemption(isPresented: $redeeming) { _ in }
    }

    private func perk(_ title: LocalizedStringKey, symbol: String, tint: Color) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: symbol)
                .font(.footnote)
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(tint, in: RoundedRectangle(cornerRadius: 7))
        }
    }

    /// The App Store purchase: Unlock, or Get your own Psst+ (2A, 1.0.14). The same buy either way.
    @ViewBuilder private func purchaseButton(identifier: String, title: (String) -> Text) -> some View {
        if let price = purchases.displayPrice {
            let label = title(price)
            Button {
                Task { await purchases.buy(accountID: store.api.accountID) }
            } label: {
                ZStack {
                    label
                        .opacity(purchases.state == .purchasing ? 0 : 1)
                    if purchases.state == .purchasing { ProgressView().tint(.white) }
                }
                .font(.body.weight(.bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: Tokens.minTouch)
            }
            .listRowBackground(Color.psstCanvas)
            .disabled(purchases.state == .purchasing)
            .accessibilityIdentifier(identifier)
        } else if purchases.loadFailed {
            Button("Couldn't reach the App Store. Try again.") { Task { await purchases.load() } }
        } else {
            HStack { Spacer(); ProgressView(); Spacer() }
        }
    }

    /// 2A (1.0.14, owner pick 29 Dec 2026): someone shares their Psst+ with you and you
    /// have none of your own. Buying keeps it whatever they do, and lets you share yours.
    private func ownPlusSection(sharer: String) -> some View {
        Section {
            purchaseButton(identifier: "plus.getOwn") { price in Text("Get your own Psst+ · \(price)") }
        } footer: {
            VStack(alignment: .leading, spacing: Tokens.Space.s) {
                switch purchases.state {
                case .pending:
                    Text("Waiting for approval. Psst+ unlocks by itself once it's approved.")
                case .failed(let message):
                    Text(message)
                default:
                    EmptyView()
                }
                Text("Keeps Psst+ for good, even if \(sharer) shares theirs with someone else. Then you can share yours too.")
            }
        }
    }

    @ViewBuilder private var buySection: some View {
        Section {
            purchaseButton(identifier: "plus.unlock") { price in Text("Unlock for \(price)") }
        } footer: {
            // 7A (1.0.13): right under Unlock.
            Text("Pay once. No subscription. No ads.")
        }
        // Unlock stands alone, so it reads as one whole button.
        Section {
            Button(restoring ? "Restoring…" : "Restore purchase") {
                restoring = true
                restoreMessage = nil
                Task {
                    // A failure already shows the App Store's reason below.
                    if await purchases.restore() {
                        restoreMessage = purchases.ownsPlus ? String(localized: "Psst+ restored.")
                            : String(localized: "No Psst+ purchase found for this Apple Account.")
                    }
                    restoring = false
                }
            }
            .frame(maxWidth: .infinity)
            .disabled(restoring)
            // 8A (owner pick, 20 Oct 2026): Apple's own code sheet (BUILDHOP50 and friends).
            // A redeemed Psst+ arrives through the purchase updates like any other.
            if !purchases.isUnlocked {
                Button("Redeem a code") { redeeming = true }
                    .frame(maxWidth: .infinity)
            }
        } footer: {
            VStack(alignment: .leading, spacing: Tokens.Space.s) {
                switch purchases.state {
                case .pending:
                    Text("Waiting for approval. Psst+ unlocks by itself once it's approved.")
                case .failed(let message):
                    Text(message)
                default:
                    EmptyView()
                }
                if let restoreMessage { Text(restoreMessage) }
                Text("Pssting, replies and invites are always free. Super Pssts keep pacing limits, and recipients control their sounds and effects.")
                // Side by side when they fit; stacked at very large text sizes.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Tokens.Space.m) { legalLinks }
                    VStack(alignment: .leading, spacing: Tokens.Space.s) { legalLinks }
                }
            }
        }
    }

    @ViewBuilder private var legalLinks: some View {
        Link("Terms of use", destination: AppConfig.termsURL).font(.footnote)
        Link("Privacy policy", destination: AppConfig.privacyURL).font(.footnote)
    }
}

/// Psst+ for two (1.0.13, owner picks 4A 5A, 22 Dec 2026): with your own Psst+ you
/// choose one of your people who gets it too, free, while you have it. Who can
/// change once every 30 days (the server keeps the rule; this only explains it).
private struct PlusShareSection: View {
    @Environment(Purchases.self) private var purchases
    @Environment(LiveStore.self) private var store
    @State private var confirming: ConnectionSummary?
    /// 1A (1.0.14): asking before stopping the share with them.
    @State private var stopping: PlusStatus.Partner?
    @State private var saving = false
    @State private var failed = false
    @State private var stopFailed = false

    private var status: PlusStatus? { purchases.share }

    /// Who has it now, if they're still one of your people.
    private var partnerID: UUID? {
        guard let id = status?.sharedWith?.connectionId, store.connections.contains(where: { $0.id == id }) else { return nil }
        return id
    }

    /// While the 30 days run, who stays as it is.
    private var lockedUntil: Date? {
        guard let date = status?.canChangeAt, date > Date() else { return nil }
        return date
    }

    var body: some View {
        Section {
            if let partner = status?.sharedWith, lockedUntil != nil {
                LabeledContent("Also for", value: partner.name)
            } else if lockedUntil != nil {
                LabeledContent("Also for", value: String(localized: "No one"))
            } else if store.connections.isEmpty {
                Text("Invite someone to share Psst+ with them.")
                    .foregroundStyle(.secondary)
            } else {
                Picker("Also for", selection: Binding(get: { partnerID }, set: { chosen in
                    guard let chosen, chosen != partnerID,
                          let person = store.connections.first(where: { $0.id == chosen }) else { return }
                    confirming = person
                })) {
                    if partnerID == nil { Text("No one").tag(UUID?.none) }
                    ForEach(store.orderedConnections) { person in
                        Text(verbatim: person.otherName).tag(UUID?.some(person.id))
                    }
                }
                .disabled(saving)
                .accessibilityIdentifier("plus.share")
            }
            // 1A (1.0.14, owner pick 29 Dec 2026): also while the 30 days run.
            if let partner = status?.sharedWith {
                Button("Stop sharing", role: .destructive) { stopping = partner }
                    .disabled(saving)
                    .accessibilityIdentifier("plus.stopSharing")
                    .alert(Text("Stop sharing Psst+ with \(stopping?.name ?? partner.name)?"),
                           isPresented: Binding(get: { stopping != nil }, set: { if !$0 { stopping = nil } }),
                           presenting: stopping) { _ in
                        Button("Stop sharing", role: .destructive) { Task { await stopSharing() } }
                        Button("Cancel", role: .cancel) {}
                    } message: { person in
                        // The server keeps the 30-day clock, so the wait is the one running now.
                        if let date = lockedUntil {
                            Text("\(person.name) loses Psst+. You can choose someone again from \(date.formatted(date: .abbreviated, time: .omitted)).")
                        } else {
                            Text("\(person.name) loses Psst+.")
                        }
                    }
            }
        } header: {
            Text("Psst+ for two")
        } footer: {
            VStack(alignment: .leading, spacing: Tokens.Space.xs) {
                if let date = lockedUntil {
                    Text("You can change who once every 30 days. Next change: \(date.formatted(date: .abbreviated, time: .omitted)).")
                } else {
                    Text("They get Psst+ too, free, while you have it. You can change who once every 30 days.")
                }
                if failed { Text("Couldn't share Psst+. Try again.") }
                if stopFailed { Text("Couldn't stop sharing. Try again.") }
            }
        }
        .alert(Text("Share Psst+ with \(confirming?.otherName ?? "")?"),
               isPresented: Binding(get: { confirming != nil }, set: { if !$0 { confirming = nil } }),
               presenting: confirming) { person in
            Button("Share") { Task { await share(with: person) } }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("You can change who once every 30 days.")
        }
        .task {
            if let latest = try? await store.api.plusStatus() { purchases.applyShare(latest) }
        }
    }

    private func share(with person: ConnectionSummary) async {
        saving = true
        failed = false
        do {
            let latest = try await store.api.setPlusShare(connectionID: person.id)
            purchases.applyShare(latest)
        } catch APIError.server(_, "too_soon") {
            // Changed on another phone in the meantime: show when it can change.
            if let latest = try? await store.api.plusStatus() { purchases.applyShare(latest) }
        } catch {
            failed = true
        }
        saving = false
    }

    /// 1A (1.0.14): nobody gets your Psst+ any more. The 30 days keep running.
    private func stopSharing() async {
        saving = true
        failed = false
        stopFailed = false
        do {
            let latest = try await store.api.setPlusShare(connectionID: nil)
            purchases.applyShare(latest)
        } catch {
            stopFailed = true
        }
        saving = false
    }
}

/// Alternate app icons (Psst+).
private struct IconSection: View {
    @State private var current = UIApplication.shared.alternateIconName
    @State private var isChanging = false
    @State private var changeError: String?

    var body: some View {
        Section {
            ForEach(Personalization.icons.indices, id: \.self) { index in
                let icon = Personalization.icons[index]
                Button {
                    guard !isChanging else { return }
                    isChanging = true
                    changeError = nil
                    UIApplication.shared.setAlternateIconName(icon.name) { error in
                        Task { @MainActor in
                            if error == nil { current = UIApplication.shared.alternateIconName }
                            else { changeError = String(localized: "Couldn't change the icon. Try again.") }
                            isChanging = false
                        }
                    }
                } label: {
                    HStack {
                        Group {
                            if icon.name == "AppIcon-Cat" { MischiefCat().padding(7) }
                            else { Text("psst").font(.psst(size: 13, weight: .heavy)) }
                        }
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(Color(hex: icon.preview), in: RoundedRectangle(cornerRadius: 9))
                            .accessibilityHidden(true)
                        Text(icon.title).foregroundStyle(.primary)
                        Spacer()
                        if current == icon.name { Image(systemName: "checkmark").foregroundStyle(Color.psstCanvas) }
                    }
                }
                .disabled(isChanging)
                .accessibilityAddTraits(current == icon.name ? .isSelected : [])
            }
        } header: {
            Text("App icon")
        } footer: {
            if let changeError { Text(changeError) }
        }
    }
}

/// Whisper sounds (Psst+): how Pssts sound on this phone. The server names the
/// file in each push; iPhone's silent switch and Focus still decide.
private struct SoundSection: View {
    static let choiceKey = "psst.plus.sound"
    static let sounds: [(title: String, file: String)] = [
        (String(localized: "Whisper"), "psst.wav"), (String(localized: "Soft"), "psst-soft.wav"),
        (String(localized: "Quick"), "psst-quick.wav"), (String(localized: "Double"), "psst-double.wav"),
        (String(localized: "Low"), "psst-low.wav"), (String(localized: "Long"), "psst-long.wav"),
    ]

    @Environment(LiveStore.self) private var store
    @AppStorage(Self.choiceKey) private var chosen = "psst.wav"
    @State private var player: AVAudioPlayer?
    @State private var failed = false

    var body: some View {
        Section {
            ForEach(Self.sounds.indices, id: \.self) { index in
                let sound = Self.sounds[index]
                HStack {
                    Button {
                        play(sound.file)
                    } label: {
                        Image(systemName: "play.circle.fill").font(.title2)
                            .frame(minWidth: Tokens.minTouch, minHeight: Tokens.minTouch)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel("Play \(sound.title)")
                    .accessibilityIdentifier("sound.play.\(sound.file)")
                    Button {
                        choose(sound.file)
                    } label: {
                        HStack {
                            Text(sound.title).foregroundStyle(.primary)
                            Spacer()
                            if chosen == sound.file { Image(systemName: "checkmark").foregroundStyle(Color.psstCanvas) }
                        }
                    }
                    .accessibilityAddTraits(chosen == sound.file ? .isSelected : [])
                }
            }
        } header: {
            Text("Whisper sound")
        } footer: {
            Text(failed ? "Couldn't save your sound. Try again."
                        : "How Pssts sound on this iPhone. Silent mode and Focus still apply.")
        }
        // Back to the usual session, which follows the ringer switch.
        .onDisappear { try? AVAudioSession.sharedInstance().setCategory(.soloAmbient) }
    }

    private func play(_ file: String) {
        guard let url = Bundle.main.url(forResource: file, withExtension: nil) else { return }
        // You asked to hear it: play with the ringer switch off too (11A).
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
        player = try? AVAudioPlayer(contentsOf: url)
        player?.play()
    }

    private func choose(_ file: String) {
        let previous = chosen
        chosen = file
        failed = false
        Task {
            do {
                try await store.api.setNotificationSound(file)
            } catch {
                chosen = previous
                failed = true
            }
        }
    }
}

/// Your word (owner picks 1A 2A 3A, 16 Oct 2026; English only since 17 Oct) as the
/// Psst+ hero (1A / 2A, 18 Oct): the word huge, a notification showing what your
/// people see, and the chips. Before buying the chips only preview; after, they save.
private struct WordHero: View {
    let unlocked: Bool

    @Environment(LiveStore.self) private var store
    @State private var chosen: String
    @State private var failed = false
    @ScaledMetric(relativeTo: .largeTitle) private var wordSize: CGFloat = 56

    /// Your word as last seen on this phone, shown straight away instead of the "boop" sample (11A).
    static let savedKey = "psst.plus.word"

    init(unlocked: Bool) {
        self.unlocked = unlocked
        _chosen = State(initialValue: unlocked ? (UserDefaults.standard.string(forKey: Self.savedKey) ?? "psst") : "boop")
    }

    private let columns = [GridItem(.adaptive(minimum: 92), spacing: Tokens.Space.s)]

    var body: some View {
        VStack(spacing: Tokens.Space.m) {
            Text(unlocked ? "YOUR WORD" : "SAY IT YOUR WAY")
                .font(.psst(.caption, weight: .bold))
                .tracking(Tokens.Band.labelTracking)
                .opacity(0.85)
            Text(verbatim: chosen)
                .font(.psst(size: wordSize, weight: .black))
                .tracking(Tokens.Band.titleTracking)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .accessibilityHidden(true)
            Text(unlocked ? "Your people see this when you psst them." : "Pick the word your people see when you psst them.")
                .font(.psst(.subheadline, weight: .semibold))
                .multilineTextAlignment(.center)
            notification
            LazyVGrid(columns: columns, spacing: Tokens.Space.s) {
                ForEach(PsstWord.all, id: \.self) { word in
                    Button {
                        choose(word)
                    } label: {
                        Text(verbatim: word)
                            .font(.psst(.body, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .foregroundStyle(chosen == word ? Color.psstCanvas : Color.white)
                            .padding(.horizontal, Tokens.Space.s)
                            .frame(maxWidth: .infinity, minHeight: Tokens.minTouch)
                            .background(chosen == word ? Color.white : Color.white.opacity(0.18), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(word)
                    .accessibilityAddTraits(chosen == word ? .isSelected : [])
                }
            }
            if failed {
                Text("Couldn't save your word. Try again.")
                    .font(.psst(.footnote, weight: .semibold))
            }
        }
        .foregroundStyle(Color.white)
        .padding(Tokens.Space.l)
        .frame(maxWidth: .infinity)
        .task {
            guard unlocked else { return }
            // Offline keeps the saved word rather than falling back to "psst".
            do {
                chosen = PsstWord.shown(try await store.api.myPsstWord()) ?? "psst"
                UserDefaults.standard.set(chosen, forKey: Self.savedKey)
            } catch {}
        }
    }

    /// What lands on their phone, with your name and the word.
    private var notification: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text("PSST")
                Spacer()
                Text("now")
            }
            .font(.caption2.weight(.semibold))
            .foregroundStyle(Color.black.opacity(0.5))
            Text(store.myName ?? String(localized: "You")).font(.subheadline.weight(.bold))
            Text(verbatim: chosen).font(.subheadline)
        }
        .foregroundStyle(Color.black)
        .padding(.horizontal, Tokens.Space.m)
        .padding(.vertical, Tokens.Space.s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.95), in: RoundedRectangle(cornerRadius: 13))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("What your people see: \(store.myName ?? String(localized: "You")), \(chosen)")
    }

    private func choose(_ word: String) {
        guard unlocked else { chosen = word; return }
        let previous = chosen
        chosen = word
        failed = false
        Task {
            do {
                try await store.api.setPsstWord(word == "psst" ? nil : word)
                UserDefaults.standard.set(word, forKey: Self.savedKey)
            } catch {
                chosen = previous
                failed = true
            }
        }
    }
}

/// Option BC1: one person's colour, from eight. Only this phone changes.
struct ColourSheet: View {
    let connection: ConnectionSummary

    @Environment(Personalization.self) private var personalization
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Tokens.Space.l), count: 4)

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Tokens.Space.l) {
                LazyVGrid(columns: columns, spacing: Tokens.Space.l) {
                    ForEach(Personalization.palette, id: \.self) { hex in
                        let selected = personalization.colors[connection.id] == hex
                        Button {
                            personalization.setColor(hex, for: connection.id)
                            dismiss()
                        } label: {
                            Circle()
                                .fill(Color(hex: hex))
                                .aspectRatio(1, contentMode: .fit)
                                .overlay(Circle().stroke(Color.ink, lineWidth: selected ? 3 : 0).padding(-5))
                        }
                        .accessibilityLabel(Personalization.colourNames[hex] ?? String(localized: "Colour"))
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
                Button("Use the usual colour") {
                    personalization.setColor(nil, for: connection.id)
                    dismiss()
                }
                .disabled(personalization.colors[connection.id] == nil)
                Text("Only your phone shows this.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("colour.note")
            }
            .padding(Tokens.sheetInset)
            .navigationTitle("\(connection.otherName)'s colour")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .tint(Color.psstCanvas)
        .preferredColorScheme(.light)
        .presentationDetents([.medium, .large])
    }
}
