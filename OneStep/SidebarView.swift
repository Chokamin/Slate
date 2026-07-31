//
//  SidebarView.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI

enum SidebarSection: String, CaseIterable {
    case home = "主页"
    case templates = "模板"
    case settings = "设置"
    
    var icon: String {
        switch self {
        case .home:
            return "square.grid.2x2"
        case .templates:
            return "folder"
        case .settings:
            return "gearshape"
        }
    }
}

struct SidebarView: View {
    @Binding var selectedSection: SidebarSection
    @State private var hoveredSection: SidebarSection?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let theme: ThemeColors
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 10) {
                ForEach([SidebarSection.home, .templates], id: \.self) { section in
                    SidebarItem(
                        section: section,
                        isSelected: selectedSection == section,
                        isHovered: hoveredSection == section,
                        theme: theme
                    ) {
                        withAnimation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.82)) {
                            selectedSection = section
                        }
                    }
                    .onHover { hovering in
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.16)) {
                            hoveredSection = hovering ? section : nil
                        }
                    }
                }
            }
            .padding(.top, 58)

            Spacer()

            SidebarItem(
                section: .settings,
                isSelected: selectedSection == .settings,
                isHovered: hoveredSection == .settings,
                theme: theme
            ) {
                withAnimation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.82)) {
                    selectedSection = .settings
                }
            }
            .onHover { hovering in
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.16)) {
                    hoveredSection = hovering ? .settings : nil
                }
            }
            .padding(.bottom, 22)
        }
        .frame(width: 78)
        .background(theme.sidebarBackground)
        .ignoresSafeArea(.all, edges: .top)
    }
}

struct SidebarItem: View {
    let section: SidebarSection
    let isSelected: Bool
    let isHovered: Bool
    let theme: ThemeColors
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: section.icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(
                    isSelected
                        ? Color(red: 40/255.0, green: 40/255.0, blue: 36/255.0)
                        : Color.white.opacity(isHovered ? 1 : 0.72)
                )
                .frame(width: 44, height: 44)
                .background {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(
                            isSelected
                                ? theme.accentYellow
                                : (isHovered ? Color.white.opacity(0.1) : Color.clear)
                        )
                }
                .overlay {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .stroke(Color.black.opacity(0.55), lineWidth: 1)
                    }
                }
        }
        .buttonStyle(.plain)
        .help(section.rawValue)
        .accessibilityLabel(section.rawValue)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .pointerCursor()
    }
}
