import Foundation

// MARK: - Starting Era Choice (默认 2017.01 Transformer 前夜，也支持自由选择节点)
enum StartEra: String, Codable, CaseIterable, Identifiable {
    case preTransformer2017 = "2017.01 · Transformer 前夜"
    case gpt3Era2020 = "2020.06 · GPT-3 大模型元年"
    case chatgptEve2022 = "2022.09 · ChatGPT 核爆前夕"

    var id: String { rawValue }

    var startYear: Int {
        switch self {
        case .preTransformer2017: return 2017
        case .gpt3Era2020: return 2020
        case .chatgptEve2022: return 2022
        }
    }

    var startMonth: Int {
        switch self {
        case .preTransformer2017: return 1
        case .gpt3Era2020: return 6
        case .chatgptEve2022: return 9
        }
    }

    var summary: String {
        switch self {
        case .preTransformer2017: return "推荐！从 LSTM 起步，5 个月后亲历 Transformer 论文引爆全行业"
        case .gpt3Era2020: return "跳过早期探索，直接携带 Transformer 与 A100 进入百亿参数竞赛"
        case .chatgptEve2022: return "高强度快节奏！开局 2 个月后直面 ChatGPT 核爆与芯片禁令"
        }
    }
}

// MARK: - Company Strategic Focus (可随时切换的研发战略方向)
enum CompanyFocus: String, Codable, CaseIterable, Identifiable {
    case generalAGI = "通用基座 AGI"
    case codingAgent = "极致代码与 Agent"
    case reasoningMath = "深度推理与科学"
    case multimodalWorld = "多模态与世界模型"

    var id: String { rawValue }

    var bonusText: String {
        switch self {
        case .generalAGI: return "综合 Arena Elo 上限 +25，VC 估值最受青睐"
        case .codingAgent: return "开发者付费与 API 收入 +22%，GitHub Stars 增长加快"
        case .reasoningMath: return "强化学习与架构突破概率 +15%，学术声望增速翻倍"
        case .multimodalWorld: return "发布会曝光热度 +30%，C 端用户增长 +25%"
        }
    }

    var eloBonus: Int {
        switch self {
        case .generalAGI: return 25
        case .codingAgent: return 10
        case .reasoningMath: return 15
        case .multimodalWorld: return 8
        }
    }
}

// MARK: - Company Work Culture (公司文化与节奏)
enum CompanyCulture: String, Codable, CaseIterable, Identifiable {
    case hardcore996 = "极限冲刺 (996)"
    case siliconBalanced = "硅谷工程师文化"
    case openUtopia = "学术开源乌托邦"

    var id: String { rawValue }

    var speedMultiplier: Double {
        switch self {
        case .hardcore996: return 1.24
        case .siliconBalanced: return 1.00
        case .openUtopia: return 0.90
        }
    }

    var summary: String {
        switch self {
        case .hardcore996: return "训练与研发速度 +24%，但每月有小概率流失疲劳员工"
        case .siliconBalanced: return "研发效率与团队稳定度完美平衡，无额外副作用"
        case .openUtopia: return "开源 Stars +25%、招聘费 -15%，但迭代节奏略慢"
        }
    }
}

// MARK: - Negotiation Types (谈判对象)
enum NegotiationPartner: String, Codable, CaseIterable, Identifiable {
    case tierOneVC = "顶级风投 (Sequoia / a16z)"
    case cloudGiant = "云巨头战略投资 (Microsoft / Google / AWS)"
    case sovereignFund = "主权与产业资本 (软银 / 中东主权基金)"
    case nvidiaSupply = "NVIDIA 算力配额谈判"
    case enterpriseDeal = "世界 500 强私有化大单谈判"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .tierOneVC: return "高估值溢价，但对股权稀释和业绩指标非常精明"
        case .cloudGiant: return "除现金外附赠海量免费云算力额度，适合缺卡期"
        case .sovereignFund: return "单笔资金体量最大，容忍度高，但需要高声望背书"
        case .nvidiaSupply: return "直接找老黄团队谈批量 GPU 采购折扣，降低算力成本"
        case .enterpriseDeal: return "向头部大企业推销年度私有化模型部署合约，快速回血现金"
        }
    }

    var isFunding: Bool {
        switch self {
        case .tierOneVC, .cloudGiant, .sovereignFund: return true
        default: return false
        }
    }
}

