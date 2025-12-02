//
//  AppSettingsView.swift
//  Slate
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import AppKit

struct AppSettingsView: View {
    @ObservedObject var templateManager: TemplateManager
    @AppStorage("appearance") private var appearance: String = "light"
    @Environment(\.colorScheme) private var systemColorScheme
    @State private var currentTheme: ThemeColors
    @State private var refreshID: UUID = UUID()
    @State private var showResetTemplatesAlert: Bool = false
    
    init(templateManager: TemplateManager) {
        self.templateManager = templateManager
        // 初始化时根据当前设置计算主题
        var initialAppearance = UserDefaults.standard.string(forKey: "appearance") ?? "light"
        // 如果之前是 "system"，改为 "light"
        if initialAppearance == "system" {
            initialAppearance = "light"
            UserDefaults.standard.set("light", forKey: "appearance")
        }
        let initialColorScheme: ColorScheme = {
            switch initialAppearance {
            case "light":
                return .light
            case "dark":
                return .dark
            default:
                return .light
            }
        }()
        _currentTheme = State(initialValue: Theme.colors(for: initialColorScheme))
    }
    
    var body: some View {
        // 直接使用 currentTheme，不通过参数传递，确保使用最新的主题
        let theme = currentTheme
        
        return GeometryReader { geometry in
            let horizontalPadding = responsivePadding(for: geometry.size.width)
            
            ZStack(alignment: .topLeading) {
                theme.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        PreferenceHeader(theme: theme)
                        
                        AppearanceSection(
                            appearance: $appearance,
                            theme: currentTheme,
                            updateTheme: updateTheme,
                            applyAppearance: applyAppearance,
                            refreshID: $refreshID,
                            currentTheme: $currentTheme
                        )
                        
                        TemplateSettingsSection(
                            theme: theme,
                            onResetTemplates: {
                                showResetTemplatesAlert = true
                            }
                        )
                        .padding(.top, 16)
                    }
                    .padding(.horizontal, 80)
                    .padding(.top, 48)
                    .padding(.bottom, 80)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(theme.cardBackground)
                        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 2)
                }
                .padding(.top, 40)
                .padding(.leading, horizontalPadding)
                .padding(.trailing, horizontalPadding)
                .padding(.bottom, 24)
            }
        }
        .id("appearance-\(appearance)-\(refreshID)") // 使用 appearance 和 refreshID 作为 id，强制视图重新创建
        .onChange(of: appearance) { oldValue, newValue in
            // 先立即应用窗口外观
            applyAppearance()
            // 立即更新主题
            updateTheme()
            // 强制刷新
            refreshID = UUID()
        }
        .onAppear {
            // 初始化时更新主题和窗口外观
            updateTheme()
            applyAppearance()
        }
        .alert("恢复默认模板", isPresented: $showResetTemplatesAlert) {
            Button("取消", role: .cancel) { }
            Button("恢复", role: .destructive) {
                templateManager.resetToDefaultTemplates()
            }
        } message: {
            Text("此操作会删除当前所有模板，并重新生成默认的「纪录片」模板。该操作不可撤销。")
        }
    }
    
    private func updateTheme() {
        let effectiveColorScheme: ColorScheme = {
            switch appearance {
            case "light":
                return .light
            case "dark":
                return .dark
            default:
                return .light
            }
        }()
        currentTheme = Theme.colors(for: effectiveColorScheme)
    }
    
    private func applyAppearance() {
        if let window = NSApplication.shared.windows.first {
            switch appearance {
            case "light":
                window.appearance = NSAppearance(named: .aqua)
            case "dark":
                window.appearance = NSAppearance(named: .darkAqua)
            default:
                window.appearance = NSAppearance(named: .aqua)
            }
        }
    }
    
    private func responsivePadding(for width: CGFloat) -> CGFloat {
        let targetWidth: CGFloat = 960
        let minPadding: CGFloat = 12
        let extra = (width - targetWidth) / 2
        return max(minPadding, extra)
    }
}

struct PreferenceHeader: View {
    let theme: ThemeColors
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("偏好")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(theme.primaryText)
            
            Divider()
                .padding(.top, 16)
                .padding(.bottom, 6)
        }
    }
}

struct AppearanceSection: View {
    @Binding var appearance: String
    let theme: ThemeColors
    let updateTheme: () -> Void
    let applyAppearance: () -> Void
    @Binding var refreshID: UUID
    @Binding var currentTheme: ThemeColors
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("外观")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(theme.secondaryText)
                    
                    Text("自定义 Slate 在设备上的外观。")
                        .font(.system(size: 11))
                        .foregroundStyle(theme.secondaryText.opacity(0.8))
                }
                
                Spacer()
                Menu {
                    Button("浅色模式") { setAppearance("light") }
                    Button("深色模式") { setAppearance("dark") }
                } label: {
                    HStack(spacing: 4) {
                        Text(displayText(for: appearance))
                            .font(.system(size: 12))
                            .foregroundStyle(theme.primaryText)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(theme.secondaryText)
                    }
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .frame(width: 140, alignment: .trailing)
                .pointerCursor()
            }
        }
        .padding(.top, -14)
    }
    
    private func setAppearance(_ value: String) {
        switch value {
        case "light":
            withAnimation(.none) {
                currentTheme = Theme.colors(for: .light)
            }
            if let window = NSApplication.shared.windows.first {
                window.appearance = NSAppearance(named: .aqua)
            }
        case "dark":
            withAnimation(.none) {
                currentTheme = Theme.colors(for: .dark)
            }
            if let window = NSApplication.shared.windows.first {
                window.appearance = NSAppearance(named: .darkAqua)
            }
        default:
            withAnimation(.none) {
                currentTheme = Theme.colors(for: .light)
            }
            if let window = NSApplication.shared.windows.first {
                window.appearance = NSAppearance(named: .aqua)
            }
        }
        appearance = value
        refreshID = UUID()
    }
    
    private func label(for appearance: String) -> String {
        return "外观"
    }
    
    private func displayText(for appearance: String) -> String {
        switch appearance {
        case "light":
            return "浅色模式"
        case "dark":
            return "深色模式"
        default:
            return "浅色模式"
        }
    }
}

// MARK: - Template Settings Section
struct TemplateSettingsSection: View {
    let theme: ThemeColors
    let onResetTemplates: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("模板")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(theme.primaryText)
            
            Divider()
                .padding(.top, 16)
                .padding(.bottom, 16)
            
            Button(action: onResetTemplates) {
                Text("恢复默认模板")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(theme.primaryText)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
            }
            .background {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(theme.inputBorder, lineWidth: 1)
            }
            .buttonStyle(.plain)
            .pointerCursor()
        }
    }
}

