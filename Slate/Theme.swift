//
//  Theme.swift
//  Slate
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
#if os(macOS)
import AppKit
#endif

struct Theme {
    // 根据当前外观模式返回主题颜色
    static func colors(for colorScheme: ColorScheme) -> ThemeColors {
        switch colorScheme {
        case .dark:
            return DarkThemeColors()
        default:
            return LightThemeColors()
        }
    }
}

protocol ThemeColors {
    // 背景色
    var background: Color { get }
    var sidebarBackground: Color { get }
    var cardBackground: Color { get }
    
    // 文字颜色
    var primaryText: Color { get }
    var secondaryText: Color { get }
    
    // 边框和分隔线
    var border: Color { get }
    var divider: Color { get }
    
    // 交互状态
    var hoverBackground: Color { get }
    var selectedBackground: Color { get }
    var iconHoverBackground: Color { get }
    
    // 输入框
    var inputBackground: Color { get }
    var inputBorder: Color { get }
    var inputFocusBorder: Color { get }
    
    // 按钮
    var buttonBackground: Color { get }
    var buttonText: Color { get }
}

struct LightThemeColors: ThemeColors {
    // 背景色 - 浅色模式（当前配色）
    var background: Color { Color(red: 248/255.0, green: 248/255.0, blue: 247/255.0) }
    var sidebarBackground: Color { Color(red: 248/255.0, green: 248/255.0, blue: 247/255.0) }
    var cardBackground: Color { Color(white: 1.0) }
    
    // 文字颜色
    var primaryText: Color { Color(red: 0.1, green: 0.1, blue: 0.1) } // 使用具体的黑色，而不是 .primary
    var secondaryText: Color { Color(red: 0.4, green: 0.4, blue: 0.45) }
    
    // 边框和分隔线
    var border: Color { Color(white: 0.9) }
    var divider: Color { Color(white: 0.9) }
    
    // 交互状态
    var hoverBackground: Color { Color(red: 245/255.0, green: 245/255.0, blue: 244/255.0) }
    var selectedBackground: Color { Color(red: 242/255.0, green: 241/255.0, blue: 240/255.0) }
    var iconHoverBackground: Color { Color(red: 243/255.0, green: 243/255.0, blue: 241/255.0) }
    
    // 输入框
    var inputBackground: Color { Color(white: 1.0) }
    var inputBorder: Color { Color(white: 0.85) }
    var inputFocusBorder: Color { Color(red: 38/255.0, green: 131/255.0, blue: 222/255.0) }
    
    // 按钮
    var buttonBackground: Color { Color(red: 38/255.0, green: 131/255.0, blue: 222/255.0) }
    var buttonText: Color { .white }
}

struct DarkThemeColors: ThemeColors {
    // 背景色 - 深色模式（参考 Notion）
    var background: Color { Color(red: 37/255.0, green: 37/255.0, blue: 38/255.0) }
    var sidebarBackground: Color { Color(red: 37/255.0, green: 37/255.0, blue: 38/255.0) }
    var cardBackground: Color { Color(red: 45/255.0, green: 45/255.0, blue: 46/255.0) }
    
    // 文字颜色
    var primaryText: Color { Color(white: 0.95) }
    var secondaryText: Color { Color(white: 0.65) }
    
    // 边框和分隔线
    var border: Color { Color(white: 0.15) }
    var divider: Color { Color(white: 0.25) } // 更明显的颜色，确保在深色模式下可见
    
    // 交互状态
    var hoverBackground: Color { Color(white: 0.12) }
    var selectedBackground: Color { Color(white: 0.3) } // 更明显的浅灰色，统一选中状态
    var iconHoverBackground: Color { Color(red: 76/255.0, green: 76/255.0, blue: 76/255.0) }
    
    // 输入框
    var inputBackground: Color { Color(white: 0.08) }
    var inputBorder: Color { Color(white: 0.35) }
    var inputFocusBorder: Color { Color(red: 38/255.0, green: 131/255.0, blue: 222/255.0) }
    
    // 按钮
    var buttonBackground: Color { Color(red: 38/255.0, green: 131/255.0, blue: 222/255.0) }
    var buttonText: Color { .white }
}

// 视图扩展，方便使用主题颜色
extension View {
    func themeColors(_ colorScheme: ColorScheme) -> ThemeColors {
        Theme.colors(for: colorScheme)
    }
}

#if os(macOS)
extension View {
    /// 在 macOS 上将鼠标悬停时的光标改为小手，移出时恢复为箭头
    func pointerCursor() -> some View {
        self.onHover { hovering in
            if hovering {
                NSCursor.pointingHand.set()
            } else {
                NSCursor.arrow.set()
            }
        }
    }
}
#else
extension View {
    func pointerCursor() -> some View { self }
}
#endif