// MARK: - Founder Origin (国籍/成长背景)
enum FounderOrigin: String, Codable, CaseIterable, Identifiable {
    case china = "中国"
    case usa = "美国"
    case japan = "日本"
    case europe = "欧洲"
    case singapore = "新加坡"

    var id: String { rawValue }

    var flag: String {
        switch self {
        case .china: return "🇨🇳"
        case .usa: return "🇺🇸"
        case .japan: return "🇯🇵"
        case .europe: return "🇪🇺"
        case .singapore: return "🇸🇬"
        }
    }

    var bonusSummary: String {
        switch self {
        case .china: return "中文语料与工程迭代 +12%，华人顶级算法圈人脉"
        case .usa: return "硅谷顶级 VC 人脉 +15%，英文语料天然优势"
        case .japan: return "企业级精细化交付 +15%，硬件供应链合作稳健"
        case .europe: return "开源与学术圈声望 +15%，科研人才吸引力增强"
        case .singapore: return "跨国合规与算力通道 +12%，全球化融资无障碍"
        }
    }

    var researchMultiplier: Double {
        switch self {
        case .china: return 1.06
        case .usa: return 1.04
        case .japan: return 1.02
        case .europe: return 1.10
        case .singapore: return 1.03
        }
    }

    var fundingMultiplier: Double {
        switch self {
        case .china: return 1.0
        case .usa: return 1.15
        case .japan: return 1.0
        case .europe: return 0.95
        case .singapore: return 1.10
        }
    }
}

// MARK: - Founder Background (主角过往履历)
enum FounderBackground: String, Codable, CaseIterable, Identifiable {
    case bigTechResearcher = "大厂核心研究员"
    case phdDropout = "顶校博士辍学"
    case serialFounder = "连续创业者"
    case openSourceLegend = "开源社区大神"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .bigTechResearcher: return "brain.head.profile"
        case .phdDropout: return "graduationcap.fill"
        case .serialFounder: return "briefcase.fill"
        case .openSourceLegend: return "chevron.left.forwardslash.chevron.right"
        }
    }

    var summary: String {
        switch self {
        case .bigTechResearcher: return "前 Google Brain / FAIR 背景，初始声望高，科研速度 +15%"
        case .phdDropout: return "极致省钱、架构直觉敏锐，初期团队薪资 -20%，突破概率高"
        case .serialFounder: return "自带 $1.8M 启动资金，融资估值 +20%，谈判桌天然占优"
        case .openSourceLegend: return "自带 12k GitHub Stars，开源路线爆发力 +35%，极易吸引极客"
        }
    }

    var startingCash: Double {
        switch self {
        case .bigTechResearcher: return 900_000
        case .phdDropout: return 450_000
        case .serialFounder: return 1_800_000
        case .openSourceLegend: return 650_000
        }
    }

    var startingReputation: Double {
        switch self {
        case .bigTechResearcher: return 22
        case .phdDropout: return 10
        case .serialFounder: return 18
        case .openSourceLegend: return 20
        }
    }

    var startingStars: Int {
        switch self {
        case .openSourceLegend: return 12_000
        case .bigTechResearcher: return 2_500
        case .phdDropout: return 1_200
        case .serialFounder: return 500
        }
    }
}

// MARK: - Company HQ Location (公司注册与研发总部)
enum HQLocation: String, Codable, CaseIterable, Identifiable {
    case siliconValley = "旧金山 / 硅谷"
    case beijingHangzhou = "北京 / 杭州"
    case london = "伦敦"
    case tokyo = "东京"
    case singapore = "新加坡"

