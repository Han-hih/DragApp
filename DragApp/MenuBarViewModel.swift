import AppKit
import ApplicationServices
import Combine
import os

private let menuBarLogger = Logger(subsystem: "com.test.DragApp", category: "MenuBar")

final class MenuBarViewModel: ObservableObject {
    static let shared = MenuBarViewModel()
    
    @Published var selectedText: String = "예시 텍스트"
    @Published var accessibilityGranted: Bool = AXIsProcessTrusted()
    @Published var hudVisible: Bool = false
    
    var accessibilityStatusMessage: String {
        accessibilityGranted
            ? "Accessibility 권한이 허용되어 있어요. 전역 입력 제어 기능을 붙일 수 있습니다."
            : "전역 드래그/붙여넣기 제어를 하려면 Accessibility 권한이 필요해요."
    }
    
    func requestAccessibilityPermission() {
        NSApp.activate(ignoringOtherApps: true)
        menuBarLogger.info("Requesting Accessibility permission")
        
        let promptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let options = [promptKey: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.refreshPermissionState()
        }
    }
    
    func openAccessibilitySettings() {
        menuBarLogger.info("Opening Accessibility settings")
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
            return
        }
        NSWorkspace.shared.open(url)
    }
    
    func revealAppInFinder() {
        menuBarLogger.info("Revealing app in Finder")
        NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
    }
    
    func currentSelectedText() -> String? {
        guard accessibilityGranted else { return nil }
        
        let systemWideElement = AXUIElementCreateSystemWide()
        var focusedValue: CFTypeRef?
        let focusedResult = AXUIElementCopyAttributeValue(
            systemWideElement,
            kAXFocusedUIElementAttribute as CFString,
            &focusedValue
        )
        menuBarLogger.debug("Focused element result: \(String(describing: focusedResult.rawValue), privacy: .public)")
        
        guard focusedResult == .success,
              let focusedElementRef = focusedValue else {
            menuBarLogger.debug("No focused element available")
            return nil
        }
        let focusedElement = focusedElementRef as! AXUIElement
        
        for attributeName in [kAXSelectedTextAttribute as String, kAXValueAttribute as String] {
            var attributeValue: CFTypeRef?
            let result = AXUIElementCopyAttributeValue(
                focusedElement,
                attributeName as CFString,
                &attributeValue
            )
            if result == .success,
               let text = attributeValue as? String,
               !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                menuBarLogger.info("Read selected text from attribute \(attributeName, privacy: .public), length \(text.count, privacy: .public)")
                return text
            }
        }
        
        menuBarLogger.debug("Selected text could not be read")
        return nil
    }
    
    func showGlobalHUD(with text: String) {
        menuBarLogger.info("Showing HUD with text length \(text.count, privacy: .public)")
        selectedText = text
        hudVisible = true
    }
    
    func hideGlobalHUD() {
        menuBarLogger.info("Hiding HUD state")
        hudVisible = false
    }
    
    func copyTextToClipboard() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(selectedText, forType: .string)
    }
    
    func pasteTextIntoFrontApp() {
        copyTextToClipboard()
        simulateCommandV()
    }
    
    func searchText() {
        openURL(base: "https://www.google.com/search", queryItemName: "q")
    }
    
    func openMaps() {
        openURL(base: "http://maps.apple.com/", queryItemName: "q")
    }
    
    private func refreshPermissionState() {
        accessibilityGranted = AXIsProcessTrusted()
    }
    
    private func openURL(base: String, queryItemName: String) {
        guard var components = URLComponents(string: base) else {
            return
        }
        components.queryItems = [URLQueryItem(name: queryItemName, value: selectedText)]
        guard let url = components.url else { return }
        NSWorkspace.shared.open(url)
    }
    
    private func simulateCommandV() {
        guard accessibilityGranted else { return }
        
        let eventSource = CGEventSource(stateID: .combinedSessionState)
        let keyDown = CGEvent(keyboardEventSource: eventSource, virtualKey: 0x09, keyDown: true)
        keyDown?.flags = .maskCommand
        let keyUp = CGEvent(keyboardEventSource: eventSource, virtualKey: 0x09, keyDown: false)
        
        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }
}
