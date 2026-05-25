import SwiftUI

struct GlobalActionHUDView: View {
    @ObservedObject var viewModel: MenuBarViewModel
    let onClose: () -> Void
    
    var body: some View {
        HStack(spacing: 9) {
            HUDActionButton(title: "복사", systemImage: "doc.on.doc") {
                viewModel.copyTextToClipboard()
            }
            HUDActionButton(title: "붙여넣기", systemImage: "arrow.down.doc") {
                viewModel.pasteTextIntoFrontApp()
            }
            HUDActionButton(title: "검색", systemImage: "magnifyingglass") {
                viewModel.searchText()
            }
            HUDActionButton(title: "지도", systemImage: "map") {
                viewModel.openMaps()
            }
            HUDCloseButton(action: onClose)
        }
        .padding(.horizontal, 12)
        .frame(width: 252, height: 58)
        .background(.regularMaterial)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.18), radius: 14, y: 5)
    }
}

struct HUDActionButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .semibold))
                .symbolRenderingMode(.monochrome)
                .foregroundStyle(.primary)
                .frame(width: 36, height: 36)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .background(Circle().fill(Color.primary.opacity(0.08)))
        .overlay(Circle().strokeBorder(Color.primary.opacity(0.1), lineWidth: 1))
        .accessibilityLabel(Text(title))
        .accessibilityHint(Text("드래그한 텍스트에 대한 \(title) 작업을 실행합니다."))
        .help(title)
    }
}

struct HUDCloseButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 12, weight: .bold))
                .symbolRenderingMode(.monochrome)
                .foregroundStyle(.secondary)
                .frame(width: 36, height: 36)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .background(Circle().fill(Color.primary.opacity(0.08)))
        .overlay(Circle().strokeBorder(Color.primary.opacity(0.1), lineWidth: 1))
        .accessibilityLabel(Text("닫기"))
        .help("닫기")
    }
}
