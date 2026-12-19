import SwiftUI

struct NegotiationSheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    @State private var selectedPartner: NegotiationPartner? = nil
    @State private var patience: Int = 100
    @State private var round: Int = 1
    @State private var dialogueLog: [String] = []

    // Funding negotiation numbers
    @State private var proposedRaise: Double = 5_000_000
    @State private var proposedDilution: Double = 0.14
    @State private var proposedCloudUnits: Double = 0

    // Business negotiation numbers
    @State private var proposedDiscount: Double = 0.10
    @State private var proposedEnterpriseMonthly: Double = 180_000

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if let partner = selectedPartner {
                            activeNegotiationView(partner: partner)
                        } else {
                            partnerSelectionView
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("商业与融资谈判桌")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }

    private var partnerSelectionView: some View {
        VStack(alignment: .leading, spacing: 12) {
            if engine.state.negotiationCooldownMonths > 0 {
                GlassCard {
                    HStack(spacing: 8) {
                        Image(systemName: "clock.badge.exclamationmark")
                            .foregroundColor(TerminalTheme.accentAmber)
                        Text("谈判团队正在休整中，还需冷却 \(engine.state.negotiationCooldownMonths) 个月才能开启下一场谈判。")
                            .font(.system(size: 13))
                            .foregroundColor(TerminalTheme.accentAmber)
                    }
                }
            }

            Text("选择谈判对象")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)

            ForEach(NegotiationPartner.allCases) { partner in
                let fundingLocked: Bool = {
                    if !partner.isFunding { return false }
                    guard let offer = engine.nextFundingOffer() else { return true }
                    return !offer.eligible
                }()
                let disabled = engine.state.negotiationCooldownMonths > 0 || fundingLocked

                Button {
                    beginNegotiation(with: partner)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(partner.rawValue)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(disabled ? TerminalTheme.textSecondary : .white)
                            Spacer()
                            TagPill(
                                text: partner.isFunding ? "股权融资" : "商务合作",
                                color: partner.isFunding ? TerminalTheme.accentGreen : TerminalTheme.accentCyan
                            )
                        }
                        Text(partner.subtitle)
                            .font(.system(size: 12))
                            .foregroundColor(TerminalTheme.textSecondary)
                            .multilineTextAlignment(.leading)

                        if fundingLocked, let offer = engine.nextFundingOffer() {
                            Text("需要声望 ≥ \(Int(offer.stage.minReputation)) 方可开启 \(offer.stage.title) 谈判")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(TerminalTheme.accentAmber)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(13)
                    .background(TerminalTheme.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(disabled ? TerminalTheme.border : TerminalTheme.accentCyan.opacity(0.45), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(disabled)
            }
        }
    }

    private func beginNegotiation(with partner: NegotiationPartner) {
        selectedPartner = partner
        round = 1
        patience = partner == .sovereignFund ? 115 : 100
        if engine.state.talents.contains(.visionaryPitcher) || engine.state.background == .serialFounder {
            patience += 15
        }

        if partner.isFunding, let offer = engine.nextFundingOffer() {
            var baseRaise = offer.raiseAmount
            var baseDil = offer.dilution
            var cloud: Double = 0

            switch partner {
            case .tierOneVC:
                baseRaise *= 1.05
            case .cloudGiant:
                baseRaise *= 0.90
                cloud = max(40, Double(offer.stage.rawValue) * 120)
            case .sovereignFund:
                baseRaise *= 1.35
                baseDil += 0.02
            default:
                break
            }

            proposedRaise = baseRaise
            proposedDilution = baseDil
            proposedCloudUnits = cloud
            dialogueLog = ["\(partner.rawValue) 递出了初始 Term Sheet：出资 \(Formatters.currency(baseRaise))，要求 \(String(format: "%.1f%%", baseDil * 100)) 股权\(cloud > 0 ? "，并附赠 \(Int(cloud))U 免费云算力" : "")。"]
        } else if partner == .nvidiaSupply {
            proposedDiscount = min(0.25, max(0.08, engine.state.gpuNegotiatedDiscount + 0.06))
            dialogueLog = ["NVIDIA 大客户总监表示：鉴于贵司的集群规划，我们可以先给出 \(Int(proposedDiscount * 100))% 的 GPU 采购折扣。"]
        } else {
            let eloScale = max(1.0, Double(max(0, engine.state.bestPlayerElo - 800)) / 120.0)
            proposedEnterpriseMonthly = 95_000 * eloScale * max(1.0, engine.state.vcHypeIndex * 0.7)
            dialogueLog = ["世界 500 强 CIO 提出初步报价：愿以 \(Formatters.currency(proposedEnterpriseMonthly))/月 采购贵司私有化模型部署服务。"]
        }
    }

    private func activeNegotiationView(partner: NegotiationPartner) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(partner.rawValue)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        TagPill(text: "第 \(round) / 3 轮", color: TerminalTheme.accentCyan)
                    }

                    HStack {
                        Text("对方耐心值")
                            .font(.system(size: 12))
                            .foregroundColor(TerminalTheme.textSecondary)
                        Spacer()
                        Text("\(max(0, patience))%")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(patience > 40 ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                    }
                    ProgressView(value: min(1.0, max(0.0, Double(patience) / 100.0)))
                        .tint(patience > 40 ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                }
            }

            // Current Offer Card
            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("当前桌面条款")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentAmber)

                    if partner.isFunding {
                        termLine("融资金额", Formatters.currency(proposedRaise), TerminalTheme.accentGreen)
                        termLine("出让股权", String(format: "%.1f%%", proposedDilution * 100), TerminalTheme.accentAmber)
                        if proposedCloudUnits > 0 {
                            termLine("附赠免费云算力", "+\(Int(proposedCloudUnits)) U/月", TerminalTheme.accentPurple)
                        }
                    } else if partner == .nvidiaSupply {
                        termLine("GPU 永久采购折扣", "\(Int(proposedDiscount * 100))% OFF", TerminalTheme.accentCyan)
                    } else {
                        termLine("企业大单月收入", "\(Formatters.currency(proposedEnterpriseMonthly))/月", TerminalTheme.accentGreen)
                    }
                }
            }

            // Dialogue Log
            GlassCard {
                VStack(alignment: .leading, spacing: 6) {
                    Text("谈判记录")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(TerminalTheme.textSecondary)
                    ForEach(dialogueLog.indices, id: \.self) { idx in
                        Text("• \(dialogueLog[idx])")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
            }

            // Negotiation Moves
            if round <= 3 && patience > 0 {
                VStack(spacing: 10) {
                    if partner.isFunding {
                        moveButton(title: "强硬拉高估值（金额 +18%，消耗较多耐心）", color: TerminalTheme.accentAmber) {
                            negotiateStep(partner: partner, tactic: .pushRaise)
                        }
                        moveButton(title: "压低股权稀释（稀释 -2.5%，消耗中等耐心）", color: TerminalTheme.accentPurple) {
                            negotiateStep(partner: partner, tactic: .cutDilution)
                        }
                    } else {
                        moveButton(title: "展示 Arena 实力强硬加码（条款 +22%，高风险）", color: TerminalTheme.accentAmber) {
                            negotiateStep(partner: partner, tactic: .pushRaise)
                        }
                        moveButton(title: "以长期生态绑定换取让步（条款 +12%，稳健）", color: TerminalTheme.accentPurple) {
                            negotiateStep(partner: partner, tactic: .cutDilution)
                        }
                    }

                    Button {
                        acceptDeal(partner: partner)
                    } label: {
                        Text("接受当前条款 · 立刻签字成交")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(TerminalTheme.accentGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            } else {
                Button {
                    if patience > 0 {
                        acceptDeal(partner: partner)
                    } else {
                        engine.recordNegotiationWalkout(partner: partner)
                        dismiss()
                    }
                } label: {
                    Text(patience > 0 ? "最终轮结束 · 签字成交" : "对方拂袖离场 · 结束谈判")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(patience > 0 ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private enum Tactic { case pushRaise, cutDilution }

    private func negotiateStep(partner: NegotiationPartner, tactic: Tactic) {
        let pitcherBonus = engine.state.talents.contains(.visionaryPitcher) ? 0.15 : 0.0
        let successChance = (tactic == .pushRaise ? 0.58 : 0.68) + pitcherBonus + (engine.state.reputation / 400.0)
        let patienceDrop = tactic == .pushRaise ? Int.random(in: 28...44) : Int.random(in: 18...32)

        patience -= patienceDrop
        round += 1

        if patience <= 0 {
            dialogueLog.append("对方认为你的要价脱离现实，直接合上文件夹宣布中止谈判！")
            return
        }

        if Double.random(in: 0...1) <= successChance {
            if partner.isFunding {
                if tactic == .pushRaise {
                    proposedRaise *= 1.18
                    dialogueLog.append("你的技术愿景打动了合伙人！融资金额提高至 \(Formatters.currency(proposedRaise))。")
                } else {
                    proposedDilution = max(0.05, proposedDilution - 0.025)
                    dialogueLog.append("对方同意让步，股权稀释降至 \(String(format: "%.1f%%", proposedDilution * 100))。")
                }
            } else if partner == .nvidiaSupply {
                proposedDiscount = min(0.35, proposedDiscount + (tactic == .pushRaise ? 0.07 : 0.04))
                dialogueLog.append("NVIDIA 渠道同意追加让利，新折扣达到 \(Int(proposedDiscount * 100))% OFF！")
            } else {
                proposedEnterpriseMonthly *= (tactic == .pushRaise ? 1.22 : 1.12)
                dialogueLog.append("客户 CIO 认可你的安全与性能指标，月度合约报价提至 \(Formatters.currency(proposedEnterpriseMonthly))。")
            }
        } else {
            dialogueLog.append("对方寸步不让，维持原报价，并提醒你不要浪费彼此时间。")
        }
    }

    private func acceptDeal(partner: NegotiationPartner) {
        if partner.isFunding, let offer = engine.nextFundingOffer() {
            engine.applyFundingNegotiation(
                partner: partner,
                stage: offer.stage,
                agreedRaise: proposedRaise,
                agreedDilution: proposedDilution,
                bonusCloudUnits: proposedCloudUnits
            )
        } else if partner == .nvidiaSupply {
            engine.applyBusinessNegotiation(partner: partner, discount: proposedDiscount, monthlyEnterpriseDeal: 0)
        } else {
            engine.applyBusinessNegotiation(partner: partner, discount: 0, monthlyEnterpriseDeal: proposedEnterpriseMonthly)
        }
        dismiss()
    }

    private func termLine(_ label: String, _ value: String, _ color: Color) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(TerminalTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .foregroundColor(color)
        }
    }

    private func moveButton(title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(color.opacity(0.14))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(color.opacity(0.5), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}
