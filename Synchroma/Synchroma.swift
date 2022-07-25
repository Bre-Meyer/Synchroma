import SwiftUI

@main
struct Colors_Are_FunApp: App {
    var body: some Scene {
        WindowGroup {
            SynchromaAppView()
                .environment(\.colorScheme, .dark)
        }
    }
}
