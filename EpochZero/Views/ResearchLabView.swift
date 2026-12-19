import SwiftUI

struct ResearchLabView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var showTrainSheet = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                trainingControlCard
                customASICCard
                unlockedArchSection
                gpuClusterSection
                cloudComputeCard
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .background(TerminalTheme.background)
        .sheet(isPresented: $showTrainSheet) {
            TrainModelSheet()
                .environmentObject(engine)
        }
    }

    private var trainingControlCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("大模型研发实验室")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("有效算力 \(String(format: "%.1f", engine.state.effectiveComputePerMonth)) U/月")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentPurple)
                }

                if let job = engine.state.activeTraining {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("正在训练：\(job.name)")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(TerminalTheme.accentCyan)
                            Spacer()
                            Text(String(format: "%.0f%%", job.progress * 100))
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        }
                        ProgressView(value: job.progress)
                            .tint(TerminalTheme.accentCyan)
                        Text("\(job.architecture.rawValue) · \(job.scale.rawValue) · \(job.dataStrategy.rawValue)")
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                    .padding(10)
                    .background(TerminalTheme.background)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    Button {
                        showTrainSheet = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("启动新模型预训练")
                                .font(.system(size: 15, weight: .bold))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(TerminalTheme.accentCyan)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                }
            }
        }
    }

    private var customASICCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("自研 AI 专用 ASIC 芯片（对标 TPU）", systemImage: "memorychip.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentAmber)
                    Spacer()
                    if engine.state.hasCustomASIC {
                        TagPill(text: "已量产", color: TerminalTheme.accentGreen)
                    } else {
                        TagPill(text: "\(Int(engine.state.asicResearchProgress * 100))%", color: TerminalTheme.accentAmber)
                    }
                }

                if engine.state.hasCustomASIC {
                    Text("自研芯片已全面部署！全集群有效算力 +45%，能耗与推理成本 -35%，彻底免疫高端芯片出口禁令。")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.accentGreen)
                } else {
                    ProgressView(value: engine.state.asicResearchProgress)
                        .tint(TerminalTheme.accentAmber)
                    Text("分 4 期流片攻关（每期 $2.5M）。完成后可永久解除芯片禁令并大幅拉升算力效率。")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                    Button {
                        engine.investInCustomASIC()
                    } label: {
                        Text("投入下一阶段流片研发 ($2.5M)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(TerminalTheme.accentAmber)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                }
            }
        }
    }

    private var unlockedArchSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("已掌握底层架构（随真实历史演进解锁）")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)

                ForEach(ModelArchitecture.allCases) { arch in
                    let unlocked = engine.state.unlockedArchitectures.contains(arch)
                    HStack {
                        Image(systemName: unlocked ? "checkmark.seal.fill" : "lock.fill")
                            .foregroundColor(unlocked ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(arch.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(unlocked ? .white : TerminalTheme.textSecondary)
                            Text(arch.description)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 3)
                }
            }
        }
    }

    private var gpuClusterSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("自建 GPU 算力集群")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.gpuNegotiatedDiscount > 0 {
                        TagPill(text: "已享 -\(Int(engine.state.gpuNegotiatedDiscount * 100))%", color: TerminalTheme.accentGreen)
                    } else if engine.state.chipBanActive {
                        TagPill(text: "出口管制溢价", color: TerminalTheme.accentRed)
                    }
                }

                ForEach(GPUType.allCases) { gpu in
                    let unlocked = engine.isGPUUnlocked(gpu)
                    let owned = engine.state.gpuInventory[gpu.rawValue] ?? 0
                    let unitPrice = engine.currentGPUPrice(gpu)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(gpu.rawValue)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(unlocked ? .white : TerminalTheme.textSecondary)
                                    if owned > 0 {
                                        TagPill(text: "x\(owned)", color: TerminalTheme.accentGreen)
                                    }
                                }
                                Text("\(gpu.badgeText) · 单卡 \(String(format: "%.1f", gpu.computeUnits))U")
                                    .font(.system(size: 11))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                            Spacer()
                            if unlocked {
                                Text(Formatters.currency(unitPrice))
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentAmber)
                            } else {
                                Text("\(gpu.unlockYear).\(String(format: "%02d", gpu.unlockMonth)) 发布")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                        }

                        if unlocked {
                            HStack(spacing: 8) {
                                buyGPUButton(gpu: gpu, qty: 1)
                                buyGPUButton(gpu: gpu, qty: 8)
                                buyGPUButton(gpu: gpu, qty: 64)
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
            engine.buyGPU(gpu, quantity: qty)
        } label: {
            Text("买 \(qty) 张")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(TerminalTheme.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    private var cloudComputeCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("弹性云端算力租赁")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(Int(engine.state.cloudRentedUnits))U 租用 + \(Int(engine.state.freeCloudCreditsUnits))U 免费额度")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentCyan)
                }
                Text("按月扣费（每 100U 约 \(Formatters.currency(65_000 * engine.state.gpuMarketPriceMultiplier))/月）。与云巨头谈判可获得永久免费算力额度。")
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.textSecondary)

                HStack(spacing: 8) {
                    cloudStepButton(label: "-100U", delta: -100)
                    cloudStepButton(label: "-20U", delta: -20)
                    cloudStepButton(label: "+20U", delta: 20)
                    cloudStepButton(label: "+100U", delta: 100)
                }
            }
        }
    }

    private func cloudStepButton(label: String, delta: Double) -> some View {
        Button {
            engine.adjustCloudRent(delta: delta)
        } label: {
            Text(label)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(delta > 0 ? TerminalTheme.accentCyan : TerminalTheme.accentAmber)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(TerminalTheme.background)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}
