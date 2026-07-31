//
//  SettingsView.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct SettingsView: View {
    @ObservedObject var templateManager: TemplateManager
    @Binding var showSettings: Bool
    let theme: ThemeColors
    @State private var selectedTemplateId: UUID?
    @State private var editingTemplate: Template?
    @State private var showDeleteAlert: Bool = false
    @State private var templateToDelete: Template?
    @FocusState private var isTemplateNameFocused: Bool
    @State private var showImportError: Bool = false
    @State private var importErrorMessage: String = ""
    @State private var showExportError: Bool = false
    @State private var exportErrorMessage: String = ""
    @State private var showImportSuccess: Bool = false
    @FocusState private var focusedNodeId: UUID?
    @StateObject private var dragState = DragState()
    
    var body: some View {
        ZStack {
            // 背景 - Notion 风格
            theme.background
                .ignoresSafeArea()
            
            HStack(spacing: 0) {
                // 左侧栏：模板列表
                templateListSidebar
                    .frame(width: 280)
                    .background {
                        theme.cardBackground
                    }
                
                // 分隔线
                Rectangle()
                    .fill(theme.divider)
                    .frame(width: 1)
                
                // 右侧栏：结构编辑器
                structureEditor
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        theme.cardBackground
                    }
            }
        }
        .overlay(alignment: .topTrailing) {
            // 返回按钮 - Notion 风格
            CloseButton(showSettings: $showSettings, theme: theme)
                .padding(16)
        }
        .onAppear {
            if selectedTemplateId == nil, let firstTemplate = templateManager.templates.first {
                selectedTemplateId = firstTemplate.id
                editingTemplate = firstTemplate
            }
        }
        .onChange(of: selectedTemplateId) { oldValue, newValue in
            if let id = newValue, let template = templateManager.templates.first(where: { $0.id == id }) {
                editingTemplate = template
            }
        }
        .alert("删除模板", isPresented: $showDeleteAlert) {
            Button("取消", role: .cancel) { }
            Button("删除", role: .destructive) {
                if let template = templateToDelete {
                    templateManager.deleteTemplate(template)
                    if selectedTemplateId == template.id {
                        selectedTemplateId = templateManager.templates.first?.id
                    }
                }
            }
        } message: {
            Text("确定要删除模板「\(templateToDelete?.name ?? "")」吗？此操作无法撤销。")
        }
        .alert("导入错误", isPresented: $showImportError) {
            Button("确定", role: .cancel) { }
        } message: {
            Text(importErrorMessage)
        }
        .alert("导入成功", isPresented: $showImportSuccess) {
            Button("确定", role: .cancel) { }
        } message: {
            Text("模板已成功导入！")
        }
        .alert("导出错误", isPresented: $showExportError) {
            Button("确定", role: .cancel) { }
        } message: {
            Text(exportErrorMessage)
        }
    }
    
    // MARK: - Template List Sidebar - Notion 风格
    private var templateListSidebar: some View {
        VStack(spacing: 0) {
            // 标题区域 - Notion 风格
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("模板")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(theme.secondaryText)
                        .textCase(.uppercase)
                        .tracking(0.5)
                    
                    Spacer()
                    
                    HStack(spacing: 6) {
                        // 导入按钮
                        ImportExportButton(
                            icon: "square.and.arrow.down",
                            helpText: "导入模板",
                            action: importTemplates,
                            theme: theme
                        )
                        
                        // 导出按钮
                        ImportExportButton(
                            icon: "square.and.arrow.up",
                            helpText: "导出模板",
                            action: exportTemplates,
                            theme: theme
                        )
                        
                        // 新建按钮
                        ImportExportButton(
                            icon: "plus",
                            helpText: "新建模板",
                            action: createNewTemplate,
                            theme: theme
                        )
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .padding(.bottom, 12)
            
            // 模板列表 - Notion 风格
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 1) {
                    ForEach(templateManager.templates) { template in
                        TemplateRow(
                            template: template,
                            isSelected: selectedTemplateId == template.id,
                            onSelect: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    selectedTemplateId = template.id
                                }
                            },
                            onDelete: {
                                templateToDelete = template
                                showDeleteAlert = true
                            },
                            theme: theme
                        )
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
            }
        }
    }
    
    // MARK: - Structure Editor - Notion 风格
    private var structureEditor: some View {
        VStack(spacing: 0) {
            if let template = editingTemplate {
                // 模板名称编辑区域 - Notion 风格，与文件夹图标对齐
                HStack(spacing: 0) {
                    // 占位空间，与文件夹图标宽度对齐（18 + 6 spacing = 24）
                    Spacer()
                        .frame(width: 0)
                    
                    TextField("未命名模板", text: Binding(
                        get: { template.name },
                        set: { newName in
                            var updated = template
                            updated.name = newName
                            templateManager.updateTemplate(updated)
                            editingTemplate = updated
                        }
                    ))
                    .textFieldStyle(.plain)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.primaryText)
                    .focused($isTemplateNameFocused)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 4)
                    .background {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.clear)
                            .overlay {
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(
                                        isTemplateNameFocused 
                                            ? theme.inputFocusBorder
                                            : Color.clear,
                                        lineWidth: isTemplateNameFocused ? 2 : 0
                                    )
                            }
                    }
                }
                .padding(.leading, 0)
                .padding(.trailing, 20)
                .padding(.top, 40)
                .padding(.bottom, 24)
                
                // 分隔线 - 延伸到左侧边缘
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(theme.divider)
                        .frame(height: 1)
                }
                .padding(.leading, 0)
                .padding(.trailing, 20)
                
                // 树状结构编辑器 - Notion 风格
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 1) {
                        FolderNodeView(
                            node: Binding(
                                get: { template.structure },
                                set: { newStructure in
                                    var updated = template
                                    updated.structure = newStructure
                                    templateManager.updateTemplate(updated)
                                    editingTemplate = updated
                                }
                            ),
                            level: 0,
                            onDelete: nil,
                            focusedNodeId: $focusedNodeId,
                            theme: theme,
                            dragState: dragState,
                            parentNode: nil,
                            parentChildren: nil,
                            onMove: { movedNode, toNode, asChild in
                                moveNode(movedNode, to: toNode, asChild: asChild, in: template)
                            }
                        )
                    }
                    .padding(.leading, 0)
                    .padding(.trailing, 20)
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollContentBackground(.hidden)
                .contentShape(Rectangle())
                .onTapGesture {
                    // 点击空白处取消焦点
                    focusedNodeId = nil
                }
            } else {
                // 空状态 - Notion 风格
                VStack(spacing: 12) {
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 40, weight: .light))
                        .foregroundStyle(theme.secondaryText.opacity(0.4))
                    
                    Text("选择一个模板开始编辑")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(theme.secondaryText)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .offset(x: -40)
    }
    
    // MARK: - Move Node
    private func moveNode(_ node: FolderNode, to targetNode: FolderNode, asChild: Bool, in template: Template) {
        guard var editingTemplate = editingTemplate else { return }
        
        // 从原位置删除节点
        func removeNode(from structure: inout FolderNode, nodeId: UUID) -> FolderNode? {
            // 检查直接子节点
            if let index = structure.children.firstIndex(where: { $0.id == nodeId }) {
                let removed = structure.children[index]
                structure.children.remove(at: index)
                return removed
            }
            // 递归检查子节点
            for i in structure.children.indices {
                if let removed = removeNode(from: &structure.children[i], nodeId: nodeId) {
                    return removed
                }
            }
            return nil
        }
        
        // 查找目标节点的父节点
        func findParent(of targetId: UUID, in structure: FolderNode, parent: FolderNode? = nil) -> FolderNode? {
            if structure.id == targetId {
                return parent
            }
            for child in structure.children {
                if let found = findParent(of: targetId, in: child, parent: structure) {
                    return found
                }
            }
            return nil
        }
        
        // 添加到新位置
        func addNode(to structure: inout FolderNode, node: FolderNode, targetId: UUID, asChild: Bool) -> Bool {
            if structure.id == targetId {
                if asChild {
                    // 作为子节点添加
                    structure.children.append(node)
                } else {
                    // 作为同级节点添加：找到父节点，添加到父节点的 children 中
                    // 这个逻辑在外部处理
                }
                return true
            }
            // 递归查找目标节点
            for i in structure.children.indices {
                if addNode(to: &structure.children[i], node: node, targetId: targetId, asChild: asChild) {
                    return true
                }
            }
            return false
        }
        
        var updatedStructure = editingTemplate.structure
        
        // 先删除节点
        if let removedNode = removeNode(from: &updatedStructure, nodeId: node.id) {
            if asChild {
                // 作为子节点添加到目标节点
                // 如果目标节点是根节点，直接添加到根节点的 children
                if targetNode.id == updatedStructure.id {
                    updatedStructure.children.append(removedNode)
                    editingTemplate.structure = updatedStructure
                    templateManager.updateTemplate(editingTemplate)
                    self.editingTemplate = editingTemplate
                } else if addNode(to: &updatedStructure, node: removedNode, targetId: targetNode.id, asChild: true) {
                    editingTemplate.structure = updatedStructure
                    templateManager.updateTemplate(editingTemplate)
                    self.editingTemplate = editingTemplate
                }
            } else {
                // 作为同级节点添加：找到目标节点的父节点
                if let parent = findParent(of: targetNode.id, in: updatedStructure) {
                    // 找到父节点后，添加到父节点的 children 中
                    func addToParent(in structure: inout FolderNode, node: FolderNode, parentId: UUID) -> Bool {
                        if structure.id == parentId {
                            structure.children.append(node)
                            return true
                        }
                        for i in structure.children.indices {
                            if addToParent(in: &structure.children[i], node: node, parentId: parentId) {
                                return true
                            }
                        }
                        return false
                    }
                    
                    if addToParent(in: &updatedStructure, node: removedNode, parentId: parent.id) {
                        editingTemplate.structure = updatedStructure
                        templateManager.updateTemplate(editingTemplate)
                        self.editingTemplate = editingTemplate
                    }
                } else {
                    // 如果目标节点是根节点，无法作为同级添加
                    // 或者添加到根节点的 children 中
                    updatedStructure.children.append(removedNode)
                    editingTemplate.structure = updatedStructure
                    templateManager.updateTemplate(editingTemplate)
                    self.editingTemplate = editingTemplate
                }
            }
        }
    }
    
    // MARK: - Import/Export
    private func exportTemplates() {
        guard !templateManager.templates.isEmpty else {
            exportErrorMessage = "当前没有模板可导出，请先创建或导入模板。"
            showExportError = true
            return
        }
        guard let template = editingTemplate ?? currentSelectedTemplate() else {
            exportErrorMessage = "请先选择一个模板再导出。"
            showExportError = true
            return
        }
        let templateName = template.name
        
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "OneStep_\(templateName).json"
        panel.title = "导出模板"
        panel.message = "选择保存位置"
        
        panel.begin { response in
            if response == .OK, let url = panel.url {
                do {
                    let encoder = JSONEncoder()
                    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                    let data = try encoder.encode([template])
                    try data.write(to: url)
                    
                    // 显示成功提示
                    NSWorkspace.shared.activateFileViewerSelecting([url])
                } catch {
                    print("导出失败: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func currentSelectedTemplate() -> Template? {
        guard let id = selectedTemplateId else { return nil }
        return templateManager.templates.first(where: { $0.id == id })
    }
    
    private func importTemplates() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.title = "导入模板"
        panel.message = "选择要导入的模板文件"
        
        panel.begin { response in
            if response == .OK, let url = panel.url {
                do {
                    let data = try Data(contentsOf: url)
                    let decoder = JSONDecoder()
                    let importedTemplates = try decoder.decode([Template].self, from: data)
                    
                    // 导入模板，避免 ID 冲突
                    var importedCount = 0
                    for template in importedTemplates {
                        // 检查是否已存在同名模板
                        if !templateManager.templates.contains(where: { $0.name == template.name }) {
                            // 生成新的 ID 避免冲突
                            var newTemplate = template
                            newTemplate.id = UUID()
                            // 重置 isDefault，避免多个默认模板
                            newTemplate.isDefault = false
                            templateManager.addTemplate(newTemplate)
                            importedCount += 1
                        }
                    }
                    
                    if importedCount > 0 {
                        showImportSuccess = true
                    } else {
                        importErrorMessage = "没有新模板可导入，可能所有模板都已存在。"
                        showImportError = true
                    }
                } catch {
                    importErrorMessage = "导入失败：\(error.localizedDescription)"
                    showImportError = true
                }
            }
        }
    }
    
    private func createNewTemplate() {
        let newTemplate = Template(
            name: "新模板",
            structure: FolderNode(name: "Project", children: [])
        )
        templateManager.addTemplate(newTemplate)
        selectedTemplateId = newTemplate.id
        editingTemplate = newTemplate
    }
}

// MARK: - Close Button
struct CloseButton: View {
    @Binding var showSettings: Bool
    let theme: ThemeColors
    @State private var isHovered = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                showSettings = false
            }
        }) {
            Image(systemName: "xmark")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(theme.secondaryText)
                .frame(width: 28, height: 28)
                .background {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(isHovered ? theme.hoverBackground : Color.clear)
                }
        }
        .buttonStyle(.plain)
        .pointerCursor()
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
}

