import SwiftUI

struct RDCenterView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var selectedSection: Int = 0
    @State private var statusFilter: Int = 0 // 0: 全部, 1: 可立项, 2: 已掌握
    @State private var selectedTechCategory: CoreTechCategory = .all
    @State private var trackToCancel: RDTrackType? = nil

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                headerSummaryCard
                ablationBreakthroughCard
                sectionTabsBar
                if selectedSection <= 3 {
                    statusFilterBar
                }
                sectionContent
            }
            .padding(14)
        }
        .background(TerminalTheme.background)
        .alert("确认中止该研发项目？", isPresented: Binding(
            get: { trackToCancel != nil },
            set: { if !$0 { trackToCancel = nil } }
        )) {
            Button("继续推进", role: .cancel) {
                trackToCancel = nil
            }
            Button("中止并回收 50% 预算", role: .destructive) {
                if let track = trackToCancel {
                    Haptics.warning()
                    engine.cancelRDProject(track)
                }
                trackToCancel = nil
            }
        } message: {
            if let track = trackToCancel {
                Text("中止【\(track.rawValue)】当前课题将立即释放该研发槽位，并退回立项投入的 50% 现金。")
            }
        }
    }

    // MARK: - Executive R&D Header & Global Cumulative Buffs
    private var headerSummaryCard: some View {
        let inferDiscountPct = Int(((1.0 - engine.state.inferenceCostMultiplier) * 100.0).rounded())
        let prodRev = engine.state.launchedProducts.reduce(0.0) { $0 + engine.state.estimatedProductMonthlyRevenue($1) }

        return GlassCard(accentBorder: TerminalTheme.accentCyan.opacity(0.45)) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "atom")
                        .foregroundColor(TerminalTheme.accentCyan)
                    Text("前沿研发中心 (R&D Center)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: "\(engine.state.activeRDCount)/5 管线运行", color: engine.state.activeRDCount > 0 ? TerminalTheme.accentGreen : TerminalTheme.accentPurple)
                }

                HStack(spacing: 6) {
                    TagPill(text: "研究员 \(engine.state.researchers)", color: TerminalTheme.accentCyan)
                    TagPill(text: "系统师 \(engine.state.infraEngineers)", color: TerminalTheme.accentAmber)
                    Spacer()
                    Text("可用现金 \(Formatters.currency(engine.state.cash))")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentGreen)
                }

                // Cumulative R&D Global Buff Strip
                HStack(spacing: 6) {
                    buffTile(title: "总 TPS 加成", value: "+\(Int(engine.state.totalRDTPSBonus))", color: TerminalTheme.accentCyan)
                    buffTile(title: "算力倍率", value: String(format: "%.2fx", engine.state.totalRDComputeMultiplier), color: TerminalTheme.accentPurple)
                    buffTile(title: "推理降本", value: "-\(max(0, inferDiscountPct))%", color: TerminalTheme.accentAmber)
                    buffTile(title: "产品月流水", value: Formatters.currency(prodRev), color: TerminalTheme.accentGreen)
                }

                if engine.state.activeRDCount > 0 {
                    Divider().background(TerminalTheme.border)
                    VStack(spacing: 8) {
                        if let ar = engine.state.activeArchResearch {
                            activeLine(
                                track: .architecture,
                                tag: "架构",
                                color: TerminalTheme.accentCyan,
                                title: ar.arch.rawValue,
                                rem: ar.monthsRemaining,
                                total: ar.totalMonths
                            )
                        }
                        if let tr = engine.state.activeTechResearch {
                            activeLine(
                                track: .coreTech,
                                tag: "技术",
                                color: TerminalTheme.accentPurple,
                                title: tr.tech.rawValue,
                                rem: tr.monthsRemaining,
                                total: tr.totalMonths
                            )
                        }
                        if let mr = engine.state.activeMultimodalResearch {
                            activeLine(
                                track: .multimodal,
                                tag: "多模态",
                                color: TerminalTheme.accentPurple,
                                title: mr.capability.rawValue,
                                rem: mr.monthsRemaining,
                                total: mr.totalMonths
                            )
                        }
                        if let hr = engine.state.activeHardwareResearch {
                            activeLine(
                                track: .hardware,
                                tag: "硬件",
                                color: TerminalTheme.accentAmber,
                                title: hr.hw.rawValue,
                                rem: hr.monthsRemaining,
                                total: hr.totalMonths
                            )
                        }
                        if let dc = engine.state.activeDCConstruction {
                            activeLine(
                                track: .dataCenter,
                                tag: "算力中心",
                                color: TerminalTheme.accentGreen,
                                title: dc.site.rawValue,
                                rem: dc.monthsRemaining,
                                total: dc.totalMonths
                            )
                        }
                    }
                } else {
                    Text("五条研发管线当前全部空闲：可并行攻克前沿架构、TPS 底层软件、多模态专项、自研硬件与超算中心。")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
            }
        }
    }

    private func buffTile(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 9))
                .foregroundColor(TerminalTheme.textSecondary)
                .lineLimit(1)
            Text(value)
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 7)
        .padding(.vertical, 6)
        .background(TerminalTheme.background)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func activeLine(track: RDTrackType, tag: String, color: Color, title: String, rem: Int, total: Int) -> some View {
        let progress = Double(max(0, total - rem)) / Double(max(1, total))
        let rushCost = engine.rushRDCost(for: track)
        let canRush = engine.state.cash >= rushCost

        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                TagPill(text: tag, color: color)
                Text(title)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Spacer()
                Text("剩 \(rem)/\(total) 月")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(color)
            }

            ProgressView(value: min(1.0, max(0.06, progress)))
                .tint(color)

            HStack(spacing: 6) {
                Button {
                    Haptics.medium()
                    engine.rushRDProject(track)
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 9))
                        Text("加急 -1月 · \(Formatters.currency(rushCost))")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(canRush ? .black : TerminalTheme.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(canRush ? TerminalTheme.accentAmber : TerminalTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .disabled(!canRush)

                Spacer()

                Button {
                    trackToCancel = track
                } label: {
                    Text("取消退50%")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(TerminalTheme.accentRed.opacity(0.9))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background(TerminalTheme.accentRed.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
            }
        }
        .padding(8)
        .background(TerminalTheme.background)
        .overlay(
            RoundedRectangle(cornerRadius: 9)
                .stroke(color.opacity(0.35), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 9))
    }

    // MARK: - Ablation Breakthrough & Paper Sprint Card
    private var ablationBreakthroughCard: some View {
        let banked = engine.state.ablationBreakthroughBonusElo
        let cooldown = engine.state.ablationCooldownMonths
        let cost = engine.ablationSprintCost
        let canRun = banked == 0 && cooldown == 0 && engine.state.researchers >= 5 && engine.state.cash >= cost

        return GlassCard(accentBorder: banked > 0 ? TerminalTheme.accentGreen.opacity(0.75) : TerminalTheme.accentPurple.opacity(0.4)) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .foregroundColor(banked > 0 ? TerminalTheme.accentGreen : TerminalTheme.accentPurple)
                        Text("Scaling Law 消融实验 & 论文冲刺")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                    }
                    if banked > 0 {
                        Text("✓ 已就绪：下一次启动模型训练自动叠加 +\(banked) Elo 底层突破加成！")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(TerminalTheme.accentGreen)
                    } else {
                        Text("投入实验算力发表顶级技术报告：为下一代模型预备 +18~36 Elo（需 ≥5 研究员，冷却 3 月）")
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                }
                Spacer(minLength: 4)
                if banked > 0 {
                    TagPill(text: "+\(banked) Elo", color: TerminalTheme.accentGreen)
                } else if cooldown > 0 {
                    TagPill(text: "冷却 \(cooldown)月", color: TerminalTheme.accentAmber)
                } else {
                    Button {
                        Haptics.medium()
                        engine.runAblationBreakthrough()
                    } label: {
                        VStack(spacing: 2) {
                            Text("消融冲刺")
                                .font(.system(size: 11, weight: .bold))
                            Text(Formatters.currency(cost))
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(canRun ? .black : TerminalTheme.textSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(canRun ? TerminalTheme.accentPurple : TerminalTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .disabled(!canRun)
                }
            }
        }
    }

    // MARK: - Section Tabs with Readiness Badges
    private var sectionTabsBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                sectionTabPill(
                    "前沿架构",
                    count: "\(engine.state.unlockedArchitectures.count)/\(ModelArchitecture.allCases.count)",
                    idx: 0
                )
                sectionTabPill(
                    "技术/TPS",
                    count: "\(engine.state.unlockedTechs.count)/\(CoreTechItem.allCases.count)",
                    idx: 1
                )
                sectionTabPill(
                    "多模态",
                    count: "\(engine.state.unlockedMultimodal.count)/\(MultimodalCapability.allCases.count)",
                    idx: 2
                )
                sectionTabPill(
                    "硬件/算力",
                    count: "\(engine.state.unlockedHardwareTechs.count + engine.state.builtDataCenters.count)/\(HardwareTechItem.allCases.count + DataCenterSite.allCases.count)",
                    idx: 3
                )
                sectionTabPill(
                    "商业产品",
                    count: "\(engine.state.launchedProducts.count)/\(AIProductType.allCases.count)",
                    idx: 4
                )
            }
        }
    }

    private func sectionTabPill(_ title: String, count: String, idx: Int) -> some View {
        let selected = selectedSection == idx
        let hasReady = engine.hasAffordableRDItem(section: idx)
        return Button {
            Haptics.light()
            selectedSection = idx
        } label: {
            HStack(spacing: 5) {
                if hasReady {
                    Circle()
                        .fill(selected ? Color.black : TerminalTheme.accentGreen)
                        .frame(width: 6, height: 6)
                }
                Text(title)
                    .font(.system(size: 12, weight: .bold))
                Text(count)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .opacity(0.85)
            }
            .foregroundColor(selected ? .black : .white)
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .background(selected ? TerminalTheme.accentCyan : TerminalTheme.surface)
            .overlay(
                Capsule()
                    .stroke(hasReady && !selected ? TerminalTheme.accentGreen.opacity(0.5) : TerminalTheme.border.opacity(0.4), lineWidth: 1)
            )
            .clipShape(Capsule())
        }
    }

    private var statusFilterBar: some View {
        HStack(spacing: 6) {
            filterChip("全部", active: statusFilter == 0) { statusFilter = 0 }
            filterChip("可立即立项", active: statusFilter == 1) { statusFilter = 1 }
            filterChip("已掌握", active: statusFilter == 2) { statusFilter = 2 }
            Spacer()
        }
    }

    private func filterChip(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.light()
            action()
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(active ? .black : TerminalTheme.textSecondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(active ? TerminalTheme.accentAmber : TerminalTheme.surface)
                .clipShape(Capsule())
        }
    }

    @ViewBuilder
    private var sectionContent: some View {
        switch selectedSection {
        case 0:
            architectureSection
        case 1:
            coreTechSection
        case 2:
            multimodalSection
        case 3:
            hardwareAndDataCenterSection
        default:
            productSection
        }
    }

    // MARK: - Section 0: Frontier Architectures
    private var architectureSection: some View {
        let items = ModelArchitecture.allCases.filter { arch in
            let unlocked = engine.state.unlockedArchitectures.contains(arch)
            let researching = engine.state.activeArchResearch?.arch == arch
            let ready = !unlocked && !researching && engine.state.activeArchResearch == nil
                && engine.state.researchers >= arch.minResearchers && engine.state.cash >= arch.researchCostUSD
            switch statusFilter {
            case 1: return ready
            case 2: return unlocked
            default: return true
            }
        }

        return LazyVStack(spacing: 10) {
            if items.isEmpty {
                emptyFilterNotice
            }
            ForEach(items) { arch in
                let unlocked = engine.state.unlockedArchitectures.contains(arch)
                let researching = engine.state.activeArchResearch?.arch == arch
                let reqMonths = engine.state.background == .bigTechResearcher ? max(1, arch.researchMonths - 1) : arch.researchMonths
                let hasStaff = engine.state.researchers >= arch.minResearchers
                let hasCash = engine.state.cash >= arch.researchCostUSD
                let slotFree = engine.state.activeArchResearch == nil
                let canStart = !unlocked && !researching && slotFree && hasStaff && hasCash

                GlassCard(accentBorder: canStart ? TerminalTheme.accentCyan.opacity(0.6) : (unlocked ? TerminalTheme.accentGreen.opacity(0.35) : nil)) {
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text(arch.rawValue)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                            if unlocked {
                                TagPill(text: "已掌握", color: TerminalTheme.accentGreen)
                            } else if researching {
                                TagPill(text: "研发中", color: TerminalTheme.accentAmber)
                            } else if canStart {
                                TagPill(text: "✓ 可立项", color: TerminalTheme.accentGreen)
                            } else {
                                TagPill(text: "倍率 \(String(format: "%.2fx", arch.qualityMultiplier))", color: TerminalTheme.accentCyan)
                            }
                        }

                        Text(arch.aaAdvantageSummary)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(TerminalTheme.accentCyan)

                        Text(arch.description)
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)

                        if !unlocked && !researching {
                            HStack(spacing: 6) {
                                requirementPill(ok: hasStaff, text: "研究员 \(engine.state.researchers)/\(arch.minResearchers)")
                                requirementPill(ok: hasCash, text: Formatters.currency(arch.researchCostUSD))
                                if !slotFree {
                                    TagPill(text: "架构槽忙碌", color: TerminalTheme.accentAmber)
                                }
                                Spacer()
                            }

                            Button {
                                Haptics.light()
                                engine.startArchResearch(arch)
                            } label: {
                                HStack {
                                    Text("立项攻关（\(reqMonths) 个月 · 算力效率 \(String(format: "%.2fx", arch.computeEfficiency))）")
                                        .font(.system(size: 11, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(arch.researchCostUSD))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(canStart ? .black : TerminalTheme.textSecondary)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 8)
                                .background(canStart ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Section 1: Core Techs & TPS Acceleration
    private var coreTechSection: some View {
        let staff = engine.state.researchers + engine.state.infraEngineers
        let items = CoreTechItem.allCases.filter { tech in
            if selectedTechCategory != .all && tech.category != selectedTechCategory { return false }
            let unlocked = engine.state.unlockedTechs.contains(tech)
            let researching = engine.state.activeTechResearch?.tech == tech
            let ready = !unlocked && !researching && engine.state.activeTechResearch == nil
                && staff >= tech.minStaff && engine.state.cash >= tech.costUSD
            switch statusFilter {
            case 1: return ready
            case 2: return unlocked
            default: return true
            }
        }

        return LazyVStack(spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(CoreTechCategory.allCases) { cat in
                        Button {
                            Haptics.light()
                            selectedTechCategory = cat
                        } label: {
                            Text(cat.rawValue)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(selectedTechCategory == cat ? .black : .white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(selectedTechCategory == cat ? TerminalTheme.accentPurple : TerminalTheme.surface)
                                .clipShape(Capsule())
                        }
                    }
                }
            }

            if items.isEmpty {
                emptyFilterNotice
            }

            ForEach(items) { tech in
                let unlocked = engine.state.unlockedTechs.contains(tech)
                let researching = engine.state.activeTechResearch?.tech == tech
                let hasStaff = staff >= tech.minStaff
                let hasCash = engine.state.cash >= tech.costUSD
                let slotFree = engine.state.activeTechResearch == nil
                let canStart = !unlocked && !researching && slotFree && hasStaff && hasCash

                GlassCard(accentBorder: canStart ? TerminalTheme.accentPurple.opacity(0.6) : (unlocked ? TerminalTheme.accentGreen.opacity(0.35) : nil)) {
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text(tech.rawValue)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                            if unlocked {
                                TagPill(text: "已应用", color: TerminalTheme.accentGreen)
                            } else if researching {
                                TagPill(text: "攻关中", color: TerminalTheme.accentAmber)
                            } else if canStart {
                                TagPill(text: "✓ 可立项", color: TerminalTheme.accentGreen)
                            } else {
                                TagPill(text: "\(tech.months) 个月", color: TerminalTheme.accentPurple)
                            }
                        }

                        HStack(spacing: 6) {
                            TagPill(text: tech.category.rawValue, color: TerminalTheme.accentPurple)
                            if tech.tpsBonus > 0 {
                                TagPill(text: "TPS +\(Int(tech.tpsBonus)) tok/s", color: TerminalTheme.accentCyan)
                            }
                        }

                        Text(tech.benefitSummary)
                            .font(.system(size: 11))
                            .foregroundColor(unlocked ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)

                        if !unlocked && !researching {
                            HStack(spacing: 6) {
                                requirementPill(ok: hasStaff, text: "研发+系统 \(staff)/\(tech.minStaff)")
                                requirementPill(ok: hasCash, text: Formatters.currency(tech.costUSD))
                                if !slotFree {
                                    TagPill(text: "技术槽忙碌", color: TerminalTheme.accentAmber)
                                }
                                Spacer()
                            }

                            Button {
                                Haptics.light()
                                engine.startTechResearch(tech)
                            } label: {
                                HStack {
                                    Text("启动技术研发（\(tech.months) 个月）")
                                        .font(.system(size: 11, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(tech.costUSD))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(canStart ? .black : TerminalTheme.textSecondary)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 8)
                                .background(canStart ? TerminalTheme.accentPurple : TerminalTheme.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Section 2: Multimodal Capabilities
    private var multimodalSection: some View {
        let items = MultimodalCapability.allCases.filter { cap in
            let unlocked = engine.state.unlockedMultimodal.contains(cap)
            let researching = engine.state.activeMultimodalResearch?.capability == cap
            let cost = engine.multimodalResearchCost(for: cap)
            let ready = !unlocked && !researching && engine.state.activeMultimodalResearch == nil
                && engine.state.researchers >= cap.minResearchers && engine.state.cash >= cost
            switch statusFilter {
            case 1: return ready
            case 2: return unlocked
            default: return true
            }
        }

        return LazyVStack(spacing: 10) {
            if engine.state.talents.contains(.multimodalPioneer) {
                HStack {
                    TagPill(text: "多模态先驱天赋生效：研发费用 -30% · 非 LLM 收入 +20%", color: TerminalTheme.accentGreen)
                    Spacer()
                }
            }
            if items.isEmpty {
                emptyFilterNotice
            }
            ForEach(items) { cap in
                let unlocked = engine.state.unlockedMultimodal.contains(cap)
                let researching = engine.state.activeMultimodalResearch?.capability == cap
                let actualCost = engine.multimodalResearchCost(for: cap)
                let hasStaff = engine.state.researchers >= cap.minResearchers
                let hasCash = engine.state.cash >= actualCost
                let slotFree = engine.state.activeMultimodalResearch == nil
                let canStart = !unlocked && !researching && slotFree && hasStaff && hasCash

                GlassCard(accentBorder: canStart ? TerminalTheme.accentPurple.opacity(0.6) : (unlocked ? TerminalTheme.accentGreen.opacity(0.35) : nil)) {
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text(cap.rawValue)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                            if unlocked {
                                TagPill(text: "已可挂载", color: TerminalTheme.accentGreen)
                            } else if researching {
                                TagPill(text: "研发中", color: TerminalTheme.accentAmber)
                            } else if canStart {
                                TagPill(text: "✓ 可立项", color: TerminalTheme.accentGreen)
                            } else {
                                TagPill(text: "\(cap.researchMonths) 个月", color: TerminalTheme.accentPurple)
                            }
                        }

                        HStack(spacing: 6) {
                            TagPill(text: "Elo +\(cap.eloBonus)", color: TerminalTheme.accentCyan)
                            TagPill(text: "收入 +\(Int(cap.revenueBonusPct * 100))%", color: TerminalTheme.accentGreen)
                            TagPill(text: "训练算力 +\(Int(cap.trainingComputeOverhead * 100))%", color: TerminalTheme.accentAmber)
                        }

                        Text(cap.summary)
                            .font(.system(size: 11))
                            .foregroundColor(unlocked ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)

                        if !unlocked && !researching {
                            HStack(spacing: 6) {
                                requirementPill(ok: hasStaff, text: "研究员 \(engine.state.researchers)/\(cap.minResearchers)")
                                requirementPill(ok: hasCash, text: Formatters.currency(actualCost))
                                if !slotFree {
                                    TagPill(text: "多模态槽忙碌", color: TerminalTheme.accentAmber)
                                }
                                Spacer()
                            }

                            Button {
                                Haptics.light()
                                engine.startMultimodalResearch(cap)
                            } label: {
                                HStack {
                                    Text("立项多模态专项（\(cap.researchMonths) 个月）")
                                        .font(.system(size: 11, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(actualCost))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(canStart ? .black : TerminalTheme.textSecondary)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 8)
                                .background(canStart ? TerminalTheme.accentPurple : TerminalTheme.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Section 3: Data Centers & Frontier Hardware
    private var hardwareAndDataCenterSection: some View {
        let sites = DataCenterSite.allCases.filter { site in
            let built = engine.state.builtDataCenters.contains(site)
            let building = engine.state.activeDCConstruction?.site == site
            let ready = !built && !building && engine.state.activeDCConstruction == nil && engine.state.cash >= site.buildCostUSD
            switch statusFilter {
            case 1: return ready
            case 2: return built
            default: return true
            }
        }

        let hwItems = HardwareTechItem.allCases.filter { hw in
            let unlocked = engine.state.unlockedHardwareTechs.contains(hw)
            let researching = engine.state.activeHardwareResearch?.hw == hw
            let cost = engine.hardwareResearchCost(for: hw)
            let ready = !unlocked && !researching && engine.state.activeHardwareResearch == nil
                && engine.state.infraEngineers >= hw.minInfraEngineers && engine.state.cash >= cost
            switch statusFilter {
            case 1: return ready
            case 2: return unlocked
            default: return true
            }
        }

        return LazyVStack(spacing: 12) {
            if sites.isEmpty && hwItems.isEmpty {
                emptyFilterNotice
            }

            if !sites.isEmpty {
                HStack {
                    Image(systemName: "building.columns.fill")
                        .foregroundColor(TerminalTheme.accentGreen)
                    Text("全球自建超级算力中心（当前 \(String(format: "%.1f", engine.state.powerCapacityMW)) MW）")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }

                ForEach(sites) { site in
                    let built = engine.state.builtDataCenters.contains(site)
                    let building = engine.state.activeDCConstruction?.site == site
                    let hasCash = engine.state.cash >= site.buildCostUSD
                    let slotFree = engine.state.activeDCConstruction == nil
                    let canStart = !built && !building && slotFree && hasCash

                    GlassCard(accentBorder: canStart ? TerminalTheme.accentGreen.opacity(0.6) : (built ? TerminalTheme.accentGreen.opacity(0.35) : nil)) {
                        VStack(alignment: .leading, spacing: 7) {
                            HStack {
                                Text(site.rawValue)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                Spacer()
                                if built {
                                    TagPill(text: "已并网投运", color: TerminalTheme.accentGreen)
                                } else if building {
                                    TagPill(text: "施工中", color: TerminalTheme.accentAmber)
                                } else if canStart {
                                    TagPill(text: "✓ 可开工", color: TerminalTheme.accentGreen)
                                } else {
                                    TagPill(text: "工期 \(site.buildMonths) 月", color: TerminalTheme.accentCyan)
                                }
                            }

                            Text(site.perkSummary)
                                .font(.system(size: 11))
                                .foregroundColor(built ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)

                            if !built && !building {
                                Button {
                                    Haptics.medium()
                                    engine.startDataCenterBuild(site)
                                } label: {
                                    HStack {
                                        Text("开工建设（+\(Int(site.addedMW)) MW · \(site.buildMonths) 月）")
                                            .font(.system(size: 12, weight: .bold))
                                        Spacer()
                                        Text(Formatters.currency(site.buildCostUSD))
                                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    }
                                    .foregroundColor(canStart ? .black : TerminalTheme.textSecondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(canStart ? TerminalTheme.accentGreen : TerminalTheme.surfaceElevated)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                            }
                        }
                    }
                }
            }

            if !hwItems.isEmpty {
                HStack {
                    Image(systemName: "memorychip.fill")
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text("半导体与超算硬件自研（\(engine.state.unlockedHardwareTechs.count)/\(HardwareTechItem.allCases.count)）")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.talents.contains(.siliconArchitect) {
                        TagPill(text: "芯片狂人 -25%", color: TerminalTheme.accentGreen)
                    }
                }
                .padding(.top, 4)

                ForEach(hwItems) { hw in
                    let unlocked = engine.state.unlockedHardwareTechs.contains(hw)
                    let researching = engine.state.activeHardwareResearch?.hw == hw
                    let actualCost = engine.hardwareResearchCost(for: hw)
                    let hasInfra = engine.state.infraEngineers >= hw.minInfraEngineers
                    let hasCash = engine.state.cash >= actualCost
                    let slotFree = engine.state.activeHardwareResearch == nil
                    let canStart = !unlocked && !researching && slotFree && hasInfra && hasCash

                    GlassCard(accentBorder: canStart ? TerminalTheme.accentAmber.opacity(0.6) : (unlocked ? TerminalTheme.accentGreen.opacity(0.35) : nil)) {
                        VStack(alignment: .leading, spacing: 7) {
                            HStack {
                                Text(hw.rawValue)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                Spacer()
                                if unlocked {
                                    TagPill(text: "已量产", color: TerminalTheme.accentGreen)
                                } else if researching {
                                    TagPill(text: "攻关中", color: TerminalTheme.accentAmber)
                                } else if canStart {
                                    TagPill(text: "✓ 可立项", color: TerminalTheme.accentGreen)
                                } else {
                                    TagPill(text: "\(hw.months) 个月", color: TerminalTheme.accentAmber)
                                }
                            }

                            if hw.tpsBonus > 0 {
                                TagPill(text: "硬件 TPS +\(Int(hw.tpsBonus)) tok/s", color: TerminalTheme.accentCyan)
                            }

                            Text(hw.summary)
                                .font(.system(size: 11))
                                .foregroundColor(unlocked ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)

                            if !unlocked && !researching {
                                HStack(spacing: 6) {
                                    requirementPill(ok: hasInfra, text: "系统师 \(engine.state.infraEngineers)/\(hw.minInfraEngineers)")
                                    requirementPill(ok: hasCash, text: Formatters.currency(actualCost))
                                    if !slotFree {
                                        TagPill(text: "硬件槽忙碌", color: TerminalTheme.accentAmber)
                                    }
                                    Spacer()
                                }

                                Button {
                                    Haptics.light()
                                    engine.startHardwareResearch(hw)
                                } label: {
                                    HStack {
                                        Text("立项硬件研发（\(hw.months) 个月）")
                                            .font(.system(size: 11, weight: .bold))
                                        Spacer()
                                        Text(Formatters.currency(actualCost))
                                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    }
                                    .foregroundColor(canStart ? .black : TerminalTheme.textSecondary)
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 8)
                                    .background(canStart ? TerminalTheme.accentAmber : TerminalTheme.surfaceElevated)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Section 4: Commercial Products (With v1 -> v4 Upgrades!)
    private var productSection: some View {
        LazyVStack(spacing: 10) {
            ForEach(AIProductType.allCases) { prod in
                let launched = engine.state.launchedProducts.contains(prod)
                let level = engine.state.productLevel(for: prod)
                let liveRev = engine.state.estimatedProductMonthlyRevenue(prod)
                let upgradeCost = engine.productUpgradeCost(for: prod)
                let canLaunch = !launched && engine.state.bestPlayerElo >= prod.minEloRequired && engine.state.cash >= prod.launchCostUSD
                let canUpgrade = launched && level < 4 && engine.state.cash >= upgradeCost

                GlassCard(accentBorder: launched ? TerminalTheme.accentGreen.opacity(0.45) : (canLaunch ? TerminalTheme.accentCyan.opacity(0.55) : nil)) {
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text(prod.rawValue)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                            if launched {
                                TagPill(text: "v\(level).0 运营中", color: TerminalTheme.accentGreen)
                            } else {
                                TagPill(text: "需 Elo ≥\(prod.minEloRequired)", color: engine.state.bestPlayerElo >= prod.minEloRequired ? TerminalTheme.accentGreen : TerminalTheme.accentAmber)
                            }
                        }

                        Text(prod.summary)
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)

                        HStack {
                            Text(launched
                                 ? "当前月流水 \(Formatters.currency(liveRev))/月（版本加成 +\((level - 1) * 35)%）"
                                 : "基准月流水 \(Formatters.currency(prod.baseMonthlyRevenueUSD))/月")
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundColor(TerminalTheme.accentGreen)
                            Spacer()
                        }

                        if !launched {
                            Button {
                                Haptics.medium()
                                engine.launchProduct(prod)
                            } label: {
                                HStack {
                                    Text("立项并正式发布 v1.0")
                                        .font(.system(size: 12, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(prod.launchCostUSD))
                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(canLaunch ? .black : TerminalTheme.textSecondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(canLaunch ? TerminalTheme.accentGreen : TerminalTheme.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        } else if level < 4 {
                            Button {
                                Haptics.medium()
                                engine.upgradeProduct(prod)
                            } label: {
                                HStack {
                                    Text("迭代升级至 v\(level + 1).0（月流水再 +35%）")
                                        .font(.system(size: 11, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(upgradeCost))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(canUpgrade ? .black : TerminalTheme.textSecondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(canUpgrade ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        } else {
                            HStack {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(TerminalTheme.accentAmber)
                                Text("已迭代至终极旗舰版 v4.0（+105% 商业变现倍率）")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(TerminalTheme.accentAmber)
                            }
                        }
                    }
                }
            }
        }
    }

    private func requirementPill(ok: Bool, text: String) -> some View {
        HStack(spacing: 3) {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.system(size: 9))
            Text(text)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
        }
        .foregroundColor(ok ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background((ok ? TerminalTheme.accentGreen : TerminalTheme.accentRed).opacity(0.12))
        .clipShape(Capsule())
    }

    private var emptyFilterNotice: some View {
        GlassCard {
            HStack {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .foregroundColor(TerminalTheme.textSecondary)
                Text("当前筛选条件下暂无项目，切换「全部」可查看完整路线图。")
                    .font(.system(size: 12))
                    .foregroundColor(TerminalTheme.textSecondary)
                Spacer()
            }
        }
    }
}
