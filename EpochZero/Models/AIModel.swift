import Foundation

// MARK: - 12 Frontier Model Architectures (Unlock via History OR R&D Center!)
enum ModelArchitecture: String, Codable, CaseIterable, Identifiable {
    case lstm = "LSTM / Seq2Seq"
    case transformerDense = "Transformer (Dense)"
    case encoderDecoderT5 = "Encoder-Decoder (T5)"
    case transformerRLHF = "Transformer + RLHF"
    case sparseMoE = "Sparse MoE (混合专家)"
    case mambaSSM = "Mamba / SSM 状态空间"
    case reasoningRL = "Reasoning RL (o1/R1范式)"
    case hybridSSM = "Hybrid Attention-SSM"
    case diffusionLLM = "Diffusion LLM (扩散文本)"
    case nativeOmni = "Native Multimodal Omni"
    case worldModelJEPA = "World Model / JEPA"
    case recursiveLooped = "Looped Transformer (递归推理)"

    var id: String { rawValue }

    var qualityMultiplier: Double {
        switch self {
        case .lstm: return 0.72
        case .transformerDense: return 1.00
        case .encoderDecoderT5: return 1.08
        case .transformerRLHF: return 1.22
        case .sparseMoE: return 1.38
        case .mambaSSM: return 1.32
        case .reasoningRL: return 1.60
        case .hybridSSM: return 1.48
        case .diffusionLLM: return 1.44
        case .nativeOmni: return 1.56
        case .worldModelJEPA: return 1.66
        case .recursiveLooped: return 1.72
        }
    }

    var computeEfficiency: Double {
        switch self {
        case .lstm: return 1.00
        case .transformerDense: return 0.95
        case .encoderDecoderT5: return 0.98
        case .transformerRLHF: return 0.88
        case .sparseMoE: return 1.40
        case .mambaSSM: return 1.45
        case .reasoningRL: return 0.82
        case .hybridSSM: return 1.30
        case .diffusionLLM: return 1.55
        case .nativeOmni: return 0.85
        case .worldModelJEPA: return 0.78
        case .recursiveLooped: return 1.20
        }
    }

    var speedBonusTokSec: Double {
        switch self {
        case .sparseMoE: return 38
        case .mambaSSM: return 55
        case .diffusionLLM: return 110
        case .hybridSSM: return 45
        case .recursiveLooped: return 22
        default: return 0
        }
    }

    var researchCostUSD: Double {
        switch self {
        case .lstm: return 0
        case .transformerDense: return 350_000
        case .encoderDecoderT5: return 550_000
        case .transformerRLHF: return 1_200_000
        case .sparseMoE: return 2_600_000
        case .mambaSSM: return 2_200_000
        case .reasoningRL: return 4_500_000
        case .hybridSSM: return 3_800_000
        case .diffusionLLM: return 5_200_000
        case .nativeOmni: return 6_500_000
        case .worldModelJEPA: return 8_500_000
        case .recursiveLooped: return 9_500_000
        }
    }

    var researchMonths: Int {
        switch self {
        case .lstm: return 0
        case .transformerDense, .encoderDecoderT5: return 2
        case .transformerRLHF, .mambaSSM: return 3
        case .sparseMoE, .hybridSSM: return 3
        case .reasoningRL, .diffusionLLM, .nativeOmni: return 4
        case .worldModelJEPA, .recursiveLooped: return 5
        }
    }

    var aaCodingBonus: Int {
        switch self {
        case .lstm: return -4
        case .transformerDense: return 0
        case .encoderDecoderT5: return 1
        case .transformerRLHF: return 3
        case .sparseMoE: return 5
        case .mambaSSM: return 3
        case .reasoningRL: return 9
        case .hybridSSM: return 6
        case .diffusionLLM: return 4
        case .nativeOmni: return 5
        case .worldModelJEPA: return 6
        case .recursiveLooped: return 11
        }
    }

    var aaMathBonus: Int {
        switch self {
        case .lstm: return -5
        case .transformerDense: return 0
        case .encoderDecoderT5: return 1
        case .transformerRLHF: return 2
        case .sparseMoE: return 4
        case .mambaSSM: return 2
        case .reasoningRL: return 12
        case .hybridSSM: return 5
        case .diffusionLLM: return 3
        case .nativeOmni: return 4
        case .worldModelJEPA: return 8
        case .recursiveLooped: return 14
        }
    }

    var aaAdvantageSummary: String {
        let qStr = String(format: "智力 %.2fx", qualityMultiplier)
        let cStr = aaCodingBonus >= 0 ? "代码 +\(aaCodingBonus)" : "代码 \(aaCodingBonus)"
        let mStr = aaMathBonus >= 0 ? "数学 +\(aaMathBonus)" : "数学 \(aaMathBonus)"
        let sStr = speedBonusTokSec > 0 ? " · 速度 +\(Int(speedBonusTokSec))t/s" : ""
        return "AA 加成：\(qStr) · \(cStr) · \(mStr)\(sStr)"
    }

    var minResearchers: Int {
        switch self {
        case .lstm: return 1
        case .transformerDense: return 6
        case .encoderDecoderT5: return 10
        case .transformerRLHF: return 16
        case .mambaSSM: return 22
        case .sparseMoE: return 28
        case .hybridSSM: return 34
        case .reasoningRL: return 42
        case .diffusionLLM: return 50
        case .nativeOmni: return 60
        case .worldModelJEPA: return 72
        case .recursiveLooped: return 85
        }
    }

    var description: String {
        switch self {
        case .lstm: return "2017 年前的循环神经网络，适合小规模翻译与文本任务。"
        case .transformerDense: return "自注意力机制彻底改变序列建模，Scaling Law 的基石。"
        case .encoderDecoderT5: return "统一文本到文本框架，极适合翻译、摘要与检索增强。"
        case .transformerRLHF: return "引入人类反馈强化学习，实现对齐与对话爆发。"
        case .sparseMoE: return "稀疏混合专家架构，极低激活参数换取超大知识容量与极速吞吐。"
        case .mambaSSM: return "选择性状态空间模型，线性复杂度轻松驾驭百万级超长上下文。"
        case .reasoningRL: return "通过强化学习扩展推理时思考链（CoT），攻克数学与编程巅峰。"
        case .hybridSSM: return "融合 Attention 精准检索与 SSM 高效长序列推理的混合架构。"
        case .diffusionLLM: return "非自回归扩散语言模型，整段并行去噪生成，输出速度突破天际！"
        case .nativeOmni: return "原生统一文本、视觉、语音与视频 Token 的端到端全模态基座。"
        case .worldModelJEPA: return "在潜空间预测物理世界动态规律，突破纯文本天花板。"
        case .recursiveLooped: return "通过深度循环计算复用参数，以小规模权重爆发顶尖推理智力！"
        }
    }
}

// MARK: - 16 Core R&D & TPS Acceleration Technologies (R&D Center)
enum CoreTechItem: String, Codable, CaseIterable, Identifiable {
    case flashAttention = "FlashAttention / Ring Attention"
    case ropeYaRN = "RoPE / YaRN 百万长上下文"
    case flashDecoding = "FlashDecoding & Split-K 极速解码"
    case prefixCaching = "Prefix Caching & 语义 KV 路由"
    case continuousBatching = "Continuous Batching 零气泡流水线"
    case mlaKV = "MLA 多头潜在注意力 (KV 压缩)"
    case fp4Kernels = "FP8 / FP4 低精度训练与量化核"
    case ptxCustomKernels = "手写 PTX / Triton 极限汇编核"
    case w4a4Quant = "W4A4 极致低比特推理量化"
    case speculativeMTP = "MTP 多 Token 预测 & 投机解码"
    case sramWaferServing = "SRAM 晶圆级极速推理引擎 (对标 Groq)"
    case grpoFramework = "GRPO 无 Critic 推理强化框架"
    case mcpSandbox = "MCP 工具协议 & 代码沙盒内核"
    case mechInterp = "机械可解释性与宪法安全护栏"
    case syntheticVerifier = "可验证合成数据飞轮 (Verifier)"
    case pdDisaggregated = "PD 分离分布式推理集群"

