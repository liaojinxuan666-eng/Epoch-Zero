import SwiftUI

struct LegendHeadhuntSheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("真实传奇 AI 科学家猎头池")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(TerminalTheme.accentAmber)
                                Text("公司声望 ≥ 20 时可开出重金签字费招募。每位传奇人物均自带独特的永久底层加成。")
                                    .font(.system(size: 12))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                        }

                        if !engine.state.hiredLegends.isEmpty {
                            Text("已加盟传奇团队 (\(engine.state.hiredLegends.count))")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(TerminalTheme.accentGreen)
                            ForEach(engine.state.hiredLegends) { legend in
                                GlassCard {
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text(legend.name)
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(TerminalTheme.accentGreen)
                                            Spacer()
                                            TagPill(text: "在职", color: TerminalTheme.accentGreen)
                                        }
                                        Text(legend.title)
                                            .font(.system(size: 11))
                                            .foregroundColor(TerminalTheme.textSecondary)
                                        Text(legend.signaturePerk)
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.9))
                                    }
                                }
                            }
                        }

                        let candidates = engine.availableLegends()
                        Text("当前时代可招募名单 (\(candidates.count))")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.top, 4)

                        ForEach(candidates) { legend in
                            let discount = engine.state.talents.contains(.talentMagnet) ? 0.78 : 1.0
                            let cost = legend.signingBonusUSD * discount
                            let canRecruit = engine.state.cash >= cost && engine.state.reputation >= 20

                            GlassCard {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(legend.name)
                                                .font(.system(size: 15, weight: .bold))
                                                .foregroundColor(.white)
                                            Text("\(legend.title)")
                                                .font(.system(size: 11))
                                                .foregroundColor(TerminalTheme.textSecondary)
                                        }
                                        Spacer()
                                        TagPill(text: legend.formerOrg, color: TerminalTheme.accentCyan)
                                    }

                                    Text(legend.signaturePerk)
                                        .font(.system(size: 12))
                                        .foregroundColor(TerminalTheme.accentAmber)

                                    HStack {
                                        Text("月薪 \(Formatters.currency(legend.monthlySalaryUSD))")
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundColor(TerminalTheme.textSecondary)
                                        Spacer()
                                        Button {
                                            engine.recruitLegend(legend)
                                        } label: {
                                            Text("签字费 \(Formatters.currency(cost)) 招募")
                                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                                .foregroundColor(.black)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 7)
                                                .background(canRecruit ? TerminalTheme.accentAmber : Color.gray)
                                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                        }
                                        .disabled(!canRecruit)
                                    }
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("传奇人才猎头")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}
