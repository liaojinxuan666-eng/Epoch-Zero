import SwiftUI

struct FundingSheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            TerminalTheme.background.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 16) {
                if let offer = engine.nextFundingOffer() {
                    TagPill(text: "TERM SHEET · 投资意向书", color: TerminalTheme.accentGreen)
                    Text(offer.stage.title)
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(.white)

                    GlassCard {
                        VStack(spacing: 12) {
                            termRow(label: "融资金额（现金到账）", value: Formatters.currency(offer.raiseAmount), color: TerminalTheme.accentGreen)
                            termRow(label: "出让股权比例", value: "\(Int(offer.dilution * 100))%", color: TerminalTheme.accentAmber)
                            termRow(label: "当前 VC 市场热度", value: String(format: "%.2fx", engine.state.vcHypeIndex), color: TerminalTheme.accentCyan)
                            termRow(label: "融资后创始人持股", value: "\(Int(engine.state.founderEquity * (1.0 - offer.dilution) * 100))%", color: .white)
                        }
                    }

                    Spacer()

                    Button {
                        engine.executeFundingRound()
                        dismiss()
                    } label: {
                        Text("签署 Term Sheet · 完成交割")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(TerminalTheme.accentGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Button {
                        dismiss()
                    } label: {
                        Text("暂不融资")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(TerminalTheme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                }
            }
            .padding(20)
        }
        .presentationDetents([.medium])
    }

    private func termRow(label: String, value: String, color: Color) -> some View {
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
}