    var id: String { rawValue }

    var tpsBonus: Double {
        switch self {
        case .flashDecoding: return 40
        case .prefixCaching: return 30
        case .continuousBatching: return 35
        case .fp4Kernels: return 45
        case .ptxCustomKernels: return 55
        case .w4a4Quant: return 70
        case .speculativeMTP: return 65
        case .sramWaferServing: return 140
        default: return 0
        }
    }

    var costUSD: Double {
        switch self {
        case .flashAttention: return 420_000
        case .ropeYaRN: return 380_000
        case .flashDecoding: return 620_000
        case .prefixCaching: return 540_000
        case .continuousBatching: return 780_000
        case .mlaKV: return 1_200_000
        case .fp4Kernels: return 1_500_000
        case .ptxCustomKernels: return 1_650_000
        case .w4a4Quant: return 1_900_000
        case .speculativeMTP: return 1_350_000
        case .sramWaferServing: return 4_800_000
        case .grpoFramework: return 1_800_000
        case .mcpSandbox: return 950_000
        case .mechInterp: return 1_100_000
        case .syntheticVerifier: return 2_200_000
        case .pdDisaggregated: return 2_600_000
        }
    }

    var months: Int {
        switch self {
        case .flashAttention, .ropeYaRN, .mcpSandbox, .flashDecoding, .prefixCaching: return 2
        case .mlaKV, .fp4Kernels, .speculativeMTP, .mechInterp, .continuousBatching, .ptxCustomKernels, .w4a4Quant: return 3
        case .grpoFramework, .syntheticVerifier, .pdDisaggregated, .sramWaferServing: return 4
        }
    }

    var minStaff: Int {
        switch self {
        case .flashAttention, .ropeYaRN, .prefixCaching: return 8
        case .mcpSandbox, .mechInterp, .flashDecoding, .continuousBatching: return 14
        case .mlaKV, .fp4Kernels, .speculativeMTP, .ptxCustomKernels: return 24
        case .grpoFramework, .syntheticVerifier, .pdDisaggregated, .w4a4Quant: return 36
        case .sramWaferServing: return 52
        }
    }

    var benefitSummary: String {
        switch self {
        case .flashAttention: return "训练速度 +18%，显著降低长序列显存占用"
        case .ropeYaRN: return "模型上下文窗口跃升至 1M–2M，AA 榜单竞争力 +8"
        case .flashDecoding: return "所有模型 TPS +40 tok/s，长上下文首字延迟 TTFT 暴降 35%"
        case .prefixCaching: return "所有模型 TPS +30 tok/s，重复 Prompt 推理成本再降 18%"
        case .continuousBatching: return "所有模型 TPS +35 tok/s，线上并发带宽上限 +60%"
        case .mlaKV: return "KV Cache 占用暴降 80%，推理成本额外 -22%"
        case .fp4Kernels: return "有效算力 +20%，所有模型 TPS +45 tok/s"
        case .ptxCustomKernels: return "绕过框架手写汇编：有效算力 +12%，所有模型 TPS +55 tok/s"
        case .w4a4Quant: return "所有模型 TPS +70 tok/s，推理显存与电费成本 -25%"
        case .speculativeMTP: return "所有模型 TPS 暴涨 +65 tok/s，AA 速度与性价比双双起飞"
        case .sramWaferServing: return "终极推理加速：所有模型 TPS +140 tok/s，直接制霸 AA 速度榜！"
        case .grpoFramework: return "后训练 RL 费用 -35%，数学与代码跑分额外 +4%"
        case .mcpSandbox: return "Coding 跑分 +5%，Agent 产品收入 +22%"
        case .mechInterp: return "安全对齐上限 +15，政府监管压力每月自动缓解"
        case .syntheticVerifier: return "突破语料枯竭墙，所有新模型基座 Elo +35"
        case .pdDisaggregated: return "推理并发上限翻倍 (+100%)，彻底告别 HTTP 429"
        }
    }

    var category: CoreTechCategory {
        switch self {
        case .flashDecoding, .continuousBatching, .fp4Kernels, .ptxCustomKernels, .w4a4Quant, .speculativeMTP, .sramWaferServing:
            return .tpsSpeed
        case .flashAttention, .prefixCaching, .mlaKV, .pdDisaggregated:
            return .computeMemory
        case .ropeYaRN, .grpoFramework, .mcpSandbox, .mechInterp, .syntheticVerifier:
            return .intelligenceSafety
        }
    }
}

enum CoreTechCategory: String, CaseIterable, Identifiable {
    case all = "全部"
    case tpsSpeed = "TPS 极速"
    case computeMemory = "显存降本"
    case intelligenceSafety = "智力安全"

    var id: String { rawValue }
}

enum RDTrackType: String, CaseIterable, Identifiable {
    case architecture = "前沿架构"
    case coreTech = "底层技术"
    case multimodal = "多模态专项"
    case hardware = "硬件自研"
    case dataCenter = "算力中心"

    var id: String { rawValue }
}

// MARK: - 6 Launchable AI Commercial Products (R&D Center)
enum AIProductType: String, Codable, CaseIterable, Identifiable {
    case consumerChatApp = "全端 AI 对话 App (C端订阅)"
    case codingAgentIDE = "AI 编程 IDE & 终端 Agent"
    case deepResearchEngine = "Deep Research 深度研究引擎"
    case videoOmniStudio = "多模态视频与语音生成工作室"
    case enterpriseSovereign = "企业私有化与主权 AI 平台"
    case embodiedRobotSDK = "具身智能 / 机器人大脑 SDK"

    var id: String { rawValue }

    var launchCostUSD: Double {
        switch self {
        case .consumerChatApp: return 500_000
        case .codingAgentIDE: return 1_200_000
        case .deepResearchEngine: return 1_600_000
        case .videoOmniStudio: return 3_200_000
        case .enterpriseSovereign: return 2_400_000
        case .embodiedRobotSDK: return 5_500_000
        }
    }

    var minEloRequired: Int {
        switch self {
        case .consumerChatApp: return 950
        case .codingAgentIDE: return 1120
        case .deepResearchEngine: return 1220
        case .videoOmniStudio: return 1280
        case .enterpriseSovereign: return 1180
        case .embodiedRobotSDK: return 1380
        }
    }

    var baseMonthlyRevenueUSD: Double {
        switch self {
        case .consumerChatApp: return 320_000
        case .codingAgentIDE: return 680_000
        case .deepResearchEngine: return 750_000
        case .videoOmniStudio: return 1_150_000
        case .enterpriseSovereign: return 950_000
        case .embodiedRobotSDK: return 1_800_000
        }
    }

    var summary: String {
        switch self {
        case .consumerChatApp: return "大众级 C 端月费订阅，随模型综合智力与声望稳定创收"
        case .codingAgentIDE: return "对标 Cursor / Claude Code，享受 Agent Harness 与 MCP 高额加成"
        case .deepResearchEngine: return "面向投行与科研的深度报告 Agent，极高客单价"
        case .videoOmniStudio: return "高流量多媒体创作工具，引爆全网热议与 C 端爆发收入"
        case .enterpriseSovereign: return "面向银行与政企的私有化部署平台，要求较高安全对齐度"
        case .embodiedRobotSDK: return "输出物理世界规划大脑给人形机器人厂商，千亿级蓝海"
        }
    }
}

struct ActiveArchResearch: Codable {
    let arch: ModelArchitecture
    var monthsRemaining: Int
    let totalMonths: Int
}

struct ActiveTechResearch: Codable {
    let tech: CoreTechItem
    var monthsRemaining: Int
    let totalMonths: Int
}

enum ParameterScale: String, Codable, CaseIterable, Identifiable {
    case p100M = "100M"
    case p1B = "1.5B"
    case p7B = "7B"
    case p70B = "70B"
    case p175B = "175B"
    case p405B = "405B"
    case p1T = "1T+"

    var id: String { rawValue }

    var computeRequired: Double {
        switch self {
        case .p100M: return 28
        case .p1B: return 160
        case .p7B: return 820
        case .p70B: return 5_800
        case .p175B: return 24_000
        case .p405B: return 76_000
        case .p1T: return 240_000
        }
    }

