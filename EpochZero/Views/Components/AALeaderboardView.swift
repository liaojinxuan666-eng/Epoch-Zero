import SwiftUI

// MARK: - Artificial Analysis (AA) Horizontal Comparison Leaderboard & Interactive PK UI

struct AALeaderboardView: View {
    @EnvironmentObject var engine: GameEngine

    private enum AAViewMode: Int, CaseIterable, Identifiable {
        case table = 0
        case pareto = 1
        case bars = 2

        var id: Int { rawValue }

        var title: String {
            switch self {
            case .table: return "横向对比表"
            case .pareto: return "帕累托象限"
            case .bars: return "横向柱状图"
            }
        }

        var icon: String {
            switch self {
            case .table: return "tablecells"
            case .pareto: return "dot.scope"
            case .bars: return "chart.bar.xaxis"
            }
        }
    }

    private enum AAFilterOption: String, CaseIterable, Identifiable {
        case all = "全部"
        case player = "我方"
        case closed = "闭源"
        case open = "开源"
        case reasoning = "推理"
        case flagshipOnly = "仅看各厂旗舰"

        var id: String { rawValue }
    }

    @State private var viewMode: AAViewMode = .table
    @State private var sortMetric: AASortMetric = .intelligence
    @State private var sortAscending: Bool = false
    @State private var searchText: String = ""
    @State private var activeFilter: AAFilterOption = .all
    @State private var showAllRows: Bool = false
    @State private var pinnedPKIds: [String] = []
    @State private var showPKSheet: Bool = false
    @State private var selectedParetoId: String? = nil

    // Pixel-synchronized dimensions for the sticky-left AA comparison table
    private let leftColumnWidth: CGFloat = 150
    private let tableHeaderHeight: CGFloat = 38
    private let tableRowHeight: CGFloat = 58
    private let defaultVisibleLimit: Int = 20

    var body: some View {
        let intelligenceBaseline = engine.aaLeaderboard(sortBy: .intelligence, ascending: false)
        let sortedEntries = (sortMetric == .intelligence && !sortAscending)
            ? intelligenceBaseline
            : engine.aaLeaderboard(sortBy: sortMetric, ascending: sortAscending)
        let filteredEntries = applyFilters(to: sortedEntries, baseline: intelligenceBaseline)
        let entryLookup = Dictionary(
            intelligenceBaseline.map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        let pinnedEntries = pinnedPKIds.compactMap { entryLookup[$0] }

        VStack(alignment: .leading, spacing: 12) {
            headerAndKPICard(allEntries: intelligenceBaseline)

            searchAndFilterCard(allEntries: intelligenceBaseline)

            pkControlStrip(
                allEntries: intelligenceBaseline,
                pinnedEntries: pinnedEntries
            )

            viewModeSwitcher

            switch viewMode {
            case .table:
                horizontalTableSection(
                    entries: filteredEntries,
                    allEntries: intelligenceBaseline
                )
            case .pareto:
                paretoQuadrantSection(
                    entries: filteredEntries,
                    allEntries: intelligenceBaseline
                )
            case .bars:
                horizontalBarChartSection(
                    entries: filteredEntries
                )
            }
        }
        .sheet(isPresented: $showPKSheet) {
            AAModelPKSheet(
                pinnedIds: $pinnedPKIds,
                allEntries: intelligenceBaseline
            )
        }
    }

    // MARK: - 1. Header & Live KPI Strip

    private func headerAndKPICard(allEntries: [AALeaderboardEntry]) -> some View {
        let labCount = Set(allEntries.map(\.companyId)).count
        let topEntry = allEntries.first
        let playerBest: (rank: Int, entry: AALeaderboardEntry)? = allEntries.enumerated().first(where: { $0.element.isPlayer }).map { ($0.offset + 1, $0.element) }
        let avgPrice: Double = allEntries.isEmpty
            ? 0.0
            : allEntries.reduce(0.0) { $0 + $1.pricePerMillion } / Double(allEntries.count)
        let avgSpeed: Double = allEntries.isEmpty
            ? 0.0
            : allEntries.reduce(0.0) { $0 + $1.tokensPerSec } / Double(allEntries.count)

        return GlassCard(accentBorder: TerminalTheme.accentCyan.opacity(0.6)) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [TerminalTheme.accentCyan.opacity(0.28), TerminalTheme.accentPurple.opacity(0.28)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 34, height: 34)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .stroke(TerminalTheme.accentCyan.opacity(0.45), lineWidth: 1)
                            )
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(TerminalTheme.accentCyan)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Artificial Analysis · 全球模型横向对比")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(TerminalTheme.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)

                        HStack(spacing: 6) {
                            Text("\(allEntries.count) 款模型 · \(labCount) 家厂商")
                                .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                                .foregroundColor(TerminalTheme.textSecondary)
                            Text("·")
                                .foregroundColor(TerminalTheme.textSecondary)
                            Text(engine.state.dateString)
                                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                                .foregroundColor(TerminalTheme.accentCyan)
                        }
                    }

