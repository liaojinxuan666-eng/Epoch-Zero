import SwiftUI

struct CommercialHubSheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                ScrollView {
                    CommercialHubContentView()
                        .padding(14)
                }
            }
            .navigationTitle("商业化 · B2B 客户与订阅定价")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}

struct CommercialHubContentView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var contractToTerminate: ActiveClientContract? = nil

    var body: some View {
        VStack(spacing: 14) {
            slaStatusCard
            b2bInquiriesSection
            activeContractsSection
            subscriptionPricingCard
        }
        .alert("确认提前终止合作？", isPresented: Binding(
            get: { contractToTerminate != nil },
            set: { if !$0 { contractToTerminate = nil } }
        )) {
            Button("取消", role: .cancel) { contractToTerminate = nil }
            Button("确认解约", role: .destructive) {
                if let c = contractToTerminate {
                    Haptics.warning()
                    engine.terminateClientContract(id: c.id)
                }
                contractToTerminate = nil
            }
        } message: {
            if let c = contractToTerminate {
                Text("提前解约 \(c.companyName) 将释放 \(Int(c.computeLoadK))K 并发负载并停止每月 \(Formatters.currency(c.monthlyFeeUSD)) 收入，同时扣除 3 点行业声望。")
            }
        }
    }

    // MARK: - 1. Live API Service Status Page & SLA Telemetry
    private var slaStatusCard: some View {
        let sla = engine.state.liveSLAStatus
        let statusColor: Color = {
            switch sla.level {
            case .operational: return TerminalTheme.accentGreen
            case .degraded: return TerminalTheme.accentAmber
            case .outage: return TerminalTheme.accentRed
            }
        }()
        let loadPct = min(1.0, max(0.0, sla.loadRatio))

        return GlassCard(accentBorder: statusColor) {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 9, height: 9)
                    Text("线上服务 Status Page · 实时 SLA")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: sla.level.rawValue, color: statusColor)
                }

                HStack {
                    slaMetric("可用率 SLA", String(format: "%.2f%%", sla.uptimePct), statusColor)
                    Spacer()
                    slaMetric("P95 延迟", "\(sla.latencyMs) ms", sla.latencyMs < 300 ? TerminalTheme.accentCyan : TerminalTheme.accentAmber)
                    Spacer()
                    slaMetric(
                        "推理并发负载",
                        "\(Int(engine.state.totalActiveInferenceDemandK))/\(Int(engine.state.effectiveInferenceCapacityK))K",
                        sla.loadRatio > 1.0 ? TerminalTheme.accentRed : TerminalTheme.accentGreen
                    )
                }

                ProgressView(value: loadPct)
                    .tint(statusColor)

                if engine.state.emergencyScaleOutMonths > 0 {
                    Text("⚡ 应急多云弹性推理节点运行中（吞吐上限 +55%，剩 \(engine.state.emergencyScaleOutMonths) 个月）")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(TerminalTheme.accentCyan)
                } else if sla.loadRatio >= 0.85 || sla.level != .operational {
                    Button {
                        Haptics.medium()
                        engine.triggerEmergencyScaleOut()
                    } label: {
                        HStack {
                            Image(systemName: "bolt.horizontal.circle.fill")
                            Text("启动应急多云弹性扩容（吞吐 +55% · 3个月）")
                                .font(.system(size: 11, weight: .bold))
                            Spacer()
                            Text("$180K")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(.black)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(TerminalTheme.accentAmber)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }

    private func slaMetric(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(TerminalTheme.textSecondary)
            Text(value)
                .font(.system(size: 13, weight: .black, design: .monospaced))
                .foregroundColor(color)
        }
    }

    // MARK: - 2. Inbound B2B Client Model Licensing Inquiries
    private var b2bInquiriesSection: some View {
        GlassCard(accentBorder: engine.state.pendingClientInquiries.isEmpty ? nil : TerminalTheme.accentGreen) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "envelope.badge.fill")
                        .foregroundColor(TerminalTheme.accentGreen)
                    Text("外部企业模型接入邀约")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(
                        text: "待审批 \(engine.state.pendingClientInquiries.count)",
                        color: engine.state.pendingClientInquiries.isEmpty ? TerminalTheme.textSecondary : TerminalTheme.accentGreen
                    )
                }

                if engine.state.pendingClientInquiries.isEmpty {
                    Text(engine.state.releasedModels.isEmpty
                         ? "尚未发布任何模型。正式发布首款模型后，Notion、Cursor、Apple、华尔街投行等外部公司会主动发来接入报价！"
                         : "暂无新的企业合作邀约。提升模型 Elo、安全对齐度或推出多模态/垂直赛道模型，将吸引更多全球巨头主动登门采购！")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)
                } else {
                    ForEach(engine.state.pendingClientInquiries) { inq in
                        inquiryRow(inq)
                    }
                }
            }
        }
    }

    private func inquiryRow(_ inq: ModelClientInquiry) -> some View {
        let counterChance = Int((engine.b2bCounterOfferChance(for: inq) * 100).rounded())
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: inq.icon)
                    .foregroundColor(TerminalTheme.accentCyan)
                    .font(.system(size: 16))
                    .frame(width: 30, height: 30)
                    .background(TerminalTheme.accentCyan.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 5) {
                        Text(inq.companyName)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        TagPill(text: inq.industry, color: TerminalTheme.accentPurple)
                    }
                    Text("拟接入：\(inq.requestedModelName) · \(inq.useCaseTitle)")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(TerminalTheme.accentCyan)
                        .lineLimit(1)
                }
                Spacer()
                TagPill(text: "剩 \(inq.expiresInMonths) 月", color: TerminalTheme.accentAmber)
            }

            Text("“\(inq.pitchText)”")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.88))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                TagPill(text: "预付 \(Formatters.currency(inq.upfrontFeeUSD))", color: TerminalTheme.accentAmber)
                TagPill(text: "月费 \(Formatters.currency(inq.monthlyFeeUSD))", color: TerminalTheme.accentGreen)
                TagPill(text: "\(inq.contractMonths)个月 · 负载 \(Int(inq.computeLoadK))K", color: TerminalTheme.textSecondary)
            }

            HStack(spacing: 6) {
                Button {
                    Haptics.success()
                    engine.acceptClientInquiry(inq, counterOfferHigherPrice: false)
                } label: {
                    Text("标准签约")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(TerminalTheme.accentGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                Button {
                    Haptics.medium()
                    engine.acceptClientInquiry(inq, counterOfferHigherPrice: true)
                } label: {
                    Text("抬价+35% (\(counterChance)%)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(TerminalTheme.accentAmber)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                Button {
                    Haptics.light()
                    engine.declineClientInquiry(inq)
                } label: {
                    Text("婉拒")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(TerminalTheme.textSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(TerminalTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding(11)
        .background(TerminalTheme.background)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(TerminalTheme.accentGreen.opacity(0.35), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - 3. Active Enterprise Client Contracts
    private var activeContractsSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "building.2.fill")
                        .foregroundColor(TerminalTheme.accentCyan)
                    Text("正在服务的企业大客户 (\(engine.state.activeClientContracts.count))")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(Formatters.currency(engine.state.monthlyB2BLicensingRevenue))/月")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentGreen)
                }

                if engine.state.activeClientContracts.isEmpty {
                    Text("尚未签下外部企业模型授权合同。保持模型领先与高安全对齐，大客户就会主动找上门！")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                } else {
                    ForEach(engine.state.activeClientContracts) { c in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Image(systemName: c.icon)
                                    .foregroundColor(TerminalTheme.accentCyan)
                                Text(c.companyName)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                                if c.renewalCount > 0 {
                                    TagPill(text: "续约 x\(c.renewalCount)", color: TerminalTheme.accentPurple)
                                }
                                Spacer()
                                Text("\(Formatters.currency(c.monthlyFeeUSD))/月")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentGreen)
                            }

                            HStack {
                                Text("\(c.modelName) · 剩 \(c.monthsRemaining)/\(c.totalMonths) 月 · 负载 \(Int(c.computeLoadK))K")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(TerminalTheme.textSecondary)
                                Spacer()
                                Button {
                                    contractToTerminate = c
                                } label: {
                                    Text("解约")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(TerminalTheme.accentRed)
                                }
                            }

                            HStack(spacing: 6) {
                                Text("SLA 满意度 \(Int(c.satisfaction))%")
                                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                    .foregroundColor(c.satisfaction >= 70 ? TerminalTheme.accentGreen : (c.satisfaction >= 50 ? TerminalTheme.accentAmber : TerminalTheme.accentRed))
                                ProgressView(value: c.satisfaction / 100.0)
                                    .tint(c.satisfaction >= 70 ? TerminalTheme.accentGreen : (c.satisfaction >= 50 ? TerminalTheme.accentAmber : TerminalTheme.accentRed))
                            }
                        }
                        .padding(10)
                        .background(TerminalTheme.background)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                }
            }
        }
    }

    // MARK: - 4. Consumer Subscription Pricing Console (Free / Plus $8-$40 / Pro $60-$300)
    private var subscriptionPricingCard: some View {
        let sub = engine.state.subscription
        return GlassCard(accentBorder: TerminalTheme.accentAmber) {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Image(systemName: "person.crop.circle.badge.checkmark")
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text("C 端消费级会员订阅定价")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: "MRR \(Formatters.currency(sub.lastMonthlySubRevenue))", color: TerminalTheme.accentGreen)
                }

                // Live Subscriber Telemetry
                HStack(spacing: 8) {
                    subStatBox("免费用户", String(format: "%.1fK", sub.freeActiveUsersK), TerminalTheme.textSecondary)
                    subStatBox("Plus 付费", String(format: "%.1fK", sub.paidPlusUsersK), TerminalTheme.accentCyan)
                    subStatBox("Pro 旗舰", String(format: "%.2fK", sub.paidProUsersK), TerminalTheme.accentPurple)
                    subStatBox(
                        "订阅净利",
                        Formatters.currency(sub.netMonthlyProfit),
                        sub.netMonthlyProfit >= 0 ? TerminalTheme.accentGreen : TerminalTheme.accentRed
                    )
                }

                Divider().background(TerminalTheme.border)

                // Free Tier Toggle
                Toggle(isOn: Binding(
                    get: { engine.state.subscription.freeTierEnabled },
                    set: {
                        Haptics.light()
                        engine.setFreeTierEnabled($0)
                    }
                )) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("开放免费体验层 (Free Tier)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Text("开启可提升 +32% 付费转化漏斗与全网声望，但会持续消耗推理电费")
                            .font(.system(size: 10))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                }
                .tint(TerminalTheme.accentGreen)

                // Plus Tier Monthly Price Selector
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Plus 标准会员月费")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        TagPill(text: "$\(sub.plusMonthlyPriceUSD)/月 · \(sub.plusPositioningLabel)", color: TerminalTheme.accentCyan)
                    }
                    HStack(spacing: 6) {
                        ForEach(SubscriptionPricingConfig.plusPriceOptions, id: \.self) { price in
                            let selected = sub.plusMonthlyPriceUSD == price
                            Button {
                                Haptics.light()
                                engine.setPlusSubscriptionPrice(price)
                            } label: {
                                Text("$\(price)")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(selected ? .black : .white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(selected ? TerminalTheme.accentCyan : TerminalTheme.background)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }

                // Pro Tier Monthly Price Selector
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Pro 旗舰重度会员月费（需 Elo ≥1020）")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        TagPill(
                            text: sub.proMonthlyPriceUSD == 0 ? "已关闭" : "$\(sub.proMonthlyPriceUSD)/月 · \(sub.proPositioningLabel)",
                            color: TerminalTheme.accentPurple
                        )
                    }
                    HStack(spacing: 6) {
                        ForEach(SubscriptionPricingConfig.proPriceOptions, id: \.self) { price in
                            let selected = sub.proMonthlyPriceUSD == price
                            Button {
                                Haptics.light()
                                engine.setProSubscriptionPrice(price)
                            } label: {
                                Text(price == 0 ? "关闭" : "$\(price)")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(selected ? .black : .white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(selected ? TerminalTheme.accentPurple : TerminalTheme.background)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }
        }
    }

    private func subStatBox(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(size: 9))
                .foregroundColor(TerminalTheme.textSecondary)
            Text(value)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(TerminalTheme.background)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
