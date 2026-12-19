import Foundation

enum SocialPlatform: String, Codable, CaseIterable, Identifiable {
    case x = "X (Twitter)"
    case reddit = "r/LocalLLaMA"
    case hackerNews = "Hacker News"
    case github = "GitHub Issues"
    case cnCommunity = "知乎 / 脉脉"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .x: return "bubble.left.fill"
        case .reddit: return "flame.fill"
        case .hackerNews: return "y.square.fill"
        case .github: return "chevron.left.forwardslash.chevron.right"
        case .cnCommunity: return "text.bubble.fill"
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
    let tag: String?

    init(
        id: UUID = UUID(),
        platform: SocialPlatform,
        handle: String,
        content: String,
        likes: Int,
        year: Int,
        month: Int,
        tag: String? = nil
    ) {
        self.id = id
        self.platform = platform
        self.handle = handle
        self.content = content
        self.likes = likes
        self.year = year
        self.month = month
        self.tag = tag
    }
}

struct ModelBenchmarks: Codable {
    let mmluPro: Double
    let sweBench: Double
    let mathScore: Double
    let gpqaDiamond: Double
    let strawberryPassed: Bool
}
