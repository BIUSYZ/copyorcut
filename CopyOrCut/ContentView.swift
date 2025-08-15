import SwiftUI

struct ContentView: View {
    @EnvironmentObject var clipboardManager: ClipboardManager
    @State private var searchText = ""
    
    var filteredItems: [ClipboardItem] {
        if searchText.isEmpty {
            return clipboardManager.items
        } else {
            return clipboardManager.items.filter { $0.content.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // 搜索栏
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                TextField("搜索", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(8)
            .background(Color(.textBackgroundColor))
            .cornerRadius(8)
            .padding(.horizontal)
            .padding(.top, 12)
            
            // 工具栏
            HStack {
                Button(action: {
                    clipboardManager.clearUnpinnedItems()
                }) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(PlainButtonStyle())
                .help("清除未固定的条目")
                
                Spacer()
                
                Text("\(filteredItems.count) 个条目")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            
            Divider()
            
            // 剪贴板内容列表
            if filteredItems.isEmpty {
                VStack {
                    Spacer()
                    Text("没有剪贴板内容")
                        .foregroundColor(.gray)
                    Spacer()
                }
            } else {
                List {
                    ForEach(filteredItems) { item in
                        ClipboardItemView(item: item)
                            .environmentObject(clipboardManager)
                    }
                }
                .listStyle(PlainListStyle())
            }
        }
        .frame(width: 320, height: 400)
    }
}

struct ClipboardItemView: View {
    @ObservedObject var item: ClipboardItem
    @EnvironmentObject var clipboardManager: ClipboardManager
    @State private var isHovering = false
    
    var body: some View {
        HStack(alignment: .top) {
            // 内容预览
            VStack(alignment: .leading, spacing: 4) {
                Text(item.content)
                    .lineLimit(2)
                    .font(.system(.body))
                
                Text(timeAgo(from: item.timestamp))
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // 操作按钮
            HStack {
                Button(action: {
                    clipboardManager.togglePin(for: item)
                }) {
                    Image(systemName: item.isPinned ? "pin.fill" : "pin")
                        .foregroundColor(item.isPinned ? .yellow : .gray)
                }
                .buttonStyle(PlainButtonStyle())
                .help(item.isPinned ? "取消固定" : "固定")
                
                Button(action: {
                    clipboardManager.copyToClipboard(item.content)
                }) {
                    Image(systemName: "doc.on.doc")
                        .foregroundColor(.blue)
                }
                .buttonStyle(PlainButtonStyle())
                .help("复制到剪贴板")
                
                Button(action: {
                    clipboardManager.removeItem(item)
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.red)
                }
                .buttonStyle(PlainButtonStyle())
                .help("删除")
            }
            .opacity(isHovering || item.isPinned ? 1 : 0)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .background(isHovering ? Color(.selectedTextBackgroundColor).opacity(0.3) : Color.clear)
        .cornerRadius(4)
        .onHover { hovering in
            isHovering = hovering
        }
        .onTapGesture {
            clipboardManager.copyToClipboard(item.content)
        }
    }
    
    // 格式化时间显示
    private func timeAgo(from date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.minute, .hour, .day], from: date, to: now)
        
        if let day = components.day, day > 0 {
            return "\(day) 天前"
        } else if let hour = components.hour, hour > 0 {
            return "\(hour) 小时前"
        } else if let minute = components.minute, minute > 0 {
            return "\(minute) 分钟前"
        } else {
            return "刚刚"
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(ClipboardManager())
    }
}