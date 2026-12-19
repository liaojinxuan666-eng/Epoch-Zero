import SwiftUI

struct TrainModelSheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss

    @State private var modelName: String = ""
    @State private var selectedArch: ModelArchitecture = .lstm
    @State private var selectedScale: ParameterScale = .p100M
    @State private var selectedData: DataStrategy = .curatedCode

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("模型代号")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(TerminalTheme.accentCyan)
                                TextField("例如：Apex-1 / Nova-7B", text: $modelName)
                                    .padding(10)
                                    .background(TerminalTheme.background)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .foregroundColor(.white)
                            }
                        }

                        GlassCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("选择模型架构")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(TerminalTheme.accentCyan)
                                ForEach(engine.state.unlockedArchitectures) { arch in
                                    selectionRow(
                                        title: arch.rawValue,
                                        subtitle: arch.description,
                                        isSelected: selectedArch == arch
                                    ) {
                                        selectedArch = arch
                                    }
                                }
                            }
                        }

                        GlassCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("参数规模（决定所需总算力与 Elo 上限）")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(TerminalTheme.accentCyan)
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                    ForEach(ParameterScale.allCases) { scale in
                                        Button {
                                            selectedScale = scale
                                        } label: {
                                            VStack(spacing: 2) {
                                                Text(scale.rawValue)
                                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                                Text("\(Int(scale.computeRequired))U")
                                                    .font(.system(size: 10, design: .monospaced))
                                                    .foregroundColor(TerminalTheme.textSecondary)
                                            }
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 9)
                                            .background(selectedScale == scale ? TerminalTheme.accentCyan.opacity(0.25) : TerminalTheme.background)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 9)
                                                    .stroke(selectedScale == scale ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
                                            )
                                            .clipShape(RoundedRectangle(cornerRadius: 9))
                                        }
                                    }
                                }
                            }
                        }

                        GlassCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("训练语料策略")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(TerminalTheme.accentCyan)
                                ForEach(DataStrategy.allCases) { data in
                                    selectionRow(
                                        title: "\(data.rawValue) · \(Formatters.currency(data.costUSD))",
                                        subtitle: data.summary,
                                        isSelected: selectedData == data
                                    ) {
                                        selectedData = data
                                    }
                                }
                            }
                        }

                        // Summary & Launch
                        let monthlyPower = max(1.0, engine.state.effectiveComputePerMonth * selectedArch.computeEfficiency * engine.state.hq.engineeringSpeedMultiplier)
                        let estMonths = max(1, Int(ceil(selectedScale.computeRequired / monthlyPower)))

                        GlassCard {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("预计训练周期")
                                        .foregroundColor(TerminalTheme.textSecondary)
                                    Spacer()
                                    Text("\(estMonths) 个月")
                                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                                        .foregroundColor(estMonths > 12 ? TerminalTheme.accentAmber : TerminalTheme.accentGreen)
                                }
                                HStack {
                                    Text("前置数据筹备费")
                                        .foregroundColor(TerminalTheme.textSecondary)
                                    Spacer()
                                    Text(Formatters.currency(selectedData.costUSD))
                                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                                        .foregroundColor(.white)
                                }
                            }
                            .font(.system(size: 13))
                        }

                        Button {
                            engine.startTraining(
                                name: modelName,
                                arch: selectedArch,
                                scale: selectedScale,
                                data: selectedData
                            )
                            dismiss()
                        } label: {
                            Text("启动集群预训练")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(TerminalTheme.accentCyan)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("配置预训练任务")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
            .onAppear {
                if let latest = engine.state.unlockedArchitectures.last {
                    selectedArch = latest
                }
                modelName = "\(engine.state.companyName.split(separator: " ").first ?? "Model")-\(engine.state.releasedModels.count + 1)"
            }
        }
    }

    private func selectionRow(title: String, subtitle: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundColor(TerminalTheme.textSecondary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(isSelected ? TerminalTheme.accentCyan.opacity(0.2) : TerminalTheme.background)
            .overlay(
                RoundedRectangle(cornerRadius: 9)
                    .stroke(isSelected ? TerminalTheme.accentCyan : TerminalTheme.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 9))
        }
    }
}
