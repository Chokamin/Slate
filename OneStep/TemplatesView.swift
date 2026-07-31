//
//  TemplatesView.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct TemplatesView: View {
    @ObservedObject var templateManager: TemplateManager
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
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 5) {
                Text("BLUEPRINTS")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(theme.accentCoral)

                Text("模板工作台")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.primaryText)

                Text("组织、导入并调整每一种项目目录结构。")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(theme.secondaryText)
            }

            HStack(spacing: 0) {
                templateListSidebar
                    .frame(width: 250)

                Rectangle()
                    .fill(theme.divider)
                    .frame(width: 1)

                structureEditor
                    .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(theme.cardBackground)
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(theme.border, lineWidth: 1.5)
                    }
                }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .padding(28)
        .background(theme.background)
        .onAppear {
            if selectedTemplateId == nil, let firstTemplate = templateManager.templates.first {
                selectedTemplateId = firstTemplate.id
                editingTemplate = firstTemplate
            }
        }
        .onChange(of: selectedTemplateId) { oldValue, newValue in
            if let id = newValue, let template = templateManager.templates.first(where: { $0.id == id }) {
                editingTemplate = template
            } else if newValue == nil {
                editingTemplate = nil
            }
        }
        .onChange(of: templateManager.templates) { _, templates in
            if templates.isEmpty {
                selectedTemplateId = nil
                editingTemplate = nil
            } else if let id = selectedTemplateId,
                      let template = templates.first(where: { $0.id == id }) {
                editingTemplate = template
            } else if let first = templates.first {
                selectedTemplateId = first.id
                editingTemplate = first
            }
        }
        .alert("删除模板", isPresented: $showDeleteAlert) {
            Button("取消", role: .cancel) { }
            Button("删除", role: .destructive) {
                if let template = templateToDelete {
                    templateManager.deleteTemplate(template)
                    if templateManager.templates.isEmpty {
                        selectedTemplateId = nil
                        editingTemplate = nil
                    } else if selectedTemplateId == template.id {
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
                    Text("模板库")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.primaryText)
                    
                    Spacer()
                    
                    // 操作按钮组
                    HStack(spacing: 4) {
                        ImportExportButton(
                            icon: "square.and.arrow.down",
                            helpText: "导入模板",
                            action: importTemplates,
                            theme: theme
                        )
                        
                        ImportExportButton(
                            icon: "square.and.arrow.up",
                            helpText: "导出模板",
                            action: exportTemplates,
                            theme: theme
                        )
                        
                        ImportExportButton(
                            icon: "plus",
                            helpText: "新建模板",
                            action: {
                                let newTemplate = Template(name: "新模板", structure: FolderNode(name: "根目录", children: []))
                                templateManager.addTemplate(newTemplate)
                                selectedTemplateId = newTemplate.id
                            },
                            theme: theme
                        )
                    }
                }
            }
            .padding(.leading, 24)
            .padding(.trailing, 16)
            .padding(.vertical, 20)
            
            // 分隔线
            Rectangle()
                .fill(theme.divider)
                .frame(height: 1)
            
            // 模板列表
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 2) {
                    ForEach(templateManager.templates) { template in
                        TemplateRow(
                            template: template,
                            isSelected: selectedTemplateId == template.id,
                            onSelect: {
                                selectedTemplateId = template.id
                            },
                            onDelete: {
                                templateToDelete = template
                                showDeleteAlert = true
                            },
                            theme: theme
                        )
                    }
                }
                .padding(.leading, 16)
                .padding(.trailing, 8)
                .padding(.vertical, 8)
            }
        }
    }
    
    // MARK: - Structure Editor - Notion 风格
    private var structureEditor: some View {
        VStack(spacing: 0) {
            if let template = editingTemplate {
                // 模板名称编辑
                VStack(alignment: .leading, spacing: 8) {
                    TextField("模板名称", text: Binding(
                        get: { template.name },
                        set: { newName in
                            var updated = template
                            updated.name = newName
                            templateManager.updateTemplate(updated)
                            editingTemplate = updated
                        }
                    ))
                    .textFieldStyle(.plain)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.primaryText)
                    .focused($isTemplateNameFocused)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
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
                .padding(.leading, 40)
                .padding(.trailing, 40)
                .padding(.top, 40)
                .padding(.bottom, 24)
                
                // 分隔线
                Rectangle()
                    .fill(theme.divider)
                    .frame(height: 1)
                    .padding(.leading, 40)
                    .padding(.trailing, 40)
                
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
                    .padding(.leading, 40)
                    .padding(.trailing, 40)
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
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
        .contentShape(Rectangle())
        .onTapGesture {
            // 点击空白处取消模板名称的焦点
            isTemplateNameFocused = false
        }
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
        guard let id = selectedTemplateId,
              let template = templateManager.templates.first(where: { $0.id == id }) else {
            exportErrorMessage = "请先选择一个模板再导出。"
            showExportError = true
            return
        }
        
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "OneStep_\(template.name).json"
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
                    
                    // 导入模板
                    for template in importedTemplates {
                        var newTemplate = template
                        newTemplate.id = UUID() // 生成新 ID
                        templateManager.addTemplate(newTemplate)
                    }
                    
                    showImportSuccess = true
                } catch {
                    importErrorMessage = "导入失败：\(error.localizedDescription)"
                    showImportError = true
                }
            }
        }
    }
    
}
