import Foundation

enum ModelArchitecture: String, Codable, CaseIterable, Identifiable {
    case lstm = "LSTM / Seq2Seq"
    case transformerDense = "Transformer (Dense)"
    case transformerRLHF = "Transformer + RLHF"
    case sparseMoE = "Sparse MoE"
    case reasoningRL = "Reasoning RL (o1范式)"

    var id: String { rawValue }

    var qualityMultiplier: Double {
        switch self {
        case .lstm: return 0.72
        case .transformerDense: return 1.00
        case .transformerRLHF: return 1.22
        case .sparseMoE: return 1.38
        case .reasoningRL: return 1.62
        }
    }

    var computeEfficiency: Double {
        switch self {
        case .lstm: return 1.0
        case .transformerDense: return 0.95
        case .transformerRLHF: return 0.85
        case .sparseMoE: return 1.35
        case .reasoningRL: return 0.80
        }
    }

    var description: String {
        switch self {
        case .lstm: return "2017 年前的循环神经网络，适合小规模翻译与文本任务。"
        case .transformerDense: return "自注意力机制彻底改变序列建模，Scaling Law 的基石。"
        case .transformerRLHF: return "引入人类反馈强化学习，实现对齐与对话爆发。"
        case .sparseMoE: return "稀疏混合专家架构，大幅降低训练与推理成本。"
        case .reasoningRL: return "通过强化学习扩展推理时思考链（CoT），攻克数学与编程。"
        }
    }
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
        case .p100M: return 12
        case .p1B: return 60
        case .p7B: return 280
        case .p70B: return 1_800
        case .p175B: return 6_500
        case .p405B: return 18_000
        case .p1T: return 55_000
        }
    }

    var baseEloPotential: Double {
        switch self {
        case .p100M: return 860
        case .p1B: return 950
        case .p7B: return 1060
        case .p70B: return 1185
        case .p175B: return 1265
        case .p405B: return 1345
        case .p1T: return 1435
        }
    }

    var inferenceCostFactor: Double {
        switch self {
        case .p100M: return 0.2
        case .p1B: return 0.5
        case .p7B: return 1.2
        case .p70B: return 4.0
        case .p175B: return 9.0
        case .p405B: return 18.0
        case .p1T: return 36.0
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
        case .webCrawl: return 35_000
        case .curatedCode: return 180_000
        case .licensedData: return 850_000
        case .syntheticFlywheel: return 420_000
        }
    }

    var eloBonus: Double {
        switch self {
        case .webCrawl: return -15
        case .curatedCode: return 28
        case .licensedData: return 55
        case .syntheticFlywheel: return 75
        }
    }

    var summary: String {
        switch self {
        case .webCrawl: return "成本极低，但噪声大、模型上限偏低"
        case .curatedCode: return "性价比最高，逻辑与编程能力提升明显"
        case .licensedData: return "合规无版权诉讼风险，综合语料质量顶级"
        case .syntheticFlywheel: return "需已有高分模型蒸馏生成，上限极高"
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
        case .closedAPI: return "独享技术壁垒，按 Token 与订阅收取高额月度流水，但需承担推理算力开销。"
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
        case .aggressive: return 0.72
        case .balanced: return 1.0
        case .premium: return 1.28
        }
    }

    var growthMultiplier: Double {
        switch self {
        case .aggressive: return 1.50
        case .balanced: return 1.0
        case .premium: return 0.70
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
        case .siliconValleyKeynote: return 220_000
        case .globalMegaLaunch: return 1_100_000
        }
    }

    var hypeMultiplier: Double {
        switch self {
        case .blogPost: return 1.0
        case .siliconValleyKeynote: return 1.45
        case .globalMegaLaunch: return 2.15
        }
    }

    var summary: String {
        switch self {
        case .blogPost: return "免费 · 稳健零翻车，主打开发者硬核口碑"
        case .siliconValleyKeynote: return "$220K · 媒体与 VC 聚焦，曝光大幅提升"
        case .globalMegaLaunch: return "$1.1M · 冲上全球热搜，估值与声望核爆"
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
        case .liveCoding: return "震撼度极高（+10 声望），但有 18% 概率现场 Bug 翻车"
        case .benchmarkRoast: return "全网流量爆炸（用户 +40%），但会激怒头部竞争对手"
        case .openSourceBomb: return "社区彻底沸腾（GitHub Stars 额外 +120%），适合拉满声望"
        }
    }
}

// MARK: - Annual DevDay / Developer Summit Themes
enum DevDayTheme: String, Codable, CaseIterable, Identifiable {
    case agentSDK = "发布 Agent SDK & Function Calling"
    case openSourceInfra = "开源底层推理加速引擎（开源周模式）"
    case apiPriceSlash = "宣布全线 API 价格腰斩 50%"
    case nextGenTeaser = "放出下一代 AGI 震撼预告片 (Teaser)"

    var id: String { rawValue }

    var costUSD: Double {
        switch self {
        case .agentSDK: return 350_000
        case .openSourceInfra: return 200_000
        case .apiPriceSlash: return 450_000
        case .nextGenTeaser: return 600_000
        }
    }

    var summary: String {
        switch self {
        case .agentSDK: return "引爆开发者生态：在役模型活跃用户 +25%，声望 +8"
        case .openSourceInfra: return "极客社区封神：GitHub Stars +22k，声望 +10"
        case .apiPriceSlash: return "血洗竞争对手：用户暴涨 +40%，直接重挫闭源对手声望"
        case .nextGenTeaser: return "画饼拉满估值：VC 市场热度 +0.25，公司估值显著上扬"
        }
    }
}

struct ActiveTrainingJob: Codable, Identifiable {
    let id: UUID
    var name: String
    let architecture: ModelArchitecture
    let scale: ParameterScale
    let dataStrategy: DataStrategy
    let totalComputeNeeded: Double
    var completedCompute: Double
    var currentLoss: Double
    var qualityAccumulation: Double
    var hadLossSpike: Bool
    let startYear: Int
    let startMonth: Int

    var progress: Double {
        min(1.0, completedCompute / max(1.0, totalComputeNeeded))
    }
}

struct ReleasedModel: Codable, Identifiable {
    let id: UUID
    let name: String
    let architecture: ModelArchitecture
    let scale: ParameterScale
    var license: ReleaseLicense
    var pricing: PricingTier
    let eloScore: Int
    let benchmarks: ModelBenchmarks
    let releaseYear: Int
    let releaseMonth: Int
    var githubStars: Int
    var monthlyRevenue: Double
    var activeUsersK: Double
}
