import SwiftUI
import Combine

class ClipboardItem: Identifiable, ObservableObject {
    let id = UUID()
    let timestamp: Date
    let content: String
    @Published var isPinned: Bool
    
    init(content: String, isPinned: Bool = false) {
        self.content = content
        self.isPinned = isPinned
        self.timestamp = Date()
    }
}

class ClipboardManager: ObservableObject {
    @Published var items: [ClipboardItem] = []
    private var cancellables = Set<AnyCancellable>()
    private let pasteboard = NSPasteboard.general
    private var lastChangeCount: Int
    private let maxItems = 50 // 最大保存条目数
    
    init() {
        self.lastChangeCount = pasteboard.changeCount
        startMonitoring()
    }
    
    private func startMonitoring() {
        // 创建一个定时器，每0.5秒检查一次剪贴板变化
        Timer.publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.checkForChanges()
            }
            .store(in: &cancellables)
    }
    
    private func checkForChanges() {
        let currentChangeCount = pasteboard.changeCount
        guard currentChangeCount != lastChangeCount else { return }
        
        lastChangeCount = currentChangeCount
        
        // 获取剪贴板内容
        if let string = pasteboard.string(forType: .string), !string.isEmpty {
            // 检查是否已存在相同内容
            if !items.contains(where: { $0.content == string }) {
                // 添加新内容到列表开头
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.items.insert(ClipboardItem(content: string), at: 0)
                    
                    // 如果超过最大条目数，移除未固定的最旧条目
                    if self.items.count > self.maxItems {
                        if let index = self.items.lastIndex(where: { !$0.isPinned }) {
                            self.items.remove(at: index)
                        }
                    }
                }
            }
        }
    }
    
    // 将内容复制到剪贴板
    func copyToClipboard(_ content: String) {
        pasteboard.clearContents()
        pasteboard.setString(content, forType: .string)
        lastChangeCount = pasteboard.changeCount // 更新计数以避免重复添加
    }
    
    // 切换条目的固定状态
    func togglePin(for item: ClipboardItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isPinned.toggle()
        }
    }
    
    // 删除条目
    func removeItem(_ item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
    }
    
    // 清除所有未固定的条目
    func clearUnpinnedItems() {
        items.removeAll { !$0.isPinned }
    }
}