import Foundation
import Combine

// MARK: - Folder Node
struct FolderNode: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var children: [FolderNode]
    
    init(id: UUID = UUID(), name: String, children: [FolderNode] = []) {
        self.id = id
        self.name = name
        self.children = children
    }
}

// MARK: - Template Model
struct Template: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var structure: FolderNode
    var isDefault: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        structure: FolderNode,
        isDefault: Bool = false
    ) {
        self.id = id
        self.name = name
        self.structure = structure
        self.isDefault = isDefault
    }
}

// MARK: - Template Manager
final class TemplateManager: ObservableObject {
    @Published var templates: [Template] {
        didSet { persistTemplates() }
    }
    @Published var lastUsedPath: String {
        didSet { UserDefaults.standard.set(lastUsedPath, forKey: Self.lastUsedPathKey) }
    }
    @Published var lastUsedTemplateId: UUID? {
        didSet {
            let key = Self.lastTemplateKey
            if let id = lastUsedTemplateId {
                UserDefaults.standard.set(id.uuidString, forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
    }
    
    private var pathBookmarkData: Data? {
        didSet {
            UserDefaults.standard.set(pathBookmarkData, forKey: Self.bookmarkKey)
        }
    }
    
    // MARK: - Init
    init() {
        let defaults = UserDefaults.standard
        
        if let data = defaults.data(forKey: Self.templatesKey),
           let decoded = try? JSONDecoder().decode([Template].self, from: data) {
            self.templates = decoded
        } else {
            self.templates = Self.fallbackTemplates
        }
        
        self.lastUsedPath = defaults.string(forKey: Self.lastUsedPathKey) ?? ""
        
        if let idString = defaults.string(forKey: Self.lastTemplateKey),
           let uuid = UUID(uuidString: idString) {
            self.lastUsedTemplateId = uuid
        } else {
            self.lastUsedTemplateId = templates.first(where: { $0.isDefault })?.id
        }
        
        self.pathBookmarkData = defaults.data(forKey: Self.bookmarkKey)
    }
    
    // MARK: - CRUD
    func addTemplate(_ template: Template) {
        let newTemplate = template
        if newTemplate.isDefault {
            clearDefaultFlag()
        }
        templates.append(newTemplate)
    }
    
    func updateTemplate(_ template: Template) {
        guard let index = templates.firstIndex(where: { $0.id == template.id }) else { return }
        let updatedTemplate = template
        if updatedTemplate.isDefault {
            clearDefaultFlag(except: updatedTemplate.id)
        }
        templates[index] = updatedTemplate
    }
    
    func deleteTemplate(_ template: Template) {
        templates.removeAll { $0.id == template.id }
        if lastUsedTemplateId == template.id {
            lastUsedTemplateId = templates.first?.id
        }
    }
    
    func getDefaultTemplate() -> Template? {
        templates.first { $0.isDefault }
    }
    
    // MARK: - Persistence Helpers
    func saveLastUsedPath(_ path: String) {
        lastUsedPath = path
    }
    
    func saveLastUsedTemplate(_ templateId: UUID) {
        lastUsedTemplateId = templateId
    }
    
    func savePathBookmark(_ data: Data, path: String) {
        pathBookmarkData = data
        lastUsedPath = path
    }
    
    func getPathURL() -> URL? {
        if let bookmark = pathBookmarkData {
            var isStale = false
            if let url = try? URL(
                resolvingBookmarkData: bookmark,
                options: [.withSecurityScope],
                relativeTo: nil,
                bookmarkDataIsStale: &isStale
            ) {
                if isStale {
                    pathBookmarkData = nil
                } else {
                    return url
                }
            }
        }
        
        guard !lastUsedPath.isEmpty else { return nil }
        return URL(fileURLWithPath: lastUsedPath)
    }
    
    // MARK: - Private
    private func persistTemplates() {
        if let data = try? JSONEncoder().encode(templates) {
            UserDefaults.standard.set(data, forKey: Self.templatesKey)
        }
    }
    
    // 恢复为初始默认模板（纪录片）
    func resetToDefaultTemplates() {
        templates = Self.fallbackTemplates
        lastUsedTemplateId = templates.first?.id
    }
    
    private func clearDefaultFlag(except id: UUID? = nil) {
        templates = templates.map { template in
            var mutableTemplate = template
            if template.id != id {
                mutableTemplate.isDefault = false
            }
            return mutableTemplate
        }
    }
    
    private static var fallbackTemplates: [Template] {
        let templateStructure = FolderNode(
            name: "根目录",
            children: [
                FolderNode(name: "1.工程文件"),
                FolderNode(
                    name: "2.原始素材",
                    children: [
                        FolderNode(name: "图片"),
                        FolderNode(name: "音频"),
                        FolderNode(name: "原视频")
                    ]
                ),
                FolderNode(
                    name: "3.素材",
                    children: [
                        FolderNode(name: "视频"),
                        FolderNode(name: "图片"),
                        FolderNode(name: "音乐"),
                        FolderNode(name: "音效"),
                        FolderNode(name: "VO")
                    ]
                ),
                FolderNode(name: "4.特效VFX"),
                FolderNode(name: "5.字幕"),
                FolderNode(
                    name: "6.导出",
                    children: [
                        FolderNode(name: "成片"),
                        FolderNode(name: "静帧"),
                        FolderNode(name: "片段"),
                        FolderNode(name: "小样")
                    ]
                ),
                FolderNode(name: "7.封面"),
                FolderNode(name: "8.脚本"),
                FolderNode(name: "9.Timeline"),
                FolderNode(
                    name: "10.Round Trip",
                    children: [
                        FolderNode(name: "调色回批"),
                        FolderNode(name: "套底XML")
                    ]
                )
            ]
        )
        
        return [
            Template(
                name: "纪录片",
                structure: templateStructure,
                isDefault: true
            )
        ]
    }
    
    private static let templatesKey = "Slate.templates"
    private static let lastUsedPathKey = "Slate.lastUsedPath"
    private static let lastTemplateKey = "Slate.lastUsedTemplateId"
    private static let bookmarkKey = "Slate.pathBookmark"
}
