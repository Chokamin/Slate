//
//  SlateApp.swift
//  Slate
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI

@main
struct SlateApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 600, height: 500)
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}
