import SwiftUI

struct CompanyHubView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var showNegotiationSheet = false
    @State private var showResetConfirm = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                profileCard
                negotiationCard
                strategyAndCultureCard
                teamCard
                settingsCard
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .background(TerminalTheme.background)
        .sheet(isPresented: $showNegotiationSheet) {
            NegotiationSheet()
                .environmentObject(engine)
        }
        .confirmationDialog("确定要重置当前存档并重新开局吗？", isPresented: $showResetConfirm, titleVisibility: .visible) {
            Button("确认重开", role: .destructive) {
                engine.resetGame()
            }
            Button("取消", role: .cancel) {}
        }
    }

    private var profileCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("\(engine.state.origin.flag) \(engine.state.founderName) · \(engine.state.background.rawValue)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: engine.state.hq.rawValue, color: TerminalTheme.accentCyan)
                }

                HStack(spacing: 8) {
                    ForEach(engine.state.talents) { talent in
                        TagPill(text: "天赋：\(talent.rawValue)", color: TerminalTheme.accentPurple)
                    }
                }

                Divider().background(TerminalTheme.border)

                HStack {
                    statColumn(label: "月度薪资", value: Formatters.currency(engine.state.monthlySalaries), color: TerminalTheme.accentAmber)
                    Spacer()
                    statColumn(label: "月度算力/推理", value: Formatters.currency(engine.state.monthlyComputeOverhead), color: TerminalTheme.accentPurple)
                    Spacer()
                    statColumn(label: "创始人持股", value: "\(Int(engine.state.founderEquity * 100))%", color: TerminalTheme.accentGreen)
                }
            }
        }
    }

    private func statColumn(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(TerminalTheme.textSecondary)
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(color)
        }
    }

    private var negotiationCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("资本融资与商务谈判桌", systemImage: "handshake.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(TerminalTheme.accentGreen)
                    Spacer()
                    TagPill(text: engine.state.fundingStage.title, color: TerminalTheme.accentGreen)
                }

                Text("支持 3 轮互动讨价还价：与红杉/a16z、微软/谷歌云巨头、主权基金谈估值与算力额度，或找 NVIDIA 压价、签 500 强私有化大单。")
                    .font(.system(size: 12))
                    .foregroundColor(TerminalTheme.textSecondary)

                if engine.state.gpuNegotiatedDiscount > 0 || engine.state.enterpriseContractMonthly > 0 {
                    HStack(spacing: 8) {
                        if engine.state.gpuNegotiatedDiscount > 0 {
                            TagPill(text: "GPU折扣 -\(Int(engine.state.gpuNegotiatedDiscount * 100))%", color: TerminalTheme.accentCyan)
                        }
                        if engine.state.enterpriseContractMonthly > 0 {
                            TagPill(text: "B端大单 \(Formatters.currency(engine.state.enterpriseContractMonthly))/月", color: TerminalTheme.accentGreen)
                        }
                    }
                }

                Button {
                    showNegotiationSheet = true
                } label: {
                    Text(engine.state.negotiationCooldownMonths > 0
                         ? "谈判桌冷却中（剩余 \(engine.state.negotiationCooldownMonths) 个月）"
                         : "进入谈判桌 · 发起融资 / 商务谈判")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(engine.state.negotiationCooldownMonths > 0 ? Color.gray : TerminalTheme.accentGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private var strategyAndCultureCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("高自由度战略与公司文化（随时可调）")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)

                Text("研发主线方向")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(TerminalTheme.textSecondary)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(CompanyFocus.allCases) { item in
                        Button {
                            engine.setCompanyFocus(item)
                        } label: {
                            Text(item.rawValue)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(engine.state.focus == item ? .black : .white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(engine.state.focus == item ? TerminalTheme.accentCyan : TerminalTheme.background)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
                Text(engine.state.focus.bonusText)
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.accentGreen)

                Divider().background(TerminalTheme.border)

                Text("团队工作文化")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(TerminalTheme.textSecondary)

                HStack(spacing: 8) {
                    ForEach(CompanyCulture.allCases) { cult in
                        Button {
                            engine.setCompanyCulture(cult)
                        } label: {
                            Text(cult.rawValue)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(engine.state.culture == cult ? .black : .white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(engine.state.culture == cult ? TerminalTheme.accentPurple : TerminalTheme.background)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
                Text(engine.state.culture.summary)
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.textSecondary)
            }
        }
    }

    private var teamCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("研发与产品团队（共 \(engine.state.totalTeamCount) 人）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.starScientists > 0 {
                        TagPill(text: "顶尖大牛 x\(engine.state.starScientists)", color: TerminalTheme.accentAmber)
                    }
                }

                ForEach(StaffRole.allCases) { role in
                    let count: Int = {
                        switch role {
                        case .researcher: return engine.state.researchers
                        case .infra: return engine.state.infraEngineers
                        case .product: return engine.state.productEngineers
                        }
                    }()

                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(role.rawValue)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                                TagPill(text: "\(count) 人", color: TerminalTheme.accentCyan)
                            }
                            Text(role.roleSummary)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Spacer()
                        Button {
                            engine.hire(role)
                        } label: {
                            VStack(spacing: 1) {
                                Text("招聘")
                                    .font(.system(size: 12, weight: .bold))
                                Text(Formatters.currency(engine.hiringCost(for: role)))
                                    .font(.system(size: 10, design: .monospaced))
                            }
                            .foregroundColor(.black)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(TerminalTheme.accentCyan)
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

    private var settingsCard: some View {
        GlassCard {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("存档管理")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Text("每回合自动保存至本机")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
                Spacer()
                Button(role: .destructive) {
                    showResetConfirm = true
                } label: {
                    Text("重开新档")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(TerminalTheme.accentRed)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(TerminalTheme.accentRed.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
    }
}
