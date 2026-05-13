import SwiftUI

@main
struct ChemEGETrainerApp: App {
    @StateObject private var auth = AuthManager()
    @StateObject private var practice = PracticeStore()
    @AppStorage("isDarkTheme") private var isDarkTheme = false
    @AppStorage("appScale") private var appScale = 0.92

    var body: some Scene {
        WindowGroup {
            GeometryReader { proxy in
                RootView()
                    .environmentObject(auth)
                    .environmentObject(practice)
                    .preferredColorScheme(isDarkTheme ? .dark : .light)
                    .frame(
                        width: max(1, proxy.size.width / appScale),
                        height: max(1, proxy.size.height / appScale),
                        alignment: .topLeading
                    )
                    .scaleEffect(appScale, anchor: .topLeading)
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
                    .clipped()
                    .task {
                        auth.load()
                        practice.attach(auth: auth)
                    }
            }
            .frame(minWidth: 880, minHeight: 600)
        }
        .commands {
            CommandMenu("Вид") {
                Button("Увеличить масштаб") {
                    appScale = min(1.20, appScale + 0.05)
                }
                .keyboardShortcut("+")

                Button("Уменьшить масштаб") {
                    appScale = max(0.80, appScale - 0.05)
                }
                .keyboardShortcut("-")

                Button("Масштаб 100%") {
                    appScale = 1.0
                }
                .keyboardShortcut("0")
            }
        }
        .windowStyle(.hiddenTitleBar)
    }
}
