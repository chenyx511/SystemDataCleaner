import CleanerCore
import SwiftUI

struct SidebarView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        VStack(spacing: 0) {
            DiskHeaderView(disk: state.disk, status: state.statusText)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.background.secondary.opacity(0.35))

            List(selection: $state.navigation) {
                Section(L10n.t("sidebar.categories")) {
                    sidebarRow(.overview)

                    ForEach(CleanupSection.sidebarOrder.filter { $0 != .reference }) { section in
                        sidebarRow(.section(section))
                    }
                }

                Section(L10n.t("sidebar.reference")) {
                    sidebarRow(.section(.reference))
                }
            }
            .listStyle(.sidebar)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.t("sidebar.selected", ByteFormat.string(state.selectedBytes)))
                    .font(.caption.weight(.medium))
                Text(L10n.t("sidebar.hint"))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(.bar)
        }
    }

    @ViewBuilder
    private func sidebarRow(_ item: NavigationItem) -> some View {
        let total: Int64 = {
            switch item {
            case .overview:
                return state.items.filter(\.isCleanable).reduce(0) { $0 + $1.bytes }
            case .section(let section):
                return state.sectionTotals[section] ?? 0
            }
        }()

        Label {
            HStack {
                Text(item.title)
                Spacer(minLength: 8)
                if total > 0 {
                    Text(ByteFormat.string(total))
                        .foregroundStyle(.secondary)
                        .font(.caption.monospacedDigit())
                }
            }
        } icon: {
            Image(systemName: item.symbol)
        }
        .tag(item)
        .contentShape(Rectangle())
    }
}

private struct DiskHeaderView: View {
    let disk: DiskSummary
    let status: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.t("app.name"))
                .font(.headline)

            ProgressView(value: usedRatio)
                .tint(usedRatio > 0.85 ? .orange : .accentColor)

            HStack {
                Text(L10n.t("disk.used", ByteFormat.string(disk.usedBytes)))
                Spacer()
                Text(L10n.t("disk.available", ByteFormat.string(disk.availableBytes)))
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Text(status)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
    }

    private var usedRatio: Double {
        guard disk.totalBytes > 0 else { return 0 }
        return min(1, Double(disk.usedBytes) / Double(disk.totalBytes))
    }
}
