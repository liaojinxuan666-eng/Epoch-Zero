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

// MARK: - Stock Exchange for IPO
enum StockExchange: String, Codable, CaseIterable, Identifiable {
    case nasdaq = "纳斯达克 (NASDAQ)"
    case nyse = "纽交所 (NYSE)"
    case hkex = "港交所 (HKEX)"

    var id: String { rawValue }

    var shortCode: String {
        switch self {
        case .nasdaq: return "NASDAQ"
        case .nyse: return "NYSE"
        case .hkex: return "HKEX"
        }
    }

    var valuationMultiplier: Double {
        switch self {
        case .nasdaq: return 1.15
        case .nyse: return 1.05
        case .hkex: return 1.00
        }
    }

    var summary: String {
        switch self {
        case .nasdaq: return "全球科技股圣地：IPO 估值溢价 +15%，但股价波动更剧烈"
        case .nyse: return "老牌机构云集：IPO 估值溢价 +5%，市值走势更稳健抗跌"
        case .hkex: return "亚太科技金融枢纽：合规友好（监管压力 -8），吸引主权基金"
        }
    }
}

// MARK: - Founder Talents (12 项创始人核心天赋，可自由定制数量)
enum FounderTalent: String, Codable, CaseIterable, Identifiable {
    case archIntuition = "架构直觉"
    case computeAlchemist = "算力魔术师"
    case visionaryPitcher = "画饼大师"
    case productGod = "产品教父"
    case openSourceEvangelist = "开源布道师"
    case talentMagnet = "挖人专家"
    case policyDiplomat = "政商公关大师"
    case siliconArchitect = "芯片架构狂人"
    case multimodalPioneer = "多模态先驱"
    case wallStreetShark = "华尔街操盘手"
    case alignmentSage = "安全对齐宗师"
    case viralMarketer = "宣发造势鬼才"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .archIntuition: return "cpu.fill"
        case .computeAlchemist: return "bolt.fill"
        case .visionaryPitcher: return "chart.line.uptrend.xyaxis"
        case .productGod: return "sparkles"
        case .openSourceEvangelist: return "star.circle.fill"
        case .talentMagnet: return "person.2.wave.2.fill"
        case .policyDiplomat: return "building.columns.fill"
        case .siliconArchitect: return "memorychip.fill"
        case .multimodalPioneer: return "eye.circle.fill"
        case .wallStreetShark: return "dollarsign.circle.fill"
        case .alignmentSage: return "shield.checkered"
        case .viralMarketer: return "megaphone.fill"
        }
    }

    var detail: String {
        switch self {
        case .archIntuition: return "模型训练上限 +5%，更低概率遭遇 Loss 发散炸梯"
        case .computeAlchemist: return "集群算力利用率 (MFU) +18%，显卡采购与电费 -15%"
        case .visionaryPitcher: return "融资谈判估值 +25%，全球发布会曝光大幅提升"
        case .productGod: return "C 端付费转化与 API 留存 +25%，月度收入显著提升"
        case .openSourceEvangelist: return "开源模型 Star 与社区贡献 +40%，附带开源口碑飞轮"
        case .talentMagnet: return "招聘与传奇科学家签字费 -20%，更容易组建梦之队"
        case .policyDiplomat: return "政府监管压力增速降低，安全合规审计费用 -30%"
        case .siliconArchitect: return "硬件技术与自研 ASIC 成本 -25%，流片成功率大幅提高"
        case .multimodalPioneer: return "多模态研发成本 -30%，非 LLM 赛道模型收入额外 +20%"
        case .wallStreetShark: return "IPO 募资与上市估值 +22%，二级市场市值表现更强势"
        case .alignmentSage: return "开局安全对齐 +20，大幅降低 AI 失控事故触发概率"
        case .viralMarketer: return "宣发造势与媒体专访热度 +40%，公关活动费用 -30%"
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
    case feynman = "NVIDIA Feynman F200"
    case ascend910B = "华为昇腾 Ascend 910B"
    case amdMI300X = "AMD Instinct MI300X"
    case ascend910C = "华为昇腾 Ascend 910C"
    case ascend920 = "华为昇腾 Ascend 920"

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
        case .feynman: return 2028
        case .ascend910B: return 2023
        case .amdMI300X: return 2023
        case .ascend910C: return 2025
        case .ascend920: return 2026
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
        case .feynman: return 6
        case .ascend910B: return 8
        case .amdMI300X: return 12
        case .ascend910C: return 3
        case .ascend920: return 9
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
        case .feynman: return 720.0
        case .ascend910B: return 36.0
        case .amdMI300X: return 62.0
        case .ascend910C: return 92.0
        case .ascend920: return 185.0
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
        case .feynman: return 108_000
        case .ascend910B: return 15_500
        case .amdMI300X: return 24_000
        case .ascend910C: return 26_000
        case .ascend920: return 42_000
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
        case .feynman: return 1_650
        case .ascend910B: return 340
        case .amdMI300X: return 500
        case .ascend910C: return 540
        case .ascend920: return 820
        }
    }

    var subjectToExportBan: Bool {
        switch self {
        case .a100, .h100, .b200, .rubin, .feynman, .amdMI300X: return true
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
        case .feynman: return 0.00480
        case .ascend910B: return 0.00095
        case .amdMI300X: return 0.00130
        case .ascend910C: return 0.00145
        case .ascend920: return 0.00210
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
        case .feynman: return 6
        case .ascend910B: return 24
        case .amdMI300X: return 20
        case .ascend910C: return 18
        case .ascend920: return 14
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
        case .feynman: return "512GB HBM4e · 硅光超算"
        case .ascend910B: return "64GB · 国产无禁令 · 京杭补贴"
        case .amdMI300X: return "192GB HBM3 · 大显存性价比"
        case .ascend910C: return "128GB · 国产万卡主力 · 京杭补贴"
        case .ascend920: return "256GB · 国产旗舰算力 · 京杭补贴"
        }
    }

    var isHuaweiDomestic: Bool {
        switch self {
        case .ascend910B, .ascend910C, .ascend920: return true
        default: return false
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

// MARK: - 24 Company Milestones & Achievements
enum GameMilestone: String, Codable, CaseIterable, Identifiable {
    case firstModel = "first_model"
    case firstB2BDeal = "first_b2b_deal"
    case techGiantPartner = "tech_giant_partner"
    case millionSubClub = "million_sub_club"
    case fiveNinesSLA = "five_nines_sla"
    case firstAcquisition = "first_acquisition"
    case rivalSwallower = "rival_swallower"
    case ethicsSurvivor = "ethics_survivor"
    case esopGenerous = "esop_generous"
    case openSource100k = "oss_100k"
    case arenaKing = "arena_king"
    case unicorn1B = "unicorn_1b"
    case decacorn10B = "decacorn_10b"
    case ipoBell = "ipo_bell"
    case customASIC = "custom_asic"
    case stargateGW = "stargate_gw"
    case dreamTeam3 = "dream_team_3"
    case speedDemon300 = "speed_demon_300"
    case multimodalEmpire = "multimodal_empire"
    case millionMRR = "million_mrr"
    case scienceBreakthrough = "science_breakthrough"
    case surviveChipBan = "survive_chip_ban"
    case safetyExemplar = "safety_exemplar"
    case agiSingularity = "agi_singularity"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstModel: return "Hello, World!"
        case .firstB2BDeal: return "B 端破冰签约"
        case .techGiantPartner: return "巨头生态底座"
        case .millionSubClub: return "超级订阅机器"
        case .fiveNinesSLA: return "高可用 SLA 标杆"
        case .firstAcquisition: return "战略并购首单"
        case .rivalSwallower: return "吞并行业巨头"
        case .ethicsSurvivor: return "伦理危机破局者"
        case .esopGenerous: return "硅谷良心期权"
        case .openSource100k: return "GitHub 开源传奇"
        case .arenaKing: return "登顶全球 Arena #1"
        case .unicorn1B: return "十亿美元独角兽"
        case .decacorn10B: return "百亿美金十角兽"
        case .ipoBell: return "敲钟上市 (IPO)"
        case .customASIC: return "芯片自主破封锁"
        case .stargateGW: return "点亮星际之门 (GW)"
        case .dreamTeam3: return "梦之队集结"
        case .speedDemon300: return "极速推理之王"
        case .multimodalEmpire: return "全模态矩阵"
        case .millionMRR: return "百万月流水机器"
        case .scienceBreakthrough: return "AI 造福人类"
        case .surviveChipBan: return "禁令突围者"
        case .safetyExemplar: return "对齐灯塔"
        case .agiSingularity: return "奇点纪元定义者"
        }
    }

    var detail: String {
        switch self {
        case .firstModel: return "成功训练并正式发布你的第一款 AI 模型"
        case .firstB2BDeal: return "签下首份外部企业模型接入 / API 商业授权协议"
        case .techGiantPartner: return "同时为 ≥3 家外部合作企业提供模型底座服务"
        case .millionSubClub: return "C 端 Plus/Pro 付费订阅月收入突破 $2,000,000"
        case .fiveNinesSLA: return "在拥有企业合作客户时维持 ≥99.9% 线上 SLA 可用性"
        case .firstAcquisition: return "完成首笔生态创业公司或竞品战略并购 (M&A)"
        case .rivalSwallower: return "成功收购至少 1 家全球活跃 AI 竞争对手实验室"
        case .ethicsSurvivor: return "妥善化解至少 2 起 AI 安全伦理危机专项调查"
        case .esopGenerous: return "完成期权池扩容或开展员工内推计划壮大核心团队"
        case .openSource100k: return "累计斩获 100,000+ GitHub Stars"
        case .arenaKing: return "旗下模型在实战榜单上超越所有活跃竞争对手"
        case .unicorn1B: return "公司估值突破 $1B"
        case .decacorn10B: return "公司估值突破 $10B"
        case .ipoBell: return "成功在纳斯达克 / 纽交所 / 港交所敲钟上市"
        case .customASIC: return "完成四阶段流片并量产自研 AI ASIC / TPU"
        case .stargateGW: return "建成投运星际之门 GW 级超级算力工厂"
        case .dreamTeam3: return "同时招揽 3 位及以上真实传奇科学家"
        case .speedDemon300: return "发布输出速度达到 300+ tok/s 的极速模型"
        case .multimodalEmpire: return "攻克至少 4 项独立多模态专项能力"
        case .millionMRR: return "单月总营收突破 $1,000,000"
        case .scienceBreakthrough: return "发布 1 款 AI4Science 科学计算前沿模型"
        case .surviveChipBan: return "在出口禁令生效状态下发布 Elo ≥ 1300 模型"
        case .safetyExemplar: return "在 Elo ≥ 1250 时代保持安全对齐度 ≥ 85%"
        case .agiSingularity: return "达成实战 Elo ≥ 1580 且估值 ≥ $60B 终局成就"
        }
    }

    var icon: String {
        switch self {
        case .firstModel: return "sparkles"
        case .firstB2BDeal: return "briefcase.fill"
        case .techGiantPartner: return "building.2.fill"
        case .millionSubClub: return "person.crop.circle.badge.checkmark"
        case .fiveNinesSLA: return "checkmark.seal.fill"
        case .firstAcquisition: return "bag.badge.plus"
        case .rivalSwallower: return "crown.fill"
        case .ethicsSurvivor: return "shield.checkered"
        case .esopGenerous: return "person.2.fill"
        case .openSource100k: return "star.circle.fill"
        case .arenaKing: return "crown.fill"
        case .unicorn1B: return "chart.line.uptrend.xyaxis"
        case .decacorn10B: return "diamond.fill"
        case .ipoBell: return "bell.and.waves.left.and.right.fill"
        case .customASIC: return "memorychip.fill"
        case .stargateGW: return "bolt.fill"
        case .dreamTeam3: return "person.3.fill"
        case .speedDemon300: return "gauge.with.dots.needle.100percent"
        case .multimodalEmpire: return "eye.circle.fill"
        case .millionMRR: return "dollarsign.circle.fill"
        case .scienceBreakthrough: return "atom"
        case .surviveChipBan: return "shield.lefthalf.filled"
        case .safetyExemplar: return "checkmark.shield.fill"
        case .agiSingularity: return "globe.asia.australia.fill"
        }
    }

    var reputationReward: Double {
        switch self {
        case .agiSingularity, .stargateGW, .customASIC, .ipoBell, .rivalSwallower: return 5
        case .arenaKing, .decacorn10B, .dreamTeam3, .techGiantPartner, .millionSubClub, .ethicsSurvivor: return 4
        default: return 2
        }
    }
}

struct UnlockedMilestone: Codable, Identifiable, Equatable {
    let milestone: GameMilestone
    let year: Int
    let month: Int

    var id: String { milestone.id }
}

enum FounderRank: String {
    case sPlus = "S+ · 奇点造物主"
    case s = "S · 时代定义者"
    case a = "A · 独角兽传奇"
    case b = "B · 硬核先行者"
    case c = "C · 硅谷探路者"
}

