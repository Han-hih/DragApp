//
//  DragAppApp.swift
//  DragApp
//
//  Created by 황인호 on 5/25/26.
//

import SwiftUI

@main
struct DragAppApp: App {
  @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
  @StateObject private var menuBarModel = MenuBarViewModel.shared
  
  var body: some Scene {
    MenuBarExtra("DragApp", systemImage: "cursorarrow.motionlines") {
      MenuBarView(viewModel: menuBarModel)
    }
    .menuBarExtraStyle(.window)
  }
}
