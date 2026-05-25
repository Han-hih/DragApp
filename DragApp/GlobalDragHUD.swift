import AppKit
import SwiftUI
import os

private let globalDragLogger = Logger(subsystem: "com.test.DragApp", category: "GlobalDrag")

@MainActor
final class GlobalDragCoordinator {
    private let viewModel: MenuBarViewModel
    private let panelController: GlobalActionPanelController
    private var globalMonitors: [Any] = []
    private var dragOrigin: CGPoint?
    
    init(viewModel: MenuBarViewModel) {
        self.viewModel = viewModel
        self.panelController = GlobalActionPanelController(viewModel: viewModel)
    }
    
    func start() {
        stop()
        globalDragLogger.info("Starting global drag monitors")
        
        globalMonitors = [
            NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown]) { [weak self] event in
                self?.handleMouseDown(event)
            },
            NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDragged]) { [weak self] event in
                self?.handleMouseDragged(event)
            },
            NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseUp]) { [weak self] event in
                self?.handleMouseUp(event)
            }
        ].compactMap { $0 }
    }
    
    func stop() {
        globalDragLogger.info("Stopping global drag monitors")
        globalMonitors.forEach { NSEvent.removeMonitor($0) }
        globalMonitors.removeAll()
    }
    
    private func handleMouseDown(_ event: NSEvent) {
        dragOrigin = NSEvent.mouseLocation
        globalDragLogger.debug("Mouse down at \(self.dragOrigin?.x ?? 0), \(self.dragOrigin?.y ?? 0)")
        panelController.hide()
    }
    
    private func handleMouseDragged(_ event: NSEvent) {
        guard let dragOrigin else { return }
        let currentLocation = NSEvent.mouseLocation
        let distance = hypot(currentLocation.x - dragOrigin.x, currentLocation.y - dragOrigin.y)
        globalDragLogger.debug("Mouse dragged distance \(distance, privacy: .public)")
        guard distance > 6 else { return }
        viewModel.hudVisible = false
    }
    
    private func handleMouseUp(_ event: NSEvent) {
        guard let dragOrigin else { return }
        defer { self.dragOrigin = nil }
        
        let currentLocation = NSEvent.mouseLocation
        let distance = hypot(currentLocation.x - dragOrigin.x, currentLocation.y - dragOrigin.y)
        globalDragLogger.debug("Mouse up distance \(distance, privacy: .public)")
        guard distance > 6 else { return }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.showHUD(near: NSEvent.mouseLocation)
        }
    }
    
    private func showHUD(near globalLocation: CGPoint) {
        let selectedText = viewModel.currentSelectedText() ?? viewModel.selectedText
        globalDragLogger.info("Attempting HUD with selected text length \(selectedText.count, privacy: .public)")
        guard !selectedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        viewModel.showGlobalHUD(with: selectedText)
        panelController.show(near: globalLocation)
    }
}

@MainActor
final class GlobalActionPanelController {
    private let panel: NSPanel
    private let viewModel: MenuBarViewModel
    
    init(viewModel: MenuBarViewModel) {
        self.viewModel = viewModel
        
        panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 58),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .statusBar
        panel.isFloatingPanel = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.contentViewController = NSHostingController(
            rootView: GlobalActionHUDView(viewModel: viewModel) { [weak self] in
                self?.hide()
            }
            .frame(width: 300, height: 58, alignment: .center)
        )
    }
    
    func show(near globalLocation: CGPoint) {
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(globalLocation) }) ?? NSScreen.main else {
            globalDragLogger.error("No screen found for HUD location")
            return
        }
        
        NSApp.activate(ignoringOtherApps: true)
        
        let size = panel.frame.size
        let visibleFrame = screen.visibleFrame
        let x = min(max(globalLocation.x - size.width / 2, visibleFrame.minX + 12), visibleFrame.maxX - size.width - 12)
        let y = min(max(globalLocation.y + 18, visibleFrame.minY + 12), visibleFrame.maxY - size.height - 12)
        
        globalDragLogger.info("Showing HUD at x=\(x, privacy: .public) y=\(y, privacy: .public)")
        panel.setFrame(NSRect(x: x, y: y, width: size.width, height: size.height), display: true)
        panel.orderFrontRegardless()
    }
    
    func hide() {
        globalDragLogger.info("Hiding HUD")
        panel.orderOut(nil)
        viewModel.hideGlobalHUD()
    }
}
