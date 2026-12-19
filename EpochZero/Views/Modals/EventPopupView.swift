import SwiftUI

struct EventPopupView: View {
    @EnvironmentObject var engine: GameEngine
    let event: HistoricalEvent

    var body: some View {
        ZStack {
            TerminalTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        TagPill(text: "历史大事件 · \(event.year).\(String(format: "%02d", event.month))", color: TerminalTheme.accentAmber)
                        Spacer()
                        Text(event.source)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }

                    Text(event.headline)
                        .font(.system(size: 20, weight: .black))
                        .foregroundColor(.white)

                    GlassCard {
                        Text(event.summary)
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.9))
                            .lineSpacing(4)
                    }

                    GlassCard {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "bolt.circle.fill")
                                .foregroundColor(TerminalTheme.accentCyan)
                            Text(event.impactNote)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(TerminalTheme.accentCyan)
                        }
                    }

                    if let choices = event.choices, !choices.isEmpty {
                        Text("创始人决策")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.top, 4)

                        ForEach(choices) { choice in
                            Button {
                                engine.resolveEventChoice(choice)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(choice.title)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                    Text(choice.subtitle)
                                        .font(.system(size: 12))
                                        .foregroundColor(TerminalTheme.textSecondary)
                                        .multilineTextAlignment(.leading)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(13)
                                .background(TerminalTheme.surfaceElevated)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(TerminalTheme.accentCyan.opacity(0.55), lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    } else {
                        Button {
                            engine.dismissEventPopup()
                        } label: {
                            Text("知悉并继续经营")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(TerminalTheme.accentCyan)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.top, 8)
                    }
                }
                .padding(18)
            }
        }
        .presentationDetents([.medium, .large])
    }
}
