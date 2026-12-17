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
        private var recognizer: TouchTrackingGestureRecognizer?
        private var previousMultipleTouchEnabled: Bool?

        func attach(to newWindow: UIWindow) {
            guard window !== newWindow else { return }
            detach()
            window = newWindow
            previousMultipleTouchEnabled = newWindow.isMultipleTouchEnabled
            newWindow.isMultipleTouchEnabled = true

            let overlay = TouchIndicatorView(frame: newWindow.bounds)
            overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            overlay.backgroundColor = .clear
            overlay.isOpaque = false
            overlay.isUserInteractionEnabled = false
            overlay.accessibilityElementsHidden = true
            newWindow.addSubview(overlay)
            indicator = overlay

            let tracker = TouchTrackingGestureRecognizer { [weak overlay, weak newWindow] event in
                guard let overlay, let newWindow else { return }
                overlay.update(event: event, in: newWindow)
            }
            tracker.cancelsTouchesInView = false
            tracker.delaysTouchesBegan = false
            tracker.delaysTouchesEnded = false
            tracker.delegate = self
            newWindow.addGestureRecognizer(tracker)
            recognizer = tracker
        }

        func detach() {
            if let recognizer, let window {
                window.removeGestureRecognizer(recognizer)
            }
            recognizer = nil
            if let window, let previousMultipleTouchEnabled {
                window.isMultipleTouchEnabled = previousMultipleTouchEnabled
            }
            previousMultipleTouchEnabled = nil
            indicator?.removeFromSuperview()
            indicator = nil
            window = nil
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

private final class TouchTrackingGestureRecognizer: UIGestureRecognizer {
    enum Event {
        case began(ObjectIdentifier, CGPoint)
        case moved(ObjectIdentifier, CGPoint)
        case ended(ObjectIdentifier)
    }

    private let onTouch: (Event) -> Void
    private var activeTouches = Set<ObjectIdentifier>()

    init(onTouch: @escaping (Event) -> Void) {
        self.onTouch = onTouch
        super.init(target: nil, action: nil)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches {
            let identifier = ObjectIdentifier(touch)
            activeTouches.insert(identifier)
            onTouch(.began(identifier, touch.preciseLocation(in: view)))
        }
        state = state == .possible ? .began : .changed
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        let activeTouchesInEvent = event.allTouches ?? touches
        for touch in activeTouchesInEvent where activeTouches.contains(ObjectIdentifier(touch)) {
            onTouch(.moved(ObjectIdentifier(touch), touch.preciseLocation(in: view)))
        }
        state = .changed
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches {
            let identifier = ObjectIdentifier(touch)
            activeTouches.remove(identifier)
            onTouch(.ended(identifier))
        }
        state = activeTouches.isEmpty ? .ended : .changed
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches {
            let identifier = ObjectIdentifier(touch)
            activeTouches.remove(identifier)
            onTouch(.ended(identifier))
        }
        state = activeTouches.isEmpty ? .cancelled : .changed
    }

    override func reset() {
        activeTouches.removeAll()
        super.reset()
    }
}

private final class TouchIndicatorView: UIView {
    private struct IndicatorLayers {
        let dot: CAShapeLayer
        let ripple: CAShapeLayer
    }

    private var indicators: [ObjectIdentifier: IndicatorLayers] = [:]

    func update(event: TouchTrackingGestureRecognizer.Event, in window: UIWindow) {
        switch event {
        case let .began(identifier, point):
            begin(identifier: identifier, at: convert(point, from: window))
        case let .moved(identifier, point):
            move(identifier: identifier, to: convert(point, from: window))
        case let .ended(identifier):
            end(identifier: identifier)
        }
    }

    private func begin(identifier: ObjectIdentifier, at point: CGPoint) {
        end(identifier: identifier)

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let ripple = CAShapeLayer()
        ripple.bounds = CGRect(x: 0, y: 0, width: 30, height: 30)
        ripple.path = UIBezierPath(ovalIn: ripple.bounds).cgPath
        ripple.fillColor = UIColor.clear.cgColor
        ripple.strokeColor = UIColor.systemBlue.withAlphaComponent(0.9).cgColor
        ripple.lineWidth = 2
        ripple.position = point

        let dot = CAShapeLayer()
        dot.bounds = CGRect(x: 0, y: 0, width: 10, height: 10)
        dot.path = UIBezierPath(ovalIn: dot.bounds).cgPath
        dot.fillColor = UIColor.systemBlue.withAlphaComponent(0.78).cgColor
        dot.shadowColor = UIColor.systemBlue.cgColor
        dot.shadowOpacity = 0.45
        dot.shadowRadius = 8
        dot.position = point

        layer.addSublayer(ripple)
        layer.addSublayer(dot)

        let scale = CABasicAnimation(keyPath: "transform.scale")
        scale.fromValue = 0.45
        scale.toValue = 2.5
        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 0.9
        fade.toValue = 0
        let pulse = CAAnimationGroup()
        pulse.animations = [scale, fade]
        pulse.duration = 0.9
        pulse.repeatCount = .infinity
        ripple.add(pulse, forKey: "touch.ripple")

        indicators[identifier] = IndicatorLayers(dot: dot, ripple: ripple)
        CATransaction.commit()
    }

    private func move(identifier: ObjectIdentifier, to point: CGPoint) {
        guard let layers = indicators[identifier] else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layers.dot.position = point
        layers.ripple.position = point
        CATransaction.commit()
    }

    private func end(identifier: ObjectIdentifier) {
        guard let layers = indicators.removeValue(forKey: identifier) else { return }
        layers.ripple.removeAllAnimations()

        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = layers.dot.opacity
        fade.toValue = 0
        fade.duration = 0.22
        fade.fillMode = .forwards
        fade.isRemovedOnCompletion = false
        layers.dot.add(fade, forKey: "touch.fade")
        layers.ripple.add(fade, forKey: "touch.fade")

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
            layers.dot.removeFromSuperlayer()
            layers.ripple.removeFromSuperlayer()
        }
    }
}
