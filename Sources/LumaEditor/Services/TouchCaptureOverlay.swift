import SwiftUI
import UIKit

struct TouchCaptureOverlay: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> TouchCaptureHostView {
        let view = TouchCaptureHostView()
        view.backgroundColor = .clear
        view.isOpaque = false
        view.isUserInteractionEnabled = false
        view.coordinator = context.coordinator
        return view
    }

    func updateUIView(_ uiView: TouchCaptureHostView, context: Context) {
        uiView.coordinator = context.coordinator
        uiView.attachIfPossible()
    }

    static func dismantleUIView(_ uiView: TouchCaptureHostView, coordinator: Coordinator) {
        coordinator.detach()
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        weak var window: UIWindow?
        private weak var indicator: TouchIndicatorView?
        private var recognizer: UITapGestureRecognizer?

        func attach(to newWindow: UIWindow) {
            guard window !== newWindow else { return }
            detach()
            window = newWindow

            let overlay = TouchIndicatorView(frame: newWindow.bounds)
            overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            overlay.backgroundColor = .clear
            overlay.isOpaque = false
            overlay.isUserInteractionEnabled = false
            overlay.accessibilityElementsHidden = true
            newWindow.addSubview(overlay)
            indicator = overlay

            let tap = UITapGestureRecognizer(target: self, action: #selector(didTap(_:)))
            tap.numberOfTapsRequired = 1
            tap.numberOfTouchesRequired = 1
            tap.cancelsTouchesInView = false
            tap.delaysTouchesBegan = false
            tap.delaysTouchesEnded = false
            tap.delegate = self
            newWindow.addGestureRecognizer(tap)
            recognizer = tap
        }

        func detach() {
            if let recognizer, let window {
                window.removeGestureRecognizer(recognizer)
            }
            recognizer = nil
            indicator?.removeFromSuperview()
            indicator = nil
            window = nil
        }

        @objc private func didTap(_ recognizer: UITapGestureRecognizer) {
            guard let window, let indicator else { return }
            let point = recognizer.location(in: window)
            indicator.update(point: point, in: window)
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            true
        }
    }
}

final class TouchCaptureHostView: UIView {
    weak var coordinator: TouchCaptureOverlay.Coordinator?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if let window { coordinator?.attach(to: window) }
        else { coordinator?.detach() }
    }

    func attachIfPossible() {
        if let window { coordinator?.attach(to: window) }
    }
}

private final class TouchIndicatorView: UIView {
    private var point: CGPoint?

    func update(point: CGPoint, in window: UIWindow) {
        self.point = convert(point, from: window)
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        guard let point, let context = UIGraphicsGetCurrentContext() else { return }
        let outer = CGRect(x: point.x - 19, y: point.y - 19, width: 38, height: 38)
        let inner = CGRect(x: point.x - 7, y: point.y - 7, width: 14, height: 14)

        context.setShadow(offset: .zero, blur: 10, color: UIColor.systemBlue.withAlphaComponent(0.55).cgColor)
        context.setStrokeColor(UIColor.systemBlue.withAlphaComponent(0.95).cgColor)
        context.setLineWidth(2)
        context.strokeEllipse(in: outer)
        context.setFillColor(UIColor.systemBlue.withAlphaComponent(0.32).cgColor)
        context.fillEllipse(in: inner)
        context.setShadow(offset: .zero, blur: 0, color: nil)
    }
}
