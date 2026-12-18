import AppKit
import CleanerCore
import SwiftUI

struct DetailView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        Group {
            if state.phase == .scanning && state.items.isEmpty {
                ProgressView(L10n.t("status.analyzing"))
                    .controlSize(.large)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                switch state.navigation {
                case .overview:
                    OverviewView()
                case .section(let section):
                    SectionDetailView(section: section)
                }
            }
        }
        .navigationTitle(state.navigation.title)
        .navigationSubtitle(subtitle)
    }

    private var subtitle: String {
        switch state.navigation {
        case .overview:
            return state.statusText
        case .section(let section):
            let rows = state.items(in: section)
            let total = rows.reduce(Int64(0)) { $0 + $1.bytes }
            if total > 0 {
                return L10n.t("section.count_bytes", rows.count, ByteFormat.string(total))
            }
            return L10n.t("section.count", rows.count)
        }
    }
}

struct OverviewView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let result = state.lastResult {
                    ResultBanner(result: result)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.t("overview.title"))
                        .font(.title2.weight(.semibold))
                    Text(L10n.t("overview.body"))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let systemDataNote = state.systemDataNote {
                    Text(systemDataNote)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }

                if let gapNote = state.gapNote {
                    Text(gapNote)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 220), spacing: 12)],
                    spacing: 12
                ) {
                    ForEach(CleanupSection.sidebarOrder) { section in
                        let total = state.sectionTotals[section] ?? 0
                        Button {
                            state.navigation = .section(section)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: section.symbol)
                                    .font(.title2)
                                    .frame(width: 36)
                                    .foregroundStyle(.tint)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(section.title)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    Text(total > 0 ? ByteFormat.string(total) : "—")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(14)
                            .background(.background.secondary, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }

                if !state.warnings.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L10n.t("overview.tips"))
                            .font(.headline)
                        ForEach(state.warnings, id: \.self) { warning in
                            Text("• \(warning)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding(24)
            .padding(.bottom, 96)
            .frame(maxWidth: 900, alignment: .leading)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

struct SectionDetailView: View {
    @EnvironmentObject private var state: AppState
    let section: CleanupSection

    private var rows: [CleanupItem] {
        state.items(in: section)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    state.navigation = .overview
                } label: {
                    Label(L10n.t("action.back_overview"), systemImage: "chevron.left")
                }
                .buttonStyle(.borderless)

                Spacer()

                if section != .reference {
                    Button(L10n.t("action.select_all")) { state.selectAll(in: section) }
                        .buttonStyle(.borderless)
                    Button(L10n.t("action.deselect_all")) { state.deselectAll(in: section) }
                        .buttonStyle(.borderless)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)

            Divider()

            if let result = state.lastResult, state.phase == .finished {
                ResultBanner(result: result)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
            }

            if rows.isEmpty {
                ContentUnavailableView(
                    L10n.t("section.empty.title"),
                    systemImage: section.symbol,
                    description: Text(L10n.t("section.empty.body"))
                )
            } else {
                List {
                    ForEach(rows) { item in
                        CleanupRow(item: item)
                    }
                    Color.clear
                        .frame(height: 96)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .accessibilityHidden(true)
                }
                .listStyle(.inset(alternatesRowBackgrounds: true))
                .scrollContentBackground(.hidden)
                .safeAreaPadding(.bottom, 8)
            }
        }
    }
}

struct CleanupRow: View {
    @EnvironmentObject private var state: AppState
    let item: CleanupItem
    @State private var expanded = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if item.isCleanable {
                Toggle("", isOn: Binding(
                    get: { state.selection.contains(item.id) },
                    set: { on in
                        if on { state.selection.insert(item.id) }
                        else { state.selection.remove(item.id) }
                    }
                ))
                .labelsHidden()
                .padding(.top, 4)
            } else {
                Image(systemName: "info.circle")
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
                    .frame(width: 20)
            }

            ItemGlyph(item: item, tint: iconColor)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(item.name)
                        .font(.body.weight(.medium))
                    RiskBadge(risk: item.risk)
                    Spacer()
                    Text(sizeText)
                        .font(.body.monospacedDigit())
                        .foregroundStyle(.secondary)
                }

                Text(item.summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(item.detail)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(expanded ? nil : 1)

                if !item.breakdown.isEmpty {
                    DisclosureGroup(isExpanded: $expanded) {
                        ForEach(item.breakdown.prefix(30)) { line in
                            HStack {
                                Text(line.name)
                                Spacer()
                                Text(ByteFormat.string(line.bytes))
                                    .foregroundStyle(.secondary)
                            }
                            .font(.caption)
                        }
                        if item.breakdown.count > 30 {
                            Text(L10n.t("breakdown.more", item.breakdown.count - 30))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    } label: {
                        Text(L10n.t("breakdown.contains", item.breakdown.count))
                            .font(.caption)
                    }
                }

                if !item.snapshotDates.isEmpty {
                    DisclosureGroup(L10n.t("snapshots.list", item.snapshotDates.count)) {
                        ForEach(item.snapshotDates, id: \.self) { date in
                            Text(date)
                                .font(.caption.monospaced())
                        }
                    }
                    .font(.caption)
                }
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            state.toggle(item)
        }
    }

    private var sizeText: String {
        if let countText = item.countText, item.bytes == 0 {
            return countText
        }
        if let countText = item.countText {
            return "\(ByteFormat.string(item.bytes)) · \(countText)"
        }
        return ByteFormat.string(item.bytes)
    }

    private var iconColor: Color {
        switch item.risk {
        case .safe: return .accentColor
        case .caution: return .orange
        case .info: return .secondary
        }
    }
}

struct ItemGlyph: View {
    let item: CleanupItem
    let tint: Color

    var body: some View {
        Group {
            if let appURL = appURL, let nsImage = appIcon(for: appURL) {
                Image(nsImage: nsImage)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
            } else {
                Image(systemName: item.symbol)
                    .font(.title3)
                    .foregroundStyle(tint)
            }
        }
        .frame(width: 28, height: 28)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    private var appURL: URL? {
        if item.kind == .uninstallApp, let url = item.urls.first, url.pathExtension == "app" {
            return url
        }
        if let url = item.urls.first, url.pathExtension == "app" {
            return url
        }
        return nil
    }

    private func appIcon(for url: URL) -> NSImage? {
        let image = NSWorkspace.shared.icon(forFile: url.path)
        image.size = NSSize(width: 64, height: 64)
        return image
    }
}

struct RiskBadge: View {
    let risk: Risk

    var body: some View {
        Text(risk.title)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color.opacity(0.15), in: Capsule())
            .foregroundStyle(color)
    }

    private var color: Color {
        switch risk {
        case .safe: return .green
        case .caution: return .orange
        case .info: return .secondary
        }
    }
}

struct ResultBanner: View {
    let result: CleanResult

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(
                L10n.t("result.banner", result.cleanedCount, ByteFormat.string(result.freedBytes)),
                systemImage: "checkmark.circle.fill"
            )
            .foregroundStyle(.green)
            .font(.headline)

            if !result.failures.isEmpty {
                ForEach(result.failures) { failure in
                    Text("\(failure.title)：\(failure.message)")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }

            ForEach(result.notes, id: \.self) { note in
                Text(note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
