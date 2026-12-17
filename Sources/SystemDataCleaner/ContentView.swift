import CleanerCore
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var languageManager: LanguageManager

    var body: some View {
        NavigationSplitView {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 240, ideal: 268, max: 320)
        } detail: {
            DetailView()
        }
        .id(state.localizationTick)
        .toolbar {
            ToolbarItem(placement: .navigation) {
                if state.navigation != .overview {
                    Button {
                        state.navigation = .overview
                    } label: {
                        Label(L10n.t("action.back_overview"), systemImage: "chevron.backward")
                    }
                    .help(L10n.t("action.back_overview"))
                }
            }

            ToolbarItemGroup(placement: .primaryAction) {
                if state.phase == .scanning || state.phase == .cleaning {
                    ProgressView()
                        .controlSize(.small)
                }

                Picker(L10n.t("language.title"), selection: languageBinding) {
                    ForEach(AppLanguage.allCases) { language in
                        Text(language.menuTitle).tag(language)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 140)

                Button {
                    state.scan()
                } label: {
                    Label(L10n.t("action.rescan"), systemImage: "arrow.clockwise")
                }
                .disabled(state.phase == .scanning || state.phase == .cleaning)
            }
        }
        .safeAreaInset(edge: .bottom) {
            CleanActionBar()
        }
        .onAppear {
            if state.phase == .idle {
                state.scan()
            }
        }
        .alert(L10n.t("confirm.title"), isPresented: $state.showConfirm) {
            Button(L10n.t("action.cancel"), role: .cancel) {}
            Button(L10n.t("action.clean_size", ByteFormat.string(state.selectedBytes)), role: .destructive) {
                state.performClean()
            }
        } message: {
            Text(confirmMessage)
        }
        .alert(
            L10n.t("error.title"),
            isPresented: Binding(
                get: { state.errorMessage != nil },
                set: { if !$0 { state.errorMessage = nil } }
            )
        ) {
            Button(L10n.t("action.ok"), role: .cancel) {}
        } message: {
            Text(state.errorMessage ?? "")
        }
    }

    private var languageBinding: Binding<AppLanguage> {
        Binding(
            get: { languageManager.language },
            set: { newValue in
                languageManager.setLanguage(newValue)
                state.refreshLocalization()
            }
        )
    }

    private var confirmMessage: String {
        var text = L10n.t("confirm.body", state.selectedItems.count, ByteFormat.string(state.selectedBytes))
        if state.selectedItems.contains(where: { $0.kind == .uninstallApp }) {
            text += "\n" + L10n.t("confirm.uninstall")
        }
        if state.selectedItems.contains(where: { $0.risk == .caution }) {
            text += "\n" + L10n.t("confirm.caution")
        }
        text += "\n" + L10n.t("confirm.footer")
        return text
    }
}

private struct CleanActionBar: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(
                    state.selectedItems.isEmpty
                        ? L10n.t("bar.none_selected")
                        : L10n.t("bar.selected_count", state.selectedItems.count)
                )
                .font(.headline)
                Text(
                    state.selectedItems.isEmpty
                        ? L10n.t("bar.hint_select")
                        : L10n.t("bar.hint_free", ByteFormat.string(state.selectedBytes))
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Button(L10n.t("action.select_safe")) {
                state.selectSafeDefaults()
            }
            .disabled(state.phase == .scanning || state.phase == .cleaning)

            Button {
                state.requestClean()
            } label: {
                Text(cleanButtonTitle)
                    .font(.body.weight(.semibold))
                    .frame(minWidth: 140)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .keyboardShortcut(.return, modifiers: [.command])
            .disabled(
                state.selectedItems.isEmpty
                    || state.phase == .scanning
                    || state.phase == .cleaning
            )
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(.bar)
        .overlay(alignment: .top) {
            Divider()
        }
    }

    private var cleanButtonTitle: String {
        if state.phase == .cleaning {
            return L10n.t("action.cleaning")
        }
        if state.selectedBytes > 0 {
            return L10n.t("action.clean_size", ByteFormat.string(state.selectedBytes))
        }
        return L10n.t("action.clean")
    }
}
