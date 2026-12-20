import Foundation

struct Competitor: Codable, Identifiable {
    let id: String
    let name: String
    let hq: String
    let entryYear: Int
    let entryMonth: Int
    let prefersOpenSource: Bool
    var flagshipModel: String
    var arenaElo: Int
    var valuationBillions: Double
    var reputation: Double
    var monthlyGrowthRate: Double
    var isActive: Bool
    var isAcquired: Bool? = nil

    var acquired: Bool {
        isAcquired ?? false
    }

    func evolvedFlagship(year: Int, month: Int) -> String {
        let ym = year * 100 + month
        switch id {
        case "openai":
            if ym >= 203206 { return "GPT-10 Sovereign" }
            if ym >= 203010 { return "GPT-9 Singularity" }
            if ym >= 202906 { return "GPT-8 Orion" }
            if ym >= 202804 { return "GPT-7.5 o6-Ultra" }
            if ym >= 202706 { return "GPT-7 Horizon" }
            if ym >= 202612 { return "GPT-6.3 Astra" }
            if ym >= 202609 { return "GPT-6 Astra" }
            if ym >= 202508 { return "GPT-5" }
            if ym >= 202504 { return "OpenAI o3" }
            if ym >= 202409 { return "OpenAI o1" }
            if ym >= 202405 { return "GPT-4o" }
            if ym >= 202303 { return "GPT-4" }
            if ym >= 202211 { return "ChatGPT (GPT-3.5)" }
            if ym >= 202006 { return "GPT-3 175B" }
            if ym >= 201902 { return "GPT-2" }
            if ym >= 201806 { return "GPT-1" }
            return "OpenAI Gym / Early RL"

        case "google":
            if ym >= 203206 { return "Gemini 8 Genesis" }
            if ym >= 203010 { return "Gemini 7 Apex" }
            if ym >= 202905 { return "Gemini 6 Quantum" }
            if ym >= 202804 { return "Gemini 5.5 AlphaSci" }
            if ym >= 202706 { return "Gemini 5 Ultra" }
            if ym >= 202610 { return "Gemini 4 Carbon" }
            if ym >= 202602 { return "Gemini 3.1 Pro" }
            if ym >= 202503 { return "Gemini 2.5 Pro" }
            if ym >= 202402 { return "Gemini 1.5 Pro" }
            if ym >= 202312 { return "Gemini 1.0 Ultra" }
            if ym >= 202204 { return "PaLM 540B" }
            if ym >= 201810 { return "BERT / Transformer" }
            return "GNMT / AlphaGo"

        case "meta":
            if ym >= 203105 { return "Meta Super-8" }
            if ym >= 202909 { return "Meta Omni-7" }
            if ym >= 202806 { return "Llama 6 World-1" }
            if ym >= 202706 { return "Muse Titan" }
            if ym >= 202611 { return "Meta Muse Ember" }
            if ym >= 202604 { return "Meta Muse Spark" }
            if ym >= 202504 { return "Llama 4 Maverick" }
            if ym >= 202407 { return "Llama 3.1 405B" }
            if ym >= 202307 { return "Llama 2 70B" }
            if ym >= 202302 { return "LLaMA 65B" }
            if ym >= 201907 { return "RoBERTa / Fairseq" }
            return "fastText / PyTorch"

        case "anthropic":
            if ym >= 203104 { return "Claude 8 Aegis" }
            if ym >= 202908 { return "Claude 7 Zenith" }
            if ym >= 202805 { return "Claude 6.5 Sovereign" }
            if ym >= 202706 { return "Claude 6 Opus" }
            if ym >= 202611 { return "Claude Fable 5.2" }
            if ym >= 202606 { return "Claude Fable 5" }
            if ym >= 202505 { return "Claude Opus 4" }
            if ym >= 202406 { return "Claude 3.5 Sonnet" }
            if ym >= 202403 { return "Claude 3 Opus" }
            if ym >= 202307 { return "Claude 2" }
            return "Claude 1 / Constitutional AI"

        case "mistral":
            if ym >= 203003 { return "Mistral Sovereign 6" }
            if ym >= 202806 { return "Mistral Apex 5" }
            if ym >= 202701 { return "Mistral Large 4" }
            if ym >= 202512 { return "Mistral Large 3" }
            if ym >= 202407 { return "Mistral Large 2" }
            if ym >= 202312 { return "Mixtral 8x7B" }
            return "Mistral 7B"

        case "xai":
            if ym >= 203108 { return "Grok 8 Cosmos" }
            if ym >= 203002 { return "Grok 7 Gigawatt" }
            if ym >= 202807 { return "Grok 6 Truth" }
            if ym >= 202703 { return "Grok 5 Colossus" }
            if ym >= 202607 { return "Grok 4.5" }
            if ym >= 202502 { return "Grok 3" }
            if ym >= 202408 { return "Grok 2" }
            return "Grok-1"

        case "deepseek":
            if ym >= 203101 { return "DeepSeek-R4 Omega" }
            if ym >= 202907 { return "DeepSeek-V6 Ultra" }
            if ym >= 202804 { return "DeepSeek-V5.5 Pro" }
            if ym >= 202705 { return "DeepSeek-R2 / V5" }
            if ym >= 202612 { return "DeepSeek-V4.1-Flash" }
            if ym >= 202604 { return "DeepSeek-V4" }
            if ym >= 202501 { return "DeepSeek-R1" }
            if ym >= 202412 { return "DeepSeek-V3" }
            if ym >= 202405 { return "DeepSeek-V2 MoE" }
            return "DeepSeek LLM"

        case "alibaba":
            if ym >= 203006 { return "Qwen 5 Omni" }
            if ym >= 202805 { return "Qwen 4 Ultra" }
            if ym >= 202608 { return "Qwen3.5-Max" }
            if ym >= 202504 { return "Qwen3-235B" }
            if ym >= 202409 { return "Qwen2.5-Max" }
            return "Qwen-72B"

        case "moonshot":
            if ym >= 202906 { return "Kimi K5 Apex" }
            if ym >= 202708 { return "Kimi K4 Ultra" }
            if ym >= 202610 { return "Kimi K3.1 Pro" }
            if ym >= 202507 { return "Kimi K2" }
            if ym >= 202501 { return "Kimi k1.5" }
            return "Kimi Chat 200K"

        case "bytedance":
            if ym >= 202908 { return "Seed-4 Omni" }
            if ym >= 202709 { return "Seed-3 Ultra" }
            if ym >= 202605 { return "Seed-2.0 Pro" }
            if ym >= 202504 { return "Seed-Thinking" }
            return "Doubao-1.5-Pro"

        case "zhipu":
            if ym >= 202905 { return "GLM-6 Sovereign" }
            if ym >= 202704 { return "GLM-5 Ultra" }
            if ym >= 202508 { return "GLM-4.5" }
            if ym >= 202401 { return "GLM-4" }
            return "GLM-130B"

        case "minimax":
            if ym >= 202808 { return "MiniMax-M3" }
            if ym >= 202606 { return "MiniMax-M2" }
            if ym >= 202506 { return "MiniMax-M1" }
            return "MiniMax-01 (4M)"

        default:
            return flagshipModel
        }
    }

