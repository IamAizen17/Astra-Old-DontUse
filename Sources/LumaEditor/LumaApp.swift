import SwiftUI

@main
struct LumaApp: App {
    init() {
        EngineBridge.shared.verifyABI()
    }

    var body: some Scene {
        WindowGroup {
            EditorWorkspaceView()
                .preferredColorScheme(.dark)
        }
    }
}
