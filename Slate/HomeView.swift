//
//  HomeView.swift
//  Slate
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct HomeView: View {
    @ObservedObject var templateManager: TemplateManager
    let theme: ThemeColors
    @Binding var selectedSection: SidebarSection
    @Environment(\.colorScheme) private var colorScheme
    @State private var projectName: String = ""
    @State private var selectedPath: String = ""
    @State private var selectedTemplateId: UUID?
    @State private var isGenerating: Bool = false
    @State private var showSuccess: Bool = false
    @State private var errorMessage: String = ""
    @State private var showError: Bool = false
    @FocusState private var isProjectNameFocused: Bool
    @State private var isFolderButtonHovered: Bool = false
    @State private var isAddTemplateHovered: Bool = false
    
    private var arrowColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.85) : Color(red: 0.4, green: 0.4, blue: 0.45)
    }
    
    private var menuAppearanceID: String {
        colorScheme == .dark ? "homeMenuDark" : "homeMenuLight"
    }
    
    var body: some View {
        GeometryReader { geometry in
            let horizontalPadding = responsivePadding(for: geometry.size.width)
            
            ZStack {
                // 背景
                theme.background
                    .ignoresSafeArea()
                
                // 主内容区域 - 圆角矩形容器，填满整个区域
                VStack(alignment: .leading, spacing: 32) {
                    // 标题 - Notion 风格
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Slate")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundStyle(theme.primaryText)
                        
                        Text("快速创建项目文件夹结构")
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundStyle(theme.secondaryText)
                    }
                    
                    // 表单区域
                    VStack(alignment: .leading, spacing: 24) {
                        // 项目名称输入框 - Notion 风格
                        VStack(alignment: .leading, spacing: 6) {
                            Text("项目名称")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(theme.secondaryText)
                                .textCase(.uppercase)
                                .tracking(0.5)
                            
                            TextField("输入项目名称", text: $projectName)
                                .textFieldStyle(.plain)
                                .font(.system(size: 14, weight: .regular, design: .rounded))
                                .foregroundStyle(theme.primaryText)
                                .focused($isProjectNameFocused)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(theme.inputBackground)
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(
                                                    isProjectNameFocused 
                                                        ? theme.inputFocusBorder
                                                        : theme.inputBorder,
                                                    lineWidth: isProjectNameFocused ? 2 : 1
                                                )
                                        }
                                }
                        }
                        
                        // 路径选择器 - Notion 风格
                        VStack(alignment: .leading, spacing: 6) {
                            Text("保存路径")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(theme.secondaryText)
                                .textCase(.uppercase)
                                .tracking(0.5)
                            
                            HStack(spacing: 8) {
                                Text(selectedPath.isEmpty ? "未选择路径" : selectedPath)
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundStyle(selectedPath.isEmpty ? theme.secondaryText : theme.primaryText)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                // 选择文件夹按钮 - Notion 风格
                                Button(action: { selectFolder() }) {
                                    Image(systemName: "folder.fill")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(theme.secondaryText)
                                        .frame(width: 24, height: 24)
                                        .background {
                                            RoundedRectangle(cornerRadius: 3)
                                                .fill(isFolderButtonHovered ? theme.iconHoverBackground : Color.clear)
                                        }
                                }
                                .buttonStyle(.plain)
                                .help("选择文件夹")
                                .pointerCursor()
                                .onHover { hovering in
                                    isFolderButtonHovered = hovering
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(theme.inputBackground)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(theme.inputBorder, lineWidth: 1)
                                    }
                            }
                        }
                        
                        // 模板选择器 - Notion 风格
                        HStack(alignment: .bottom, spacing: 12) {
                            Text("项目模板")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(theme.secondaryText)
                                .textCase(.uppercase)
                                .tracking(0.5)
                                .frame(width: 80, alignment: .leading)
                                .padding(.bottom, 6)
                            
                            if !templateManager.templates.isEmpty {
                                Menu {
                                    ForEach(templateManager.templates) { template in
                                        Button(action: {
                                            selectedTemplateId = template.id
                                        }) {
                                            HStack {
                                                Text(template.name)
                                                    .foregroundStyle(theme.primaryText)
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                
                                                Spacer()
                                                
                                                if selectedTemplateId == template.id {
                                                    Image(systemName: "checkmark")
                                                        .font(.system(size: 12, weight: .medium))
                                                        .foregroundStyle(theme.primaryText)
                                                }
                                            }
                                        }
                                        .buttonStyle(.plain)
                                    }
                                } label: {
                                    HStack(spacing: 8) {
                                        Text(selectedTemplate?.name ?? "选择模板")
                                            .font(.system(size: 14, weight: .regular, design: .rounded))
                                            .foregroundStyle(theme.primaryText)
                                        
                                        Spacer()
                                        
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundStyle(arrowColor)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background {
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(theme.inputBackground)
                                            .overlay {
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(theme.inputBorder, lineWidth: 1)
                                            }
                                    }
                                }
                                .buttonStyle(.plain)
                                .menuStyle(.borderlessButton)
                                .menuIndicator(.hidden)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .id(menuAppearanceID)
                                .pointerCursor()
                            } else {
                                Button(action: {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        selectedSection = .templates
                                    }
                                }) {
                                    Text("新增模板")
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundStyle(theme.primaryText)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                }
                                .background {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(isAddTemplateHovered ? theme.iconHoverBackground : theme.inputBackground)
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(theme.inputBorder, lineWidth: 1)
                                        }
                                }
                                .buttonStyle(.plain)
                                .pointerCursor()
                                .onHover { hovering in
                                    isAddTemplateHovered = hovering
                                }
                                .frame(maxWidth: .infinity, alignment: .trailing)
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
                                .foregroundStyle(theme.buttonText)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 8)
                                .background {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(theme.buttonBackground)
                                }
                            }
                            .buttonStyle(.plain)
                            .pointerCursor()
                            .disabled(isGenerating || projectName.isEmpty || selectedPath.isEmpty || selectedTemplateId == nil)
                            .opacity((isGenerating || projectName.isEmpty || selectedPath.isEmpty || selectedTemplateId == nil) ? 0.5 : 1.0)
                            Spacer()
                        }
                    }
                }
                .frame(maxWidth: 500)
                .padding(.leading, 80)
                .padding(.trailing, 48)
                .padding(.vertical, 60)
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
                .alert("错误", isPresented: $showError) {
                    Button("确定", role: .cancel) { }
                } message: {
                    Text(errorMessage)
                }
                .onAppear {
                    DispatchQueue.main.async {
                        setupInitialState()
                        if projectName.isEmpty {
                            let dateFormatter = DateFormatter()
                            dateFormatter.dateFormat = "yyyy-MM-dd_"
                            projectName = dateFormatter.string(from: Date())
                        }
                    }
                }
            }
        }
    }
    
    // 计算属性：当前选中的模板
    private var selectedTemplate: Template? {
        guard let templateId = selectedTemplateId else { return nil }
        return templateManager.templates.first { $0.id == templateId }
    }
    
    private func setupInitialState() {
        selectedPath = templateManager.lastUsedPath
        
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
        panel.title = "选择保存位置"
        panel.message = "选择要创建文件夹结构的目录"
        
        if !templateManager.lastUsedPath.isEmpty {
            panel.directoryURL = URL(fileURLWithPath: templateManager.lastUsedPath)
        }
        
        panel.begin { response in
            if response == .OK, let url = panel.url {
                selectedPath = url.path
                templateManager.saveLastUsedPath(url.path)
                
                // 保存 Security-Scoped Bookmark
                // 需要先访问资源才能创建有效的 bookmark
                let accessing = url.startAccessingSecurityScopedResource()
                defer {
                    if accessing {
                        url.stopAccessingSecurityScopedResource()
                    }
                }
                
                if let bookmarkData = try? url.bookmarkData(
                    options: [.withSecurityScope],
                    includingResourceValuesForKeys: nil,
                    relativeTo: nil
                ) {
                    templateManager.savePathBookmark(bookmarkData, path: url.path)
                }
            }
        }
    }
    
    // MARK: - Generate Folders
    private func generateFolders() {
        guard let templateId = selectedTemplateId,
              let template = templateManager.templates.first(where: { $0.id == templateId }),
              !projectName.isEmpty,
              !selectedPath.isEmpty else {
            return
        }
        
        isGenerating = true
        showSuccess = false
        
        // 保存最后使用的模板
        templateManager.saveLastUsedTemplate(templateId)
        
        // 在主线程中先获取 URL 和访问权限
        guard let baseURL = templateManager.getPathURL() else {
            errorMessage = "无法访问保存路径，请重新选择路径"
            showError = true
            isGenerating = false
            return
        }
        
        // 在主线程中开始访问 Security-Scoped Resource
        guard baseURL.startAccessingSecurityScopedResource() else {
            errorMessage = "无法访问保存路径，请重新选择路径"
            showError = true
            isGenerating = false
            return
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            defer {
                baseURL.stopAccessingSecurityScopedResource()
            }
            
            do {
                
                // 创建项目文件夹
                let projectURL = baseURL.appendingPathComponent(projectName)
                
                // 检查是否已存在
                if FileManager.default.fileExists(atPath: projectURL.path) {
                    DispatchQueue.main.async {
                        self.errorMessage = "文件夹已存在：\(projectName)"
                        self.showError = true
                        self.isGenerating = false
                    }
                    return
                }
                
                // 先创建项目根文件夹
                try FileManager.default.createDirectory(at: projectURL, withIntermediateDirectories: true)
                
                // 验证文件夹是否成功创建
                guard FileManager.default.fileExists(atPath: projectURL.path) else {
                    throw NSError(domain: "SlateError", code: 1, userInfo: [NSLocalizedDescriptionKey: "无法创建项目文件夹"])
                }
                
                // 创建文件夹结构（跳过根节点，直接创建子节点）
                for child in template.structure.children {
                    try createFolderStructure(node: child, at: projectURL)
                }
                
                // 验证至少创建了一些文件夹
                let contents = try FileManager.default.contentsOfDirectory(atPath: projectURL.path)
                print("成功创建文件夹，包含 \(contents.count) 个子项")
                
                // 打开 Finder 并选中创建的文件夹
                DispatchQueue.main.async {
                    self.isGenerating = false
                    self.showSuccess = true
                    
                    // 延迟打开 Finder，让用户看到成功状态
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        NSWorkspace.shared.activateFileViewerSelecting([projectURL])
                        self.showSuccess = false
                    }
                }
            } catch {
                print("创建文件夹失败: \(error)")
                DispatchQueue.main.async {
                    self.errorMessage = "创建文件夹失败：\(error.localizedDescription)\n错误详情：\(error)"
                    self.showError = true
                    self.isGenerating = false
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
    
    private func responsivePadding(for width: CGFloat) -> CGFloat {
        let targetWidth: CGFloat = 960
        let minPadding: CGFloat = 12
        let extra = (width - targetWidth) / 2
        return max(minPadding, extra)
    }
}

