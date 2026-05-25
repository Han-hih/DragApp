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
            actionButtons
            permissionCard
            globalHudSection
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
    
    private var actionButtons: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("텍스트 액션")
                .font(.subheadline.weight(.semibold))
            
            TextField("텍스트 입력 또는 드래그 결과", text: $viewModel.selectedText)
                .textFieldStyle(.roundedBorder)
            
            HStack(spacing: 8) {
                actionButton(title: "복사") { viewModel.copyTextToClipboard() }
                actionButton(title: "붙여넣기") { viewModel.pasteTextIntoFrontApp() }
            }
            
            HStack(spacing: 8) {
                actionButton(title: "검색") { viewModel.searchText() }
                actionButton(title: "지도") { viewModel.openMaps() }
            }
        }
    }
    
    private var permissionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("시스템 권한")
                .font(.subheadline.weight(.semibold))
            
            Text(viewModel.accessibilityStatusMessage)
                .font(.caption)
                .foregroundStyle(.secondary)
            
            HStack(spacing: 8) {
                Button("Accessibility 권한 요청") {
                    viewModel.requestAccessibilityPermission()
                }
                .buttonStyle(.bordered)
                
                Button("설정 열기") {
                    viewModel.openAccessibilitySettings()
                }
                .buttonStyle(.bordered)
            }
            
            Button("앱 위치 Finder에서 열기") {
                viewModel.revealAppInFinder()
            }
            .buttonStyle(.bordered)
        }
        .padding(12)
        .background(Color(NSColor.windowBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var globalHudSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("전역 드래그 HUD")
                .font(.subheadline.weight(.semibold))
            Text("이제 다른 앱에서도 드래그를 감지해 커서 위에 가로 버튼 바를 띄워요.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(Color(NSColor.windowBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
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
    
    private func actionButton(title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(.borderedProminent)
    }
}
