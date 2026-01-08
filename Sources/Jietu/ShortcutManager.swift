import Cocoa
import Carbon

// Global handler for Carbon events
private func hotKeyHandler(nextHandler: EventHandlerCallRef?, event: EventRef?, userData: UnsafeMutableRawPointer?) -> OSStatus {
    var hotKeyID = EventHotKeyID()
    GetEventParameter(event,
                      EventParamName(kEventParamDirectObject),
                      EventParamType(typeEventHotKeyID),
                      nil,
                      MemoryLayout<EventHotKeyID>.size,
                      nil,
                      &hotKeyID)
    
    if hotKeyID.id == 1 {
        DispatchQueue.main.async {
            ShortcutManager.shared.onShortcutPressed?()
        }
    }
    
    return noErr
}

class ShortcutManager {
    static let shared = ShortcutManager()
    
    var onShortcutPressed: (() -> Void)?
    
    private var hotKeyRef: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?
    
    private init() {
        loadFromDefaults()
    }
    
    func loadFromDefaults() {
        let defaults = UserDefaults.standard
        // Default: Cmd + Shift + A
        let keyCode = defaults.object(forKey: "shortcutKeyCode") as? Int ?? kVK_ANSI_A
        let modifiers = defaults.object(forKey: "shortcutModifiers") as? Int ?? (cmdKey | shiftKey)
        
        registerShortcut(keyCode: keyCode, modifiers: modifiers)
    }
    
    func registerShortcut(keyCode: Int, modifiers: Int) {
        // Unregister previous
        if let ref = hotKeyRef {
            UnregisterEventHotKey(ref)
            hotKeyRef = nil
        }
        
        var hotKeyID = EventHotKeyID()
        hotKeyID.signature = OSType(1179603533) // 'Jiet' -> 4 byte signature
        hotKeyID.id = 1
        
        let status = RegisterEventHotKey(UInt32(keyCode), UInt32(modifiers), hotKeyID, GetApplicationEventTarget(), 0, &hotKeyRef)
        
        if status != noErr {
            print("Failed to register hotkey: \(status)")
        } else {
            print("Registered hotkey: \(keyCode) with modifiers: \(modifiers)")
        }
        
        if eventHandler == nil {
            installEventHandler()
        }
    }
    
    private func installEventHandler() {
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        
        InstallEventHandler(GetApplicationEventTarget(), hotKeyHandler, 1, &eventType, nil, &eventHandler)
    }
}
