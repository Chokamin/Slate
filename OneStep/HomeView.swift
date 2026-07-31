//
//  HomeView.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import AppKit

struct HomeView: View {
    @ObservedObject var templateManager: TemplateManager
    let theme: ThemeColors
    @Binding var selectedSection: SidebarSection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var projectName: String = ""
    @State private var selectedPath: String = ""
    @State private var selectedTemplateId: UUID?
    @State private var isGenerating: Bool = false
    @State private var showSuccess: Bool = false
    @State private var errorMessage: String = ""
    @State private var showError: Bool = false
    @State private var isTemplatePickerPresented: Bool = false
    @State private var hoveredTemplateId: UUID?
    @FocusState private var isProjectNameFocused: Bool

    private var canGenerate: Bool {
        !isGenerating
            && !projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !selectedPath.isEmpty
            && selectedTemplateId != nil
    }
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                pageHeader
                creationPanel
            }
            .padding(.horizontal, 34)
            .padding(.vertical, 30)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background(theme.background)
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

    private var pageHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Text("ONESTEP")
                    .fontWeight(.black)
                    .foregroundStyle(theme.accentCoral)
                Text("/ 新建项目")
                    .foregroundStyle(theme.secondaryText)
            }
            .font(.system(size: 11, weight: .semibold, design: .rounded))

            Text("让项目从正确的结构开始")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(theme.primaryText)

            Text("一步创建项目目录，按模板生成完整结构。")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(theme.secondaryText)
        }
    }

    private var creationPanel: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("项目设置")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.primaryText)
                    Text("完成以下三项设置即可创建项目。")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(theme.secondaryText)
                }

                settingDivider

                settingRow(
                    icon: "textformat",
                    tint: theme.accentYellow,
                    title: "项目名称",
                    description: "将作为项目根目录名称"
                ) {
                    TextField("例如：2026 品牌短片", text: $projectName)
                        .textFieldStyle(.plain)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(theme.primaryText)
                        .focused($isProjectNameFocused)
                        .padding(.horizontal, 14)
                        .frame(height: 44)
                        .background {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(theme.inputBackground)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(
                                            isProjectNameFocused ? theme.inputFocusBorder : theme.inputBorder,
                                            lineWidth: isProjectNameFocused ? 2 : 1.2
                                        )
                                }
                        }
                        .accessibilityLabel("项目名称")
                }

                settingDivider

                settingRow(
                    icon: "folder.fill",
                    tint: theme.accentCoral,
                    title: "保存位置",
                    description: "选择新项目的上级文件夹"
                ) {
                    Button(action: selectFolder) {
                        HStack(spacing: 10) {
                            Text(selectedPath.isEmpty ? "选择项目保存位置" : selectedPath)
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundStyle(selectedPath.isEmpty ? theme.secondaryText : theme.primaryText)
                                .lineLimit(1)
                                .truncationMode(.middle)

                            Spacer(minLength: 8)

                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(theme.accentCoral)
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 44)
                        .background {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(theme.inputBackground)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(theme.inputBorder, lineWidth: 1.2)
                                }
                        }
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                    .accessibilityHint("打开文件夹选择器")
                }

                settingDivider

                settingRow(
                    icon: "square.stack.3d.up.fill",
                    tint: theme.accentLavender,
                    title: "项目模板",
                    description: "决定要生成的目录结构"
                ) {
                    VStack(alignment: .leading, spacing: 9) {
                        templatePickerButton

                        if let template = selectedTemplate {
                            HStack(spacing: 6) {
                                Text("\(template.structure.children.count) 个顶层目录")
                                Circle().frame(width: 3, height: 3)
                                Text("共 \(totalFolderCount(in: template.structure)) 个目录")
                            }
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .foregroundStyle(theme.secondaryText)
                        }
                    }
                }
            }
            .padding(24)

            settingDivider

            HStack(spacing: 12) {
                Button {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.82)) {
                        selectedSection = .templates
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "slider.horizontal.3")
                        Text(templateManager.templates.isEmpty ? "新建模板" : "管理模板")
                        Text("\(templateManager.templates.count)")
                            .opacity(0.52)
                    }
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.primaryText)
                    .padding(.horizontal, 14)
                    .frame(height: 44)
                    .background {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(theme.inputBorder, lineWidth: 1.2)
                    }
                }
                .buttonStyle(.plain)
                .pointerCursor()

                Spacer()

                generateButton
                    .frame(width: 240)
            }
            .padding(18)
            .background(theme.background.opacity(0.7))
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.cardBackground)
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(theme.border, lineWidth: 1.5)
                }
        }
    }

    private var templatePickerButton: some View {
        Button {
            withAnimation(reduceMotion ? nil : .spring(response: 0.24, dampingFraction: 0.86)) {
                isTemplatePickerPresented.toggle()
            }
        } label: {
            HStack(spacing: 8) {
                Text(selectedTemplate?.name ?? "选择模板")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(theme.primaryText)
                    .lineLimit(1)
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(theme.secondaryText)
                    .rotationEffect(.degrees(isTemplatePickerPresented ? 180 : 0))
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(theme.inputBackground)
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(theme.inputBorder, lineWidth: 1.2)
                    }
            }
        }
        .buttonStyle(.plain)
        .pointerCursor()
        .accessibilityLabel("项目模板")
        .accessibilityValue(selectedTemplate?.name ?? "未选择")
        .accessibilityHint("打开模板选择菜单")
        .popover(isPresented: $isTemplatePickerPresented, arrowEdge: .top) {
            templatePickerPopover
        }
    }

    private func settingRow<Content: View>(
        icon: String,
        tint: Color,
        title: String,
        description: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(alignment: .top, spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color(red: 40/255.0, green: 40/255.0, blue: 36/255.0))
                .frame(width: 40, height: 40)
                .background {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(tint)
                }

            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.primaryText)
                    Text(description)
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(theme.secondaryText)
                }

                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var settingDivider: some View {
        Rectangle()
            .fill(theme.divider)
            .frame(height: 1)
    }

    private var generateButton: some View {
        Button(action: generateFolders) {
            HStack(spacing: 9) {
                if isGenerating {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.white)
                } else {
                    Image(systemName: showSuccess ? "checkmark" : "sparkles")
                        .font(.system(size: 13, weight: .bold))
                }

                Text(isGenerating ? "生成中…" : showSuccess ? "生成成功" : "生成文件夹结构")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
            }
            .foregroundStyle(canGenerate || showSuccess ? Color.white : theme.secondaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(canGenerate || showSuccess ? theme.accentCoral : theme.divider.opacity(0.78))
            }
        }
        .buttonStyle(.plain)
        .disabled(!canGenerate)
        .pointerCursor()
        .accessibilityHint("根据当前项目名称、保存位置和模板创建文件夹")
    }

    private var templatePickerPopover: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("选择项目模板")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(theme.secondaryText)
                .padding(.horizontal, 8)
                .padding(.top, 3)

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 4) {
                    ForEach(templateManager.templates) { template in
                        let isSelected = selectedTemplateId == template.id
                        let isHovered = hoveredTemplateId == template.id

                        Button {
                            selectedTemplateId = template.id
                            isTemplatePickerPresented = false
                        } label: {
                            HStack(spacing: 9) {
                                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(isSelected ? Color.white : theme.accentCoral)

                                Text(template.name)
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                    .lineLimit(1)

                                Spacer(minLength: 8)

                                Text("\(totalFolderCount(in: template.structure))")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .opacity(0.62)
                            }
                            .foregroundStyle(isSelected ? Color.white : theme.primaryText)
                            .padding(.horizontal, 10)
                            .frame(height: 38)
                            .background {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(
                                        isSelected
                                            ? theme.accentCoral
                                            : (isHovered ? theme.accentLavender.opacity(0.42) : Color.clear)
                                    )
                            }
                        }
                        .buttonStyle(.plain)
                        .pointerCursor()
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                        .onHover { hovering in
                            hoveredTemplateId = hovering ? template.id : nil
                        }
                    }
                }
            }
            .frame(maxHeight: 210)
        }
        .padding(8)
        .frame(width: 240)
        .background(theme.cardBackground)
        .presentationBackground(theme.cardBackground)
        .onDisappear {
            hoveredTemplateId = nil
        }
    }

    private func totalFolderCount(in node: FolderNode) -> Int {
        node.children.count + node.children.reduce(0) { $0 + totalFolderCount(in: $1) }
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
                    throw NSError(domain: "OneStepError", code: 1, userInfo: [NSLocalizedDescriptionKey: "无法创建项目文件夹"])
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
    
}
