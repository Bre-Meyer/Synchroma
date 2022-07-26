import SwiftUI

@main
struct Synchroma: App {
    var body: some Scene {
        WindowGroup {
            SynchromaAppView()
                .environment(\.colorScheme, .dark)
        }
    }
}
