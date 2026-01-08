import Foundation
import AppKit
import CoreGraphics

class ScreenshotManager {
    static let shared = ScreenshotManager()
    
    // 默认保存路径
    var defaultSaveDirectory: URL {
        let pictures = FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask).first!
        let dir = pictures.appendingPathComponent("JietuScreenshots")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }
    
    func capture() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd-HH-mm-ss"
        let fileName = "Screenshot \(dateFormatter.string(from: Date())).png"
        let fileURL = defaultSaveDirectory.appendingPathComponent(fileName)
        
        print("Saving screenshot to: \(fileURL.path)")
        
        let task = Process()
        task.launchPath = "/usr/sbin/screencapture"
        // -i: interactive (selection)
        // -t png: force png format (high quality)
        // file path: save to file (removed -c to avoid potential quality issues)
        task.arguments = ["-i", "-t", "png", fileURL.path]
        
        task.terminationHandler = { process in
            if process.terminationStatus == 0 {
                print("Screenshot taken successfully")
                
                // Copy to clipboard manually to ensure quality
                DispatchQueue.main.async {
                    if let image = NSImage(contentsOf: fileURL) {
                        let pasteboard = NSPasteboard.general
                        pasteboard.clearContents()
                        pasteboard.writeObjects([image])
                        print("Copied to clipboard")
                    }
                }
            } else {
                print("Screenshot failed or cancelled")
            }
        }
        
        do {
            try task.run()
        } catch {
            print("Failed to run screencapture: \(error)")
        }
    }
}
