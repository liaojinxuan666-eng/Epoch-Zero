import SwiftUI

struct PRMediaSheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab: Int = 0
    @State private var selectedOutlet: InterviewOutlet = .lexPodcast
    @State private var selectedStance: InterviewStance = .humbleEngineering

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        headerBanner
                        Picker("公关模块", selection: $selectedTab) {
                            Text("预热宣发").tag(0)
                            Text("新闻发布会").tag(1)
                            Text("媒体专访").tag(2)
                        }
                        .pickerStyle(.segmented)

                        if selectedTab == 0 {
                            prCampaignSection
                        } else if selectedTab == 1 {
                            pressConferenceSection
                        } else {
                            interviewSection
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("宣发 · 发布会 · 媒体专访")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }

    private var headerBanner: some View {
        let hasViral = engine.state.talents.contains(.viralMarketer)
        return GlassCard(accentBorder: engine.state.nextLaunchHypeBonus > 0 ? TerminalTheme.accentAmber : nil) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "megaphone.fill")
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text("下次模型发布累计热度加成")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("+\(Int(engine.state.nextLaunchHypeBonus * 100))%")
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundColor(engine.state.nextLaunchHypeBonus > 0 ? TerminalTheme.accentGreen : TerminalTheme.textSecondary)
                }
                if hasViral {
                    TagPill(text: "宣发造势鬼才生效：费用 -30% · 热度与热度增幅 +40%", color: TerminalTheme.accentGreen)
                }
                Text("通过神秘盲测、媒体吹风、冷库 Demo 预告与专访造势，可不断叠高下一次正式发布时的用户爆发与 GitHub Stars（最高 +220%）。")
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.textSecondary)
            }
        }
    }

    private var prCampaignSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if engine.state.prCooldownMonths > 0 {
                cooldownBanner("公关宣发冷却中，还需 \(engine.state.prCooldownMonths) 个月")
            }

            ForEach(PRCampaignType.allCases) { campaign in
                prCampaignRow(campaign)
            }
        }
    }

    private func prCampaignRow(_ campaign: PRCampaignType) -> some View {
        let cost = engine.prCampaignCost(for: campaign)
        let hypeMult = engine.state.talents.contains(.viralMarketer) ? 1.40 : 1.0
        let effectiveHype = Int((campaign.hypeBonus * hypeMult * 100).rounded())
        let canRun = engine.state.prCooldownMonths == 0 && engine.state.cash >= cost
        return GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(campaign.rawValue)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: "热度 +\(effectiveHype)%", color: TerminalTheme.accentAmber)
                }
                Text(campaign.summary)
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.textSecondary)
                Button {
                    Haptics.medium()
                    engine.runPRCampaign(campaign)
                } label: {
                    HStack {
                        Text("立即启动宣发")
                            .font(.system(size: 12, weight: .bold))
                        Spacer()
                        Text(Formatters.currency(cost))
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(canRun ? .black : TerminalTheme.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(canRun ? TerminalTheme.accentAmber : TerminalTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 9))
                }
                .disabled(!canRun)
            }
        }
    }

    private var pressConferenceSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if engine.state.prCooldownMonths > 0 {
                cooldownBanner("公关活动冷却中，还需 \(engine.state.prCooldownMonths) 个月")
            }

            ForEach(PressConferenceTopic.allCases) { topic in
                pressConferenceRow(topic)
            }
        }
    }

    private func pressConferenceRow(_ topic: PressConferenceTopic) -> some View {
        let cost = engine.pressConferenceCost(for: topic)
        let vaultMissing = (topic == .vaultTeaser && engine.state.modelVault.isEmpty)
        let canHost = engine.state.prCooldownMonths == 0 && engine.state.cash >= cost && !vaultMissing
        return GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(topic.rawValue)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if topic == .vaultTeaser {
                        TagPill(text: "冷库 \(engine.state.modelVault.count) 款", color: vaultMissing ? TerminalTheme.accentRed : TerminalTheme.accentCyan)
                    }
                }
                Text(topic.summary)
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.textSecondary)
                Button {
                    Haptics.medium()
                    engine.hostStandalonePressConference(topic)
                } label: {
                    HStack {
                        Text(vaultMissing ? "需先在冷库暂存至少 1 款模型" : "召开专题新闻发布会")
                            .font(.system(size: 12, weight: .bold))
                        Spacer()
                        Text(Formatters.currency(cost))
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(canHost ? .black : TerminalTheme.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(canHost ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 9))
                }
                .disabled(!canHost)
            }
        }
    }

    private var interviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if engine.state.interviewCooldownMonths > 0 {
                cooldownBanner("媒体专访冷却中，还需 \(engine.state.interviewCooldownMonths) 个月")
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("1. 选择接受哪家顶级媒体专访")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentCyan)

                    ForEach(InterviewOutlet.allCases) { outlet in
                        Button {
                            selectedOutlet = outlet
                        } label: {
                            HStack {
                                Text(outlet.rawValue)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: selectedOutlet == outlet ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(selectedOutlet == outlet ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
                            }
                            .padding(10)
                            .background(selectedOutlet == outlet ? TerminalTheme.accentCyan.opacity(0.18) : TerminalTheme.background)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                    }
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("主持人尖锐提问")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(TerminalTheme.accentAmber)
                    Text(selectedOutlet.question)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("2. 选择你的公关回应口径")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentPurple)

                    ForEach(InterviewStance.allCases) { stance in
                        Button {
                            selectedStance = stance
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(stance.rawValue)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.leading)
                                Text(stance.summary)
                                    .font(.system(size: 11))
                                    .foregroundColor(TerminalTheme.accentGreen)
                                    .multilineTextAlignment(.leading)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(selectedStance == stance ? TerminalTheme.accentPurple.opacity(0.22) : TerminalTheme.background)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(selectedStance == stance ? TerminalTheme.accentPurple : TerminalTheme.border, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                    }
                }
            }

            Button {
                engine.conductInterview(outlet: selectedOutlet, stance: selectedStance)
                dismiss()
            } label: {
                Text(engine.state.interviewCooldownMonths > 0 ? "专访冷却中" : "录制并全网播出专访（免费）")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(engine.state.interviewCooldownMonths == 0 ? .black : TerminalTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(engine.state.interviewCooldownMonths == 0 ? TerminalTheme.accentGreen : TerminalTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 11))
            }
            .disabled(engine.state.interviewCooldownMonths > 0)
        }
    }

    private func cooldownBanner(_ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "clock.fill")
                .foregroundColor(TerminalTheme.accentAmber)
            Text(text)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(TerminalTheme.accentAmber)
            Spacer()
        }
        .padding(10)
        .background(TerminalTheme.accentAmber.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 9))
    }
}
