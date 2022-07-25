//
//  Colors_Are_FunApp.swift
//  Colors Are Fun
//
//  Created by Bre Meyer on 7/2/22.
//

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
