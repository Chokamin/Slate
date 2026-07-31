//
//  DragHandleView.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import AppKit

// MARK: - Drag Handle NSView
class DragHandleNSView: NSView {
    var onDragStart: (() -> Void)?
    var onDragEnd: (() -> Void)?
    var nodeId: UUID?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        registerForDraggedTypes([.string])
    }
    
    override func mouseDown(with event: NSEvent) {
        super.mouseDown(with: event)
        onDragStart?()
    }
    
    override func mouseUp(with event: NSEvent) {
        super.mouseUp(with: event)
        onDragEnd?()
    }
    
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        return .move
    }
    
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        return true
    }
}

struct DragHandleView: NSViewRepresentable {
    let nodeId: UUID
    let onDragStart: () -> Void
    let onDragEnd: () -> Void
    
    func makeNSView(context: Context) -> DragHandleNSView {
        let view = DragHandleNSView()
        view.nodeId = nodeId
        view.onDragStart = onDragStart
        view.onDragEnd = onDragEnd
        return view
    }
    
    func updateNSView(_ nsView: DragHandleNSView, context: Context) {
        nsView.nodeId = nodeId
        nsView.onDragStart = onDragStart
        nsView.onDragEnd = onDragEnd
    }
}


