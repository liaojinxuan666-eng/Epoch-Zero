import SwiftUI

struct ResearchLabView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var selectedTab: Int = 0 // 0: 训练控制台, 1: 算力与电力, 2: 基建与芯片
    @State private var gpuFilter: Int = 0   // 0: 已上市, 1: 全部, 2: 已持有
    @State private var showTrainSheet = false
    @State private var showAbortConfirm = false
    @State private var showEarlyStopConfirm = false

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                labTopTelemetryBar

                Picker("训练实验室分区", selection: $selectedTab) {
                    Text("训练控制台").tag(0)
                    Text("算力与电力").tag(1)
                    Text("基建与芯片").tag(2)
                }
                .pickerStyle(.segmented)

                if selectedTab == 0 {
                    trainingControlCard
                    modelVaultSection
                } else if selectedTab == 1 {
                    powerCapacityCard
                    gpuClusterSection
                    cloudComputeCard
                } else {
                    infraAndHarnessSection
                    customASICCard
                    unlockedArchSection
                }
            }
            .padding(14)
        }
        .background(TerminalTheme.background)
        .sheet(isPresented: $showTrainSheet) {
            TrainModelSheet()
                .environmentObject(engine)
        }
        .alert("确认中止当前训练？", isPresented: $showAbortConfirm) {
            Button("继续训练", role: .cancel) {}
            Button("中止并释放集群", role: .destructive) {
                Haptics.warning()
                engine.abortActiveTraining()
            }
        } message: {
            Text("当前进度与已投入的语料及阶段费用将无法退回，但会立即释放集群以启动新模型。")
        }
        .alert("确认提前截断预训练？", isPresented: $showEarlyStopConfirm) {
            Button("继续收敛", role: .cancel) {}
            Button("立刻进入阶段 2/5 退火", role: .destructive) {
                Haptics.medium()
                engine.earlyStopPretraining()
            }
        } message: {
            if let job = engine.state.activeTraining {
                let pct = Int(job.progress * 100)
                let estPenalty = Int(((1.0 - job.progress) * 140.0).rounded())
                Text("当前进度 \(pct)%，提前截断可省去剩余等待周期抢占发布窗口，但基座潜力将折损约 -\(estPenalty) Elo。")
            }
        }
    }

    // MARK: - Top Telemetry Summary Strip
    private var labTopTelemetryBar: some View {
        let totalGPUs = engine.state.gpuInventory.values.reduce(0, +)
        let powerRatio = min(1.0, engine.state.usedPowerMW / max(0.01, engine.state.powerCapacityMW))
        return GlassCard(accentBorder: engine.state.activeTraining != nil ? TerminalTheme.accentCyan.opacity(0.5) : nil) {
            HStack(spacing: 8) {
                telemetryBadge(
                    label: "有效算力",
                    value: "\(String(format: "%.0f", engine.state.effectiveComputePerMonth)) U/月",
                    color: TerminalTheme.accentCyan
                )
                telemetryBadge(
                    label: "在役 GPU",
                    value: "\(totalGPUs) 张",
                    color: TerminalTheme.accentPurple
                )
                telemetryBadge(
                    label: "电力负载",
                    value: "\(Int((powerRatio * 100).rounded()))%",
                    color: powerRatio > 0.85 ? TerminalTheme.accentRed : TerminalTheme.accentAmber
                )
                telemetryBadge(
                    label: "冷库模型",
                    value: "\(engine.state.modelVault.count) 款",
                    color: TerminalTheme.accentGreen
                )
            }
        }
    }

    private func telemetryBadge(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 9))
                .foregroundColor(TerminalTheme.textSecondary)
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

    // MARK: - Live Multi-Stage Model Training Control Card
    private var trainingControlCard: some View {
        GlassCard(accentBorder: engine.state.activeTraining?.hadLossSpike == true && engine.state.activeTraining?.spikeMitigated == false ? TerminalTheme.accentRed.opacity(0.85) : nil) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "cpu.fill")
                        .foregroundColor(TerminalTheme.accentCyan)
                    Text("大模型五阶段训练控制台")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.ablationBreakthroughBonusElo > 0 {
                        TagPill(text: "科研 +\(engine.state.ablationBreakthroughBonusElo) Elo", color: TerminalTheme.accentGreen)
                    } else {
                        TagPill(text: "MFU \(engine.activeTrainingMFUPercent())%", color: TerminalTheme.accentPurple)
                    }
                }

                if let job = engine.state.activeTraining {
                    activeJobView(job: job)
                } else {
                    idleLaunchView
                }
            }
        }
    }

    private func activeJobView(job: ActiveTrainingJob) -> some View {
        let pred = engine.predictLiveJobOutcome(job)
        let spikeRiskPct = Int((engine.monthlySpikeRisk(for: job.precision, overclocked: job.overclockActive, lrStabilized: job.lrStabilized) * 100.0).rounded())
        let monthsLeft = engine.activeTrainingEstMonthsLeft()
        let unmitigatedSpike = job.hadLossSpike && !job.spikeMitigated

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Text(job.name)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)
                    .lineLimit(1)
                if let teacher = job.distilledFromModelName {
                    TagPill(text: "蒸馏自 \(teacher)", color: TerminalTheme.accentGreen)
                }
                Spacer()
                TagPill(text: job.stage.rawValue, color: TerminalTheme.accentAmber)
            }

            PipelineStageDots(stage: job.stage)

            // Tags showing architecture / scale / data mix / active modifiers
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    TagPill(text: job.architecture.rawValue, color: TerminalTheme.accentCyan)
                    TagPill(text: job.scale.rawValue, color: TerminalTheme.accentPurple)
                    TagPill(text: job.dataMix.shortLabel, color: TerminalTheme.accentAmber)
                    if job.overclockActive {
                        TagPill(text: "⚡️超频 +40%", color: TerminalTheme.accentAmber)
                    }
                    if job.lrStabilized {
                        TagPill(text: "🎛LR稳态", color: TerminalTheme.accentGreen)
                    }
                    if job.extraEloBonus > 0 {
                        TagPill(text: "加成 +\(job.extraEloBonus) Elo", color: TerminalTheme.accentGreen)
                    }
                }
            }

            if job.stage == .pretraining {
                VStack(alignment: .leading, spacing: 8) {
                    // Live SwiftUI Loss Curve Telemetry Chart!
                    TrainingLossChartView(
                        lossHistory: job.lossHistory,
                        spikeIndices: job.spikeIndices,
                        currentLoss: job.currentLoss,
                        progress: job.progress
                    )

                    ProgressView(value: job.progress)
                        .tint(unmitigatedSpike ? TerminalTheme.accentRed : TerminalTheme.accentCyan)

                    HStack(spacing: 6) {
                        telemetryBadge(label: "进度 / 剩余", value: "\(Int(job.progress * 100))% · \(monthsLeft)月", color: TerminalTheme.accentCyan)
                        telemetryBadge(label: "实时 Loss", value: String(format: "%.2f", job.currentLoss), color: unmitigatedSpike ? TerminalTheme.accentRed : TerminalTheme.accentGreen)
                        telemetryBadge(label: "预估 AA / 排位", value: "AA \(pred.estAAIntel) · #\(pred.estRank)", color: TerminalTheme.accentAmber)
                        telemetryBadge(label: "炸梯风险", value: "\(spikeRiskPct)%", color: spikeRiskPct >= 18 ? TerminalTheme.accentRed : TerminalTheme.accentGreen)
                    }

                    // Urgent Loss Spike Recovery Button!
                    if unmitigatedSpike {
                        let recCost = engine.recoverSpikeCost(for: job)
                        let canRec = engine.state.cash >= recCost
                        Button {
                            Haptics.medium()
                            engine.recoverLossSpike()
                        } label: {
                            HStack {
                                Image(systemName: "bandage.fill")
                                Text("紧急回滚 Checkpoint & 清洗脏数据（挽回 -22 Elo）")
                                    .font(.system(size: 11, weight: .bold))
                                Spacer()
                                Text(Formatters.currency(recCost))
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                            }
                            .foregroundColor(canRec ? .white : TerminalTheme.textSecondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 9)
                            .background(canRec ? TerminalTheme.accentRed : TerminalTheme.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .disabled(!canRec)
                    }

                    // Live Pretraining Controls Grid
                    HStack(spacing: 6) {
                        let ocCost = engine.overclockCost(for: job)
                        let canOC = !job.overclockActive && engine.state.cash >= ocCost
                        Button {
                            Haptics.medium()
                            engine.overclockActiveTraining()
                        } label: {
                            VStack(spacing: 2) {
                                Text(job.overclockActive ? "⚡️ 超频中" : "⚡️ 算力超频 +40%")
                                    .font(.system(size: 10, weight: .bold))
                                Text(job.overclockActive ? "本周期生效" : Formatters.currency(ocCost))
                                    .font(.system(size: 9, design: .monospaced))
                            }
                            .foregroundColor(job.overclockActive ? TerminalTheme.accentAmber : (canOC ? .black : TerminalTheme.textSecondary))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(job.overclockActive ? TerminalTheme.accentAmber.opacity(0.18) : (canOC ? TerminalTheme.accentAmber : TerminalTheme.surfaceElevated))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .disabled(!canOC)

                        let lrCost = engine.stabilizeLRCost(for: job)
                        let canLR = !job.lrStabilized && engine.state.cash >= lrCost
                        Button {
                            Haptics.medium()
                            engine.stabilizeTrainingLR()
                        } label: {
                            VStack(spacing: 2) {
                                Text(job.lrStabilized ? "🎛 LR 已稳态" : "🎛 调参防炸梯")
                                    .font(.system(size: 10, weight: .bold))
                                Text(job.lrStabilized ? "+8 Elo · 风险减半" : Formatters.currency(lrCost))
                                    .font(.system(size: 9, design: .monospaced))
                            }
                            .foregroundColor(job.lrStabilized ? TerminalTheme.accentGreen : (canLR ? .black : TerminalTheme.textSecondary))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(job.lrStabilized ? TerminalTheme.accentGreen.opacity(0.18) : (canLR ? TerminalTheme.accentGreen : TerminalTheme.surfaceElevated))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .disabled(!canLR)

                        if job.progress >= 0.72 {
                            Button {
                                showEarlyStopConfirm = true
                            } label: {
                                VStack(spacing: 2) {
                                    Text("⏩ 提前截断")
                                        .font(.system(size: 10, weight: .bold))
                                    Text("立进退火")
                                        .font(.system(size: 9, design: .monospaced))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(TerminalTheme.accentPurple.opacity(0.85))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            } else if job.stage == .awaitingMidTraining || job.stage == .awaitingSFT || job.stage == .awaitingPostTraining || job.stage == .awaitingRedTeam {
                HStack(spacing: 6) {
                    telemetryBadge(label: "当前预测 AA", value: "AA \(pred.estAAIntel)", color: TerminalTheme.accentCyan)
                    telemetryBadge(label: "模拟排位", value: "#\(pred.estRank)", color: TerminalTheme.accentAmber)
                    telemetryBadge(label: "预计速度", value: "\(Int(pred.estTPS)) t/s", color: TerminalTheme.accentGreen)
                }

                Button {
                    Haptics.light()
                    engine.showPipelineSheet = true
                } label: {
                    Text("进入下一步管线决策：\(job.stage.rawValue)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(TerminalTheme.accentAmber)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            } else {
                HStack {
                    Image(systemName: "gearshape.2.fill")
                        .foregroundColor(TerminalTheme.accentGreen)
                    Text("阶段工程推进中，预计还需 \(job.stageMonthsRemaining) 个月 · 预测 AA \(pred.estAAIntel) (#\(pred.estRank))")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(TerminalTheme.accentGreen)
                    Spacer()
                }
            }

            HStack {
                Spacer()
                Button {
                    showAbortConfirm = true
                } label: {
                    Text("中止当前研发")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(TerminalTheme.accentRed.opacity(0.9))
                }
            }
        }
        .padding(10)
        .background(TerminalTheme.background)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var idleLaunchView: some View {
        let bestTeacher = engine.state.releasedModels.max(by: { $0.eloScore < $1.eloScore })
        let distillCost = engine.distillationCost(targetScale: .p7B)
        let canDistill = bestTeacher != nil
            && (bestTeacher?.eloScore ?? 0) >= 1000
            && engine.state.researchers >= ParameterScale.p7B.minResearchers
            && engine.state.cash >= distillCost

        return VStack(alignment: .leading, spacing: 10) {
            if engine.state.regulatoryPressure >= 65 {
                Text("⚠️ 监管压力 ≥65%：175B 及以上超大规模预训练已被联邦算力审查冻结")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(TerminalTheme.accentRed)
            }

            Button {
                Haptics.light()
                showTrainSheet = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("启动新模型预训练 (阶段 1/5)")
                        .font(.system(size: 14, weight: .bold))
                }
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(TerminalTheme.accentCyan)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            if let teacher = bestTeacher, teacher.eloScore >= 1000 {
                Button {
                    Haptics.medium()
                    engine.startDistillationFromFlagship(
                        teacherName: teacher.name,
                        teacherElo: teacher.eloScore,
                        architecture: teacher.architecture,
                        targetScale: .p7B
                    )
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "bolt.circle.fill")
                            .foregroundColor(canDistill ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("⚡️ 旗舰知识蒸馏：从 \(teacher.name) 极速蒸馏 7B-Flash")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(canDistill ? .white : TerminalTheme.textSecondary)
                                .lineLimit(1)
                            Text("仅需 42% 算力 · 超高 TPS 霸占 AA 速度与价格榜（需 ≥7 研究员）")
                                .font(.system(size: 10))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Spacer()
                        Text(Formatters.currency(distillCost))
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(canDistill ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                    }
                    .padding(10)
                    .background(TerminalTheme.background)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(canDistill ? TerminalTheme.accentGreen.opacity(0.6) : TerminalTheme.border, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .disabled(!canDistill)
            }
        }
    }

    // MARK: - Internal Model Vault 2.0
    private var modelVaultSection: some View {
        let bestReleasedElo = engine.state.releasedModels.map { $0.eloScore }.max() ?? 0
        return GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "archivebox.fill")
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text("内部秘密模型冷库 (Model Vault)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: "已存 \(engine.state.modelVault.count) 款", color: TerminalTheme.accentAmber)
                }

                if engine.state.modelVault.isEmpty {
                    Text("训练完成后的模型可先用内部代号暂存在这里，择机配合宣发造势再正式命名发布，或直接用作教师模型蒸馏极速小模型。")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                } else {
                    ForEach(engine.state.modelVault) { model in
                        vaultModelRow(model, bestReleasedElo: bestReleasedElo)
                    }
                }
            }
        }
    }

    private func vaultModelRow(_ model: VaultedModel, bestReleasedElo: Int) -> some View {
        let eloDiff = bestReleasedElo > 0 ? model.eloScore - bestReleasedElo : 0
        let canDistill = engine.state.activeTraining == nil && model.eloScore >= 1000 && model.scale != .p100M && model.scale != .p1B && engine.state.researchers >= ParameterScale.p7B.minResearchers && engine.state.cash >= engine.distillationCost(targetScale: .p7B)

        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Text(model.codename)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)
                    .lineLimit(1)
                TagPill(text: model.domain.shortBadge, color: TerminalTheme.accentPurple)
                TagPill(text: model.scale.rawValue, color: TerminalTheme.accentAmber)
                if let mix = model.dataMix, mix != .balanced {
                    TagPill(text: mix.shortLabel, color: TerminalTheme.accentCyan)
                }
                Spacer()
                Text("Elo \(model.eloScore)")
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .foregroundColor(TerminalTheme.accentGreen)
            }

            HStack(spacing: 6) {
                Text("SWE \(String(format: "%.1f%%", model.benchmarks.sweBench)) · MATH \(String(format: "%.1f%%", model.benchmarks.mathScore)) · \(Int(model.tokensPerSec)) t/s · \(model.contextWindow)")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(TerminalTheme.textSecondary)
                    .lineLimit(1)
                Spacer()
                if bestReleasedElo > 0 {
                    Text(eloDiff >= 0 ? "比旗舰 +\(eloDiff)" : "比旗舰 \(eloDiff)")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(eloDiff >= 0 ? TerminalTheme.accentGreen : TerminalTheme.accentAmber)
                }
            }

            if let teacher = model.distilledFrom {
                Text("⚡️ 知识蒸馏自：\(teacher)")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(TerminalTheme.accentGreen)
            }

            if !model.multimodalModules.isEmpty {
                Text("多模态：\(model.multimodalModules.map { $0.shortLabel }.joined(separator: " / "))")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(TerminalTheme.accentPurple)
            }

            HStack(spacing: 6) {
                Button {
                    Haptics.light()
                    engine.openReleaseForVaultedModel(model)
                } label: {
                    Text("正式命名发布")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(TerminalTheme.accentGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                if canDistill {
                    Button {
                        Haptics.medium()
                        engine.startDistillationFromFlagship(
                            teacherName: model.codename,
                            teacherElo: model.eloScore,
                            architecture: model.architecture,
                            targetScale: .p7B
                        )
                    } label: {
                        Text("蒸馏 Flash")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(TerminalTheme.accentCyan)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(TerminalTheme.accentCyan.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }

                Button {
                    engine.discardVaultedModel(id: model.id)
                } label: {
                    Text("归档")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(TerminalTheme.accentRed)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(TerminalTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding(10)
        .background(TerminalTheme.background)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Tab 2: Infra & Harness + ASIC + Unlocked Architectures
    private var infraAndHarnessSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .foregroundColor(TerminalTheme.accentCyan)
                    Text("基建与 Agent Harness 工程")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: "Harness +\(engine.state.harnessEloBonus) Elo", color: TerminalTheme.accentGreen)
                }

                ForEach(InfraTrack.allCases) { track in
                    let lvl = engine.infraLevel(for: track)
                    let reqEng = track.minEngineers(currentLevel: lvl)
                    let cost = track.nextCost(currentLevel: lvl)
                    let canUp = lvl < 5 && engine.state.infraEngineers >= reqEng && engine.state.cash >= cost
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: track.icon)
                                .font(.system(size: 12))
                                .foregroundColor(TerminalTheme.accentCyan)
                            Text(track.rawValue)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                            TagPill(text: "Lv.\(lvl) / 5", color: lvl >= 5 ? TerminalTheme.accentGreen : TerminalTheme.accentPurple)
                        }
                        Text(lvl > 0 ? track.levelEffectText(level: lvl) : track.description)
                            .font(.system(size: 11))
                            .foregroundColor(lvl > 0 ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)

                        if lvl < 5 {
                            Button {
                                Haptics.light()
                                engine.upgradeInfra(track)
                            } label: {
                                HStack {
                                    Text("升级 Lv.\(lvl + 1)（系统师 \(engine.state.infraEngineers)/\(reqEng)）")
                                        .font(.system(size: 11, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(cost))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(canUp ? .black : TerminalTheme.textSecondary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(canUp ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                    .padding(10)
                    .background(TerminalTheme.background)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private var customASICCard: some View {
        let hasSiliconDiscount = engine.state.talents.contains(.siliconArchitect)
        let currentRaw = engine.state.asicStage.rawValue
        return GlassCard {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Image(systemName: "memorychip.fill")
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text("自研 AI ASIC / TPU（四阶段流片）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: engine.state.asicStage.title, color: engine.state.hasCustomASIC ? TerminalTheme.accentGreen : TerminalTheme.accentAmber)
                }

                // 4-step visual ASIC pipeline bar
                HStack(spacing: 4) {
                    ForEach(1...4, id: \.self) { step in
                        RoundedRectangle(cornerRadius: 3)
                            .fill(currentRaw >= step ? TerminalTheme.accentAmber : TerminalTheme.surfaceElevated)
                            .frame(height: 5)
                    }
                }

                if engine.state.hasCustomASIC {
                    Text("自研芯片已全面部署！全集群算力 +45%、推理与能耗 -32%，彻底摆脱芯片出口禁令。")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.accentGreen)
                } else {
                    Text("必须经历 RTL 设计 → 台积电/代工流片（有真实良率失败风险！）→ 编译器栈 → 量产。当前累计流片失败：\(engine.state.asicTapeOutFailures) 次\(hasSiliconDiscount ? " · 芯片狂人 -25% 费用" : "")。")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)

                    if engine.state.asicStageMonthsLeft > 0 {
                        Text("当前阶段工程推进中，剩余 \(engine.state.asicStageMonthsLeft) 个月……")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(TerminalTheme.accentCyan)
                    } else {
                        let reqInfra = engine.state.asicStage.minInfraEngineers
                        let canAdvance = engine.state.infraEngineers >= reqInfra && engine.state.cash >= engine.asicNextStageCost
                        Button {
                            Haptics.medium()
                            engine.startNextASICStage()
                        } label: {
                            HStack {
                                Text("推进下一阶段（系统师 \(engine.state.infraEngineers)/\(reqInfra)）")
                                    .font(.system(size: 12, weight: .bold))
                                Spacer()
                                Text(Formatters.currency(engine.asicNextStageCost))
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                            }
                            .foregroundColor(canAdvance ? .black : TerminalTheme.textSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(canAdvance ? TerminalTheme.accentAmber : TerminalTheme.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                    }
                }
            }
        }
    }

    private var unlockedArchSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("已掌握底层架构（\(engine.state.unlockedArchitectures.count)/\(ModelArchitecture.allCases.count)）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: "研发中心可拓展", color: TerminalTheme.accentCyan)
                }

                ForEach(engine.state.unlockedArchitectures) { arch in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(TerminalTheme.accentGreen)
                            .font(.system(size: 14))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(arch.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                            Text(arch.aaAdvantageSummary)
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(TerminalTheme.accentCyan)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    // MARK: - Tab 1: Power Capacity + GPU Cluster + Cloud Compute
    private var powerCapacityCard: some View {
        let plan = engine.nextPowerExpansion()
        let ratio = min(1.0, engine.state.usedPowerMW / max(0.01, engine.state.powerCapacityMW))
        let canExpand = engine.state.cash >= plan.costUSD
        return GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "bolt.shield.fill")
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text("数据中心电力与液冷上限")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(String(format: "%.2f", engine.state.usedPowerMW)) / \(String(format: "%.2f", engine.state.powerCapacityMW)) MW")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(ratio > 0.85 ? TerminalTheme.accentRed : TerminalTheme.accentAmber)
                }

                ProgressView(value: ratio)
                    .tint(ratio > 0.85 ? TerminalTheme.accentRed : TerminalTheme.accentAmber)

                HStack {
                    Text("推理并发承载：\(Int(engine.state.effectiveInferenceCapacityK))K 活跃用户")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                    Spacer()
                    Text("电费折扣 \(Int((engine.state.powerDiscountMultiplier * 100).rounded()))%")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentGreen)
                }

                Button {
                    Haptics.light()
                    engine.expandPowerGrid()
                } label: {
                    HStack {
                        Text(plan.label)
                            .font(.system(size: 12, weight: .bold))
                        Spacer()
                        Text(Formatters.currency(plan.costUSD))
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(canExpand ? .black : TerminalTheme.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(canExpand ? TerminalTheme.accentAmber : TerminalTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 9))
                }
            }
        }
    }

    private var gpuClusterSection: some View {
        let filteredGPUs = GPUType.allCases.filter { gpu in
            let unlocked = engine.isGPUUnlocked(gpu)
            let owned = (engine.state.gpuInventory[gpu.rawValue] ?? 0) > 0
            switch gpuFilter {
            case 0: return unlocked || owned
            case 2: return owned
            default: return true
            }
        }

        return GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("自建 GPU 算力集群（支持二手出清）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.nvidiaQuotaPenaltyMonths > 0 {
                        TagPill(text: "配额砍半 \(engine.state.nvidiaQuotaPenaltyMonths)月", color: TerminalTheme.accentRed)
                    } else if engine.state.gpuNegotiatedDiscount > 0 {
                        TagPill(text: "直采 -\(Int(engine.state.gpuNegotiatedDiscount * 100))%", color: TerminalTheme.accentGreen)
                    }
                }

                HStack(spacing: 6) {
                    gpuFilterPill("当前可买/已持有", idx: 0)
                    gpuFilterPill("全部世代", idx: 1)
                    gpuFilterPill("仅看已持有", idx: 2)
                    Spacer()
                }

                ForEach(filteredGPUs) { gpu in
                    let unlocked = engine.isGPUUnlocked(gpu)
                    let banned = engine.isGPUBanned(gpu)
                    let owned = engine.state.gpuInventory[gpu.rawValue] ?? 0
                    let price = engine.currentGPUPrice(gpu)
                    let quota = engine.remainingMonthlyGPUQuota(for: gpu)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 5) {
                                    Text(gpu.rawValue)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(unlocked && !banned ? .white : TerminalTheme.textSecondary)
                                        .lineLimit(1)
                                    if owned > 0 {
                                        TagPill(text: "x\(owned)", color: TerminalTheme.accentGreen)
                                    }
                                    if gpu.isHuaweiDomestic {
                                        TagPill(text: "国产无禁令", color: TerminalTheme.accentCyan)
                                    }
                                    if banned {
                                        TagPill(text: "禁令锁定", color: TerminalTheme.accentRed)
                                    }
                                }
                                Text("\(gpu.badgeText) · \(String(format: "%.1f", gpu.computeUnits))U · \(String(format: "%.2f", gpu.powerMW * 1000))kW · 月余 \(quota) 张")
                                    .font(.system(size: 10))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                            Spacer()
                            if unlocked {
                                Text(Formatters.currency(price))
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentAmber)
                            } else {
                                Text("\(gpu.unlockYear).\(String(format: "%02d", gpu.unlockMonth)) 上市")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                        }

                        if unlocked && !banned {
                            HStack(spacing: 6) {
                                buyGPUButton(gpu: gpu, qty: 1)
                                buyGPUButton(gpu: gpu, qty: 4)
                                buyGPUButton(gpu: gpu, qty: 12)
                                if owned > 0 {
                                    Button {
                                        Haptics.light()
                                        engine.sellGPU(gpu, quantity: owned >= 4 ? 4 : owned)
                                    } label: {
                                        Text(owned >= 4 ? "出清4" : "出清")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(TerminalTheme.accentAmber)
                                            .padding(.horizontal, 9)
                                            .padding(.vertical, 7)
                                            .background(TerminalTheme.accentAmber.opacity(0.14))
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                }
                            }
                        } else if owned > 0 {
                            Button {
                                Haptics.light()
                                engine.sellGPU(gpu, quantity: owned)
                            } label: {
                                Text("全部出清（回笼 \(Formatters.currency(engine.gpuResalePrice(gpu) * Double(owned))) 并释放电力）")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(TerminalTheme.accentAmber)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(TerminalTheme.accentAmber.opacity(0.14))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                    .padding(10)
                    .background(TerminalTheme.background)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private func gpuFilterPill(_ title: String, idx: Int) -> some View {
        Button {
            Haptics.light()
            gpuFilter = idx
        } label: {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(gpuFilter == idx ? .black : TerminalTheme.textSecondary)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(gpuFilter == idx ? TerminalTheme.accentCyan : TerminalTheme.background)
                .clipShape(Capsule())
        }
    }

    private func buyGPUButton(gpu: GPUType, qty: Int) -> some View {
        Button {
            Haptics.light()
            engine.buyGPU(gpu, quantity: qty)
        } label: {
            Text("买 \(qty) 张")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(TerminalTheme.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    private var cloudComputeCard: some View {
        let grayMarket = engine.state.chipBanActive && engine.state.hq.affectedByUSChipBan
        return GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(grayMarket ? "海外灰市云算力租赁 (2.4x 溢价)" : "云端算力按月租赁 (AWS / Azure / CoreWeave)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(grayMarket ? TerminalTheme.accentAmber : .white)
                    Spacer()
                    Text("\(Int(engine.state.cloudRentedUnits)) U")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentCyan)
                }

                HStack {
                    Text("当前云端月租成本：\(Formatters.currency(engine.state.monthlyCloudRentExpense))/月")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                    Spacer()
                    if engine.state.freeCloudCreditsUnits > 0 {
                        TagPill(text: "赠额 +\(Int(engine.state.freeCloudCreditsUnits))U", color: TerminalTheme.accentGreen)
                    }
                }

                HStack(spacing: 6) {
                    cloudStepButton(label: "-250", delta: -250)
                    cloudStepButton(label: "-50", delta: -50)
                    cloudStepButton(label: "+50", delta: 50)
                    cloudStepButton(label: "+250", delta: 250)
                    if engine.state.cloudRentedUnits > 0 {
                        Button {
                            Haptics.light()
                            engine.clearCloudRent()
                        } label: {
                            Text("清零")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(TerminalTheme.accentRed)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(TerminalTheme.accentRed.opacity(0.14))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }
        }
    }

    private func cloudStepButton(label: String, delta: Double) -> some View {
        Button {
            Haptics.light()
            engine.adjustCloudRent(delta: delta)
        } label: {
            Text(label)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(TerminalTheme.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

// MARK: - Live Pretraining Loss Curve Chart (Pure SwiftUI iOS 16)
private struct TrainingLossChartView: View {
    let lossHistory: [Double]
    let spikeIndices: [Int]
    let currentLoss: Double
    let progress: Double

    var body: some View {
        let points = lossHistory.count >= 2 ? lossHistory : [4.2, currentLoss]
        let minVal = max(0.5, (points.min() ?? 0.8) - 0.25)
        let maxVal = max(minVal + 0.8, (points.max() ?? 4.2) + 0.2)
        let span = max(0.1, maxVal - minVal)
        let lrPhase: String = {
            if progress < 0.12 { return "LR Warmup" }
            if progress < 0.82 { return "Cosine Decay" }
            return "Final Cooldown"
        }()

        return VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("TRAINING LOSS 实时监控")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(TerminalTheme.accentCyan)
                Spacer()
                Text(lrPhase)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundColor(TerminalTheme.accentPurple)
                Text("· \(String(format: "%.2f", currentLoss))")
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .foregroundColor(TerminalTheme.accentGreen)
            }

            GeometryReader { geo in
                let w = max(1, geo.size.width)
                let h = max(1, geo.size.height)
                let stepX = points.count > 1 ? w / CGFloat(points.count - 1) : w

                ZStack(alignment: .topLeading) {
                    // Subtle horizontal grid lines
                    Path { p in
                        for frac in [0.25, 0.5, 0.75] {
                            let y = h * CGFloat(frac)
                            p.move(to: CGPoint(x: 0, y: y))
                            p.addLine(to: CGPoint(x: w, y: y))
                        }
                    }
                    .stroke(TerminalTheme.border.opacity(0.45), style: StrokeStyle(lineWidth: 0.7, dash: [3, 3]))

                    // Gradient fill under curve
                    Path { p in
                        for (idx, val) in points.enumerated() {
                            let x = CGFloat(idx) * stepX
                            let norm = CGFloat((val - minVal) / span)
                            let y = h - norm * (h - 10) - 5
                            if idx == 0 {
                                p.move(to: CGPoint(x: x, y: h))
                                p.addLine(to: CGPoint(x: x, y: y))
                            } else {
                                p.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                        p.addLine(to: CGPoint(x: CGFloat(points.count - 1) * stepX, y: h))
                        p.closeSubpath()
                    }
                    .fill(
                        LinearGradient(
                            colors: [TerminalTheme.accentCyan.opacity(0.28), TerminalTheme.accentCyan.opacity(0.02)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    // Main loss stroke
                    Path { p in
                        for (idx, val) in points.enumerated() {
                            let x = CGFloat(idx) * stepX
                            let norm = CGFloat((val - minVal) / span)
                            let y = h - norm * (h - 10) - 5
                            if idx == 0 {
                                p.move(to: CGPoint(x: x, y: y))
                            } else {
                                p.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(TerminalTheme.accentCyan, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))

                    // Red alert markers on Loss Spikes
                    ForEach(spikeIndices.filter { $0 >= 0 && $0 < points.count }, id: \.self) { idx in
                        let val = points[idx]
                        let x = CGFloat(idx) * stepX
                        let norm = CGFloat((val - minVal) / span)
                        let y = h - norm * (h - 10) - 5
                        Circle()
                            .fill(TerminalTheme.accentRed)
                            .frame(width: 7, height: 7)
                            .position(x: x, y: y)
                    }
                }
            }
            .frame(height: 82)
            .padding(6)
            .background(TerminalTheme.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(TerminalTheme.border.opacity(0.6), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}
