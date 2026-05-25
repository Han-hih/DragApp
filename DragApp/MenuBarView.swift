//
//  ContentView.swift
//  DragApp
//
//  Created by 황인호 on 5/25/26.
//

import SwiftUI
import AppKit

struct MenuBarView: View {
    @ObservedObject var viewModel: MenuBarViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            footer
        }
        .frame(width: 300)
        .padding(16)
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("DragApp")
                .font(.headline)
            Text("백그라운드에서 실행되며 메뉴바에서 바로 사용할 수 있어요.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
    
    private var footer: some View {
        HStack {
            Spacer()
            Button("앱 종료") {
                NSApp.terminate(nil)
            }
            .buttonStyle(.borderless)
        }
        .font(.caption)
    }
}