                    Spacer(minLength: 4)
                }

                HStack(spacing: 6) {
                    TagPill(text: "题库 \(engine.state.aaBenchmarkSuiteName)", color: TerminalTheme.accentPurple)
                    Spacer()
                    Text("独立盲测 · 智力 / 速度 / 延迟 / 价格")
                        .font(.system(size: 10))
                        .foregroundColor(TerminalTheme.textSecondary)
                        .lineLimit(1)
                }

                // Live 3-column KPI strip
                HStack(spacing: 8) {
                    kpiTile(
                        icon: "crown.fill",
                        iconColor: TerminalTheme.accentAmber,
                        label: "全球第一",
                        primary: topEntry?.modelName ?? "—",
                        primaryColor: .white,
                        secondary: topEntry.map { "AA \($0.intelligenceIndex) · \($0.shortCompanyName)" } ?? "暂无数据",
                        accentDotHex: topEntry?.providerColorHex
                    )

                    kpiTile(
                        icon: "sparkles",
                        iconColor: TerminalTheme.accentCyan,
                        label: "我方最高排名",
                        primary: playerBest.map { "#\($0.rank) / \(allEntries.count)" } ?? "未上榜",
                        primaryColor: playerBest != nil ? TerminalTheme.accentCyan : TerminalTheme.textSecondary,
                        secondary: playerBest.map { "\($0.entry.modelName) · AA \($0.entry.intelligenceIndex)" } ?? "发布模型参与评测",
                        accentDotHex: playerBest?.entry.providerColorHex
                    )

                    kpiTile(
                        icon: "bolt.fill",
                        iconColor: TerminalTheme.accentGreen,
                        label: "均价参考",
                        primary: formatPrice(avgPrice),
                        primaryColor: TerminalTheme.accentGreen,
                        secondary: "均速 \(Int(avgSpeed.rounded())) t/s",
                        accentDotHex: nil
                    )
                }
            }
        }
    }

    private func kpiTile(
        icon: String,
        iconColor: Color,
        label: String,
        primary: String,
        primaryColor: Color,
        secondary: String,
        accentDotHex: String?
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundColor(iconColor)
                Text(label)
                    .font(.system(size: 9.5, weight: .semibold))
                    .foregroundColor(TerminalTheme.textSecondary)
                    .lineLimit(1)
            }

            HStack(spacing: 4) {
                if let hex = accentDotHex {
                    Circle()
                        .fill(TerminalTheme.color(hex: hex))
                        .frame(width: 6, height: 6)
                }
                Text(primary)
                    .font(.system(size: 11.5, weight: .black, design: .monospaced))
                    .foregroundColor(primaryColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }

            Text(secondary)
                .font(.system(size: 9, design: .monospaced))
                .foregroundColor(TerminalTheme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .background(TerminalTheme.background.opacity(0.9))
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .stroke(TerminalTheme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
    }

    // MARK: - 2. Search & Filter Bar

    private func searchAndFilterCard(allEntries: [AALeaderboardEntry]) -> some View {
        let playerCount = allEntries.filter(\.isPlayer).count

        return VStack(spacing: 8) {
            // Compact search field
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(TerminalTheme.textSecondary)

                TextField("搜索模型或厂商（如 GPT / Claude / DeepSeek / 旗舰）", text: $searchText)
                    .font(.system(size: 12.5))
                    .foregroundColor(.white)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)

                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                        Haptics.light()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .background(TerminalTheme.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(
                        searchText.isEmpty ? TerminalTheme.border : TerminalTheme.accentCyan.opacity(0.5),
                        lineWidth: 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            // Horizontal filter pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(AAFilterOption.allCases) { option in
                        let isSelected = activeFilter == option
                        let pillColor = filterColor(for: option)
                        let title: String = {
                            if option == .player && playerCount > 0 {
                                return "\(option.rawValue) (\(playerCount))"
                            }
                            return option.rawValue
                        }()

                        Button {
                            Haptics.light()
                            activeFilter = option
                            showAllRows = false
                        } label: {
                            Text(title)
                                .font(.system(size: 11, weight: isSelected ? .bold : .semibold))
                                .foregroundColor(isSelected ? .black : TerminalTheme.textPrimary.opacity(0.88))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(isSelected ? pillColor : TerminalTheme.surface)
                                .overlay(
                                    Capsule()
                                        .stroke(isSelected ? pillColor : TerminalTheme.border, lineWidth: 1)
                                )
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func filterColor(for option: AAFilterOption) -> Color {
        switch option {
        case .all: return TerminalTheme.accentCyan
        case .player: return TerminalTheme.accentCyan
        case .closed: return TerminalTheme.accentPurple
        case .open: return TerminalTheme.accentGreen
        case .reasoning: return TerminalTheme.accentPurple
        case .flagshipOnly: return TerminalTheme.accentAmber
        }
    }

    // MARK: - Quick PK Shortcut & Pinned Tray

    private func pkControlStrip(
        allEntries: [AALeaderboardEntry],
        pinnedEntries: [AALeaderboardEntry]
    ) -> some View {
        let hasPlayerModel = allEntries.contains(where: \.isPlayer)

        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Button {
                    triggerQuickPK(allEntries: allEntries)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.system(size: 10.5, weight: .bold))
                        Text(hasPlayerModel ? "我方旗舰 vs 榜首 PK" : "榜首 Top 3 横向 PK")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        LinearGradient(
                            colors: [TerminalTheme.accentAmber, TerminalTheme.accentAmber.opacity(0.82)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(allEntries.count < 2)
                .opacity(allEntries.count < 2 ? 0.45 : 1.0)

                Spacer()

                if pinnedEntries.isEmpty {
                    Text("点选列表 PK 最多 4 款")
                        .font(.system(size: 10.5, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                } else {
                    Button {
                        Haptics.medium()
                        showPKSheet = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 11))
                            Text("对比 (\(pinnedEntries.count)/4)")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(.black)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(TerminalTheme.accentCyan)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        Haptics.light()
                        pinnedPKIds.removeAll()
                    } label: {
                        Text("清空")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundColor(TerminalTheme.textSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(TerminalTheme.surface)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }

            if !pinnedEntries.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(pinnedEntries) { entry in
                            HStack(spacing: 5) {
                                Circle()
                                    .fill(TerminalTheme.color(hex: entry.providerColorHex))
                                    .frame(width: 6, height: 6)
                                Text(entry.modelName)
                                    .font(.system(size: 10.5, weight: .semibold))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                Button {
                                    togglePK(id: entry.id)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.system(size: 11))
                                        .foregroundColor(TerminalTheme.textSecondary)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(TerminalTheme.accentAmber.opacity(0.14))
                            .overlay(
                                Capsule()
                                    .stroke(TerminalTheme.accentAmber.opacity(0.55), lineWidth: 1)
                            )
                            .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }

    // MARK: - 3. View Mode Segmented Switcher

    private var viewModeSwitcher: some View {
        HStack(spacing: 4) {
            ForEach(AAViewMode.allCases) { mode in
                let isSelected = viewMode == mode
                Button {
                    Haptics.light()
                    viewMode = mode
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: mode.icon)
                            .font(.system(size: 11, weight: .bold))
                        Text(mode.title)
                            .font(.system(size: 11.5, weight: isSelected ? .bold : .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundColor(isSelected ? .black : TerminalTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(isSelected ? TerminalTheme.accentCyan : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(TerminalTheme.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(TerminalTheme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    // MARK: - Mode 0: Sticky-Left Horizontal Comparison Table

    private func horizontalTableSection(
        entries: [AALeaderboardEntry],
        allEntries: [AALeaderboardEntry]
    ) -> some View {
        let visibleEntries = showAllRows ? entries : Array(entries.prefix(defaultVisibleLimit))
        let maxSpeed = max(120.0, allEntries.map(\.tokensPerSec).max() ?? 200.0)
        let bestValuePrice = bestValueThreshold(in: allEntries)
        let topElo = allEntries.map(\.elo).max() ?? 0

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text("← 左右滑动查看全部 9 项指标 · 点击表头排序 →")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(TerminalTheme.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer()
                HStack(spacing: 3) {
                    Text(sortMetric.rawValue)
                        .font(.system(size: 10, weight: .bold))
                    Image(systemName: sortArrowIcon(for: sortMetric))
                        .font(.system(size: 8.5, weight: .bold))
                }
                .foregroundColor(TerminalTheme.accentCyan)
                .padding(.horizontal, 7)
                .padding(.vertical, 2.5)
                .background(TerminalTheme.accentCyan.opacity(0.14))
                .clipShape(Capsule())
            }

            if entries.isEmpty {
                emptyFilterCard
            } else {
                // Pixel-synchronized two-column table: Sticky Left + Horizontal Scrollable Right
                HStack(alignment: .top, spacing: 0) {
                    // Sticky Left Column
                    VStack(spacing: 0) {
                        stickyLeftHeader
                        ForEach(Array(visibleEntries.enumerated()), id: \.element.id) { idx, entry in
                            stickyLeftRow(rank: idx + 1, index: idx, entry: entry)
                        }
                    }
                    .frame(width: leftColumnWidth)

                    // Crisp divider separating frozen column from scrollable metrics
                    Rectangle()
                        .fill(TerminalTheme.accentCyan.opacity(0.22))
                        .frame(width: 1)

                    // Right Horizontally Scrollable 9-Metric Table
                    ScrollView(.horizontal, showsIndicators: true) {
                        VStack(spacing: 0) {
                            scrollableTableHeader
                            ForEach(Array(visibleEntries.enumerated()), id: \.element.id) { idx, entry in
                                scrollableTableRow(
                                    index: idx,
                                    entry: entry,
                                    maxSpeed: maxSpeed,
                                    bestValuePrice: bestValuePrice,
                                    topElo: topElo
                                )
                            }
                        }
                    }
                }
                .background(TerminalTheme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(TerminalTheme.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                if entries.count > defaultVisibleLimit {
                    expandToggleButton(totalCount: entries.count)
                }
            }
        }
    }

    private var stickyLeftHeader: some View {
        HStack(spacing: 4) {
            Text("模型 / 厂商")
                .font(.system(size: 10.5, weight: .bold))
                .foregroundColor(TerminalTheme.textSecondary)
            Spacer()
            Text("PK")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(TerminalTheme.accentAmber)
        }
        .padding(.horizontal, 9)
        .frame(width: leftColumnWidth, height: tableHeaderHeight)
        .background(TerminalTheme.surfaceElevated)
        .overlay(
            Rectangle()
                .fill(TerminalTheme.border)
                .frame(height: 1),
            alignment: .bottom
        )
    }

    private func stickyLeftRow(rank: Int, index: Int, entry: AALeaderboardEntry) -> some View {
        let isPinned = pinnedPKIds.contains(entry.id)
        let providerColor = TerminalTheme.color(hex: entry.providerColorHex)
        let rowBg = rowBackgroundColor(entry: entry, isPinned: isPinned, index: index)

        return HStack(spacing: 0) {
            // Provider color vertical bar
            Rectangle()
                .fill(entry.isPlayer ? TerminalTheme.accentCyan : providerColor)
                .frame(width: 3)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text("#\(rank)")
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .foregroundColor(rankColor(rank))
                        .frame(minWidth: 20, alignment: .leading)

                    Text(entry.modelName)
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(entry.isPlayer ? TerminalTheme.accentCyan : .white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Spacer(minLength: 2)

                    Button {
                        togglePK(id: entry.id)
                    } label: {
                        Image(systemName: isPinned ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(isPinned ? TerminalTheme.accentAmber : TerminalTheme.textSecondary.opacity(0.65))
                            .frame(width: 22, height: 22)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                HStack(spacing: 4) {
                    Circle()
                        .fill(providerColor)
                        .frame(width: 5.5, height: 5.5)

                    Text(entry.shortCompanyName)
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundColor(TerminalTheme.textSecondary)
                        .lineLimit(1)

                    if entry.isPlayer {
                        microBadge("我方", color: TerminalTheme.accentCyan)
                    } else if entry.isReasoning {
                        microBadge("推理", color: TerminalTheme.accentPurple)
                    } else if entry.isOpenSource {
                        microBadge("开源", color: TerminalTheme.accentGreen)
                    } else if !entry.tierLabel.isEmpty {
                        microBadge(entry.tierLabel, color: TerminalTheme.textSecondary)
                    }
                }
            }
            .padding(.leading, 6)
            .padding(.trailing, 5)
        }
        .frame(width: leftColumnWidth, height: tableRowHeight)
        .background(rowBg)
        .overlay(rowHighlightOverlay(entry: entry, isPinned: isPinned))
        .overlay(
            Rectangle()
                .fill(TerminalTheme.border.opacity(0.7))
                .frame(height: 0.75),
            alignment: .bottom
        )
        .clipped()
    }

    private var scrollableTableHeader: some View {
        HStack(spacing: 0) {
            sortableHeaderCell(title: "综合智力", metric: .intelligence, width: 96)
            sortableHeaderCell(title: "编程", metric: .coding, width: 76)
            sortableHeaderCell(title: "数学", metric: .math, width: 76)
            sortableHeaderCell(title: "速度", metric: .speed, width: 94)
            sortableHeaderCell(title: "首字延迟", metric: .latency, width: 78)
            sortableHeaderCell(title: "混合价格", metric: .price, width: 100)
            sortableHeaderCell(title: "上下文", metric: .context, width: 66)
            staticHeaderCell(title: "Elo", width: 64)
            staticHeaderCell(title: "许可", width: 76)
        }
        .frame(height: tableHeaderHeight)
        .background(TerminalTheme.surfaceElevated)
        .overlay(
            Rectangle()
                .fill(TerminalTheme.border)
                .frame(height: 1),
            alignment: .bottom
        )
    }

    private func sortableHeaderCell(title: String, metric: AASortMetric, width: CGFloat) -> some View {
        let isActive = sortMetric == metric
        return Button {
            Haptics.light()
            if sortMetric == metric {
                sortAscending.toggle()
            } else {
                sortMetric = metric
                sortAscending = false
            }
        } label: {
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                HStack(spacing: 3) {
                    Text(title)
                        .font(.system(size: 10.5, weight: isActive ? .bold : .semibold))
                        .foregroundColor(isActive ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
                        .lineLimit(1)
                    if isActive {
                        Image(systemName: sortArrowIcon(for: metric))
                            .font(.system(size: 8.5, weight: .black))
                            .foregroundColor(TerminalTheme.accentCyan)
                    }
                }
                Spacer(minLength: 0)
                Rectangle()
                    .fill(isActive ? TerminalTheme.accentCyan : Color.clear)
                    .frame(height: 2)
            }
            .frame(width: width, height: tableHeaderHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func staticHeaderCell(title: String, width: CGFloat) -> some View {
        Text(title)
            .font(.system(size: 10.5, weight: .semibold))
            .foregroundColor(TerminalTheme.textSecondary)
            .frame(width: width, height: tableHeaderHeight)
    }

    private func scrollableTableRow(
        index: Int,
        entry: AALeaderboardEntry,
        maxSpeed: Double,
        bestValuePrice: Double,
        topElo: Int
    ) -> some View {
        let isPinned = pinnedPKIds.contains(entry.id)
        let rowBg = rowBackgroundColor(entry: entry, isPinned: isPinned, index: index)
        let providerColor = entry.isPlayer ? TerminalTheme.accentCyan : TerminalTheme.color(hex: entry.providerColorHex)
        let isBestValue = entry.pricePerMillion <= bestValuePrice

        return HStack(spacing: 0) {
            // 1. 综合智力 (AA Index 0-100 + colored horizontal progress bar)
            metricBarCell(
                valueText: "\(entry.intelligenceIndex)",
                suffix: "/100",
                ratio: Double(entry.intelligenceIndex) / 100.0,
                barColor: providerColor,
                valueColor: entry.intelligenceIndex >= 85 ? TerminalTheme.accentCyan : .white,
                width: 96,
                isHighlightedColumn: sortMetric == .intelligence
            )

            // 2. 编程 (Coding Index + mini bar)
            metricBarCell(
                valueText: "\(entry.codingIndex)",
                suffix: nil,
                ratio: Double(entry.codingIndex) / 100.0,
                barColor: TerminalTheme.accentCyan,
                valueColor: entry.codingIndex >= 85 ? TerminalTheme.accentCyan : .white.opacity(0.92),
                width: 76,
                isHighlightedColumn: sortMetric == .coding
            )

            // 3. 数学 (Math Index + mini bar)
            metricBarCell(
                valueText: "\(entry.mathIndex)",
                suffix: nil,
                ratio: Double(entry.mathIndex) / 100.0,
                barColor: TerminalTheme.accentPurple,
                valueColor: entry.mathIndex >= 85 ? TerminalTheme.accentPurple : .white.opacity(0.92),
                width: 76,
                isHighlightedColumn: sortMetric == .math
            )

            // 4. 速度 (xxx t/s + cyan/green speed bar)
            let speedRatio = min(1.0, max(0.08, sqrt(max(1.0, entry.tokensPerSec) / maxSpeed)))
            let speedColor: Color = entry.tokensPerSec >= 200
                ? TerminalTheme.accentGreen
                : (entry.tokensPerSec >= 90 ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
            metricBarCell(
                valueText: "\(Int(entry.tokensPerSec.rounded()))",
                suffix: " t/s",
                ratio: speedRatio,
                barColor: entry.tokensPerSec >= 180 ? TerminalTheme.accentGreen : TerminalTheme.accentCyan,
                valueColor: speedColor,
                width: 94,
                isHighlightedColumn: sortMetric == .speed
            )

            // 5. 首字延迟 (TTFT: green <0.8s, amber 0.8-2.5s, red >2.5s)
            let ttftCol = ttftColor(entry.ttftSeconds)
            VStack(spacing: 3) {
                Text(String(format: "%.2fs", entry.ttftSeconds))
                    .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ttftCol)
                Text(ttftLabel(entry.ttftSeconds))
                    .font(.system(size: 8.5, weight: .semibold))
                    .foregroundColor(ttftCol.opacity(0.85))
            }
            .frame(width: 78, height: tableRowHeight)
            .background(sortMetric == .latency ? TerminalTheme.accentCyan.opacity(0.06) : Color.clear)

            // 6. 混合价格 ($x.xx/1M + 入/出 subtext + best value highlight)
            VStack(spacing: 2.5) {
                HStack(spacing: 3) {
                    Text(formatPrice(entry.pricePerMillion))
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(isBestValue ? TerminalTheme.accentGreen : .white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                Text("入\(shortPrice(entry.inputPricePer1M)) 出\(shortPrice(entry.outputPricePer1M))")
                    .font(.system(size: 8.5, design: .monospaced))
                    .foregroundColor(isBestValue ? TerminalTheme.accentGreen.opacity(0.85) : TerminalTheme.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 4)
            .frame(width: 100, height: tableRowHeight)
            .background(sortMetric == .price ? TerminalTheme.accentCyan.opacity(0.06) : Color.clear)

            // 7. 上下文 (context pill)
            let ctxColor: Color = entry.contextTokensK >= 1000
                ? TerminalTheme.accentPurple
                : (entry.contextTokensK >= 200 ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
            VStack {
                Text(entry.contextWindow)
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ctxColor)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(ctxColor.opacity(0.15))
                    .clipShape(Capsule())
            }
            .frame(width: 66, height: tableRowHeight)
            .background(sortMetric == .context ? TerminalTheme.accentCyan.opacity(0.06) : Color.clear)

            // 8. Elo (monospace)
            VStack(spacing: 2) {
                Text("\(entry.elo)")
                    .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                    .foregroundColor(entry.elo >= topElo && topElo > 0 ? TerminalTheme.accentAmber : .white.opacity(0.9))
                Text("Arena")
                    .font(.system(size: 8, design: .monospaced))
                    .foregroundColor(TerminalTheme.textSecondary)
            }
            .frame(width: 64, height: tableRowHeight)

            // 9. 许可 (开源/闭源 + 已并购 if acquired)
            VStack(spacing: 3) {
                microBadge(
                    entry.isOpenSource ? "开源" : "闭源",
                    color: entry.isOpenSource ? TerminalTheme.accentGreen : TerminalTheme.accentCyan.opacity(0.85)
                )
                if entry.isAcquiredLab {
                    microBadge("已并购", color: TerminalTheme.accentAmber)
                }
            }
            .frame(width: 76, height: tableRowHeight)
        }
        .frame(height: tableRowHeight)
        .background(rowBg)
        .overlay(rowHighlightOverlay(entry: entry, isPinned: isPinned))
        .overlay(
            Rectangle()
                .fill(TerminalTheme.border.opacity(0.7))
                .frame(height: 0.75),
            alignment: .bottom
        )
    }

    private func metricBarCell(
        valueText: String,
        suffix: String?,
        ratio: Double,
        barColor: Color,
        valueColor: Color,
        width: CGFloat,
        isHighlightedColumn: Bool
    ) -> some View {
        let clamped = min(1.0, max(0.05, ratio))
        let barTrackWidth = max(24, width - 20)

        return VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text(valueText)
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .foregroundColor(valueColor)
                if let suffix = suffix {
                    Text(suffix)
                        .font(.system(size: 8.5, weight: .medium, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
            }
            .lineLimit(1)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(TerminalTheme.surfaceElevated)
                    .frame(width: barTrackWidth, height: 4.5)
                Capsule()
                    .fill(barColor)
                    .frame(width: max(4, barTrackWidth * clamped), height: 4.5)
            }
        }
        .padding(.horizontal, 10)
        .frame(width: width, height: tableRowHeight, alignment: .leading)
        .background(isHighlightedColumn ? TerminalTheme.accentCyan.opacity(0.06) : Color.clear)
    }

    // MARK: - Mode 1: Pareto Quadrant (Intelligence vs. Log Price Scatter Plot)

    private func paretoQuadrantSection(
        entries: [AALeaderboardEntry],
        allEntries: [AALeaderboardEntry]
    ) -> some View {
        let frontier = computeParetoFrontier(entries: entries)
        let frontierIds = Set(frontier.map(\.id))
        let selectedEntry: AALeaderboardEntry? = {
            if let sid = selectedParetoId, let match = entries.first(where: { $0.id == sid }) {
                return match
            }
            return entries.first(where: \.isPlayer) ?? frontier.last ?? entries.first
        }()

        let minIntelRaw = entries.map(\.intelligenceIndex).min() ?? 40
        let maxIntelRaw = entries.map(\.intelligenceIndex).max() ?? 95
        let yMin = max(0.0, floor(Double(minIntelRaw - 6) / 10.0) * 10.0)
        let yMax = min(100.0, max(yMin + 20.0, ceil(Double(maxIntelRaw + 5) / 10.0) * 10.0))

        // Log-scaled price bounds ($0.08 -> $40/1M)
        let priceMin: Double = 0.08
        let priceMax: Double = 40.0
        let logMin = log10(priceMin)
        let logMax = log10(priceMax)
        let xTicks: [Double] = [0.1, 0.5, 1.0, 3.0, 10.0, 30.0]

        let yStep = max(10.0, ceil((yMax - yMin) / 4.0 / 5.0) * 5.0)
        var yTicks: [Double] = []
        var cursorY = yMin
        while cursorY <= yMax + 0.1 {
            yTicks.append(cursorY)
            cursorY += yStep
        }
        if let lastY = yTicks.last, lastY < yMax - 1.0 {
            yTicks.append(yMax)
        }

        // Choose up to 4 non-player frontier labels so chart looks crisp without clutter
        let labeledFrontierIds: Set<String> = Set(
            frontier.suffix(3).map(\.id) + (frontier.first.map { [$0.id] } ?? [])
        )

        return VStack(alignment: .leading, spacing: 10) {
            if entries.isEmpty {
                emptyFilterCard
            } else {
                GlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("智力 vs 价格 · 帕累托最优前沿")
                                    .font(.system(size: 13.5, weight: .bold))
                                    .foregroundColor(.white)
                                Text("越靠左上角性价比越高 · 虚线为非支配帕累托前沿")
                                    .font(.system(size: 10))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                            Spacer()
                            TagPill(text: "\(frontier.count) 款最优", color: TerminalTheme.accentGreen)
                        }

                        // Pure SwiftUI iOS 16 GeometryReader Scatter Plot
                        GeometryReader { geo in
                            let padLeft: CGFloat = 32
                            let padRight: CGFloat = 14
                            let padTop: CGFloat = 22
                            let padBottom: CGFloat = 26
                            let plotW = max(1, geo.size.width - padLeft - padRight)
                            let plotH = max(1, geo.size.height - padTop - padBottom)

                            let pointFor: (AALeaderboardEntry) -> CGPoint = { item in
                                let clampedPrice = min(priceMax, max(priceMin, item.pricePerMillion))
                                let xNorm = (log10(clampedPrice) - logMin) / max(0.001, logMax - logMin)
                                let yNorm = (Double(item.intelligenceIndex) - yMin) / max(1.0, yMax - yMin)
                                let px = padLeft + CGFloat(min(1.0, max(0.0, xNorm))) * plotW
                                let py = padTop + (1.0 - CGFloat(min(1.0, max(0.0, yNorm)))) * plotH
                                return CGPoint(x: px, y: py)
                            }

                            let orderedDots = entries.sorted { a, b in
                                let rankA = (selectedEntry?.id == a.id ? 3 : (a.isPlayer ? 2 : (frontierIds.contains(a.id) ? 1 : 0)))
                                let rankB = (selectedEntry?.id == b.id ? 3 : (b.isPlayer ? 2 : (frontierIds.contains(b.id) ? 1 : 0)))
                                return rankA < rankB
                            }

                            let labeledDots = orderedDots.filter { item in
                                selectedEntry?.id == item.id || item.isPlayer || labeledFrontierIds.contains(item.id)
                            }

                            ZStack(alignment: .topLeading) {
                                paretoGridLayer(
                                    padLeft: padLeft,
                                    padTop: padTop,
                                    plotW: plotW,
                                    plotH: plotH,
                                    yMin: yMin,
                                    yMax: yMax,
                                    yTicks: yTicks,
                                    logMin: logMin,
                                    logMax: logMax,
                                    xTicks: xTicks
                                )

                                // Dashed Pareto Frontier Curve
                                if frontier.count >= 2 {
                                    Path { path in
                                        for (idx, item) in frontier.enumerated() {
                                            let pt = pointFor(item)
                                            if idx == 0 {
                                                path.move(to: pt)
                                            } else {
                                                path.addLine(to: pt)
                                            }
                                        }
                                    }
                                    .stroke(
                                        TerminalTheme.accentGreen.opacity(0.85),
                                        style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round, dash: [5, 4])
                                    )
                                }

                                // Pass 1: Interactive scatter dots
                                ForEach(orderedDots) { item in
                                    let pt = pointFor(item)
                                    let isSelected = selectedEntry?.id == item.id
                                    let isOnFrontier = frontierIds.contains(item.id)
                                    let dotColor = item.isPlayer
                                        ? TerminalTheme.accentCyan
                                        : TerminalTheme.color(hex: item.providerColorHex)
                                    let dotSize: CGFloat = isSelected ? 13 : (item.isPlayer ? 11.5 : (isOnFrontier ? 9.5 : 7.5))

                                    ZStack {
                                        if isSelected {
                                            Circle()
                                                .stroke(TerminalTheme.accentAmber, lineWidth: 2)
                                                .frame(width: dotSize + 8, height: dotSize + 8)
                                        } else if item.isPlayer {
                                            Circle()
                                                .stroke(TerminalTheme.accentCyan.opacity(0.75), lineWidth: 1.8)
                                                .frame(width: dotSize + 6, height: dotSize + 6)
                                        }

                                        Circle()
                                            .fill(dotColor)
                                            .frame(width: dotSize, height: dotSize)
                                            .overlay(
                                                Circle()
                                                    .stroke(Color.white.opacity(isOnFrontier || isSelected ? 0.9 : 0.3), lineWidth: isSelected ? 1.5 : 0.8)
                                            )
                                    }
                                    .frame(width: 28, height: 28)
                                    .contentShape(Rectangle())
                                    .position(pt)
                                    .onTapGesture {
                                        Haptics.light()
                                        selectedParetoId = item.id
                                    }
                                }

                                // Pass 2: Floating labels always rendered above dots
                                ForEach(labeledDots) { item in
                                    let pt = pointFor(item)
                                    let isSelected = selectedEntry?.id == item.id
                                    let labelX = min(padLeft + plotW - 38, max(padLeft + 38, pt.x))
                                    let labelY = pt.y < padTop + 26 ? pt.y + 15 : pt.y - 14

                                    Text(item.modelName)
                                        .font(.system(size: isSelected || item.isPlayer ? 9 : 8, weight: isSelected || item.isPlayer ? .bold : .semibold))
                                        .foregroundColor(isSelected ? TerminalTheme.accentAmber : (item.isPlayer ? TerminalTheme.accentCyan : .white.opacity(0.88)))
                                        .lineLimit(1)
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 1.5)
                                        .background(TerminalTheme.background.opacity(0.86))
                                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                                        .position(x: labelX, y: labelY)
                                        .allowsHitTesting(false)
                                }
                            }
                        }
                        .frame(height: 272)

                        // Compact legend
                        HStack(spacing: 12) {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(TerminalTheme.accentCyan)
                                    .frame(width: 7, height: 7)
                                    .overlay(Circle().stroke(TerminalTheme.accentCyan.opacity(0.6), lineWidth: 2).frame(width: 11, height: 11))
                                Text("我方模型")
                                    .font(.system(size: 9.5))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                            HStack(spacing: 4) {
                                Rectangle()
                                    .fill(TerminalTheme.accentGreen)
                                    .frame(width: 14, height: 1.8)
                                Text("帕累托前沿")
                                    .font(.system(size: 9.5))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                            Spacer()
                            Text("点击任意散点查看详情")
                                .font(.system(size: 9.5))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                    }
                }

                // Inline interactive detail card for selected scatter dot
                if let entry = selectedEntry {
                    paretoDetailCard(
                        entry: entry,
                        isOnFrontier: frontierIds.contains(entry.id),
                        globalRank: (allEntries.firstIndex(where: { $0.id == entry.id }) ?? 0) + 1
                    )
                }
            }
        }
    }

    private func paretoGridLayer(
        padLeft: CGFloat,
        padTop: CGFloat,
        plotW: CGFloat,
        plotH: CGFloat,
        yMin: Double,
        yMax: Double,
        yTicks: [Double],
        logMin: Double,
        logMax: Double,
        xTicks: [Double]
    ) -> some View {
        ZStack(alignment: .topLeading) {
            // Subtle optimal quadrant glow in top-left
            LinearGradient(
                colors: [TerminalTheme.accentGreen.opacity(0.11), Color.clear],
                startPoint: .topLeading,
                endPoint: .center
            )
            .frame(width: plotW, height: plotH)
            .offset(x: padLeft, y: padTop)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            // Optimal zone watermark
            Text("★ 高智低价最优区")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(TerminalTheme.accentGreen.opacity(0.75))
                .position(x: padLeft + 54, y: padTop + 11)

            // Horizontal gridlines & Y ticks
            ForEach(yTicks, id: \.self) { yVal in
                let yNorm = (yVal - yMin) / max(1.0, yMax - yMin)
                let py = padTop + (1.0 - CGFloat(min(1.0, max(0.0, yNorm)))) * plotH

                ZStack(alignment: .topLeading) {
                    Path { p in
                        p.move(to: CGPoint(x: padLeft, y: py))
                        p.addLine(to: CGPoint(x: padLeft + plotW, y: py))
                    }
                    .stroke(TerminalTheme.border, style: StrokeStyle(lineWidth: 0.7, dash: [3, 3]))

                    Text("\(Int(yVal))")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                        .position(x: 14, y: py)
                }
            }

            // Vertical gridlines & Log-scaled X price ticks
            ForEach(xTicks, id: \.self) { tickPrice in
                let xNorm = (log10(tickPrice) - logMin) / max(0.001, logMax - logMin)
                let px = padLeft + CGFloat(min(1.0, max(0.0, xNorm))) * plotW

                ZStack(alignment: .topLeading) {
                    Path { p in
                        p.move(to: CGPoint(x: px, y: padTop))
                        p.addLine(to: CGPoint(x: px, y: padTop + plotH))
                    }
                    .stroke(TerminalTheme.border, style: StrokeStyle(lineWidth: 0.7, dash: [3, 3]))

                    Text(tickPrice < 1 ? String(format: "$%.1f", tickPrice) : "$\(Int(tickPrice))")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                        .position(x: px, y: padTop + plotH + 13)
                }
            }

            // Plot border axes
            Path { p in
                p.move(to: CGPoint(x: padLeft, y: padTop))
                p.addLine(to: CGPoint(x: padLeft, y: padTop + plotH))
                p.addLine(to: CGPoint(x: padLeft + plotW, y: padTop + plotH))
            }
            .stroke(Color.white.opacity(0.22), lineWidth: 1)

            // Axis title captions
            Text("AA 综合智力 ↑")
                .font(.system(size: 8.5, weight: .semibold))
                .foregroundColor(TerminalTheme.textSecondary)
                .position(x: padLeft + 34, y: 9)

            Text("混合价格 $/1M (对数) →")
                .font(.system(size: 8.5, weight: .semibold))
                .foregroundColor(TerminalTheme.textSecondary)
                .position(x: padLeft + plotW - 56, y: 9)
        }
    }

    private func paretoDetailCard(
        entry: AALeaderboardEntry,
        isOnFrontier: Bool,
        globalRank: Int
    ) -> some View {
        let providerColor = entry.isPlayer ? TerminalTheme.accentCyan : TerminalTheme.color(hex: entry.providerColorHex)
        let isPinned = pinnedPKIds.contains(entry.id)

        return GlassCard(accentBorder: entry.isPlayer ? TerminalTheme.accentCyan : providerColor) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 8) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(providerColor)
                        .frame(width: 4, height: 32)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text("#\(globalRank)")
                                .font(.system(size: 11, weight: .black, design: .monospaced))
                                .foregroundColor(rankColor(globalRank))
                            Text(entry.modelName)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(entry.isPlayer ? TerminalTheme.accentCyan : .white)
                                .lineLimit(1)
                            if isOnFrontier {
                                TagPill(text: "帕累托前沿", color: TerminalTheme.accentGreen)
                            }
                        }

                        HStack(spacing: 5) {
                            Text(entry.companyName)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                            if entry.isPlayer {
                                microBadge("我方", color: TerminalTheme.accentCyan)
                            }
                            microBadge(entry.isOpenSource ? "开源" : "闭源", color: entry.isOpenSource ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)
                            if entry.isReasoning {
                                microBadge("推理", color: TerminalTheme.accentPurple)
                            }
                            if entry.isAcquiredLab {
                                microBadge("已并购", color: TerminalTheme.accentAmber)
                            }
                        }
                    }

                    Spacer(minLength: 4)

                    Button {
                        togglePK(id: entry.id)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: isPinned ? "checkmark.circle.fill" : "arrow.left.arrow.right")
                                .font(.system(size: 10.5, weight: .bold))
                            Text(isPinned ? "已选 PK" : "加入 PK")
                                .font(.system(size: 10.5, weight: .bold))
                        }
                        .foregroundColor(isPinned ? .black : TerminalTheme.accentAmber)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(isPinned ? TerminalTheme.accentAmber : TerminalTheme.accentAmber.opacity(0.14))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                // 2x4 metrics grid
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 6),
                        GridItem(.flexible(), spacing: 6),
                        GridItem(.flexible(), spacing: 6),
                        GridItem(.flexible(), spacing: 6)
                    ],
                    spacing: 6
                ) {
                    detailMetricBox(title: "综合智力", value: "\(entry.intelligenceIndex)", color: TerminalTheme.accentCyan)
                    detailMetricBox(title: "编程", value: "\(entry.codingIndex)", color: .white)
                    detailMetricBox(title: "数学", value: "\(entry.mathIndex)", color: TerminalTheme.accentPurple)
                    detailMetricBox(title: "Arena Elo", value: "\(entry.elo)", color: TerminalTheme.accentAmber)
                    detailMetricBox(title: "输出速度", value: "\(Int(entry.tokensPerSec.rounded()))t/s", color: TerminalTheme.accentGreen)
                    detailMetricBox(title: "首字延迟", value: String(format: "%.2fs", entry.ttftSeconds), color: ttftColor(entry.ttftSeconds))
                    detailMetricBox(title: "混合价", value: formatPrice(entry.pricePerMillion), color: .white)
                    detailMetricBox(title: "上下文", value: entry.contextWindow, color: TerminalTheme.accentPurple)
                }

                Text("输入价 \(shortPrice(entry.inputPricePer1M))/1M · 输出价 \(shortPrice(entry.outputPricePer1M))/1M · 定位：\(entry.tierLabel)")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(TerminalTheme.textSecondary)
            }
        }
    }

    private func detailMetricBox(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(title)
                .font(.system(size: 9))
                .foregroundColor(TerminalTheme.textSecondary)
                .lineLimit(1)
            Text(value)
                .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .padding(.horizontal, 4)
        .background(TerminalTheme.background.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    // MARK: - Mode 2: Classic AA Horizontal Bar Chart by Metric

    private func horizontalBarChartSection(entries: [AALeaderboardEntry]) -> some View {
        let visibleEntries = showAllRows ? entries : Array(entries.prefix(defaultVisibleLimit))
        let maxVal = maxMetricScale(for: sortMetric, in: entries)
        let lowerIsBetter = (sortMetric == .latency || sortMetric == .price)

        return VStack(alignment: .leading, spacing: 10) {
            // Metric picker strip
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(AASortMetric.allCases) { metric in
                        let isSelected = sortMetric == metric
                        Button {
                            Haptics.light()
                            if sortMetric == metric {
                                sortAscending.toggle()
                            } else {
                                sortMetric = metric
                                sortAscending = false
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(metric.rawValue)
                                    .font(.system(size: 11, weight: .bold))
                                if isSelected {
                                    Image(systemName: sortArrowIcon(for: metric))
                                        .font(.system(size: 9, weight: .black))
                                }
                            }
                            .foregroundColor(isSelected ? .black : .white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(isSelected ? TerminalTheme.accentCyan : TerminalTheme.surface)
                            .overlay(
                                Capsule()
                                    .stroke(isSelected ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
                            )
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if entries.isEmpty {
                emptyFilterCard
            } else {
                GlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("AA \(sortMetric.rawValue)横向排行")
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                            Text(lowerIsBetter ? "数值越低越优" : "数值越高越优")
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(lowerIsBetter ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)
                        }

                        VStack(spacing: 9) {
                            ForEach(Array(visibleEntries.enumerated()), id: \.element.id) { idx, entry in
                                horizontalBarRow(
                                    rank: idx + 1,
                                    entry: entry,
                                    maxScale: maxVal
                                )
                            }
                        }
                    }
                }

                if entries.count > defaultVisibleLimit {
                    expandToggleButton(totalCount: entries.count)
                }
            }
        }
    }

    private func horizontalBarRow(
        rank: Int,
        entry: AALeaderboardEntry,
        maxScale: Double
    ) -> some View {
        let isPinned = pinnedPKIds.contains(entry.id)
        let providerColor = entry.isPlayer ? TerminalTheme.accentCyan : TerminalTheme.color(hex: entry.providerColorHex)
        let rawVal = metricNumericValue(entry: entry, metric: sortMetric)
        let ratio = min(1.0, max(0.05, rawVal / max(0.001, maxScale)))
        let formattedValue = formattedMetricValue(entry: entry, metric: sortMetric)

        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Text("#\(rank)")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .foregroundColor(rankColor(rank))
                    .frame(width: 24, alignment: .leading)

                Circle()
                    .fill(providerColor)
                    .frame(width: 7, height: 7)

                Text(entry.modelName)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(entry.isPlayer ? TerminalTheme.accentCyan : .white)
                    .lineLimit(1)

                Text(entry.shortCompanyName)
                    .font(.system(size: 10))
                    .foregroundColor(TerminalTheme.textSecondary)
                    .lineLimit(1)

                if entry.isPlayer {
                    microBadge("我方", color: TerminalTheme.accentCyan)
                } else if entry.isOpenSource {
                    microBadge("开源", color: TerminalTheme.accentGreen)
                }

                Spacer(minLength: 4)

                Button {
                    togglePK(id: entry.id)
                } label: {
                    Image(systemName: isPinned ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 13.5))
                        .foregroundColor(isPinned ? TerminalTheme.accentAmber : TerminalTheme.textSecondary.opacity(0.6))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(TerminalTheme.surfaceElevated.opacity(0.75))
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [providerColor, providerColor.opacity(0.72)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(8, geo.size.width * ratio))
                    }
                }
                .frame(height: 14)

                Text(formattedValue)
                    .font(.system(size: 11.5, weight: .black, design: .monospaced))
                    .foregroundColor(entry.isPlayer ? TerminalTheme.accentCyan : .white)
                    .frame(minWidth: 62, alignment: .trailing)
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(
            isPinned
                ? TerminalTheme.accentAmber.opacity(0.10)
                : (entry.isPlayer ? TerminalTheme.accentCyan.opacity(0.11) : TerminalTheme.background.opacity(0.85))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .stroke(
                    isPinned
                        ? TerminalTheme.accentAmber.opacity(0.65)
                        : (entry.isPlayer ? TerminalTheme.accentCyan.opacity(0.55) : TerminalTheme.border.opacity(0.6)),
                    lineWidth: 1
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
    }

    // MARK: - Shared UI Components

    private var emptyFilterCard: some View {
        GlassCard {
            VStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 22))
                    .foregroundColor(TerminalTheme.textSecondary)
                Text("当前筛选条件下暂无匹配模型")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                Text("尝试清空搜索关键词或切换筛选标签")
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.textSecondary)
                Button {
                    Haptics.light()
                    searchText = ""
                    activeFilter = .all
                } label: {
                    Text("重置全部筛选")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(TerminalTheme.accentCyan)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
    }

    private func expandToggleButton(totalCount: Int) -> some View {
        Button {
            Haptics.light()
            showAllRows.toggle()
        } label: {
            HStack(spacing: 6) {
                Text(
                    showAllRows
                        ? "收起至前 \(defaultVisibleLimit) 名"
                        : "展开全部 \(totalCount) 个模型（还有 \(totalCount - defaultVisibleLimit) 款）"
                )
                .font(.system(size: 11.5, weight: .bold))
                Image(systemName: showAllRows ? "arrow.up" : "arrow.down")
                    .font(.system(size: 10, weight: .bold))
            }
            .foregroundColor(TerminalTheme.accentCyan)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(TerminalTheme.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(TerminalTheme.accentCyan.opacity(0.35), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func microBadge(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 8.5, weight: .bold))
            .foregroundColor(color)
            .padding(.horizontal, 4.5)
            .padding(.vertical, 1.5)
            .background(color.opacity(0.16))
            .clipShape(Capsule())
            .lineLimit(1)
    }

    private func rowBackgroundColor(entry: AALeaderboardEntry, isPinned: Bool, index: Int) -> Color {
        if isPinned {
            return TerminalTheme.accentAmber.opacity(0.12)
        }
        if entry.isPlayer {
            return TerminalTheme.accentCyan.opacity(0.13)
        }
        return index % 2 == 0 ? TerminalTheme.surface : TerminalTheme.background.opacity(0.82)
    }

    @ViewBuilder
    private func rowHighlightOverlay(entry: AALeaderboardEntry, isPinned: Bool) -> some View {
        if isPinned {
            VStack(spacing: 0) {
                Rectangle().fill(TerminalTheme.accentAmber.opacity(0.65)).frame(height: 1)
                Spacer(minLength: 0)
                Rectangle().fill(TerminalTheme.accentAmber.opacity(0.65)).frame(height: 1)
            }
        } else if entry.isPlayer {
            VStack(spacing: 0) {
                Rectangle().fill(TerminalTheme.accentCyan.opacity(0.55)).frame(height: 1)
                Spacer(minLength: 0)
                Rectangle().fill(TerminalTheme.accentCyan.opacity(0.55)).frame(height: 1)
            }
        }
    }

    // MARK: - Logic & Formatting Helpers

    private func applyFilters(
        to entries: [AALeaderboardEntry],
        baseline: [AALeaderboardEntry]
    ) -> [AALeaderboardEntry] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let flagshipSet: Set<String> = (activeFilter == .flagshipOnly)
            ? computeFlagshipIds(in: baseline)
            : []

        return entries.filter { entry in
            switch activeFilter {
            case .all:
                break
            case .player:
                guard entry.isPlayer else { return false }
            case .closed:
                guard !entry.isOpenSource else { return false }
            case .open:
                guard entry.isOpenSource else { return false }
            case .reasoning:
                guard entry.isReasoning else { return false }
            case .flagshipOnly:
                guard flagshipSet.contains(entry.id) else { return false }
            }

            if !query.isEmpty {
                let haystacks = [
                    entry.modelName.lowercased(),
                    entry.companyName.lowercased(),
                    entry.shortCompanyName.lowercased(),
                    entry.tierLabel.lowercased()
                ]
                guard haystacks.contains(where: { $0.contains(query) }) else {
                    return false
                }
            }
            return true
        }
    }

    private func computeFlagshipIds(in entries: [AALeaderboardEntry]) -> Set<String> {
        var bestByCompany: [String: AALeaderboardEntry] = [:]
        for entry in entries {
            if let existing = bestByCompany[entry.companyId] {
                let candidateIsBetter: Bool
                if entry.intelligenceIndex != existing.intelligenceIndex {
                    candidateIsBetter = entry.intelligenceIndex > existing.intelligenceIndex
                } else if (entry.tierLabel == "旗舰") != (existing.tierLabel == "旗舰") {
                    candidateIsBetter = (entry.tierLabel == "旗舰")
                } else {
                    candidateIsBetter = entry.elo > existing.elo
                }
                if candidateIsBetter {
                    bestByCompany[entry.companyId] = entry
                }
            } else {
                bestByCompany[entry.companyId] = entry
            }
        }
        return Set(bestByCompany.values.map(\.id))
    }

    private func computeParetoFrontier(entries: [AALeaderboardEntry]) -> [AALeaderboardEntry] {
        let byPriceAsc = entries.sorted { a, b in
            if abs(a.pricePerMillion - b.pricePerMillion) > 0.0001 {
                return a.pricePerMillion < b.pricePerMillion
            }
            return a.intelligenceIndex > b.intelligenceIndex
        }
        var frontier: [AALeaderboardEntry] = []
        var bestIntel = Int.min
        for item in byPriceAsc {
            if item.intelligenceIndex > bestIntel {
                frontier.append(item)
                bestIntel = item.intelligenceIndex
            }
        }
        return frontier
    }

    private func togglePK(id: String) {
        if let idx = pinnedPKIds.firstIndex(of: id) {
            Haptics.light()
            pinnedPKIds.remove(at: idx)
        } else if pinnedPKIds.count < 4 {
            Haptics.light()
            pinnedPKIds.append(id)
        } else {
            Haptics.warning()
            // Replace oldest pinned model to keep interaction fluid
            pinnedPKIds.removeFirst()
            pinnedPKIds.append(id)
        }
    }

    private func triggerQuickPK(allEntries: [AALeaderboardEntry]) {
        guard allEntries.count >= 2 else { return }
        Haptics.medium()
        var selection: [String] = []

        if let myFlagship = allEntries.first(where: \.isPlayer) {
            selection.append(myFlagship.id)
        }
        for entry in allEntries {
            if selection.count >= 3 { break }
            if !selection.contains(entry.id) {
                selection.append(entry.id)
            }
        }
        pinnedPKIds = selection
        showPKSheet = true
    }

    private func sortArrowIcon(for metric: AASortMetric) -> String {
        switch metric {
        case .latency, .price:
            // Best-first (sortAscending == false) is lowest first (ascending arrow)
            return sortAscending ? "arrow.down" : "arrow.up"
        case .intelligence, .coding, .math, .speed, .context:
            // Best-first (sortAscending == false) is highest first (descending arrow)
            return sortAscending ? "arrow.up" : "arrow.down"
        }
    }

    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return TerminalTheme.accentAmber
        case 2: return Color(red: 0.80, green: 0.84, blue: 0.90)
        case 3: return Color(red: 0.85, green: 0.54, blue: 0.34)
        default: return TerminalTheme.textSecondary
        }
    }

    private func ttftColor(_ seconds: Double) -> Color {
        if seconds < 0.8 {
            return TerminalTheme.accentGreen
        } else if seconds <= 2.5 {
            return TerminalTheme.accentAmber
        } else {
            return TerminalTheme.accentRed
        }
    }

    private func ttftLabel(_ seconds: Double) -> String {
        if seconds < 0.8 {
            return "极速"
        } else if seconds <= 2.5 {
            return "正常"
        } else {
            return "思考/慢"
        }
    }

    private func bestValueThreshold(in entries: [AALeaderboardEntry]) -> Double {
        let prices = entries.map(\.pricePerMillion).filter { $0 > 0 }.sorted()
        guard !prices.isEmpty else { return 0.5 }
        let idx = min(prices.count - 1, max(0, prices.count / 4))
        return max(0.35, prices[idx])
    }

    private func metricNumericValue(entry: AALeaderboardEntry, metric: AASortMetric) -> Double {
        switch metric {
        case .intelligence: return Double(entry.intelligenceIndex)
        case .coding: return Double(entry.codingIndex)
        case .math: return Double(entry.mathIndex)
        case .speed: return entry.tokensPerSec
        case .latency: return entry.ttftSeconds
        case .price: return entry.pricePerMillion
        case .context: return Double(entry.contextTokensK)
        }
    }

    private func maxMetricScale(for metric: AASortMetric, in entries: [AALeaderboardEntry]) -> Double {
        switch metric {
        case .intelligence, .coding, .math:
            return 100.0
        case .speed:
            return max(100.0, entries.map(\.tokensPerSec).max() ?? 200.0)
        case .latency:
            return max(1.0, entries.map(\.ttftSeconds).max() ?? 4.0)
        case .price:
            return max(1.0, entries.map(\.pricePerMillion).max() ?? 15.0)
        case .context:
            return Double(max(128, entries.map(\.contextTokensK).max() ?? 1000))
        }
    }

    private func formattedMetricValue(entry: AALeaderboardEntry, metric: AASortMetric) -> String {
        switch metric {
        case .intelligence: return "AA \(entry.intelligenceIndex)"
        case .coding: return "\(entry.codingIndex)"
        case .math: return "\(entry.mathIndex)"
        case .speed: return "\(Int(entry.tokensPerSec.rounded())) t/s"
        case .latency: return String(format: "%.2fs", entry.ttftSeconds)
        case .price: return formatPrice(entry.pricePerMillion)
        case .context: return entry.contextWindow
        }
    }

    private func formatPrice(_ value: Double) -> String {
        if value < 0.01 {
            return "$0.00/1M"
        } else if value < 10.0 {
            return String(format: "$%.2f/1M", value)
        } else {
            return String(format: "$%.1f/1M", value)
        }
    }

    private func shortPrice(_ value: Double) -> String {
        if value < 0.01 {
            return "$0"
        } else if value < 1.0 {
            return String(format: "$%.2f", value)
        } else if value < 10.0 {
            return String(format: "$%.1f", value)
        } else {
            return String(format: "$%.0f", value)
        }
    }
}

// MARK: - 4. Interactive Head-to-Head Model PK Sheet (Up to 4 Models Side-by-Side)

private struct AAModelPKSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var pinnedIds: [String]
    let allEntries: [AALeaderboardEntry]

    private let metricLabelWidth: CGFloat = 86
    private let modelColumnWidth: CGFloat = 122
    private let pkHeaderHeight: CGFloat = 92
    private let pkRowHeight: CGFloat = 50

    private var selectedEntries: [AALeaderboardEntry] {
        let lookup = Dictionary(
            allEntries.map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        return pinnedIds.compactMap { lookup[$0] }
    }

    private var availableToAdd: [AALeaderboardEntry] {
        let selectedSet = Set(pinnedIds)
        return allEntries.filter { !selectedSet.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if selectedEntries.isEmpty {
                            GlassCard {
                                VStack(spacing: 8) {
                                    Image(systemName: "arrow.left.arrow.right")
                                        .font(.system(size: 24))
                                        .foregroundColor(TerminalTheme.accentCyan)
                                    Text("尚未选择对比模型")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("在下方点击任意模型加入横向 PK（最多 4 款）")
                                        .font(.system(size: 11.5))
                                        .foregroundColor(TerminalTheme.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                            }
                        } else {
                            pkVerdictCard

                            pkMatrixTable
                        }

                        if selectedEntries.count < 4 && !availableToAdd.isEmpty {
                            quickAddSection
                        }
                    }
                    .padding(14)
                }
            }
            .navigationTitle("横向 PK 对比 (\(selectedEntries.count)/4)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                        .foregroundColor(TerminalTheme.accentCyan)
                }
            }
        }
    }

    // MARK: - PK Verdict Summary Card

    private var pkVerdictCard: some View {
        let entries = selectedEntries
        let smartest = entries.max(by: { $0.intelligenceIndex < $1.intelligenceIndex })
        let fastest = entries.max(by: { $0.tokensPerSec < $1.tokensPerSec })
        let cheapest = entries.min(by: { $0.pricePerMillion < $1.pricePerMillion })

        return GlassCard(accentBorder: TerminalTheme.accentAmber.opacity(0.65)) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text("Head-to-Head 对比结论")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("绿色/金色标记单项胜出")
                        .font(.system(size: 10))
                        .foregroundColor(TerminalTheme.textSecondary)
                }

                if entries.count >= 2, let smart = smartest, let fast = fastest, let cheap = cheapest {
                    let intelMin = entries.map(\.intelligenceIndex).min() ?? smart.intelligenceIndex
                    let intelGap = smart.intelligenceIndex - intelMin
                    let priceMax = entries.map(\.pricePerMillion).max() ?? cheap.pricePerMillion
                    let priceRatio = cheap.pricePerMillion > 0.01 ? priceMax / cheap.pricePerMillion : 1.0

                    VStack(alignment: .leading, spacing: 4) {
                        verdictLine(
                            icon: "brain.head.profile",
                            color: TerminalTheme.accentCyan,
                            text: "智力领跑：\(smart.modelName)（AA \(smart.intelligenceIndex)，领先最低者 +\(intelGap) 分）"
                        )
                        verdictLine(
                            icon: "bolt.fill",
                            color: TerminalTheme.accentGreen,
                            text: "极速输出：\(fast.modelName)（\(Int(fast.tokensPerSec.rounded())) t/s · TTFT \(String(format: "%.2fs", fast.ttftSeconds))）"
                        )
                        verdictLine(
                            icon: "sparkles",
                            color: TerminalTheme.accentAmber,
                            text: String(
                                format: "成本最优：%@（$%.2f/1M，仅为最贵方案的 1/%.1f）",
                                cheap.modelName,
                                cheap.pricePerMillion,
                                max(1.0, priceRatio)
                            )
                        )
                    }
                } else {
                    Text("再添加至少 1 款模型即可自动高亮各项胜出冠军与差距分析。")
                        .font(.system(size: 11.5))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
            }
        }
    }

    private func verdictLine(icon: String, color: Color, text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 10.5, weight: .bold))
                .foregroundColor(color)
                .frame(width: 14, alignment: .center)
                .padding(.top, 2)
            Text(text)
                .font(.system(size: 11.5))
                .foregroundColor(.white.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Side-by-Side Comparison Matrix

    private var pkMatrixTable: some View {
        let entries = selectedEntries
        let showWinners = entries.count >= 2

        let maxIntel = entries.map(\.intelligenceIndex).max() ?? 0
        let maxCoding = entries.map(\.codingIndex).max() ?? 0
        let maxMath = entries.map(\.mathIndex).max() ?? 0
        let maxSpeed = entries.map(\.tokensPerSec).max() ?? 0
        let minLatency = entries.map(\.ttftSeconds).min() ?? 99
        let minPrice = entries.map(\.pricePerMillion).min() ?? 999
        let minOutPrice = entries.map(\.outputPricePer1M).min() ?? 999
        let maxContext = entries.map(\.contextTokensK).max() ?? 0
        let maxElo = entries.map(\.elo).max() ?? 0

        let winCounts: [String: Int] = Dictionary(
            entries.map { e in
                var wins = 0
                if showWinners {
                    if e.intelligenceIndex == maxIntel { wins += 1 }
                    if e.codingIndex == maxCoding { wins += 1 }
                    if e.mathIndex == maxMath { wins += 1 }
                    if abs(e.tokensPerSec - maxSpeed) < 0.01 { wins += 1 }
                    if abs(e.ttftSeconds - minLatency) < 0.005 { wins += 1 }
                    if abs(e.pricePerMillion - minPrice) < 0.005 { wins += 1 }
                    if abs(e.outputPricePer1M - minOutPrice) < 0.005 { wins += 1 }
                    if e.contextTokensK == maxContext { wins += 1 }
                    if e.elo == maxElo { wins += 1 }
                }
                return (e.id, wins)
            },
            uniquingKeysWith: { first, _ in first }
        )

        let dimensionLabels: [(String, String)] = [
            ("综合智力", "AA Index"),
            ("编程能力", "Coding"),
            ("数学推理", "Math"),
            ("输出速度", "tok/s"),
            ("首字延迟", "TTFT"),
            ("混合价格", "3:1 均价"),
            ("输入·输出价", "$/1M"),
            ("上下文", "Context"),
            ("Arena Elo", "盲测评分"),
            ("许可类型", "License")
        ]

        return HStack(alignment: .top, spacing: 0) {
            // Sticky Left Dimension Column
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("评测维度")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                    Text("10 项全维度")
                        .font(.system(size: 9.5, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
                .padding(.horizontal, 8)
                .frame(width: metricLabelWidth, height: pkHeaderHeight, alignment: .leading)
                .background(TerminalTheme.surfaceElevated)
                .overlay(Rectangle().fill(TerminalTheme.border).frame(height: 1), alignment: .bottom)

                ForEach(Array(dimensionLabels.enumerated()), id: \.offset) { idx, item in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.0)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white.opacity(0.92))
                            .lineLimit(1)
                        Text(item.1)
                            .font(.system(size: 8.5, design: .monospaced))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                    .padding(.horizontal, 8)
                    .frame(width: metricLabelWidth, height: pkRowHeight, alignment: .leading)
                    .background(idx % 2 == 0 ? TerminalTheme.surface : TerminalTheme.background.opacity(0.85))
                    .overlay(Rectangle().fill(TerminalTheme.border.opacity(0.7)).frame(height: 0.75), alignment: .bottom)
                }
            }
            .frame(width: metricLabelWidth)

            Rectangle()
                .fill(TerminalTheme.accentCyan.opacity(0.25))
                .frame(width: 1)

            // Horizontally Scrollable Selected Model Columns
            ScrollView(.horizontal, showsIndicators: true) {
                HStack(spacing: 0) {
                    ForEach(entries) { entry in
                        pkModelColumn(
                            entry: entry,
                            wins: winCounts[entry.id] ?? 0,
                            canRemove: entries.count > 1,
                            showWinners: showWinners,
                            maxIntel: maxIntel,
                            maxCoding: maxCoding,
                            maxMath: maxMath,
                            maxSpeed: maxSpeed,
                            minLatency: minLatency,
                            minPrice: minPrice,
                            minOutPrice: minOutPrice,
                            maxContext: maxContext,
                            maxElo: maxElo
                        )
                    }
                }
            }
        }
        .background(TerminalTheme.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(TerminalTheme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func pkModelColumn(
        entry: AALeaderboardEntry,
        wins: Int,
        canRemove: Bool,
        showWinners: Bool,
        maxIntel: Int,
        maxCoding: Int,
        maxMath: Int,
        maxSpeed: Double,
        minLatency: Double,
        minPrice: Double,
        minOutPrice: Double,
        maxContext: Int,
        maxElo: Int
    ) -> some View {
        let colColor = entry.isPlayer ? TerminalTheme.accentCyan : TerminalTheme.color(hex: entry.providerColorHex)

        return VStack(spacing: 0) {
            // Model Column Header
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(colColor)
                        .frame(width: 7, height: 7)
                    Text(entry.shortCompanyName)
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundColor(TerminalTheme.textSecondary)
                        .lineLimit(1)
                    Spacer()
                    if canRemove {
                        Button {
                            Haptics.light()
                            pinnedIds.removeAll(where: { $0 == entry.id })
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 12))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text(entry.modelName)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(entry.isPlayer ? TerminalTheme.accentCyan : .white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                HStack(spacing: 4) {
                    if showWinners {
                        HStack(spacing: 2) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 8))
                            Text("胜 \(wins) 项")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(wins > 0 ? TerminalTheme.accentAmber : TerminalTheme.textSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background((wins > 0 ? TerminalTheme.accentAmber : TerminalTheme.textSecondary).opacity(0.16))
                        .clipShape(Capsule())
                    }

                    if entry.isPlayer {
                        Text("我方")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(TerminalTheme.accentCyan)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .frame(width: modelColumnWidth, height: pkHeaderHeight, alignment: .topLeading)
            .background(TerminalTheme.surfaceElevated)
            .overlay(Rectangle().fill(colColor).frame(height: 2.5), alignment: .top)
            .overlay(Rectangle().fill(TerminalTheme.border).frame(height: 1), alignment: .bottom)

            // Rows 0–4 grouped cleanly to keep ViewBuilder <= 10 children
            Group {
                pkValueCell(
                    primary: "AA \(entry.intelligenceIndex)",
                    subtext: "/ 100",
                    isWinner: showWinners && entry.intelligenceIndex == maxIntel,
                    accent: TerminalTheme.accentAmber,
                    rowIndex: 0
                )
                pkValueCell(
                    primary: "\(entry.codingIndex)",
                    subtext: "Code",
                    isWinner: showWinners && entry.codingIndex == maxCoding,
                    accent: TerminalTheme.accentGreen,
                    rowIndex: 1
                )
                pkValueCell(
                    primary: "\(entry.mathIndex)",
                    subtext: "Math",
                    isWinner: showWinners && entry.mathIndex == maxMath,
                    accent: TerminalTheme.accentGreen,
                    rowIndex: 2
                )
                pkValueCell(
                    primary: "\(Int(entry.tokensPerSec.rounded())) t/s",
                    subtext: nil,
                    isWinner: showWinners && abs(entry.tokensPerSec - maxSpeed) < 0.01,
                    accent: TerminalTheme.accentGreen,
                    rowIndex: 3
                )
                pkValueCell(
                    primary: String(format: "%.2fs", entry.ttftSeconds),
                    subtext: entry.ttftSeconds < 0.8 ? "极速" : (entry.ttftSeconds <= 2.5 ? "正常" : "思考"),
                    isWinner: showWinners && abs(entry.ttftSeconds - minLatency) < 0.005,
                    accent: TerminalTheme.accentGreen,
                    rowIndex: 4
                )
            }

            // Rows 5–9 grouped cleanly
            Group {
                pkValueCell(
                    primary: String(format: "$%.2f/1M", entry.pricePerMillion),
                    subtext: nil,
                    isWinner: showWinners && abs(entry.pricePerMillion - minPrice) < 0.005,
                    accent: TerminalTheme.accentGreen,
                    rowIndex: 5
                )
                pkValueCell(
                    primary: String(format: "$%.2f / $%.2f", entry.inputPricePer1M, entry.outputPricePer1M),
                    subtext: "输入 / 输出",
                    isWinner: showWinners && abs(entry.outputPricePer1M - minOutPrice) < 0.005,
                    accent: TerminalTheme.accentGreen,
                    rowIndex: 6
                )
                pkValueCell(
                    primary: entry.contextWindow,
                    subtext: nil,
                    isWinner: showWinners && entry.contextTokensK == maxContext,
                    accent: TerminalTheme.accentAmber,
                    rowIndex: 7
                )
                pkValueCell(
                    primary: "\(entry.elo)",
                    subtext: "Elo",
                    isWinner: showWinners && entry.elo == maxElo,
                    accent: TerminalTheme.accentAmber,
                    rowIndex: 8
                )
                pkValueCell(
                    primary: entry.isOpenSource ? "开源权重" : "闭源 API",
                    subtext: entry.isAcquiredLab ? "\(entry.tierLabel) · 已并购" : entry.tierLabel,
                    isWinner: false,
                    accent: entry.isOpenSource ? TerminalTheme.accentGreen : TerminalTheme.textSecondary,
                    rowIndex: 9,
                    overrideColor: entry.isOpenSource ? TerminalTheme.accentGreen : .white.opacity(0.9)
                )
            }
        }
        .frame(width: modelColumnWidth)
        .overlay(Rectangle().fill(TerminalTheme.border.opacity(0.5)).frame(width: 0.75), alignment: .trailing)
    }

    private func pkValueCell(
        primary: String,
        subtext: String?,
        isWinner: Bool,
        accent: Color,
        rowIndex: Int,
        overrideColor: Color? = nil
    ) -> some View {
        let baseBg = rowIndex % 2 == 0 ? TerminalTheme.surface : TerminalTheme.background.opacity(0.85)
        let textColor = isWinner ? accent : (overrideColor ?? .white.opacity(0.9))

        return VStack(spacing: 2) {
            HStack(spacing: 3) {
                if isWinner {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 8.5))
                        .foregroundColor(accent)
                }
                Text(primary)
                    .font(.system(size: 11.5, weight: isWinner ? .black : .bold, design: .monospaced))
                    .foregroundColor(textColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            if let sub = subtext {
                Text(sub)
                    .font(.system(size: 8.5, design: .monospaced))
                    .foregroundColor(isWinner ? accent.opacity(0.85) : TerminalTheme.textSecondary)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 6)
        .frame(width: modelColumnWidth, height: pkRowHeight)
        .background(isWinner ? accent.opacity(0.14) : baseBg)
        .overlay(Rectangle().fill(TerminalTheme.border.opacity(0.7)).frame(height: 0.75), alignment: .bottom)
    }

    // MARK: - Quick Add Model Strip inside PK Sheet

    private var quickAddSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("快速加入对比（还可添加 \(4 - selectedEntries.count) 款）")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(availableToAdd.prefix(15))) { candidate in
                            Button {
                                guard pinnedIds.count < 4 else { return }
                                Haptics.light()
                                pinnedIds.append(candidate.id)
                            } label: {
                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(TerminalTheme.color(hex: candidate.providerColorHex))
                                        .frame(width: 6, height: 6)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(candidate.modelName)
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(candidate.isPlayer ? TerminalTheme.accentCyan : .white)
                                            .lineLimit(1)
                                        Text("\(candidate.shortCompanyName) · AA \(candidate.intelligenceIndex)")
                                            .font(.system(size: 9, design: .monospaced))
                                            .foregroundColor(TerminalTheme.textSecondary)
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(TerminalTheme.background)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(TerminalTheme.border, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }
}
