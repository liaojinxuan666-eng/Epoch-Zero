import SwiftUI

struct ResearchLabView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var showTrainSheet = false
    @State private var showAbortConfirm = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                trainingControlCard
                modelVaultSection
                infraAndHarnessSection
                powerCapacityCard
                customASICCard
                unlockedArchSection
                gpuClusterSection
                cloudComputeCard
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
    }

    private var trainingControlCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("大模型多阶段研发管线")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("有效算力 \(String(format: "%.1f", engine.state.effectiveComputePerMonth)) U/月")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentPurple)
                }

                if let job = engine.state.activeTraining {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(job.name)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(TerminalTheme.accentCyan)
                            Spacer()
                            TagPill(text: job.stage.rawValue, color: TerminalTheme.accentAmber)
                        }

                        PipelineStageDots(stage: job.stage)

                        if job.stage == .pretraining {
                            ProgressView(value: job.progress)
                                .tint(TerminalTheme.accentCyan)
                            HStack {
                                Text("\(job.architecture.rawValue) · \(job.scale.rawValue)")
                                Spacer()
                                Text("\(Int(job.progress * 100))% · Loss \(String(format: "%.2f", job.currentLoss))")
                            }
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(TerminalTheme.textSecondary)
                        } else if job.stage == .awaitingMidTraining || job.stage == .awaitingSFT || job.stage == .awaitingPostTraining || job.stage == .awaitingRedTeam {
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
                                Text("阶段推进中，预计还需 \(job.stageMonthsRemaining) 个月")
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
                } else {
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
                }
            }
        }
    }


    private var modelVaultSection: some View {
        GlassCard {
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
                    Text("训练完成后的模型可先用内部代号暂存在这里，择机配合宣发造势再正式命名发布，或等待训出更强模型后再推向市场。")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                } else {
                    ForEach(engine.state.modelVault) { model in
                        vaultModelRow(model)
                    }
                }
            }
        }
    }

    private func vaultModelRow(_ model: VaultedModel) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(model.codename)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)
                TagPill(text: model.domain.shortBadge, color: TerminalTheme.accentPurple)
                TagPill(text: model.scale.rawValue, color: TerminalTheme.accentAmber)
                Spacer()
                Text("Elo \(model.eloScore)")
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .foregroundColor(TerminalTheme.accentGreen)
            }

            HStack {
                Text("SWE \(String(format: "%.1f%%", model.benchmarks.sweBench)) · MATH \(String(format: "%.1f%%", model.benchmarks.mathScore)) · \(Int(model.tokensPerSec)) t/s")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(TerminalTheme.textSecondary)
                Spacer()
            }

            if !model.multimodalModules.isEmpty {
                Text("多模态：\(model.multimodalModules.map { $0.shortLabel }.joined(separator: " / "))")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(TerminalTheme.accentPurple)
            }

            HStack(spacing: 8) {
                Button {
                    Haptics.light()
                    engine.openReleaseForVaultedModel(model)
                } label: {
                    Text("正式命名并发布")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(TerminalTheme.accentGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                Button {
                    engine.discardVaultedModel(id: model.id)
                } label: {
                    Text("归档")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(TerminalTheme.accentRed)
                        .padding(.horizontal, 12)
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
                                    Text("升级 Lv.\(lvl + 1)（需 ≥\(track.minEngineers(currentLevel: lvl)) 工程师）")
                                        .font(.system(size: 11, weight: .bold))
                                    Spacer()
                                    Text(Formatters.currency(track.nextCost(currentLevel: lvl)))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(TerminalTheme.surfaceElevated)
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

    private var powerCapacityCard: some View {
        let plan = engine.nextPowerExpansion()
        let ratio = min(1.0, engine.state.usedPowerMW / max(0.01, engine.state.powerCapacityMW))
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
                    Text("推理并发承载：\(Int(engine.state.inferenceUserCapacityK))K 活跃用户")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                    Spacer()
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
                    .foregroundColor(.black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(TerminalTheme.accentAmber)
                    .clipShape(RoundedRectangle(cornerRadius: 9))
                }
            }
        }
    }

    private var customASICCard: some View {
        let hasSiliconDiscount = engine.state.talents.contains(.siliconArchitect)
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
                        Button {
                            Haptics.medium()
                            engine.startNextASICStage()
                        } label: {
                            HStack {
                                Text("推进下一阶段（需 ≥\(engine.state.asicStage.minInfraEngineers) 系统工程师）")
                                    .font(.system(size: 12, weight: .bold))
                                Spacer()
                                Text(Formatters.currency(engine.asicNextStageCost))
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                            }
                            .foregroundColor(.black)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(TerminalTheme.accentAmber)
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
                Text("已掌握底层架构（历史演进或研发中心解锁）")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)

                ForEach(engine.state.unlockedArchitectures) { arch in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(TerminalTheme.accentGreen)
                            .font(.system(size: 14))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(arch.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                            Text(arch.description)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    private var gpuClusterSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("自建 GPU 算力集群（支持二手出清腾电）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.nvidiaQuotaPenaltyMonths > 0 {
                        TagPill(text: "配额砍半 \(engine.state.nvidiaQuotaPenaltyMonths)月", color: TerminalTheme.accentRed)
                    } else if engine.state.gpuNegotiatedDiscount > 0 {
                        TagPill(text: "直采 -\(Int(engine.state.gpuNegotiatedDiscount * 100))%", color: TerminalTheme.accentGreen)
                    }
                }

                ForEach(GPUType.allCases) { gpu in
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
