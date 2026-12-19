import SwiftUI

struct ReleaseModelSheet: View {
    @EnvironmentObject var engine: GameEngine
    let job: ActiveTrainingJob

    @State private var selectedLicense: ReleaseLicense = .openSourceApache
    @State private var selectedPricing: PricingTier = .balanced

    var body: some View {
        ZStack {
            TerminalTheme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    TagPill(text: "预训练收敛完成 · 准备发布", color: TerminalTheme.accentGreen)
                    Text("\(job.name) (\(job.scale.rawValue))")
                        .font(.system(size: 22, weight: .black))
                        .foregroundColor(.white)
                    Text("架构：\(job.architecture.rawValue) · 最终 Loss：\(String(format: "%.2f", job.currentLoss))")
                        .font(.system(size: 13, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)

                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("决定开源还是闭源路线")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(TerminalTheme.accentCyan)

                            ForEach(ReleaseLicense.allCases) { lic in
                                Button {
                                    selectedLicense = lic
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(lic.rawValue)
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(.white)
                                        Text(lic.description)
                                            .font(.system(size: 12))
                                            .foregroundColor(TerminalTheme.textSecondary)
                                            .multilineTextAlignment(.leading)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(11)
                                    .background(selectedLicense == lic ? TerminalTheme.accentCyan.opacity(0.2) : TerminalTheme.background)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(selectedLicense == lic ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                        }
                    }

                    if selectedLicense == .closedAPI {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("闭源 API 与订阅定价策略")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(TerminalTheme.accentAmber)
                                ForEach(PricingTier.allCases) { tier in
                                    Button {
                                        selectedPricing = tier
                                    } label: {
                                        HStack {
                                            Text(tier.rawValue)
                                                .font(.system(size: 13, weight: .semibold))
                                                .foregroundColor(.white)
                                            Spacer()
                                            Image(systemName: selectedPricing == tier ? "checkmark.circle.fill" : "circle")
                                                .foregroundColor(selectedPricing == tier ? TerminalTheme.accentAmber : TerminalTheme.textSecondary)
                                        }
                                        .padding(10)
                                        .background(selectedPricing == tier ? TerminalTheme.accentAmber.opacity(0.18) : TerminalTheme.background)
                                        .clipShape(RoundedRectangle(cornerRadius: 9))
                                    }
                                }
                            }
                        }
                    }

                    Button {
                        let impact = UINotificationFeedbackGenerator()
                        impact.notificationOccurred(.success)
                        engine.releasePendingModel(license: selectedLicense, pricing: selectedPricing)
                    } label: {
                        Text("正式召开全球发布会")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(TerminalTheme.accentGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.top, 6)
                }
                .padding(18)
            }
        }
    }
}
