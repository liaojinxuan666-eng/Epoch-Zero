import SwiftUI

struct ContentView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var selectedTab: Int = 0

    var body: some View {
        ZStack {
            TerminalTheme.background.ignoresSafeArea()

            if !engine.state.isStarted {
                OnboardingView()
            } else {
                mainGameShell
            }

            if let toast = engine.toastMessage {
                VStack {
                    Text(toast)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(TerminalTheme.surfaceElevated)
                        .overlay(
                            Capsule().stroke(TerminalTheme.accentCyan.opacity(0.6), lineWidth: 1)
                        )
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.45), radius: 10, y: 4)
                        .padding(.horizontal, 20)
                        .padding(.top, 54)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(response: 0.35, dampingFraction: 0.8), value: engine.toastMessage)
                .allowsHitTesting(false)
            }
        }
        .sheet(item: $engine.activeEventPopup) { event in
            EventPopupView(event: event)
                .environmentObject(engine)
                .interactiveDismissDisabled(event.choices != nil && !(event.choices?.isEmpty ?? true))
        }
        .sheet(isPresented: $engine.showPipelineSheet) {
            PipelineStageSheet()
                .environmentObject(engine)
        }
        .sheet(isPresented: $engine.showReleaseSheet) {
            if let vaulted = engine.activeReleaseVaultModel {
                ReleaseModelSheet(vaulted: vaulted)
                    .environmentObject(engine)
            }
        }
        .sheet(isPresented: $engine.showVictorySheet) {
            EndgameSummarySheet(isVictory: true)
                .environmentObject(engine)
        }
        .sheet(isPresented: $engine.showBankruptcySheet) {
            EndgameSummarySheet(isVictory: false)
                .environmentObject(engine)
        }
    }

    private var mainGameShell: some View {
        VStack(spacing: 0) {
            topStatusBar

            TabView(selection: $selectedTab) {
                DashboardView()
                    .tabItem {
                        Label("总览", systemImage: "waveform.path.ecg")
                    }
                    .tag(0)

                ResearchLabView()
                    .tabItem {
                        Label("训练", systemImage: "cpu")
                    }
                    .tag(1)

                RDCenterView()
                    .tabItem {
                        Label("研发中心", systemImage: "atom")
                    }
                    .tag(2)

                MarketEcosystemView()
                    .tabItem {
                        Label("榜单", systemImage: "chart.bar.xaxis")
                    }
                    .tag(3)

                CompanyHubView()
                    .tabItem {
                        Label("公司", systemImage: "building.2")
                    }
                    .tag(4)
            }
            .tint(TerminalTheme.accentCyan)
        }
    }

    private var topStatusBar: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(engine.state.dateString)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    TagPill(text: engine.state.hq.shortName, color: TerminalTheme.accentCyan)
                    if engine.state.chipBanActive && engine.state.hq.affectedByUSChipBan {
                        TagPill(text: "禁令", color: TerminalTheme.accentRed)
                    }
                    if engine.state.apiSuspensionMonths > 0 {
                        TagPill(text: "停服", color: TerminalTheme.accentRed)
                    } else if engine.state.teaserDeadlineMonths > 0 {
                        TagPill(text: "预告\(engine.state.teaserDeadlineMonths)月", color: TerminalTheme.accentPurple)
                    }
                }
                Text("\(engine.state.companyName) · 估值 \(Formatters.currency(engine.state.valuation))")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(TerminalTheme.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 2) {
                Text(Formatters.currency(engine.state.cash))
                    .font(.system(size: 15, weight: .bold, design: .monospaced))
                    .foregroundColor(engine.state.cash >= 0 ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                let netFlow = engine.state.lastMonthlyRevenue - engine.state.estimatedMonthlyBurn
                Text("\(netFlow >= 0 ? "+" : "")\(Formatters.currency(netFlow))/月")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(netFlow >= 0 ? TerminalTheme.accentGreen.opacity(0.85) : TerminalTheme.accentAmber)
            }

            HStack(spacing: 6) {
                Menu {
                    Button("步进 7 天（每周）") {
                        Haptics.light()
                        engine.setTimeStep(days: 7)
                    }
                    Button("步进 15 天（半月）") {
                        Haptics.light()
                        engine.setTimeStep(days: 15)
                    }
                    Button("步进 30 天（每月）") {
                        Haptics.light()
                        engine.setTimeStep(days: 30)
                    }
                } label: {
                    Text("\(engine.state.timeStepDays)天▾")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentCyan)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 8)
                        .background(TerminalTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }

                Button {
                    Haptics.medium()
                    engine.advanceTime()
                } label: {
                    HStack(spacing: 3) {
                        Text("+\(engine.state.timeStepDays)天")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                        Image(systemName: "forward.fill")
                            .font(.system(size: 10))
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(TerminalTheme.accentCyan)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(TerminalTheme.surface)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(TerminalTheme.border),
            alignment: .bottom
        )
    }
}
