import SwiftUI
import Carbon

struct ContentView: View {
    @State private var keyCodeString: String = "A"
    @State private var useCommand = true
    @State private var useShift = true
    @State private var useOption = false
    @State private var useControl = false
    
    // Default: Cmd + Shift + A (kVK_ANSI_A = 0x00)
    @AppStorage("shortcutKeyCode") private var savedKeyCode: Int = kVK_ANSI_A
    @AppStorage("shortcutModifiers") private var savedModifiers: Int = cmdKey | shiftKey
    
    var body: some View {
        VStack(spacing: 20) {
            Text("截图工具")
                .font(.largeTitle)
                .padding()
            
            Button("立即截图") {
                ScreenshotManager.shared.capture()
            }
            .buttonStyle(.borderedProminent)
            
            Divider()
            
            VStack(alignment: .leading) {
                Text("保存位置:")
                    .font(.headline)
                Text(ScreenshotManager.shared.defaultSaveDirectory.path)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Button("打开文件夹") {
                    NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: ScreenshotManager.shared.defaultSaveDirectory.path)
                }
            }
            .padding()
            
            Divider()
            
            VStack(alignment: .leading) {
                Text("快捷键设置:")
                    .font(.headline)
                
                HStack {
                    Toggle("Command", isOn: $useCommand)
                    Toggle("Shift", isOn: $useShift)
                    Toggle("Option", isOn: $useOption)
                    Toggle("Control", isOn: $useControl)
                }
                
                HStack {
                    Text("按键:")
                    TextField("Key", text: $keyCodeString)
                        .frame(width: 50)
                        .onChange(of: keyCodeString) { newValue in
                            if newValue.count > 1 {
                                keyCodeString = String(newValue.prefix(1)).uppercased()
                            } else {
                                keyCodeString = newValue.uppercased()
                            }
                        }
                }
                
                Button("更新快捷键") {
                    updateShortcut()
                }
            }
            .padding()
            
            Spacer()
        }
        .padding()
        .frame(width: 400, height: 400)
        .onAppear {
            loadCurrentShortcut()
            // Register initial shortcut
            registerCurrentSettings()
        }
    }
    
    private func loadCurrentShortcut() {
        useCommand = (savedModifiers & cmdKey) != 0
        useShift = (savedModifiers & shiftKey) != 0
        useOption = (savedModifiers & optionKey) != 0
        useControl = (savedModifiers & controlKey) != 0
        
        keyCodeString = keyCodeToString(savedKeyCode)
    }
    
    private func updateShortcut() {
        var mods = 0
        if useCommand { mods |= cmdKey }
        if useShift { mods |= shiftKey }
        if useOption { mods |= optionKey }
        if useControl { mods |= controlKey }
        
        // Simple mapping back from string to keycode (incomplete, but covers basic A-Z)
        let key = stringToKeyCode(keyCodeString)
        
        savedModifiers = mods
        savedKeyCode = key
        
        registerCurrentSettings()
    }
    
    private func registerCurrentSettings() {
        ShortcutManager.shared.registerShortcut(keyCode: savedKeyCode, modifiers: savedModifiers)
    }
    
    private func stringToKeyCode(_ str: String) -> Int {
        // Very basic mapping
        switch str {
        case "A": return kVK_ANSI_A
        case "B": return kVK_ANSI_B
        case "C": return kVK_ANSI_C
        case "D": return kVK_ANSI_D
        case "E": return kVK_ANSI_E
        case "F": return kVK_ANSI_F
        case "G": return kVK_ANSI_G
        case "H": return kVK_ANSI_H
        case "I": return kVK_ANSI_I
        case "J": return kVK_ANSI_J
        case "K": return kVK_ANSI_K
        case "L": return kVK_ANSI_L
        case "M": return kVK_ANSI_M
        case "N": return kVK_ANSI_N
        case "O": return kVK_ANSI_O
        case "P": return kVK_ANSI_P
        case "Q": return kVK_ANSI_Q
        case "R": return kVK_ANSI_R
        case "S": return kVK_ANSI_S
        case "T": return kVK_ANSI_T
        case "U": return kVK_ANSI_U
        case "V": return kVK_ANSI_V
        case "W": return kVK_ANSI_W
        case "X": return kVK_ANSI_X
        case "Y": return kVK_ANSI_Y
        case "Z": return kVK_ANSI_Z
        case "0": return kVK_ANSI_0
        case "1": return kVK_ANSI_1
        case "2": return kVK_ANSI_2
        case "3": return kVK_ANSI_3
        case "4": return kVK_ANSI_4
        case "5": return kVK_ANSI_5
        case "6": return kVK_ANSI_6
        case "7": return kVK_ANSI_7
        case "8": return kVK_ANSI_8
        case "9": return kVK_ANSI_9
        default: return kVK_ANSI_A // Fallback
        }
    }
}
