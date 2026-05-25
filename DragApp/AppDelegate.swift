//
//  AppDelegate.swift
//  DragApp
//
//  Created by 황인호 on 5/25/26.
//

import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
  private var globalDragCoordinator: GlobalDragCoordinator?
  
  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.setActivationPolicy(.accessory)
    globalDragCoordinator = GlobalDragCoordinator(viewModel: MenuBarViewModel.shared)
    globalDragCoordinator?.start()
  }
  
  func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    false
  }
}
