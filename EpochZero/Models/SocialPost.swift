import Foundation

enum SocialPlatform: String, Codable, CaseIterable, Identifiable {
    case x = "X (Twitter)"
    case reddit = "r/LocalLLaMA"
    case hackerNews = "Hacker News"
    case github = "GitHub Issues"
    case cnCommunity = "知乎 / 脉脉"
    case bilibili = "B站 · 评测区"
    case xiaohongshu = "小红书 · AI圈"
    case discord = "Discord 社区"

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .x: return "X"
        case .reddit: return "Reddit"
        case .hackerNews: return "HN"
        case .github: return "GitHub"
        case .cnCommunity: return "知乎/脉脉"
        case .bilibili: return "B站"
        case .xiaohongshu: return "小红书"
        case .discord: return "Discord"
        }
    }

    var colorHex: String {
        switch self {
        case .x: return "#22D3EE"
        case .reddit: return "#FB923C"
        case .hackerNews: return "#C084FC"
        case .github: return "#34D399"
        case .cnCommunity: return "#60A5FA"
        case .bilibili: return "#FB7299"
        case .xiaohongshu: return "#F43F5E"
        case .discord: return "#818CF8"
        }
    }

    var icon: String {
        switch self {
        case .x: return "bubble.left.fill"
        case .reddit: return "flame.fill"
        case .hackerNews: return "y.square.fill"
        case .github: return "chevron.left.forwardslash.chevron.right"
        case .cnCommunity: return "text.bubble.fill"
        case .bilibili: return "play.rectangle.fill"
        case .xiaohongshu: return "sparkles"
        case .discord: return "headphones"
        }
    }
}

struct SocialPost: Codable, Identifiable {
    let id: UUID
    let platform: SocialPlatform
    let handle: String
    let content: String
    var likes: Int
    let year: Int
    let month: Int
    let tag: String?
    var reposts: Int? = nil
    var replies: [String]? = nil
    var sentiment: String? = nil
    var isLikedByPlayer: Bool? = nil
    var playerReplied: Bool? = nil

    init(
        id: UUID = UUID(),
        platform: SocialPlatform,
        handle: String,
        content: String,
        likes: Int,
        year: Int,
        month: Int,
        tag: String? = nil,
        reposts: Int? = nil,
        replies: [String]? = nil,
        sentiment: String? = nil,
        isLikedByPlayer: Bool? = nil,
        playerReplied: Bool? = nil
    ) {
        self.id = id
        self.platform = platform
        self.handle = handle
        self.content = content
        self.likes = likes
        self.year = year
        self.month = month
        self.tag = tag
        self.reposts = reposts
        self.replies = replies
        self.sentiment = sentiment
        self.isLikedByPlayer = isLikedByPlayer
        self.playerReplied = playerReplied
    }
}

struct ModelBenchmarks: Codable {
    let mmluPro: Double
    let sweBench: Double
    let mathScore: Double
    let gpqaDiamond: Double
    let strawberryPassed: Bool
}
