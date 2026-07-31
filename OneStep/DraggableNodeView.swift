//
//  DraggableNodeView.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import AppKit

// MARK: - Draggable NSView
class DraggableNodeView: NSView {
    var nodeId: UUID
    var nodeName: String
    var onDragStart: ((UUID) -> Void)?
    var onDragEnd: (() -> Void)?
    weak var dragState: DragState? // 添加 dragState 引用以检查是否已开始拖拽
    
    init(nodeId: UUID, nodeName: String) {
        self.nodeId = nodeId
        self.nodeName = nodeName
        super.init(frame: .zero)
        self.wantsLayer = true
    }
    
    override func layout() {
        super.layout()
        // 确保 frame 填满父视图
        if let superview = superview {
            frame = superview.bounds
        }
    }
    
    override var acceptsFirstResponder: Bool {
        return true
    }
    
    override func hitTest(_ point: NSPoint) -> NSView? {
        // 整个视图都可以接收鼠标事件，用于拖拽
        if self.bounds.contains(point) {
            return self
        }
        return nil
    }
    
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window != nil {
            updateTrackingAreas()
        }
    }
    
    override func viewDidMoveToSuperview() {
        super.viewDidMoveToSuperview()
        if superview != nil {
            // 确保 frame 正确设置
            frame = NSRect(x: 0, y: 0, width: 20, height: 20)
            updateTrackingAreas()
        }
    }
    
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        
        // 移除旧的 tracking area
        for trackingArea in trackingAreas {
            removeTrackingArea(trackingArea)
        }
        
        // 添加新的 tracking area 以确保鼠标事件被接收
        let options: NSTrackingArea.Options = [
            .activeInKeyWindow,
            .mouseEnteredAndExited,
            .enabledDuringMouseDrag,
            .inVisibleRect
        ]
        let trackingArea = NSTrackingArea(
            rect: bounds,
            options: options,
            owner: self,
            userInfo: nil
        )
        addTrackingArea(trackingArea)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private var dragStartLocation: NSPoint = .zero
    private var isDragging: Bool = false
    private let dragThreshold: CGFloat = 3.0 // 拖拽阈值，移动超过3pt才开始拖拽
    
    override func mouseDown(with event: NSEvent) {
        // 记录鼠标按下位置（相对于视图）
        dragStartLocation = convert(event.locationInWindow, from: nil)
        isDragging = false
        
        // 调用 super 以确保 mouseDragged 会被调用
        super.mouseDown(with: event)
    }
    
    override func mouseDragged(with event: NSEvent) {
        let currentLocation = convert(event.locationInWindow, from: nil)
        let distance = sqrt(pow(currentLocation.x - dragStartLocation.x, 2) + pow(currentLocation.y - dragStartLocation.y, 2))
        
        // 只有当移动距离超过阈值时才开始拖拽
        if !isDragging && distance > dragThreshold {
            isDragging = true
            // 如果还没有开始拖拽，现在开始
            if dragState?.draggedNodeId != nodeId {
                startDragging(with: event)
            }
        }
    }
    
    override func mouseUp(with event: NSEvent) {
        // 如果只是点击而没有拖拽，不做任何操作
        dragStartLocation = .zero
        isDragging = false
        super.mouseUp(with: event)
    }
    
    private func startDragging(with event: NSEvent) {
        // 创建拖拽项
        let pasteboardItem = NSPasteboardItem()
        pasteboardItem.setString(nodeId.uuidString, forType: .string)
        
        let draggingItem = NSDraggingItem(pasteboardWriter: pasteboardItem)
        
        // 设置拖拽图像
        let image = NSImage(size: NSSize(width: 200, height: 30))
        image.lockFocus()
        NSColor.clear.set()
        NSRect(origin: .zero, size: image.size).fill()
        let text = NSAttributedString(
            string: nodeName,
            attributes: [
                .font: NSFont.systemFont(ofSize: 14),
                .foregroundColor: NSColor.labelColor
            ]
        )
        text.draw(at: NSPoint(x: 10, y: 5))
        image.unlockFocus()
        
        // 计算拖拽图像的位置（相对于窗口）
        let locationInWindow = event.locationInWindow
        draggingItem.setDraggingFrame(
            NSRect(x: locationInWindow.x - 100, y: locationInWindow.y - 15, width: 200, height: 30),
            contents: image
        )
        
        // 开始拖拽
        let session = beginDraggingSession(with: [draggingItem], event: event, source: self)
        session.animatesToStartingPositionsOnCancelOrFail = true
        
        onDragStart?(nodeId)
    }
}

