import AVFoundation
import SwiftUI

enum LumaToastKind {
    case success
    case error
    case info

    var symbol: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error: return "exclamationmark.triangle.fill"
        case .info: return "info.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .success: return .green
        case .error: return .red
        case .info: return EditorPalette.accent
        }
    }
}

struct LumaToast: Identifiable, Equatable {
    let id: UUID
    let message: String
    let kind: LumaToastKind

    static func == (lhs: LumaToast, rhs: LumaToast) -> Bool {
        lhs.id == rhs.id
    }
}

@MainActor
final class LumaToastCenter: ObservableObject {
    @Published private(set) var toast: LumaToast?
    private var dismissWorkItem: DispatchWorkItem?

    func show(_ message: String, kind: LumaToastKind = .info, duration: TimeInterval = 3.4) {
        dismissWorkItem?.cancel()
        let item = LumaToast(id: UUID(), message: message, kind: kind)
        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
            toast = item
        }
        LumaToastSound.play(kind: kind)

        let workItem = DispatchWorkItem { [weak self] in
            self?.dismiss(item.id)
        }
        dismissWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + max(0.5, duration), execute: workItem)
    }

    func dismiss(_ expectedID: UUID? = nil) {
        guard let current = toast else { return }
        guard expectedID == nil || expectedID == current.id else { return }
        dismissWorkItem?.cancel()
        dismissWorkItem = nil
        withAnimation(.easeOut(duration: 0.18)) {
            toast = nil
        }
    }
}

struct LumaToastView: View {
    let toast: LumaToast
    @EnvironmentObject private var center: LumaToastCenter

    var body: some View {
        HStack(spacing: 11) {
            Image(systemName: toast.kind.symbol)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(toast.kind.tint)
            Text(LocalizedStringKey(toast.message))
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(EditorPalette.foreground)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            Button {
                center.dismiss(toast.id)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(EditorPalette.muted)
                    .frame(width: 30, height: 30)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss notification")
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 12)
        .frame(maxWidth: 320, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(toast.kind.tint.opacity(0.34), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.22), radius: 18, y: 7)
        .padding(.leading, 14)
        .padding(.top, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .transition(.move(edge: .leading).combined(with: .opacity))
    }
}

@MainActor
private enum LumaToastSound {
    private static let engine = AVAudioEngine()
    private static let player = AVAudioPlayerNode()
    private static var connected = false

    static func play(kind: LumaToastKind) {
        let sampleRate = 44_100.0
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let frameCount = AVAudioFrameCount(sampleRate * 0.28)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let samples = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frameCount

        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let frequency: Double
            switch kind {
            case .success:
                frequency = time < 0.12 ? 880 : 1174
            case .error:
                frequency = time < 0.14 ? 440 : 330
            case .info:
                frequency = 740
            }
            let localTime = time < 0.12 ? time : time - 0.12
            let envelope = min(1, time / 0.012) * max(0, 1 - time / 0.28)
            samples[frame] = Float(sin(2 * Double.pi * frequency * localTime) * envelope * 0.13)
        }

        do {
            if !connected {
                engine.attach(player)
                engine.connect(player, to: engine.mainMixerNode, format: format)
                connected = true
            }
            try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            if !engine.isRunning { try engine.start() }
            player.stop()
            player.scheduleBuffer(buffer, at: nil, options: .interrupts)
            player.play()
        } catch {
            // Audio is best-effort; toast visibility must not depend on sound output.
        }
    }
}
