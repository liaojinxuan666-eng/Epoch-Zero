import Foundation

// MARK: - Consumer & Pro Subscription Pricing Config (Real-World Tiers: Free / Plus $8-$40 / Pro $60-$300)
struct SubscriptionPricingConfig: Codable {
    var freeTierEnabled: Bool = true
    var plusMonthlyPriceUSD: Int = 20
    var proMonthlyPriceUSD: Int = 200 // 0 = disabled

    // Live subscriber metrics (in thousands, K)
    var freeActiveUsersK: Double = 0.0
    var paidPlusUsersK: Double = 0.0
    var paidProUsersK: Double = 0.0

    var lastMonthlySubRevenue: Double = 0.0
    var lastMonthlySubInferenceCost: Double = 0.0

    static let plusPriceOptions: [Int] = [8, 12, 20, 30, 40]
    static let proPriceOptions: [Int] = [0, 60, 100, 200, 300]

    var totalPaidSubscribersK: Double {
        paidPlusUsersK + paidProUsersK
    }

    var netMonthlyProfit: Double {
        lastMonthlySubRevenue - lastMonthlySubInferenceCost
    }

    var plusPositioningLabel: String {
        switch plusMonthlyPriceUSD {
        case ...10: return "亲民破圈价"
        case 11...16: return "高性价比"
        case 17...24: return "行业标准 ($20)"
        case 25...34: return "旗舰溢价"
        default: return "贵族天价"
        }
    }

    var proPositioningLabel: String {
        if proMonthlyPriceUSD <= 0 { return "未开启" }
        switch proMonthlyPriceUSD {
        case ...80: return "极客亲民档"
        case 81...150: return "专业开发者档"
        case 151...240: return "ChatGPT Pro 档"
        default: return "算力大户尊享"
        }
    }
}

// MARK: - Fine-Grained API Token Price Presets ($ / 1M Blended Tokens)
enum APITokenPricePreset: Double, CaseIterable, Identifiable {
    case butcher = 0.30
    case value = 1.20
    case standard = 3.50
    case premium = 10.00
    case luxury = 25.00

    var id: Double { rawValue }

    var shortLabel: String {
        switch self {
        case .butcher: return "$0.3/M"
        case .value: return "$1.2/M"
        case .standard: return "$3.5/M"
        case .premium: return "$10/M"
        case .luxury: return "$25/M"
        }
    }

    var title: String {
        switch self {
        case .butcher: return "$0.30/1M · 价格屠夫"
        case .value: return "$1.20/1M · 性价比爆款"
        case .standard: return "$3.50/1M · 行业标准"
        case .premium: return "$10.00/1M · 旗舰高毛利"
        case .luxury: return "$25.00/1M · 垄断溢价"
        }
    }

    var mappedTier: PricingTier {
        switch self {
        case .butcher, .value: return .aggressive
        case .standard: return .balanced
        case .premium, .luxury: return .premium
        }
    }

    static func nearest(to price: Double) -> APITokenPricePreset {
        allCases.min(by: { abs($0.rawValue - price) < abs($1.rawValue - price) }) ?? .standard
    }
}

// MARK: - Live API Service SLA & Uptime Telemetry
enum SLALevel: String {
    case operational = "99.9%+ 正常运行"
    case degraded = "高峰拥堵 · 触发限流"
    case outage = "严重过载 · 频发 429/503"
}

struct ServiceSLAStatus {
    let uptimePct: Double
    let latencyMs: Int
    let loadRatio: Double
    let level: SLALevel
}

// MARK: - Inbound B2B Model Licensing & API Client Deals
struct B2BClientProfile {
    let id: String
    let companyName: String
    let industry: String
    let icon: String
    let useCaseTitle: String
    let preferredDomains: [ModelDomain]
    let minElo: Int
    let minSafety: Double
    let baseMonthlyFeeUSD: Double
    let upfrontFeeUSD: Double
    let contractMonths: Int
    let computeLoadK: Double
    let reputationBonus: Double
    let regulatoryRelief: Double
    let pitchBuilder: (String) -> String

