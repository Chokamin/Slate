//
//  MainView.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct MainView: View {
    @StateObject private var templateManager = TemplateManager()
    @State private var projectName: String = ""
    @State private var selectedPath: String = ""
    @State private var selectedTemplateId: UUID?
    @State private var isGenerating: Bool = false
    @State private var showSuccess: Bool = false
    @State private var showSettings: Bool = false
    @State private var errorMessage: String = ""
    @State private var showError: Bool = false
    @FocusState private var isProjectNameFocused: Bool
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
            if showSettings {
                SettingsView(templateManager: templateManager, showSettings: $showSettings, theme: theme)
                    .transition(.opacity)
            } else {
                mainContent
                    .transition(.opacity)
            }
        }
        .frame(idealWidth: 600, idealHeight: 500)
        .frame(minWidth: 600, minHeight: 500)
        .background {
            theme.background
        }
        .onChange(of: appearance) { oldValue, newValue in
            // 当外观设置改变时，立即应用窗口外观
            applyAppearance()
        }
        .onAppear {
            // 延迟初始化，避免在视图创建时立即访问
            DispatchQueue.main.async {
                setupInitialState()
                // 设置默认的项目名称（当天日期）
                if projectName.isEmpty {
                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = "yyyy-MM-dd_"
                    projectName = dateFormatter.string(from: Date())
                }
            }
            applyAppearance()
        }
    }
    
    // 计算属性：当前选中的模板
    private var selectedTemplate: Template? {
        guard let templateId = selectedTemplateId else { return nil }
        return templateManager.templates.first { $0.id == templateId }
    }
    
    private var mainContent: some View {
        ZStack {
            // 背景
            Color(white: 1.0)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                // 主内容区域 - Notion 风格
                VStack(alignment: .leading, spacing: 32) {
                    // 标题 - Notion 风格
                    VStack(alignment: .leading, spacing: 8) {
                        Text("OneStep")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)
                        
                        Text("快速创建项目文件夹结构")
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundStyle(Color(red: 0.4, green: 0.4, blue: 0.45))
                    }
                    
                    // 表单区域
                    VStack(alignment: .leading, spacing: 24) {
                        // 项目名称输入框 - Notion 风格
                        VStack(alignment: .leading, spacing: 6) {
                            Text("项目名称")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(Color(red: 0.4, green: 0.4, blue: 0.45))
                                .textCase(.uppercase)
                                .tracking(0.5)
                            
                            TextField("输入项目名称", text: $projectName)
                                .textFieldStyle(.plain)
                                .font(.system(size: 14, weight: .regular, design: .rounded))
                                .foregroundStyle(.primary)
                                .focused($isProjectNameFocused)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color(white: 0.97))
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(
                                                    isProjectNameFocused 
                                                        ? Color(red: 38/255.0, green: 131/255.0, blue: 222/255.0) 
                                                        : Color(white: 0.9),
                                                    lineWidth: isProjectNameFocused ? 2 : 1
                                                )
                                        }
                                }
                        }
                        
                        // 路径选择器 - Notion 风格
                        VStack(alignment: .leading, spacing: 6) {
                            Text("保存路径")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(Color(red: 0.4, green: 0.4, blue: 0.45))
                                .textCase(.uppercase)
                                .tracking(0.5)
                            
                            HStack(spacing: 8) {
                                Text(selectedPath.isEmpty ? "未选择路径" : selectedPath)
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundStyle(selectedPath.isEmpty ? Color(red: 0.4, green: 0.4, blue: 0.45) : .primary)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                // 选择文件夹按钮 - Notion 风格
                                Button(action: { selectFolder() }) {
                                    Image(systemName: "folder.fill")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(Color(red: 0.4, green: 0.4, blue: 0.45))
                                        .frame(width: 24, height: 24)
                                        .background {
                                            RoundedRectangle(cornerRadius: 3)
                                                .fill(Color(white: 0.95))
                                        }
                                }
                                .buttonStyle(.plain)
                                .help("选择文件夹")
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(white: 0.97))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color(white: 0.9), lineWidth: 1)
                                    }
                            }
                        }
                        
                        // 模板选择器 - Notion 风格（标签和下拉菜单在同一行，但下拉菜单与输入框右对齐）
                        HStack(alignment: .bottom, spacing: 12) {
                            Text("项目模板")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(Color(red: 0.4, green: 0.4, blue: 0.45))
                                .textCase(.uppercase)
                                .tracking(0.5)
                                .frame(width: 80, alignment: .leading)
                                .padding(.bottom, 6) // 与输入框的标签对齐
                            
                            if !templateManager.templates.isEmpty {
                                Menu {
                                    ForEach(templateManager.templates) { template in
                                        Button(action: {
                                            selectedTemplateId = template.id
                                        }) {
                                            HStack {
                                                Text(template.name)
                                                    .foregroundStyle(.black)
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                
                                                Spacer()
                                                
                                                if selectedTemplateId == template.id {
                                                    Image(systemName: "checkmark")
                                                        .font(.system(size: 12, weight: .medium))
                                                        .foregroundStyle(.black)
                                                }
                                            }
                                        }
                                        .buttonStyle(.plain)
                                    }
                                } label: {
                                    Text(selectedTemplate?.name ?? "选择模板")
                                        .font(.system(size: 14, weight: .regular, design: .rounded))
                                        .foregroundStyle(.primary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background {
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(Color(white: 0.97))
                                                .overlay {
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .stroke(Color(white: 0.9), lineWidth: 1)
                                                }
                                        }
                                }
                                .buttonStyle(.plain)
                                .menuStyle(.borderlessButton)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                            } else {
                                Text("暂无模板")
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundStyle(Color(red: 0.4, green: 0.4, blue: 0.45))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 10)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background {
                                        RoundedRectangle(cornerRadius: 3)
                                            .fill(Color(white: 0.97))
                                            .overlay {
                                                RoundedRectangle(cornerRadius: 3)
                                                    .stroke(Color(white: 0.9), lineWidth: 1)
                                            }
                                    }
                            }
                        }
                        
                        // 生成按钮 - Notion 风格
                        HStack {
                            Spacer()
                            Button(action: generateFolders) {
                                HStack(spacing: 8) {
                                    if isGenerating {
                                        ProgressView()
                                            .scaleEffect(0.7)
                                            .progressViewStyle(.circular)
                                            .tint(.white)
                                    } else if showSuccess {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .semibold))
                                    } else {
                                        Image(systemName: "sparkles")
                                            .font(.system(size: 14, weight: .semibold))
                                    }
                                    
                                    Text(isGenerating ? "生成中..." : showSuccess ? "生成成功" : "生成文件夹结构")
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                }
                                .foregroundStyle(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 8)
                                .background {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color(red: 38/255.0, green: 131/255.0, blue: 222/255.0)) // Material Design Blue #2196F3
                                }
                            }
                            .buttonStyle(.plain)
                            .disabled(isGenerating || projectName.isEmpty || selectedPath.isEmpty || selectedTemplateId == nil)
                            .opacity((isGenerating || projectName.isEmpty || selectedPath.isEmpty || selectedTemplateId == nil) ? 0.5 : 1.0)
                            Spacer()
                        }
                    }
                }
                .frame(maxWidth: 500)
                .padding(.horizontal, 48)
                .padding(.vertical, 60)
                
                Spacer()
            }
        }
        .overlay(alignment: .topTrailing) {
            // 设置按钮 - Notion 风格
            SettingsButton(showSettings: $showSettings)
                .padding(16)
        }
        .alert("错误", isPresented: $showError) {
            Button("确定", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func setupInitialState() {
        // 简化初始化，只设置基本状态
        selectedPath = templateManager.lastUsedPath
        
        // 设置模板选择
        if !templateManager.templates.isEmpty {
            if let lastTemplateId = templateManager.lastUsedTemplateId,
               templateManager.templates.contains(where: { $0.id == lastTemplateId }) {
                selectedTemplateId = lastTemplateId
            } else if let defaultTemplate = templateManager.getDefaultTemplate() {
                selectedTemplateId = defaultTemplate.id
            } else if let firstTemplate = templateManager.templates.first {
                selectedTemplateId = firstTemplate.id
            }
        }
    }
    
    // MARK: - Path Selection
    private func selectFolder() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.prompt = "选择"
        panel.message = "选择要保存项目的文件夹"
        
        // 如果已有路径，设置为起始目录
        if !selectedPath.isEmpty {
            panel.directoryURL = URL(fileURLWithPath: selectedPath)
        } else {
            // 默认从桌面开始
            if let desktopURL = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first {
                panel.directoryURL = desktopURL
            }
        }
        
        if panel.runModal() == .OK, let url = panel.url {
            // 保存 Security-Scoped Bookmark 以便后续访问
            // 注意：NSOpenPanel 已经授予了临时访问权限，我们只需要保存 bookmark
            do {
                let bookmarkData = try url.bookmarkData(
                    options: [.withSecurityScope],
                    includingResourceValuesForKeys: nil,
                    relativeTo: nil
                )
                templateManager.savePathBookmark(bookmarkData, path: url.path)
                selectedPath = url.path
                templateManager.saveLastUsedPath(selectedPath)
            } catch {
                print("Failed to save bookmark: \(error.localizedDescription)")
                // 即使保存 bookmark 失败，也保存路径（可能没有权限，但至少让用户知道选择了哪里）
                selectedPath = url.path
                templateManager.saveLastUsedPath(selectedPath)
            }
        }
    }
    
    private func generateFolders() {
        guard !projectName.isEmpty,
              !selectedPath.isEmpty,
              let templateId = selectedTemplateId,
              let template = templateManager.templates.first(where: { $0.id == templateId }) else {
            return
        }
        
        isGenerating = true
        showSuccess = false
        
        DispatchQueue.global(qos: .userInitiated).async {
            // 获取访问权限
            let baseURL: URL
            var hasAccess = false
            
            // 尝试从 bookmark 恢复访问权限
            if let url = templateManager.getPathURL() {
                print("Attempting to access security-scoped resource: \(url.path)")
                hasAccess = url.startAccessingSecurityScopedResource()
                print("Security-scoped access granted: \(hasAccess)")
                if hasAccess {
                    baseURL = url
                } else {
                    // 权限获取失败，尝试直接使用路径
                    baseURL = URL(fileURLWithPath: selectedPath)
                    print("Warning: Failed to access security-scoped resource, trying direct path")
                }
            } else {
                // 如果没有 bookmark，直接使用路径（可能没有权限）
                baseURL = URL(fileURLWithPath: selectedPath)
                print("Warning: No bookmark found, using direct path: \(selectedPath)")
            }
            
            defer {
                // 释放访问权限
                if hasAccess {
                    baseURL.stopAccessingSecurityScopedResource()
                }
            }
            
            do {
                let projectURL = baseURL.appendingPathComponent(projectName)
                
                // 检查父目录是否存在且可写
                let parentURL = projectURL.deletingLastPathComponent()
                if !FileManager.default.fileExists(atPath: parentURL.path) {
                    throw NSError(domain: "OneStepError", code: 1, userInfo: [NSLocalizedDescriptionKey: "父目录不存在"])
                }
                
                // 检查是否有写入权限
                if !FileManager.default.isWritableFile(atPath: parentURL.path) {
                    throw NSError(domain: "OneStepError", code: 2, userInfo: [NSLocalizedDescriptionKey: "没有写入权限，请重新选择文件夹"])
                }
                
                // 创建根目录
                try FileManager.default.createDirectory(at: projectURL, withIntermediateDirectories: true)
                
                // 创建模板结构（在项目目录下创建子文件夹，不包括根节点）
                let projectStructure = template.structure
                
                // 在项目目录下创建所有子文件夹
                for child in projectStructure.children {
                    try createFolderStructure(node: child, at: projectURL)
                }
                
                DispatchQueue.main.async {
                    // 保存偏好设置（必须在主线程，因为会更新 @Published 属性）
                    templateManager.saveLastUsedTemplate(templateId)
                    isGenerating = false
                    showSuccess = true
                    
                    // 打开 Finder 并显示新创建的文件夹
                    // 使用 activateFileViewer 方法，不需要直接访问文件内容
                    NSWorkspace.shared.activateFileViewerSelecting([projectURL])
                    
                    // 2秒后重置成功状态
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        showSuccess = false
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    isGenerating = false
                    errorMessage = error.localizedDescription
                    showError = true
                    print("Error: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func createFolderStructure(node: FolderNode, at url: URL) throws {
        let folderURL = url.appendingPathComponent(node.name)
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
        
        for child in node.children {
            try createFolderStructure(node: child, at: folderURL)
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

// MARK: - Settings Button
struct SettingsButton: View {
    @Binding var showSettings: Bool
    @State private var isHovered = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                showSettings = true
            }
        }) {
            Image(systemName: "gearshape")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color(red: 0.4, green: 0.4, blue: 0.45))
                .frame(width: 28, height: 28)
                .background {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(isHovered ? Color(white: 0.95) : Color.clear)
                }
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
}

// MARK: - White Menu Style
struct WhiteMenuStyle: MenuStyle {
    func makeBody(configuration: Configuration) -> some View {
        Menu(configuration)
            .menuStyle(.borderlessButton)
            .background(Color.white)
    }
}

// MARK: - White Menu Button
struct WhiteMenuButton: View {
    let templates: [Template]
    let selectedTemplateId: UUID
    let selectedTemplateName: String
    let onSelect: (UUID) -> Void
    
    var body: some View {
        WhiteMenuButtonNS(templates: templates, selectedTemplateId: selectedTemplateId, selectedTemplateName: selectedTemplateName, onSelect: onSelect)
    }
}

// MARK: - White Menu Button (NSMenu Implementation with White Background)
struct WhiteMenuButtonNS: NSViewRepresentable {
    let templates: [Template]
    let selectedTemplateId: UUID
    let selectedTemplateName: String
    let onSelect: (UUID) -> Void
    
    func makeNSView(context: Context) -> NSButton {
        let button = NSButton()
        button.bezelStyle = .rounded
        button.isBordered = false
        button.target = context.coordinator
        button.action = #selector(Coordinator.showMenu)
        button.isEnabled = true
        button.alphaValue = 0.001 // 几乎完全透明但仍可点击
        button.wantsLayer = true
        
        return button
    }
    
    func updateNSView(_ nsView: NSButton, context: Context) {
        context.coordinator.templates = templates
        context.coordinator.selectedTemplateId = selectedTemplateId
        context.coordinator.onSelect = onSelect
        context.coordinator.button = nsView
        
        // 确保按钮可以接收事件并填充整个区域
        nsView.isEnabled = true
        nsView.target = context.coordinator
        nsView.action = #selector(Coordinator.showMenu)
        nsView.alphaValue = 0.001
        nsView.wantsLayer = true
        
        // 确保按钮填充整个可用空间
        DispatchQueue.main.async {
            if let superview = nsView.superview {
                nsView.frame = superview.bounds
                nsView.autoresizingMask = [.width, .height]
                // 确保按钮在最上层，可以接收事件
                superview.addSubview(nsView, positioned: .above, relativeTo: nil)
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject {
        var parent: WhiteMenuButtonNS
        var templates: [Template] = []
        var selectedTemplateId: UUID?
        var onSelect: (UUID) -> Void = { _ in }
        weak var button: NSButton?
        
        init(_ parent: WhiteMenuButtonNS) {
            self.parent = parent
        }
        
        @objc func showMenu(_ sender: NSButton) {
            let menu: WhiteBackgroundMenu = WhiteBackgroundMenu()
            
            // 强制使用浅色外观，确保白色背景
            menu.appearance = NSAppearance(named: .aqua)
            
            for template in templates {
                let item = NSMenuItem()
                item.target = self
                item.action = #selector(selectTemplate(_:))
                item.representedObject = template.id
                item.image = nil // 确保没有默认图标
                item.onStateImage = nil // 移除状态图标
                item.offStateImage = nil // 移除关闭状态图标
                item.mixedStateImage = nil // 移除混合状态图标
                item.title = "" // 清空标题，完全使用自定义视图
                
                // 创建自定义视图来显示菜单项
                let isSelected = template.id == selectedTemplateId
                let menuItemView = MenuItemView(
                    templateName: template.name,
                    isSelected: isSelected,
                    menuItem: item
                )
                menuItemView.frame = NSRect(x: 0, y: 0, width: 220, height: 28) // 增加宽度以容纳文本
                
                item.view = menuItemView
                item.isEnabled = true
                menu.addItem(item)
            }
            
            let location = NSPoint(x: 0, y: sender.bounds.height)
            menu.showMenu(positioning: nil as NSMenuItem?, at: location, in: sender)
        }
        
        @objc func selectTemplate(_ sender: NSMenuItem) {
            if let templateId = sender.representedObject as? UUID {
                DispatchQueue.main.async {
                    self.onSelect(templateId)
                }
            }
        }
    }
}

// MARK: - Menu Item View (with hover and selected states)
class MenuItemView: NSView {
    let templateName: String
    let isSelected: Bool
    weak var menuItem: NSMenuItem?
    private var backgroundView: NSView?
    private var titleField: NSTextField?
    private var checkmarkField: NSTextField?
    private var isHovered = false
    
    init(templateName: String, isSelected: Bool, menuItem: NSMenuItem) {
        self.templateName = templateName
        self.isSelected = isSelected
        self.menuItem = menuItem
        super.init(frame: .zero)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupView() {
        // 背景视图（用于显示灰色背景）
        let bgView = NSView()
        bgView.wantsLayer = true
        bgView.layer?.backgroundColor = NSColor.clear.cgColor
        bgView.frame = bounds
        bgView.autoresizingMask = [.width, .height]
        addSubview(bgView)
        self.backgroundView = bgView
        
        // 标题文本 - 从左边开始，覆盖系统默认的图标区域
        let titleField = NSTextField()
        titleField.stringValue = templateName
        titleField.font = NSFont.systemFont(ofSize: 13)
        titleField.textColor = .black
        titleField.isBordered = false
        titleField.isEditable = false
        titleField.backgroundColor = .clear
        titleField.frame = NSRect(x: 20, y: 0, width: 150, height: 28) // 从 x:20 开始，跳过系统图标区域
        addSubview(titleField)
        self.titleField = titleField
        
        // 如果是选中的项，添加勾选标记
        if isSelected {
            let checkmark = NSTextField()
            checkmark.stringValue = "✓"
            checkmark.font = NSFont.systemFont(ofSize: 12, weight: .medium)
            checkmark.textColor = .black
            checkmark.isBordered = false
            checkmark.isEditable = false
            checkmark.backgroundColor = .clear
            checkmark.frame = NSRect(x: 170, y: 0, width: 20, height: 28)
            checkmark.alignment = .right
            addSubview(checkmark)
            self.checkmarkField = checkmark
        }
        
        // 监听鼠标事件
        let trackingArea = NSTrackingArea(
            rect: bounds,
            options: [.activeInKeyWindow, .mouseEnteredAndExited],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(trackingArea)
        
        // 初始状态：如果是选中项，显示灰色背景
        updateBackground()
    }
    
    override func mouseEntered(with event: NSEvent) {
        super.mouseEntered(with: event)
        isHovered = true
        updateBackground()
    }
    
    override func mouseExited(with event: NSEvent) {
        super.mouseExited(with: event)
        isHovered = false
        updateBackground()
    }
    
    private func updateBackground() {
        let shouldHighlight = isHovered || isSelected
        backgroundView?.layer?.backgroundColor = shouldHighlight 
            ? NSColor(white: 0.95, alpha: 1.0).cgColor 
            : NSColor.clear.cgColor
    }
    
}

// MARK: - White Background Menu
class WhiteBackgroundMenu: NSMenu {
    override func awakeFromNib() {
        super.awakeFromNib()
        self.appearance = NSAppearance(named: .aqua)
    }
    
    func showMenu(positioning item: NSMenuItem?, at location: NSPoint, in view: NSView) {
        // 强制使用浅色外观
        self.appearance = NSAppearance(named: .aqua)
        self.popUp(positioning: item, at: location, in: view)
        
        // 尝试设置菜单窗口的背景色
        DispatchQueue.main.async {
            if let window = NSApplication.shared.windows.first(where: { $0.isVisible && $0.level == .popUpMenu }) {
                window.backgroundColor = .white
                window.isOpaque = true
            }
        }
    }
}

// MARK: - White Menu View
struct WhiteMenuView: NSViewRepresentable {
    let templates: [Template]
    let selectedTemplateId: UUID?
    let onSelect: (UUID) -> Void
    
    func makeNSView(context: Context) -> NSButton {
        let button = NSButton()
        button.bezelStyle = .rounded
        button.isBordered = false
        button.title = "选择模板"
        button.target = context.coordinator
        button.action = #selector(Coordinator.showMenu)
        return button
    }
    
    func updateNSView(_ nsView: NSButton, context: Context) {
        context.coordinator.templates = templates
        context.coordinator.selectedTemplateId = selectedTemplateId
        context.coordinator.onSelect = onSelect
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject {
        var parent: WhiteMenuView
        var templates: [Template] = []
        var selectedTemplateId: UUID?
        var onSelect: (UUID) -> Void = { _ in }
        
        init(_ parent: WhiteMenuView) {
            self.parent = parent
        }
        
        @objc func showMenu(_ sender: NSButton) {
            let menu = NSMenu()
            menu.appearance = NSAppearance(named: .aqua)
            
            for template in templates {
                let item = NSMenuItem(title: template.name, action: #selector(selectTemplate(_:)), keyEquivalent: "")
                item.target = self
                item.representedObject = template.id
                if template.id == selectedTemplateId {
                    item.state = .on
                }
                menu.addItem(item)
            }
            
            let location = NSPoint(x: 0, y: sender.bounds.height)
            menu.popUp(positioning: nil as NSMenuItem?, at: location, in: sender)
        }
        
        @objc func selectTemplate(_ sender: NSMenuItem) {
            if let templateId = sender.representedObject as? UUID {
                onSelect(templateId)
            }
        }
    }
}

// MARK: - VisualEffectView
/// macOS 磨砂玻璃效果视图
struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
