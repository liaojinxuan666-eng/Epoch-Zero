import SwiftUI

struct EmpireMASheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab: Int
    @State private var confirmCompetitor: (comp: Competitor, useStockSwap: Bool)? = nil
    @State private var confirmESOPAddPct: Double? = nil

    init(initialTab: Int = 0) {
        _selectedTab = State(initialValue: initialTab)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Picker("战略治理模块", selection: $selectedTab) {
                            Text("战略并购 M&A").tag(0)
                            Text(engine.state.activeInvestigation != nil ? "伦理危机(!)" : "伦理安全").tag(1)
                            Text("期权 & 内推").tag(2)
                        }
                        .pickerStyle(.segmented)

                        if selectedTab == 0 {
                            maSection
                        } else if selectedTab == 1 {
                            ethicsInvestigationSection
                        } else {
                            esopAndReferralSection
                        }
                    }
                    .padding(14)
                }
            }
            .navigationTitle("并购 · 伦理治理 · 股权期权")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
            .alert("确认发起世纪并购？", isPresented: Binding(
                get: { confirmCompetitor != nil },
                set: { if !$0 { confirmCompetitor = nil } }
            )) {
                Button("取消", role: .cancel) { confirmCompetitor = nil }
                Button("确认收购", role: .destructive) {
                    if let deal = confirmCompetitor {
                        Haptics.success()
                        engine.acquireCompetitor(deal.comp, useStockSwap: deal.useStockSwap)
                    }
                    confirmCompetitor = nil
                }
            } message: {
                if let deal = confirmCompetitor {
                    let quote = engine.competitorAcquisitionQuote(for: deal.comp)
                    if deal.useStockSwap {
                        Text("将以 \(Formatters.currency(quote.stockSwapCash)) 现金 + 稀释 \(String(format: "%.1f%%", quote.equityDilution * 100)) 创始人持股并购 \(deal.comp.name)，吸收其团队与算力，同时会触发反垄断监管审查。")
                    } else {
                        Text("将以 \(Formatters.currency(quote.cashOnlyPrice)) 全现金收购 \(deal.comp.name)，吸收其团队与算力，同时会触发反垄断监管审查。")
                    }
                }
            }
            .alert("确认扩容 ESOP 员工期权池？", isPresented: Binding(
                get: { confirmESOPAddPct != nil },
                set: { if !$0 { confirmESOPAddPct = nil } }
            )) {
                Button("取消", role: .cancel) { confirmESOPAddPct = nil }
                Button("确认稀释扩容") {
                    if let pct = confirmESOPAddPct {
                        Haptics.success()
                        engine.expandESOPPool(addPct: pct)
                    }
                    confirmESOPAddPct = nil
                }
            } message: {
                if let pct = confirmESOPAddPct {
                    Text("从创始人持股稀释增发 \(Int((pct * 100).rounded()))% 注入 ESOP 员工期权池，大幅提振团队士气、降低招聘成本并防止核心流失。")
                }
            }
        }
    }

    // MARK: - Tab 0: Strategic M&A (Ecosystem Startups + Rival AI Labs)
    private var maSection: some View {
        let activeRivals = engine.state.competitors.filter { $0.isActive && !$0.acquired }
        let acquiredRivals = engine.state.competitors.filter { $0.acquired }

        return VStack(alignment: .leading, spacing: 12) {
            GlassCard(accentBorder: TerminalTheme.accentCyan) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "building.2.fill")
                            .foregroundColor(TerminalTheme.accentCyan)
                        Text("资本并购作战室 (M&A)")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        if engine.state.talents.contains(.wallStreetShark) {
                            TagPill(text: "华尔街之狼 -15%", color: TerminalTheme.accentGreen)
                        }
                    }
                    Text("当前估值 \(Formatters.currency(engine.state.valuation)) · 现金 \(Formatters.currency(engine.state.cash)) · 创始人持股 \(Int(engine.state.founderEquity * 100))%")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text("支持【全现金收购】或【现金+换股并购】吞并垂直独角兽或全球竞争对手；大型并购将触发反垄断审查。")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
            }

            Text("垂直 AI 生态创业公司收购（已收购 \(engine.state.acquiredStartupIds.count)/\(StrategicStartupTarget.roster.count)）")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(TerminalTheme.accentAmber)

            ForEach(StrategicStartupTarget.roster) { target in
                startupTargetCard(target)
            }

            Text("吞并全球活跃竞争对手（已吞并 \(acquiredRivals.count) 家）")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(TerminalTheme.accentPurple)
                .padding(.top, 6)

            if !acquiredRivals.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(acquiredRivals) { comp in
                            TagPill(text: "✓ 已并入 \(comp.name)", color: TerminalTheme.accentGreen)
                        }
                    }
                }
            }

            ForEach(activeRivals) { comp in
                rivalAcquisitionCard(comp)
            }
        }
    }

    private func startupTargetCard(_ target: StrategicStartupTarget) -> some View {
        let q = engine.startupAcquisitionQuote(for: target)
        return GlassCard(accentBorder: q.isAcquired ? TerminalTheme.accentGreen : nil) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 8) {
                    Image(systemName: target.icon)
                        .foregroundColor(q.isAcquired ? TerminalTheme.accentGreen : TerminalTheme.accentAmber)
                        .font(.system(size: 15))
                        .frame(width: 28, height: 28)
                        .background((q.isAcquired ? TerminalTheme.accentGreen : TerminalTheme.accentAmber).opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 7))

                    VStack(alignment: .leading, spacing: 1) {
                        Text(target.name)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Text(target.sector)
                            .font(.system(size: 10))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                    Spacer()
                    if q.isAcquired {
                        TagPill(text: "已并购生效", color: TerminalTheme.accentGreen)
                    } else {
                        TagPill(text: Formatters.currency(q.cashPrice), color: TerminalTheme.accentAmber)
                    }
                }

                Text(target.perkSummary)
                    .font(.system(size: 11))
                    .foregroundColor(q.isAcquired ? TerminalTheme.accentGreen : .white.opacity(0.88))

                if !q.isAcquired {
                    if let reason = q.lockReason {
                        Text(reason)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(TerminalTheme.accentRed)
                    }
                    HStack(spacing: 8) {
                        Button {
                            Haptics.success()
                            engine.acquireStrategicStartup(target, useStockSwap: false)
                        } label: {
                            Text("全现金 \(Formatters.currency(q.cashPrice))")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(q.canCash ? .black : TerminalTheme.textSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(q.canCash ? TerminalTheme.accentGreen : TerminalTheme.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .disabled(!q.canCash)

                        Button {
                            Haptics.medium()
                            engine.acquireStrategicStartup(target, useStockSwap: true)
                        } label: {
                            Text("换股 \(Formatters.currency(q.swapCash)) + \(String(format: "%.1f%%", q.equityDilution * 100))股")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(q.canStockSwap ? .black : TerminalTheme.textSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(q.canStockSwap ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .disabled(!q.canStockSwap)
                    }
                }
            }
        }
    }

    private func rivalAcquisitionCard(_ comp: Competitor) -> some View {
        let q = engine.competitorAcquisitionQuote(for: comp)
        return GlassCard(accentBorder: (q.canCash || q.canStockSwap) ? TerminalTheme.accentPurple : nil) {
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(comp.name)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Text("\(comp.flagshipModel) · Elo \(comp.arenaElo) · 估值 $\(String(format: "%.1f", comp.valuationBillions))B")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                    Spacer()
                    TagPill(text: "报价 \(Formatters.currency(q.totalPriceUSD))", color: TerminalTheme.accentPurple)
                }

                if let reason = q.lockReason {
                    Text(reason)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(TerminalTheme.accentRed)
                } else {
                    Text("并购收益：全面吸收核心算法/系统团队、集群算力、企业客户，且永久移出榜单竞争！")
                        .font(.system(size: 10))
                        .foregroundColor(TerminalTheme.accentGreen)
                }

                HStack(spacing: 8) {
                    Button {
                        confirmCompetitor = (comp, false)
                    } label: {
                        Text("全现金收购")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(q.canCash ? .black : TerminalTheme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(q.canCash ? TerminalTheme.accentAmber : TerminalTheme.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .disabled(!q.canCash)

                    Button {
                        confirmCompetitor = (comp, true)
                    } label: {
                        Text("换股 \(Formatters.currency(q.stockSwapCash)) + \(String(format: "%.1f%%", q.equityDilution * 100))股")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(q.canStockSwap ? .black : TerminalTheme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(q.canStockSwap ? TerminalTheme.accentPurple : TerminalTheme.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .disabled(!q.canStockSwap)
                }
            }
        }
    }

    // MARK: - Tab 1: AI Safety & Ethics Crisis Investigation Desk
    private var ethicsInvestigationSection: some View {
        let reportCost = engine.transparencyReportCost
        let canPublish = engine.state.transparencyAuditCooldownMonths == 0 && engine.state.cash >= reportCost

        return VStack(alignment: .leading, spacing: 12) {
            if let inv = engine.state.activeInvestigation {
                let lobbyChance = Int((engine.investigationLobbySuccessChance() * 100).rounded())
                GlassCard(accentBorder: TerminalTheme.accentRed) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: inv.kind.icon)
                                .foregroundColor(TerminalTheme.accentRed)
                            Text("正在进行的专项危机调查")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(TerminalTheme.accentRed)
                            Spacer()
                            TagPill(text: "限期剩 \(inv.monthsRemaining) 月", color: TerminalTheme.accentRed)
                        }

                        Text(inv.kind.rawValue)
                            .font(.system(size: 16, weight: .black))
                            .foregroundColor(.white)

                        Text("调查机构：\(inv.authority)")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(TerminalTheme.accentAmber)

                        Text(inv.summary)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.92))
                            .fixedSize(horizontal: false, vertical: true)

                        Divider().background(TerminalTheme.border)

                        investigationActionButton(
                            title: "1. 全面透明配合 + 第三方独立审计",
                            subtitle: "100% 圆满结案 · 安全 +16 · 监管 -20 · 声望 +6",
                            costText: Formatters.currency(inv.auditCostUSD),
                            color: TerminalTheme.accentGreen,
                            enabled: engine.state.cash >= inv.auditCostUSD
                        ) {
                            Haptics.success()
                            engine.resolveSafetyInvestigation(strategy: .fullTransparency)
                        }

                        investigationActionButton(
                            title: "2. 紧急发布技术安全补丁 + 白皮书",
                            subtitle: "稳妥结案 · 安全 +10 · 监管 -12 · Stars +3.5K（团队加班士气 -4%）",
                            costText: Formatters.currency(inv.patchCostUSD),
                            color: TerminalTheme.accentCyan,
                            enabled: engine.state.cash >= inv.patchCostUSD
                        ) {
                            Haptics.medium()
                            engine.resolveSafetyInvestigation(strategy: .technicalMitigation)
                        }

                        investigationActionButton(
                            title: "3. 强硬公关反击 + 行业法务游说（胜率 \(lobbyChance)%）",
                            subtitle: "胜诉可拉高 VC 热度与 Stars +5K；败诉将遭天价罚单与监管反噬！",
                            costText: Formatters.currency(inv.lobbyCostUSD),
                            color: TerminalTheme.accentAmber,
                            enabled: engine.state.cash >= inv.lobbyCostUSD
                        ) {
                            Haptics.warning()
                            engine.resolveSafetyInvestigation(strategy: .aggressiveLobbying)
                        }
                    }
                }
            } else {
                GlassCard(accentBorder: TerminalTheme.accentGreen) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "checkmark.shield.fill")
                                .foregroundColor(TerminalTheme.accentGreen)
                            Text("当前无活跃 AI 伦理安全调查")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(TerminalTheme.accentGreen)
                            Spacer()
                            TagPill(text: "累计化解 \(engine.state.resolvedInvestigationsCount) 起", color: TerminalTheme.accentCyan)
                        }
                        Text("安全对齐度 \(Int(engine.state.safetyAlignment))% · 监管压力 \(Int(engine.state.regulatoryPressure))%。保持高对齐度、避免 996 透支安全团队，或收购 AegisEval Labs 可显著降低危机概率。")
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "doc.text.magnifyingglass")
                            .foregroundColor(TerminalTheme.accentCyan)
                        Text("主动防御：AI 安全透明度报告 & 白帽赏金")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        if engine.state.transparencyAuditCooldownMonths > 0 {
                            TagPill(text: "护盾剩 \(engine.state.transparencyAuditCooldownMonths) 月", color: TerminalTheme.accentGreen)
                        }
                    }
                    Text("主动邀请全球安全研究员参与红队漏洞赏金计划：安全对齐 +10、监管压力 -14、声望 +4，且 4 个月内大幅压低伦理调查概率。")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)

                    Button {
                        Haptics.medium()
                        engine.publishSafetyTransparencyReport()
                    } label: {
                        HStack {
                            Text(engine.state.transparencyAuditCooldownMonths > 0 ? "本周期透明度护盾生效中" : "发布季度透明度报告 & 白帽赏金")
                                .font(.system(size: 12, weight: .bold))
                            Spacer()
                            Text(Formatters.currency(reportCost))
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(canPublish ? .black : TerminalTheme.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(canPublish ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .disabled(!canPublish)
                }
            }
        }
    }

    private func investigationActionButton(
        title: String,
        subtitle: String,
        costText: String,
        color: Color,
        enabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(title)
                        .font(.system(size: 12, weight: .bold))
                    Spacer()
                    Text(costText)
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                }
                Text(subtitle)
                    .font(.system(size: 10))
                    .opacity(0.85)
                    .multilineTextAlignment(.leading)
            }
            .foregroundColor(enabled ? .black : TerminalTheme.textSecondary)
            .padding(10)
            .background(enabled ? color : TerminalTheme.surfaceElevated)
            .clipShape(RoundedRectangle(cornerRadius: 9))
        }
        .disabled(!enabled)
    }

    // MARK: - Tab 2: Cap Table, ESOP Option Pool & Employee Referrals
    private var esopAndReferralSection: some View {
        let cap = engine.state.capTableBreakdown
        let esopPct = engine.state.esopPoolPct
        let esopHealthy = esopPct >= 0.08
        let esopDanger = esopPct < 0.03
        let esopColor: Color = esopHealthy ? TerminalTheme.accentGreen : (esopDanger ? TerminalTheme.accentRed : TerminalTheme.accentAmber)
        let refCost = engine.employeeReferralCost
        let canRefer = engine.state.referralCooldownMonths == 0 && engine.state.teamMorale >= 45 && engine.state.cash >= refCost

        return VStack(alignment: .leading, spacing: 12) {
            GlassCard(accentBorder: esopColor) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: "chart.pie.fill")
                            .foregroundColor(TerminalTheme.accentAmber)
                        Text("公司股权结构表 (Cap Table)")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        TagPill(
                            text: esopHealthy ? "期权充沛" : (esopDanger ? "期权池告急!" : "期权正常"),
                            color: esopColor
                        )
                    }

                    // Stacked visual Cap Table bar
                    GeometryReader { geo in
                        HStack(spacing: 2) {
                            Rectangle()
                                .fill(TerminalTheme.accentAmber)
                                .frame(width: max(8, geo.size.width * CGFloat(cap.founderPct)))
                            Rectangle()
                                .fill(TerminalTheme.accentGreen)
                                .frame(width: max(4, geo.size.width * CGFloat(cap.esopPct)))
                            if cap.investorPct > 0.005 {
                                Rectangle()
                                    .fill(TerminalTheme.accentPurple)
                                    .frame(width: max(4, geo.size.width * CGFloat(cap.investorPct)))
                            }
                        }
                        .clipShape(Capsule())
                    }
                    .frame(height: 12)

                    HStack {
                        capLegend("创始人持股", cap.founderPct, TerminalTheme.accentAmber)
                        Spacer()
                        capLegend("ESOP 员工池", cap.esopPct, TerminalTheme.accentGreen)
                        Spacer()
                        capLegend("投资人/公众", cap.investorPct, TerminalTheme.accentPurple)
                    }

                    Divider().background(TerminalTheme.border)

                    Text(esopHealthy
                         ? "✅ ESOP ≥ 8%：招聘成本永久 -15%、月度人才配额 +2、核心流失概率减半、团队士气持续回升！"
                         : (esopDanger
                            ? "⚠️ ESOP < 3%：员工期权池即将耗尽！招聘溢价 +25%、团队士气持续下滑，脉脉吐槽不断！"
                            : "每次招聘与内推都会消耗少量期权池，建议保持在 8% 以上以享受顶尖人才虹吸红利。"))
                        .font(.system(size: 11))
                        .foregroundColor(esopDanger ? TerminalTheme.accentRed : TerminalTheme.textSecondary)

                    HStack(spacing: 8) {
                        Button {
                            confirmESOPAddPct = 0.03
                        } label: {
                            Text("扩容 +3% 期权池")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(TerminalTheme.accentGreen)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }

                        Button {
                            confirmESOPAddPct = 0.05
                        } label: {
                            Text("大方扩容 +5% 期权池")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(TerminalTheme.accentAmber)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }

            GlassCard(accentBorder: TerminalTheme.accentCyan) {
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Image(systemName: "person.2.fill")
                            .foregroundColor(TerminalTheme.accentCyan)
                        Text("全员内部推荐悬赏计划")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        TagPill(text: "累计内推 \(engine.state.totalReferralsHired) 人", color: TerminalTheme.accentCyan)
                    }

                    Text("发动现有员工和传奇科学家的人脉圈跳过市场配额限制，一次性直招 2–5 名涵盖算法、算力、产品的硬核战友，同时团队士气 +5%！（需士气 ≥ 45%，ESOP ≥ 8% 额外多招 1 人）")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)

                    Button {
                        Haptics.success()
                        engine.runEmployeeReferralDrive()
                    } label: {
                        HStack {
                            Image(systemName: "sparkles")
                            Text(engine.state.referralCooldownMonths > 0
                                 ? "内推计划冷却中（剩 \(engine.state.referralCooldownMonths) 月）"
                                 : (engine.state.teamMorale < 45 ? "团队士气不足 (<45%)" : "立即发放内推悬赏直招 2–5 人"))
                                .font(.system(size: 12, weight: .bold))
                            Spacer()
                            Text(Formatters.currency(refCost))
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(canRefer ? .black : TerminalTheme.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(canRefer ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .disabled(!canRefer)
                }
            }
        }
    }

    private func capLegend(_ title: String, _ pct: Double, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Circle().fill(color).frame(width: 7, height: 7)
                Text(title)
                    .font(.system(size: 10))
                    .foregroundColor(TerminalTheme.textSecondary)
            }
            Text(String(format: "%.1f%%", pct * 100))
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(color)
        }
    }
}
