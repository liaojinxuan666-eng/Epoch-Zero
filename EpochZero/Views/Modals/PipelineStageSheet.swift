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
                            stageOptions(for: job.stage)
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
        GlassCard {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(job.name)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: job.stage.rawValue, color: TerminalTheme.accentCyan)
                }
                Text("\(job.architecture.rawValue) · \(job.scale.rawValue) · Loss \(String(format: "%.2f", job.currentLoss))")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(TerminalTheme.textSecondary)
                Text(stageDescription(for: job.stage))
                    .font(.system(size: 12))
                    .foregroundColor(TerminalTheme.accentAmber)
            }
        }
    }

    private func stageDescription(for stage: TrainingPipelineStage) -> String {
        switch stage {
        case .awaitingMidTraining:
            return "阶段 1 基座预训练已完成！请选择【阶段 2 中期退火与长上下文扩展】策略。"
        case .awaitingSFT:
            return "阶段 2 已完成！请选择【阶段 3 SFT 监督微调与工具调用】路线。"
        case .awaitingPostTraining:
            return "阶段 3 SFT 已完成！请选择【阶段 4 RLHF / GRPO 推理强化】路线，直接影响 AA 智力与草莓测试。"
        case .awaitingRedTeam:
            return "阶段 4 后训练已完成！请选择【阶段 5 红队压测与量化部署】，或跳过直接抢发。"
        default:
            return "研发管线推进中。"
        }
    }

    @ViewBuilder
    private func stageOptions(for stage: TrainingPipelineStage) -> some View {
        switch stage {
        case .awaitingMidTraining:
            VStack(spacing: 10) {
                ForEach(MidTrainingStrategy.allCases) { strat in
                    optionCard(
                        title: strat.rawValue,
                        price: strat.costUSD > 0 ? Formatters.currency(strat.costUSD) : "免费",
                        summary: strat.summary,
                        accent: strat == .skip ? TerminalTheme.accentRed : TerminalTheme.accentCyan
                    ) { engine.selectMidTraining(strat) }
                }
            }
        case .awaitingSFT:
            VStack(spacing: 10) {
                ForEach(SFTStrategy.allCases) { strat in
                    optionCard(
                        title: strat.rawValue,
                        price: strat.costUSD > 0 ? Formatters.currency(strat.costUSD) : "免费",
                        summary: strat.summary,
                        accent: strat == .skip ? TerminalTheme.accentRed : TerminalTheme.accentPurple
                    ) { engine.selectSFT(strat) }
                }
            }
        case .awaitingPostTraining:
            VStack(spacing: 10) {
                ForEach(PostTrainingStrategy.allCases) { strat in
                    let cost = engine.state.unlockedTechs.contains(.grpoFramework) ? strat.costUSD * 0.65 : strat.costUSD
                    optionCard(
                        title: strat.rawValue,
                        price: cost > 0 ? Formatters.currency(cost) : "免费",
                        summary: strat.summary,
                        accent: strat == .reasoningGRPO ? TerminalTheme.accentCyan : (strat == .skipBase ? TerminalTheme.accentRed : TerminalTheme.accentGreen)
                    ) { engine.selectPostTraining(strat) }
                }
            }
        case .awaitingRedTeam:
            VStack(spacing: 10) {
                ForEach(RedTeamStrategy.allCases) { strat in
                    optionCard(
                        title: strat.rawValue,
                        price: strat.costUSD > 0 ? Formatters.currency(strat.costUSD) : "立刻发布",
                        summary: strat.summary,
                        accent: strat == .deepAudit ? TerminalTheme.accentGreen : TerminalTheme.accentAmber
                    ) { engine.selectRedTeam(strat) }
                }
            }
        default:
            EmptyView()
        }
    }

    private func optionCard(title: String, price: String, summary: String, accent: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text(price)
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(accent)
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
                    .stroke(accent.opacity(0.8), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
