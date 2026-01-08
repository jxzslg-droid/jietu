import SwiftUI

@main
struct JietuApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Setup shortcut handler
        ShortcutManager.shared.onShortcutPressed = {
            print("Shortcut pressed! Taking screenshot...")
            ScreenshotManager.shared.capture()
        }
        
        // Setup Status Bar Item
        setupStatusItem()
        
        // Ensure the app is active
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            // Use a system symbol for the status bar icon
            button.image = NSImage(systemSymbolName: "camera.viewfinder", accessibilityDescription: "截图工具")
        }
        
        let menu = NSMenu()
        let showItem = NSMenuItem(title: "显示主界面", action: #selector(showMainWindow), keyEquivalent: "s")
        menu.addItem(showItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let quitItem = NSMenuItem(title: "退出", action: #selector(quitApp), keyEquivalent: "q")
        menu.addItem(quitItem)
        
        statusItem?.menu = menu
    }
    
    @objc func showMainWindow() {
        // Simulate clicking the Dock icon to reactivate the app and reopen windows
        NSWorkspace.shared.open(Bundle.main.bundleURL)
    }
    
    @objc func quitApp() {
        NSApp.terminate(nil)
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false // Keep running so we can be in the menu bar
    }
}
