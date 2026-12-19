import SwiftUI

struct MarketEcosystemView: View {
    @EnvironmentObject var engine: GameEngine

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                arenaLeaderboardCard
                myReleasedModelsCard
                competitorIntelCard
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .background(TerminalTheme.background)
    }

    private var arenaLeaderboardCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("LMSYS Chatbot Arena 实时天梯榜", systemImage: "trophy.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(TerminalTheme.accentAmber)
                    Spacer()
                    Text(engine.state.dateString)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                }

                let board = engine.arenaLeaderboard
                ForEach(Array(board.enumerated()), id: \.element.id) { index, entry in
                    HStack(spacing: 10) {
                        Text("#\(index + 1)")
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundColor(index == 0 ? TerminalTheme.accentAmber : TerminalTheme.textSecondary)
                            .frame(width: 28, alignment: .leading)

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(entry.companyName)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(entry.isPlayer ? TerminalTheme.accentCyan : .white)
                                if entry.isOpenSource {
                                    TagPill(text: "开源", color: TerminalTheme.accentGreen)
                                }
                            }
                            Text(entry.modelName)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }

                        Spacer()

                        Text("\(entry.elo)")
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundColor(entry.isPlayer ? TerminalTheme.accentCyan : .white)
                    }
                    .padding(10)
                    .background(entry.isPlayer ? TerminalTheme.accentCyan.opacity(0.14) : TerminalTheme.background)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(entry.isPlayer ? TerminalTheme.accentCyan.opacity(0.6) : Color.clear, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private var myReleasedModelsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("我方已发布模型矩阵")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)

                if engine.state.releasedModels.isEmpty {
                    Text("尚未发布任何模型。完成首轮预训练后即可选择开源或闭源上线。")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)
                } else {
                    ForEach(engine.state.releasedModels) { model in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(model.name)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                TagPill(text: model.scale.rawValue, color: TerminalTheme.accentPurple)
                                TagPill(text: model.license.shortLabel, color: model.license == .closedAPI ? TerminalTheme.accentAmber : TerminalTheme.accentGreen)
                                Spacer()
                                Text("Elo \(model.eloScore)")
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentCyan)
                            }
                            HStack {
                                Text("月流水 \(Formatters.currency(model.monthlyRevenue))")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentGreen)
                                Spacer()
                                if model.githubStars > 0 {
                                    Text("★ \(Formatters.compactNumber(model.githubStars))")
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundColor(TerminalTheme.accentAmber)
                                }
                                Text(String(format: "活跃 %.1fK", model.activeUsersK))
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                        }
                        .padding(10)
                        .background(TerminalTheme.background)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
    }

    private var competitorIntelCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("竞争对手情报与人才挖角")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.openAICrisisWindowMonths > 0 {
                        TagPill(text: "OpenAI 动荡窗口", color: TerminalTheme.accentRed)
                    }
                }

                ForEach(engine.state.competitors.filter { $0.isActive }) { comp in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(comp.name) · \(comp.hq)")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                            Text(String(format: "估值 $%.1fB · 路线：%@", comp.valuationBillions, comp.prefersOpenSource ? "开源生态" : "闭源 API"))
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Spacer()
                        Button {
                            engine.poachStarScientist(from: comp)
                        } label: {
                            Text("挖角大牛")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.black)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(TerminalTheme.accentAmber)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    .padding(10)
                    .background(TerminalTheme.background)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }
}
