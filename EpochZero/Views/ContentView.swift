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
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(TerminalTheme.surfaceElevated)
                        .overlay(
                            Capsule().stroke(TerminalTheme.accentCyan.opacity(0.6), lineWidth: 1)
                        )
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.45), radius: 10, y: 4)
                        .padding(.top, 54)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(response: 0.35, dampingFraction: 0.8), value: engine.toastMessage)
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
        .alert("资金链断裂 · 公司破产", isPresented: .constant(engine.state.isBankrupt)) {
            Button("重新开局", role: .destructive) {
                engine.resetGame()
            }
        } message: {
            Text("你的公司在 \(engine.state.dateString) 耗尽了所有现金流，倒在了通往 AGI 的路上。")
        }
        .alert("历史性突破 · AGI 时代定义者！", isPresented: .constant(engine.state.achievedAGI)) {
            Button("继续自由经营") {
                engine.state.achievedAGI = false
                engine.save()
            }
        } message: {
            Text("\(engine.state.companyName) 以 \(engine.state.bestPlayerElo) Arena 实战评分与 \(Formatters.currency(engine.state.valuation)) 估值登顶全球 AI 巅峰！")
        }
    }

    private var topStatusBar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(engine.state.dateString)
                        .font(.system(size: 16, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    TagPill(text: engine.state.hq.shortName, color: TerminalTheme.accentCyan)
                    if engine.state.chipBanActive && engine.state.hq.affectedByUSChipBan {
                        TagPill(text: "禁令", color: TerminalTheme.accentRed)
                    }
                    if engine.state.apiSuspensionMonths > 0 {
                        TagPill(text: "停服", color: TerminalTheme.accentRed)
                    }
                }
                Text("\(engine.state.companyName) · 估值 \(Formatters.currency(engine.state.valuation))")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(TerminalTheme.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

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
                    Button("步进 7 天（每周）") { engine.setTimeStep(days: 7) }
                    Button("步进 15 天（半月）") { engine.setTimeStep(days: 15) }
                    Button("步进 30 天（每月）") { engine.setTimeStep(days: 30) }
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
                    let impact = UIImpactFeedbackGenerator(style: .medium)
                    impact.impactOccurred()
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
