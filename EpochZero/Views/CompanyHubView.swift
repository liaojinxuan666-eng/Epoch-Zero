import SwiftUI

struct CompanyHubView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var showNegotiationSheet = false
    @State private var showDevDaySheet = false
    @State private var showLegendSheet = false
    @State private var showResetConfirm = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                profileCard
                executiveActionsCard
                safetyAndRegulationCard
                legendTeamCard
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
        .sheet(isPresented: $showDevDaySheet) {
            DevDaySheet()
                .environmentObject(engine)
        }
        .sheet(isPresented: $showLegendSheet) {
            LegendHeadhuntSheet()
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

    private var executiveActionsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("CEO 战略动作：谈判 & DevDay", systemImage: "megaphone.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(TerminalTheme.accentGreen)
                    Spacer()
                    TagPill(text: engine.state.fundingStage.title, color: TerminalTheme.accentGreen)
                }

                HStack(spacing: 10) {
                    Button {
                        showNegotiationSheet = true
                    } label: {
                        VStack(spacing: 3) {
                            Image(systemName: "handshake.fill")
                                .font(.system(size: 16))
                            Text("融资与商务谈判")
                                .font(.system(size: 12, weight: .bold))
                            Text(engine.state.negotiationCooldownMonths > 0 ? "冷却 \(engine.state.negotiationCooldownMonths) 月" : "3轮互动博弈")
                                .font(.system(size: 10))
                                .opacity(0.8)
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(engine.state.negotiationCooldownMonths > 0 ? Color.gray : TerminalTheme.accentGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 11))
                    }

                    Button {
                        showDevDaySheet = true
                    } label: {
                        VStack(spacing: 3) {
                            Image(systemName: "sparkles.tv.fill")
                                .font(.system(size: 16))
                            Text("举办年度 DevDay")
                                .font(.system(size: 12, weight: .bold))
                            Text(engine.state.devDayCooldownMonths > 0 ? "冷却 \(engine.state.devDayCooldownMonths) 月" : "引爆全网生态")
                                .font(.system(size: 10))
                                .opacity(0.8)
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(engine.state.devDayCooldownMonths > 0 ? Color.gray : TerminalTheme.accentPurple)
                        .clipShape(RoundedRectangle(cornerRadius: 11))
                    }
                }
            }
        }
    }

    // MARK: - AI Safety Alignment & Government Regulatory Monitor
    private var safetyAndRegulationCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Label("AI 安全对齐与政府监管风控", systemImage: "shield.lefthalf.filled")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(TerminalTheme.accentCyan)
                    Spacer()
                    if engine.state.regulatoryPressure > 55 || engine.state.safetyAlignment < 45 {
                        TagPill(text: "高风险预警", color: TerminalTheme.accentRed)
                    } else {
                        TagPill(text: "合规可控", color: TerminalTheme.accentGreen)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("安全对齐水平（过低易触发 AI 模型失控）")
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)
                        Spacer()
                        Text("\(Int(engine.state.safetyAlignment))/100")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(engine.state.safetyAlignment >= 50 ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                    }
                    ProgressView(value: engine.state.safetyAlignment / 100.0)
                        .tint(engine.state.safetyAlignment >= 50 ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("政府监管压力（过高易触发强制审查与限制）")
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)
                        Spacer()
                        Text("\(Int(engine.state.regulatoryPressure))/100")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(engine.state.regulatoryPressure <= 50 ? TerminalTheme.accentAmber : TerminalTheme.accentRed)
                    }
                    ProgressView(value: engine.state.regulatoryPressure / 100.0)
                        .tint(engine.state.regulatoryPressure <= 50 ? TerminalTheme.accentAmber : TerminalTheme.accentRed)
                }

                Button {
                    engine.investInSafetyAlignment()
                } label: {
                    Text("投入 $200K 开展安全红队审计（安全 +18 · 监管压力 -15）")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(TerminalTheme.accentCyan)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                }
            }
        }
    }

    private var legendTeamCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("真实传奇科学家阵容", systemImage: "star.leadinghalf.filled")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(TerminalTheme.accentAmber)
                    Spacer()
                    TagPill(text: "已招募 \(engine.state.hiredLegends.count) 位", color: TerminalTheme.accentAmber)
                }

                if engine.state.hiredLegends.isEmpty {
                    Text("尚未招募传奇科学家。可猎头招募 Andrej Karpathy、Ilya Sutskever、Noam Shazeer、Jeff Dean、Tri Dao、梁文锋 等真实大牛！")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(engine.state.hiredLegends) { legend in
                                TagPill(text: "★ \(legend.name)", color: TerminalTheme.accentGreen)
                            }
                        }
                    }
                }

                Button {
                    showLegendSheet = true
                } label: {
                    Text("打开传奇科学家猎头名单")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(TerminalTheme.accentAmber)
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
                    Text("常规研发与产品团队（共 \(engine.state.totalTeamCount) 人）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.starScientists > 0 {
                        TagPill(text: "挖角专家 x\(engine.state.starScientists)", color: TerminalTheme.accentAmber)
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
