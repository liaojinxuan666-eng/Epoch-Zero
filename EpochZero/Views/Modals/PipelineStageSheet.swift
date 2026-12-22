import SwiftUI

struct PipelineStageSheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                if let job = engine.state.activeTraining {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            headerCard(job: job)
                            liveProjectionCard(job: job)
                            stageOptions(for: job)
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("五阶段模型研发管线")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("稍后处理") { dismiss() }
                }
            }
        }
    }

    private func headerCard(job: ActiveTrainingJob) -> some View {
        GlassCard(accentBorder: TerminalTheme.accentCyan.opacity(0.5)) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(job.name)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: job.stage.rawValue, color: TerminalTheme.accentCyan)
                }

                PipelineStageDots(stage: job.stage)

                Text("\(job.architecture.rawValue) · \(job.scale.rawValue) · \(job.dataMix.shortLabel) · Loss \(String(format: "%.2f", job.currentLoss))")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(TerminalTheme.textSecondary)

                // Completed decision breadcrumbs
                if job.midTrainingChoice != nil || job.sftChoice != nil || job.postTrainingChoice != nil {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            if let mid = job.midTrainingChoice {
                                TagPill(text: "退火: \(shortMidLabel(mid))", color: TerminalTheme.accentCyan)
                            }
                            if let sft = job.sftChoice {
                                TagPill(text: "SFT: \(shortSFTLabel(sft))", color: TerminalTheme.accentPurple)
                            }
                            if let post = job.postTrainingChoice {
                                TagPill(text: "RL: \(shortPostLabel(post))", color: TerminalTheme.accentGreen)
                            }
                        }
                    }
                }

                Text(stageDescription(for: job.stage))
                    .font(.system(size: 12))
                    .foregroundColor(TerminalTheme.accentAmber)
            }
        }
    }

    private func liveProjectionCard(job: ActiveTrainingJob) -> some View {
        let pred = engine.predictLiveJobOutcome(job)
        return GlassCard {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .foregroundColor(TerminalTheme.accentGreen)
                    Text("实时预测最终验收成绩")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("现金 \(Formatters.currency(engine.state.cash))")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentGreen)
                }

                HStack(spacing: 8) {
                    miniStat("预估 AA", "\(pred.estAAIntel)", TerminalTheme.accentCyan)
                    miniStat("模拟排名", "#\(pred.estRank)", pred.estRank <= 3 ? TerminalTheme.accentAmber : .white)
                    miniStat("预测 Elo", "\(pred.estElo)", TerminalTheme.accentGreen)
                    miniStat("速度", "\(Int(pred.estTPS)) t/s", TerminalTheme.accentPurple)
                    miniStat("上下文", pred.estContextWindow, TerminalTheme.accentCyan)
                }
            }
        }
    }

    private func miniStat(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 9))
                .foregroundColor(TerminalTheme.textSecondary)
            Text(value)
                .font(.system(size: 12, weight: .black, design: .monospaced))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 6)
        .padding(.vertical, 5)
        .background(TerminalTheme.background)
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }

    private func stageDescription(for stage: TrainingPipelineStage) -> String {
        switch stage {
        case .awaitingMidTraining:
            return "阶段 1 基座预训练已完成！请选择【阶段 2 中期退火与长上下文扩展】策略。"
        case .awaitingSFT:
            return "阶段 2 已完成！请选择【阶段 3 SFT 监督微调与 Agent 轨迹精调】路线。"
        case .awaitingPostTraining:
            return "阶段 3 SFT 已完成！请选择【阶段 4 RLHF / GRPO 推理强化】路线，直接决定 AA 智力与草莓测试表现。"
        case .awaitingRedTeam:
            return "阶段 4 后训练已完成！请选择【阶段 5 红队压测与量化加速】，或跳过直接抢发。"
        default:
            return "研发管线推进中。"
        }
    }

    @ViewBuilder
    private func stageOptions(for job: ActiveTrainingJob) -> some View {
        switch job.stage {
        case .awaitingMidTraining:
            VStack(spacing: 10) {
                ForEach(MidTrainingStrategy.allCases) { strat in
                    let affordable = engine.state.cash >= strat.costUSD
                    optionCard(
                        title: strat.rawValue,
                        price: strat.costUSD > 0 ? Formatters.currency(strat.costUSD) : "免费",
                        badges: [
                            strat.eloDelta >= 0 ? "Elo +\(strat.eloDelta)" : "Elo \(strat.eloDelta)",
                            strat.months == 0 ? "立即进入下阶段" : "耗时 \(strat.months) 月"
                        ],
                        summary: strat.summary,
                        accent: strat == .skip ? TerminalTheme.accentRed : (strat == .hybridAnnealAndCtx ? TerminalTheme.accentAmber : TerminalTheme.accentCyan),
                        affordable: affordable
                    ) {
                        Haptics.medium()
                        engine.selectMidTraining(strat)
                    }
                }
            }

        case .awaitingSFT:
            VStack(spacing: 10) {
                ForEach(SFTStrategy.allCases) { strat in
                    let affordable = engine.state.cash >= strat.costUSD
                    let badges: [String] = {
                        var list = [
                            strat.eloDelta >= 0 ? "Elo +\(strat.eloDelta)" : "Elo \(strat.eloDelta)",
                            strat.months == 0 ? "立即进入下阶段" : "耗时 \(strat.months) 月"
                        ]
                        if strat == .agenticTrajectorySFT { list.append("SWE 大幅提升") }
                        return list
                    }()
                    optionCard(
                        title: strat.rawValue,
                        price: strat.costUSD > 0 ? Formatters.currency(strat.costUSD) : "免费",
                        badges: badges,
                        summary: strat.summary,
                        accent: strat == .skip ? TerminalTheme.accentRed : (strat == .agenticTrajectorySFT ? TerminalTheme.accentCyan : TerminalTheme.accentPurple),
                        affordable: affordable
                    ) {
                        Haptics.medium()
                        engine.selectSFT(strat)
                    }
                }
            }

        case .awaitingPostTraining:
            VStack(spacing: 10) {
                let grpoMult = engine.state.unlockedTechs.contains(.grpoFramework) ? 0.65 : 1.0
                let foundryMult = engine.state.acquiredStartupIds.contains("acq_data_foundry") ? 0.80 : 1.0
                if grpoMult < 1.0 || foundryMult < 1.0 {
                    HStack(spacing: 6) {
                        if grpoMult < 1.0 { TagPill(text: "GRPO 框架 -35%", color: TerminalTheme.accentGreen) }
                        if foundryMult < 1.0 { TagPill(text: "ApexData 语料 -20%", color: TerminalTheme.accentCyan) }
                        Spacer()
                    }
                }
                ForEach(PostTrainingStrategy.allCases) { strat in
                    let cost = strat.costUSD * grpoMult * foundryMult
                    let affordable = engine.state.cash >= cost
                    let badges: [String] = [
                        strat.eloDelta >= 0 ? "Elo +\(strat.eloDelta)" : "Elo \(strat.eloDelta)",
                        strat.safetyDelta >= 0 ? "安全 +\(Int(strat.safetyDelta))" : "安全 \(Int(strat.safetyDelta))",
                        strat.months == 0 ? "0 月" : "\(strat.months) 月"
                    ]
                    let accent: Color = {
                        switch strat {
                        case .hybridReasoningSafety: return TerminalTheme.accentAmber
                        case .reasoningGRPO: return TerminalTheme.accentCyan
                        case .skipBase: return TerminalTheme.accentRed
                        default: return TerminalTheme.accentGreen
                        }
                    }()
                    optionCard(
                        title: strat.rawValue,
                        price: cost > 0 ? Formatters.currency(cost) : "免费",
                        badges: badges,
                        summary: strat.summary,
                        accent: accent,
                        affordable: affordable
                    ) {
                        Haptics.medium()
                        engine.selectPostTraining(strat)
                    }
                }
            }

        case .awaitingRedTeam:
            VStack(spacing: 10) {
                ForEach(RedTeamStrategy.allCases) { strat in
                    let affordable = engine.state.cash >= strat.costUSD
                    let speedPct = Int(((strat.speedMultiplier - 1.0) * 100.0).rounded())
                    let badges: [String] = [
                        speedPct > 0 ? "速度 +\(speedPct)%" : "速度不变",
                        strat.safetyDelta >= 0 ? "安全 +\(Int(strat.safetyDelta))" : "安全 \(Int(strat.safetyDelta))",
                        strat.months == 0 ? "立刻发布" : "1 个月"
                    ]
                    let accent: Color = {
                        switch strat {
                        case .quantDistillTurbo: return TerminalTheme.accentCyan
                        case .deepAudit: return TerminalTheme.accentGreen
                        case .shipImmediately: return TerminalTheme.accentAmber
                        }
                    }()
                    optionCard(
                        title: strat.rawValue,
                        price: strat.costUSD > 0 ? Formatters.currency(strat.costUSD) : "免费抢发",
                        badges: badges,
                        summary: strat.summary,
                        accent: accent,
                        affordable: affordable
                    ) {
                        Haptics.medium()
                        engine.selectRedTeam(strat)
                    }
                }
            }

        default:
            EmptyView()
        }
    }

    private func optionCard(
        title: String,
        price: String,
        badges: [String],
        summary: String,
        accent: Color,
        affordable: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top) {
                    Text(title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(affordable ? .white : TerminalTheme.textSecondary)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Text(price)
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(affordable ? accent : TerminalTheme.accentRed)
                }

                HStack(spacing: 5) {
                    ForEach(badges, id: \.self) { b in
                        TagPill(text: b, color: accent)
                    }
                    if !affordable {
                        TagPill(text: "现金不足", color: TerminalTheme.accentRed)
                    }
                }

                Text(summary)
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.textSecondary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(TerminalTheme.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke((affordable ? accent : TerminalTheme.border).opacity(0.8), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func shortMidLabel(_ s: MidTrainingStrategy) -> String {
        switch s {
        case .skip: return "跳过"
        case .codeMathAnneal: return "代码/数学"
        case .longContextExt: return "百万上下文"
        case .hybridAnnealAndCtx: return "全栈+长文"
        }
    }

    private func shortSFTLabel(_ s: SFTStrategy) -> String {
        switch s {
        case .skip: return "跳过"
        case .distilledSFT: return "蒸馏"
        case .expertHumanSFT: return "专家精标"
        case .agenticTrajectorySFT: return "Agent轨迹"
        }
    }

    private func shortPostLabel(_ s: PostTrainingStrategy) -> String {
        switch s {
        case .skipBase: return "跳过"
        case .standardRLHF: return "RLHF"
        case .reasoningGRPO: return "GRPO推理"
        case .constitutionalSafety: return "宪法安全"
        case .hybridReasoningSafety: return "双轨强化"
        }
    }
}
