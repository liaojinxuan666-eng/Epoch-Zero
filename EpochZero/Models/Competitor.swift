import Foundation

struct CompetitorModelSpec: Identifiable {
    let id: String
    let modelName: String
    let tierLabel: String       // e.g. "旗舰", "推理", "极速", "编程", "开源", "扩散"
    let eloOffset: Int          // relative to competitor.arenaElo
    let codingDelta: Int        // relative to model's intelligence index
    let mathDelta: Int          // relative to model's intelligence index
    let tokensPerSec: Double    // output tok/s
    let ttftSeconds: Double     // Time to First Token in seconds
    let inputPricePer1M: Double // $/1M input tokens
    let outputPricePer1M: Double // $/1M output tokens
    let contextWindow: String   // e.g. "128K", "256K", "1M", "2M", "4M"
    let isOpenSource: Bool
    let isReasoning: Bool
    let isFlagship: Bool

    var blendedPricePer1M: Double {
        (inputPricePer1M * 3.0 + outputPricePer1M) / 4.0
    }
}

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

        case "cohere":
            if ym >= 203104 { return "Command A4 Sovereign" }
            if ym >= 202809 { return "Command A3 Enterprise" }
            if ym >= 202609 { return "Command A2" }
            if ym >= 202503 { return "Command A" }
            if ym >= 202404 { return "Command R+" }
            return "Command"

        case "amazon":
            if ym >= 203105 { return "Nova 3 Frontier" }
            if ym >= 202904 { return "Nova 2 Sovereign" }
            if ym >= 202705 { return "Nova Ultra" }
            if ym >= 202504 { return "Nova Premier" }
            if ym >= 202412 { return "Nova Pro" }
            return "Titan"

        case "nvidia":
            if ym >= 203009 { return "Nemotron-7 Rubin" }
            if ym >= 202806 { return "Nemotron-6 Apex" }
            if ym >= 202606 { return "Nemotron-5" }
            if ym >= 202503 { return "Llama-Nemotron Ultra" }
            return "Nemotron-4 340B"

        case "microsoft":
            if ym >= 203103 { return "MAI-4 Sovereign" }
            if ym >= 202904 { return "MAI-3 Apex" }
            if ym >= 202705 { return "MAI-2" }
            if ym >= 202509 { return "MAI-1" }
            if ym >= 202412 { return "Phi-4" }
            if ym >= 202404 { return "Phi-3" }
            return "Phi-2"

        case "baidu":
            if ym >= 203008 { return "ERNIE 7 Omni" }
            if ym >= 202806 { return "ERNIE 6 Ultra" }
            if ym >= 202603 { return "ERNIE 5" }
            if ym >= 202503 { return "ERNIE X1" }
            if ym >= 202411 { return "ERNIE 4.5" }
            if ym >= 202310 { return "ERNIE 4.0" }
            return "ERNIE 3.5"

        case "tencent":
            if ym >= 203010 { return "Hunyuan-4 Omni" }
            if ym >= 202807 { return "Hunyuan-3 Apex" }
            if ym >= 202609 { return "Hunyuan-2 Ultra" }
            if ym >= 202504 { return "Hunyuan-T1" }
            if ym >= 202502 { return "Hunyuan-TurboS" }
            if ym >= 202411 { return "Hunyuan-Large" }
            return "Hunyuan-Pro"

        case "stepfun":
            if ym >= 203006 { return "Step-5 Omni" }
            if ym >= 202804 { return "Step-4 Ultra" }
            if ym >= 202603 { return "Step-3" }
            if ym >= 202502 { return "Step-R1" }
            if ym >= 202407 { return "Step-2 1T" }
            return "Step-1V"

        case "yi":
            if ym >= 203005 { return "Yi-4 Sovereign" }
            if ym >= 202805 { return "Yi-3 Apex" }
            if ym >= 202606 { return "Yi-2 Ultra" }
            if ym >= 202410 { return "Yi-Lightning" }
            if ym >= 202405 { return "Yi-Large" }
            return "Yi-34B"

        case "apple":
            if ym >= 203106 { return "AFM-5 Neural" }
            if ym >= 202906 { return "AFM-4 Private" }
            if ym >= 202706 { return "AFM-3" }
            if ym >= 202606 { return "AFM-2" }
            if ym >= 202506 { return "AFM Cloud" }
            return "Apple AFM"

        case "inception":
            if ym >= 203009 { return "Mercury 4 Flash-dLLM" }
            if ym >= 202806 { return "Mercury 3 Ultra" }
            if ym >= 202608 { return "Mercury Pro 2" }
            if ym >= 202507 { return "Mercury dLLM" }
            return "Mercury Coder"

        default:
            return flagshipModel
        }
    }

    var shortBrandName: String {
        switch id {
        case "openai": return "OpenAI"
        case "google": return "Google"
        case "meta": return "Meta"
        case "anthropic": return "Anthropic"
        case "mistral": return "Mistral"
        case "xai": return "xAI"
        case "deepseek": return "DeepSeek"
        case "alibaba": return "Qwen"
        case "moonshot": return "Kimi"
        case "bytedance": return "ByteDance"
        case "zhipu": return "智谱"
        case "minimax": return "MiniMax"
        case "cohere": return "Cohere"
        case "amazon": return "AWS"
        case "nvidia": return "NVIDIA"
        case "microsoft": return "Microsoft"
        case "baidu": return "百度"
        case "tencent": return "腾讯"
        case "stepfun": return "阶跃"
        case "yi": return "零一"
        case "apple": return "Apple"
        case "inception": return "Inception"
        default: return name
        }
    }

    var providerColorHex: String {
        switch id {
        case "openai": return "#10A37F"
        case "google": return "#4285F4"
        case "meta": return "#0EA5E9"
        case "anthropic": return "#D97757"
        case "mistral": return "#FF7000"
        case "xai": return "#E2E8F0"
        case "deepseek": return "#4D6BFE"
        case "alibaba": return "#8B5CF6"
        case "moonshot": return "#818CF8"
        case "bytedance": return "#2DD4BF"
        case "zhipu": return "#60A5FA"
        case "minimax": return "#F472B6"
        case "cohere": return "#D946EF"
        case "amazon": return "#FF9900"
        case "nvidia": return "#76B900"
        case "microsoft": return "#00BCF2"
        case "baidu": return "#EF4444"
        case "tencent": return "#07C160"
        case "stepfun": return "#FACC15"
        case "yi": return "#A855F7"
        case "apple": return "#94A3B8"
        case "inception": return "#FB7185"
        default: return "#38BDF8"
        }
    }

    private func scaledSpeed(_ base: Double, year: Int) -> Double {
        let factor: Double
        switch year {
        case ...2022: factor = 0.72
        case 2023: factor = 0.84
        case 2024: factor = 0.94
        case 2025: factor = 1.00
        case 2026: factor = 1.08
        case 2027: factor = 1.16
        default: factor = min(1.42, 1.16 + Double(year - 2027) * 0.045)
        }
        return (base * factor).rounded()
    }

    private func scaledPrice(_ base: Double, year: Int) -> Double {
        let factor: Double
        switch year {
        case ...2023: factor = 1.15
        case 2024...2026: factor = 1.00
        default: factor = max(0.65, 1.00 - Double(year - 2026) * 0.05)
        }
        return max(0.05, ((base * factor) * 100.0).rounded() / 100.0)
    }

    func aaLineup(year: Int, month: Int) -> [CompetitorModelSpec] {
        let ym = year * 100 + month
        let flagship = evolvedFlagship(year: year, month: month)

        // Early AI era (2017–2021): single flagship research/API model per lab
        if year <= 2021 {
            let earlyCoding: Int
            let earlyMath: Int
            let earlySpeed: Double
            let earlyTTFT: Double
            let earlyIn: Double
            let earlyOut: Double
            switch id {
            case "openai":
                earlyCoding = 3; earlyMath = 2; earlySpeed = 42.0; earlyTTFT = 0.85; earlyIn = 3.00; earlyOut = 9.00
            case "google":
                earlyCoding = 2; earlyMath = 4; earlySpeed = 54.0; earlyTTFT = 0.68; earlyIn = 2.40; earlyOut = 7.20
            case "meta":
                earlyCoding = 2; earlyMath = 1; earlySpeed = 48.0; earlyTTFT = 0.72; earlyIn = 0.60; earlyOut = 1.80
            case "anthropic":
                earlyCoding = 4; earlyMath = 2; earlySpeed = 38.0; earlyTTFT = 0.92; earlyIn = 4.00; earlyOut = 12.00
            default:
                earlyCoding = 0; earlyMath = 0; earlySpeed = 40.0; earlyTTFT = 0.85; earlyIn = 1.50; earlyOut = 4.50
            }
            return [
                CompetitorModelSpec(
                    id: "\(id)_flagship",
                    modelName: flagship,
                    tierLabel: prefersOpenSource ? "开源" : "旗舰",
                    eloOffset: 0,
                    codingDelta: earlyCoding,
                    mathDelta: earlyMath,
                    tokensPerSec: earlySpeed,
                    ttftSeconds: earlyTTFT,
                    inputPricePer1M: earlyIn,
                    outputPricePer1M: earlyOut,
                    contextWindow: year >= 2020 ? "4K" : "2K",
                    isOpenSource: prefersOpenSource,
                    isReasoning: false,
                    isFlagship: true
                )
            ]
        }

        switch id {
        case "openai":
            if ym < 202409 {
                let fastName: String
                if ym >= 202405 { fastName = "GPT-4o mini" }
                else if ym >= 202211 { fastName = "GPT-3.5 Turbo" }
                else { fastName = "GPT-3 Curie" }
                let ctx = ym >= 202405 ? "128K" : (ym >= 202303 ? "32K" : "4K")
                return [
                    CompetitorModelSpec(
                        id: "openai_flagship",
                        modelName: flagship,
                        tierLabel: "旗舰",
                        eloOffset: 0,
                        codingDelta: 4,
                        mathDelta: 4,
                        tokensPerSec: scaledSpeed(92.0, year: year),
                        ttftSeconds: 0.78,
                        inputPricePer1M: scaledPrice(ym >= 202405 ? 2.50 : 10.00, year: year),
                        outputPricePer1M: scaledPrice(ym >= 202405 ? 10.00 : 30.00, year: year),
                        contextWindow: ctx,
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "openai_fast",
                        modelName: fastName,
                        tierLabel: "极速",
                        eloOffset: -36,
                        codingDelta: 1,
                        mathDelta: 1,
                        tokensPerSec: scaledSpeed(165.0, year: year),
                        ttftSeconds: 0.36,
                        inputPricePer1M: scaledPrice(0.15, year: year),
                        outputPricePer1M: scaledPrice(0.60, year: year),
                        contextWindow: ym >= 202405 ? "128K" : "16K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else if ym < 202508 {
                let reasonMiniName = ym >= 202504 ? "o4-mini" : "o1-mini"
                let fastName = ym >= 202504 ? "GPT-4.1 mini" : "GPT-4o mini"
                return [
                    CompetitorModelSpec(
                        id: "openai_flagship",
                        modelName: flagship,
                        tierLabel: "推理",
                        eloOffset: 0,
                        codingDelta: 6,
                        mathDelta: 9,
                        tokensPerSec: scaledSpeed(74.0, year: year),
                        ttftSeconds: 6.40,
                        inputPricePer1M: scaledPrice(10.00, year: year),
                        outputPricePer1M: scaledPrice(40.00, year: year),
                        contextWindow: "200K",
                        isOpenSource: false,
                        isReasoning: true,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "openai_reasoning",
                        modelName: reasonMiniName,
                        tierLabel: "推理",
                        eloOffset: -18,
                        codingDelta: 6,
                        mathDelta: 8,
                        tokensPerSec: scaledSpeed(138.0, year: year),
                        ttftSeconds: 2.95,
                        inputPricePer1M: scaledPrice(1.10, year: year),
                        outputPricePer1M: scaledPrice(4.40, year: year),
                        contextWindow: "200K",
                        isOpenSource: false,
                        isReasoning: true,
                        isFlagship: false
                    ),
                    CompetitorModelSpec(
                        id: "openai_fast",
                        modelName: fastName,
                        tierLabel: "极速",
                        eloOffset: -42,
                        codingDelta: 2,
                        mathDelta: 0,
                        tokensPerSec: scaledSpeed(178.0, year: year),
                        ttftSeconds: 0.38,
                        inputPricePer1M: scaledPrice(0.20, year: year),
                        outputPricePer1M: scaledPrice(0.80, year: year),
                        contextWindow: ym >= 202504 ? "1M" : "128K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else {
                let reasonName: String
                if ym >= 203010 { reasonName = "OpenAI o8-Deep" }
                else if ym >= 202804 { reasonName = "OpenAI o7-Pro" }
                else if ym >= 202706 { reasonName = "OpenAI o6-Pro" }
                else if ym >= 202609 { reasonName = "OpenAI o5-pro" }
                else { reasonName = "OpenAI o3-pro" }

                let fastName: String
                if ym >= 203010 { fastName = "GPT-9 Flash" }
                else if ym >= 202804 { fastName = "GPT-8 mini" }
                else if ym >= 202706 { fastName = "GPT-7 mini" }
                else if ym >= 202609 { fastName = "GPT-6 nano" }
                else { fastName = "GPT-5 mini" }

                return [
                    CompetitorModelSpec(
                        id: "openai_flagship",
                        modelName: flagship,
                        tierLabel: "旗舰",
                        eloOffset: 0,
                        codingDelta: 6,
                        mathDelta: 7,
                        tokensPerSec: scaledSpeed(104.0, year: year),
                        ttftSeconds: 1.45,
                        inputPricePer1M: scaledPrice(2.50, year: year),
                        outputPricePer1M: scaledPrice(12.50, year: year),
                        contextWindow: ym >= 202609 ? "1M" : "400K",
                        isOpenSource: false,
                        isReasoning: true,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "openai_reasoning",
                        modelName: reasonName,
                        tierLabel: "推理",
                        eloOffset: 12,
                        codingDelta: 7,
                        mathDelta: 10,
                        tokensPerSec: scaledSpeed(58.0, year: year),
                        ttftSeconds: 7.80,
                        inputPricePer1M: scaledPrice(15.00, year: year),
                        outputPricePer1M: scaledPrice(60.00, year: year),
                        contextWindow: "256K",
                        isOpenSource: false,
                        isReasoning: true,
                        isFlagship: false
                    ),
                    CompetitorModelSpec(
                        id: "openai_fast",
                        modelName: fastName,
                        tierLabel: "极速",
                        eloOffset: -34,
                        codingDelta: 3,
                        mathDelta: 2,
                        tokensPerSec: scaledSpeed(215.0, year: year),
                        ttftSeconds: 0.34,
                        inputPricePer1M: scaledPrice(0.18, year: year),
                        outputPricePer1M: scaledPrice(0.72, year: year),
                        contextWindow: "400K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            }

        case "google":
            if ym < 202503 {
                let fastName: String
                if ym >= 202402 { fastName = "Gemini 1.5 Flash" }
                else if ym >= 202312 { fastName = "Gemini 1.0 Pro" }
                else if ym >= 202305 { fastName = "PaLM 2 Bison" }
                else { fastName = "PaLM 62B" }
                return [
                    CompetitorModelSpec(
                        id: "google_flagship",
                        modelName: flagship,
                        tierLabel: "旗舰",
                        eloOffset: 0,
                        codingDelta: 2,
                        mathDelta: 4,
                        tokensPerSec: scaledSpeed(112.0, year: year),
                        ttftSeconds: 0.92,
                        inputPricePer1M: scaledPrice(1.25, year: year),
                        outputPricePer1M: scaledPrice(5.00, year: year),
                        contextWindow: ym >= 202402 ? "2M" : "32K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "google_fast",
                        modelName: fastName,
                        tierLabel: "极速",
                        eloOffset: -34,
                        codingDelta: 0,
                        mathDelta: 1,
                        tokensPerSec: scaledSpeed(225.0, year: year),
                        ttftSeconds: 0.32,
                        inputPricePer1M: scaledPrice(0.08, year: year),
                        outputPricePer1M: scaledPrice(0.32, year: year),
                        contextWindow: ym >= 202402 ? "1M" : "32K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else {
                let flashName: String
                if ym >= 203010 { flashName = "Gemini 7 Flash" }
                else if ym >= 202804 { flashName = "Gemini 5.5 Flash" }
                else if ym >= 202610 { flashName = "Gemini 4 Flash" }
                else if ym >= 202602 { flashName = "Gemini 3.1 Flash" }
                else { flashName = "Gemini 2.5 Flash" }

                let openName: String
                if ym >= 202905 { openName = "Gemma 5 70B" }
                else if ym >= 202706 { openName = "Gemma 4 32B" }
                else { openName = "Gemma 3 27B" }

                return [
                    CompetitorModelSpec(
                        id: "google_flagship",
                        modelName: flagship,
                        tierLabel: "旗舰",
                        eloOffset: 0,
                        codingDelta: 5,
                        mathDelta: 7,
                        tokensPerSec: scaledSpeed(156.0, year: year),
                        ttftSeconds: 1.65,
                        inputPricePer1M: scaledPrice(1.25, year: year),
                        outputPricePer1M: scaledPrice(10.00, year: year),
                        contextWindow: "2M",
                        isOpenSource: false,
                        isReasoning: true,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "google_fast",
                        modelName: flashName,
                        tierLabel: "极速",
                        eloOffset: -26,
                        codingDelta: 3,
                        mathDelta: 4,
                        tokensPerSec: scaledSpeed(285.0, year: year),
                        ttftSeconds: 0.31,
                        inputPricePer1M: scaledPrice(0.15, year: year),
                        outputPricePer1M: scaledPrice(0.60, year: year),
                        contextWindow: ym >= 202602 ? "2M" : "1M",
                        isOpenSource: false,
                        isReasoning: true,
                        isFlagship: false
                    ),
                    CompetitorModelSpec(
                        id: "google_open",
                        modelName: openName,
                        tierLabel: "开源",
                        eloOffset: -52,
                        codingDelta: 1,
                        mathDelta: 2,
                        tokensPerSec: scaledSpeed(172.0, year: year),
                        ttftSeconds: 0.38,
                        inputPricePer1M: scaledPrice(0.10, year: year),
                        outputPricePer1M: scaledPrice(0.30, year: year),
                        contextWindow: "128K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            }

        case "anthropic":
            if ym < 202403 {
                return [
                    CompetitorModelSpec(
                        id: "anthropic_flagship",
                        modelName: flagship,
                        tierLabel: "旗舰",
                        eloOffset: 0,
                        codingDelta: 5,
                        mathDelta: 2,
                        tokensPerSec: scaledSpeed(68.0, year: year),
                        ttftSeconds: 0.95,
                        inputPricePer1M: scaledPrice(8.00, year: year),
                        outputPricePer1M: scaledPrice(24.00, year: year),
                        contextWindow: ym >= 202307 ? "200K" : "100K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "anthropic_fast",
                        modelName: "Claude Instant 1.2",
                        tierLabel: "极速",
                        eloOffset: -42,
                        codingDelta: 2,
                        mathDelta: -1,
                        tokensPerSec: scaledSpeed(148.0, year: year),
                        ttftSeconds: 0.42,
                        inputPricePer1M: scaledPrice(0.80, year: year),
                        outputPricePer1M: scaledPrice(2.40, year: year),
                        contextWindow: "100K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else if ym < 202406 {
                return [
                    CompetitorModelSpec(
                        id: "anthropic_flagship",
                        modelName: flagship,
                        tierLabel: "旗舰",
                        eloOffset: 0,
                        codingDelta: 6,
                        mathDelta: 3,
                        tokensPerSec: scaledSpeed(56.0, year: year),
                        ttftSeconds: 1.55,
                        inputPricePer1M: scaledPrice(15.00, year: year),
                        outputPricePer1M: scaledPrice(75.00, year: year),
                        contextWindow: "200K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "anthropic_sonnet",
                        modelName: "Claude 3 Sonnet",
                        tierLabel: "编程",
                        eloOffset: -20,
                        codingDelta: 5,
                        mathDelta: 1,
                        tokensPerSec: scaledSpeed(84.0, year: year),
                        ttftSeconds: 0.96,
                        inputPricePer1M: scaledPrice(3.00, year: year),
                        outputPricePer1M: scaledPrice(15.00, year: year),
                        contextWindow: "200K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: false
                    ),
                    CompetitorModelSpec(
                        id: "anthropic_fast",
                        modelName: "Claude 3 Haiku",
                        tierLabel: "极速",
                        eloOffset: -48,
                        codingDelta: 2,
                        mathDelta: -1,
                        tokensPerSec: scaledSpeed(162.0, year: year),
                        ttftSeconds: 0.36,
                        inputPricePer1M: scaledPrice(0.25, year: year),
                        outputPricePer1M: scaledPrice(1.25, year: year),
                        contextWindow: "200K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else if ym < 202505 {
                let isThinking = ym >= 202502
                return [
                    CompetitorModelSpec(
                        id: "anthropic_flagship",
                        modelName: flagship,
                        tierLabel: "旗舰",
                        eloOffset: 0,
                        codingDelta: 9,
                        mathDelta: 4,
                        tokensPerSec: scaledSpeed(82.0, year: year),
                        ttftSeconds: 0.94,
                        inputPricePer1M: scaledPrice(3.00, year: year),
                        outputPricePer1M: scaledPrice(15.00, year: year),
                        contextWindow: "200K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "anthropic_reasoning",
                        modelName: isThinking ? "Claude 3.7 Thinking" : "Claude 3 Opus",
                        tierLabel: isThinking ? "推理" : "旗舰",
                        eloOffset: isThinking ? 8 : -10,
                        codingDelta: isThinking ? 10 : 6,
                        mathDelta: isThinking ? 7 : 3,
                        tokensPerSec: scaledSpeed(isThinking ? 68.0 : 54.0, year: year),
                        ttftSeconds: isThinking ? 3.85 : 1.62,
                        inputPricePer1M: scaledPrice(isThinking ? 3.00 : 15.00, year: year),
                        outputPricePer1M: scaledPrice(isThinking ? 15.00 : 75.00, year: year),
                        contextWindow: "200K",
                        isOpenSource: false,
                        isReasoning: isThinking,
                        isFlagship: false
                    ),
                    CompetitorModelSpec(
                        id: "anthropic_fast",
                        modelName: ym >= 202410 ? "Claude 3.5 Haiku" : "Claude 3 Haiku",
                        tierLabel: "极速",
                        eloOffset: -40,
                        codingDelta: 5,
                        mathDelta: 0,
                        tokensPerSec: scaledSpeed(168.0, year: year),
                        ttftSeconds: 0.38,
                        inputPricePer1M: scaledPrice(0.80, year: year),
                        outputPricePer1M: scaledPrice(4.00, year: year),
                        contextWindow: "200K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else {
                let sonnetName: String
                if ym >= 203104 { sonnetName = "Claude 8 Sonnet" }
                else if ym >= 202908 { sonnetName = "Claude 7 Sonnet" }
                else if ym >= 202706 { sonnetName = "Claude 6 Sonnet" }
                else if ym >= 202606 { sonnetName = "Claude 5 Sonnet" }
                else { sonnetName = "Claude Sonnet 4" }

                let haikuName: String
                if ym >= 203104 { haikuName = "Claude 8 Haiku" }
                else if ym >= 202908 { haikuName = "Claude 7 Haiku" }
                else if ym >= 202706 { haikuName = "Claude 6 Haiku" }
                else if ym >= 202606 { haikuName = "Claude 5 Haiku" }
                else { haikuName = "Claude Haiku 4" }

                return [
                    CompetitorModelSpec(
                        id: "anthropic_flagship",
                        modelName: flagship,
                        tierLabel: "旗舰",
                        eloOffset: 0,
                        codingDelta: 9,
                        mathDelta: 6,
                        tokensPerSec: scaledSpeed(66.0, year: year),
                        ttftSeconds: 2.15,
                        inputPricePer1M: scaledPrice(15.00, year: year),
                        outputPricePer1M: scaledPrice(75.00, year: year),
                        contextWindow: ym >= 202606 ? "1M" : "200K",
                        isOpenSource: false,
                        isReasoning: true,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "anthropic_sonnet",
                        modelName: sonnetName,
                        tierLabel: "编程",
                        eloOffset: -8,
                        codingDelta: 10,
                        mathDelta: 5,
                        tokensPerSec: scaledSpeed(96.0, year: year),
                        ttftSeconds: 1.05,
                        inputPricePer1M: scaledPrice(3.00, year: year),
                        outputPricePer1M: scaledPrice(15.00, year: year),
                        contextWindow: ym >= 202606 ? "1M" : "200K",
                        isOpenSource: false,
                        isReasoning: true,
                        isFlagship: false
                    ),
                    CompetitorModelSpec(
                        id: "anthropic_fast",
                        modelName: haikuName,
                        tierLabel: "极速",
                        eloOffset: -38,
                        codingDelta: 5,
                        mathDelta: 1,
                        tokensPerSec: scaledSpeed(186.0, year: year),
                        ttftSeconds: 0.35,
                        inputPricePer1M: scaledPrice(0.80, year: year),
                        outputPricePer1M: scaledPrice(4.00, year: year),
                        contextWindow: "200K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            }

        case "deepseek":
            if ym < 202501 {
                let coderName: String
                if ym >= 202412 { coderName = "DeepSeek-Coder-V2.5" }
                else if ym >= 202405 { coderName = "DeepSeek-Coder-V2" }
                else { coderName = "DeepSeek-Coder 33B" }
                return [
                    CompetitorModelSpec(
                        id: "deepseek_flagship",
                        modelName: flagship,
                        tierLabel: "开源",
                        eloOffset: 0,
                        codingDelta: 6,
                        mathDelta: 5,
                        tokensPerSec: scaledSpeed(94.0, year: year),
                        ttftSeconds: 0.76,
                        inputPricePer1M: scaledPrice(0.27, year: year),
                        outputPricePer1M: scaledPrice(1.10, year: year),
                        contextWindow: "128K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "deepseek_coder",
                        modelName: coderName,
                        tierLabel: "编程",
                        eloOffset: -18,
                        codingDelta: 9,
                        mathDelta: 4,
                        tokensPerSec: scaledSpeed(118.0, year: year),
                        ttftSeconds: 0.58,
                        inputPricePer1M: scaledPrice(0.14, year: year),
                        outputPricePer1M: scaledPrice(0.28, year: year),
                        contextWindow: "128K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else if ym < 202604 {
                return [
                    CompetitorModelSpec(
                        id: "deepseek_flagship",
                        modelName: flagship,
                        tierLabel: "推理",
                        eloOffset: 0,
                        codingDelta: 7,
                        mathDelta: 9,
                        tokensPerSec: scaledSpeed(72.0, year: year),
                        ttftSeconds: 4.20,
                        inputPricePer1M: scaledPrice(0.55, year: year),
                        outputPricePer1M: scaledPrice(2.19, year: year),
                        contextWindow: "128K",
                        isOpenSource: true,
                        isReasoning: true,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "deepseek_fast",
                        modelName: "DeepSeek-V3",
                        tierLabel: "极速",
                        eloOffset: -14,
                        codingDelta: 6,
                        mathDelta: 4,
                        tokensPerSec: scaledSpeed(128.0, year: year),
                        ttftSeconds: 0.62,
                        inputPricePer1M: scaledPrice(0.27, year: year),
                        outputPricePer1M: scaledPrice(1.10, year: year),
                        contextWindow: "128K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else if ym < 202705 {
                let isFlashFlagship = ym >= 202612
                return [
                    CompetitorModelSpec(
                        id: "deepseek_flagship",
                        modelName: flagship,
                        tierLabel: isFlashFlagship ? "极速" : "开源",
                        eloOffset: 0,
                        codingDelta: 7,
                        mathDelta: 7,
                        tokensPerSec: scaledSpeed(isFlashFlagship ? 175.0 : 124.0, year: year),
                        ttftSeconds: isFlashFlagship ? 0.44 : 0.72,
                        inputPricePer1M: scaledPrice(0.28, year: year),
                        outputPricePer1M: scaledPrice(1.12, year: year),
                        contextWindow: "1M",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "deepseek_reasoning",
                        modelName: isFlashFlagship ? "DeepSeek-R1.5" : "DeepSeek-R1-0528",
                        tierLabel: "推理",
                        eloOffset: 8,
                        codingDelta: 8,
                        mathDelta: 10,
                        tokensPerSec: scaledSpeed(84.0, year: year),
                        ttftSeconds: 3.90,
                        inputPricePer1M: scaledPrice(0.55, year: year),
                        outputPricePer1M: scaledPrice(2.19, year: year),
                        contextWindow: "256K",
                        isOpenSource: true,
                        isReasoning: true,
                        isFlagship: false
                    ),
                    CompetitorModelSpec(
                        id: "deepseek_fast",
                        modelName: isFlashFlagship ? "DeepSeek-V4-Lite" : "DeepSeek-V3-0324",
                        tierLabel: "极速",
                        eloOffset: -26,
                        codingDelta: 5,
                        mathDelta: 3,
                        tokensPerSec: scaledSpeed(198.0, year: year),
                        ttftSeconds: 0.38,
                        inputPricePer1M: scaledPrice(0.14, year: year),
                        outputPricePer1M: scaledPrice(0.56, year: year),
                        contextWindow: "256K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else {
                let fastName: String
                if ym >= 203101 { fastName = "DeepSeek-V7 Flash" }
                else if ym >= 202907 { fastName = "DeepSeek-V6 Flash" }
                else { fastName = "DeepSeek-V5 Flash" }
                let coderName = ym >= 202907 ? "DeepSeek-Coder-V5" : "DeepSeek-Coder-V4"
                return [
                    CompetitorModelSpec(
                        id: "deepseek_flagship",
                        modelName: flagship,
                        tierLabel: "推理",
                        eloOffset: 0,
                        codingDelta: 8,
                        mathDelta: 10,
                        tokensPerSec: scaledSpeed(106.0, year: year),
                        ttftSeconds: 3.10,
                        inputPricePer1M: scaledPrice(0.55, year: year),
                        outputPricePer1M: scaledPrice(2.20, year: year),
                        contextWindow: "1M",
                        isOpenSource: true,
                        isReasoning: true,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "deepseek_fast",
                        modelName: fastName,
                        tierLabel: "极速",
                        eloOffset: -24,
                        codingDelta: 5,
                        mathDelta: 4,
                        tokensPerSec: scaledSpeed(212.0, year: year),
                        ttftSeconds: 0.34,
                        inputPricePer1M: scaledPrice(0.15, year: year),
                        outputPricePer1M: scaledPrice(0.60, year: year),
                        contextWindow: "1M",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: false
                    ),
                    CompetitorModelSpec(
                        id: "deepseek_coder",
                        modelName: coderName,
                        tierLabel: "编程",
                        eloOffset: -12,
                        codingDelta: 10,
                        mathDelta: 5,
                        tokensPerSec: scaledSpeed(156.0, year: year),
                        ttftSeconds: 0.52,
                        inputPricePer1M: scaledPrice(0.24, year: year),
                        outputPricePer1M: scaledPrice(0.96, year: year),
                        contextWindow: "512K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            }

        case "alibaba":
            if ym < 202409 {
                return [
                    CompetitorModelSpec(
                        id: "alibaba_flagship",
                        modelName: flagship,
                        tierLabel: "开源",
                        eloOffset: 0,
                        codingDelta: 4,
                        mathDelta: 4,
                        tokensPerSec: scaledSpeed(112.0, year: year),
                        ttftSeconds: 0.68,
                        inputPricePer1M: scaledPrice(0.45, year: year),
                        outputPricePer1M: scaledPrice(1.80, year: year),
                        contextWindow: "128K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "alibaba_fast",
                        modelName: "Qwen-14B-Turbo",
                        tierLabel: "极速",
                        eloOffset: -38,
                        codingDelta: 2,
                        mathDelta: 1,
                        tokensPerSec: scaledSpeed(188.0, year: year),
                        ttftSeconds: 0.36,
                        inputPricePer1M: scaledPrice(0.10, year: year),
                        outputPricePer1M: scaledPrice(0.40, year: year),
                        contextWindow: "128K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else {
                let coderName: String
                if ym >= 202805 { coderName = "Qwen 4 Coder" }
                else if ym >= 202608 { coderName = "Qwen3.5-Coder" }
                else if ym >= 202504 { coderName = "Qwen3-Coder-480B" }
                else { coderName = "Qwen2.5-Coder-32B" }

                let qwqName: String
                if ym >= 202805 { qwqName = "QwQ-4 Reasoning" }
                else if ym >= 202608 { qwqName = "QwQ-3.5" }
                else if ym >= 202504 { qwqName = "QwQ-Max" }
                else { qwqName = "QwQ-32B" }

                let flagshipOpen = (ym >= 202504 && ym < 202608)
                return [
                    CompetitorModelSpec(
                        id: "alibaba_flagship",
                        modelName: flagship,
                        tierLabel: flagshipOpen ? "开源" : "旗舰",
                        eloOffset: 0,
                        codingDelta: 5,
                        mathDelta: 6,
                        tokensPerSec: scaledSpeed(126.0, year: year),
                        ttftSeconds: 0.88,
                        inputPricePer1M: scaledPrice(flagshipOpen ? 0.40 : 1.20, year: year),
                        outputPricePer1M: scaledPrice(flagshipOpen ? 1.60 : 4.80, year: year),
                        contextWindow: ym >= 202504 ? "1M" : "256K",
                        isOpenSource: flagshipOpen,
                        isReasoning: ym >= 202504,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "alibaba_coder",
                        modelName: coderName,
                        tierLabel: "编程",
                        eloOffset: -16,
                        codingDelta: 10,
                        mathDelta: 3,
                        tokensPerSec: scaledSpeed(158.0, year: year),
                        ttftSeconds: 0.48,
                        inputPricePer1M: scaledPrice(0.25, year: year),
                        outputPricePer1M: scaledPrice(1.00, year: year),
                        contextWindow: "256K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: false
                    ),
                    CompetitorModelSpec(
                        id: "alibaba_reasoning",
                        modelName: qwqName,
                        tierLabel: "推理",
                        eloOffset: -6,
                        codingDelta: 4,
                        mathDelta: 9,
                        tokensPerSec: scaledSpeed(98.0, year: year),
                        ttftSeconds: 3.45,
                        inputPricePer1M: scaledPrice(0.30, year: year),
                        outputPricePer1M: scaledPrice(1.20, year: year),
                        contextWindow: "128K",
                        isOpenSource: true,
                        isReasoning: true,
                        isFlagship: false
                    )
                ]
            }

        case "xai":
            let miniName: String
            if ym >= 203002 { miniName = "Grok 7 Mini" }
            else if ym >= 202703 { miniName = "Grok 5 Mini" }
            else if ym >= 202607 { miniName = "Grok 4.5 Mini" }
            else if ym >= 202502 { miniName = "Grok 3 Mini" }
            else if ym >= 202408 { miniName = "Grok 2 mini" }
            else { miniName = "Grok-1.5 Mini" }
            let isReasonEra = ym >= 202502
            return [
                CompetitorModelSpec(
                    id: "xai_flagship",
                    modelName: flagship,
                    tierLabel: "旗舰",
                    eloOffset: 0,
                    codingDelta: 4,
                    mathDelta: 6,
                    tokensPerSec: scaledSpeed(112.0, year: year),
                    ttftSeconds: isReasonEra ? 1.85 : 0.86,
                    inputPricePer1M: scaledPrice(3.00, year: year),
                    outputPricePer1M: scaledPrice(15.00, year: year),
                    contextWindow: ym >= 202502 ? "1M" : "128K",
                    isOpenSource: ym < 202408,
                    isReasoning: isReasonEra,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "xai_fast",
                    modelName: miniName,
                    tierLabel: isReasonEra ? "推理" : "极速",
                    eloOffset: -28,
                    codingDelta: 3,
                    mathDelta: isReasonEra ? 7 : 1,
                    tokensPerSec: scaledSpeed(192.0, year: year),
                    ttftSeconds: isReasonEra ? 1.20 : 0.42,
                    inputPricePer1M: scaledPrice(0.30, year: year),
                    outputPricePer1M: scaledPrice(0.50, year: year),
                    contextWindow: "256K",
                    isOpenSource: false,
                    isReasoning: isReasonEra,
                    isFlagship: false
                )
            ]

        case "meta":
            let secondName: String
            let secondTier: String
            let secondCtx: String
            if ym >= 202806 {
                secondName = "Llama 6 Scout"; secondTier = "极速"; secondCtx = "10M"
            } else if ym >= 202504 {
                secondName = "Llama 4 Scout"; secondTier = "极速"; secondCtx = "10M"
            } else if ym >= 202412 {
                secondName = "Llama 3.3 70B"; secondTier = "极速"; secondCtx = "128K"
            } else if ym >= 202407 {
                secondName = "Llama 3.1 70B"; secondTier = "极速"; secondCtx = "128K"
            } else if ym >= 202307 {
                secondName = "Code Llama 34B"; secondTier = "编程"; secondCtx = "32K"
            } else if ym >= 202302 {
                secondName = "LLaMA 13B"; secondTier = "开源"; secondCtx = "4K"
            } else {
                secondName = "OPT-175B"; secondTier = "开源"; secondCtx = "4K"
            }
            return [
                CompetitorModelSpec(
                    id: "meta_flagship",
                    modelName: flagship,
                    tierLabel: "开源",
                    eloOffset: 0,
                    codingDelta: 2,
                    mathDelta: 2,
                    tokensPerSec: scaledSpeed(132.0, year: year),
                    ttftSeconds: 0.64,
                    inputPricePer1M: scaledPrice(0.27, year: year),
                    outputPricePer1M: scaledPrice(0.85, year: year),
                    contextWindow: ym >= 202504 ? "1M" : (ym >= 202407 ? "128K" : "32K"),
                    isOpenSource: true,
                    isReasoning: ym >= 202604,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "meta_fast",
                    modelName: secondName,
                    tierLabel: secondTier,
                    eloOffset: -30,
                    codingDelta: secondTier == "编程" ? 7 : 1,
                    mathDelta: 0,
                    tokensPerSec: scaledSpeed(245.0, year: year),
                    ttftSeconds: 0.30,
                    inputPricePer1M: scaledPrice(0.11, year: year),
                    outputPricePer1M: scaledPrice(0.34, year: year),
                    contextWindow: secondCtx,
                    isOpenSource: true,
                    isReasoning: false,
                    isFlagship: false
                )
            ]

        case "mistral":
            if ym < 202407 {
                return [
                    CompetitorModelSpec(
                        id: "mistral_flagship",
                        modelName: flagship,
                        tierLabel: "开源",
                        eloOffset: 0,
                        codingDelta: 3,
                        mathDelta: 2,
                        tokensPerSec: scaledSpeed(142.0, year: year),
                        ttftSeconds: 0.48,
                        inputPricePer1M: scaledPrice(0.24, year: year),
                        outputPricePer1M: scaledPrice(0.72, year: year),
                        contextWindow: "32K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "mistral_coder",
                        modelName: ym >= 202405 ? "Codestral 22B" : "Mistral 7B Instruct",
                        tierLabel: "编程",
                        eloOffset: -20,
                        codingDelta: 8,
                        mathDelta: 1,
                        tokensPerSec: scaledSpeed(176.0, year: year),
                        ttftSeconds: 0.36,
                        inputPricePer1M: scaledPrice(0.20, year: year),
                        outputPricePer1M: scaledPrice(0.60, year: year),
                        contextWindow: "32K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else {
                let coderName: String
                if ym >= 202701 { coderName = "Codestral 3" }
                else if ym >= 202501 { coderName = "Codestral 25.01" }
                else { coderName = "Codestral 22B" }

                let smallName: String
                if ym >= 202701 { smallName = "Mistral Small 4" }
                else if ym >= 202501 { smallName = "Mistral Small 3" }
                else { smallName = "Mixtral 8x22B" }

                return [
                    CompetitorModelSpec(
                        id: "mistral_flagship",
                        modelName: flagship,
                        tierLabel: "旗舰",
                        eloOffset: 0,
                        codingDelta: 4,
                        mathDelta: 3,
                        tokensPerSec: scaledSpeed(126.0, year: year),
                        ttftSeconds: 0.68,
                        inputPricePer1M: scaledPrice(2.00, year: year),
                        outputPricePer1M: scaledPrice(6.00, year: year),
                        contextWindow: ym >= 202512 ? "256K" : "128K",
                        isOpenSource: false,
                        isReasoning: ym >= 202512,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "mistral_coder",
                        modelName: coderName,
                        tierLabel: "编程",
                        eloOffset: -18,
                        codingDelta: 9,
                        mathDelta: 2,
                        tokensPerSec: scaledSpeed(188.0, year: year),
                        ttftSeconds: 0.34,
                        inputPricePer1M: scaledPrice(0.30, year: year),
                        outputPricePer1M: scaledPrice(0.90, year: year),
                        contextWindow: "256K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: false
                    ),
                    CompetitorModelSpec(
                        id: "mistral_fast",
                        modelName: smallName,
                        tierLabel: "开源",
                        eloOffset: -42,
                        codingDelta: 2,
                        mathDelta: 0,
                        tokensPerSec: scaledSpeed(224.0, year: year),
                        ttftSeconds: 0.28,
                        inputPricePer1M: scaledPrice(0.10, year: year),
                        outputPricePer1M: scaledPrice(0.30, year: year),
                        contextWindow: "128K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            }

        case "moonshot":
            if ym < 202507 {
                let isK15 = ym >= 202501
                return [
                    CompetitorModelSpec(
                        id: "moonshot_flagship",
                        modelName: flagship,
                        tierLabel: isK15 ? "推理" : "旗舰",
                        eloOffset: 0,
                        codingDelta: 4,
                        mathDelta: isK15 ? 8 : 3,
                        tokensPerSec: scaledSpeed(isK15 ? 82.0 : 96.0, year: year),
                        ttftSeconds: isK15 ? 3.60 : 0.85,
                        inputPricePer1M: scaledPrice(0.80, year: year),
                        outputPricePer1M: scaledPrice(3.20, year: year),
                        contextWindow: isK15 ? "256K" : "200K",
                        isOpenSource: false,
                        isReasoning: isK15,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "moonshot_fast",
                        modelName: isK15 ? "Kimi k1.5 Short-CoT" : "Moonshot-v1-32K",
                        tierLabel: "极速",
                        eloOffset: -26,
                        codingDelta: 2,
                        mathDelta: 3,
                        tokensPerSec: scaledSpeed(158.0, year: year),
                        ttftSeconds: 0.46,
                        inputPricePer1M: scaledPrice(0.25, year: year),
                        outputPricePer1M: scaledPrice(1.00, year: year),
                        contextWindow: isK15 ? "128K" : "32K",
                        isOpenSource: false,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else {
                let thinkingName: String
                if ym >= 202906 { thinkingName = "Kimi K5 Thinking" }
                else if ym >= 202708 { thinkingName = "Kimi K4 Thinking" }
                else if ym >= 202610 { thinkingName = "Kimi K3 Thinking" }
                else { thinkingName = "Kimi K2 Thinking" }
                return [
                    CompetitorModelSpec(
                        id: "moonshot_flagship",
                        modelName: flagship,
                        tierLabel: "开源",
                        eloOffset: 0,
                        codingDelta: 6,
                        mathDelta: 5,
                        tokensPerSec: scaledSpeed(114.0, year: year),
                        ttftSeconds: 0.78,
                        inputPricePer1M: scaledPrice(0.60, year: year),
                        outputPricePer1M: scaledPrice(2.50, year: year),
                        contextWindow: ym >= 202610 ? "2M" : "256K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "moonshot_reasoning",
                        modelName: thinkingName,
                        tierLabel: "推理",
                        eloOffset: 9,
                        codingDelta: 7,
                        mathDelta: 9,
                        tokensPerSec: scaledSpeed(76.0, year: year),
                        ttftSeconds: 4.10,
                        inputPricePer1M: scaledPrice(0.85, year: year),
                        outputPricePer1M: scaledPrice(3.40, year: year),
                        contextWindow: "256K",
                        isOpenSource: true,
                        isReasoning: true,
                        isFlagship: false
                    )
                ]
            }

        case "bytedance":
            let liteName: String
            if ym >= 202709 { liteName = "Doubao-3-Lite" }
            else if ym >= 202605 { liteName = "Doubao-2-Lite" }
            else { liteName = "Doubao-1.5-Lite" }
            let isSeed = ym >= 202504
            return [
                CompetitorModelSpec(
                    id: "bytedance_flagship",
                    modelName: flagship,
                    tierLabel: isSeed ? "推理" : "旗舰",
                    eloOffset: 0,
                    codingDelta: 4,
                    mathDelta: isSeed ? 7 : 3,
                    tokensPerSec: scaledSpeed(isSeed ? 118.0 : 142.0, year: year),
                    ttftSeconds: isSeed ? 2.85 : 0.62,
                    inputPricePer1M: scaledPrice(0.45, year: year),
                    outputPricePer1M: scaledPrice(1.80, year: year),
                    contextWindow: ym >= 202605 ? "1M" : "256K",
                    isOpenSource: false,
                    isReasoning: isSeed,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "bytedance_fast",
                    modelName: liteName,
                    tierLabel: "极速",
                    eloOffset: -34,
                    codingDelta: 1,
                    mathDelta: 1,
                    tokensPerSec: scaledSpeed(242.0, year: year),
                    ttftSeconds: 0.28,
                    inputPricePer1M: scaledPrice(0.08, year: year),
                    outputPricePer1M: scaledPrice(0.24, year: year),
                    contextWindow: "128K",
                    isOpenSource: false,
                    isReasoning: false,
                    isFlagship: false
                )
            ]

        case "zhipu":
            if ym < 202501 {
                return [
                    CompetitorModelSpec(
                        id: "zhipu_flagship",
                        modelName: flagship,
                        tierLabel: ym < 202401 ? "开源" : "旗舰",
                        eloOffset: 0,
                        codingDelta: 3,
                        mathDelta: 3,
                        tokensPerSec: scaledSpeed(104.0, year: year),
                        ttftSeconds: 0.72,
                        inputPricePer1M: scaledPrice(0.50, year: year),
                        outputPricePer1M: scaledPrice(2.00, year: year),
                        contextWindow: "128K",
                        isOpenSource: ym < 202401,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "zhipu_fast",
                        modelName: ym >= 202401 ? "GLM-4-Flash" : "ChatGLM-6B",
                        tierLabel: "极速",
                        eloOffset: -38,
                        codingDelta: 1,
                        mathDelta: 0,
                        tokensPerSec: scaledSpeed(196.0, year: year),
                        ttftSeconds: 0.34,
                        inputPricePer1M: scaledPrice(0.06, year: year),
                        outputPricePer1M: scaledPrice(0.24, year: year),
                        contextWindow: "128K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: false
                    )
                ]
            } else {
                let zName: String
                if ym >= 202905 { zName = "GLM-Z3" }
                else if ym >= 202704 { zName = "GLM-Z2" }
                else { zName = "GLM-Z1" }
                return [
                    CompetitorModelSpec(
                        id: "zhipu_flagship",
                        modelName: flagship,
                        tierLabel: "开源",
                        eloOffset: 0,
                        codingDelta: 5,
                        mathDelta: 4,
                        tokensPerSec: scaledSpeed(118.0, year: year),
                        ttftSeconds: 0.68,
                        inputPricePer1M: scaledPrice(0.45, year: year),
                        outputPricePer1M: scaledPrice(1.80, year: year),
                        contextWindow: ym >= 202508 ? "256K" : "128K",
                        isOpenSource: true,
                        isReasoning: false,
                        isFlagship: true
                    ),
                    CompetitorModelSpec(
                        id: "zhipu_reasoning",
                        modelName: zName,
                        tierLabel: "推理",
                        eloOffset: 6,
                        codingDelta: 4,
                        mathDelta: 8,
                        tokensPerSec: scaledSpeed(86.0, year: year),
                        ttftSeconds: 3.35,
                        inputPricePer1M: scaledPrice(0.35, year: year),
                        outputPricePer1M: scaledPrice(1.40, year: year),
                        contextWindow: "128K",
                        isOpenSource: true,
                        isReasoning: true,
                        isFlagship: false
                    )
                ]
            }

        case "minimax":
            let isMSeries = ym >= 202506
            let secondName = ym >= 202706 ? "MiniMax-M2-Flash" : "MiniMax-Text-01"
            return [
                CompetitorModelSpec(
                    id: "minimax_flagship",
                    modelName: flagship,
                    tierLabel: isMSeries ? "推理" : "开源",
                    eloOffset: 0,
                    codingDelta: 4,
                    mathDelta: isMSeries ? 7 : 3,
                    tokensPerSec: scaledSpeed(isMSeries ? 108.0 : 122.0, year: year),
                    ttftSeconds: isMSeries ? 2.95 : 0.74,
                    inputPricePer1M: scaledPrice(0.40, year: year),
                    outputPricePer1M: scaledPrice(2.20, year: year),
                    contextWindow: isMSeries ? "1M" : "4M",
                    isOpenSource: true,
                    isReasoning: isMSeries,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "minimax_fast",
                    modelName: secondName,
                    tierLabel: "极速",
                    eloOffset: -24,
                    codingDelta: 2,
                    mathDelta: 1,
                    tokensPerSec: scaledSpeed(176.0, year: year),
                    ttftSeconds: 0.42,
                    inputPricePer1M: scaledPrice(0.20, year: year),
                    outputPricePer1M: scaledPrice(1.10, year: year),
                    contextWindow: "4M",
                    isOpenSource: true,
                    isReasoning: false,
                    isFlagship: false
                )
            ]

        // MARK: - 10 Newly Added Real-World AI Labs
        case "cohere":
            let fastName: String
            if ym >= 202609 { fastName = "Command A2 Light" }
            else if ym >= 202503 { fastName = "Command R7B" }
            else if ym >= 202404 { fastName = "Command R" }
            else { fastName = "Command Light" }
            return [
                CompetitorModelSpec(
                    id: "cohere_flagship",
                    modelName: flagship,
                    tierLabel: "旗舰",
                    eloOffset: 0,
                    codingDelta: 3,
                    mathDelta: 2,
                    tokensPerSec: scaledSpeed(118.0, year: year),
                    ttftSeconds: 0.72,
                    inputPricePer1M: scaledPrice(2.50, year: year),
                    outputPricePer1M: scaledPrice(10.00, year: year),
                    contextWindow: ym >= 202503 ? "256K" : "128K",
                    isOpenSource: false,
                    isReasoning: ym >= 202609,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "cohere_fast",
                    modelName: fastName,
                    tierLabel: "极速",
                    eloOffset: -36,
                    codingDelta: 1,
                    mathDelta: 0,
                    tokensPerSec: scaledSpeed(188.0, year: year),
                    ttftSeconds: 0.34,
                    inputPricePer1M: scaledPrice(0.15, year: year),
                    outputPricePer1M: scaledPrice(0.60, year: year),
                    contextWindow: "128K",
                    isOpenSource: false,
                    isReasoning: false,
                    isFlagship: false
                )
            ]

        case "amazon":
            let fastName: String
            if ym >= 202705 { fastName = "Nova 2 Micro" }
            else if ym >= 202412 { fastName = "Nova Lite" }
            else { fastName = "Titan Express" }
            return [
                CompetitorModelSpec(
                    id: "amazon_flagship",
                    modelName: flagship,
                    tierLabel: "旗舰",
                    eloOffset: 0,
                    codingDelta: 2,
                    mathDelta: 2,
                    tokensPerSec: scaledSpeed(138.0, year: year),
                    ttftSeconds: 0.64,
                    inputPricePer1M: scaledPrice(ym >= 202504 ? 2.50 : 0.80, year: year),
                    outputPricePer1M: scaledPrice(ym >= 202504 ? 12.50 : 3.20, year: year),
                    contextWindow: ym >= 202504 ? "1M" : "256K",
                    isOpenSource: false,
                    isReasoning: ym >= 202705,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "amazon_fast",
                    modelName: fastName,
                    tierLabel: "极速",
                    eloOffset: -34,
                    codingDelta: 0,
                    mathDelta: -1,
                    tokensPerSec: scaledSpeed(248.0, year: year),
                    ttftSeconds: 0.26,
                    inputPricePer1M: scaledPrice(0.06, year: year),
                    outputPricePer1M: scaledPrice(0.24, year: year),
                    contextWindow: "256K",
                    isOpenSource: false,
                    isReasoning: false,
                    isFlagship: false
                )
            ]

        case "nvidia":
            let superName: String
            if ym >= 202806 { superName = "Nemotron-6 Super" }
            else if ym >= 202606 { superName = "Nemotron-5 Super" }
            else if ym >= 202503 { superName = "Llama-Nemotron Super 49B" }
            else { superName = "Nemotron-4 Mini 4B" }
            let isReason = ym >= 202503
            return [
                CompetitorModelSpec(
                    id: "nvidia_flagship",
                    modelName: flagship,
                    tierLabel: isReason ? "推理" : "开源",
                    eloOffset: 0,
                    codingDelta: 5,
                    mathDelta: isReason ? 8 : 3,
                    tokensPerSec: scaledSpeed(154.0, year: year),
                    ttftSeconds: isReason ? 2.65 : 0.56,
                    inputPricePer1M: scaledPrice(0.50, year: year),
                    outputPricePer1M: scaledPrice(1.80, year: year),
                    contextWindow: ym >= 202606 ? "512K" : "128K",
                    isOpenSource: true,
                    isReasoning: isReason,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "nvidia_fast",
                    modelName: superName,
                    tierLabel: "极速",
                    eloOffset: -24,
                    codingDelta: 4,
                    mathDelta: 4,
                    tokensPerSec: scaledSpeed(256.0, year: year),
                    ttftSeconds: 0.30,
                    inputPricePer1M: scaledPrice(0.18, year: year),
                    outputPricePer1M: scaledPrice(0.64, year: year),
                    contextWindow: "128K",
                    isOpenSource: true,
                    isReasoning: isReason,
                    isFlagship: false
                )
            ]

        case "microsoft":
            let secondName: String
            if ym >= 202705 { secondName = "Phi-5 Reasoning" }
            else if ym >= 202504 { secondName = "Phi-4-reasoning" }
            else if ym >= 202404 { secondName = "Phi-3.5-mini" }
            else { secondName = "Phi-2 Quantized" }
            let isMAI = ym >= 202509
            let isPhiReason = ym >= 202504
            return [
                CompetitorModelSpec(
                    id: "microsoft_flagship",
                    modelName: flagship,
                    tierLabel: isMAI ? "旗舰" : "开源",
                    eloOffset: 0,
                    codingDelta: 4,
                    mathDelta: 5,
                    tokensPerSec: scaledSpeed(isMAI ? 116.0 : 172.0, year: year),
                    ttftSeconds: isMAI ? 1.10 : 0.42,
                    inputPricePer1M: scaledPrice(isMAI ? 2.00 : 0.14, year: year),
                    outputPricePer1M: scaledPrice(isMAI ? 8.00 : 0.56, year: year),
                    contextWindow: isMAI ? "256K" : "128K",
                    isOpenSource: !isMAI,
                    isReasoning: isMAI,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "microsoft_fast",
                    modelName: secondName,
                    tierLabel: isPhiReason ? "推理" : "极速",
                    eloOffset: -28,
                    codingDelta: 3,
                    mathDelta: isPhiReason ? 7 : 3,
                    tokensPerSec: scaledSpeed(224.0, year: year),
                    ttftSeconds: isPhiReason ? 1.35 : 0.28,
                    inputPricePer1M: scaledPrice(0.12, year: year),
                    outputPricePer1M: scaledPrice(0.48, year: year),
                    contextWindow: "128K",
                    isOpenSource: true,
                    isReasoning: isPhiReason,
                    isFlagship: false
                )
            ]

        case "baidu":
            let turboName: String
            if ym >= 202603 { turboName = "ERNIE 5 Turbo" }
            else if ym >= 202503 { turboName = "ERNIE 4.5 Turbo" }
            else if ym >= 202406 { turboName = "ERNIE 4.0 Turbo" }
            else { turboName = "ERNIE Speed" }
            let isX1 = ym >= 202503
            return [
                CompetitorModelSpec(
                    id: "baidu_flagship",
                    modelName: flagship,
                    tierLabel: isX1 ? "推理" : "旗舰",
                    eloOffset: 0,
                    codingDelta: 3,
                    mathDelta: isX1 ? 6 : 2,
                    tokensPerSec: scaledSpeed(isX1 ? 96.0 : 114.0, year: year),
                    ttftSeconds: isX1 ? 3.10 : 0.78,
                    inputPricePer1M: scaledPrice(isX1 ? 0.30 : 1.10, year: year),
                    outputPricePer1M: scaledPrice(isX1 ? 1.20 : 4.40, year: year),
                    contextWindow: ym >= 202603 ? "256K" : "128K",
                    isOpenSource: false,
                    isReasoning: isX1,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "baidu_fast",
                    modelName: turboName,
                    tierLabel: "极速",
                    eloOffset: -30,
                    codingDelta: 1,
                    mathDelta: 1,
                    tokensPerSec: scaledSpeed(198.0, year: year),
                    ttftSeconds: 0.36,
                    inputPricePer1M: scaledPrice(0.14, year: year),
                    outputPricePer1M: scaledPrice(0.55, year: year),
                    contextWindow: "128K",
                    isOpenSource: false,
                    isReasoning: false,
                    isFlagship: false
                )
            ]

        case "tencent":
            let fastName: String
            if ym >= 202609 { fastName = "Hunyuan-2 TurboS" }
            else if ym >= 202504 { fastName = "Hunyuan-TurboS" }
            else if ym >= 202411 { fastName = "Hunyuan-Turbo" }
            else { fastName = "Hunyuan-Lite" }
            let isT1 = ym >= 202504
            return [
                CompetitorModelSpec(
                    id: "tencent_flagship",
                    modelName: flagship,
                    tierLabel: isT1 ? "推理" : "开源",
                    eloOffset: 0,
                    codingDelta: 4,
                    mathDelta: isT1 ? 7 : 3,
                    tokensPerSec: scaledSpeed(isT1 ? 104.0 : 126.0, year: year),
                    ttftSeconds: isT1 ? 2.90 : 0.68,
                    inputPricePer1M: scaledPrice(0.35, year: year),
                    outputPricePer1M: scaledPrice(1.40, year: year),
                    contextWindow: "256K",
                    isOpenSource: true,
                    isReasoning: isT1,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "tencent_fast",
                    modelName: fastName,
                    tierLabel: "极速",
                    eloOffset: -24,
                    codingDelta: 2,
                    mathDelta: 2,
                    tokensPerSec: scaledSpeed(226.0, year: year),
                    ttftSeconds: 0.32,
                    inputPricePer1M: scaledPrice(0.12, year: year),
                    outputPricePer1M: scaledPrice(0.45, year: year),
                    contextWindow: "256K",
                    isOpenSource: true,
                    isReasoning: false,
                    isFlagship: false
                )
            ]

        case "stepfun":
            let fastName: String
            if ym >= 202603 { fastName = "Step-3 Flash" }
            else if ym >= 202502 { fastName = "Step-2 Mini" }
            else { fastName = "Step-1 Flash" }
            let isReason = ym >= 202502
            return [
                CompetitorModelSpec(
                    id: "stepfun_flagship",
                    modelName: flagship,
                    tierLabel: isReason ? "推理" : "旗舰",
                    eloOffset: 0,
                    codingDelta: 4,
                    mathDelta: isReason ? 7 : 3,
                    tokensPerSec: scaledSpeed(102.0, year: year),
                    ttftSeconds: isReason ? 3.25 : 0.82,
                    inputPricePer1M: scaledPrice(0.65, year: year),
                    outputPricePer1M: scaledPrice(2.60, year: year),
                    contextWindow: "256K",
                    isOpenSource: false,
                    isReasoning: isReason,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "stepfun_fast",
                    modelName: fastName,
                    tierLabel: "极速",
                    eloOffset: -30,
                    codingDelta: 2,
                    mathDelta: 1,
                    tokensPerSec: scaledSpeed(194.0, year: year),
                    ttftSeconds: 0.38,
                    inputPricePer1M: scaledPrice(0.18, year: year),
                    outputPricePer1M: scaledPrice(0.65, year: year),
                    contextWindow: "128K",
                    isOpenSource: false,
                    isReasoning: false,
                    isFlagship: false
                )
            ]

        case "yi":
            let fastName: String
            if ym >= 202606 { fastName = "Yi-2 Lightning" }
            else if ym >= 202410 { fastName = "Yi-Large-Turbo" }
            else if ym >= 202405 { fastName = "Yi-1.5-34B" }
            else { fastName = "Yi-6B-Chat" }
            return [
                CompetitorModelSpec(
                    id: "yi_flagship",
                    modelName: flagship,
                    tierLabel: "开源",
                    eloOffset: 0,
                    codingDelta: 3,
                    mathDelta: 3,
                    tokensPerSec: scaledSpeed(148.0, year: year),
                    ttftSeconds: 0.54,
                    inputPricePer1M: scaledPrice(0.22, year: year),
                    outputPricePer1M: scaledPrice(0.88, year: year),
                    contextWindow: "200K",
                    isOpenSource: true,
                    isReasoning: ym >= 202606,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "yi_fast",
                    modelName: fastName,
                    tierLabel: "极速",
                    eloOffset: -28,
                    codingDelta: 1,
                    mathDelta: 1,
                    tokensPerSec: scaledSpeed(216.0, year: year),
                    ttftSeconds: 0.30,
                    inputPricePer1M: scaledPrice(0.14, year: year),
                    outputPricePer1M: scaledPrice(0.48, year: year),
                    contextWindow: "128K",
                    isOpenSource: true,
                    isReasoning: false,
                    isFlagship: false
                )
            ]

        case "apple":
            let edgeName: String
            if ym >= 202706 { edgeName = "AFM-3 On-Device" }
            else if ym >= 202606 { edgeName = "AFM-2 On-Device" }
            else { edgeName = "AFM On-Device 3B" }
            return [
                CompetitorModelSpec(
                    id: "apple_flagship",
                    modelName: flagship,
                    tierLabel: "旗舰",
                    eloOffset: 0,
                    codingDelta: 3,
                    mathDelta: 2,
                    tokensPerSec: scaledSpeed(142.0, year: year),
                    ttftSeconds: 0.52,
                    inputPricePer1M: scaledPrice(1.50, year: year),
                    outputPricePer1M: scaledPrice(6.00, year: year),
                    contextWindow: ym >= 202606 ? "256K" : "128K",
                    isOpenSource: false,
                    isReasoning: ym >= 202606,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "apple_fast",
                    modelName: edgeName,
                    tierLabel: "极速",
                    eloOffset: -42,
                    codingDelta: 0,
                    mathDelta: -1,
                    tokensPerSec: scaledSpeed(215.0, year: year),
                    ttftSeconds: 0.19,
                    inputPricePer1M: scaledPrice(0.10, year: year),
                    outputPricePer1M: scaledPrice(0.30, year: year),
                    contextWindow: "64K",
                    isOpenSource: false,
                    isReasoning: false,
                    isFlagship: false
                )
            ]

        case "inception":
            // Ultra-fast Diffusion LLM (dLLM): 650–1050 tok/s parallel token denoising!
            let flagshipSpeed: Double
            let miniSpeed: Double
            let miniName: String
            if ym >= 203009 {
                flagshipSpeed = 950.0; miniSpeed = 1045.0; miniName = "Mercury 4 Mini-dLLM"
            } else if ym >= 202806 {
                flagshipSpeed = 890.0; miniSpeed = 1020.0; miniName = "Mercury 3 Mini-dLLM"
            } else if ym >= 202608 {
                flagshipSpeed = 820.0; miniSpeed = 975.0; miniName = "Mercury 2 Mini-dLLM"
            } else if ym >= 202507 {
                flagshipSpeed = 760.0; miniSpeed = 930.0; miniName = "Mercury Coder Mini"
            } else {
                flagshipSpeed = 720.0; miniSpeed = 890.0; miniName = "Mercury Coder Small"
            }
            return [
                CompetitorModelSpec(
                    id: "inception_flagship",
                    modelName: flagship,
                    tierLabel: "扩散",
                    eloOffset: 0,
                    codingDelta: 9,
                    mathDelta: 3,
                    tokensPerSec: flagshipSpeed,
                    ttftSeconds: 0.24,
                    inputPricePer1M: scaledPrice(0.25, year: year),
                    outputPricePer1M: scaledPrice(1.00, year: year),
                    contextWindow: ym >= 202608 ? "256K" : "128K",
                    isOpenSource: false,
                    isReasoning: ym >= 202806,
                    isFlagship: true
                ),
                CompetitorModelSpec(
                    id: "inception_fast",
                    modelName: miniName,
                    tierLabel: "扩散",
                    eloOffset: -26,
                    codingDelta: 6,
                    mathDelta: 1,
                    tokensPerSec: miniSpeed,
                    ttftSeconds: 0.16,
                    inputPricePer1M: scaledPrice(0.15, year: year),
                    outputPricePer1M: scaledPrice(0.60, year: year),
                    contextWindow: "128K",
                    isOpenSource: false,
                    isReasoning: false,
                    isFlagship: false
                )
            ]

        default:
            return [
                CompetitorModelSpec(
                    id: "\(id)_flagship",
                    modelName: flagship,
                    tierLabel: prefersOpenSource ? "开源" : "旗舰",
                    eloOffset: 0,
                    codingDelta: 0,
                    mathDelta: 0,
                    tokensPerSec: scaledSpeed(100.0, year: year),
                    ttftSeconds: 0.80,
                    inputPricePer1M: scaledPrice(1.00, year: year),
                    outputPricePer1M: scaledPrice(4.00, year: year),
                    contextWindow: "128K",
                    isOpenSource: prefersOpenSource,
                    isReasoning: false,
                    isFlagship: true
                )
            ]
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
            ),
            Competitor(
                id: "cohere", name: "Cohere", hq: "多伦多",
                entryYear: 2022, entryMonth: 6, prefersOpenSource: false,
                flagshipModel: "Command", arenaElo: 1085,
                valuationBillions: 2.2, reputation: 56, monthlyGrowthRate: 5.3, isActive: false
            ),
            Competitor(
                id: "amazon", name: "Amazon AWS (Nova)", hq: "西雅图",
                entryYear: 2023, entryMonth: 9, prefersOpenSource: false,
                flagshipModel: "Titan", arenaElo: 1145,
                valuationBillions: 28.0, reputation: 70, monthlyGrowthRate: 5.8, isActive: false
            ),
            Competitor(
                id: "nvidia", name: "NVIDIA (Nemotron)", hq: "圣克拉拉",
                entryYear: 2023, entryMonth: 6, prefersOpenSource: true,
                flagshipModel: "Nemotron-4 340B", arenaElo: 1145,
                valuationBillions: 32.0, reputation: 76, monthlyGrowthRate: 6.1, isActive: false
            ),
            Competitor(
                id: "microsoft", name: "Microsoft AI (Phi/MAI)", hq: "雷德蒙德",
                entryYear: 2023, entryMonth: 12, prefersOpenSource: true,
                flagshipModel: "Phi-2", arenaElo: 1160,
                valuationBillions: 26.0, reputation: 74, monthlyGrowthRate: 6.0, isActive: false
            ),
            Competitor(
                id: "baidu", name: "百度 (文心 ERNIE)", hq: "北京",
                entryYear: 2023, entryMonth: 3, prefersOpenSource: false,
                flagshipModel: "ERNIE 3.5", arenaElo: 1130,
                valuationBillions: 12.0, reputation: 62, monthlyGrowthRate: 5.6, isActive: false
            ),
            Competitor(
                id: "tencent", name: "腾讯 (混元 Hunyuan)", hq: "深圳",
                entryYear: 2023, entryMonth: 9, prefersOpenSource: true,
                flagshipModel: "Hunyuan-Pro", arenaElo: 1145,
                valuationBillions: 20.0, reputation: 66, monthlyGrowthRate: 5.9, isActive: false
            ),
            Competitor(
                id: "stepfun", name: "阶跃星辰 (StepFun)", hq: "上海",
                entryYear: 2024, entryMonth: 3, prefersOpenSource: false,
                flagshipModel: "Step-1V", arenaElo: 1185,
                valuationBillions: 2.0, reputation: 55, monthlyGrowthRate: 6.2, isActive: false
            ),
            Competitor(
                id: "yi", name: "零一万物 (01.AI)", hq: "北京",
                entryYear: 2023, entryMonth: 11, prefersOpenSource: true,
                flagshipModel: "Yi-34B", arenaElo: 1155,
                valuationBillions: 1.8, reputation: 57, monthlyGrowthRate: 5.7, isActive: false
            ),
            Competitor(
                id: "apple", name: "Apple (AFM)", hq: "库比蒂诺",
                entryYear: 2024, entryMonth: 6, prefersOpenSource: false,
                flagshipModel: "Apple AFM", arenaElo: 1195,
                valuationBillions: 35.0, reputation: 78, monthlyGrowthRate: 5.5, isActive: false
            ),
            Competitor(
                id: "inception", name: "Inception Labs", hq: "帕洛阿尔托",
                entryYear: 2025, entryMonth: 2, prefersOpenSource: false,
                flagshipModel: "Mercury Coder", arenaElo: 1255,
                valuationBillions: 0.9, reputation: 54, monthlyGrowthRate: 6.3, isActive: false
            )
        ]
    }
}