    var minResearchers: Int {
        switch self {
        case .p100M: return 1
        case .p1B: return 3
        case .p7B: return 7
        case .p70B: return 15
        case .p175B: return 30
        case .p405B: return 55
        case .p1T: return 85
        }
    }

    var baseEloPotential: Double {
        switch self {
        case .p100M: return 855
        case .p1B: return 945
        case .p7B: return 1055
        case .p70B: return 1180
        case .p175B: return 1265
        case .p405B: return 1350
        case .p1T: return 1445
        }
    }

    var inferenceCostFactor: Double {
        switch self {
        case .p100M: return 0.25
        case .p1B: return 0.65
        case .p7B: return 1.6
        case .p70B: return 5.2
        case .p175B: return 12.0
        case .p405B: return 24.0
        case .p1T: return 48.0
        }
    }

    var baseTokPerSec: Double {
        switch self {
        case .p100M: return 240
        case .p1B: return 190
        case .p7B: return 145
        case .p70B: return 88
        case .p175B: return 62
        case .p405B: return 44
        case .p1T: return 32
        }
    }

    var requiresGovClearance: Bool {
        switch self {
        case .p175B, .p405B, .p1T: return true
        default: return false
        }
    }
}

enum DataStrategy: String, Codable, CaseIterable, Identifiable {
    case webCrawl = "公开网页爬虫"
    case curatedCode = "精洗代码与学术集"
    case licensedData = "高质版权语料采购"
    case syntheticFlywheel = "合成数据飞轮"

    var id: String { rawValue }

    var costUSD: Double {
        switch self {
        case .webCrawl: return 45_000
        case .curatedCode: return 240_000
        case .licensedData: return 1_200_000
        case .syntheticFlywheel: return 650_000
        }
    }

    var eloBonus: Double {
        switch self {
        case .webCrawl: return -20
        case .curatedCode: return 26
        case .licensedData: return 52
        case .syntheticFlywheel: return 72
        }
    }

    var summary: String {
        switch self {
        case .webCrawl: return "成本极低，但噪声大、版权与幻觉风险高"
        case .curatedCode: return "性价比最高，逻辑与编程能力提升明显"
        case .licensedData: return "合规无版权诉讼风险，综合语料质量顶级"
        case .syntheticFlywheel: return "需已有高分模型蒸馏生成，上限极高"
        }
    }
}

// MARK: - 5-Stage Authentic Modern LLM Training Pipeline
enum TrainingPipelineStage: String, Codable {
    case pretraining = "阶段 1/5 · 基座预训练"
    case awaitingMidTraining = "阶段 2/5 · 待配置中期退火"
    case midTraining = "阶段 2/5 · 中期退火与长文本"
    case awaitingSFT = "阶段 3/5 · 待配置 SFT 微调"
    case sft = "阶段 3/5 · SFT 指令微调"
    case awaitingPostTraining = "阶段 4/5 · 待配置 RL 后训练"
    case postTraining = "阶段 4/5 · RLHF / GRPO 强化"
    case awaitingRedTeam = "阶段 5/5 · 待决定红队与量化"
    case redTeaming = "阶段 5/5 · 红队压测与部署优化"
}

enum MidTrainingStrategy: String, Codable, CaseIterable, Identifiable {
    case skip = "跳过中期退火（省时间）"
    case codeMathAnneal = "代码/数学高密语料退火"
    case longContextExt = "百万级长上下文持续预训练"
    case hybridAnnealAndCtx = "全栈高密退火 + 百万上下文联合扩展"

    var id: String { rawValue }

    var months: Int {
        switch self {
        case .skip: return 0
        case .codeMathAnneal, .longContextExt: return 1
        case .hybridAnnealAndCtx: return 2
        }
    }

    var costUSD: Double {
        switch self {
        case .skip: return 0
        case .codeMathAnneal: return 260_000
        case .longContextExt: return 340_000
        case .hybridAnnealAndCtx: return 580_000
        }
    }

    var eloDelta: Int {
        switch self {
        case .skip: return -18
        case .codeMathAnneal: return 26
        case .longContextExt: return 20
        case .hybridAnnealAndCtx: return 42
        }
    }

    var summary: String {
        switch self {
        case .skip: return "0 耗时 · 免费；但知识密度偏低（Elo -18），上下文保持 128K"
        case .codeMathAnneal: return "1 个月 · $260K；大幅抬升代码/数学基座能力（Elo +26）"
        case .longContextExt: return "1 个月 · $340K；上下文窗口暴涨至 256K–2M（Elo +20）"
        case .hybridAnnealAndCtx: return "2 个月 · $580K；代码/数学密度与超长上下文双拉满（Elo +42）"
        }
    }
}

enum SFTStrategy: String, Codable, CaseIterable, Identifiable {
    case skip = "跳过 SFT（仅用原始基座）"
    case distilledSFT = "蒸馏指令微调（低成本快速）"
    case expertHumanSFT = "顶级专家手工精标 SFT + ToolUse"
    case agenticTrajectorySFT = "Agent 轨迹与代码沙盒全量精调"

    var id: String { rawValue }

    var months: Int { self == .skip ? 0 : 1 }

    var costUSD: Double {
        switch self {
        case .skip: return 0
        case .distilledSFT: return 160_000
        case .expertHumanSFT: return 480_000
        case .agenticTrajectorySFT: return 620_000
        }
    }

    var eloDelta: Int {
        switch self {
        case .skip: return -45
        case .distilledSFT: return 16
        case .expertHumanSFT: return 34
        case .agenticTrajectorySFT: return 42
        }
    }

    var summary: String {
        switch self {
        case .skip: return "0 耗时 · 免费；模型不会遵循复杂指令（Elo -45）"
        case .distilledSFT: return "1 个月 · $160K；快速具备对话与基础工具调用（Elo +16）"
        case .expertHumanSFT: return "1 个月 · $480K；顶级指令跟随与多轮对话（Elo +34）"
        case .agenticTrajectorySFT: return "1 个月 · $620K；海量真实 SWE 沙盒轨迹精调（Elo +42，SWE 暴涨）"
        }
    }
}

enum PostTrainingStrategy: String, Codable, CaseIterable, Identifiable {
    case skipBase = "跳过 RL 后训练（直接进入压测）"
    case standardRLHF = "标准 RLHF / DPO 人类偏好对齐"
    case reasoningGRPO = "深度推理 RL (GRPO / 长思考链)"
    case constitutionalSafety = "宪法安全对齐 (Constitutional AI)"
    case hybridReasoningSafety = "推理 GRPO + 宪法安全双轨强化"

    var id: String { rawValue }

    var months: Int {
        switch self {
        case .skipBase: return 0
        case .standardRLHF: return 1
        case .reasoningGRPO, .constitutionalSafety, .hybridReasoningSafety: return 2
        }
    }

    var costUSD: Double {
        switch self {
        case .skipBase: return 0
        case .standardRLHF: return 280_000
        case .reasoningGRPO: return 950_000
        case .constitutionalSafety: return 620_000
        case .hybridReasoningSafety: return 1_350_000
        }
    }

    var eloDelta: Int {
        switch self {
        case .skipBase: return -30
        case .standardRLHF: return 22
        case .reasoningGRPO: return 58
        case .constitutionalSafety: return 18
        case .hybridReasoningSafety: return 64
        }
    }

    var safetyDelta: Double {
        switch self {
        case .skipBase: return -12
        case .standardRLHF: return 6
        case .reasoningGRPO: return -4
        case .constitutionalSafety: return 20
        case .hybridReasoningSafety: return 14
        }
    }

    var regDelta: Double {
        switch self {
        case .skipBase: return 10
        case .standardRLHF: return -3
        case .reasoningGRPO: return 6
        case .constitutionalSafety: return -14
        case .hybridReasoningSafety: return -10
        }
    }

