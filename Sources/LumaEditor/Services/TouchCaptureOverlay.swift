import SwiftUI
import UIKit

struct TouchCaptureOverlay: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> TouchCaptureHostView {
        let view = TouchCaptureHostView()
        view.backgroundColor = .clear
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
        private var recognizer: TouchTrackingGestureRecognizer?

        func attach(to newWindow: UIWindow) {
            guard window !== newWindow else { return }
            detach()
            window = newWindow
            let overlay = TouchIndicatorView(frame: newWindow.bounds)
            overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            overlay.isUserInteractionEnabled = false
            newWindow.addSubview(overlay)
            indicator = overlay

            let tracker = TouchTrackingGestureRecognizer { [weak overlay, weak newWindow] points in
                guard let overlay, let newWindow else { return }
                overlay.update(points: points, in: newWindow)
            }
            tracker.cancelsTouchesInView = false
            tracker.delaysTouchesBegan = false
            tracker.delaysTouchesEnded = false
            tracker.delegate = self
            newWindow.addGestureRecognizer(tracker)
            recognizer = tracker
        }

        func detach() {
            if let recognizer, let window { window.removeGestureRecognizer(recognizer) }
            recognizer = nil
            indicator?.removeFromSuperview()
            indicator = nil
            window = nil
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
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

private final class TouchTrackingGestureRecognizer: UIGestureRecognizer {
    private var activeTouches = Set<UITouch>()
    private let onUpdate: ([CGPoint]) -> Void

    init(onUpdate: @escaping ([CGPoint]) -> Void) {
        self.onUpdate = onUpdate
        super.init(target: nil, action: nil)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        activeTouches.formUnion(touches)
        state = state == .possible ? .began : .changed
        publish()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        state = .changed
        publish()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        activeTouches.subtract(touches)
        publish()
        state = activeTouches.isEmpty ? .ended : .changed
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        activeTouches.subtract(touches)
        publish()
        state = activeTouches.isEmpty ? .cancelled : .changed
    }

    override func reset() {
        super.reset()
        activeTouches.removeAll()
        onUpdate([])
    }

    private func publish() {
        guard let view else { return }
        let points = activeTouches.map { $0.location(in: view) }
        onUpdate(points)
    }
}

private final class TouchIndicatorView: UIView {
    private var points: [CGPoint] = []

    func update(points: [CGPoint], in window: UIWindow) {
        self.points = points.map { convert($0, from: window) }
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        for point in points {
            let outer = CGRect(x: point.x - 19, y: point.y - 19, width: 38, height: 38)
            let inner = CGRect(x: point.x - 8, y: point.y - 8, width: 16, height: 16)
            context.setShadow(offset: .zero, blur: 9, color: UIColor.systemBlue.withAlphaComponent(0.5).cgColor)
            context.setStrokeColor(UIColor.systemBlue.withAlphaComponent(0.9).cgColor)
            context.setLineWidth(2)
            context.strokeEllipse(in: outer)
            context.setFillColor(UIColor.systemBlue.withAlphaComponent(0.28).cgColor)
            context.fillEllipse(in: inner)
            context.setShadow(offset: .zero, blur: 0, color: nil)
        }
    }
}