// MARK: - Import/Export Button
struct ImportExportButton: View {
    let icon: String
    let helpText: String
    let action: () -> Void
    let theme: ThemeColors
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(theme.secondaryText)
                .frame(width: 36, height: 36)
                .background {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isHovered ? theme.iconHoverBackground : Color.clear)
                }
        }
        .buttonStyle(.plain)
        .help(helpText)
        .pointerCursor()
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
}

// MARK: - Template Row - Notion 风格
struct TemplateRow: View {
    let template: Template
    let isSelected: Bool
    let onSelect: () -> Void
    let onDelete: () -> Void
    let theme: ThemeColors
    @State private var isHovered = false
    
    var body: some View {
        HStack(spacing: 8) {
            // 图标
            Image(systemName: "folder.fill")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(theme.secondaryText)
                .frame(width: 18)
            
            // 模板名称
            Text(template.name)
                .font(.system(size: 14, weight: isSelected ? .medium : .regular, design: .rounded))
                .foregroundStyle(isSelected ? theme.primaryText : theme.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // 删除按钮 - 仅在悬停时显示
            if isHovered {
                Button(action: onDelete) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(theme.secondaryText.opacity(0.6))
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
                .pointerCursor()
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 40)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isSelected ? theme.selectedBackground : (isHovered ? theme.hoverBackground : Color.clear))
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onSelect()
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
}

// MARK: - Folder Node View - Notion 风格
struct FolderNodeView: View {
    @Binding var node: FolderNode
    let level: Int
    var onDelete: (() -> Void)? = nil
    var focusedNodeId: FocusState<UUID?>.Binding
    let theme: ThemeColors
    var dragState: DragState?
    var parentNode: FolderNode? = nil
    var parentChildren: Binding<[FolderNode]>? = nil
    var onMove: ((FolderNode, FolderNode, Bool) -> Void)? = nil
    @State private var isHovered = false
    @State private var isDragOver = false
    @State private var isDragging = false
    @State private var isDropTargeted = false
    
    private var isFocused: Bool {
        focusedNodeId.wrappedValue == node.id
    }
    
    // 检查是否应该显示拖拽目标
    private func shouldShowDropTarget() -> Bool {
        guard let dragState = dragState,
              dragState.draggedNodeId != nil,
              dragState.draggedNodeId != node.id else {
            return false
        }
        // 传递 parentNode 以检查是否是直接父节点
        return dragState.canDrop(on: node, parentNode: parentNode)
    }
    
    // 处理拖拽结束
    private func handleDragEnd() {
        // 先重置视觉反馈
        withAnimation(.easeInOut(duration: 0.15)) {
            isDragOver = false
        }
        
        guard let dragState = dragState,
              let draggedNode = dragState.draggedNode,
              let targetNodeId = dragState.currentDropTarget,
              targetNodeId == node.id,
              dragState.canDrop(on: node, parentNode: parentNode),
              let onMove = onMove else {
            dragState?.clearDrag()
            return
        }
        
        // 执行移动
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            onMove(draggedNode, node, true)
        }
        
        // 清理拖拽状态
        dragState.clearDrag()
    }
    
    // 处理拖拽目标放置
    private func handleDropTargetDrop() {
        // 先重置视觉反馈
        withAnimation(.easeInOut(duration: 0.15)) {
            isDragOver = false
        }
        
        guard let dragState = dragState,
              let draggedNode = dragState.draggedNode,
              dragState.canDrop(on: node, parentNode: parentNode),
              let onMove = onMove else {
            // 清理拖拽状态
            dragState?.clearDrag()
            return
        }
        
        // 执行移动
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            onMove(draggedNode, node, true)
        }
        
        // 清理拖拽状态
        dragState.clearDrag()
    }
    