    var summary: String {
        switch self {
        case .skipBase: return "0 耗时 · 免费；但缺乏偏好与推理强化（Elo -30，草莓题易翻车）"
        case .standardRLHF: return "1 个月 · $280K；稳健提升对话体验（Elo +22，安全 +6）"
        case .reasoningGRPO: return "2 个月 · $950K；数学/代码/草莓题飙升（Elo +58）"
        case .constitutionalSafety: return "2 个月 · $620K；大幅拉高安全对齐（+20）与政府信任（监管 -14）"
        case .hybridReasoningSafety: return "2 个月 · $1.35M；鱼与熊掌兼得！长思考链 + 宪法护栏（Elo +64，安全 +14）"
        }
    }
}

enum RedTeamStrategy: String, Codable, CaseIterable, Identifiable {
    case deepAudit = "深度红队安全压测 + FP8 推理量化（1 个月）"
    case quantDistillTurbo = "红队审计 + FP4/投机采样极限加速（1 个月）"
    case shipImmediately = "跳过红队与量化 · 立刻抢发上线！"

    var id: String { rawValue }

    var months: Int { self == .shipImmediately ? 0 : 1 }

    var costUSD: Double {
        switch self {
        case .deepAudit: return 320_000
        case .quantDistillTurbo: return 580_000
        case .shipImmediately: return 0
        }
    }

    var safetyDelta: Double {
        switch self {
        case .deepAudit, .quantDistillTurbo: return 14
        case .shipImmediately: return -15
        }
    }

    var regDelta: Double {
        switch self {
        case .deepAudit, .quantDistillTurbo: return -12
        case .shipImmediately: return 16
        }
    }

    var speedMultiplier: Double {
        switch self {
        case .deepAudit: return 1.25
        case .quantDistillTurbo: return 1.42
        case .shipImmediately: return 1.0
        }
    }

    var summary: String {
        switch self {
        case .deepAudit: return "耗时 1 个月 · $320K；安全 +14、监管 -12、线上 tok/s 速度 +25%"
        case .quantDistillTurbo: return "耗时 1 个月 · $580K；安全 +14、监管 -12、线上 tok/s 暴涨 +42%！"
        case .shipImmediately: return "立刻进发布会抢跑！但安全 -15、监管 +16，易引发越狱/失控丑闻"
        }
    }
}

// MARK: - Engineering Infrastructure & Agent Harness Tracks
enum InfraTrack: String, Codable, CaseIterable, Identifiable {
    case agentHarness = "Agent Harness 与工具编排"
    case inferenceStack = "推理引擎与量化栈 (vLLM/FP4)"
    case trainingInfra = "分布式训练基建 (3D并行/容错)"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .agentHarness: return "wrench.and.screwdriver.fill"
        case .inferenceStack: return "gauge.with.dots.needle.67percent"
        case .trainingInfra: return "server.rack"
        }
    }

    func nextCost(currentLevel: Int) -> Double {
        let base: Double
        switch self {
        case .agentHarness: base = 450_000
        case .inferenceStack: base = 550_000
        case .trainingInfra: base = 650_000
        }
        return base * pow(2.6, Double(currentLevel))
    }

    func minEngineers(currentLevel: Int) -> Int {
        (currentLevel + 1) * 4
    }

    func levelEffectText(level: Int) -> String {
        switch self {
        case .agentHarness:
            return "实战/Coding 等效 Elo +\(level * 14)，产品与企业客单价 +\(level * 12)%"
        case .inferenceStack:
            return "推理成本 -\(level * 11)%，AA 输出速度 +\(level * 18) tok/s"
        case .trainingInfra:
            return "集群有效 MFU +\(level * 9)%，Loss Spike 炸梯概率大幅下降"
        }
    }

    var description: String {
        switch self {
        case .agentHarness:
            return "代码沙盒、MCP 协议、浏览器操作与长程记忆编排。顶级 Harness 能让弱基座在实战榜单反杀！"
        case .inferenceStack:
            return "自研 PagedAttention、FP8/FP4 核函数与投机采样，缓解高并发推理烧钱与 HTTP 429 限流。"
        case .trainingInfra:
            return "ZeRO-3、异步容错 Checkpoint 与自动化数据清洗管线，支撑万卡集群稳定预训练。"
        }
    }
}

// MARK: - 4-Stage Self-Developed ASIC / TPU R&D
enum ASICStage: Int, Codable, CaseIterable {
    case notStarted = 0
    case rtlDesign = 1
    case tapeOut = 2
    case compilerStack = 3
    case massProduction = 4

    var title: String {
        switch self {
        case .notStarted: return "未立项"
        case .rtlDesign: return "1/4 · RTL 架构设计"
        case .tapeOut: return "2/4 · 代工流片 (Tape-out)"
        case .compilerStack: return "3/4 · 编译器与算子栈"
        case .massProduction: return "已量产部署"
        }
    }

    var nextStageCost: Double {
        switch self {
        case .notStarted: return 6_000_000
        case .rtlDesign: return 28_000_000
        case .tapeOut: return 16_000_000
        case .compilerStack: return 12_000_000
        case .massProduction: return 0
        }
    }

    var nextStageMonths: Int {
        switch self {
        case .notStarted: return 4
        case .rtlDesign: return 5
        case .tapeOut: return 4
        case .compilerStack: return 3
        case .massProduction: return 0
        }
    }

    var minInfraEngineers: Int {
        switch self {
        case .notStarted: return 16
        case .rtlDesign: return 30
        case .tapeOut: return 48
        case .compilerStack: return 65
        case .massProduction: return 0
        }
    }
}

enum ReleaseLicense: String, Codable, CaseIterable, Identifiable {
    case openSourceApache = "完全开源 (Apache 2.0)"
    case openWeights = "开放权重 (商用受限)"
    case closedAPI = "闭源 API + C端订阅"

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .openSourceApache: return "完全开源"
        case .openWeights: return "开放权重"
        case .closedAPI: return "闭源商业"
        }
    }

    var description: String {
        switch self {
        case .openSourceApache: return "引爆 GitHub Stars 与开发者声望，打击闭源对手定价，靠企业私有化部署变现。"
        case .openWeights: return "兼顾社区口碑与企业授权费，生态与收入平衡。"
        case .closedAPI: return "独享技术壁垒，按 Token 与订阅收取高额月度流水，但需承担高昂推理算力开销。"
        }
    }
}

enum PricingTier: String, Codable, CaseIterable, Identifiable {
    case aggressive = "低价倾销 (价格战)"
    case balanced = "标准定价 (均衡毛利)"
    case premium = "旗舰溢价 (高毛利)"

    var id: String { rawValue }

    var revenueMultiplier: Double {
        switch self {
        case .aggressive: return 0.68
        case .balanced: return 1.0
        case .premium: return 1.25
        }
    }

    var growthMultiplier: Double {
        switch self {
        case .aggressive: return 1.45
        case .balanced: return 1.0
        case .premium: return 0.65
        }
    }

    var blendedPricePer1M: Double {
        switch self {
        case .aggressive: return 0.85
        case .balanced: return 3.50
        case .premium: return 12.00
        }
    }
}

enum ConferenceScale: String, Codable, CaseIterable, Identifiable {
    case blogPost = "极客技术博客静默发布"
    case siliconValleyKeynote = "硅谷线下 Keynote + 直播"
    case globalMegaLaunch = "全球同步顶级发布会"

    var id: String { rawValue }

    var costUSD: Double {
        switch self {
        case .blogPost: return 0
        case .siliconValleyKeynote: return 280_000
        case .globalMegaLaunch: return 1_500_000
        }
    }

    var hypeMultiplier: Double {
        switch self {
        case .blogPost: return 1.0
        case .siliconValleyKeynote: return 1.40
        case .globalMegaLaunch: return 2.05
        }
    }

    var summary: String {
        switch self {
        case .blogPost: return "免费 · 稳健零翻车，主打开发者硬核口碑"
        case .siliconValleyKeynote: return "$280K · 媒体与 VC 聚焦，曝光大幅提升"
        case .globalMegaLaunch: return "$1.5M · 冲上全球热搜，估值与声望核爆"
        }
    }
}

enum ConferenceDemoStyle: String, Codable, CaseIterable, Identifiable {
    case liveCoding = "现场 Live Coding 实时盲测"
    case benchmarkRoast = "大屏实测跑分正面叫板 OpenAI"
    case openSourceBomb = "当场甩出开源权重 + 免费试用"

