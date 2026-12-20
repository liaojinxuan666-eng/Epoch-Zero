import SwiftUI

struct EndgameSummarySheet: View {
    @EnvironmentObject var engine: GameEngine
    let isVictory: Bool

    var body: some View {
        ZStack {
            TerminalTheme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        TagPill(
                            text: isVictory ? "EPOCH ZERO · 奇点达成" : "GAME OVER · 资金链断裂",
                            color: isVictory ? TerminalTheme.accentAmber : TerminalTheme.accentRed
                        )
                        Spacer()
                        Text(engine.state.dateString)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }

                    Text(isVictory ? "历史由你改写：AGI 时代定义者！" : "创业维艰：\(engine.state.companyName) 倒在奇点前夜")
                        .font(.system(size: 23, weight: .black))
                        .foregroundColor(.white)

                    Text(isVictory
                         ? "从最初的几张显卡起步，\(engine.state.founderName) 带领 \(engine.state.companyName) 穿越了算力封锁、百模大战与监管风暴，最终以 \(engine.state.bestPlayerElo) 实战 Elo 与 \(Formatters.currency(engine.state.valuation)) 估值铸就人类 AI 史上的巅峰传奇！"
                         : "\(engine.state.companyName) 在残酷的算力军备竞赛中耗尽了全部现金流与证券资产。复盘这份经营档案，下一次把握好融资节奏、推理成本与算力配比再战奇点！")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.88))
                        .lineSpacing(4)

                    GlassCard(accentBorder: isVictory ? TerminalTheme.accentAmber : TerminalTheme.accentRed) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("创始人历史评级")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(TerminalTheme.textSecondary)
                                Spacer()
                                Text(engine.calculateFounderRank().rawValue)
                                    .font(.system(size: 16, weight: .black))
                                    .foregroundColor(isVictory ? TerminalTheme.accentAmber : TerminalTheme.accentCyan)
                            }
                            Divider().background(TerminalTheme.border)
                            statRow("经营时长", "\(engine.state.totalMonthsPlayed) 个月")
                            statRow("巅峰估值", Formatters.currency(engine.state.peakValuation))
                            statRow("最高实战 Elo", "\(max(engine.state.peakElo, engine.state.bestPlayerElo))")
                            statRow("累计训练模型", "\(engine.state.totalModelsTrained) 款（已发布 \(engine.state.releasedModels.count) 款）")
                            statRow("累计 GitHub Stars", "★ \(Formatters.compactNumber(engine.state.githubStars))")
                            statRow("累计公司总营收", Formatters.currency(engine.state.totalRevenueEarned))
                            statRow("招募传奇科学家", "\(engine.state.hiredLegends.count) 位")
                            statRow("解锁里程碑成就", "\(engine.state.unlockedMilestones.count) / \(GameMilestone.allCases.count)")
                        }
                    }

                    VStack(spacing: 10) {
                        if isVictory {
                            Button {
                                Haptics.success()
                                engine.showVictorySheet = false
                                engine.save()
                            } label: {
                                Text("继续自由沙盒经营（冲击更高纪元）")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(TerminalTheme.accentAmber)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }

                        Button {
                            Haptics.medium()
                            engine.resetGame()
                        } label: {
                            Text(isVictory ? "开启全新路线与历史节点" : "吸取教训 · 开启新纪元")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(isVictory ? .white : .black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(isVictory ? TerminalTheme.surfaceElevated : TerminalTheme.accentCyan)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(.top, 4)
                }
                .padding(18)
            }
        }
        .interactiveDismissDisabled(!isVictory)
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(TerminalTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
        }
    }
}
