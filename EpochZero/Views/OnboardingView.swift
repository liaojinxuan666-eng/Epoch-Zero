import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var engine: GameEngine

    @State private var step: Int = 0
    @State private var era: StartEra = .preTransformer2017
    @State private var companyName: String = "DeepHorizon AI"
    @State private var founderName: String = "Lin"
    @State private var origin: FounderOrigin = .china
    @State private var background: FounderBackground = .bigTechResearcher
    @State private var hq: HQLocation = .siliconValley
    @State private var focus: CompanyFocus = .generalAGI
    @State private var selectedTalents: Set<FounderTalent> = [.archIntuition, .computeAlchemist]
    @State private var talentLimit: Int = 2
    @State private var startingTeamMultiplier: Int = 1
    @State private var customStartingCash: Double = 900_000

    private let randomCompanyNames = [
        "DeepHorizon AI", "TensorCraft", "Singularity Labs",
        "Vortex Intelligence", "OpenMind Labs", "Aether Compute", "NeuralForge"
    ]

    private let cashPresets: [(label: String, amount: Double)] = [
        ("车库 $200K", 200_000),
        ("天使 $1M", 1_000_000),
        ("明星 $5M", 5_000_000),
        ("财阀 $20M", 20_000_000),
        ("沙盒 $100M", 100_000_000)
    ]

    private let talentSlotPresets: [(label: String, count: Int)] = [
        ("硬核 1", 1),
        ("标准 2", 2),
        ("进阶 3", 3),
        ("天选 4", 4),
        ("爽局 6", 6)
    ]

    private let teamPresets: [(label: String, mult: Int)] = [
        ("极客小队 (1x)", 1),
        ("明星班底 (2x)", 2),
        ("豪门实验室 (4x)", 4)
    ]

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    TagPill(text: era.rawValue, color: TerminalTheme.accentCyan)
                    Spacer()
                    Text("步骤 \(step + 1) / 3")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
                Text("EPOCH ZERO // 奇点纪元")
                    .font(.system(size: 24, weight: .black, design: .monospaced))
                    .foregroundColor(.white)
                Text("真实 2017–2026 历史 + 2027+ 未来推演 · 高自由度 AI 创业模拟")
                    .font(.system(size: 13))
                    .foregroundColor(TerminalTheme.textSecondary)
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 12)

            ScrollView {
                VStack(spacing: 14) {
                    if step == 0 {
                        identityStep
                    } else if step == 1 {
                        locationStep
                    } else {
                        talentStep
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }

            HStack(spacing: 12) {
                if step > 0 {
                    Button {
                        withAnimation { step -= 1 }
                    } label: {
                        Text("上一步")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(TerminalTheme.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }

                let readyToLaunch = selectedTalents.count == talentLimit
                Button {
                    if step < 2 {
                        withAnimation { step += 1 }
                    } else {
                        let impact = UIImpactFeedbackGenerator(style: .heavy)
                        impact.impactOccurred()
                        engine.startNewGame(
                            era: era,
                            companyName: companyName,
                            founderName: founderName,
                            origin: origin,
                            background: background,
                            hq: hq,
                            focus: focus,
                            talents: Array(selectedTalents),
                            customStartingCash: customStartingCash,
                            startingTeamMultiplier: startingTeamMultiplier
                        )
                    }
                } label: {
                    Text(step < 2 ? "下一步" : "\(era.startYear)年\(era.startMonth)月 · 创立公司")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(step == 2 && !readyToLaunch ? Color.gray : TerminalTheme.accentCyan)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .disabled(step == 2 && !readyToLaunch)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(TerminalTheme.surface)
        }
    }

    private var identityStep: some View {
        VStack(spacing: 14) {
            eraCard
            startingResourcesCard
            namingCard
            originCard
            backgroundCard
        }
    }

    private var eraCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("选择开局历史节点")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(TerminalTheme.accentAmber)
                ForEach(StartEra.allCases) { item in
                    Button {
                        era = item
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.rawValue)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                            Text(item.summary)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                                .multilineTextAlignment(.leading)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(era == item ? TerminalTheme.accentAmber.opacity(0.18) : TerminalTheme.background)
                        .overlay(
                            RoundedRectangle(cornerRadius: 9)
                                .stroke(era == item ? TerminalTheme.accentAmber : TerminalTheme.border, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                }
            }
        }
    }

    private var startingResourcesCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("初始启动资金（自由定制难度）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(TerminalTheme.accentGreen)
                    Spacer()
                    Text(Formatters.currency(customStartingCash))
                        .font(.system(size: 15, weight: .black, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentGreen)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(cashPresets, id: \.label) { preset in
                            Button {
                                customStartingCash = preset.amount
                            } label: {
                                Text(preset.label)
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(customStartingCash == preset.amount ? .black : .white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .background(customStartingCash == preset.amount ? TerminalTheme.accentGreen : TerminalTheme.background)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }

                Divider().background(TerminalTheme.border)

                Text("初始研发团队规模")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)

                HStack(spacing: 8) {
                    ForEach(teamPresets, id: \.label) { preset in
                        Button {
                            startingTeamMultiplier = preset.mult
                        } label: {
                            Text(preset.label)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(startingTeamMultiplier == preset.mult ? .black : .white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(startingTeamMultiplier == preset.mult ? TerminalTheme.accentCyan : TerminalTheme.background)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }
        }
    }

    private var namingCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("公司与创始人命名")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)

                HStack {
                    TextField("公司名称", text: $companyName)
                        .padding(10)
                        .background(TerminalTheme.background)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .foregroundColor(.white)

                    Button {
                        companyName = randomCompanyNames.randomElement() ?? "Apex AI"
                    } label: {
                        Image(systemName: "dice.fill")
                            .foregroundColor(TerminalTheme.accentCyan)
                            .padding(10)
                            .background(TerminalTheme.background)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }

                TextField("创始人代号 / 姓名", text: $founderName)
                    .padding(10)
                    .background(TerminalTheme.background)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .foregroundColor(.white)
            }
        }
    }

    private var originCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("主角出身地（影响语料与初始人脉）")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(FounderOrigin.allCases) { item in
                        Button {
                            origin = item
                        } label: {
                            HStack {
                                Text(item.flag)
                                Text(item.rawValue)
                                    .font(.system(size: 13, weight: .semibold))
                                Spacer()
                            }
                            .foregroundColor(.white)
                            .padding(10)
                            .background(origin == item ? TerminalTheme.accentCyan.opacity(0.22) : TerminalTheme.background)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(origin == item ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }

                Text(origin.bonusSummary)
                    .font(.system(size: 12))
                    .foregroundColor(TerminalTheme.accentGreen)
            }
        }
    }

    private var backgroundCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("过往履历（决定初始声望与被动特长）")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(TerminalTheme.accentCyan)

                ForEach(FounderBackground.allCases) { bg in
                    Button {
                        background = bg
                        customStartingCash = bg.startingCash
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Image(systemName: bg.icon)
                                    .foregroundColor(TerminalTheme.accentCyan)
                                Text(bg.rawValue)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("默认 \(Formatters.currency(bg.startingCash))")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                            Text(bg.summary)
                                .font(.system(size: 12))
                                .foregroundColor(TerminalTheme.textSecondary)
                                .multilineTextAlignment(.leading)
                        }
                        .padding(11)
                        .background(background == bg ? TerminalTheme.accentCyan.opacity(0.18) : TerminalTheme.background)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(background == bg ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
    }

    private var locationStep: some View {
        VStack(spacing: 14) {
            GlassCard {
                VStack(alignment: .leading, spacing: 10) {
                    Text("选择公司总部（可与出身地不同）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(TerminalTheme.accentCyan)

                    ForEach(HQLocation.allCases) { loc in
                        Button {
                            hq = loc
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(loc.rawValue)
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(.white)
                                    Spacer()
                                    TagPill(text: String(format: "薪资 %.2fx", loc.salaryMultiplier), color: loc.salaryMultiplier > 1.2 ? TerminalTheme.accentAmber : TerminalTheme.accentGreen)
                                    TagPill(text: String(format: "VC %.2fx", loc.vcMultiplier), color: TerminalTheme.accentPurple)
                                }
                                Text(loc.summary)
                                    .font(.system(size: 12))
                                    .foregroundColor(TerminalTheme.textSecondary)
                                    .multilineTextAlignment(.leading)
                            }
                            .padding(12)
                            .background(hq == loc ? TerminalTheme.accentCyan.opacity(0.18) : TerminalTheme.background)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(hq == loc ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("初始研发战略主线（局内随时可切换）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(TerminalTheme.accentPurple)

                    ForEach(CompanyFocus.allCases) { item in
                        Button {
                            focus = item
                        } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.rawValue)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                                Text(item.bonusText)
                                    .font(.system(size: 11))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(focus == item ? TerminalTheme.accentPurple.opacity(0.2) : TerminalTheme.background)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(focus == item ? TerminalTheme.accentPurple : TerminalTheme.border, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                    }
                }
            }
        }
    }

    private var talentStep: some View {
        VStack(spacing: 14) {
            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("自定义可选天赋槽位数（自由度调节）")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentAmber)

                    HStack(spacing: 6) {
                        ForEach(talentSlotPresets, id: \.label) { preset in
                            Button {
                                talentLimit = preset.count
                                if selectedTalents.count > talentLimit {
                                    selectedTalents = Set(Array(selectedTalents).prefix(talentLimit))
                                }
                            } label: {
                                Text(preset.label)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(talentLimit == preset.count ? .black : .white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(talentLimit == preset.count ? TerminalTheme.accentAmber : TerminalTheme.background)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("从 12 项创始人天赋中任选 \(talentLimit) 项")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(TerminalTheme.accentCyan)
                        Spacer()
                        TagPill(text: "已选 \(selectedTalents.count)/\(talentLimit)", color: selectedTalents.count == talentLimit ? TerminalTheme.accentGreen : TerminalTheme.accentAmber)
                    }

                    ForEach(FounderTalent.allCases) { talent in
                        talentRow(talent)
                    }
                }
            }
        }
    }

    private func talentRow(_ talent: FounderTalent) -> some View {
        let isSelected = selectedTalents.contains(talent)
        return Button {
            if isSelected {
                selectedTalents.remove(talent)
            } else if selectedTalents.count < talentLimit {
                selectedTalents.insert(talent)
            }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: talent.icon)
                    .font(.system(size: 18))
                    .foregroundColor(isSelected ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
                    .frame(width: 26)
                VStack(alignment: .leading, spacing: 3) {
                    Text(talent.rawValue)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Text(talent.detail)
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
            }
            .padding(12)
            .background(isSelected ? TerminalTheme.accentCyan.opacity(0.18) : TerminalTheme.background)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}
