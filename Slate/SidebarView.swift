//
//  SidebarView.swift
//  Slate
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
            return "house.fill"
        case .templates:
            return "folder.fill"
        case .settings:
            return "gearshape.fill"
        }
    }
}

struct SidebarView: View {
    @Binding var selectedSection: SidebarSection
    @State private var hoveredSection: SidebarSection?
    let theme: ThemeColors
    
    var body: some View {
        VStack(spacing: 0) {
            // 导航项
            VStack(spacing: 4) {
                ForEach(SidebarSection.allCases, id: \.self) { section in
                    SidebarItem(
                        section: section,
                        isSelected: selectedSection == section,
                        isHovered: hoveredSection == section,
                        theme: theme
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedSection = section
                        }
                    }
                    .onHover { hovering in
                        withAnimation(.easeInOut(duration: 0.15)) {
                            hoveredSection = hovering ? section : nil
                        }
                    }
                }
            }
            .padding(.top, 64)
            .padding(.bottom, 12)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            
            Spacer()
                .frame(maxWidth: .infinity)
        }
        .frame(width: 200)
        .background {
            theme.sidebarBackground
        }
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
            HStack(spacing: 10) {
                Image(systemName: section.icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(theme.secondaryText)
                    .frame(width: 20)
                
                Text(section.rawValue)
                    .font(.system(size: 14, weight: isSelected ? .semibold : .regular, design: .rounded))
                    .foregroundStyle(theme.primaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background {
                RoundedRectangle(cornerRadius: 6)
                    .fill(isSelected ? theme.selectedBackground : (isHovered ? theme.hoverBackground : Color.clear))
            }
        }
        .buttonStyle(.plain)
        .pointerCursor()
    }
}

