//
//  DragState.swift
//  OneStep
//
//  Created by Chokamin on 2025/11/30.
//

import SwiftUI
import Combine

// MARK: - Drag State Manager
class DragState: ObservableObject {
    @Published var draggedNodeId: UUID?
    @Published var draggedNode: FolderNode?
    @Published var dragLocation: CGPoint = .zero
    @Published var currentDropTarget: UUID?
    
    func startDrag(node: FolderNode) {
        draggedNode = node
        draggedNodeId = node.id
        currentDropTarget = nil
    }
    
    func updateDragLocation(_ location: CGPoint) {
        dragLocation = location
    }
    
    func setDropTarget(_ nodeId: UUID?) {
        currentDropTarget = nodeId
    }
    
    func endDrag() -> (draggedNode: FolderNode, targetNodeId: UUID)? {
        let result: (draggedNode: FolderNode, targetNodeId: UUID)? = {
            guard let dragged = draggedNode, let target = currentDropTarget else {
                return nil
            }
            return (draggedNode: dragged, targetNodeId: target)
        }()
        
        // 清理所有状态
        draggedNode = nil
        draggedNodeId = nil
        currentDropTarget = nil
        dragLocation = .zero
        
        return result
    }
    
    // 清理拖拽状态（不返回结果）
    func clearDrag() {
        draggedNode = nil
        draggedNodeId = nil
        currentDropTarget = nil
        dragLocation = .zero
    }
    
    func canDrop(on targetNode: FolderNode, parentNode: FolderNode? = nil) -> Bool {
        guard let dragged = draggedNode else { return false }
        // 不能将节点拖到自己
        if dragged.id == targetNode.id {
            return false
        }
        // 不能将节点拖到自己的直接父节点（避免无效操作）
        if let parent = parentNode, parent.id == targetNode.id {
            return false
        }
        // 不能将节点拖到自己的后代（targetNode 是 dragged 的后代）
        if isDescendant(node: targetNode, of: dragged) {
            return false
        }
        // 其他情况都可以拖拽（包括拖到其他祖先节点）
        return true
    }
    
    private func isDescendant(node: FolderNode, of ancestor: FolderNode) -> Bool {
        // 检查 node 是否是 ancestor 的后代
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
}
