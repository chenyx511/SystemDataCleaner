import CleanerCore
import SwiftUI

@main
struct SystemDataCleanerApp: App {
    @StateObject private var state = AppState()
    @StateObject private var languageManager = LanguageManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(state)
                .environmentObject(languageManager)
                .frame(minWidth: 980, minHeight: 640)
        }
        .windowStyle(.automatic)
        .defaultSize(width: 1100, height: 720)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandMenu(L10n.t("menu.clean")) {
                Button(L10n.t("action.rescan")) {
                    state.scan()
                }
                .keyboardShortcut("r", modifiers: [.command])

                Button(L10n.t("action.back_overview")) {
                    state.navigation = .overview
                }
                .keyboardShortcut("[", modifiers: [.command])

                Button(L10n.t("action.clean_selected")) {
                    state.requestClean()
                }
                .keyboardShortcut(.return, modifiers: [.command])
                .disabled(state.selectedItems.isEmpty || state.phase == .scanning || state.phase == .cleaning)
            }

            CommandMenu(L10n.t("language.title")) {
                ForEach(AppLanguage.allCases) { language in
                    Button(language.menuTitle) {
                        languageManager.setLanguage(language)
                        state.refreshLocalization()
                    }
                }
            }
        }
    }
}
