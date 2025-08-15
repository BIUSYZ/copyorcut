import SwiftUI
import Carbon

class HotkeyManager {
    private var eventHandler: EventHandlerRef?
    private var hotKeyRef: EventHotKeyRef?
    private var hotKeyID = EventHotKeyID(signature: OSType(0x434F4354), // "COCT"
                                        id: UInt32(1))
    
    private let defaultHotkey = (key: UInt32(kVK_ANSI_V), // V键
                               modifiers: UInt32(cmdKey | optionKey)) // Command+Option
    
    private var toggleCallback: (() -> Void)?
    
    init(toggleCallback: @escaping () -> Void) {
        self.toggleCallback = toggleCallback
        registerHotkey()
    }
    
    deinit {
        unregisterHotkey()
    }
    
    private func registerHotkey() {
        print("开始注册快捷键: Command+Option+V")
        
        // 创建事件处理器
        var eventType = EventTypeSpec()
        eventType.eventClass = OSType(kEventClassKeyboard)
        eventType.eventKind = OSType(kEventHotKeyPressed)
        
        // 安装事件处理器
        let selfPtr = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { (_, eventRef, userData) -> OSStatus in
                guard let eventRef = eventRef else { return OSStatus(eventNotHandledErr) }
                guard let userData = userData else { return OSStatus(eventNotHandledErr) }
                
                var hotKeyID = EventHotKeyID()
                let err = GetEventParameter(
                    eventRef,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hotKeyID
                )
                
                if err == noErr {
                    let manager: HotkeyManager = Unmanaged.fromOpaque(userData).takeUnretainedValue()
                    if hotKeyID.signature == manager.hotKeyID.signature && hotKeyID.id == manager.hotKeyID.id {
                        print("快捷键被触发: Command+Option+V")
                        DispatchQueue.main.async {
                            manager.toggleCallback?()
                        }
                    }
                }
                
                return noErr
            },
            1,
            &eventType,
            selfPtr,
            &eventHandler
        )
        
        if status != noErr {
            print("无法注册事件处理器: \(status)")
            return
        } else {
            print("事件处理器注册成功")
        }
        
        // 注册热键
        let registerStatus = RegisterEventHotKey(
            defaultHotkey.key,
            defaultHotkey.modifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        
        if registerStatus != noErr {
            print("无法注册热键: \(registerStatus)")
        } else {
            print("快捷键注册成功: Command+Option+V")
        }
    }
    
    private func unregisterHotkey() {
        if let hotKeyRef = hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
        
        if let eventHandler = eventHandler {
            RemoveEventHandler(eventHandler)
            self.eventHandler = nil
        }
    }
    
    // 更新热键设置
    func updateHotkey(key: UInt32, modifiers: UInt32) {
        unregisterHotkey()
        
        // 更新热键ID以避免冲突
        hotKeyID.id += 1
        
        // 重新注册热键
        let registerStatus = RegisterEventHotKey(
            key,
            modifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        
        if registerStatus != noErr {
            print("无法更新热键: \(registerStatus)")
        }
    }
}