    var id: String { rawValue }

    var shortName: String {
        switch self {
        case .siliconValley: return "硅谷"
        case .beijingHangzhou: return "京杭"
        case .london: return "伦敦"
        case .tokyo: return "东京"
        case .singapore: return "新加坡"
        }
    }

    var salaryMultiplier: Double {
        switch self {
        case .siliconValley: return 1.55
        case .beijingHangzhou: return 0.65
        case .london: return 1.15
        case .tokyo: return 0.90
        case .singapore: return 1.20
        }
    }

    var vcMultiplier: Double {
        switch self {
        case .siliconValley: return 1.45
        case .beijingHangzhou: return 1.05
        case .london: return 0.95
        case .tokyo: return 0.90
        case .singapore: return 1.15
        }
    }

    var engineeringSpeedMultiplier: Double {
        switch self {
        case .siliconValley: return 1.15
        case .beijingHangzhou: return 1.22
        case .london: return 1.12
        case .tokyo: return 1.00
        case .singapore: return 1.05
        }
    }

    var affectedByUSChipBan: Bool {
        self == .beijingHangzhou
    }

    var summary: String {
        switch self {
        case .siliconValley: return "顶级 VC 融资 +45%、无算力限制；但薪资 1.55x、挖人极卷"
        case .beijingHangzhou: return "薪资仅 0.65x、工程迭代极快；2022.10 后受高端芯片禁令影响"
        case .london: return "学术底蕴深厚（毗邻 DeepMind），欧洲补贴稳健，融资偏保守"
        case .tokyo: return "B 端企业付费意愿高、算力通道稳健、运营成本可控"
        case .singapore: return "亚太算力枢纽、无禁令、税率低，全球化与跨境融资便利"
        }
    }
}

// MARK: - Founder Talents (主角双天赋)
enum FounderTalent: String, Codable, CaseIterable, Identifiable {
    case archIntuition = "架构直觉"
    case computeAlchemist = "算力魔术师"
    case visionaryPitcher = "画饼大师"
    case productGod = "产品教父"
    case openSourceEvangelist = "开源布道师"
    case talentMagnet = "挖人专家"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .archIntuition: return "cpu.fill"
        case .computeAlchemist: return "bolt.fill"
        case .visionaryPitcher: return "chart.line.uptrend.xyaxis"
        case .productGod: return "sparkles"
        case .openSourceEvangelist: return "star.circle.fill"
        case .talentMagnet: return "person.2.wave.2.fill"
        }
    }

    var detail: String {
        switch self {
        case .archIntuition: return "模型训练上限 +8%，更低概率遭遇 Loss 发散炸梯"
        case .computeAlchemist: return "集群算力利用率 (MFU) +25%，显卡与电费成本 -20%"
        case .visionaryPitcher: return "融资谈判估值 +35%，全球发布会热度与曝光翻倍"
        case .productGod: return "C 端付费转化与 API 留存 +30%，月度收入显著提升"
        case .openSourceEvangelist: return "开源模型 Star 与社区贡献 +40%，附带免费数据飞轮"
        case .talentMagnet: return "招聘费用 -25%，从竞争对手挖角核心大牛成功率翻倍"
        }
    }
}

// MARK: - GPU Hardware Tiers
enum GPUType: String, Codable, CaseIterable, Identifiable {
    case gtx1080Ti = "GTX 1080 Ti"
    case teslaP100 = "NVIDIA Tesla P100"
    case teslaV100 = "NVIDIA Tesla V100"
    case a100 = "NVIDIA A100 80GB"
    case h100 = "NVIDIA H100 SXM"
    case b200 = "NVIDIA Blackwell B200"
    case rubin = "NVIDIA Vera Rubin R100"

    var id: String { rawValue }

    var unlockYear: Int {
        switch self {
        case .gtx1080Ti: return 2017
        case .teslaP100: return 2017
        case .teslaV100: return 2017
        case .a100: return 2020
        case .h100: return 2022
        case .b200: return 2024
        case .rubin: return 2026
        }
    }

