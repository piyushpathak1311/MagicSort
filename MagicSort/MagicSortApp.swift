import SwiftUI

@main
struct MagicSortApp: App {
    @State private var progressStore = ProgressStore()

    var body: some Scene {
        WindowGroup {
            LevelSelectView()
                .environment(progressStore)
        }
    }
}
