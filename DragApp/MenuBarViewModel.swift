import Combine

final class MenuBarViewModel: ObservableObject {
    static let shared = MenuBarViewModel()
    
    @Published var selectedText: String = "예시 텍스트"
}
