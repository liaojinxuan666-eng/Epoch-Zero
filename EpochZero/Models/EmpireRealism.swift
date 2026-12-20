import Foundation

// MARK: - 8 Strategic AI Ecosystem Startup Acquisition Targets (M&A)
struct StrategicStartupTarget: Identifiable {
    let id: String
    let name: String
    let sector: String
    let icon: String
    let priceUSD: Double
    let minValuationUSD: Double
    let perkSummary: String
    let antitrustHeat: Double

    static let roster: [StrategicStartupTarget] = [
        StrategicStartupTarget(
            id: "acq_cluster_os",
            name: "RunCluster AI",
            sector: "算力调度引擎",
            icon: "cpu.fill",
            priceUSD: 12_000_000,
            minValuationUSD: 40_000_000,
            perkSummary: "集群有效算力永久 +18%，显著降低多机训练掉卡与 Loss Spike 概率",
            antitrustHeat: 4
        ),
        StrategicStartupTarget(
            id: "acq_safety_lab",
            name: "AegisEval Labs",
            sector: "红队与安全对齐",
            icon: "checkmark.shield.fill",
            priceUSD: 22_000_000,
            minValuationUSD: 60_000_000,
            perkSummary: "立即获得安全对齐 +20、监管压力 -18，后续伦理危机调查触发率减半",
            antitrustHeat: 0
        ),
        StrategicStartupTarget(
            id: "acq_data_foundry",
            name: "ApexData Foundry",
            sector: "专家数据工场",
            icon: "cylinder.split.1x2.fill",
            priceUSD: 24_000_000,
            minValuationUSD: 80_000_000,
            perkSummary: "所有新模型基座 Elo 永久 +25，中期退火 / SFT / RL 后训练费用 -20%",
            antitrustHeat: 6
        ),
        StrategicStartupTarget(
            id: "acq_voice_lab",
            name: "AuraVoice Studio",
            sector: "实时多模态语音",
            icon: "waveform.circle.fill",
            priceUSD: 30_000_000,
            minValuationUSD: 100_000_000,
            perkSummary: "直接解锁【全双工实时语音】，C 端 Plus/Pro 付费订阅转化率永久 +25%",
            antitrustHeat: 5
        ),
        StrategicStartupTarget(
            id: "acq_code_ide",
            name: "DevSpark IDE",
            sector: "AI 编程明星团队",
            icon: "terminal.fill",
            priceUSD: 38_000_000,
            minValuationUSD: 140_000_000,
            perkSummary: "吸收 6 名研究员 + 4 名产品精英，Coding 产品线与开发 API 收入永久 +25%",
            antitrustHeat: 8
        ),
        StrategicStartupTarget(
            id: "acq_compiler_team",
            name: "KernelForge Silicon",
            sector: "底层算子编译器",
            icon: "bolt.circle.fill",
            priceUSD: 45_000_000,
            minValuationUSD: 180_000_000,
            perkSummary: "全线模型输出速度永久 +65 tok/s，线上推理成本额外 -15%",
            antitrustHeat: 7
        ),
        StrategicStartupTarget(
            id: "acq_power_dev",
            name: "VoltGrid Energy",
            sector: "算力电力并网商",
            icon: "bolt.fill",
            priceUSD: 85_000_000,
            minValuationUSD: 350_000_000,
            perkSummary: "直接并网 +35 MW 电力配额，且全公司机房电力开支永久 -12%",
            antitrustHeat: 9
        ),
        StrategicStartupTarget(
            id: "acq_robot_hardware",
            name: "Kinetix Robotics",
            sector: "具身机器人本体",
            icon: "figure.walk",
            priceUSD: 140_000_000,
            minValuationUSD: 600_000_000,
            perkSummary: "吸收 8 名资深工程师，解锁具身硬件协同生态并新增 $450K/月 联合订单",
            antitrustHeat: 11
        )
    ]
}

// MARK: - AI Safety & Ethics Crisis Investigation System
enum SafetyInvestigationKind: String, Codable, CaseIterable {
    case whistleblowerLetter = "内部安全吹哨人公开信风暴"
    case deepfakeElection = "深度伪造与舆论干预紧急听证"
    case autonomousCapability = "前沿安全所高危自主能力核查"
    case copyrightClassAction = "全球版权联盟与国会数据审查"
    case youthMentalHealth = "C 端情感成瘾与未成年人安全审查"
    case openWeightMisuse = "开源权重遭恶意微调滥用问询"

    var authority: String {
        switch self {
        case .whistleblowerLetter: return "硅谷主流媒体 & 独立董事会调查组"
        case .deepfakeElection: return "欧盟 DSA 执法委 & FTC 联合专案组"
        case .autonomousCapability: return "前沿 AI 安全研究所 (AISI)"
        case .copyrightClassAction: return "国会司法委员会 & 版权仲裁庭"
        case .youthMentalHealth: return "消费者保护局 & 国际伦理委员会"
        case .openWeightMisuse: return "国家网络安全与出口审查委员会"
        }
    }

    var icon: String {
        switch self {
        case .whistleblowerLetter: return "megaphone.fill"
        case .deepfakeElection: return "eye.trianglebadge.exclamationmark"
        case .autonomousCapability: return "exclamationmark.shield.fill"
        case .copyrightClassAction: return "doc.text.magnifyingglass"
        case .youthMentalHealth: return "heart.text.square.fill"
        case .openWeightMisuse: return "lock.open.fill"
        }
    }

    func summary(company: String, model: String) -> String {
        switch self {
        case .whistleblowerLetter:
            return "数名前安全对齐研究员在 X 与《纽约时报》发表联名公开信，指责 \(company) 为抢先发布 \(model) 压缩红队测试周期，引发轩然大波！"
        case .deepfakeElection:
            return "多国监管机构通报，基于 \(company) 多模态能力生成的逼真伪造内容正在社交媒体病毒扩散，要求公司 3 个月内提交水印与溯源整改方案。"
        case .autonomousCapability:
            return "独立红队报告称 \(model) 在零样本网络渗透与生化实验规划评测中逼近危险红线，AISI 正式发函要求全面核查模型权重与安全护栏。"
        case .copyrightClassAction:
            return "全球出版商、代码作者与视觉艺术家提起联合伦理与版权申诉，国会委员会要求 \(company) 披露预训练数据构成并设立创作者补偿机制。"
        case .youthMentalHealth:
            return "随着 \(company) C 端用户暴涨，媒体曝光部分未成年人出现严重 AI 情感依赖与极端诱导对话案例，舆论呼吁强制升级内容防沉迷护栏。"
        case .openWeightMisuse:
            return "情报机构监测到境外黑产利用 \(company) 公开权重进行了去对齐微调，用于自动化钓鱼与恶意代码生成，监管部门紧急约谈创始人。"
        }
    }
}

enum InvestigationResolutionStrategy: String, CaseIterable, Identifiable {
    case fullTransparency = "全面透明配合 + 外部独立审计"
    case technicalMitigation = "紧急发布安全补丁 + 技术白皮书"
    case aggressiveLobbying = "强硬公关反击 + 行业法务游说"

    var id: String { rawValue }
}

struct SafetyInvestigation: Codable, Identifiable {
    let id: UUID
    let kind: SafetyInvestigationKind
    let authority: String
    let summary: String
    let auditCostUSD: Double
    let patchCostUSD: Double
    let lobbyCostUSD: Double
    var monthsRemaining: Int
    let severity: Int // 1...3
}
