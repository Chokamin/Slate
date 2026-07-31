//
//  ContentView.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import AppKit

struct ContentView: View {
    @StateObject private var templateManager = TemplateManager()
    @State private var selectedSection: SidebarSection = .home
    @AppStorage("appearance") private var appearance: String = "system"
    @Environment(\.colorScheme) private var systemColorScheme
    
    var body: some View {
        // 根据用户设置的外观模式计算主题
        let effectiveColorScheme: ColorScheme = {
            switch appearance {
            case "light":
                return .light
            case "dark":
                return .dark
            default:
                return systemColorScheme
            }
        }()
        let theme = Theme.colors(for: effectiveColorScheme)
        
        ZStack {
            theme.shellBackground
                .ignoresSafeArea()

            HStack(spacing: 0) {
                SidebarView(selectedSection: $selectedSection, theme: theme)

                Group {
                    switch selectedSection {
                    case .home:
                        HomeView(
                            templateManager: templateManager,
                            theme: theme,
                            selectedSection: $selectedSection
                        )
                    case .templates:
                        TemplatesView(templateManager: templateManager, theme: theme)
                    case .settings:
                        AppSettingsView(templateManager: templateManager, theme: theme)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(theme.background)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(.vertical, 10)
                .padding(.trailing, 10)
            }
            .background(theme.shellBackground)
        }
        .preferredColorScheme(effectiveColorScheme)
        .frame(idealWidth: 1120, idealHeight: 740)
        .frame(minWidth: 980, minHeight: 640)
        .background(theme.shellBackground)
        .ignoresSafeArea(.all, edges: .top)
        .onChange(of: appearance) { oldValue, newValue in
            // 当外观设置改变时，立即应用窗口外观
            applyAppearance()
        }
        .onAppear {
            applyAppearance()
        }
    }
    
    private func applyAppearance() {
        if let window = NSApplication.shared.windows.first {
            switch appearance {
            case "light":
                window.appearance = NSAppearance(named: .aqua)
            case "dark":
                window.appearance = NSAppearance(named: .darkAqua)
            case "system":
                window.appearance = nil // 使用系统默认
            default:
                window.appearance = nil
            }
        }
    }
}

#Preview {
    ContentView()
}
