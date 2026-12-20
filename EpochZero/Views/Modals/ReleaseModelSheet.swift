import SwiftUI

struct ReleaseModelSheet: View {
    @EnvironmentObject var engine: GameEngine
    let vaulted: VaultedModel

    @State private var step: Int = 0
    @State private var publicName: String = ""
    @State private var selectedLicense: ReleaseLicense = .openSourceApache
    @State private var selectedPricing: PricingTier = .balanced
    @State private var selectedApiPreset: APITokenPricePreset = .standard
    @State private var selectedScale: ConferenceScale = .siliconValleyKeynote
    @State private var selectedDemo: ConferenceDemoStyle = .liveCoding

    var body: some View {
        ZStack {
            TerminalTheme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    headerRow
                    if step == 0 {
                        namingAndLicenseStep
                    } else {
                        pressConferenceStep
                    }
                }
                .padding(18)
            }
        }
        .onAppear {
            if publicName.isEmpty {
                let prefix = engine.state.companyName.split(separator: " ").first.map(String.init) ?? "Horizon"
                let nextIdx = engine.state.releasedModels.count + 1
                publicName = "\(prefix)-\(nextIdx).0"
            }
        }
    }

    private var headerRow: some View {
        HStack {
            TagPill(text: step == 0 ? "步骤 1/2 · 正式命名与商业路线" : "步骤 2/2 · 全球新闻发布会", color: TerminalTheme.accentGreen)
            Spacer()
            Text("代号 \(vaulted.codename)")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(TerminalTheme.accentCyan)
        }
    }

    private var vaultStatsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("内部盲测验收报告")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentAmber)
                    Spacer()
                    TagPill(text: vaulted.domain.shortBadge, color: TerminalTheme.accentPurple)
                    TagPill(text: vaulted.scale.rawValue, color: TerminalTheme.accentCyan)
                }

                HStack {
                    metricCell("预测 Elo", "\(vaulted.eloScore)", TerminalTheme.accentCyan)
                    Spacer()
                    metricCell("SWE-bench", String(format: "%.1f%%", vaulted.benchmarks.sweBench), TerminalTheme.accentGreen)
                    Spacer()
                    metricCell("MATH", String(format: "%.1f%%", vaulted.benchmarks.mathScore), TerminalTheme.accentAmber)
                    Spacer()
                    metricCell("速度", "\(Int(vaulted.tokensPerSec)) t/s", TerminalTheme.accentPurple)
                }

                if !vaulted.multimodalModules.isEmpty {
                    Text("已挂载多模态：\(vaulted.multimodalModules.map { $0.shortLabel }.joined(separator: " · "))")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(TerminalTheme.accentPurple)
                }

                if engine.state.nextLaunchHypeBonus > 0 {
                    Text("🔥 当前已累计宣发预热加成：+\(Int(engine.state.nextLaunchHypeBonus * 100))%（本次发布将全部释放！）")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(TerminalTheme.accentGreen)
                }
            }
        }
    }

    private func metricCell(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(TerminalTheme.textSecondary)
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(color)
        }
    }

    private var namingAndLicenseStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("模型全流程训练完成！")
                .font(.system(size: 21, weight: .black))
                .foregroundColor(.white)

            vaultStatsCard

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("对外正式商品命名（告别内部研发代号）")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(TerminalTheme.accentCyan)
                    TextField("输入正式发布名称，如 GPT-5 / Claude-4 / DeepSeek-R2", text: $publicName)
                        .padding(10)
                        .background(TerminalTheme.background)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .foregroundColor(.white)
                    Text("提示：如果觉得当前分数还不够炸裂，可先暂存进【内部模型冷库】，等宣发造势或训出更强版本再正式命名发布。")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
            }

            licensePickerCard

            if selectedLicense == .closedAPI {
                pricingPickerCard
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

            Button {
                engine.keepInVaultAndClose()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "archivebox.fill")
                    Text("暂存至内部冷库 · 择机再发")
                        .font(.system(size: 14, weight: .bold))
                }
                .foregroundColor(TerminalTheme.accentAmber)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(TerminalTheme.surfaceElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(TerminalTheme.accentAmber.opacity(0.5), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var licensePickerCard: some View {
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
    }

    private var pricingPickerCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("闭源 API 每百万 Token 报价（直接影响 AA 性价比榜与客户量）")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(TerminalTheme.accentAmber)
                ForEach(APITokenPricePreset.allCases) { preset in
                    Button {
                        Haptics.light()
                        selectedApiPreset = preset
                        selectedPricing = preset.mappedTier
                    } label: {
                        HStack {
                            Text(preset.title)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                            Spacer()
                            Image(systemName: selectedApiPreset == preset ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(selectedApiPreset == preset ? TerminalTheme.accentAmber : TerminalTheme.textSecondary)
                        }
                        .padding(10)
                        .background(selectedApiPreset == preset ? TerminalTheme.accentAmber.opacity(0.18) : TerminalTheme.background)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                }
            }
        }
    }

    private var pressConferenceStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("全球新闻发布会策划")
                .font(.system(size: 21, weight: .black))
                .foregroundColor(.white)

            Text("即将正式对外官宣：\(publicName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? vaulted.codename : publicName)（原内部代号 \(vaulted.codename)）")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(TerminalTheme.accentCyan)

            conferenceScaleCard
            demoStyleCard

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
                    engine.releaseVaultedModelWithPressConference(
                        vaulted: vaulted,
                        publicName: publicName,
                        license: selectedLicense,
                        pricing: selectedPricing,
                        customApiPricePer1M: selectedLicense == .closedAPI ? selectedApiPreset.rawValue : nil,
                        conferenceScale: selectedScale,
                        demoStyle: selectedDemo
                    )
                } label: {
                    Text("登台正式发布！")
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

    private var conferenceScaleCard: some View {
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
    }

    private var demoStyleCard: some View {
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
    }
}