    static let roster: [B2BClientProfile] = [
        B2BClientProfile(
            id: "client_notion",
            companyName: "Notion Labs",
            industry: "SaaS 独角兽",
            icon: "doc.text.fill",
            useCaseTitle: "企业知识库 AI 写作与摘要引擎",
            preferredDomains: [.llm],
            minElo: 900,
            minSafety: 40,
            baseMonthlyFeeUSD: 145_000,
            upfrontFeeUSD: 120_000,
            contractMonths: 9,
            computeLoadK: 6.0,
            reputationBonus: 2.5,
            regulatoryRelief: 0,
            pitchBuilder: { "我们希望为全球 4000 万 Notion 用户接入 \($0) 作为默认文档写作与问答底座，愿意签下 9 个月保底 API 调用协议。" }
        ),
        B2BClientProfile(
            id: "client_duolingo",
            companyName: "Duolingo (多邻国)",
            industry: "AI 教育应用",
            icon: "waveform.circle.fill",
            useCaseTitle: "AI 实时口语外教 Max 订阅底座",
            preferredDomains: [.llm, .audioMusic],
            minElo: 940,
            minSafety: 48,
            baseMonthlyFeeUSD: 190_000,
            upfrontFeeUSD: 160_000,
            contractMonths: 10,
            computeLoadK: 8.5,
            reputationBonus: 3.0,
            regulatoryRelief: 0,
            pitchBuilder: { "多邻国 Max 付费转化飙升！我们需要低延迟、情绪自然的 \($0) 驱动角色扮演对话，按月支付稳定 API 授权费。" }
        ),
        B2BClientProfile(
            id: "client_vercel",
            companyName: "Vercel & v0",
            industry: "开发者平台",
            icon: "chevron.left.forwardslash.chevron.right",
            useCaseTitle: "前端全栈 UI 一键生成引擎",
            preferredDomains: [.llm],
            minElo: 980,
            minSafety: 35,
            baseMonthlyFeeUSD: 230_000,
            upfrontFeeUSD: 180_000,
            contractMonths: 8,
            computeLoadK: 9.0,
            reputationBonus: 4.0,
            regulatoryRelief: 0,
            pitchBuilder: { "我们在 v0 盲测中发现 \($0) 生成 React/SwiftUI 代码一次通过率惊人！希望将其设为官方首选代码生成模型。" }
        ),
        B2BClientProfile(
            id: "client_perplexity",
            companyName: "Perplexity AI",
            industry: "AI 搜索引擎",
            icon: "magnifyingglass.circle.fill",
            useCaseTitle: "实时联网检索与深度摘要路由",
            preferredDomains: [.llm],
            minElo: 1040,
            minSafety: 42,
            baseMonthlyFeeUSD: 340_000,
            upfrontFeeUSD: 260_000,
            contractMonths: 10,
            computeLoadK: 14.0,
            reputationBonus: 4.5,
            regulatoryRelief: 0,
            pitchBuilder: { "搜索用户对首字延迟极度敏感，\($0) 的吞吐速度和引用准确率完美契合我们的 Pro Search 路由池！" }
        ),
        B2BClientProfile(
            id: "client_cursor",
            companyName: "Cursor (Anysphere)",
            industry: "AI 编程 IDE",
            icon: "terminal.fill",
            useCaseTitle: "全球百万程序员默认 Coding Agent 引擎",
            preferredDomains: [.llm],
            minElo: 1120,
            minSafety: 40,
            baseMonthlyFeeUSD: 620_000,
            upfrontFeeUSD: 480_000,
            contractMonths: 12,
            computeLoadK: 22.0,
            reputationBonus: 6.5,
            regulatoryRelief: 0,
            pitchBuilder: { "开发者社区集体请愿接入 \($0)！我们需要极高并发的 SWE 编程调用配额，年化采购规模超 700 万美元。" }
        ),
        B2BClientProfile(
            id: "client_shopify",
            companyName: "Shopify",
            industry: "全球电商巨头",
            icon: "bag.fill",
            useCaseTitle: "百万跨境独立站 AI 店长与客服系统",
            preferredDomains: [.llm, .imageGen],
            minElo: 1060,
            minSafety: 50,
            baseMonthlyFeeUSD: 440_000,
            upfrontFeeUSD: 320_000,
            contractMonths: 12,
            computeLoadK: 18.0,
            reputationBonus: 3.5,
            regulatoryRelief: 0,
            pitchBuilder: { "旗下数百万商家急需多语言智能客服与商品图自动生成，希望将 \($0) 打包进 Shopify Magic 订阅服务。" }
        ),
        B2BClientProfile(
            id: "client_figma",
            companyName: "Figma & Canva",
            industry: "创意设计平台",
            icon: "paintbrush.pointed.fill",
            useCaseTitle: "原生排版生图与设计稿自动补全",
            preferredDomains: [.imageGen, .llm],
            minElo: 1020,
            minSafety: 45,
            baseMonthlyFeeUSD: 390_000,
            upfrontFeeUSD: 300_000,
            contractMonths: 10,
            computeLoadK: 13.0,
            reputationBonus: 4.0,
            regulatoryRelief: 0,
            pitchBuilder: { "设计师们对 \($0) 的精准文字渲染和构图控制赞不绝口，希望能签下商业授权嵌入画布工作流。" }
        ),
        B2BClientProfile(
            id: "client_spotify",
            companyName: "Spotify Audio Lab",
            industry: "数字流媒体",
            icon: "music.note.list",
            useCaseTitle: "AI 个性化 DJ、多语种播客配音与编曲",
            preferredDomains: [.audioMusic, .llm],
            minElo: 1000,
            minSafety: 45,
            baseMonthlyFeeUSD: 360_000,
            upfrontFeeUSD: 280_000,
            contractMonths: 10,
            computeLoadK: 12.0,
            reputationBonus: 4.0,
            regulatoryRelief: 0,
            pitchBuilder: { "我们计划在全球 6 亿听众端上线 AI 实时播客翻译与 DJ 互动，\($0) 的低延迟声学表现远超同行。" }
        ),
        B2BClientProfile(
            id: "client_stripe",
            companyName: "Stripe",
            industry: "金融科技巨头",
            icon: "creditcard.fill",
            useCaseTitle: "全球支付实时反欺诈与开发者文档 Agent",
            preferredDomains: [.llm],
            minElo: 1140,
            minSafety: 62,
            baseMonthlyFeeUSD: 580_000,
            upfrontFeeUSD: 450_000,
            contractMonths: 12,
            computeLoadK: 15.0,
            reputationBonus: 5.0,
            regulatoryRelief: 3.0,
            pitchBuilder: { "金融风控对幻觉零容忍。\($0) 通过了我们严苛的红队与零数据留存审核，希望签下 12 个月专属集群 SLA。" }
        ),
        B2BClientProfile(
            id: "client_bloomberg",
            companyName: "Bloomberg Terminal",
            industry: "华尔街金融",
            icon: "chart.bar.doc.horizontal.fill",
            useCaseTitle: "华尔街 35 万金融终端财报速读与量化推理",
            preferredDomains: [.llm],
            minElo: 1200,
            minSafety: 65,
            baseMonthlyFeeUSD: 980_000,
            upfrontFeeUSD: 800_000,
            contractMonths: 14,
            computeLoadK: 20.0,
            reputationBonus: 6.0,
            regulatoryRelief: 4.0,
            pitchBuilder: { "华尔街机构客户愿意为极速财报推理买单。我们需要基于 \($0) 部署独立加密推理通道，预算极其充裕。" }
        ),
        B2BClientProfile(
            id: "client_morgan_stanley",
            companyName: "Morgan Stanley",
            industry: "顶级投资银行",
            icon: "building.columns.fill",
            useCaseTitle: "全球理财顾问投研副驾驶私有化授权",
            preferredDomains: [.llm],
            minElo: 1180,
            minSafety: 70,
            baseMonthlyFeeUSD: 860_000,
            upfrontFeeUSD: 720_000,
            contractMonths: 15,
            computeLoadK: 16.0,
            reputationBonus: 5.5,
            regulatoryRelief: 6.0,
            pitchBuilder: { "贵司极高的 AI 安全对齐口碑赢得了风控委员会全票通过，希望采购 \($0) 授权覆盖全球 1.6 万名投资顾问。" }
        ),
        B2BClientProfile(
            id: "client_apple",
            companyName: "Apple (Siri & Intelligence)",
            industry: "消费电子巨头",
            icon: "iphone",
            useCaseTitle: "全球 20 亿台设备系统级云端 AI 合作伙伴",
            preferredDomains: [.llm],
            minElo: 1260,
            minSafety: 72,
            baseMonthlyFeeUSD: 2_100_000,
            upfrontFeeUSD: 2_400_000,
            contractMonths: 18,
            computeLoadK: 42.0,
            reputationBonus: 12.0,
            regulatoryRelief: 8.0,
            pitchBuilder: { "库珀蒂诺总部希望将 \($0) 接入新一代系统级智能助手，要求严格私有云隐私与 99.9%+ 高可用——这将让你们家喻户晓！" }
        ),
        B2BClientProfile(
            id: "client_hollywood",
            companyName: "好莱坞制片联盟 (A24 / 狮门)",
            industry: "影视与特效",
            icon: "film.fill",
            useCaseTitle: "电影动态分镜预演与 AI 视觉特效管线",
            preferredDomains: [.videoGen, .imageGen],
            minElo: 1160,
            minSafety: 45,
            baseMonthlyFeeUSD: 760_000,
            upfrontFeeUSD: 620_000,
            contractMonths: 12,
            computeLoadK: 24.0,
            reputationBonus: 6.0,
            regulatoryRelief: 0,
            pitchBuilder: { "\($0) 的光影物理一致性让资深导演惊呼革命！我们愿签下年度商用席位，用于大片前期预演与镜头补拍。" }
        ),
        B2BClientProfile(
            id: "client_roblox",
            companyName: "Roblox & Unity 生态",
            industry: "3D 游戏引擎",
            icon: "gamecontroller.fill",
            useCaseTitle: "亿级玩家实时智能 NPC 与 3D 场景生成",
            preferredDomains: [.videoGen, .imageGen, .llm],
            minElo: 1100,
            minSafety: 52,
            baseMonthlyFeeUSD: 540_000,
            upfrontFeeUSD: 400_000,
            contractMonths: 12,
            computeLoadK: 22.0,
            reputationBonus: 4.5,
            regulatoryRelief: 0,
            pitchBuilder: { "游戏开发者需要极低延迟、可高频并发的 \($0) 驱动千万级 NPC 对话与实时材质贴图生成！" }
        ),
        B2BClientProfile(
            id: "client_pharma",
            companyName: "礼来 & 辉瑞生命科学联盟",
            industry: "生物医药巨头",
            icon: "cross.case.fill",
            useCaseTitle: "蛋白质结构预测与临床前候选分子筛选",
            preferredDomains: [.ai4Science, .llm],
            minElo: 1180,
            minSafety: 58,
            baseMonthlyFeeUSD: 1_250_000,
            upfrontFeeUSD: 1_100_000,
            contractMonths: 15,
            computeLoadK: 16.0,
            reputationBonus: 8.0,
            regulatoryRelief: 10.0,
            pitchBuilder: { "\($0) 将我们的靶点分子筛选周期缩短了 60%！我们愿意签下长期科研算力与模型授权大单，并联合发表 Nature 论文。" }
        ),
        B2BClientProfile(
            id: "client_robotics",
            companyName: "Figure / 宇树具身机器人联盟",
            industry: "具身智能",
            icon: "figure.walk",
            useCaseTitle: "工厂与家庭通用人形机器人大脑 VLA 授权",
            preferredDomains: [.roboticsVLA, .videoGen, .llm],
            minElo: 1250,
            minSafety: 60,
            baseMonthlyFeeUSD: 1_650_000,
            upfrontFeeUSD: 1_500_000,
            contractMonths: 16,
            computeLoadK: 26.0,
            reputationBonus: 9.0,
            regulatoryRelief: 3.0,
            pitchBuilder: { "硬件本体已量产就绪，就缺最强的物理世界大脑！希望将 \($0) 烧录进下一代 5 万台人形机器人产线。" }
        ),
        B2BClientProfile(
            id: "client_bytedance_overseas",
            companyName: "海外社交与短视频巨头联盟",
            industry: "超级消费 App",
            icon: "play.rectangle.fill",
            useCaseTitle: "十亿级内容多模态理解、翻译与创作 API",
            preferredDomains: [.llm, .videoGen, .audioMusic],
            minElo: 1150,
            minSafety: 48,
            baseMonthlyFeeUSD: 1_100_000,
            upfrontFeeUSD: 750_000,
            contractMonths: 10,
            computeLoadK: 34.0,
            reputationBonus: 4.5,
            regulatoryRelief: 0,
            pitchBuilder: { "海外爆发式流量急需弹性多模型后端！只要贵司能扛住高并发吞吐，我们将向 \($0) 切入海量日调用量。" }
        ),
        B2BClientProfile(
            id: "client_govtech",
            companyName: "新加坡 & 北欧主权数字局",
            industry: "主权数字政企",
            icon: "globe",
            useCaseTitle: "国家级政务、医疗与科研主权 AI 云底座",
            preferredDomains: [.llm, .ai4Science],
            minElo: 1220,
            minSafety: 74,
            baseMonthlyFeeUSD: 1_400_000,
            upfrontFeeUSD: 1_200_000,
            contractMonths: 18,
            computeLoadK: 20.0,
            reputationBonus: 8.5,
            regulatoryRelief: 14.0,
            pitchBuilder: { "贵司在安全对齐与前沿实力之间取得了极佳平衡。我们愿采购 \($0) 国家主权许可，并为您背书国际合规白名单！" }
        )
    ]
}

struct ModelClientInquiry: Codable, Identifiable {
    let id: UUID
    let clientId: String
    let companyName: String
    let industry: String
    let icon: String
    let useCaseTitle: String
    let pitchText: String
    let requestedModelId: UUID
    let requestedModelName: String
    let upfrontFeeUSD: Double
    let monthlyFeeUSD: Double
    let contractMonths: Int
    let computeLoadK: Double
    let reputationBonus: Double
    let regulatoryRelief: Double
    var expiresInMonths: Int
}

struct ActiveClientContract: Codable, Identifiable {
    let id: UUID
    let clientId: String
    let companyName: String
    let industry: String
    let icon: String
    let useCaseTitle: String
    let modelName: String
    var monthlyFeeUSD: Double
    var monthsRemaining: Int
    let totalMonths: Int
    let computeLoadK: Double
    var satisfaction: Double // 0...100
    var renewalCount: Int
}