    static func initialRoster() -> [Competitor] {
        [
            Competitor(
                id: "openai", name: "OpenAI", hq: "旧金山",
                entryYear: 2017, entryMonth: 1, prefersOpenSource: false,
                flagshipModel: "OpenAI Gym / Early RL", arenaElo: 845,
                valuationBillions: 0.15, reputation: 48, monthlyGrowthRate: 5.8, isActive: true
            ),
            Competitor(
                id: "google", name: "Google DeepMind", hq: "山景城 / 伦敦",
                entryYear: 2017, entryMonth: 1, prefersOpenSource: false,
                flagshipModel: "GNMT / AlphaGo", arenaElo: 890,
                valuationBillions: 12.0, reputation: 80, monthlyGrowthRate: 5.2, isActive: true
            ),
            Competitor(
                id: "meta", name: "Meta AI (FAIR)", hq: "门洛帕克",
                entryYear: 2017, entryMonth: 1, prefersOpenSource: true,
                flagshipModel: "fastText / PyTorch", arenaElo: 835,
                valuationBillions: 5.0, reputation: 62, monthlyGrowthRate: 4.8, isActive: true
            ),
            Competitor(
                id: "anthropic", name: "Anthropic", hq: "旧金山",
                entryYear: 2021, entryMonth: 1, prefersOpenSource: false,
                flagshipModel: "Claude 1 / Constitutional AI", arenaElo: 1050,
                valuationBillions: 0.5, reputation: 54, monthlyGrowthRate: 6.4, isActive: false
            ),
            Competitor(
                id: "mistral", name: "Mistral AI", hq: "巴黎",
                entryYear: 2023, entryMonth: 5, prefersOpenSource: true,
                flagshipModel: "Mistral 7B", arenaElo: 1140,
                valuationBillions: 0.3, reputation: 48, monthlyGrowthRate: 5.4, isActive: false
            ),
            Competitor(
                id: "xai", name: "xAI", hq: "旧金山 / 孟菲斯",
                entryYear: 2023, entryMonth: 7, prefersOpenSource: false,
                flagshipModel: "Grok-1", arenaElo: 1155,
                valuationBillions: 1.5, reputation: 56, monthlyGrowthRate: 6.5, isActive: false
            ),
            Competitor(
                id: "deepseek", name: "DeepSeek", hq: "杭州",
                entryYear: 2023, entryMonth: 11, prefersOpenSource: true,
                flagshipModel: "DeepSeek LLM", arenaElo: 1165,
                valuationBillions: 0.8, reputation: 52, monthlyGrowthRate: 7.0, isActive: false
            ),
            Competitor(
                id: "alibaba", name: "阿里巴巴 (Qwen)", hq: "杭州",
                entryYear: 2023, entryMonth: 4, prefersOpenSource: true,
                flagshipModel: "Qwen-72B", arenaElo: 1145,
                valuationBillions: 18.0, reputation: 68, monthlyGrowthRate: 6.6, isActive: false
            ),
            Competitor(
                id: "moonshot", name: "月之暗面 (Kimi)", hq: "北京",
                entryYear: 2023, entryMonth: 10, prefersOpenSource: true,
                flagshipModel: "Kimi Chat 200K", arenaElo: 1150,
                valuationBillions: 3.2, reputation: 60, monthlyGrowthRate: 6.4, isActive: false
            ),
            Competitor(
                id: "bytedance", name: "字节跳动 (Seed)", hq: "北京 / 新加坡",
                entryYear: 2023, entryMonth: 8, prefersOpenSource: false,
                flagshipModel: "Doubao-1.5-Pro", arenaElo: 1140,
                valuationBillions: 25.0, reputation: 64, monthlyGrowthRate: 6.5, isActive: false
            ),
            Competitor(
                id: "zhipu", name: "智谱 AI (GLM)", hq: "北京",
                entryYear: 2022, entryMonth: 8, prefersOpenSource: true,
                flagshipModel: "GLM-130B", arenaElo: 1090,
                valuationBillions: 2.5, reputation: 58, monthlyGrowthRate: 5.8, isActive: false
            ),
            Competitor(
                id: "minimax", name: "MiniMax (稀宇)", hq: "上海",
                entryYear: 2023, entryMonth: 6, prefersOpenSource: true,
                flagshipModel: "MiniMax-01 (4M)", arenaElo: 1135,
                valuationBillions: 3.0, reputation: 56, monthlyGrowthRate: 6.0, isActive: false
            )
        ]
    }
}