    var id: String { rawValue }

    var summary: String {
        switch self {
        case .liveCoding: return "震撼度极高（+10 声望），但有 22% 概率现场 Bug 翻车"
        case .benchmarkRoast: return "全网流量爆炸（用户 +38%），但会激怒头部对手发动反击"
        case .openSourceBomb: return "社区彻底沸腾（GitHub Stars 额外 +110%），适合拉满声望"
        }
    }
}

enum DevDayTheme: String, Codable, CaseIterable, Identifiable {
    case agentSDK = "发布 Agent SDK & Function Calling"
    case openSourceInfra = "开源底层推理加速引擎（开源周模式）"
    case apiPriceSlash = "宣布全线 API 价格腰斩 50%"
    case nextGenTeaser = "放出下一代 AGI 震撼预告片 (Teaser)"

    var id: String { rawValue }

    var costUSD: Double {
        switch self {
        case .agentSDK: return 420_000
        case .openSourceInfra: return 260_000
        case .apiPriceSlash: return 550_000
        case .nextGenTeaser: return 750_000
        }
    }

    var summary: String {
        switch self {
        case .agentSDK: return "引爆开发者生态：在役模型活跃用户 +22%，声望 +7"
        case .openSourceInfra: return "极客社区封神：GitHub Stars +18k，声望 +9"
        case .apiPriceSlash: return "血洗竞争对手：用户暴涨 +35%，重挫闭源对手声望但压低毛利"
        case .nextGenTeaser: return "拉升市场预期：VC 热度 +0.18，但若 6 个月不交货会遭反噬"
        }
    }
}


// MARK: - Model Domains (LLM + 5 Non-LLM Frontier Model Types!)
enum ModelDomain: String, Codable, CaseIterable, Identifiable {
    case llm = "大语言模型 (LLM)"
    case imageGen = "图像生成 (Diffusion / DiT)"
    case videoGen = "视频生成 (Sora / Veo 路线)"
    case audioMusic = "语音与音乐生成 (Audio / TTS)"
    case ai4Science = "科学计算 (AlphaFold / 材料)"
    case roboticsVLA = "具身机器人策略 (VLA / 控脑)"

    var id: String { rawValue }

    var shortBadge: String {
        switch self {
        case .llm: return "LLM"
        case .imageGen: return "图像生成"
        case .videoGen: return "视频生成"
        case .audioMusic: return "语音音乐"
        case .ai4Science: return "AI4Science"
        case .roboticsVLA: return "具身 VLA"
        }
    }

    var computeMultiplier: Double {
        switch self {
        case .llm: return 1.0
        case .imageGen: return 0.65
        case .videoGen: return 1.45
        case .audioMusic: return 0.55
        case .ai4Science: return 0.85
        case .roboticsVLA: return 1.15
        }
    }

    var revenueMultiplier: Double {
        switch self {
        case .llm: return 1.0
        case .imageGen: return 1.18
        case .videoGen: return 1.42
        case .audioMusic: return 1.05
        case .ai4Science: return 1.35
        case .roboticsVLA: return 1.50
        }
    }

    var summary: String {
        switch self {
        case .llm: return "通用对话、编程与推理主力，冲击 Artificial Analysis 综合天梯"
        case .imageGen: return "非 LLM · 算力需求较低，引爆开源社区 LoRA 生态与创意订阅"
        case .videoGen: return "非 LLM · 高算力消耗，自带病毒式破圈流量与影视广告高收入"
        case .audioMusic: return "非 LLM · 极速迭代低成本，播客/配音/实时音乐订阅现金牛"
        case .ai4Science: return "非 LLM · 攻克蛋白质折叠与新材料，斩获药企大单且降低监管压力"
        case .roboticsVLA: return "非 LLM · 物理世界动作控制策略，赋能人形机器人与自动驾驶大厂"
        }
    }
}

// MARK: - 6 Researchable Multimodal Capabilities (Unlocked in R&D Center, Mounted in Training!)
enum MultimodalCapability: String, Codable, CaseIterable, Identifiable {
    case nativeVision = "原生视觉理解 (VLM)"
    case realtimeVoice = "全双工实时语音交互"
    case imageCreation = "原生图像生成与精准排版"
    case physicsVideo = "物理级视频生成引擎"
    case computerUseGUI = "实时屏幕操控 (Computer Use)"
    case spatial3DVLA = "3D 空间与具身动作控制"

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .nativeVision: return "视觉VLM"
        case .realtimeVoice: return "实时语音"
        case .imageCreation: return "原生生图"
        case .physicsVideo: return "物理视频"
        case .computerUseGUI: return "GUI操控"
        case .spatial3DVLA: return "3D具身"
        }
    }

    var researchCostUSD: Double {
        switch self {
        case .nativeVision: return 650_000
        case .realtimeVoice: return 950_000
        case .imageCreation: return 1_200_000
        case .physicsVideo: return 2_800_000
        case .computerUseGUI: return 1_650_000
        case .spatial3DVLA: return 3_200_000
        }
    }

    var researchMonths: Int {
        switch self {
        case .nativeVision, .realtimeVoice: return 2
        case .imageCreation, .computerUseGUI: return 3
        case .physicsVideo, .spatial3DVLA: return 4
        }
    }

    var minResearchers: Int {
        switch self {
        case .nativeVision: return 12
        case .realtimeVoice, .imageCreation: return 20
        case .computerUseGUI: return 28
        case .physicsVideo, .spatial3DVLA: return 42
        }
    }

    /// Extra compute overhead when mounted onto a training job
    var trainingComputeOverhead: Double {
        switch self {
        case .nativeVision: return 0.14
        case .realtimeVoice: return 0.12
        case .imageCreation: return 0.18
        case .physicsVideo: return 0.30
        case .computerUseGUI: return 0.16
        case .spatial3DVLA: return 0.25
        }
    }

    var eloBonus: Int {
        switch self {
        case .nativeVision: return 20
        case .realtimeVoice: return 16
        case .imageCreation: return 15
        case .physicsVideo: return 26
        case .computerUseGUI: return 24
        case .spatial3DVLA: return 22
        }
    }

    var revenueBonusPct: Double {
        switch self {
        case .nativeVision: return 0.12
        case .realtimeVoice: return 0.18
        case .imageCreation: return 0.16
        case .physicsVideo: return 0.24
        case .computerUseGUI: return 0.20
        case .spatial3DVLA: return 0.22
        }
    }

    var summary: String {
        switch self {
        case .nativeVision: return "原生看懂图表、代码截图与文档；训练挂载后 Elo +20、收入 +12%"
        case .realtimeVoice: return "毫秒级情感语音打断交互；训练挂载后 Elo +16、C 端收入 +18%"
        case .imageCreation: return "端到端统一生图与文字渲染；训练挂载后 Elo +15、收入 +16%"
        case .physicsVideo: return "时空一致长视频生成；训练挂载后 Elo +26、引爆全网流量 (+24% 收入)"
        case .computerUseGUI: return "直接看懂桌面并操作鼠标键盘；训练挂载后 Elo +24、Coding 暴涨"
        case .spatial3DVLA: return "三维空间理解与机器人抓取控制；训练挂载后 Elo +22、收入 +22%"
        }
    }
}

struct ActiveMultimodalResearch: Codable {
    let capability: MultimodalCapability
    var monthsRemaining: Int
    let totalMonths: Int
}


// MARK: - Training Precision / Optimizer & Token Budget (Deeper Training Choices!)
enum TrainingPrecision: String, Codable, CaseIterable, Identifiable {
    case fp16Stable = "FP16 + AdamW 稳健标准"
    case bf16Balanced = "BF16 混合精度均衡"
    case fp8Aggressive = "FP8 极限省卡（高炸梯风险）"
    case muonSecondOrder = "Muon 二阶优化器（高算力 +Elo）"

    var id: String { rawValue }

    var computeMultiplier: Double {
        switch self {
        case .fp16Stable: return 1.15
        case .bf16Balanced: return 1.00
        case .fp8Aggressive: return 0.78
        case .muonSecondOrder: return 1.25
        }
    }

