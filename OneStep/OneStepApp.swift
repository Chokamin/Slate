//
//  OneStepApp.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI

@main
struct OneStepApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 1120, height: 740)
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}
