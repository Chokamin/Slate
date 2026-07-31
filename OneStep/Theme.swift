//
//  Theme.swift
//  OneStep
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
    // 应用外壳
    var shellBackground: Color { get }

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

    // 品牌强调色
    var accentYellow: Color { get }
    var accentLavender: Color { get }
    var accentBlue: Color { get }
    var accentCoral: Color { get }
}

struct LightThemeColors: ThemeColors {
    var shellBackground: Color { Color(red: 45/255.0, green: 45/255.0, blue: 42/255.0) }

    // 背景色
    var background: Color { Color(red: 248/255.0, green: 246/255.0, blue: 240/255.0) }
    var sidebarBackground: Color { shellBackground }
    var cardBackground: Color { Color(red: 1.0, green: 254/255.0, blue: 249/255.0) }
    
    // 文字颜色
    var primaryText: Color { Color(red: 40/255.0, green: 40/255.0, blue: 36/255.0) }
    var secondaryText: Color { Color(red: 103/255.0, green: 100/255.0, blue: 92/255.0) }
    
    // 边框和分隔线
    var border: Color { Color(red: 45/255.0, green: 45/255.0, blue: 42/255.0) }
    var divider: Color { Color(red: 218/255.0, green: 213/255.0, blue: 202/255.0) }
    
    // 交互状态
    var hoverBackground: Color { Color(red: 255/255.0, green: 241/255.0, blue: 184/255.0) }
    var selectedBackground: Color { accentYellow }
    var iconHoverBackground: Color { Color(red: 255/255.0, green: 232/255.0, blue: 137/255.0) }
    
    // 输入框
    var inputBackground: Color { cardBackground }
    var inputBorder: Color { border }
    var inputFocusBorder: Color { accentCoral }
    
    // 按钮
    var buttonBackground: Color { accentCoral }
    var buttonText: Color { .white }

    var accentYellow: Color { Color(red: 255/255.0, green: 216/255.0, blue: 94/255.0) }
    var accentLavender: Color { Color(red: 205/255.0, green: 174/255.0, blue: 246/255.0) }
    var accentBlue: Color { Color(red: 185/255.0, green: 220/255.0, blue: 238/255.0) }
    var accentCoral: Color { Color(red: 255/255.0, green: 91/255.0, blue: 69/255.0) }
}

struct DarkThemeColors: ThemeColors {
    var shellBackground: Color { Color(red: 21/255.0, green: 22/255.0, blue: 19/255.0) }

    // 背景色
    var background: Color { Color(red: 35/255.0, green: 36/255.0, blue: 31/255.0) }
    var sidebarBackground: Color { shellBackground }
    var cardBackground: Color { Color(red: 45/255.0, green: 46/255.0, blue: 41/255.0) }
    
    // 文字颜色
    var primaryText: Color { Color(red: 247/255.0, green: 243/255.0, blue: 232/255.0) }
    var secondaryText: Color { Color(red: 192/255.0, green: 186/255.0, blue: 173/255.0) }
    
    // 边框和分隔线
    var border: Color { Color(red: 235/255.0, green: 228/255.0, blue: 213/255.0) }
    var divider: Color { Color(red: 74/255.0, green: 75/255.0, blue: 68/255.0) }
    
    // 交互状态
    var hoverBackground: Color { Color(red: 58/255.0, green: 59/255.0, blue: 53/255.0) }
    var selectedBackground: Color { accentYellow }
    var iconHoverBackground: Color { Color(red: 75/255.0, green: 74/255.0, blue: 61/255.0) }
    
    // 输入框
    var inputBackground: Color { Color(red: 35/255.0, green: 36/255.0, blue: 31/255.0) }
    var inputBorder: Color { Color(red: 143/255.0, green: 138/255.0, blue: 128/255.0) }
    var inputFocusBorder: Color { accentCoral }
    
    // 按钮
    var buttonBackground: Color { accentCoral }
    var buttonText: Color { .white }

    var accentYellow: Color { Color(red: 240/255.0, green: 202/255.0, blue: 85/255.0) }
    var accentLavender: Color { Color(red: 190/255.0, green: 160/255.0, blue: 230/255.0) }
    var accentBlue: Color { Color(red: 150/255.0, green: 200/255.0, blue: 225/255.0) }
    var accentCoral: Color { Color(red: 255/255.0, green: 107/255.0, blue: 85/255.0) }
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
