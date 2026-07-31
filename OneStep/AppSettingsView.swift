//
//  AppSettingsView.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import AppKit

struct AppSettingsView: View {
    @ObservedObject var templateManager: TemplateManager
    let theme: ThemeColors
    @AppStorage("appearance") private var appearance: String = "light"
    @State private var showResetTemplatesAlert = false

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("PREFERENCES")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(theme.accentCoral)

                    Text("偏好设置")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.primaryText)

                    Text("调整 OneStep 的外观，并管理本地模板数据。")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(theme.secondaryText)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("外观")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.primaryText)

                    HStack(spacing: 16) {
                        appearanceOption(
                            value: "light",
                            title: "浅色模式",
                            subtitle: "暖白内容与深色侧栏",
                            icon: "sun.max.fill",
                            color: theme.accentYellow
                        )

                        appearanceOption(
                            value: "dark",
                            title: "深色模式",
                            subtitle: "低亮度表面与高对比内容",
                            icon: "moon.stars.fill",
                            color: theme.accentLavender
                        )
                    }
                }

                HStack(alignment: .center, spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("TEMPLATE DATA")
                            .font(.system(size: 9, weight: .black, design: .rounded))
                            .foregroundStyle(theme.accentYellow)

                        Text("恢复默认模板")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        Text("这会移除当前所有自定义模板，并重新创建内置的「纪录片」模板。")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.66))
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer()

                    Button {
                        showResetTemplatesAlert = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.counterclockwise")
                            Text("恢复默认模板")
                        }
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .frame(height: 42)
                        .background {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(theme.accentCoral)
                        }
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                }
                .padding(22)
                .background {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(theme.shellBackground)
                        .overlay {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(theme.border.opacity(0.45), lineWidth: 1.4)
                        }
                }
            }
            .padding(28)
            .frame(maxWidth: 940)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(theme.background)
        .onAppear {
            if appearance == "system" {
                appearance = "light"
            }
            applyAppearance()
        }
        .onChange(of: appearance) { _, _ in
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

    private func appearanceOption(
        value: String,
        title: String,
        subtitle: String,
        icon: String,
        color: Color
    ) -> some View {
        let isSelected = appearance == value

        return Button {
            appearance = value
        } label: {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Color(red: 40/255.0, green: 40/255.0, blue: 36/255.0))

                    Spacer()

                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color(red: 40/255.0, green: 40/255.0, blue: 36/255.0))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                    Text(subtitle)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .opacity(0.62)
                }
                .foregroundStyle(Color(red: 40/255.0, green: 40/255.0, blue: 36/255.0))
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 138, alignment: .topLeading)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(color)
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(
                                isSelected ? theme.accentCoral : theme.border,
                                lineWidth: isSelected ? 2.5 : 1.5
                            )
                    }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title)，\(isSelected ? "已选择" : "未选择")")
        .pointerCursor()
    }

    private func applyAppearance() {
        guard let window = NSApplication.shared.windows.first else { return }

        switch appearance {
        case "dark":
            window.appearance = NSAppearance(named: .darkAqua)
        default:
            window.appearance = NSAppearance(named: .aqua)
        }
    }
}
