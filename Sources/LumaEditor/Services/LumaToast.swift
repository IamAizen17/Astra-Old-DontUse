import SwiftUI

enum LumaToastKind: Equatable {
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
}

@MainActor
final class LumaToastCenter: ObservableObject {
    @Published private(set) var toast: LumaToast?
    private var dismissalTask: Task<Void, Never>?

    func show(_ message: String, kind: LumaToastKind = .info, duration: TimeInterval = 3.4) {
        cancelDismissal()

        let item = LumaToast(id: UUID(), message: message, kind: kind)
        withAnimation(.spring(response: 0.28, dampingFraction: 0.88)) {
            toast = item
        }

        let safeDuration = duration.isFinite ? min(max(duration, 0.5), 30) : 3.4
        let nanoseconds = UInt64(safeDuration * 1_000_000_000)
        dismissalTask = Task { [weak self] in
            do {
                try await Task.sleep(nanoseconds: nanoseconds)
            } catch {
                return
            }
            guard let self, self.toast?.id == item.id else { return }
            self.dismiss(item.id)
        }
    }

    func dismiss(_ expectedID: UUID? = nil) {
        guard let current = toast else {
            cancelDismissal()
            return
        }
        guard expectedID == nil || expectedID == current.id else { return }

        cancelDismissal()
        withAnimation(.easeOut(duration: 0.16)) {
            toast = nil
        }
    }

    private func cancelDismissal() {
        dismissalTask?.cancel()
        dismissalTask = nil
    }
}

struct LumaToastView: View {
    let toast: LumaToast
    @EnvironmentObject private var center: LumaToastCenter
    @State private var dragOffset: CGSize = .zero

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: toast.kind.symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(toast.kind.tint)

            Text(LocalizedStringKey(toast.message))
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(EditorPalette.foreground)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

        }
        .padding(.horizontal, 13)
        .padding(.vertical, 9)
        .frame(maxWidth: 340, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(toast.kind.tint.opacity(0.3), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.2), radius: 14, y: 5)
        .offset(x: dragOffset.width, y: dragOffset.height)
        .gesture(
            DragGesture(minimumDistance: 12)
                .onChanged { value in
                    dragOffset = CGSize(width: value.translation.width, height: min(0, value.translation.height))
                }
                .onEnded { value in
                    if abs(value.translation.width) > 56 || value.translation.height < -42 {
                        center.dismiss(toast.id)
                    } else {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            dragOffset = .zero
                        }
                    }
                }
        )
        .accessibilityHint("Swipe left, right, or up to dismiss")
        .accessibilityAction(named: Text("Dismiss notification")) {
            center.dismiss(toast.id)
        }
        .onChange(of: toast.id) { _ in
            dragOffset = .zero
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}