    // 检查是否可以接受拖拽
    private func canAcceptDrop() -> Bool {
        guard let dragState = dragState,
              dragState.draggedNodeId != nil,
              dragState.draggedNodeId != node.id else {
            return false
        }
        return dragState.canDrop(on: node, parentNode: parentNode)
    }
    
    
    
    // 缩进线视图
    private var indentLines: some View {
        HStack(spacing: 0) {
            // 在缩进线左侧添加提升到上一级的拖拽目标
            if let dragState = dragState,
               dragState.draggedNodeId != nil,
               let parentNode = parentNode,
               let onMove = onMove {
                Rectangle()
                    .fill(Color.clear)
                    .frame(width: 12)
                    .contentShape(Rectangle())
                    .onDrop(of: [.text], isTargeted: nil, perform: { providers in
                        guard let provider = providers.first,
                              let draggedNode = dragState.draggedNode,
                              draggedNode.id != node.id,
                              !isDescendant(node: node, of: draggedNode) else {
                            return false
                        }
                        
                        provider.loadItem(forTypeIdentifier: "public.text", options: nil) { data, error in
                            guard let data = data as? Data,
                                  let idString = String(data: data, encoding: .utf8),
                                  let draggedId = UUID(uuidString: idString),
                                  draggedId == dragState.draggedNodeId else {
                                return
                            }
                            
                            DispatchQueue.main.async {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    onMove(draggedNode, parentNode, false)
                                }
                                dragState.clearDrag()
                            }
                        }
                        return true
                    })
            }
            
            ForEach(0..<level, id: \.self) { _ in
                Rectangle()
                    .fill(theme.divider)
                    .frame(width: 1)
                    .padding(.leading, 24)
            }
        }
    }
    
    // 操作按钮组
    private var actionButtons: some View {
        HStack(spacing: 2) {
            // 添加子节点按钮
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    let newChild = FolderNode(name: "新文件夹", children: [])
                    node.children.append(newChild)
                }
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(theme.secondaryText.opacity(0.7))
                    .frame(width: 18, height: 18)
                    .background {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(theme.selectedBackground)
                    }
            }
            .buttonStyle(.plain)
            .pointerCursor()
            
            // 删除按钮
            if let onDelete = onDelete {
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        onDelete()
                    }
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(theme.secondaryText.opacity(0.7))
                        .frame(width: 18, height: 18)
                        .background {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(theme.selectedBackground)
                        }
                }
                .buttonStyle(.plain)
                .pointerCursor()
            }
        }
    }
    
    // 处理拖拽进入
    private func handleDragEnter() {
        guard let dragState = dragState else { return }
        withAnimation(.easeInOut(duration: 0.15)) {
            isDragOver = true
        }
        dragState.setDropTarget(node.id)
    }
    
    // 处理拖拽退出
    private func handleDragExit() {
        withAnimation(.easeInOut(duration: 0.15)) {
            isDragOver = false
        }
        dragState?.setDropTarget(nil)
    }
    
    // 检查 node 是否是 ancestor 的后代
    private func isDescendant(node: FolderNode, of ancestor: FolderNode) -> Bool {
        if ancestor.children.contains(where: { $0.id == node.id }) {
            return true
        }
        for child in ancestor.children {
            if isDescendant(node: node, of: child) {
                return true
            }
        }
        return false
    }
    
    
    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            // 主节点 - Notion 风格
            HStack(spacing: 6) {
                // 缩进和提升到上一级的拖拽区域
                if level > 0 {
                    indentLines
                } else {
                    // 根节点时，添加负偏移使其更靠近左侧
                    Spacer()
                        .frame(width: 0)
                }
                    
                    // 文件夹图标和名称 - 可拖拽区域
                    HStack(spacing: 6) {
                        // 文件夹图标 - 拖拽时显示打开状态，悬停时轻微放大
                        Image(systemName: isDragOver ? "folder.badge.plus" : "folder.fill")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(isDragOver ? theme.inputFocusBorder : theme.secondaryText)
                            .frame(width: 18)
                            .scaleEffect(isHovered ? 1.08 : 1.0)
                            .animation(.easeInOut(duration: 0.15), value: isHovered)
                            .animation(.easeInOut(duration: 0.2), value: isDragOver)
                        
                        // 名称输入框 - Notion 风格
                        TextField("文件夹名称", text: Binding(
                            get: { node.name },
                            set: { newName in
                                node.name = newName
                            }
                        ))
                        .textFieldStyle(.plain)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(theme.primaryText)
                        .focused(focusedNodeId, equals: node.id)
                        .padding(.horizontal, isFocused ? 6 : 4)
                        .padding(.vertical, isFocused ? 4 : 3)
                        .background {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(isFocused ? theme.inputBackground : (isHovered ? theme.hoverBackground : Color.clear))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(
                                            isFocused 
                                                ? theme.inputFocusBorder
                                                : Color.clear,
                                            lineWidth: isFocused ? 2 : 0
                                        )
                                }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .onTapGesture {
                            // 点击文本字段时设置焦点
                            focusedNodeId.wrappedValue = node.id
                        }
                    }
                    .onDrag {
                        // 在图标和名称区域启用拖拽
                        guard let dragState = dragState else {
                            let provider = NSItemProvider()
                            provider.registerDataRepresentation(forTypeIdentifier: "public.text", visibility: .all) { completion in
                                completion(Data(), nil)
                                return nil
                            }
                            return provider
                        }
                        
                        // 开始拖拽
                        if dragState.draggedNodeId != node.id {
                            if dragState.draggedNodeId != nil {
                                dragState.clearDrag()
                            }
                            dragState.startDrag(node: node)
                        }
                        
                        // 返回 NSItemProvider
                        let nodeIdString = node.id.uuidString
                        let provider = NSItemProvider()
                        provider.registerDataRepresentation(forTypeIdentifier: "public.text", visibility: .all) { completion in
                            let data = nodeIdString.data(using: .utf8)!
                            completion(data, nil)
                            return nil
                        }
                        return provider
                    }
                    
                    // 操作按钮组 - 仅在悬停时显示
                    if isHovered {
                        actionButtons
                            .transition(.opacity)
                    }
                }
            .padding(.leading, 0)
            .padding(.trailing, 0)
            .padding(.vertical, 4)
            .background {
                RoundedRectangle(cornerRadius: 3)
                    .fill(isHovered ? theme.hoverBackground : (isDragOver ? theme.inputFocusBorder.opacity(0.15) : Color.clear))
                    .overlay {
                        if isDragOver {
                            RoundedRectangle(cornerRadius: 3)
                                .stroke(theme.inputFocusBorder, lineWidth: 2)
                                .animation(.easeInOut(duration: 0.2), value: isDragOver)
                        }
                    }
            }
            .contentShape(Rectangle())
            .offset(x: 0)
            .onDrop(of: [.text], isTargeted: $isDropTargeted, perform: { providers in
                guard let dragState = dragState,
                      let draggedNodeId = dragState.draggedNodeId,
                      draggedNodeId != node.id,
                      dragState.canDrop(on: node, parentNode: parentNode),
                      let onMove = onMove,
                      let draggedNode = dragState.draggedNode else {
                    dragState?.clearDrag()
                    return false
                }
                
                // 直接使用 dragState 中已存储的数据，不等待 provider 加载
                // 这样可以避免异步问题，并且数据已经在 onDrag 时设置好了
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    onMove(draggedNode, node, true)
                }
                dragState.clearDrag()
                return true
            })
            .onChange(of: isDropTargeted) { oldValue, newValue in
                if newValue {
                    if canAcceptDrop() {
                        if !isDragOver {
                            handleDragEnter()
                        }
                    } else {
                        if isDragOver {
                            handleDragExit()
                        }
                    }
                } else {
                    if isDragOver {
                        handleDragExit()
                    }
                }
            }
            .onHover { hovering in
                withAnimation(.easeInOut(duration: 0.15)) {
                    isHovered = hovering
                }
            }
            
            // 子节点 - 缩进显示
            if !node.children.isEmpty {
                VStack(alignment: .leading, spacing: 1) {
                    ForEach(Array(node.children.enumerated()), id: \.element.id) { index, child in
                        FolderNodeView(
                            node: Binding(
                                get: { node.children[index] },
                                set: { newChild in
                                    node.children[index] = newChild
                                }
                            ),
                            level: level + 1,
                            onDelete: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    var updatedChildren = node.children
                                    updatedChildren.remove(at: index)
                                    node.children = updatedChildren
                                }
                            },
                            focusedNodeId: focusedNodeId,
                            theme: theme,
                            dragState: dragState,
                            parentNode: node,
                            parentChildren: Binding(
                                get: { node.children },
                                set: { newChildren in
                                    node.children = newChildren
                                }
                            ),
                            onMove: onMove ?? nil
                        )
                        .transition(.asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .move(edge: .top).combined(with: .opacity)
                        ))
                    }
                }
                .padding(.leading, level == 0 ? 0 : 24)
            }
        }
    }
}