    var unlockMonth: Int {
        switch self {
        case .gtx1080Ti: return 1
        case .teslaP100: return 1
        case .teslaV100: return 5
        case .a100: return 5
        case .h100: return 3
        case .b200: return 12
        case .rubin: return 3
        }
    }

    var computeUnits: Double {
        switch self {
        case .gtx1080Ti: return 1.0
        case .teslaP100: return 1.8
        case .teslaV100: return 6.0
        case .a100: return 18.0
        case .h100: return 55.0
        case .b200: return 140.0
        case .rubin: return 320.0
        }
    }

    var basePriceUSD: Double {
        switch self {
        case .gtx1080Ti: return 850
        case .teslaP100: return 5_500
        case .teslaV100: return 10_500
        case .a100: return 16_000
        case .h100: return 34_000
        case .b200: return 48_000
        case .rubin: return 72_000
        }
    }

    var monthlyPowerCostUSD: Double {
        switch self {
        case .gtx1080Ti: return 35
        case .teslaP100: return 80
        case .teslaV100: return 140
        case .a100: return 260
        case .h100: return 450
        case .b200: return 750
        case .rubin: return 1_150
        }
    }

    var subjectToExportBan: Bool {
        switch self {
        case .a100, .h100, .b200, .rubin: return true
        default: return false
        }
    }

    /// Real data-center power draw per GPU (including networking & cooling PUE) in MW
    var powerMW: Double {
        switch self {
        case .gtx1080Ti: return 0.00035
        case .teslaP100: return 0.00045
        case .teslaV100: return 0.00055
        case .a100: return 0.00080
        case .h100: return 0.00120
        case .b200: return 0.00200
        case .rubin: return 0.00320
        }
    }

    /// Global monthly supply allocation cap per company (TSMC CoWoS bottleneck)
    var monthlySupplyCap: Int {
        switch self {
        case .gtx1080Ti: return 64
        case .teslaP100: return 48
        case .teslaV100: return 32
        case .a100: return 24
        case .h100: return 16
        case .b200: return 12
        case .rubin: return 8
        }
    }

    var badgeText: String {
        switch self {
        case .gtx1080Ti: return "11GB · 极客起步"
        case .teslaP100: return "16GB · Pascal"
        case .teslaV100: return "32GB · Tensor Core"
        case .a100: return "80GB · 大模型主力"
        case .h100: return "80GB · FP8 核弹"
        case .b200: return "192GB · 百万卡时代"
        case .rubin: return "288GB HBM4 · 推理工厂"
        }
    }
}

// MARK: - Funding Rounds
enum FundingStage: Int, Codable, CaseIterable {
    case bootstrap = 0
    case seed = 1
    case seriesA = 2
    case seriesB = 3
    case seriesC = 4
    case megaRound = 5
    case ipo = 6

    var title: String {
        switch self {
        case .bootstrap: return "自筹起步"
        case .seed: return "天使 / Seed 轮"
        case .seriesA: return "A 轮融资"
        case .seriesB: return "B 轮融资"
        case .seriesC: return "C 轮融资"
        case .megaRound: return "巨额战略轮"
        case .ipo: return "IPO 敲钟上市"
        }
    }

    var nextStage: FundingStage? {
        FundingStage(rawValue: rawValue + 1)
    }

    var equityDilution: Double {
        switch self {
        case .bootstrap: return 0.0
        case .seed: return 0.14
        case .seriesA: return 0.16
        case .seriesB: return 0.14
        case .seriesC: return 0.12
        case .megaRound: return 0.10
        case .ipo: return 0.08
        }
    }

    var minReputation: Double {
        switch self {
        case .bootstrap: return 0
        case .seed: return 10
        case .seriesA: return 26
        case .seriesB: return 45
        case .seriesC: return 65
        case .megaRound: return 80
        case .ipo: return 92
        }
    }
}
