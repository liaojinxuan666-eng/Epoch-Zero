import SwiftUI

struct ReleaseModelSheet: View {
    @EnvironmentObject var engine: GameEngine
    let job: ActiveTrainingJob

    @State private var step: Int = 0
    @State private var selectedLicense: ReleaseLicense = .openSourceApache
    @State private var selectedPricing: PricingTier = .balanced
    @State private var selectedScale: ConferenceScale = .siliconValleyKeynote
    @State private var selectedDemo: ConferenceDemoStyle = .liveCoding
    @State private var selectedQAIndex: Int = 0

    private let qaOptions: [(answer: String, detail: String, repDelta: Double, hypeDelta: Double)] = [
        ("“我们的目标不是追赶 OpenAI，而是让人类提前抵达 AGI。”", "气场拉满 · VC 热度 +0.08，声望 +4", 4, 0.08),
        ("“我们公布完整评测与架构细节，欢迎全球同行复现检验。”", "极客最爱 · 声望 +7，稳健赢得学术口碑", 7, 0.02),
        ("“同等智能下，我们的推理成本只有对手的五分之一！”", "主打性价比 · 热度 +0.05，吸引大批企业客户", 5, 0.05)
    ]

    var body: some View {
        ZStack {
            TerminalTheme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        TagPill(text: step == 0 ? "步骤 1/2 · 开源与商业路线" : "步骤 2/2 · 全球新闻发布会", color: TerminalTheme.accentGreen)
                        Spacer()
                        Text("\(job.name) · \(job.scale.rawValue)")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(TerminalTheme.accentCyan)
                    }

                    if step == 0 {
                        licenseStep
                    } else {
                        pressConferenceStep
                    }
                }
                .padding(18)
            }
        }
    }

    private var licenseStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("预训练收敛完成！")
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
                withAnimation { step = 1 }
            } label: {
                Text("下一步 · 筹备全球新闻发布会")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(TerminalTheme.accentCyan)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var pressConferenceStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("全球新闻发布会策划")
                .font(.system(size: 21, weight: .black))
                .foregroundColor(.white)

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("1. 选择发布会规格")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentCyan)

                    ForEach(ConferenceScale.allCases) { scale in
                        let affordable = engine.state.cash >= scale.costUSD
                        Button {
                            if affordable { selectedScale = scale }
                        } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(scale.rawValue)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(affordable ? .white : TerminalTheme.textSecondary)
                                    Spacer()
                                    Text(scale.costUSD == 0 ? "免费" : Formatters.currency(scale.costUSD))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .foregroundColor(affordable ? TerminalTheme.accentAmber : TerminalTheme.accentRed)
                                }
                                Text(scale.summary)
                                    .font(.system(size: 11))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(selectedScale == scale ? TerminalTheme.accentCyan.opacity(0.2) : TerminalTheme.background)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(selectedScale == scale ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                        .disabled(!affordable)
                    }
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("2. 现场核心 Demo 秀")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentPurple)

                    ForEach(ConferenceDemoStyle.allCases) { demo in
                        Button {
                            selectedDemo = demo
                        } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(demo.rawValue)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                                Text(demo.summary)
                                    .font(.system(size: 11))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(selectedDemo == demo ? TerminalTheme.accentPurple.opacity(0.22) : TerminalTheme.background)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(selectedDemo == demo ? TerminalTheme.accentPurple : TerminalTheme.border, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                    }
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("3. 记者提问：你们如何定义这款模型的行业意义？")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentAmber)

                    ForEach(qaOptions.indices, id: \.self) { idx in
                        let item = qaOptions[idx]
                        Button {
                            selectedQAIndex = idx
                        } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.answer)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.leading)
                                Text(item.detail)
                                    .font(.system(size: 11))
                                    .foregroundColor(TerminalTheme.accentGreen)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(selectedQAIndex == idx ? TerminalTheme.accentAmber.opacity(0.18) : TerminalTheme.background)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(selectedQAIndex == idx ? TerminalTheme.accentAmber : TerminalTheme.border, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                    }
                }
            }

            HStack(spacing: 10) {
                Button {
                    withAnimation { step = 0 }
                } label: {
                    Text("返回修改")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 96)
                        .padding(.vertical, 14)
                        .background(TerminalTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Button {
                    let impact = UINotificationFeedbackGenerator()
                    impact.notificationOccurred(.success)
                    let qa = qaOptions[selectedQAIndex]
                    _ = engine.releasePendingModelWithPressConference(
                        license: selectedLicense,
                        pricing: selectedPricing,
                        conferenceScale: selectedScale,
                        demoStyle: selectedDemo,
                        qaBonusReputation: qa.repDelta,
                        qaBonusHype: qa.hypeDelta
                    )
                } label: {
                    Text("登台发布！")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(TerminalTheme.accentGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
}
