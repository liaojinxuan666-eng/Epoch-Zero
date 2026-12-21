import SwiftUI

struct MarketEcosystemView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var selectedSection: Int = 0

    // Social Hub state
    @State private var selectedPlatform: SocialPlatform? = nil
    @State private var selectedTrendingTag: String? = nil
    @State private var socialSearchText: String = ""
    @State private var expandedPostIds: Set<UUID> = []
    @State private var replyingPostId: UUID? = nil
    @State private var inlineReplyText: String = ""
    @State private var socialDisplayLimit: Int = 40

    // Official post composer state
    @State private var composePlatform: SocialPlatform = .x
    @State private var composeStyleIndex: Int = 0
    @State private var composeText: String = ""

    // Competitor Intel state (22 labs)
    @State private var rivalFilter: Int = 0 // 0: 活跃中, 1: 已并购, 2: 即将入局
    @State private var rivalSearchText: String = ""

    // Sheets & Alerts
    @State private var modelToRetire: ReleasedModel? = nil
    @State private var showMASheet: Bool = false

    private let quickOfficialReplies: [String] = [
        "感谢硬核实测反馈，下个版本继续拉满性能！🔥",
        "欢迎去 Artificial Analysis 横向表和全行业同台 PK 📊",
        "工程团队已收到建议，推理加速和降价都在路上了 ⚡️"
    ]

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                Picker("榜单与社区", selection: $selectedSection) {
                    Text("AA 榜单").tag(0)
                    Text(engine.state.pendingClientInquiries.isEmpty
                         ? "商业 & 订阅"
                         : "商业邀约(\(engine.state.pendingClientInquiries.count))").tag(1)
                    Text("热议(\(engine.state.socialFeed.count))").tag(2)
                }
                .pickerStyle(.segmented)

                if selectedSection == 0 {
                    AALeaderboardView()
                    myReleasedModelsCard
                    competitorIntelCard
                } else if selectedSection == 1 {
                    CommercialHubContentView()
                } else {
                    socialFeedSection
                }
            }
            .padding(14)
        }
        .background(TerminalTheme.background)
        .sheet(isPresented: $showMASheet) {
            EmpireMASheet(initialTab: 0)
                .environmentObject(engine)
        }
        .alert("确认下线该模型？", isPresented: Binding(
            get: { modelToRetire != nil },
            set: { if !$0 { modelToRetire = nil } }
        )) {
            Button("取消", role: .cancel) {
                modelToRetire = nil
            }
            Button("确认下线", role: .destructive) {
                if let m = modelToRetire {
                    Haptics.warning()
                    engine.retireModel(id: m.id)
                }
                modelToRetire = nil
            }
        } message: {
            if let m = modelToRetire {
                Text("下线 \(m.name) 后将立即停止其在线推理算力开销（当前约 \(Formatters.currency(engine.state.monthlyInferenceCost(for: m)))/月），同时该模型不再产生月流水。")
            }
        }
    }

    // MARK: - Rich 8-Platform Social Buzz Hub (热搜榜 + 搜索筛选 + 楼中楼热评 + 官号评论)
    private var socialFeedSection: some View {
        let query = socialSearchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let filtered = engine.state.socialFeed.filter { post in
            if let p = selectedPlatform, post.platform != p {
                return false
            }
            if let tagFilter = selectedTrendingTag, post.tag != tagFilter {
                return false
            }
            if !query.isEmpty {
                let matchesContent = post.content.lowercased().contains(query)
                let matchesHandle = post.handle.lowercased().contains(query)
                let matchesTag = (post.tag ?? "").lowercased().contains(query)
                let matchesPlatform = post.platform.rawValue.lowercased().contains(query)
                    || post.platform.shortLabel.lowercased().contains(query)
                if !(matchesContent || matchesHandle || matchesTag || matchesPlatform) {
                    return false
                }
            }
            return true
        }
        let displayed = Array(filtered.prefix(socialDisplayLimit))
        let trending = engine.trendingSocialTopics(limit: 6)

        return LazyVStack(spacing: 10) {
            officialPostComposerCard

            // Live Trending Topics Top 6
            if !trending.isEmpty {
                GlassCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(TerminalTheme.accentRed)
                                .font(.system(size: 13))
                            Text("全网热搜榜 Top \(trending.count)")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                            if let activeTag = selectedTrendingTag {
                                Button {
                                    Haptics.light()
                                    selectedTrendingTag = nil
                                    socialDisplayLimit = 40
                                } label: {
                                    HStack(spacing: 3) {
                                        Text("清除 \(activeTag)")
                                            .font(.system(size: 10, weight: .bold))
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.system(size: 10))
                                    }
                                    .foregroundColor(TerminalTheme.accentAmber)
                                }
                            } else {
                                Text("点击话题筛选")
                                    .font(.system(size: 10))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(Array(trending.enumerated()), id: \.element.tag) { index, topic in
                                    let isSelected = selectedTrendingTag == topic.tag
                                    let rankColor: Color = index == 0 ? TerminalTheme.accentRed : (index <= 2 ? TerminalTheme.accentAmber : TerminalTheme.accentCyan)
                                    Button {
                                        Haptics.light()
                                        selectedTrendingTag = isSelected ? nil : topic.tag
                                        socialDisplayLimit = 40
                                    } label: {
                                        HStack(spacing: 4) {
                                            Text("\(index + 1)")
                                                .font(.system(size: 10, weight: .black, design: .monospaced))
                                                .foregroundColor(isSelected ? .black : rankColor)
                                            Text(topic.tag)
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(isSelected ? .black : .white)
                                            Text("\(Formatters.compactNumber(topic.totalLikes))")
                                                .font(.system(size: 9, design: .monospaced))
                                                .foregroundColor(isSelected ? .black.opacity(0.75) : TerminalTheme.textSecondary)
                                        }
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 6)
                                        .background(isSelected ? TerminalTheme.accentAmber : TerminalTheme.background)
                                        .overlay(
                                            Capsule().stroke(isSelected ? TerminalTheme.accentAmber : rankColor.opacity(0.35), lineWidth: 1)
                                        )
                                        .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Search Bar + 8-Platform Filter Pills
            GlassCard {
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Text("全网 AI 极客与职场实时热议")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        TagPill(text: "\(filtered.count) 条", color: TerminalTheme.accentCyan)
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 12))
                            .foregroundColor(TerminalTheme.textSecondary)
                        TextField("搜索热议内容、模型、厂商或标签…", text: $socialSearchText)
                            .font(.system(size: 12))
                            .foregroundColor(.white)
                        if !socialSearchText.isEmpty {
                            Button {
                                socialSearchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 13))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(TerminalTheme.background)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(TerminalTheme.border, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            platformFilterPill(title: "全部", icon: nil, color: TerminalTheme.accentCyan, platform: nil)
                            ForEach(SocialPlatform.allCases) { p in
                                platformFilterPill(
                                    title: p.shortLabel,
                                    icon: p.icon,
                                    color: TerminalTheme.color(hex: p.colorHex),
                                    platform: p
                                )
                            }
                        }
                    }
                }
            }

            if displayed.isEmpty {
                GlassCard {
                    VStack(spacing: 6) {
                        Text("暂无匹配当前筛选条件的热议动态")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(TerminalTheme.textSecondary)
                        if selectedPlatform != nil || selectedTrendingTag != nil || !socialSearchText.isEmpty {
                            Button {
                                Haptics.light()
                                selectedPlatform = nil
                                selectedTrendingTag = nil
                                socialSearchText = ""
                                socialDisplayLimit = 40
                            } label: {
                                TagPill(text: "重置全部筛选", color: TerminalTheme.accentCyan)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
            } else {
                ForEach(displayed) { post in
                    socialPostCard(post)
                }

                if filtered.count > displayed.count {
                    Button {
                        Haptics.light()
                        socialDisplayLimit += 40
                    } label: {
                        Text("加载更多热议（已显示 \(displayed.count)/\(filtered.count)）")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(TerminalTheme.accentCyan)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(TerminalTheme.surface)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(TerminalTheme.accentCyan.opacity(0.45), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
    }

    private func socialPostCard(_ post: SocialPost) -> some View {
        let pColor = TerminalTheme.color(hex: post.platform.colorHex)
        let isLiked = post.isLikedByPlayer ?? false
        let hasReplied = post.playerReplied ?? false
        let replies = post.replies ?? []
        let reposts = post.reposts ?? max(12, post.likes / 5)
        let isExpanded = expandedPostIds.contains(post.id)
        let isReplying = replyingPostId == post.id

        return GlassCard(accentBorder: hasReplied ? TerminalTheme.accentCyan.opacity(0.6) : nil) {
            VStack(alignment: .leading, spacing: 8) {
                // Header: Platform + Handle + Sentiment + Date
                HStack(spacing: 6) {
                    HStack(spacing: 4) {
                        Image(systemName: post.platform.icon)
                            .font(.system(size: 9))
                        Text(post.platform.shortLabel)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(pColor)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(pColor.opacity(0.16))
                    .clipShape(Capsule())

                    Text(post.handle)
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .lineLimit(1)

                    if let sentiment = post.sentiment, !sentiment.isEmpty {
                        TagPill(text: sentiment, color: sentimentColor(sentiment))
                    }

                    Spacer(minLength: 4)

                    Text(String(format: "%d.%02d", post.year, post.month))
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                }

                // Body content
                Text(post.content)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.93))
                    .fixedSize(horizontal: false, vertical: true)

                // Interactive Action Bar: Like + Repost + Tag + Replies + Official Reply
                HStack(spacing: 12) {
                    Button {
                        Haptics.light()
                        engine.toggleLikeSocialPost(id: post.id)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: isLiked ? "heart.fill" : "heart")
                                .font(.system(size: 11))
                                .foregroundColor(isLiked ? TerminalTheme.accentRed : TerminalTheme.textSecondary)
                            Text(Formatters.compactNumber(post.likes))
                                .font(.system(size: 11, weight: isLiked ? .bold : .regular, design: .monospaced))
                                .foregroundColor(isLiked ? TerminalTheme.accentRed : TerminalTheme.textSecondary)
                        }
                    }

                    HStack(spacing: 4) {
                        Image(systemName: "arrow.2.squarepath")
                            .font(.system(size: 10))
                            .foregroundColor(TerminalTheme.textSecondary)
                        Text(Formatters.compactNumber(reposts))
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }

                    Button {
                        Haptics.light()
                        if isExpanded {
                            expandedPostIds.remove(post.id)
                        } else {
                            expandedPostIds.insert(post.id)
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: replies.isEmpty ? "bubble.right" : "bubble.right.fill")
                                .font(.system(size: 10))
                            Text("\(replies.count)")
                                .font(.system(size: 11, design: .monospaced))
                            if !replies.isEmpty {
                                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                    .font(.system(size: 8, weight: .bold))
                            }
                        }
                        .foregroundColor(isExpanded ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
                    }

                    if let tag = post.tag, !tag.isEmpty {
                        Button {
                            Haptics.light()
                            selectedTrendingTag = (selectedTrendingTag == tag) ? nil : tag
                            socialDisplayLimit = 40
                        } label: {
                            Text(tag)
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(TerminalTheme.accentCyan)
                                .lineLimit(1)
                        }
                    }

                    Spacer(minLength: 2)

                    Button {
                        Haptics.light()
                        if isReplying {
                            replyingPostId = nil
                            inlineReplyText = ""
                        } else {
                            replyingPostId = post.id
                            inlineReplyText = ""
                            expandedPostIds.insert(post.id)
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: "arrowshape.turn.up.left.fill")
                                .font(.system(size: 9))
                            Text(hasReplied ? "已回复" : "官号评论")
                                .font(.system(size: 10, weight: .bold))
                        }
                        .foregroundColor(hasReplied ? TerminalTheme.accentGreen : TerminalTheme.accentAmber)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background((hasReplied ? TerminalTheme.accentGreen : TerminalTheme.accentAmber).opacity(0.14))
                        .clipShape(Capsule())
                    }
                }

                // 楼中楼 Hot Replies (Top 1 preview when collapsed, full list when expanded)
                if !replies.isEmpty {
                    let visibleReplies = isExpanded ? replies : [replies.last(where: { $0.hasPrefix("[官方]") }) ?? replies[0]]
                    VStack(alignment: .leading, spacing: 5) {
                        ForEach(Array(visibleReplies.enumerated()), id: \.offset) { _, reply in
                            let isOfficial = reply.hasPrefix("[官方]")
                            HStack(alignment: .top, spacing: 6) {
                                Rectangle()
                                    .fill(isOfficial ? TerminalTheme.accentCyan : pColor.opacity(0.45))
                                    .frame(width: 2)
                                Text(reply)
                                    .font(.system(size: 11, weight: isOfficial ? .semibold : .regular))
                                    .foregroundColor(isOfficial ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }

                        if !isExpanded && replies.count > 1 {
                            Button {
                                Haptics.light()
                                expandedPostIds.insert(post.id)
                            } label: {
                                Text("展开全部 \(replies.count) 条楼中楼热评 ›")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(TerminalTheme.accentCyan.opacity(0.9))
                            }
                            .padding(.top, 1)
                        }
                    }
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(TerminalTheme.background.opacity(0.75))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                // Quick Inline Official Reply Composer
                if isReplying {
                    VStack(alignment: .leading, spacing: 6) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 5) {
                                ForEach(quickOfficialReplies, id: \.self) { preset in
                                    Button {
                                        Haptics.light()
                                        inlineReplyText = preset
                                    } label: {
                                        Text(preset)
                                            .font(.system(size: 10))
                                            .foregroundColor(TerminalTheme.accentCyan)
                                            .lineLimit(1)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 4)
                                            .background(TerminalTheme.surfaceElevated)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }

                        HStack(spacing: 6) {
                            TextField("以 \(engine.state.companyName) 官号回复热评…", text: $inlineReplyText)
                                .font(.system(size: 12))
                                .padding(8)
                                .background(TerminalTheme.background)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .foregroundColor(.white)

                            Button {
                                Haptics.medium()
                                engine.replyToSocialPost(id: post.id, replyText: inlineReplyText)
                                inlineReplyText = ""
                                replyingPostId = nil
                                expandedPostIds.insert(post.id)
                            } label: {
                                Text("发送")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 8)
                                    .background(TerminalTheme.accentCyan)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                    .padding(8)
                    .background(TerminalTheme.surfaceElevated.opacity(0.65))
                    .overlay(
                        RoundedRectangle(cornerRadius: 9)
                            .stroke(TerminalTheme.accentCyan.opacity(0.4), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 9))
                }
            }
        }
    }

    private func sentimentColor(_ sentiment: String) -> Color {
        switch sentiment {
        case "爆火": return TerminalTheme.accentRed
        case "吐槽", "争议": return TerminalTheme.accentAmber
        case "硬核": return TerminalTheme.accentPurple
        case "吃瓜": return TerminalTheme.accentCyan
        default: return TerminalTheme.accentGreen
        }
    }

    private var officialPostComposerCard: some View {
        let plusP = engine.state.subscription.plusMonthlyPriceUSD
        let partnerSample = engine.state.activeClientContracts.first?.companyName ?? "多家全球头部科技企业"
        let templates: [(label: String, tag: String, body: String)] = [
            ("🍓 神秘预告", "#神秘预告", "今天在内部集群跑完了一个很有意思的新实验，懂的都懂 🍓👀"),
            ("📊 晒 AA 跑分", "#AA跑分", "刚把最新模型跑了一遍 Artificial Analysis 新题库，代码与数学表现超乎预期！"),
            ("🛠 开源干货", "#开源社区", "我们整理了最新分布式训练与推理优化的工程踩坑笔记，现已开源至 GitHub！"),
            ("💰 订阅性价比", "#订阅福利", "Plus 会员仅需 $\(plusP)/月 即可畅享旗舰思考链与高并发响应，欢迎对比实测！"),
            ("🏢 官宣大客户", "#生态合作", "很荣幸为 \(partnerSample) 等全球合作伙伴提供高可用 AI 模型底座，99.9%+ SLA 全力护航！"),
            ("🔥 硬刚回应", "#官号发声", "关于网上的各种节奏，我们只用下一代真实模型能力和推理速度说话！")
        ]
        let canPost = engine.state.socialPostCooldownDays == 0

        return GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(TerminalTheme.accentCyan)
                    Text("官号发帖宣传 / 亲自下场回应")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if !canPost {
                        TagPill(text: "冷却 \(engine.state.socialPostCooldownDays)天", color: TerminalTheme.accentAmber)
                    } else {
                        TagPill(text: "可发布", color: TerminalTheme.accentGreen)
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(SocialPlatform.allCases) { p in
                            let pColor = TerminalTheme.color(hex: p.colorHex)
                            let selected = composePlatform == p
                            Button {
                                Haptics.light()
                                composePlatform = p
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: p.icon)
                                        .font(.system(size: 9))
                                    Text(p.shortLabel)
                                        .font(.system(size: 10, weight: .bold))
                                }
                                .foregroundColor(selected ? .black : .white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(selected ? pColor : TerminalTheme.background)
                                .overlay(
                                    Capsule().stroke(selected ? pColor : pColor.opacity(0.35), lineWidth: 1)
                                )
                                .clipShape(Capsule())
                            }
                        }
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(templates.indices, id: \.self) { idx in
                            Button {
                                Haptics.light()
                                composeStyleIndex = idx
                                composeText = templates[idx].body
                            } label: {
                                Text(templates[idx].label)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(composeStyleIndex == idx ? .black : TerminalTheme.accentAmber)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .background(composeStyleIndex == idx ? TerminalTheme.accentAmber : TerminalTheme.background)
                                    .clipShape(RoundedRectangle(cornerRadius: 7))
                            }
                        }
                    }
                }

                HStack(spacing: 8) {
                    TextField("输入官号宣传或回应文案…", text: $composeText)
                        .font(.system(size: 12))
                        .padding(9)
                        .background(TerminalTheme.background)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .foregroundColor(.white)

                    Button {
                        Haptics.medium()
                        let tag = templates[min(composeStyleIndex, templates.count - 1)].tag
                        engine.publishOfficialSocialPost(
                            platform: composePlatform,
                            content: composeText,
                            tag: tag,
                            styleIndex: composeStyleIndex
                        )
                        composeText = ""
                    } label: {
                        Text("发帖")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(canPost ? .black : TerminalTheme.textSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(canPost ? TerminalTheme.accentGreen : TerminalTheme.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .disabled(!canPost)
                }
            }
        }
    }

    private func platformFilterPill(title: String, icon: String?, color: Color, platform: SocialPlatform?) -> some View {
        let isSelected = selectedPlatform == platform
        return Button {
            Haptics.light()
            selectedPlatform = platform
            socialDisplayLimit = 40
        } label: {
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 10))
                }
                Text(title)
                    .font(.system(size: 11, weight: .bold))
            }
            .foregroundColor(isSelected ? .black : .white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? color : TerminalTheme.background)
            .overlay(
                Capsule().stroke(isSelected ? color : color.opacity(0.35), lineWidth: 1)
            )
            .clipShape(Capsule())
        }
    }

    // MARK: - Player Released Models & Pricing Control
    private var myReleasedModelsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("我方已发布模型与商业策略")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: "\(engine.state.releasedModels.count) 款在役", color: TerminalTheme.accentCyan)
                }

                if engine.state.releasedModels.isEmpty {
                    Text("尚未发布任何模型，前往【训练】启动多阶段研发。")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)
                } else {
                    LazyVStack(spacing: 10) {
                        ForEach(engine.state.releasedModels) { model in
                            let inferCost = engine.state.monthlyInferenceCost(for: model)
                            let netProfit = model.monthlyRevenue - inferCost
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(model.name)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                    TagPill(text: model.domain.shortBadge, color: TerminalTheme.accentCyan)
                                    TagPill(text: model.scale.rawValue, color: TerminalTheme.accentPurple)
                                    TagPill(text: model.license.shortLabel, color: model.license == .closedAPI ? TerminalTheme.accentAmber : TerminalTheme.accentGreen)
                                    Spacer()
                                    Text("\(Int(model.tokensPerSec)) t/s")
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .foregroundColor(TerminalTheme.accentCyan)
                                }

                                if !model.multimodalModules.isEmpty {
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 5) {
                                            ForEach(model.multimodalModules) { cap in
                                                TagPill(text: cap.shortLabel, color: TerminalTheme.accentPurple)
                                            }
                                        }
                                    }
                                }

                                HStack(spacing: 6) {
                                    benchPill("MMLU", String(format: "%.1f%%", model.benchmarks.mmluPro))
                                    benchPill("SWE", String(format: "%.1f%%", model.benchmarks.sweBench))
                                    benchPill("MATH", String(format: "%.1f%%", model.benchmarks.mathScore))
                                    benchPill("草莓", model.benchmarks.strawberryPassed ? "✓" : "✗")
                                }

                                HStack(spacing: 8) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("月流水 \(Formatters.currency(model.monthlyRevenue)) · 活跃 \(String(format: "%.1f", model.activeUsersK))K")
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundColor(TerminalTheme.accentGreen)
                                        Text("推理成本 \(Formatters.currency(inferCost))/月 · 净利 \(netProfit >= 0 ? "+" : "")\(Formatters.currency(netProfit))")
                                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                            .foregroundColor(netProfit >= 0 ? TerminalTheme.accentCyan : TerminalTheme.accentRed)
                                    }
                                    Spacer()
                                    Button {
                                        modelToRetire = model
                                    } label: {
                                        Text("下线")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(TerminalTheme.accentRed)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 5)
                                            .background(TerminalTheme.accentRed.opacity(0.14))
                                            .clipShape(RoundedRectangle(cornerRadius: 6))
                                    }
                                }

                                if model.license == .closedAPI {
                                    let currentPreset = APITokenPricePreset.nearest(to: model.effectiveApiPricePer1M)
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack {
                                            Text("API 报价 (\(String(format: "$%.2f", model.effectiveApiPricePer1M))/1M Token)")
                                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                                .foregroundColor(TerminalTheme.accentAmber)
                                            Spacer()
                                            Button {
                                                Haptics.medium()
                                                engine.openSourceExistingModel(id: model.id)
                                            } label: {
                                                Text("转为开源")
                                                    .font(.system(size: 10, weight: .bold))
                                                    .foregroundColor(.black)
                                                    .padding(.horizontal, 8)
                                                    .padding(.vertical, 4)
                                                    .background(TerminalTheme.accentGreen)
                                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                                            }
                                        }
                                        HStack(spacing: 5) {
                                            ForEach(APITokenPricePreset.allCases) { preset in
                                                let selected = currentPreset == preset
                                                Button {
                                                    Haptics.light()
                                                    engine.setModelCustomApiPrice(id: model.id, preset: preset)
                                                } label: {
                                                    Text(preset.shortLabel)
                                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                                        .foregroundColor(selected ? .black : .white)
                                                        .frame(maxWidth: .infinity)
                                                        .padding(.vertical, 5)
                                                        .background(selected ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                                                        .clipShape(RoundedRectangle(cornerRadius: 6))
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(10)
                            .background(TerminalTheme.background)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
            }
        }
    }

    private func benchPill(_ label: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 9))
                .foregroundColor(TerminalTheme.textSecondary)
            Text(value)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 5)
        .background(TerminalTheme.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }

    // MARK: - 22-Company Global Competitor Intelligence (Search + Status Tabs + Model Lineup Counts)
    private var competitorIntelCard: some View {
        let activeRivals = engine.state.competitors
            .filter { $0.isActive && !$0.acquired }
            .sorted { $0.arenaElo > $1.arenaElo }
        let acquiredRivals = engine.state.competitors
            .filter { $0.acquired }
        let upcomingRivals = engine.state.competitors
            .filter { !$0.isActive && !$0.acquired }
            .sorted { ($0.entryYear * 100 + $0.entryMonth) < ($1.entryYear * 100 + $1.entryMonth) }

        let baseList: [Competitor] = {
            switch rivalFilter {
            case 1: return acquiredRivals
            case 2: return upcomingRivals
            default: return activeRivals
            }
        }()
        let query = rivalSearchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let filteredRivals = query.isEmpty ? baseList : baseList.filter { c in
            c.name.lowercased().contains(query)
                || c.shortBrandName.lowercased().contains(query)
                || c.flagshipModel.lowercased().contains(query)
                || c.hq.lowercased().contains(query)
        }

        return GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "building.2.fill")
                        .foregroundColor(TerminalTheme.accentPurple)
                    Text("全球 22 强竞品情报 · 挖角与并购")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.openAICrisisWindowMonths > 0 {
                        TagPill(text: "OpenAI 宫斗窗口!", color: TerminalTheme.accentRed)
                    } else {
                        Button {
                            Haptics.light()
                            showMASheet = true
                        } label: {
                            TagPill(text: "M&A 收购中心 ›", color: TerminalTheme.accentPurple)
                        }
                    }
                }

                // Status Filter Pills
                HStack(spacing: 6) {
                    rivalFilterPill("活跃中 (\(activeRivals.count))", idx: 0, color: TerminalTheme.accentCyan)
                    rivalFilterPill("已并购 (\(acquiredRivals.count))", idx: 1, color: TerminalTheme.accentGreen)
                    rivalFilterPill("即将入局 (\(upcomingRivals.count))", idx: 2, color: TerminalTheme.accentAmber)
                }

                // Compact Rival Search Bar
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                    TextField("搜索实验室名称、总部或旗舰模型…", text: $rivalSearchText)
                        .font(.system(size: 12))
                        .foregroundColor(.white)
                    if !rivalSearchText.isEmpty {
                        Button {
                            rivalSearchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 12))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                    }
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(TerminalTheme.background)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(TerminalTheme.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 8))

                if filteredRivals.isEmpty {
                    Text(rivalFilter == 1
                         ? "尚未完成任何竞品并购，可点击上方【M&A 收购中心】发起收购。"
                         : (rivalFilter == 2 ? "全球 22 家 AI 实验室已全部入场角逐！" : "未找到匹配的竞争对手。"))
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)
                        .padding(.vertical, 6)
                } else {
                    LazyVStack(spacing: 8) {
                        ForEach(filteredRivals) { comp in
                            competitorRow(comp)
                        }
                    }
                }
            }
        }
    }

    private func rivalFilterPill(_ title: String, idx: Int, color: Color) -> some View {
        let selected = rivalFilter == idx
        return Button {
            Haptics.light()
            rivalFilter = idx
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(selected ? .black : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(selected ? color : TerminalTheme.background)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(selected ? color : TerminalTheme.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    private func competitorRow(_ comp: Competitor) -> some View {
        let labColor = TerminalTheme.color(hex: comp.providerColorHex)
        let lineupCount = comp.aaLineup(year: engine.state.year, month: engine.state.month).count

        return HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(labColor)
                        .frame(width: 8, height: 8)
                    Text(comp.name)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    if comp.isActive && !comp.acquired {
                        TagPill(text: "\(lineupCount) 款模型", color: labColor)
                    } else if comp.acquired {
                        TagPill(text: "✓ 已并购", color: TerminalTheme.accentGreen)
                    } else {
                        TagPill(text: String(format: "%d.%02d 入局", comp.entryYear, comp.entryMonth), color: TerminalTheme.accentAmber)
                    }
                }

                if comp.isActive && !comp.acquired {
                    let est = engine.poachEstimate(for: comp)
                    HStack(spacing: 6) {
                        Text("\(comp.flagshipModel) · Elo \(comp.arenaElo) · $\(String(format: "%.1f", comp.valuationBillions))B")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(TerminalTheme.textSecondary)
                            .lineLimit(1)
                    }
                    HStack(spacing: 6) {
                        Text("\(comp.hq) · \(comp.prefersOpenSource ? "开源阵营" : "闭源商业")")
                            .font(.system(size: 10))
                            .foregroundColor(TerminalTheme.textSecondary.opacity(0.85))
                        Text("挖角 \(Int((est.chance * 100).rounded()))%")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(est.chance >= 0.45 ? TerminalTheme.accentGreen : TerminalTheme.accentAmber)
                    }
                } else if comp.acquired {
                    Text("\(comp.hq) · 原旗舰 \(comp.flagshipModel) 已整合至我方技术版图")
                        .font(.system(size: 10))
                        .foregroundColor(TerminalTheme.textSecondary)
                        .lineLimit(1)
                } else {
                    Text("\(comp.hq) · 预计首发 \(comp.flagshipModel) · \(comp.prefersOpenSource ? "开源路线" : "闭源商业")")
                        .font(.system(size: 10))
                        .foregroundColor(TerminalTheme.textSecondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 4)

            if comp.isActive && !comp.acquired {
                let est = engine.poachEstimate(for: comp)
                let isCrisisTarget = comp.id == "openai" && engine.state.openAICrisisWindowMonths > 0
                let canAfford = engine.state.cash >= est.fee

                Button {
                    Haptics.light()
                    showMASheet = true
                } label: {
                    Text("收购")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 9)
                        .background(TerminalTheme.accentPurple.opacity(0.85))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                Button {
                    Haptics.medium()
                    engine.poachStarScientist(from: comp)
                } label: {
                    VStack(spacing: 1) {
                        Text(isCrisisTarget ? "趁乱挖角" : "定向挖角")
                            .font(.system(size: 10, weight: .bold))
                        Text(Formatters.currency(est.fee))
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(canAfford ? .black : TerminalTheme.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(canAfford ? (isCrisisTarget ? TerminalTheme.accentRed : TerminalTheme.accentAmber) : TerminalTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            } else if !comp.acquired {
                Image(systemName: "clock.fill")
                    .font(.system(size: 13))
                    .foregroundColor(TerminalTheme.accentAmber.opacity(0.75))
            } else {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 14))
                    .foregroundColor(TerminalTheme.accentGreen)
            }
        }
        .padding(10)
        .background(TerminalTheme.background)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(labColor.opacity(comp.isActive && !comp.acquired ? 0.25 : 0.12), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
