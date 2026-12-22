import SwiftUI

struct TrainModelSheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    @State private var modelName: String = ""
    @State private var selectedDomain: ModelDomain = .llm
    @State private var selectedArch: ModelArchitecture = .lstm
    @State private var selectedScale: ParameterScale = .p100M
    @State private var selectedData: DataStrategy = .curatedCode
    @State private var selectedDataMix: TrainingDataMix = .balanced
    @State private var selectedPrecision: TrainingPrecision = .bf16Balanced
    @State private var selectedTokenBudget: TrainingTokenBudget = .standardChinchilla
    @State private var selectedMultimodal: Set<MultimodalCapability> = []
    @State private var activePreset: TrainingRecipePreset? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Group {
                            if engine.state.ablationBreakthroughBonusElo > 0 {
                                ablationBanner
                            }
                            presetBarCard
                            nameCard
                            domainCard
                            multimodalCard
                            architectureCard
                        }
                        Group {
                            scaleCard
                            dataMixCard
                            precisionCard
                            tokenBudgetCard
                            dataCard
                            summaryAndLaunchCard
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("配置预训练任务")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
            .onAppear {
                if let latest = engine.state.unlockedArchitectures.max(by: { $0.qualityMultiplier < $1.qualityMultiplier }) {
                    selectedArch = latest
                }
                if let bestScale = ParameterScale.allCases.last(where: {
                    engine.state.researchers >= $0.minResearchers && !($0.requiresGovClearance && engine.state.regulatoryPressure >= 65)
                }) {
                    selectedScale = bestScale
                }
                let codenames = ["Project Orion", "Project Strawberry", "Project Q-Star", "Project Nova", "Project Titan", "Project Nebula", "Project Zenith", "Project Aurora"]
                let idx = (engine.state.releasedModels.count + engine.state.modelVault.count) % codenames.count
                modelName = codenames[idx]
            }
        }
    }

    private var ablationBanner: some View {
        GlassCard(accentBorder: TerminalTheme.accentGreen.opacity(0.75)) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundColor(TerminalTheme.accentGreen)
                VStack(alignment: .leading, spacing: 2) {
                    Text("消融实验科研突破待注入：+\(engine.state.ablationBreakthroughBonusElo) Elo")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(TerminalTheme.accentGreen)
                    Text("本次启动预训练将自动吸收研发中心的最新 Scaling Law 成果。")
                        .font(.system(size: 10))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
                Spacer()
            }
        }
    }

    private var presetBarCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "wand.and.stars")
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text("一键经典配方预设")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if let preset = activePreset {
                        TagPill(text: preset.rawValue, color: TerminalTheme.accentAmber)
                    }
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        ForEach(TrainingRecipePreset.allCases) { preset in
                            let isSelected = activePreset == preset
                            Button {
                                Haptics.light()
                                applyPreset(preset)
                            } label: {
                                Text(preset.rawValue)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(isSelected ? .black : .white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(isSelected ? TerminalTheme.accentAmber : TerminalTheme.background)
                                    .overlay(
                                        Capsule()
                                            .stroke(isSelected ? TerminalTheme.accentAmber : TerminalTheme.border, lineWidth: 1)
                                    )
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                if let preset = activePreset {
                    Text(preset.hint)
                        .font(.system(size: 10))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
            }
        }
    }

    private func applyPreset(_ preset: TrainingRecipePreset) {
        activePreset = preset
        let unlocked = engine.state.unlockedArchitectures
        let eligibleScales = ParameterScale.allCases.filter {
            engine.state.researchers >= $0.minResearchers && !($0.requiresGovClearance && engine.state.regulatoryPressure >= 65)
        }
        let maxScale = eligibleScales.last ?? .p100M

        switch preset {
        case .flagshipFrontier:
            selectedDomain = .llm
            selectedArch = unlocked.max(by: { $0.qualityMultiplier < $1.qualityMultiplier }) ?? .lstm
            selectedScale = maxScale
            selectedPrecision = .muonSecondOrder
            selectedTokenBudget = .standardChinchilla
            selectedDataMix = .balanced
            if engine.state.cash >= DataStrategy.syntheticFlywheel.costUSD && engine.state.bestPlayerElo >= 1150 {
                selectedData = .syntheticFlywheel
            } else if engine.state.cash >= DataStrategy.licensedData.costUSD {
                selectedData = .licensedData
            } else if engine.state.cash >= DataStrategy.curatedCode.costUSD {
                selectedData = .curatedCode
            } else {
                selectedData = .webCrawl
            }

        case .speedMini:
            selectedDomain = .llm
            selectedArch = unlocked.max(by: { $0.speedBonusTokSec < $1.speedBonusTokSec }) ?? (unlocked.last ?? .lstm)
            if eligibleScales.contains(.p7B) {
                selectedScale = .p7B
            } else if eligibleScales.contains(.p1B) {
                selectedScale = .p1B
            } else {
                selectedScale = maxScale
            }
            selectedPrecision = .bf16Balanced
            selectedTokenBudget = .overtrained2x
            selectedDataMix = .codeHeavy
            selectedData = engine.state.cash >= DataStrategy.curatedCode.costUSD ? .curatedCode : .webCrawl
            selectedMultimodal = []

        case .reasoningSpecialist:
            selectedDomain = .llm
            if unlocked.contains(.recursiveLooped) {
                selectedArch = .recursiveLooped
            } else if unlocked.contains(.reasoningRL) {
                selectedArch = .reasoningRL
            } else {
                selectedArch = unlocked.max(by: { ($0.aaMathBonus + $0.aaCodingBonus) < ($1.aaMathBonus + $1.aaCodingBonus) }) ?? .lstm
            }
            selectedScale = maxScale
            selectedPrecision = .muonSecondOrder
            selectedTokenBudget = .overtrained2x
            selectedDataMix = .mathScience
            selectedData = engine.state.cash >= DataStrategy.syntheticFlywheel.costUSD ? .syntheticFlywheel : (engine.state.cash >= DataStrategy.curatedCode.costUSD ? .curatedCode : .webCrawl)

        case .multimodalViral:
            selectedArch = unlocked.contains(.nativeOmni) ? .nativeOmni : (unlocked.max(by: { $0.qualityMultiplier < $1.qualityMultiplier }) ?? .lstm)
            selectedMultimodal = Set(engine.state.unlockedMultimodal)
            selectedDomain = engine.state.unlockedMultimodal.contains(.physicsVideo) ? .videoGen : .llm
            selectedScale = maxScale
            selectedPrecision = .bf16Balanced
            selectedTokenBudget = .standardChinchilla
            selectedDataMix = .creativeDialogue
            selectedData = engine.state.cash >= DataStrategy.licensedData.costUSD ? .licensedData : (engine.state.cash >= DataStrategy.curatedCode.costUSD ? .curatedCode : .webCrawl)
        }
    }

    private var nameCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("内部秘密研发代号（发布时再取正式商品名）")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)
                TextField("例如：Project Orion / Project Strawberry", text: $modelName)
                    .padding(10)
                    .background(TerminalTheme.background)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .foregroundColor(.white)
            }
        }
    }

    private var domainCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("模型赛道（支持 LLM 及 5 大非 LLM 路线）")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(TerminalTheme.accentAmber)
                ForEach(ModelDomain.allCases) { domain in
                    selectionRow(
                        title: "\(domain.rawValue) · 算力 \(String(format: "%.2fx", domain.computeMultiplier))",
                        subtitle: domain.summary,
                        isSelected: selectedDomain == domain,
                        accent: TerminalTheme.accentAmber
                    ) {
                        selectedDomain = domain
                        activePreset = nil
                    }
                }
            }
        }
    }

    private var multimodalCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("挂载专门研发的多模态功能")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentPurple)
                    Spacer()
                    TagPill(text: "已选 \(selectedMultimodal.count) 项", color: TerminalTheme.accentPurple)
                }

                if engine.state.unlockedMultimodal.isEmpty {
                    Text("尚未解锁专门多模态模块。可前往【研发中心 → 多模态】立项攻克视觉、实时语音、视频、GUI 操控与 3D 具身模块后再挂载。")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                } else {
                    ForEach(engine.state.unlockedMultimodal) { cap in
                        let isOn = selectedMultimodal.contains(cap)
                        Button {
                            if isOn {
                                selectedMultimodal.remove(cap)
                            } else {
                                selectedMultimodal.insert(cap)
                            }
                            activePreset = nil
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(isOn ? TerminalTheme.accentPurple : TerminalTheme.textSecondary)
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(cap.rawValue)
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.white)
                                        Spacer()
                                        Text("+\(Int(cap.trainingComputeOverhead * 100))% 算力 · +\(cap.eloBonus) Elo")
                                            .font(.system(size: 10, design: .monospaced))
                                            .foregroundColor(TerminalTheme.accentAmber)
                                    }
                                    Text(cap.summary)
                                        .font(.system(size: 10))
                                        .foregroundColor(TerminalTheme.textSecondary)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                            .padding(9)
                            .background(isOn ? TerminalTheme.accentPurple.opacity(0.20) : TerminalTheme.background)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(isOn ? TerminalTheme.accentPurple : TerminalTheme.border, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                    }
                }
            }
        }
    }

    private var architectureCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("选择底层架构（直观影响 AA 综合/代码/数学/速度）")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)
                ForEach(engine.state.unlockedArchitectures) { arch in
                    Button {
                        selectedArch = arch
                        activePreset = nil
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(arch.rawValue)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("效率 \(String(format: "%.2fx", arch.computeEfficiency))")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentAmber)
                            }
                            Text(arch.aaAdvantageSummary)
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(TerminalTheme.accentGreen)
                            Text(arch.description)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                                .multilineTextAlignment(.leading)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(selectedArch == arch ? TerminalTheme.accentCyan.opacity(0.2) : TerminalTheme.background)
                        .overlay(
                            RoundedRectangle(cornerRadius: 9)
                                .stroke(selectedArch == arch ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                }
            }
        }
    }

    private var scaleCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("参数规模（需满足算法研究员门槛）")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentCyan)
                    Spacer()
                    Text("当前 \(engine.state.researchers) 研究员")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(ParameterScale.allCases) { scale in
                        let enoughStaff = engine.state.researchers >= scale.minResearchers
                        let govFrozen = scale.requiresGovClearance && engine.state.regulatoryPressure >= 65
                        Button {
                            selectedScale = scale
                            activePreset = nil
                        } label: {
                            VStack(spacing: 2) {
                                Text(scale.rawValue)
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundColor(enoughStaff && !govFrozen ? .white : TerminalTheme.textSecondary)
                                Text("\(Int(scale.computeRequired))U")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(TerminalTheme.textSecondary)
                                Text(govFrozen ? "监管冻结" : "需\(scale.minResearchers)人")
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .foregroundColor(govFrozen ? TerminalTheme.accentRed : (enoughStaff ? TerminalTheme.accentGreen : TerminalTheme.accentRed))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(selectedScale == scale ? TerminalTheme.accentCyan.opacity(0.25) : TerminalTheme.background)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(selectedScale == scale ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                    }
                }
            }
        }
    }

    private var dataMixCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("预训练语料配比倾向（塑造模型特性）")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentCyan)
                    Spacer()
                    TagPill(text: selectedDataMix.shortLabel, color: TerminalTheme.accentCyan)
                }
                ForEach(TrainingDataMix.allCases) { mix in
                    selectionRow(
                        title: mix.rawValue,
                        subtitle: mix.summary,
                        isSelected: selectedDataMix == mix,
                        accent: TerminalTheme.accentCyan
                    ) {
                        selectedDataMix = mix
                        activePreset = nil
                    }
                }
            }
        }
    }

    private var precisionCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("训练精度与优化器策略")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(TerminalTheme.accentGreen)
                ForEach(TrainingPrecision.allCases) { p in
                    selectionRow(
                        title: p.rawValue,
                        subtitle: p.summary,
                        isSelected: selectedPrecision == p,
                        accent: TerminalTheme.accentGreen
                    ) {
                        selectedPrecision = p
                        activePreset = nil
                    }
                }
            }
        }
    }

    private var tokenBudgetCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("预训练 Token 规模与过训练比例")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(TerminalTheme.accentPurple)
                ForEach(TrainingTokenBudget.allCases) { tb in
                    selectionRow(
                        title: tb.rawValue,
                        subtitle: tb.summary,
                        isSelected: selectedTokenBudget == tb,
                        accent: TerminalTheme.accentPurple
                    ) {
                        selectedTokenBudget = tb
                        activePreset = nil
                    }
                }
            }
        }
    }

    private var dataCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("训练语料来源策略")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentCyan)
                    Spacer()
                    if engine.state.bestPlayerElo >= 1150 {
                        TagPill(text: "飞轮教师 +22 Elo", color: TerminalTheme.accentGreen)
                    }
                }
                ForEach(DataStrategy.allCases) { data in
                    let extra = (data == .syntheticFlywheel && engine.state.bestPlayerElo >= 1150) ? " · ✓ 触发旗舰教师蒸馏 +22 Elo" : ""
                    selectionRow(
                        title: "\(data.rawValue) · \(Formatters.currency(data.costUSD))",
                        subtitle: data.summary + extra,
                        isSelected: selectedData == data,
                        accent: TerminalTheme.accentCyan
                    ) {
                        selectedData = data
                        activePreset = nil
                    }
                }
            }
        }
    }

    private var summaryAndLaunchCard: some View {
        let pred = engine.predictTrainingOutcome(
            domain: selectedDomain,
            arch: selectedArch,
            scale: selectedScale,
            data: selectedData,
            dataMix: selectedDataMix,
            multimodal: Array(selectedMultimodal),
            precision: selectedPrecision,
            tokenBudget: selectedTokenBudget
        )
        let enoughStaff = engine.state.researchers >= selectedScale.minResearchers
        let enoughCash = engine.state.cash >= selectedData.costUSD
        let enoughCompute = engine.state.effectiveComputePerMonth >= 2
        let govFrozen = selectedScale.requiresGovClearance && engine.state.regulatoryPressure >= 65
        let canLaunch = enoughStaff && enoughCash && enoughCompute && !govFrozen

        let blockerText: String? = {
            if govFrozen { return "监管压力 ≥65%：联邦冻结了 \(selectedScale.rawValue) 超大规模预训练，请先降压" }
            if !enoughStaff { return "算法研究员不足（当前 \(engine.state.researchers) / 需 ≥\(selectedScale.minResearchers) 人）" }
            if !enoughCompute { return "集群有效算力不足 2 U/月，请先采购 GPU 或租用云算力" }
            if !enoughCash { return "可用现金不足，语料筹备需 \(Formatters.currency(selectedData.costUSD))" }
            return nil
        }()

        return VStack(spacing: 12) {
            GlassCard(accentBorder: canLaunch ? TerminalTheme.accentCyan : TerminalTheme.accentRed) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "chart.bar.xaxis")
                            .foregroundColor(TerminalTheme.accentCyan)
                        Text("全流程预期 AA 成绩单（含标准后训练）")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        TagPill(
                            text: "模拟排位 #\(pred.estRank)/\(pred.totalBoardCount)",
                            color: pred.estRank <= 3 ? TerminalTheme.accentAmber : TerminalTheme.accentCyan
                        )
                    }

                    HStack(spacing: 6) {
                        scoreCell("AA 综合", "\(pred.estAAIntel)", TerminalTheme.accentCyan)
                        scoreCell("编程", "\(pred.estAACoding)", TerminalTheme.accentGreen)
                        scoreCell("数学", "\(pred.estAAMath)", TerminalTheme.accentPurple)
                        scoreCell("速度", "\(Int(pred.estTPS))t/s", TerminalTheme.accentAmber)
                        scoreCell("延迟", String(format: "%.2fs", pred.estTTFT), .white)
                    }

                    Divider().background(TerminalTheme.border)

                    VStack(spacing: 5) {
                        HStack {
                            Text("预计基座预训练周期")
                                .foregroundColor(TerminalTheme.textSecondary)
                            Spacer()
                            Text("\(pred.estMonths) 个月（总需 \(Int(pred.totalComputeNeeded)) U）")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(pred.estMonths > 12 ? TerminalTheme.accentAmber : TerminalTheme.accentGreen)
                        }
                        HStack {
                            Text("预估上下文 / 月均炸梯风险")
                                .foregroundColor(TerminalTheme.textSecondary)
                            Spacer()
                            Text("\(pred.estContextWindow) · 风险 \(pred.estSpikeRiskPct)%")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(pred.estSpikeRiskPct >= 18 ? TerminalTheme.accentRed : TerminalTheme.accentGreen)
                        }
                        if pred.ablationBonusUsed > 0 || pred.teacherBonusUsed > 0 {
                            HStack {
                                Text("额外科研 / 蒸馏注入")
                                    .foregroundColor(TerminalTheme.textSecondary)
                                Spacer()
                                Text("+\(pred.ablationBonusUsed + pred.teacherBonusUsed) Elo")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentGreen)
                            }
                        }
                        HStack {
                            Text("前置数据筹备费")
                                .foregroundColor(TerminalTheme.textSecondary)
                            Spacer()
                            Text(Formatters.currency(selectedData.costUSD))
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(enoughCash ? .white : TerminalTheme.accentRed)
                        }
                    }
                    .font(.system(size: 12))

                    if let blocker = blockerText {
                        Text("⚠️ \(blocker)")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(TerminalTheme.accentRed)
                    }
                }
            }

            Button {
                Haptics.medium()
                engine.startTraining(
                    name: modelName,
                    domain: selectedDomain,
                    arch: selectedArch,
                    scale: selectedScale,
                    data: selectedData,
                    dataMix: selectedDataMix,
                    multimodal: Array(selectedMultimodal),
                    precision: selectedPrecision,
                    tokenBudget: selectedTokenBudget
                )
                dismiss()
            } label: {
                Text(canLaunch ? "启动【\(selectedDomain.shortBadge) · \(selectedDataMix.shortLabel)】预训练 (阶段 1/5)" : "暂不满足启动条件")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(canLaunch ? .black : TerminalTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(canLaunch ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!canLaunch)
        }
    }

    private func scoreCell(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(size: 9))
                .foregroundColor(TerminalTheme.textSecondary)
            Text(value)
                .font(.system(size: 12, weight: .black, design: .monospaced))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(TerminalTheme.background)
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }

    private func selectionRow(title: String, subtitle: String, isSelected: Bool, accent: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.textSecondary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(isSelected ? accent.opacity(0.2) : TerminalTheme.background)
            .overlay(
                RoundedRectangle(cornerRadius: 9)
                    .stroke(isSelected ? accent : TerminalTheme.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 9))
        }
    }
}
