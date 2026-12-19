import Foundation

struct LegendTalent: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let title: String
    let formerOrg: String
    let availableYear: Int
    let signingBonusUSD: Double
    let monthlySalaryUSD: Double
    let eloBonus: Int
    let computeEfficiencyBonus: Double // e.g., 0.15 = +15% MFU
    let starMultiplierBonus: Double    // e.g., 0.25 = +25% GitHub Stars
    let signaturePerk: String

    static func roster() -> [LegendTalent] {
        [
            LegendTalent(
                id: "karpathy",
                name: "Andrej Karpathy",
                title: "深度学习布道师 · 前 OpenAI / Tesla AI 总监",
                formerOrg: "OpenAI / Tesla",
                availableYear: 2017,
                signingBonusUSD: 550_000,
                monthlySalaryUSD: 45_000,
                eloBonus: 18,
                computeEfficiencyBonus: 0.12,
                starMultiplierBonus: 0.45,
                signaturePerk: "模型 Elo +18，开源社区 Stars +45%，大幅提升团队研发氛围"
            ),
            LegendTalent(
                id: "ilya",
                name: "Ilya Sutskever",
                title: "Scaling Law 先知 · 前 OpenAI 首席科学家",
                formerOrg: "OpenAI",
                availableYear: 2017,
                signingBonusUSD: 1_800_000,
                monthlySalaryUSD: 75_000,
                eloBonus: 42,
                computeEfficiencyBonus: 0.10,
                starMultiplierBonus: 0.15,
                signaturePerk: "全模型 Elo 上限 +42，大参数训练涌现质量极大增强"
            ),
            LegendTalent(
                id: "noam",
                name: "Noam Shazeer",
                title: "Transformer & MoE 核心作者",
                formerOrg: "Google Brain / Character.AI",
                availableYear: 2017,
                signingBonusUSD: 1_500_000,
                monthlySalaryUSD: 68_000,
                eloBonus: 34,
                computeEfficiencyBonus: 0.22,
                starMultiplierBonus: 0.10,
                signaturePerk: "架构直觉拉满：Elo +34，集群训练效率 +22%"
            ),
            LegendTalent(
                id: "radford",
                name: "Alec Radford",
                title: "GPT-1/2/3 与 CLIP 灵魂作者",
                formerOrg: "OpenAI",
                availableYear: 2018,
                signingBonusUSD: 1_100_000,
                monthlySalaryUSD: 58_000,
                eloBonus: 30,
                computeEfficiencyBonus: 0.10,
                starMultiplierBonus: 0.20,
                signaturePerk: "无监督预训练大师：全模型 Elo +30，数据质量收益提升"
            ),
            LegendTalent(
                id: "jeff_dean",
                name: "Jeff Dean",
                title: "分布式系统与 TPU 传奇架构师",
                formerOrg: "Google",
                availableYear: 2017,
                signingBonusUSD: 2_200_000,
                monthlySalaryUSD: 85_000,
                eloBonus: 24,
                computeEfficiencyBonus: 0.35,
                starMultiplierBonus: 0.10,
                signaturePerk: "系统之神：有效算力 +35%，几乎杜绝大规模集群炸梯"
            ),
            LegendTalent(
                id: "tri_dao",
                name: "Tri Dao",
                title: "FlashAttention & Mamba 核心作者",
                formerOrg: "Stanford / Together AI",
                availableYear: 2022,
                signingBonusUSD: 950_000,
                monthlySalaryUSD: 52_000,
                eloBonus: 18,
                computeEfficiencyBonus: 0.30,
                starMultiplierBonus: 0.30,
                signaturePerk: "底层 CUDA 核函数魔术师：算力利用率 +30%，开源热度 +30%"
            ),
            LegendTalent(
                id: "tim_dettmers",
                name: "Tim Dettmers",
                title: "bitsandbytes & QLoRA 量化之神",
                formerOrg: "UW / Ai2",
                availableYear: 2021,
                signingBonusUSD: 680_000,
                monthlySalaryUSD: 42_000,
                eloBonus: 14,
                computeEfficiencyBonus: 0.24,
                starMultiplierBonus: 0.35,
                signaturePerk: "低比特量化大师：算力效率 +24%，社区 LocalLLaMA 好评如潮"
            ),
            LegendTalent(
                id: "chollet",
                name: "François Chollet",
                title: "Keras 之父 · ARC-AGI 基准创立者",
                formerOrg: "Google / ARC Prize",
                availableYear: 2018,
                signingBonusUSD: 850_000,
                monthlySalaryUSD: 48_000,
                eloBonus: 26,
                computeEfficiencyBonus: 0.08,
                starMultiplierBonus: 0.35,
                signaturePerk: "抽象推理大师：ARC-AGI 与推理模型 Elo +26，开源声望大涨"
            ),
            LegendTalent(
                id: "jim_fan",
                name: "Jim Fan (范麟熙)",
                title: "具身智能与世界模型领军科学家",
                formerOrg: "NVIDIA GEAR",
                availableYear: 2020,
                signingBonusUSD: 900_000,
                monthlySalaryUSD: 50_000,
                eloBonus: 22,
                computeEfficiencyBonus: 0.12,
                starMultiplierBonus: 0.30,
                signaturePerk: "多模态与社交媒体流量担当：发布会声望与 Stars +30%"
            ),
            LegendTalent(
                id: "liang_wf",
                name: "梁文锋 (Liang Wenfeng)",
                title: "极致工程与量化算力调度奇才",
                formerOrg: "幻方 / DeepSeek",
                availableYear: 2023,
                signingBonusUSD: 1_900_000,
                monthlySalaryUSD: 65_000,
                eloBonus: 36,
                computeEfficiencyBonus: 0.38,
                starMultiplierBonus: 0.40,
                signaturePerk: "极致降本奇才：算力效率 +38%、Elo +36、开源核爆效应"
            ),
            LegendTalent(
                id: "lecun",
                name: "Yann LeCun (杨立昆)",
                title: "图灵奖得主 · 深度学习三巨头之一",
                formerOrg: "Meta FAIR",
                availableYear: 2019,
                signingBonusUSD: 2_000_000,
                monthlySalaryUSD: 78_000,
                eloBonus: 28,
                computeEfficiencyBonus: 0.10,
                starMultiplierBonus: 0.55,
                signaturePerk: "开源铁杆旗手：开源 Stars +55%，顶级学术圈背书"
            )
        ]
    }
}