// MARK: - Draggable Source
extension DraggableNodeView: NSDraggingSource {
    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        return .move
    }
    
    func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {
        DispatchQueue.main.async { [weak self] in
            self?.onDragEnd?()
        }
    }
    
    func draggingSession(_ session: NSDraggingSession, willBeginAt screenPoint: NSPoint) {
        // 拖拽开始
    }
}

// MARK: - Drop Target NSView
class DropTargetNodeView: NSView {
    var nodeId: UUID
    var canAcceptDrop: Bool {
        didSet {
            // 当 canAcceptDrop 改变时，可能需要更新状态
        }
    }
    var onDrop: ((UUID) -> Void)?
    var onDragEnter: (() -> Void)?
    var onDragExit: (() -> Void)?
    
    init(nodeId: UUID, canAcceptDrop: Bool) {
        self.nodeId = nodeId
        self.canAcceptDrop = canAcceptDrop
        super.init(frame: .zero)
        self.wantsLayer = true
        self.registerForDraggedTypes([.string])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        // 实时检查是否可以接受拖拽
        guard canAcceptDrop else {
            // 如果不能接受，调用 onDragExit 来清理状态
            DispatchQueue.main.async {
                self.onDragExit?()
            }
            return []
        }
        DispatchQueue.main.async {
            self.onDragEnter?()
        }
        return .move
    }
    
    override func draggingExited(_ sender: NSDraggingInfo?) {
        DispatchQueue.main.async {
            self.onDragExit?()
        }
    }
    
    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        // 实时检查是否可以接受拖拽
        guard canAcceptDrop else {
            // 如果不能接受，调用 onDragExit 来清理状态
            DispatchQueue.main.async {
                self.onDragExit?()
            }
            return []
        }
        return .move
    }
    
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        guard canAcceptDrop else { return false }
        
        let pasteboard = sender.draggingPasteboard
        guard let draggedIdString = pasteboard.string(forType: .string),
              let draggedId = UUID(uuidString: draggedIdString),
              draggedId != nodeId else {
            return false
        }
        
        DispatchQueue.main.async {
            self.onDrop?(draggedId)
        }
        return true
    }
    
    override func concludeDragOperation(_ sender: NSDraggingInfo?) {
        // 拖拽操作结束后，确保调用 onDragExit 来清理状态
        DispatchQueue.main.async {
            self.onDragExit?()
        }
    }
}

// MARK: - SwiftUI Wrappers
struct DraggableNodeWrapper: NSViewRepresentable {
    let nodeId: UUID
    let nodeName: String
    weak var dragState: DragState?
    let onDragStart: ((UUID) -> Void)?
    let onDragEnd: (() -> Void)?
    
    func makeNSView(context: Context) -> DraggableNodeView {
        let dragView = DraggableNodeView(nodeId: nodeId, nodeName: nodeName)
        dragView.onDragStart = onDragStart
        dragView.onDragEnd = onDragEnd
        dragView.dragState = dragState
        return dragView
    }
    
    func updateNSView(_ nsView: DraggableNodeView, context: Context) {
        nsView.nodeId = nodeId
        nsView.nodeName = nodeName
        nsView.onDragStart = onDragStart
        nsView.onDragEnd = onDragEnd
        nsView.dragState = dragState
        // 确保 tracking areas 被更新
        DispatchQueue.main.async {
            nsView.updateTrackingAreas()
        }
    }
    
    static func dismantleNSView(_ nsView: DraggableNodeView, coordinator: ()) {
        // 清理 tracking areas
        for trackingArea in nsView.trackingAreas {
            nsView.removeTrackingArea(trackingArea)
        }
    }
}

struct DropTargetNodeWrapper: NSViewRepresentable {
    let nodeId: UUID
    let canAcceptDrop: Bool
    let onDrop: ((UUID) -> Void)?
    let onDragEnter: (() -> Void)?
    let onDragExit: (() -> Void)?
    
    func makeNSView(context: Context) -> NSView {
        let containerView = NSView()
        containerView.wantsLayer = true
        
        let dropView = DropTargetNodeView(nodeId: nodeId, canAcceptDrop: canAcceptDrop)
        dropView.onDrop = onDrop
        dropView.onDragEnter = onDragEnter
        dropView.onDragExit = onDragExit
        dropView.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(dropView)
        NSLayoutConstraint.activate([
            dropView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            dropView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            dropView.topAnchor.constraint(equalTo: containerView.topAnchor),
            dropView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
        
        return containerView
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {
        if let dropView = nsView.subviews.first as? DropTargetNodeView {
            dropView.nodeId = nodeId
            // 实时更新 canAcceptDrop
            dropView.canAcceptDrop = canAcceptDrop
            dropView.onDrop = onDrop
            dropView.onDragEnter = onDragEnter
            dropView.onDragExit = onDragExit
        }
    }
}
