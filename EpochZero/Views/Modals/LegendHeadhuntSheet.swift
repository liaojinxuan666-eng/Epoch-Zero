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
                                HStack {
                                    Text("真实传奇 AI 科学家猎头池")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(TerminalTheme.accentAmber)
                                    Spacer()
                                    if engine.state.talents.contains(.talentMagnet) {
                                        TagPill(text: "挖人专家 -20%", color: TerminalTheme.accentGreen)
                                    }
                                }
                                Text("需满足对应声望、算力规模（≥80U）与签字费要求方可招募。每位传奇科学家自带永久底层加成。")
                                    .font(.system(size: 12))
                                    .foregroundColor(TerminalTheme.textSecondary)
                                Text("当前声望 \(Int(engine.state.reputation)) · 有效算力 \(Int(engine.state.effectiveComputePerMonth))U")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentCyan)
                            }
                        }

                        if !engine.state.hiredLegends.isEmpty {
                            Text("已加盟传奇团队 (\(engine.state.hiredLegends.count))")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(TerminalTheme.accentGreen)
                            ForEach(engine.state.hiredLegends) { legend in
                                GlassCard(accentBorder: TerminalTheme.accentGreen) {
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
                            let req = engine.legendRequirements(for: legend)

                            GlassCard(accentBorder: req.canRecruit ? TerminalTheme.accentAmber : nil) {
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

                                    HStack(spacing: 6) {
                                        TagPill(
                                            text: "声望 ≥\(Int(req.minReputation))",
                                            color: engine.state.reputation >= req.minReputation ? TerminalTheme.accentGreen : TerminalTheme.accentRed
                                        )
                                        TagPill(
                                            text: "算力 ≥\(Int(req.minCompute))U",
                                            color: engine.state.effectiveComputePerMonth >= req.minCompute ? TerminalTheme.accentGreen : TerminalTheme.accentRed
                                        )
                                        Spacer()
                                        Text("月薪 \(Formatters.currency(legend.monthlySalaryUSD))")
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundColor(TerminalTheme.textSecondary)
                                    }

                                    HStack {
                                        if let reason = req.lockReason {
                                            Text(reason)
                                                .font(.system(size: 10, weight: .semibold))
                                                .foregroundColor(TerminalTheme.accentRed)
                                                .lineLimit(1)
                                        } else {
                                            Text("已达标，随时可签约加盟")
                                                .font(.system(size: 10, weight: .semibold))
                                                .foregroundColor(TerminalTheme.accentGreen)
                                        }
                                        Spacer()
                                        Button {
                                            Haptics.success()
                                            engine.recruitLegend(legend)
                                        } label: {
                                            Text("签字费 \(Formatters.currency(req.fee))")
                                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                                .foregroundColor(req.canRecruit ? .black : TerminalTheme.textSecondary)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 7)
                                                .background(req.canRecruit ? TerminalTheme.accentAmber : TerminalTheme.surfaceElevated)
                                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                        }
                                        .disabled(!req.canRecruit)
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
