import SwiftUI

@main
struct XiaoLiuRenApp: App {
    @StateObject private var journal = ReadingJournal()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(journal)
        }
    }
}
