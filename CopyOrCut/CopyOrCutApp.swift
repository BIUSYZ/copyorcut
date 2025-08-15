import SwiftUI
import ObjectiveC

// 创建一个全局的ClipboardManager实例，以便在整个应用中共享
let sharedClipboardManager = ClipboardManager()

@main
struct CopyOrCutApp: App {
    @StateObject private var clipboardManager = sharedClipboardManager
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(clipboardManager)
        }
        .windowStyle(HiddenTitleBarWindowStyle())
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(replacing: .undoRedo) {}
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    // 使用全局共享的ClipboardManager实例
    var clipboardManager: ClipboardManager? = sharedClipboardManager
    var statusItem: NSStatusItem?
    var popover: NSPopover?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 设置应用为代理应用（只显示在状态栏）
        NSApp.setActivationPolicy(.accessory)
        
        setupMenuBarItem()
        registerGlobalShortcut()
        
        // 启动时立即开始监听剪贴板
        _ = sharedClipboardManager
    }
    
    private func setupMenuBarItem() {
        let popover = NSPopover()
        popover.contentSize = NSSize(width: 320, height: 400)
        popover.behavior = .transient
        // 始终使用全局共享的ClipboardManager实例
        popover.contentViewController = NSHostingController(rootView: ContentView().environmentObject(sharedClipboardManager))
        self.popover = popover
        
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem?.button {
            // 使用自定义图标或确保兼容的系统图标
            if let image = NSImage(named: NSImage.Name("MenuBarIcon")) {
                button.image = image
            } else {
                // 创建一个简单的剪贴板图标作为备用
                let image = NSImage(size: NSSize(width: 18, height: 18))
                image.lockFocus()
                NSColor.black.set()
                let clipboardPath = NSBezierPath(roundedRect: NSRect(x: 3, y: 3, width: 12, height: 14), xRadius: 2, yRadius: 2)
                clipboardPath.stroke()
                NSColor.black.set()
                let clipPath = NSBezierPath(roundedRect: NSRect(x: 5, y: 8, width: 8, height: 6), xRadius: 1, yRadius: 1)
                clipPath.fill()
                image.unlockFocus()
                image.isTemplate = true  // 支持深色模式
                button.image = image
            }
            button.action = #selector(togglePopover(_:))
        }
    }
    
    @objc func togglePopover(_ sender: AnyObject?) {
        if popover?.isShown == true {
            popover?.performClose(sender)
        } else if let button = statusItem?.button {
            // 确保应用处于活跃状态
            NSApp.activate(ignoringOtherApps: true)
            
            // 显示弹出窗口
            popover?.show(relativeTo: button.bounds, of: button, preferredEdge: NSRectEdge.minY)
            popover?.contentViewController?.view.window?.makeKey()
            
            // 打印调试信息
            print("弹出窗口已显示")
        } else {
            print("状态栏按钮不可用")
        }
    }
    
    private func registerGlobalShortcut() {
        // 使用HotkeyManager注册全局快捷键
        let hotkeyManager = HotkeyManager(toggleCallback: { [weak self] in
            DispatchQueue.main.async {
                self?.togglePopover(nil)
            }
        })
        // 保持对hotkeyManager的引用，防止被释放
        objc_setAssociatedObject(self, "hotkeyManager", hotkeyManager, .OBJC_ASSOCIATION_RETAIN)
    }
}