//
//  DragPreviewView.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import AppKit

// MARK: - Drag Preview NSView
class DragPreviewNSView: NSView {
    var nodeName: String
    var theme: ThemeColors
    var onDragProvider: (() -> NSItemProvider)?
    
    init(nodeName: String, theme: ThemeColors) {
        self.nodeName = nodeName
        self.theme = theme
        super.init(frame: .zero)
        self.wantsLayer = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func mouseDown(with event: NSEvent) {
        super.mouseDown(with: event)
    }
    
    override func mouseDragged(with event: NSEvent) {
        guard let onDragProvider = onDragProvider else { return }
        
        // 创建拖拽项
        let provider = onDragProvider()
        let pasteboardItem = NSPasteboardItem()
        
        // 从 provider 获取数据
        provider.loadItem(forTypeIdentifier: "public.text", options: nil) { data, error in
            if let data = data as? Data,
               let string = String(data: data, encoding: .utf8) {
                pasteboardItem.setString(string, forType: .string)
            }
        }
        
        let draggingItem = NSDraggingItem(pasteboardWriter: pasteboardItem)
        
        // 创建自定义拖拽预览图像：只包含文件夹图标和名称
        let image = createDragImage()
        
        let locationInWindow = event.locationInWindow
        draggingItem.setDraggingFrame(
            NSRect(x: locationInWindow.x - image.size.width / 2, y: locationInWindow.y - image.size.height / 2, width: image.size.width, height: image.size.height),
            contents: image
        )
        
        // 开始拖拽
        let session = beginDraggingSession(with: [draggingItem], event: event, source: self)
        session.animatesToStartingPositionsOnCancelOrFail = true
    }
    
    private func createDragImage() -> NSImage {
        // 计算文本宽度
        let font = NSFont.systemFont(ofSize: 14)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor.labelColor
        ]
        let textSize = (nodeName as NSString).size(withAttributes: attributes)
        
        // 图标大小
        let iconSize: CGFloat = 18
        let spacing: CGFloat = 6
        let padding: CGFloat = 8
        
        // 计算总大小
        let totalWidth = iconSize + spacing + textSize.width + padding * 2
        let totalHeight = max(iconSize, textSize.height) + padding * 2
        
        let image = NSImage(size: NSSize(width: totalWidth, height: totalHeight))
        image.lockFocus()
        
        // 绘制背景
        let backgroundColor = NSColor.controlBackgroundColor
        backgroundColor.setFill()
        NSBezierPath(roundedRect: NSRect(origin: .zero, size: image.size), xRadius: 4, yRadius: 4).fill()
        
        // 绘制文件夹图标
        if let folderIcon = NSImage(systemSymbolName: "folder.fill", accessibilityDescription: nil) {
            folderIcon.size = NSSize(width: iconSize, height: iconSize)
            folderIcon.draw(
                at: NSPoint(x: padding, y: (totalHeight - iconSize) / 2),
                from: .zero,
                operation: .sourceOver,
                fraction: 1.0
            )
        }
        
        // 绘制文本
        let textRect = NSRect(
            x: padding + iconSize + spacing,
            y: (totalHeight - textSize.height) / 2,
            width: textSize.width,
            height: textSize.height
        )
        nodeName.draw(in: textRect, withAttributes: attributes)
        
        image.unlockFocus()
        return image
    }
}

extension DragPreviewNSView: NSDraggingSource {
    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        return .move
    }
}

// MARK: - SwiftUI Wrapper
struct DragPreviewView: NSViewRepresentable {
    let nodeName: String
    let theme: ThemeColors
    let onDrag: () -> NSItemProvider
    
    func makeNSView(context: Context) -> DragPreviewNSView {
        let view = DragPreviewNSView(nodeName: nodeName, theme: theme)
        view.onDragProvider = onDrag
        return view
    }
    
    func updateNSView(_ nsView: DragPreviewNSView, context: Context) {
        nsView.nodeName = nodeName
        nsView.theme = theme
        nsView.onDragProvider = onDrag
    }
}


