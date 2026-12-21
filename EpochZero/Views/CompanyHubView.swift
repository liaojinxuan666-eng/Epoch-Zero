import SwiftUI

struct CompanyHubView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var showNegotiationSheet = false
    @State private var showDevDaySheet = false
    @State private var showPRMediaSheet = false
    @State private var showIPOSheet = false
    @State private var showLegendSheet = false
    @State private var showReportSheet = false
    @State private var showCommercialSheet = false
    @State private var showEmpireSheet = false
    @State private var empireTab: Int = 0
    @State private var showResetConfirm = false

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                profileCard
                executiveActionsCard
                safetyAndRegulationCard
                legendTeamCard
                strategyAndCultureCard
                teamCard
                settingsCard
            }
            .padding(14)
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
        .sheet(isPresented: $showPRMediaSheet) {
            PRMediaSheet()
                .environmentObject(engine)
        }
        .sheet(isPresented: $showIPOSheet) {
            IPOSheet()
                .environmentObject(engine)
        }
        .sheet(isPresented: $showLegendSheet) {
            LegendHeadhuntSheet()
                .environmentObject(engine)
        }
        .sheet(isPresented: $showReportSheet) {
            CompanyReportSheet()
                .environmentObject(engine)
        }
        .sheet(isPresented: $showCommercialSheet) {
            CommercialHubSheet()
                .environmentObject(engine)
        }
        .sheet(isPresented: $showEmpireSheet) {
            EmpireMASheet(initialTab: empireTab)
                .environmentObject(engine)
        }
        .alert("确认重开新档？", isPresented: $showResetConfirm) {
            Button("取消", role: .cancel) {}
            Button("重开", role: .destructive) {
                engine.resetGame()
            }
        } message: {
            Text("当前存档将被清空，回到开局创建界面。")
        }
    }

    private var profileCard: some View {
        let aaBoard = engine.aaLeaderboard(sortBy: .intelligence)
        let playerAARank = aaBoard.firstIndex(where: { $0.isPlayer }).map { $0 + 1 }
        let activeLabsCount = engine.state.competitors.filter { $0.isActive && !$0.acquired }.count

        return GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(engine.state.companyName)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text("创始人 \(engine.state.founderName) · \(engine.state.origin.flag) \(engine.state.origin.rawValue) · 总部 \(engine.state.hq.rawValue)")
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)
                            .lineLimit(1)
                    }
                    Spacer()
                    TagPill(text: engine.state.fundingStage.title, color: TerminalTheme.accentCyan)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        if let rank = playerAARank {
                            TagPill(
                                text: rank == 1 ? "👑 AA 全球 #1" : "AA #\(rank)/\(aaBoard.count)",
                                color: rank == 1 ? TerminalTheme.accentAmber : TerminalTheme.accentCyan
                            )
                        }
                        TagPill(text: "在场竞品 \(activeLabsCount) 家", color: TerminalTheme.accentGreen)
                        TagPill(text: engine.state.background.rawValue, color: TerminalTheme.accentPurple)
                        ForEach(engine.state.talents) { talent in
                            TagPill(text: "✦ \(talent.rawValue)", color: TerminalTheme.accentAmber)
                        }
                    }
                }

                Divider().background(TerminalTheme.border)

                HStack {
                    statColumn(label: "创始人持股", value: "\(Int(engine.state.founderEquity * 100))%", color: TerminalTheme.accentAmber)
                    Spacer()
                    statColumn(label: "ESOP 期权池", value: String(format: "%.1f%%", engine.state.esopPoolPct * 100), color: engine.state.esopPoolPct >= 0.08 ? TerminalTheme.accentGreen : (engine.state.esopPoolPct < 0.03 ? TerminalTheme.accentRed : TerminalTheme.accentAmber))
                    Spacer()
                    statColumn(label: "团队士气", value: "\(Int(engine.state.teamMorale))%", color: engine.state.teamMorale >= 55 ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                    Spacer()
                    statColumn(label: "组织效率", value: "\(Int(engine.state.orgEfficiency * 100))%", color: engine.state.orgEfficiency >= 0.80 ? TerminalTheme.accentCyan : TerminalTheme.accentAmber)
                }
            }
        }
    }

    private func statColumn(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(TerminalTheme.textSecondary)
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(color)
        }
    }

    private var executiveActionsCard: some View {
        let pnl = engine.state.financialBreakdown
        let inqCount = engine.state.pendingClientInquiries.count
        let hasCrisis = engine.state.activeInvestigation != nil
        return GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("高管决策中心")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)

                if engine.state.vcBlacklistMonths > 0 {
                    Text("⚠️ 你已被顶级 VC 投资圈拉黑，剩余 \(engine.state.vcBlacklistMonths) 个月无法推进机构融资")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(TerminalTheme.accentRed)
                }

                Button {
                    Haptics.light()
                    empireTab = hasCrisis ? 1 : 0
                    showEmpireSheet = true
                } label: {
                    HStack {
                        Image(systemName: hasCrisis ? "exclamationmark.shield.fill" : "crown.fill")
                        VStack(alignment: .leading, spacing: 2) {
                            Text(hasCrisis
                                 ? "伦理安全危机立案！立即前往处置"
                                 : "战略并购 M&A · 伦理治理 · 股权期权池")
                                .font(.system(size: 13, weight: .bold))
                            Text(hasCrisis
                                 ? "限期剩 \(engine.state.activeInvestigation?.monthsRemaining ?? 0) 个月 · 逾期将遭天价罚单与停服"
                                 : "并购竞品/独角兽 · ESOP \(String(format: "%.1f%%", engine.state.esopPoolPct * 100)) · 已并购 \(engine.state.acquiredStartupIds.count + engine.state.acquiredCompetitorIds.count) 家")
                                .font(.system(size: 10))
                                .opacity(0.88)
                                .lineLimit(1)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundColor(hasCrisis ? .white : .black)
                    .padding(12)
                    .background(hasCrisis ? TerminalTheme.accentRed : TerminalTheme.accentPurple)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                Button {
                    Haptics.light()
                    showCommercialSheet = true
                } label: {
                    HStack {
                        Image(systemName: "building.2.fill")
                        VStack(alignment: .leading, spacing: 2) {
                            Text(inqCount > 0
                                 ? "商业化中心 · 收到 \(inqCount) 份企业接入邀约！"
                                 : "商业化中心（B2B 客户签约 · Plus/Pro 订阅定价）")
                                .font(.system(size: 13, weight: .bold))
                            Text("Plus $\(engine.state.subscription.plusMonthlyPriceUSD)/月 · 合作大客户 \(engine.state.activeClientContracts.count) 家 · SLA \(String(format: "%.1f%%", engine.state.liveSLAStatus.uptimePct))")
                                .font(.system(size: 10))
                                .opacity(0.85)
                                .lineLimit(1)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundColor(.black)
                    .padding(12)
                    .background(inqCount > 0 ? TerminalTheme.accentGreen : TerminalTheme.accentCyan)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                Button {
                    Haptics.light()
                    showReportSheet = true
                } label: {
                    HStack {
                        Image(systemName: "chart.pie.fill")
                        VStack(alignment: .leading, spacing: 2) {
                            Text("经营财报 P&L 与成就里程碑")
                                .font(.system(size: 13, weight: .bold))
                            Text("月净流 \(pnl.netFlow >= 0 ? "+" : "")\(Formatters.currency(pnl.netFlow)) · 成就 \(engine.state.unlockedMilestones.count)/\(GameMilestone.allCases.count) · \(engine.calculateFounderRank().rawValue)")
                                .font(.system(size: 10))
                                .opacity(0.85)
                                .lineLimit(1)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundColor(.white)
                    .padding(12)
                    .background(TerminalTheme.surfaceElevated)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(TerminalTheme.accentCyan.opacity(0.6), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                Button {
                    showNegotiationSheet = true
                } label: {
                    HStack {
                        Image(systemName: "briefcase.fill")
                        VStack(alignment: .leading, spacing: 2) {
                            Text("商务与融资谈判桌（失败有真实惩罚）")
                                .font(.system(size: 13, weight: .bold))
                            Text(engine.state.negotiationCooldownMonths > 0
                                 ? "谈判冷却中，还需 \(engine.state.negotiationCooldownMonths) 个月"
                                 : "与 VC / NVIDIA 渠道 / 财富 500 强多轮博弈")
                                .font(.system(size: 10))
                                .opacity(0.85)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundColor(.black)
                    .padding(12)
                    .background(engine.state.negotiationCooldownMonths == 0 ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .disabled(engine.state.negotiationCooldownMonths > 0)

                Button {
                    showDevDaySheet = true
                } label: {
                    HStack {
                        Image(systemName: "sparkles.tv.fill")
                        VStack(alignment: .leading, spacing: 2) {
                            Text("举办年度开发者大会 (DevDay)")
                                .font(.system(size: 13, weight: .bold))
                            Text(engine.state.devDayCooldownMonths > 0
                                 ? "筹备冷却中，还需 \(engine.state.devDayCooldownMonths) 个月"
                                 : "发布 Agent SDK / 开源周 / 价格战 / AGI 预告")
                                .font(.system(size: 10))
                                .opacity(0.85)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundColor(.black)
                    .padding(12)
                    .background(engine.state.devDayCooldownMonths == 0 ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .disabled(engine.state.devDayCooldownMonths > 0)

                Button {
                    showPRMediaSheet = true
                } label: {
                    HStack {
                        Image(systemName: "megaphone.fill")
                        VStack(alignment: .leading, spacing: 2) {
                            Text("宣发造势 · 专题发布会 · 媒体专访")
                                .font(.system(size: 13, weight: .bold))
                            Text(engine.state.nextLaunchHypeBonus > 0
                                 ? "下次发布已累计 +\(Int(engine.state.nextLaunchHypeBonus * 100))% 热度加成"
                                 : "神秘盲测 / 媒体吹风 / 冷库 Demo 预告 / 创始人专访")
                                .font(.system(size: 10))
                                .opacity(0.85)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundColor(.black)
                    .padding(12)
                    .background(TerminalTheme.accentAmber)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                Button {
                    showIPOSheet = true
                } label: {
                    HStack {
                        Image(systemName: "bell.and.waves.left.and.right.fill")
                        VStack(alignment: .leading, spacing: 2) {
                            Text(engine.state.isPublicCompany
                                 ? "上市公司市值管理（\(engine.state.ipoExchange.shortCode): \(engine.state.ipoTicker)）"
                                 : "IPO 敲钟上市中心（估值 ≥ $500M 解锁）")
                                .font(.system(size: 13, weight: .bold))
                            Text(engine.state.isPublicCompany
                                 ? "当前股价 \(String(format: "$%.2f", engine.state.companySharePrice)) · 支持二级增发与现金回购"
                                 : (engine.canGoIPO ? "已满足上市条件！点击选择交易所并敲钟募资" : "当前估值 \(Formatters.currency(engine.state.valuation)) · 声望 \(Int(engine.state.reputation))/55"))
                                .font(.system(size: 10))
                                .opacity(0.85)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundColor(.black)
                    .padding(12)
                    .background(engine.state.isPublicCompany || engine.canGoIPO ? TerminalTheme.accentPurple : TerminalTheme.textSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .multilineTextAlignment(.leading)
        }
    }

    private var safetyAndRegulationCard: some View {
        let auditCost = engine.safetyAuditCost
        let hasDiplomat = engine.state.talents.contains(.policyDiplomat)
        return GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "shield.lefthalf.filled")
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text("AI 安全对齐 & 政府监管铁拳")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if hasDiplomat {
                        TagPill(text: "政商公关 -30%", color: TerminalTheme.accentGreen)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("AI 安全对齐度（低则触发失控事件）")
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)
                        Spacer()
                        Text("\(Int(engine.state.safetyAlignment))%")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(engine.state.safetyAlignment >= 50 ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                    }
                    ProgressView(value: engine.state.safetyAlignment / 100.0)
                        .tint(engine.state.safetyAlignment >= 50 ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("政府监管压力（≥65%冻算力 · ≥85%罚款停服）")
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)
                        Spacer()
                        Text("\(Int(engine.state.regulatoryPressure))%")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(engine.state.regulatoryPressure >= 65 ? TerminalTheme.accentRed : TerminalTheme.accentAmber)
                    }
                    ProgressView(value: engine.state.regulatoryPressure / 100.0)
                        .tint(engine.state.regulatoryPressure >= 65 ? TerminalTheme.accentRed : TerminalTheme.accentAmber)
                }

                Button {
                    Haptics.medium()
                    engine.investInSafetyAlignment()
                } label: {
                    HStack {
                        Text("启动第三方红队审计与合规报备")
                            .font(.system(size: 12, weight: .bold))
                        Spacer()
                        Text(Formatters.currency(auditCost))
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

    private var legendTeamCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text("真实传奇科学家阵容")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: "已招募 \(engine.state.hiredLegends.count) 位", color: TerminalTheme.accentAmber)
                }

                if !engine.state.hiredLegends.isEmpty {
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
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                }
            }
        }
    }

    private var strategyAndCultureCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("战略路线与公司文化")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(CompanyFocus.allCases) { f in
                        Button {
                            Haptics.light()
                            engine.setCompanyFocus(f)
                        } label: {
                            Text(f.rawValue)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(engine.state.focus == f ? .black : .white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(engine.state.focus == f ? TerminalTheme.accentCyan : TerminalTheme.background)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }

                Divider().background(TerminalTheme.border)

                HStack(spacing: 8) {
                    ForEach(CompanyCulture.allCases) { c in
                        Button {
                            Haptics.light()
                            engine.setCompanyCulture(c)
                        } label: {
                            Text(c.rawValue)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(engine.state.culture == c ? .black : .white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(engine.state.culture == c ? TerminalTheme.accentPurple : TerminalTheme.background)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }
        }
    }

    private var teamCard: some View {
        let boostCost = engine.moraleBoostCost
        let canBoost = engine.state.moraleBoostCooldownMonths == 0 && engine.state.cash >= boostCost
        let refCost = engine.employeeReferralCost
        let canRefer = engine.state.referralCooldownMonths == 0 && engine.state.teamMorale >= 45 && engine.state.cash >= refCost
        return GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("研发与产品团队（共 \(engine.state.totalTeamCount) 人）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("月薪 \(Formatters.currency(engine.state.monthlySalaries))")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentAmber)
                }

                Text("本月人才市场配额有限，且规模过大会触发组织沟通熵增（Brooks's Law）；必要时可精简人员控制烧钱。")
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.textSecondary)

                Button {
                    Haptics.success()
                    engine.boostTeamMorale()
                } label: {
                    HStack {
                        Image(systemName: "flame.fill")
                        Text(engine.state.moraleBoostCooldownMonths > 0
                             ? "全员激励冷却中（剩 \(engine.state.moraleBoostCooldownMonths) 月）"
                             : "发放全员算力津贴与期权（士气 +18%）")
                            .font(.system(size: 12, weight: .bold))
                        Spacer()
                        Text(Formatters.currency(boostCost))
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(canBoost ? .black : TerminalTheme.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(canBoost ? TerminalTheme.accentGreen : TerminalTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 9))
                }
                .disabled(!canBoost)

                Button {
                    Haptics.success()
                    engine.runEmployeeReferralDrive()
                } label: {
                    HStack {
                        Image(systemName: "person.2.fill")
                        Text(engine.state.referralCooldownMonths > 0
                             ? "全员内推冷却中（剩 \(engine.state.referralCooldownMonths) 月）"
                             : (engine.state.teamMorale < 45 ? "全员内推（需团队士气 ≥ 45%）" : "全员内推悬赏（跳过配额直招 2–5 人）"))
                            .font(.system(size: 12, weight: .bold))
                        Spacer()
                        Text(Formatters.currency(refCost))
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(canRefer ? .black : TerminalTheme.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(canRefer ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 9))
                }
                .disabled(!canRefer)

                ForEach(StaffRole.allCases) { role in
                    let count: Int = {
                        switch role {
                        case .researcher: return engine.state.researchers
                        case .infra: return engine.state.infraEngineers
                        case .product: return engine.state.productEngineers
                        }
                    }()
                    let pool = engine.remainingTalentPool(for: role)
                    let cost = engine.hiringCost(for: role)

                    HStack(spacing: 6) {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(role.rawValue)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                                TagPill(text: "\(count) 人", color: TerminalTheme.accentCyan)
                                TagPill(text: "余 \(pool)", color: pool > 0 ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                            }
                            Text(role.roleSummary)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Spacer()
                        if count > 1 {
                            Button {
                                Haptics.warning()
                                engine.downsize(role)
                            } label: {
                                Text("-1")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentRed)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 9)
                                    .background(TerminalTheme.accentRed.opacity(0.14))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        Button {
                            Haptics.light()
                            engine.hire(role)
                        } label: {
                            VStack(spacing: 1) {
                                Text("招聘")
                                    .font(.system(size: 12, weight: .bold))
                                Text(Formatters.currency(cost))
                                    .font(.system(size: 10, design: .monospaced))
                            }
                            .foregroundColor(.black)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 7)
                            .background(pool > 0 ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .disabled(pool <= 0)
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
                Button {
                    showResetConfirm = true
                } label: {
                    Text("重开新档")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(TerminalTheme.accentRed.opacity(0.85))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
    }
}
