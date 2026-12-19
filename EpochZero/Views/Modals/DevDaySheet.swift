import SwiftUI

struct DevDaySheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTheme: DevDayTheme = .agentSDK

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        TagPill(text: "GLOBAL DEVDAY · 年度开发者大会", color: TerminalTheme.accentPurple)
                        Text("筹办 \(engine.state.companyName) DevDay")
                            .font(.system(size: 22, weight: .black))
                            .foregroundColor(.white)
                        Text("对标 OpenAI DevDay 与 DeepSeek 开源周：通过重磅生态发布直接改写开发者格局，每 6 个月可举办一次。")
                            .font(.system(size: 13))
                            .foregroundColor(TerminalTheme.textSecondary)

                        if engine.state.devDayCooldownMonths > 0 {
                            GlassCard {
                                Text("距离下一次可举办 DevDay 还需冷却 \(engine.state.devDayCooldownMonths) 个月。")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(TerminalTheme.accentAmber)
                            }
                        }

                        ForEach(DevDayTheme.allCases) { theme in
                            let affordable = engine.state.cash >= theme.costUSD
                            Button {
                                selectedTheme = theme
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    HStack {
                                        Text(theme.rawValue)
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(affordable ? .white : TerminalTheme.textSecondary)
                                        Spacer()
                                        Text(Formatters.currency(theme.costUSD))
                                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                                            .foregroundColor(affordable ? TerminalTheme.accentAmber : TerminalTheme.accentRed)
                                    }
                                    Text(theme.summary)
                                        .font(.system(size: 12))
                                        .foregroundColor(TerminalTheme.textSecondary)
                                        .multilineTextAlignment(.leading)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(selectedTheme == theme ? TerminalTheme.accentPurple.opacity(0.22) : TerminalTheme.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(selectedTheme == theme ? TerminalTheme.accentPurple : TerminalTheme.border, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }

                        Button {
                            let impact = UINotificationFeedbackGenerator()
                            impact.notificationOccurred(.success)
                            engine.hostDevDay(theme: selectedTheme)
                            dismiss()
                        } label: {
                            Text("正式召开 DevDay（耗资 \(Formatters.currency(selectedTheme.costUSD))）")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(engine.state.devDayCooldownMonths == 0 && engine.state.cash >= selectedTheme.costUSD ? TerminalTheme.accentPurple : Color.gray)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(engine.state.devDayCooldownMonths > 0 || engine.state.cash < selectedTheme.costUSD)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("全球开发者大会")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}
