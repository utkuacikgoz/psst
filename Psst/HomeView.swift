import SwiftUI

struct HomeView: View {
    @Environment(LocalExchange.self) private var exchange
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var effect: EffectTrigger?
    @State private var showingInvite = false
    @State private var showingAlexPhone = false
    @State private var arrival: Arrival?

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                HStack {
                    Text("psst").font(.psst(size: Tokens.Band.wordmarkSize, weight: .heavy)).tracking(Tokens.Band.wordmarkTracking)
                    Spacer()
                    Text("LOCAL DEMO").font(.psst(.footnote, weight: .semibold)).tracking(Tokens.Band.labelTracking)
                }.foregroundStyle(.white).padding(.horizontal, Tokens.Space.xl).padding(.vertical, Tokens.Space.xl)
                ScrollView {
                    VStack(spacing: 0) {
                        PersonRow(name: exchange.partnerName, status: statusText,
                                  signal: .psst, effect: effect,
                                  accessibilityHint: String(localized: "Plays a Psst locally. Nothing is sent."),
                                  action: tapAlex, minHeight: max(160, proxy.size.height * 0.38))
                        Button { showingInvite = true } label: {
                            Image(systemName: "plus").font(.system(size: Tokens.Band.wordmarkSize, weight: .light))
                                .foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: Tokens.Band.addBandMinHeight)
                                .background(Color.addBand).contentShape(Rectangle())
                        }.accessibilityLabel("Invite someone")
                        if dynamicTypeSize.isAccessibilitySize { demoFooter }
                    }
                }
                if !dynamicTypeSize.isAccessibilitySize { demoFooter }
            }
        }
        .background(Color.psstCanvas.ignoresSafeArea())
        .overlay {
            if let arrival {
                ArrivalView(arrival: arrival,
                            onTap: { withAnimation { self.arrival = nil }; tapAlex() },
                            onDone: { withAnimation { self.arrival = nil } })
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: arrival)
        .preferredColorScheme(.dark)
        .sensoryFeedback(trigger: effect) { _, new in arrival == nil ? new?.signal.haptic : nil }
        .task(id: exchange.activePause(for: .me)) {
            guard let until = exchange.activePause(for: .me) else { return }
            try? await Task.sleep(for: .seconds(max(0, until.timeIntervalSinceNow)))
            exchange.clearExpiredPauses()
        }
        .sheet(isPresented: $showingInvite) { InviteUnavailableSheet() }
        .fullScreenCover(isPresented: $showingAlexPhone, onDismiss: showReplyIfAny) { AlexPhoneView() }
    }
    private var demoFooter: some View {
        VStack(spacing: Tokens.Space.xs) {
            Button { showingAlexPhone = true } label: {
                HStack { Text("Alex’s side"); Spacer(); Image(systemName: "arrow.right") }
                    .font(.body.weight(.semibold)).frame(minHeight: Tokens.Band.headerControlHeight)
            }.accessibilityLabel("View Alex's phone (simulated)")
            Text("Fictional Alex. Nothing leaves this phone.")
                .font(.psst(.footnote)).foregroundStyle(Color.onCanvasSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }.foregroundStyle(.white).padding(.horizontal, Tokens.Space.xl).padding(.bottom, Tokens.Space.xl).padding(.top, Tokens.Space.m)
    }
    private var statusText: String {
        switch exchange.status(for: .me) {
        case .ready: ""
        case .playedLocally(let signal): String(localized: "\(signal.title) · demo only")
        case .shownToOther(let signal): String(localized: "\(signal.title) · seen in demo")
        case .received(let signal): String(localized: "\(signal.title) back from Alex")
        case .paused: String(localized: "A little breather. Try again shortly.")
        }
    }
    private func tapAlex() {
        switch exchange.send(.psst, from: .me) {
        case .played(let event): effect = EffectTrigger(id: event.id, signal: event.signal)
        case .paused: AccessibilityNotification.Announcement(String(localized: "Paused for a moment after several taps")).post()
        case .tooSoon, .alreadyRecorded: break
        }
    }
    private func showReplyIfAny() {
        guard let reply = exchange.unseenEvents(to: .me).last else { return }
        exchange.markSeen(by: .me)
        AccessibilityNotification.Announcement(String(localized: "Alex sent \(reply.signal.title) back")).post()
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 0 : 300))
            effect = EffectTrigger(id: reply.id, signal: reply.signal)
            arrival = Arrival(id: reply.id, connectionID: nil, senderName: exchange.partnerName)
        }
    }
}

struct LocalPreviewNotice: View {
    let text: String
    var color: Color = .onCanvasSecondary
    var body: some View {
        Text(text).font(.psst(.footnote)).foregroundStyle(color).fixedSize(horizontal: false, vertical: true)
    }
}
