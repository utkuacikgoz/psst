import SwiftUI

/// 1A (1.0.13, owner pick 22 Dec 2026): today's doodle prompt as a slim dark strip
/// under the wordmark, above the first band: a small gold TODAY, the prompt, and ✎.
/// Tapping it opens the doodle pad (with a "Who's it for?" choice first when you
/// have more than one person).
struct DailyPromptStrip: View {
    let prompt: DailyPrompt
    let action: () -> Void

    /// The strip's dark plum and its gold label (about 12:1 against it).
    static let background = Color(hex: 0x2A1838)
    static let gold = Color(hex: 0xFFD27A)

    var body: some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: Tokens.Space.m) {
                Text("TODAY")
                    .font(.psst(.caption, weight: .black))
                    .tracking(Tokens.Band.labelTracking * 2)
                    .foregroundStyle(Self.gold)
                Text(prompt.text)
                    .font(.psst(.subheadline, weight: .semibold))
                    .foregroundStyle(Color.onCanvas)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text(verbatim: "✎")
                    .font(.psst(.headline, weight: .bold))
                    .foregroundStyle(Color.onCanvas)
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, Tokens.Space.xl)
            .padding(.vertical, Tokens.Space.m)
            .frame(maxWidth: .infinity, minHeight: Tokens.minTouch, alignment: .leading)
            .background(Self.background)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(localized: "Today's doodle: \(prompt.text)"))
        .accessibilityHint(String(localized: "Opens the doodle pad."))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("home.prompt")
    }
}

/// 6A (1.0.13, owner pick 22 Dec 2026): once ever, after a happy moment, a white card
/// near the bottom of home: Psst+ for two, with the person of that moment.
struct PlusPromoCard: View {
    let name: String
    /// The App Store's local price; nil until StoreKit has it.
    let price: String?
    let onSee: () -> Void
    let onNotNow: () -> Void

    private var message: String {
        guard let price else {
            return String(localized: "Your word, sounds, widgets and stamps, for you and \(name). Pay once. No subscription.")
        }
        return String(localized: "Your word, sounds, widgets and stamps, for you and \(name). \(price) once. No subscription.")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Space.s) {
            Text("Psst+ for two")
                .font(.psst(.title3, weight: .black))
                .foregroundStyle(Color.psstCanvas)
                .accessibilityAddTraits(.isHeader)
            Text(message)
                .font(.psst(.subheadline, weight: .medium))
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Tokens.Space.l) { buttons }
                VStack(alignment: .leading, spacing: Tokens.Space.xs) { buttons }
            }
            .padding(.top, Tokens.Space.xs)
        }
        .padding(Tokens.Space.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surface, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.25), radius: 12, y: 4)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.plusPromo")
    }

    @ViewBuilder private var buttons: some View {
        Button(action: onSee) {
            Text("See Psst+")
                .font(.psst(.subheadline, weight: .bold))
                .foregroundStyle(Color.onCanvas)
                .padding(.horizontal, Tokens.Space.l)
                .frame(minHeight: Tokens.minTouch)
                .background(Color.psstCanvas, in: Capsule())
        }
        .buttonStyle(.plain)
        Button(action: onNotNow) {
            Text("Not now")
                .font(.psst(.subheadline, weight: .semibold))
                .foregroundStyle(Color.inkSecondary)
                .frame(minHeight: Tokens.minTouch)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
