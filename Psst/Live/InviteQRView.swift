import CoreImage
import CoreImage.CIFilterBuiltins
import SwiftUI
import UIKit

/// The invite link as a QR code (owner pick 4A, 14 Dec 2026): black modules on
/// white, with a four-module quiet zone, one pixel per module so the view scales it
/// up with nearest-neighbour and it stays crisp.
enum InviteQR {
    /// The white margin round the code, in modules (the QR spec's quiet zone).
    static let quietZone: CGFloat = 4

    static func image(for link: URL) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(link.absoluteString.utf8)
        filter.correctionLevel = "M"
        guard let code = filter.outputImage else { return nil }
        let extent = code.extent.insetBy(dx: -quietZone, dy: -quietZone)
        let white = CIImage(color: CIColor.white).cropped(to: extent)
        let image = code.composited(over: white)
        guard let cgImage = CIContext().createCGImage(image, from: extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }

    /// "Point your camera here to psst with Kim"; without a name, no "with".
    static func scanLine(name: String?) -> String {
        let trimmed = name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? String(localized: "Point your camera here to psst")
            : String(localized: "Point your camera here to psst with \(trimmed)")
    }
}

/// Full screen on the invite gold: SCAN TO JOIN, the QR of the invite link, who
/// they'll psst with, and Done (4A). The screen goes to full brightness and stays
/// awake while it's open; both are put back on close.
struct InviteQRView: View {
    let link: URL
    let name: String?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    @State private var qrImage: UIImage?
    @State private var availableWidth: CGFloat = 320
    @State private var savedBrightness: CGFloat?
    @State private var savedIdleTimerDisabled = false

    /// Large, but always inside the screen's side margins.
    private var qrSide: CGFloat {
        max(120, min(availableWidth - 2 * Tokens.Space.xl - 2 * Tokens.Space.s, 320))
    }

    var body: some View {
        VStack(spacing: 0) {
            content
                .padding(Tokens.Space.xl)
                .scrollsWhenTall()
            doneStrip
        }
        .foregroundStyle(Color.onCanvas)
        .background(Color.inviteGold.ignoresSafeArea())
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { availableWidth = $0 }
        .onAppear {
            if qrImage == nil { qrImage = InviteQR.image(for: link) }
            brighten()
        }
        .onDisappear(perform: restore)
        .onChange(of: scenePhase) { _, phase in
            // iOS puts brightness back when Psst leaves the screen; raise it again on return.
            if phase == .active { brighten() }
        }
    }

    private var content: some View {
        VStack(spacing: Tokens.Space.l) {
            Text("SCAN TO JOIN")
                .font(.psst(.subheadline, weight: .bold))
                .tracking(Tokens.Band.labelTracking * 2)
                .accessibilityAddTraits(.isHeader)
            qrCard
            Text(InviteQR.scanLine(name: name))
                .font(.psst(.body, weight: .bold))
                .fixedSize(horizontal: false, vertical: true)
        }
        .multilineTextAlignment(.center)
    }

    private var qrCard: some View {
        Group {
            if let qrImage {
                Image(uiImage: qrImage)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
            } else {
                Color.white
            }
        }
        .frame(width: qrSide, height: qrSide)
        .padding(Tokens.Space.s)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("QR code for your invite link")
        .accessibilityAddTraits(.isImage)
    }

    private var doneStrip: some View {
        Button { dismiss() } label: {
            Text("Done")
                .font(.psst(.body, weight: .bold))
                .frame(maxWidth: .infinity, minHeight: InviteQRButton.minHeight)
                .background(Color.black.opacity(0.2).ignoresSafeArea(edges: .bottom))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var screen: UIScreen? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }?.screen
            ?? UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first?.screen
    }

    private func brighten() {
        guard let screen else { return }
        if savedBrightness == nil {
            savedBrightness = screen.brightness
            savedIdleTimerDisabled = UIApplication.shared.isIdleTimerDisabled
        }
        screen.brightness = 1
        UIApplication.shared.isIdleTimerDisabled = true
    }

    private func restore() {
        guard let savedBrightness else { return }
        screen?.brightness = savedBrightness
        UIApplication.shared.isIdleTimerDisabled = savedIdleTimerDisabled
        self.savedBrightness = nil
    }
}

/// "Show QR code" (4A): a secondary strip, white on a dark translucent band, between
/// the gold code area and SHARE INVITE.
struct InviteQRButton: View {
    static let minHeight: CGFloat = Tokens.minTouch + Tokens.Space.xs

    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Show QR code")
                .font(.psst(.body, weight: .bold))
                .foregroundStyle(Color.onCanvas)
                .frame(maxWidth: .infinity, minHeight: Self.minHeight)
                .background(Color.black.opacity(0.2))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Shows a code they can scan with their camera")
    }
}
