import SwiftUI

struct RDCenterView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var selectedSection: Int = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                headerSummaryCard

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        sectionTabPill("前沿架构", idx: 0)
                        sectionTabPill("技术/TPS", idx: 1)
                        sectionTabPill("多模态专项", idx: 2)
                        sectionTabPill("硬件/算力中心", idx: 3)
                        sectionTabPill("商业产品", idx: 4)
                    }
                }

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
            .padding(14)
        }
        .background(TerminalTheme.background)
    }

    private var headerSummaryCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "atom")
                        .foregroundColor(TerminalTheme.accentCyan)
                    Text("前沿研发中心 (R&D Center)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: "研 \(engine.state.researchers) · 系 \(engine.state.infraEngineers)", color: TerminalTheme.accentPurple)
                }
                Text("四条研发管线可并行推进：前沿架构、底层软件/TPS 加速、半导体硬件自研与全球超级算力中心建设。")
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.textSecondary)

                if let ar = engine.state.activeArchResearch {
                    activeLine(tag: "架构在研", color: TerminalTheme.accentCyan, text: "\(ar.arch.rawValue) · 剩 \(ar.monthsRemaining)/\(ar.totalMonths) 月", progress: Double(ar.totalMonths - ar.monthsRemaining) / Double(max(1, ar.totalMonths)))
                }
                if let tr = engine.state.activeTechResearch {
                    activeLine(tag: "技术在研", color: TerminalTheme.accentPurple, text: "\(tr.tech.rawValue) · 剩 \(tr.monthsRemaining)/\(tr.totalMonths) 月", progress: Double(tr.totalMonths - tr.monthsRemaining) / Double(max(1, tr.totalMonths)))
                }
                if let mr = engine.state.activeMultimodalResearch {
                    activeLine(tag: "多模态研", color: TerminalTheme.accentPurple, text: "\(mr.capability.rawValue) · 剩 \(mr.monthsRemaining)/\(mr.totalMonths) 月", progress: Double(mr.totalMonths - mr.monthsRemaining) / Double(max(1, mr.totalMonths)))
                }
                if let hr = engine.state.activeHardwareResearch {
                    activeLine(tag: "硬件在研", color: TerminalTheme.accentAmber, text: "\(hr.hw.rawValue) · 剩 \(hr.monthsRemaining)/\(hr.totalMonths) 月", progress: Double(hr.totalMonths - hr.monthsRemaining) / Double(max(1, hr.totalMonths)))
                }
                if let dc = engine.state.activeDCConstruction {
                    activeLine(tag: "算力施工", color: TerminalTheme.accentGreen, text: "\(dc.site.rawValue) · 剩 \(dc.monthsRemaining)/\(dc.totalMonths) 月", progress: Double(dc.totalMonths - dc.monthsRemaining) / Double(max(1, dc.totalMonths)))
                }
            }
        }
    }

    private func activeLine(tag: String, color: Color, text: String, progress: Double) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                TagPill(text: tag, color: color)
                Text(text)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Spacer()
            }
            ProgressView(value: min(1.0, max(0.05, progress)))
                .tint(color)
        }
    }

    private var architectureSection: some View {
        VStack(spacing: 10) {
            ForEach(ModelArchitecture.allCases) { arch in
                let unlocked = engine.state.unlockedArchitectures.contains(arch)
                let researching = engine.state.activeArchResearch?.arch == arch
                let reqMonths = engine.state.background == .bigTechResearcher ? max(1, arch.researchMonths - 1) : arch.researchMonths

                GlassCard {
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
                            } else {
                                TagPill(text: "倍率 \(String(format: "%.2fx", arch.qualityMultiplier))", color: TerminalTheme.accentCyan)
                            }
                        }

                        Text(arch.description)
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)

                        if arch.speedBonusTokSec > 0 {
                            Text("AA 推理吞吐加成：+\(Int(arch.speedBonusTokSec)) tok/s")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundColor(TerminalTheme.accentGreen)
                        }

                        if !unlocked && !researching {
                            Button {
                                Haptics.light()
                                engine.startArchResearch(arch)
                            } label: {
                                HStack {
                                    Text("立项攻关（\(reqMonths)月 · 需 ≥\(arch.minResearchers) 研究员）")
                                        .font(.system(size: 11, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(arch.researchCostUSD))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(.black)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 8)
                                .background(TerminalTheme.accentCyan)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }
        }
    }

    private var coreTechSection: some View {
        VStack(spacing: 10) {
            ForEach(CoreTechItem.allCases) { tech in
                let unlocked = engine.state.unlockedTechs.contains(tech)
                let researching = engine.state.activeTechResearch?.tech == tech

                GlassCard {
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
                            } else {
                                TagPill(text: "\(tech.months) 个月", color: TerminalTheme.accentPurple)
                            }
                        }

                        if tech.tpsBonus > 0 {
                            TagPill(text: "TPS +\(Int(tech.tpsBonus)) tok/s", color: TerminalTheme.accentCyan)
                        }

                        Text(tech.benefitSummary)
                            .font(.system(size: 11))
                            .foregroundColor(unlocked ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)

                        if !unlocked && !researching {
                            Button {
                                Haptics.light()
                                engine.startTechResearch(tech)
                            } label: {
                                HStack {
                                    Text("启动技术研发（需 ≥\(tech.minStaff) 研发+系统）")
                                        .font(.system(size: 11, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(tech.costUSD))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(.black)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 8)
                                .background(TerminalTheme.accentPurple)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }
        }
    }

    private var hardwareAndDataCenterSection: some View {
        VStack(spacing: 12) {
            // Section A: Global Supercomputing Data Centers
            HStack {
                Image(systemName: "building.columns.fill")
                    .foregroundColor(TerminalTheme.accentGreen)
                Text("全球自建超级算力中心（当前 \(String(format: "%.1f", engine.state.powerCapacityMW)) MW）")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
            }

            ForEach(DataCenterSite.allCases) { site in
                let built = engine.state.builtDataCenters.contains(site)
                let building = engine.state.activeDCConstruction?.site == site

                GlassCard {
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
                                    Text("开工建设（+\(Int(site.addedMW)) MW）")
                                        .font(.system(size: 12, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(site.buildCostUSD))
                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(.black)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(TerminalTheme.accentGreen)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }

            // Section B: Frontier Semiconductor & Interconnect Hardware R&D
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

            ForEach(HardwareTechItem.allCases) { hw in
                let unlocked = engine.state.unlockedHardwareTechs.contains(hw)
                let researching = engine.state.activeHardwareResearch?.hw == hw
                let actualCost = engine.hardwareResearchCost(for: hw)

                GlassCard {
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
                            Button {
                                Haptics.light()
                                engine.startHardwareResearch(hw)
                            } label: {
                                HStack {
                                    Text("立项硬件研发（需 ≥\(hw.minInfraEngineers) 系统工程师）")
                                        .font(.system(size: 11, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(actualCost))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(.black)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 8)
                                .background(TerminalTheme.accentAmber)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }
        }
    }

    private var productSection: some View {
        VStack(spacing: 10) {
            ForEach(AIProductType.allCases) { prod in
                let launched = engine.state.launchedProducts.contains(prod)
                let liveRev = engine.state.estimatedProductMonthlyRevenue(prod)

                GlassCard {
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text(prod.rawValue)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                            if launched {
                                TagPill(text: "运营创收中", color: TerminalTheme.accentGreen)
                            } else {
                                TagPill(text: "需 Elo ≥\(prod.minEloRequired)", color: TerminalTheme.accentAmber)
                            }
                        }

                        Text(prod.summary)
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)

                        HStack {
                            Text(launched
                                 ? "当前实估月流水 \(Formatters.currency(liveRev))/月"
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
                                    Text("立项并正式发布产品")
                                        .font(.system(size: 12, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(prod.launchCostUSD))
                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(.black)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(TerminalTheme.accentGreen)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }
        }
    }

    private func sectionTabPill(_ title: String, idx: Int) -> some View {
        Button {
            Haptics.light()
            selectedSection = idx
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(selectedSection == idx ? .black : .white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(selectedSection == idx ? TerminalTheme.accentCyan : TerminalTheme.surface)
                .clipShape(Capsule())
        }
    }

    private var multimodalSection: some View {
        VStack(spacing: 10) {
            if engine.state.talents.contains(.multimodalPioneer) {
                HStack {
                    TagPill(text: "多模态先驱天赋生效：研发费用 -30% · 非 LLM 收入 +20%", color: TerminalTheme.accentGreen)
                    Spacer()
                }
            }

            ForEach(MultimodalCapability.allCases) { cap in
                let unlocked = engine.state.unlockedMultimodal.contains(cap)
                let researching = engine.state.activeMultimodalResearch?.capability == cap
                let actualCost = engine.multimodalResearchCost(for: cap)

                GlassCard {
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
                            } else {
                                TagPill(text: "\(cap.researchMonths) 个月", color: TerminalTheme.accentPurple)
                            }
                        }

                        Text(cap.summary)
                            .font(.system(size: 11))
                            .foregroundColor(unlocked ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)

                        if !unlocked && !researching {
                            Button {
                                Haptics.light()
                                engine.startMultimodalResearch(cap)
                            } label: {
                                HStack {
                                    Text("立项多模态专项（需 ≥\(cap.minResearchers) 研究员）")
                                        .font(.system(size: 11, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(actualCost))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(.black)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 8)
                                .background(TerminalTheme.accentPurple)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }
        }
    }
}
