import SwiftUI

struct IPOSheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    @State private var selectedExchange: StockExchange = .nasdaq
    @State private var tickerInput: String = ""
    @State private var selectedOfferPct: Double = 0.15

    private let offerOptions: [(label: String, pct: Double)] = [
        ("保守发行 10%", 0.10),
        ("标准发行 15%", 0.15),
        ("大额募资 20%", 0.20)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if engine.state.isPublicCompany {
                            publicCompanyDashboard
                        } else {
                            ipoApplicationView
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle(engine.state.isPublicCompany ? "上市公司市值管理" : "IPO 敲钟上市筹备")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
            .onAppear {
                if tickerInput.isEmpty {
                    let clean = engine.state.companyName
                        .uppercased()
                        .filter { $0.isLetter }
                    tickerInput = String(clean.prefix(4))
                    if tickerInput.isEmpty { tickerInput = "AIX" }
                }
            }
        }
    }

    private var ipoApplicationView: some View {
        VStack(alignment: .leading, spacing: 14) {
            eligibilityCard
            exchangeCard
            tickerAndOfferCard

            let sharkBonus = engine.state.talents.contains(.wallStreetShark) ? 1.22 : 1.0
            let estRaise = engine.state.valuation * selectedExchange.valuationMultiplier * sharkBonus * selectedOfferPct

            GlassCard {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("预计 IPO 募资到账")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Text(Formatters.currency(estRaise))
                            .font(.system(size: 17, weight: .black, design: .monospaced))
                            .foregroundColor(TerminalTheme.accentGreen)
                    }
                    Text("上市后公司股票将在【总览】实时交易，每季度发布财报，并解锁二级增发与股票回购功能。")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
            }

            Button {
                let impact = UINotificationFeedbackGenerator()
                impact.notificationOccurred(.success)
                engine.executeIPO(exchange: selectedExchange, ticker: tickerInput, offerEquityPct: selectedOfferPct)
            } label: {
                HStack {
                    Image(systemName: "bell.and.waves.left.and.right.fill")
                    Text(engine.canGoIPO ? "正式敲钟上市 (IPO)！" : "尚未满足 IPO 挂牌条件")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundColor(engine.canGoIPO ? .black : TerminalTheme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(engine.canGoIPO ? TerminalTheme.accentAmber : TerminalTheme.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!engine.canGoIPO)
        }
    }

    private var eligibilityCard: some View {
        let valOK = engine.state.valuation >= 500_000_000
        let repOK = engine.state.reputation >= 55
        let eqOK = engine.state.founderEquity >= 0.16
        return GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("IPO 挂牌上市硬性门槛")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(TerminalTheme.accentAmber)

                requirementRow("公司估值 ≥ $500M（当前 \(Formatters.currency(engine.state.valuation))）", ok: valOK)
                requirementRow("行业声望 ≥ 55（当前 \(Int(engine.state.reputation))）", ok: repOK)
                requirementRow("创始人持股 ≥ 16%（当前 \(Int(engine.state.founderEquity * 100))%）", ok: eqOK)
            }
        }
    }

    private func requirementRow(_ text: String, ok: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(ok ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
            Text(text)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(ok ? .white : TerminalTheme.textSecondary)
            Spacer()
        }
    }

    private var exchangeCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("1. 选择上市交易所")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)

                ForEach(StockExchange.allCases) { ex in
                    Button {
                        selectedExchange = ex
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(ex.rawValue)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                            Text(ex.summary)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(selectedExchange == ex ? TerminalTheme.accentCyan.opacity(0.2) : TerminalTheme.background)
                        .overlay(
                            RoundedRectangle(cornerRadius: 9)
                                .stroke(selectedExchange == ex ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                }
            }
        }
    }

    private var tickerAndOfferCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("2. 设定股票代码 (Ticker) 与发行比例")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(TerminalTheme.accentPurple)

                TextField("例如：DEEP / ORION / APEX", text: $tickerInput)
                    .textInputAutocapitalization(.characters)
                    .padding(10)
                    .background(TerminalTheme.background)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .foregroundColor(.white)

                HStack(spacing: 8) {
                    ForEach(offerOptions, id: \.label) { opt in
                        Button {
                            selectedOfferPct = opt.pct
                        } label: {
                            Text(opt.label)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(selectedOfferPct == opt.pct ? .black : .white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(selectedOfferPct == opt.pct ? TerminalTheme.accentPurple : TerminalTheme.background)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }
        }
    }

    private var publicCompanyDashboard: some View {
        let up = engine.state.companyLastShareChangePct >= 0
        return VStack(alignment: .leading, spacing: 14) {
            GlassCard {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        TagPill(text: "\(engine.state.ipoExchange.shortCode): \(engine.state.ipoTicker)", color: TerminalTheme.accentAmber)
                        Spacer()
                        Text("已上市")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(TerminalTheme.accentGreen)
                    }

                    HStack(alignment: .firstTextBaseline) {
                        Text(String(format: "$%.2f", engine.state.companySharePrice))
                            .font(.system(size: 28, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                        Text(String(format: "%@%.1f%%", up ? "+" : "", engine.state.companyLastShareChangePct))
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(up ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                        Spacer()
                    }

                    HStack {
                        Text("总市值 \(Formatters.currency(engine.state.valuation))")
                        Spacer()
                        Text("创始人持股 \(Int(engine.state.founderEquity * 100))%")
                    }
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(TerminalTheme.textSecondary)
                }
            }

            if engine.state.ipoActionCooldownMonths > 0 {
                Text("资本运作冷却中，还需 \(engine.state.ipoActionCooldownMonths) 个月")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(TerminalTheme.accentAmber)
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 10) {
                    Text("二级市场资本运作")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)

                    Button {
                        engine.followOnOffering()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("二级市场增发融资 (5% 新股)")
                                    .font(.system(size: 13, weight: .bold))
                                Text("快速套现约 \(Formatters.currency(engine.state.valuation * 0.05))，短线股价回调 -7%")
                                    .font(.system(size: 10))
                                    .opacity(0.85)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right.circle.fill")
                        }
                        .foregroundColor(.black)
                        .padding(12)
                        .background(engine.state.ipoActionCooldownMonths == 0 ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .disabled(engine.state.ipoActionCooldownMonths > 0)

                    HStack(spacing: 10) {
                        buybackButton(amount: 25_000_000, label: "回购 $25M")
                        buybackButton(amount: 100_000_000, label: "回购 $100M")
                    }
                }
            }
        }
    }

    private func buybackButton(amount: Double, label: String) -> some View {
        let canBuy = engine.state.ipoActionCooldownMonths == 0 && engine.state.cash >= amount
        return Button {
            engine.executeStockBuyback(amountUSD: amount)
        } label: {
            Text(label)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(canBuy ? .black : TerminalTheme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(canBuy ? TerminalTheme.accentGreen : TerminalTheme.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: 9))
        }
        .disabled(!canBuy)
    }
}