    var eloBonus: Double {
        switch self {
        case .fp16Stable: return 6
        case .bf16Balanced: return 0
        case .fp8Aggressive: return -8
        case .muonSecondOrder: return 24
        }
    }

    var spikeRiskDelta: Double {
        switch self {
        case .fp16Stable: return -0.05
        case .bf16Balanced: return 0.0
        case .fp8Aggressive: return 0.14
        case .muonSecondOrder: return 0.04
        }
    }

    var summary: String {
        switch self {
        case .fp16Stable: return "耗时 +15%，极低 Loss Spike 风险，Elo +6"
        case .bf16Balanced: return "行业标准精度：算力 1.0x，稳定收敛"
        case .fp8Aggressive: return "省 22% 算力，但炸梯概率暴增 +14%、质量略降 (Elo -8)"
        case .muonSecondOrder: return "前沿二阶优化：耗时 +25%，大幅抬升模型智力上限 (Elo +24)"
        }
    }
}

enum TrainingTokenBudget: String, Codable, CaseIterable, Identifiable {
    case standardChinchilla = "标准 Chinchilla 最优 (1x)"
    case overtrained2x = "极限过训练 2.5x Tokens (小模型越级)"
    case ultraLongContext = "超长上下文 1M+ 专项预训练"

    var id: String { rawValue }

    var computeMultiplier: Double {
        switch self {
        case .standardChinchilla: return 1.0
        case .overtrained2x: return 1.85
        case .ultraLongContext: return 1.45
        }
    }

    var eloBonus: Double {
        switch self {
        case .standardChinchilla: return 0
        case .overtrained2x: return 32
        case .ultraLongContext: return 18
        }
    }

    var summary: String {
        switch self {
        case .standardChinchilla: return "标准算力配比，按正常周期收敛"
        case .overtrained2x: return "总算力需求 1.85x，但大幅压榨参数潜能（Elo +32，AA 性价比极佳）"
        case .ultraLongContext: return "总算力需求 1.45x，大幅增强代码仓与长文档推理（Elo +18）"
        }
    }
}

enum TrainingDataMix: String, Codable, CaseIterable, Identifiable {
    case balanced = "均衡通用配比"
    case codeHeavy = "代码与工程仓优先"
    case mathScience = "数学定理与 STEM 优先"
    case longCtxMultilingual = "超长文与多语言增强"
    case creativeDialogue = "人类对话与写作精雕"

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .balanced: return "均衡通用"
        case .codeHeavy: return "代码专精"
        case .mathScience: return "数理专精"
        case .longCtxMultilingual: return "长文多语"
        case .creativeDialogue: return "对话文风"
        }
    }

    var eloDelta: Double {
        switch self {
        case .balanced: return 0
        case .codeHeavy: return 6
        case .mathScience: return 8
        case .longCtxMultilingual: return 10
        case .creativeDialogue: return 8
        }
    }

    var sweBoost: Double {
        switch self {
        case .codeHeavy: return 0.085
        case .mathScience: return 0.02
        default: return 0.0
        }
    }

    var mathBoost: Double {
        switch self {
        case .mathScience: return 0.095
        case .codeHeavy: return 0.015
        default: return 0.0
        }
    }

    var gpqaBoost: Double {
        switch self {
        case .mathScience: return 0.07
        case .longCtxMultilingual: return 0.03
        default: return 0.0
        }
    }

    var summary: String {
        switch self {
        case .balanced: return "通用知识/代码/数学均衡分布，各项指标无明显短板"
        case .codeHeavy: return "45% 高质量开源代码仓与 PR Diff：SWE-bench 与 AA 编程大幅飙升"
        case .mathScience: return "形式化证明、arXiv 论文与奥赛题库：MATH/GPQA 与推理深度拉满"
        case .longCtxMultilingual: return "长文档与多语言高质量精洗语料：上下文窗口升档且 Elo +10"
        case .creativeDialogue: return "精挑文学/创意与高质量对话：减少 AI 味、拉高 C 端留存与口碑"
        }
    }
}

enum TrainingRecipePreset: String, CaseIterable, Identifiable {
    case flagshipFrontier = "🏆 旗舰冲榜"
    case speedMini = "⚡️ 极速小模型"
    case reasoningSpecialist = "🧠 数理编程"
    case multimodalViral = "🎨 多模态破圈"

    var id: String { rawValue }

    var hint: String {
        switch self {
        case .flagshipFrontier: return "最高可用架构 + 最大可承接规模，直冲 AA 榜首"
        case .speedMini: return "7B/1.5B 极限过训练，主攻高 TPS 与极致低价"
        case .reasoningSpecialist: return "推理架构 + 精洗代码/数理配比，血洗 SWE 与 MATH"
        case .multimodalViral: return "自动挂载已解锁多模态模块，引爆全网流量与创收"
        }
    }
}

struct ActiveTrainingJob: Codable, Identifiable {
    let id: UUID
    var name: String
    var domain: ModelDomain = .llm
    var multimodalModules: [MultimodalCapability] = []
    let architecture: ModelArchitecture
    let scale: ParameterScale
    let dataStrategy: DataStrategy
    var dataMix: TrainingDataMix = .balanced
    var precision: TrainingPrecision = .bf16Balanced
    var tokenBudget: TrainingTokenBudget = .standardChinchilla
    let totalComputeNeeded: Double
    var completedCompute: Double
    var currentLoss: Double
    var lossHistory: [Double] = [4.2]
    var spikeIndices: [Int] = []
    var qualityAccumulation: Double
    var hadLossSpike: Bool
    var spikeMitigated: Bool = false
    var overclockActive: Bool = false
    var lrStabilized: Bool = false
    var distilledFromModelName: String? = nil
    var extraEloBonus: Int = 0
    let startYear: Int
    let startMonth: Int

    // 5-stage pipeline fields
    var stage: TrainingPipelineStage = .pretraining
    var stageMonthsRemaining: Int = 0
    var midTrainingChoice: MidTrainingStrategy? = nil
    var sftChoice: SFTStrategy? = nil
    var postTrainingChoice: PostTrainingStrategy? = nil
    var redTeamChoice: RedTeamStrategy? = nil

    var progress: Double {
        min(1.0, completedCompute / max(1.0, totalComputeNeeded))
    }

