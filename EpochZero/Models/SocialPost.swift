import Foundation

struct ModelBenchmarks: Codable {
    let mmluPro: Double        // 0 - 98%
    let sweBench: Double       // 0 - 92%
    let mathAime: Double       // 0 - 98%
    let gpqaDiamond: Double    // 0 - 92%
    let passesStrawberryTest: Bool

    static func generate(elo: Int, arch: ModelArchitecture, focus: CompanyFocus) -> ModelBenchmarks {
        let norm = max(0.0, min(1.0, Double(elo - 780) / 780.0))
        let mmlu = min(96.5, max(24.0, 26.0 + norm * 67.0 + Double.random(in: -2.0...2.0)))
        let codeBonus = focus == .codingAgent ? 6.5 : 0.0
        let swe = min(91.0, max(4.0, 5.0 + norm * 78.0 + codeBonus + Double.random(in: -2.5...2.5)))
        let mathBonus = (arch == .reasoningRL ? 14.0 : 0.0) + (focus == .reasoningMath ? 5.0 : 0.0)
        let math = min(97.5, max(8.0, 10.0 + norm * 72.0 + mathBonus + Double.random(in: -2.5...2.5)))
        let gpqa = min(91.5, max(18.0, 20.0 + norm * 65.0 + (arch == .reasoningRL ? 6.0 : 0.0) + Double.random(in: -2.0...2.0)))
        let passesStrawberry = (arch == .reasoningRL) || (elo >= 1230)
        return ModelBenchmarks(
            mmluPro: mmlu,
            sweBench: swe,
            mathAime: math,
            gpqaDiamond: gpqa,
            passesStrawberryTest: passesStrawberry
        )
    }
}

enum SocialPlatform: String, Codable {
    case x = "X (Twitter)"
    case reddit = "r/LocalLLaMA"
    case hackerNews = "Hacker News"
    case github = "GitHub Issues"

    var badgeColorName: String {
        switch self {
        case .x: return "cyan"
        case .reddit: return "amber"
        case .hackerNews: return "purple"
        case .github: return "green"
        }
    }
}

struct SocialPost: Codable, Identifiable {
    let id: UUID
    let platform: SocialPlatform
    let handle: String
    let content: String
    let likes: Int
    let year: Int
    let month: Int

    init(id: UUID = UUID(), platform: SocialPlatform, handle: String, content: String, likes: Int, year: Int, month: Int) {
        self.id = id
        self.platform = platform
        self.handle = handle
        self.content = content
        self.likes = likes
        self.year = year
        self.month = month
    }
}
