import Foundation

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
        case .serialFounder: return "自带 $1.8M 启动资金，融资估值 +20%，商业变现更快"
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
        case .visionaryPitcher: return "融资估值 +35%，新品发布会热度与曝光翻倍"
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

    var id: String { rawValue }

    var unlockYear: Int {
        switch self {
        case .gtx1080Ti: return 2017
        case .teslaP100: return 2017
        case .teslaV100: return 2017
        case .a100: return 2020
        case .h100: return 2022
        case .b200: return 2024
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
        }
    }

    /// Relative training compute power (FP16/BF16 Tensor TFLOPS equivalent unit)
    var computeUnits: Double {
        switch self {
        case .gtx1080Ti: return 1.0
        case .teslaP100: return 1.8
        case .teslaV100: return 6.0
        case .a100: return 18.0
        case .h100: return 55.0
        case .b200: return 140.0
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
        }
    }

    var subjectToExportBan: Bool {
        switch self {
        case .a100, .h100, .b200: return true
        default: return false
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