    init(
        id: UUID,
        name: String,
        domain: ModelDomain = .llm,
        multimodalModules: [MultimodalCapability] = [],
        architecture: ModelArchitecture,
        scale: ParameterScale,
        dataStrategy: DataStrategy,
        dataMix: TrainingDataMix = .balanced,
        precision: TrainingPrecision = .bf16Balanced,
        tokenBudget: TrainingTokenBudget = .standardChinchilla,
        totalComputeNeeded: Double,
        completedCompute: Double,
        currentLoss: Double,
        lossHistory: [Double] = [4.2],
        spikeIndices: [Int] = [],
        qualityAccumulation: Double,
        hadLossSpike: Bool,
        spikeMitigated: Bool = false,
        overclockActive: Bool = false,
        lrStabilized: Bool = false,
        distilledFromModelName: String? = nil,
        extraEloBonus: Int = 0,
        startYear: Int,
        startMonth: Int,
        stage: TrainingPipelineStage = .pretraining,
        stageMonthsRemaining: Int = 0,
        midTrainingChoice: MidTrainingStrategy? = nil,
        sftChoice: SFTStrategy? = nil,
        postTrainingChoice: PostTrainingStrategy? = nil,
        redTeamChoice: RedTeamStrategy? = nil
    ) {
        self.id = id
        self.name = name
        self.domain = domain
        self.multimodalModules = multimodalModules
        self.architecture = architecture
        self.scale = scale
        self.dataStrategy = dataStrategy
        self.dataMix = dataMix
        self.precision = precision
        self.tokenBudget = tokenBudget
        self.totalComputeNeeded = totalComputeNeeded
        self.completedCompute = completedCompute
        self.currentLoss = currentLoss
        self.lossHistory = lossHistory
        self.spikeIndices = spikeIndices
        self.qualityAccumulation = qualityAccumulation
        self.hadLossSpike = hadLossSpike
        self.spikeMitigated = spikeMitigated
        self.overclockActive = overclockActive
        self.lrStabilized = lrStabilized
        self.distilledFromModelName = distilledFromModelName
        self.extraEloBonus = extraEloBonus
        self.startYear = startYear
        self.startMonth = startMonth
        self.stage = stage
        self.stageMonthsRemaining = stageMonthsRemaining
        self.midTrainingChoice = midTrainingChoice
        self.sftChoice = sftChoice
        self.postTrainingChoice = postTrainingChoice
        self.redTeamChoice = redTeamChoice
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        domain = try c.decodeIfPresent(ModelDomain.self, forKey: .domain) ?? .llm
        multimodalModules = try c.decodeIfPresent([MultimodalCapability].self, forKey: .multimodalModules) ?? []
        architecture = try c.decode(ModelArchitecture.self, forKey: .architecture)
        scale = try c.decode(ParameterScale.self, forKey: .scale)
        dataStrategy = try c.decode(DataStrategy.self, forKey: .dataStrategy)
        dataMix = try c.decodeIfPresent(TrainingDataMix.self, forKey: .dataMix) ?? .balanced
        precision = try c.decodeIfPresent(TrainingPrecision.self, forKey: .precision) ?? .bf16Balanced
        tokenBudget = try c.decodeIfPresent(TrainingTokenBudget.self, forKey: .tokenBudget) ?? .standardChinchilla
        totalComputeNeeded = try c.decode(Double.self, forKey: .totalComputeNeeded)
        completedCompute = try c.decode(Double.self, forKey: .completedCompute)
        currentLoss = try c.decode(Double.self, forKey: .currentLoss)
        lossHistory = try c.decodeIfPresent([Double].self, forKey: .lossHistory) ?? [4.2, currentLoss]
        spikeIndices = try c.decodeIfPresent([Int].self, forKey: .spikeIndices) ?? []
        qualityAccumulation = try c.decode(Double.self, forKey: .qualityAccumulation)
        hadLossSpike = try c.decode(Bool.self, forKey: .hadLossSpike)
        spikeMitigated = try c.decodeIfPresent(Bool.self, forKey: .spikeMitigated) ?? false
        overclockActive = try c.decodeIfPresent(Bool.self, forKey: .overclockActive) ?? false
        lrStabilized = try c.decodeIfPresent(Bool.self, forKey: .lrStabilized) ?? false
        distilledFromModelName = try c.decodeIfPresent(String.self, forKey: .distilledFromModelName)
        extraEloBonus = try c.decodeIfPresent(Int.self, forKey: .extraEloBonus) ?? 0
        startYear = try c.decode(Int.self, forKey: .startYear)
        startMonth = try c.decode(Int.self, forKey: .startMonth)
        stage = try c.decodeIfPresent(TrainingPipelineStage.self, forKey: .stage) ?? .pretraining
        stageMonthsRemaining = try c.decodeIfPresent(Int.self, forKey: .stageMonthsRemaining) ?? 0
        midTrainingChoice = try c.decodeIfPresent(MidTrainingStrategy.self, forKey: .midTrainingChoice)
        sftChoice = try c.decodeIfPresent(SFTStrategy.self, forKey: .sftChoice)
        postTrainingChoice = try c.decodeIfPresent(PostTrainingStrategy.self, forKey: .postTrainingChoice)
        redTeamChoice = try c.decodeIfPresent(RedTeamStrategy.self, forKey: .redTeamChoice)
    }
}

struct ReleasedModel: Codable, Identifiable {
    let id: UUID
    let name: String
    var domain: ModelDomain = .llm
    var multimodalModules: [MultimodalCapability] = []
    let architecture: ModelArchitecture
    let scale: ParameterScale
    var license: ReleaseLicense
    var pricing: PricingTier
    var customApiPricePer1M: Double? = nil
    let eloScore: Int
    let benchmarks: ModelBenchmarks
    let releaseYear: Int
    let releaseMonth: Int
    var githubStars: Int
    var monthlyRevenue: Double
    var activeUsersK: Double
    var postTrainingUsed: PostTrainingStrategy = .standardRLHF
    var redTeamPassed: Bool = true
    var tokensPerSec: Double = 85.0
    var contextWindow: String = "128K"

    var effectiveApiPricePer1M: Double {
        customApiPricePer1M ?? pricing.blendedPricePer1M
    }

    var apiGrowthMultiplier: Double {
        guard let custom = customApiPricePer1M else { return pricing.growthMultiplier }
        switch custom {
        case ...0.5: return 1.80
        case ...1.5: return 1.42
        case ...5.0: return 1.00
        case ...14.0: return 0.68
        default: return 0.42
        }
    }

    var apiRevenueMultiplier: Double {
        guard let custom = customApiPricePer1M else { return pricing.revenueMultiplier }
        switch custom {
        case ...0.5: return 0.46
        case ...1.5: return 0.74
        case ...5.0: return 1.00
        case ...14.0: return 1.32
        default: return 1.65
        }
    }
}

// MARK: - 8 Frontier Hardware R&D Technologies
enum HardwareTechItem: String, Codable, CaseIterable, Identifiable {
    case opticalInterconnect = "超高速片间互联 (NVLink 级)"
    case immersionCooling = "浸没式液冷散热系统"
    case hbm4Controller = "HBM4 堆叠显存控制器"
    case cpoSiliconPhotonics = "硅光共封装互联 (CPO)"
    case edgeNPUSoC = "自研端侧 NPU 推理芯片"
    case customNVL72Rack = "高密度液冷整机柜 (NVL72 级)"
    case waferScaleEngine = "晶圆级巨型芯片 (Wafer-Scale)"
    case sovereignPackaging = "自主先进封装与国产替代工艺"

    var id: String { rawValue }

    var costUSD: Double {
        switch self {
        case .opticalInterconnect: return 1_800_000
        case .immersionCooling: return 1_400_000
        case .hbm4Controller: return 3_200_000
        case .cpoSiliconPhotonics: return 4_500_000
        case .edgeNPUSoC: return 5_200_000
        case .customNVL72Rack: return 3_800_000
        case .waferScaleEngine: return 14_000_000
        case .sovereignPackaging: return 9_500_000
        }
    }

    var months: Int {
        switch self {
        case .opticalInterconnect, .immersionCooling: return 3
        case .hbm4Controller, .customNVL72Rack, .cpoSiliconPhotonics: return 4
        case .edgeNPUSoC, .sovereignPackaging: return 5
        case .waferScaleEngine: return 6
        }
    }

    var minInfraEngineers: Int {
        switch self {
        case .opticalInterconnect, .immersionCooling: return 10
        case .hbm4Controller, .customNVL72Rack: return 20
        case .cpoSiliconPhotonics, .edgeNPUSoC: return 32
        case .sovereignPackaging: return 44
        case .waferScaleEngine: return 60
        }
    }

    var tpsBonus: Double {
        switch self {
        case .hbm4Controller: return 45
        case .cpoSiliconPhotonics: return 35
        case .waferScaleEngine: return 110
        default: return 0
        }
    }

    var summary: String {
        switch self {
        case .opticalInterconnect: return "全集群有效算力 +18%，大幅降低多机训练炸梯概率"
        case .immersionCooling: return "数据中心 PUE 骤降：GPU 月电费 -28%，现有机房电力利用率提升"
        case .hbm4Controller: return "打破显存带宽墙：所有模型 TPS +45 tok/s，推理成本 -15%"
        case .cpoSiliconPhotonics: return "光通信取代铜缆：全集群算力 +22%，所有模型 TPS +35 tok/s"
        case .edgeNPUSoC: return "授权给手机/PC/汽车厂商，每月稳定带来 +$520K 硬件专利收入"
        case .customNVL72Rack: return "单机柜算力密度翻倍：全集群算力 +20%，每月 GPU 采购配额 +50%"
        case .waferScaleEngine: return "12 寸整片晶圆级超算芯片！算力 +35%，所有模型 TPS +110 tok/s！"
        case .sovereignPackaging: return "突破先进封装卡脖子：免疫芯片出口禁令，且自研 ASIC 流片失败率减半"
        }
    }
}

