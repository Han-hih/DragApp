import SwiftUI

struct GlobalActionHUDView: View {
    @ObservedObject var viewModel: MenuBarViewModel
    let onClose: () -> Void
    
    var body: some View {
        HStack(spacing: 8) {
            actionButton(title: "복사") { viewModel.copyTextToClipboard() }
            actionButton(title: "붙여넣기") { viewModel.pasteTextIntoFrontApp() }
            actionButton(title: "검색") { viewModel.searchText() }
            actionButton(title: "지도") { viewModel.openMaps() }
            closeButton
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(width: 300, height: 58)
        .background(.ultraThinMaterial)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
    }
    
    private func actionButton(title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(.borderless)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 4)
            .help(title)
    }
    
    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.caption2.weight(.bold))
        }
        .buttonStyle(.borderless)
        .foregroundStyle(.secondary)
        .accessibilityLabel(Text("닫기"))
        .help("닫기")
    }
}
