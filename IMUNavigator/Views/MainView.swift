import SwiftUI

struct MainView: View {
    @State private var selection = 0

    init() {
        #if DEBUG && targetEnvironment(simulator)
        let args = ProcessInfo.processInfo.arguments
        _selection = State(initialValue: args.contains("--preview-settings") ? 2 : args.contains("--preview-history") ? 1 : 0)
        #endif
    }

    var body: some View {
        TabView(selection:$selection) {
            DashboardView(isVisible:selection == 0)
                .tabItem { Label("导航",systemImage:"location.fill") }
                .tag(0)
            HistoryView(onNavigate:{ selection = 0 })
                .tabItem { Label("历史",systemImage:"clock") }
                .tag(1)
            SettingsView()
                .tabItem { Label("设置",systemImage:"gearshape") }
                .tag(2)
        }
        .symbolRenderingMode(.monochrome)
        .tint(Color.rayAccent)
    }
}