// MARK: - 6 Buildable Global Supercomputing Data Centers (算力中心)
enum DataCenterSite: String, Codable, CaseIterable, Identifiable {
    case localLiquidPod = "模块化液冷算力方舱 (2 MW)"
    case icelandGeothermal = "冰岛地热自然冷源超算中心 (15 MW)"
    case memphisColossus = "孟菲斯百日速建超级集群 (60 MW)"
    case middleEastSolarHub = "中东光储主权算力港 (120 MW)"
    case texasNuclearSMR = "德州小型核电 SMR 算力基地 (300 MW)"
    case stargateGigawatt = "星际之门 GW 级超级算力工厂 (1000 MW)"

    var id: String { rawValue }

    var addedMW: Double {
        switch self {
        case .localLiquidPod: return 2.0
        case .icelandGeothermal: return 15.0
        case .memphisColossus: return 60.0
        case .middleEastSolarHub: return 120.0
        case .texasNuclearSMR: return 300.0
        case .stargateGigawatt: return 1_000.0
        }
    }

    var buildCostUSD: Double {
        switch self {
        case .localLiquidPod: return 1_100_000
        case .icelandGeothermal: return 7_500_000
        case .memphisColossus: return 24_000_000
        case .middleEastSolarHub: return 45_000_000
        case .texasNuclearSMR: return 95_000_000
        case .stargateGigawatt: return 260_000_000
        }
    }

    var buildMonths: Int {
        switch self {
        case .localLiquidPod: return 2
        case .icelandGeothermal: return 4
        case .memphisColossus: return 3
        case .middleEastSolarHub: return 5
        case .texasNuclearSMR: return 6
        case .stargateGigawatt: return 8
        }
    }

    var perkSummary: String {
        switch self {
        case .localLiquidPod: return "+2 MW 电力 · 工期仅 2 个月，快速缓解前期卡位紧张"
        case .icelandGeothermal: return "+15 MW 电力 · 地热零碳冷却，全局电费 -15%，ESG 声望 +6"
        case .memphisColossus: return "+60 MW 电力 · 3 个月极限速建，有效算力 +12%（环保监管压力 +10）"
        case .middleEastSolarHub: return "+120 MW 电力 · 开通中东合规算力通道，绕开高端 GPU 出口禁令！"
        case .texasNuclearSMR: return "+300 MW 电力 · 核电直供，全局电费再降 20%，彻底告别限电！"
        case .stargateGigawatt: return "+1000 MW (1 GW) 终极奇观 · 公司估值 +$1.8B，全集群算力 +25%！"
        }
    }
}

struct ActiveHardwareResearch: Codable {
    let hw: HardwareTechItem
    var monthsRemaining: Int
    let totalMonths: Int
}

struct ActiveDCConstruction: Codable {
    let site: DataCenterSite
    var monthsRemaining: Int
    let totalMonths: Int
}

// MARK: - Live Pretraining / Pipeline Prediction Snapshot
struct TrainingPrediction {
    let totalComputeNeeded: Double
    let estMonths: Int
    let estElo: Int
    let estAAIntel: Int
    let estAACoding: Int
    let estAAMath: Int
    let estRank: Int
    let totalBoardCount: Int
    let estTPS: Double
    let estTTFT: Double
    let estSpikeRiskPct: Int
    let estContextWindow: String
    let ablationBonusUsed: Int
    let teacherBonusUsed: Int
}

// MARK: - Internal Model Vault (Trained under Codename, Named & Launched Later!)
struct VaultedModel: Codable, Identifiable {
    let id: UUID
    let codename: String
    let domain: ModelDomain
    let multimodalModules: [MultimodalCapability]
    let architecture: ModelArchitecture
    let scale: ParameterScale
    let eloScore: Int
    let benchmarks: ModelBenchmarks
    let postTrainingUsed: PostTrainingStrategy
    let redTeamPassed: Bool
    let tokensPerSec: Double
    let contextWindow: String
    let completedYear: Int
    let completedMonth: Int
    var dataMix: TrainingDataMix? = nil
    var distilledFrom: String? = nil
}

// MARK: - PR Campaigns, Standalone Press Conferences & Media Interviews
enum PRCampaignType: String, Codable, CaseIterable, Identifiable {
    case arenaStealthTest = "神秘马甲上线 Arena 匿名盲测"
    case mediaBriefing = "全球科技媒体预热吹风会"
    case counterLaunchBlitz = "狙击竞品发布会 · 全网热搜霸屏"

    var id: String { rawValue }

    var costUSD: Double {
        switch self {
        case .arenaStealthTest: return 90_000
        case .mediaBriefing: return 260_000
        case .counterLaunchBlitz: return 520_000
        }
    }

    var hypeBonus: Double {
        switch self {
        case .arenaStealthTest: return 0.35
        case .mediaBriefing: return 0.55
        case .counterLaunchBlitz: return 0.85
        }
    }

    var summary: String {
        switch self {
        case .arenaStealthTest: return "$90K · 致敬 gpt2-chatbot 神秘盲测！下一次模型发布热度 +35%，引爆 Reddit/X 猜想"
        case .mediaBriefing: return "$260K · 下一次发布会热度 +55%、声望 +5、VC 热度 +0.08"
        case .counterLaunchBlitz: return "$520K · 下一次发布会热度 +85%、声望 +7，并直接压制头部竞品声望"
        }
    }
}

enum PressConferenceTopic: String, Codable, CaseIterable, Identifiable {
    case vaultTeaser = "展示内部冷库秘密模型 Demo 预告片"
    case infraFlex = "公布超级算力中心与硬件自研进展"
    case safetyManifesto = "发布企业级 AI 安全白皮书与治理承诺"

    var id: String { rawValue }

    var costUSD: Double {
        switch self {
        case .vaultTeaser: return 220_000
        case .infraFlex: return 260_000
        case .safetyManifesto: return 180_000
        }
    }

    var summary: String {
        switch self {
        case .vaultTeaser: return "需冷库中至少存有 1 款模型；大幅拉高下一次发布热度 +45% 与估值预期"
        case .infraFlex: return "向华尔街与开发者亮肌肉：声望 +6、VC 热度 +0.10，拉升市场信心"
        case .safetyManifesto: return "主动向监管与企业释出善意：政府监管压力 -16、安全对齐 +8、声望 +5"
        }
    }
}

enum InterviewOutlet: String, Codable, CaseIterable, Identifiable {
    case lexPodcast = "Lex Fridman 3 小时深度播客"
    case bloombergWSJ = "Bloomberg / 华尔街日报头版专访"
    case wiredVerge = "Wired / The Verge 封面人物特写"
    case latePostCN = "晚点 LatePost / 极客公园深度对话"

    var id: String { rawValue }

    var question: String {
        switch self {
        case .lexPodcast: return "“你们是在单纯堆算力，还是在架构和后训练上发现了通往 AGI 的新规律？”"
        case .bloombergWSJ: return "“全行业都在烧几十亿美元买卡，你们如何向华尔街证明这不是一场巨大的估值泡沫？”"
        case .wiredVerge: return "“如果你们的新模型导致大规模白领岗位消失甚至出现安全失控，谁来负责？”"
        case .latePostCN: return "“面对算力封锁与巨头围剿，你们凭什么吸引全球最顶尖的年轻研究员加入？”"
        }
    }
}

enum InterviewStance: String, Codable, CaseIterable, Identifiable {
    case visionaryHype = "硬核画饼：“通用 AGI 就在眼前，算力就是新石油！”"
    case humbleEngineering = "务实极客：“用真实代码、跑分和开源生态说话。”"
    case aggressiveRival = "正面开炮：“某些闭源巨头已经沦为傲慢的守旧派！”"

    var id: String { rawValue }

    var summary: String {
        switch self {
        case .visionaryHype: return "VC 热度 +0.12、估值预期看涨，但略微增加监管压力 (+5)"
        case .humbleEngineering: return "稳健零翻车：声望 +6、GitHub Stars +3500、团队士气 +5"
        case .aggressiveRival: return "全网流量爆炸（Stars +6500、发布热度 +25%），但可能激怒对手反击"
        }
    }
}
