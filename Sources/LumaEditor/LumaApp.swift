import SwiftUI

@main
struct LumaApp: App {
    var body: some Scene {
        WindowGroup {
            HomePage().preferredColorScheme(.dark)
        }
    }
}
