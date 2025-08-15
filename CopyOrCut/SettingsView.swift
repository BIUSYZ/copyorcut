import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var clipboardManager: ClipboardManager
    @State private var maxItems: Double = 50
    @State private var launchAtLogin: Bool = true
    @State private var isSettingHotkey: Bool = false
    @State private var currentHotkey: String = "⌘⌥V"
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            GroupBox(label: Text("常规设置").bold()) {
                VStack(alignment: .leading, spacing: 12) {
                    Toggle("开机启动", isOn: $launchAtLogin)
                        .onChange(of: launchAtLogin) { value in
                            // 设置开机启动
                        }
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("最大保存条目数: \(Int(maxItems))")
                        
                        Slider(value: $maxItems, in: 10...100, step: 5) { editing in
                            if !editing {
                                // 更新最大条目数
                                // clipboardManager.updateMaxItems(Int(maxItems))
                            }
                        }
                    }
                }
                .padding(.vertical, 8)
            }
            
            GroupBox(label: Text("快捷键设置").bold()) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("显示/隐藏应用:")
                        Spacer()
                        Button(currentHotkey) {
                            isSettingHotkey = true
                        }
                        .buttonStyle(BorderedButtonStyle())
                        .disabled(isSettingHotkey)
                    }
                    
                    if isSettingHotkey {
                        Text("请按下新的快捷键组合...")
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 8)
                    }
                }
                .padding(.vertical, 8)
            }
            
            GroupBox(label: Text("关于").bold()) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("CopyOrCut v1.0")
                        .font(.caption)
                    
                    Text("一个极简的Mac剪贴板管理工具")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
            }
            
            Spacer()
        }
        .padding()
        .frame(width: 350, height: 400)
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .environmentObject(ClipboardManager())
    }
}