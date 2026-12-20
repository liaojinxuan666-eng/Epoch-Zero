import SwiftUI

struct TrainModelSheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    @State private var modelName: String = ""
    @State private var selectedDomain: ModelDomain = .llm
    @State private var selectedArch: ModelArchitecture = .lstm
    @State private var selectedScale: ParameterScale = .p100M
    @State private var selectedData: DataStrategy = .curatedCode
    @State private var selectedPrecision: TrainingPrecision = .bf16Balanced
    @State private var selectedTokenBudget: TrainingTokenBudget = .standardChinchilla
    @State private var selectedMultimodal: Set<MultimodalCapability> = []

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        nameCard
                        domainCard
                        multimodalCard
                        architectureCard
                        scaleCard
                        precisionCard
                        tokenBudgetCard
                        dataCard
                        summaryAndLaunchCard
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
                if let latest = engine.state.unlockedArchitectures.last {
                    selectedArch = latest
                }
                let codenames = ["Project Orion", "Project Strawberry", "Project Q-Star", "Project Nova", "Project Titan", "Project Nebula", "Project Zenith", "Project Aurora"]
                let idx = (engine.state.releasedModels.count + engine.state.modelVault.count) % codenames.count
                modelName = codenames[idx]
            }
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
                                        Text("+\(Int(cap.trainingComputeOverhead * 100))% 算力")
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
                        Button {
                            selectedScale = scale
                        } label: {
                            VStack(spacing: 2) {
                                Text(scale.rawValue)
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundColor(enoughStaff ? .white : TerminalTheme.textSecondary)
                                Text("\(Int(scale.computeRequired))U")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(TerminalTheme.textSecondary)
                                Text("需\(scale.minResearchers)人")
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .foregroundColor(enoughStaff ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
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
                    }
                }
            }
        }
    }

    private var dataCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("训练语料策略")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)
                ForEach(DataStrategy.allCases) { data in
                    selectionRow(
                        title: "\(data.rawValue) · \(Formatters.currency(data.costUSD))",
                        subtitle: data.summary,
                        isSelected: selectedData == data,
                        accent: TerminalTheme.accentCyan
                    ) {
                        selectedData = data
                    }
                }
            }
        }
    }

    private var summaryAndLaunchCard: some View {
        let mmMult = 1.0 + selectedMultimodal.reduce(0.0) { $0 + $1.trainingComputeOverhead }
        let mmEloBonus = selectedMultimodal.reduce(0) { $0 + $1.eloBonus }
        let totalNeeded = selectedScale.computeRequired * selectedDomain.computeMultiplier * mmMult * selectedPrecision.computeMultiplier * selectedTokenBudget.computeMultiplier
        let bgSpeedBonus = engine.state.background == .bigTechResearcher ? 1.15 : 1.0
        let monthlyPower = max(
            1.0,
            engine.state.effectiveComputePerMonth
                * selectedArch.computeEfficiency
                * engine.state.hq.engineeringSpeedMultiplier
                * engine.state.culture.speedMultiplier
                * bgSpeedBonus
        )
        let estMonths = max(1, Int(ceil(totalNeeded / monthlyPower)))
        let estElo = Int((selectedScale.baseEloPotential * selectedArch.qualityMultiplier + selectedData.eloBonus + selectedPrecision.eloBonus + selectedTokenBudget.eloBonus + Double(engine.state.harnessEloBonus + mmEloBonus)).rounded())
        let estAA = min(98, max(12, Int(((Double(estElo) - engine.state.aaBenchmarkBaseElo) / 9.2).rounded())))
        let enoughStaff = engine.state.researchers >= selectedScale.minResearchers

        return VStack(spacing: 12) {
            GlassCard(accentBorder: enoughStaff ? TerminalTheme.accentCyan : TerminalTheme.accentRed) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("预计基座预训练周期")
                            .foregroundColor(TerminalTheme.textSecondary)
                        Spacer()
                        Text("\(estMonths) 个月（总需 \(Int(totalNeeded)) U）")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundColor(estMonths > 12 ? TerminalTheme.accentAmber : TerminalTheme.accentGreen)
                    }
                    HStack {
                        Text("当前题库预估 AA 综合")
                            .foregroundColor(TerminalTheme.textSecondary)
                        Spacer()
                        Text("约 AA \(estAA)（代码 \(selectedArch.aaCodingBonus >= 0 ? "+" : "")\(selectedArch.aaCodingBonus) · 数学 \(selectedArch.aaMathBonus >= 0 ? "+" : "")\(selectedArch.aaMathBonus)）")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(TerminalTheme.accentCyan)
                    }
                    if mmEloBonus > 0 {
                        HStack {
                            Text("多模态模块能力加成")
                                .foregroundColor(TerminalTheme.textSecondary)
                            Spacer()
                            Text("+\(mmEloBonus) Elo")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(TerminalTheme.accentPurple)
                        }
                    }
                    HStack {
                        Text("前置数据筹备费")
                            .foregroundColor(TerminalTheme.textSecondary)
                        Spacer()
                        Text(Formatters.currency(selectedData.costUSD))
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(engine.state.cash >= selectedData.costUSD ? .white : TerminalTheme.accentRed)
                    }
                }
                .font(.system(size: 13))
            }

            Button {
                Haptics.medium()
                engine.startTraining(
                    name: modelName,
                    domain: selectedDomain,
                    arch: selectedArch,
                    scale: selectedScale,
                    data: selectedData,
                    multimodal: Array(selectedMultimodal),
                    precision: selectedPrecision,
                    tokenBudget: selectedTokenBudget
                )
                dismiss()
            } label: {
                Text(enoughStaff ? "启动【\(selectedDomain.shortBadge)】预训练 (阶段 1/5)" : "算法研究员不足（需 ≥\(selectedScale.minResearchers) 人）")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(enoughStaff ? .black : TerminalTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(enoughStaff ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!enoughStaff)
        }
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
