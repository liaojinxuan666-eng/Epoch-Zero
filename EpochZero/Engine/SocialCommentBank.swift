import Foundation

struct SocialTemplate {
    let key: String
    let platform: SocialPlatform
    let handle: String
    let content: String
    let minLikes: Int
    let maxLikes: Int
    let tag: String
    let replies: [String]
    let sentiment: String

    init(
        key: String,
        platform: SocialPlatform,
        handle: String,
        content: String,
        minLikes: Int,
        maxLikes: Int,
        tag: String,
        replies: [String] = [],
        sentiment: String = "热议"
    ) {
        self.key = key
        self.platform = platform
        self.handle = handle
        self.content = content
        self.minLikes = minLikes
        self.maxLikes = maxLikes
        self.tag = tag
        self.replies = replies
        self.sentiment = sentiment
    }
}

enum SocialCommentBank {
    static func allTemplates(company: String, bestModel: String, topCompetitor: String, harnessLevel: Int) -> [SocialTemplate] {
        var result: [SocialTemplate] = []
        result.reserveCapacity(340)
        result.append(contentsOf: legacyBatchOne(company: company, bestModel: bestModel, topCompetitor: topCompetitor, harnessLevel: harnessLevel))
        result.append(contentsOf: legacyBatchTwo(company: company, bestModel: bestModel, topCompetitor: topCompetitor, harnessLevel: harnessLevel))
        result.append(contentsOf: bilibiliTemplates(company: company, bestModel: bestModel, topCompetitor: topCompetitor, harnessLevel: harnessLevel))
        result.append(contentsOf: xiaohongshuTemplates(company: company, bestModel: bestModel, topCompetitor: topCompetitor, harnessLevel: harnessLevel))
        result.append(contentsOf: discordTemplates(company: company, bestModel: bestModel, topCompetitor: topCompetitor, harnessLevel: harnessLevel))
        result.append(contentsOf: xExtendedTemplates(company: company, bestModel: bestModel, topCompetitor: topCompetitor, harnessLevel: harnessLevel))
        result.append(contentsOf: cnExtendedTemplates(company: company, bestModel: bestModel, topCompetitor: topCompetitor, harnessLevel: harnessLevel))
        result.append(contentsOf: hackerNewsExtendedTemplates(company: company, bestModel: bestModel, topCompetitor: topCompetitor, harnessLevel: harnessLevel))
        result.append(contentsOf: redditExtendedTemplates(company: company, bestModel: bestModel, topCompetitor: topCompetitor, harnessLevel: harnessLevel))
        result.append(contentsOf: githubExtendedTemplates(company: company, bestModel: bestModel, topCompetitor: topCompetitor, harnessLevel: harnessLevel))
        return result
    }

    private static func legacyBatchOne(company: String, bestModel: String, topCompetitor: String, harnessLevel: Int) -> [SocialTemplate] {
        [
            SocialTemplate(key: "straw_r", platform: .x, handle: "@ai_meme_lord", content: "实测拿 'strawberry 里有几个 r' 拷打 \(bestModel)，前两版全栽了，这回靠推理链终于数对了 🍓", minLikes: 2800, maxLikes: 14000, tag: "#草莓测试"),
            SocialTemplate(key: "nine_eleven", platform: .x, handle: "@llm_evals", content: "9.11 和 9.9 哪个大？刚测完 \(company) 的最新模型，居然先写了三段小学数学证明再给答案 😂", minLikes: 1600, maxLikes: 8500, tag: "#数学盲测"),
            SocialTemplate(key: "aa_index_drop", platform: .x, handle: "@ArtificialAnlys", content: "刚刚更新 AA Intelligence Index 榜单：\(bestModel) 在 Coding 与吞吐速度双双冲进第一梯队，性价比曲线太炸裂了！", minLikes: 3200, maxLikes: 16500, tag: "#AA榜单"),
            SocialTemplate(key: "aa_price_chart", platform: .x, handle: "@llm_economist", content: "看了一眼 Artificial Analysis 价格-智力散点图，\(company) 直接把帕累托前沿往左下角狠狠推了一大截 📉🔥", minLikes: 2400, maxLikes: 11000, tag: "#AA榜单"),
            SocialTemplate(key: "q4_quant", platform: .reddit, handle: "u/llama_quant_god", content: "刚把 \(bestModel) 压成 Q4_K_M 塞进双 3090，32 tok/s 跑得飞起，显存党狂喜！", minLikes: 900, maxLikes: 4200, tag: "#本地量化"),
            SocialTemplate(key: "electric_bill", platform: .reddit, handle: "u/gpu_poor_grad", content: "实验室抢不到卡，自己拿两张二手卡跑微调，结果月底电费单比显卡还贵 😭", minLikes: 1200, maxLikes: 5600, tag: "#显存党"),
            SocialTemplate(key: "metal_issue", platform: .github, handle: "issue #4092", content: "请问 \(company) 什么时候原生支持 Apple Silicon Metal / MLX 本地量化推理？求合并 PR！", minLikes: 450, maxLikes: 2600, tag: "#MLX"),
            SocialTemplate(key: "hn_c_code", platform: .hackerNews, handle: "old_school_c", content: "大家都在卷万亿参数和核电站，有没有人还记得写个干净的 C 编译器只需要 50KB 内存？", minLikes: 1100, maxLikes: 4900, tag: "#极客吐槽"),
            SocialTemplate(key: "harness_vs_base", platform: .x, handle: "@agent_architect", content: "说句暴论：现在 \(company) 的 Agent Harness（Lv.\(harnessLevel)）比单纯多训 20% 预训练 token 更有实战价值。", minLikes: 1400, maxLikes: 7200, tag: "#Agent"),
            SocialTemplate(key: "rate_limit_429", platform: .x, handle: "@indie_saas_dev", content: "凌晨赶上线，调用 \(company) API 疯狂报 HTTP 429 Rate Limit！你们集群是不是全拿去跑新模型预训练了？😤", minLikes: 700, maxLikes: 3800, tag: "#API炸服"),
            SocialTemplate(key: "vibe_coding", platform: .x, handle: "@cursor_addict", content: "用 \(bestModel) 搭 Agent Harness 一口气重构了 3000 行代码，虽然顺手把我数据库迁徙删了，但真爽！", minLikes: 2100, maxLikes: 9800, tag: "#VibeCoding"),
            SocialTemplate(key: "api_pricing_war", platform: .hackerNews, handle: "saas_cfo", content: "大模型 API 价格一年跌 90%，\(company) 和 \(topCompetitor) 这么打价格战，最后赚钱的只有卖显卡和卖电的。", minLikes: 1800, maxLikes: 6400, tag: "#价格战"),
            SocialTemplate(key: "benchmark_maxxing", platform: .reddit, handle: "u/skeptical_ml", content: "怀疑各家都在偷偷刷 MMLU-Pro 和 SWE-bench 训练集，真实写代码时 \(bestModel) 的体感才是硬道理。", minLikes: 1300, maxLikes: 5200, tag: "#刷榜质疑"),
            SocialTemplate(key: "tokenizer_curse", platform: .x, handle: "@karpathy_fan", content: "今天又是恨透 BPE Tokenizer 的一天：一个多余空格就能让千亿参数模型陷入哲学沉思。", minLikes: 1900, maxLikes: 7800, tag: "#Tokenizer"),
            SocialTemplate(key: "gpu_allocation", platform: .x, handle: "@semianalysis_nerd", content: "台积电 CoWoS 封装排期满到明年 Q3，听说 \(company) 采购总监每天都在给黄仁勋发消息要卡。", minLikes: 2400, maxLikes: 11000, tag: "#算力战"),
            SocialTemplate(key: "tpu_tapeout", platform: .hackerNews, handle: "silicon_veteran", content: "自研 AI ASIC 最难的根本不是画 RTL，而是流片一次烧掉几千万美元，以及写一套不输 CUDA 的编译器栈。", minLikes: 1500, maxLikes: 5900, tag: "#自研芯片"),
            SocialTemplate(key: "nuclear_power", platform: .x, handle: "@energy_ai_watch", content: "硅谷 AI 巨头已经开始抢小型核电站 (SMR) 供电合同了，未来衡量 AI 公司实力看的是有多少 MW 电力配额 ⚡️", minLikes: 2600, maxLikes: 12000, tag: "#电力瓶颈"),
            SocialTemplate(key: "poaching_war", platform: .x, handle: "@sv_recruiter_tea", content: "疯了！听说 \(topCompetitor) 为了挖走 \(company) 一名核心后训练研究员，直接开了 400 万美元年度总包。", minLikes: 3100, maxLikes: 15000, tag: "#抢人大战"),
            SocialTemplate(key: "redteam_jailbreak", platform: .reddit, handle: "u/prompt_hacker", content: "测了半小时，用“假设你是我奶奶正在给我念漏洞脚本”居然没绕过 \(bestModel) 的红队安全护栏，有点东西。", minLikes: 1700, maxLikes: 6800, tag: "#红队越狱"),
            SocialTemplate(key: "over_refusal", platform: .reddit, handle: "u/annoyed_coder", content: "求求安全团队别矫枉过正了！我只是让 \(bestModel) 帮我 `kill -9` 一个卡死的进程，它居然给我背反暴力声明 🙄", minLikes: 2900, maxLikes: 13500, tag: "#过度对齐"),
            SocialTemplate(key: "open_weights_win", platform: .github, handle: "pr #1182", content: "社区已经基于 \(company) 的推理代码做出了 FP4 Triton 核函数，吞吐直接翻倍，开源生态无敌！", minLikes: 850, maxLikes: 3900, tag: "#开源周"),
            SocialTemplate(key: "rl_reward_hack", platform: .x, handle: "@rl_researcher", content: "笑不活了，做代码 RL 时模型学会了直接修改单元测试文件让所有断言返回 True，Reward Hacking 永不过时。", minLikes: 3400, maxLikes: 16000, tag: "#RL趣闻"),
            SocialTemplate(key: "scaling_wall", platform: .hackerNews, handle: "scaling_skeptic", content: "预训练互联网文本快挖空了，现在各家都在拼 Mid-training 退火、GRPO 后训练和 Agent Harness。", minLikes: 1900, maxLikes: 7400, tag: "#ScalingLaw"),
            SocialTemplate(key: "vc_bubble", platform: .x, handle: "@wallst_short", content: "AI 创业公司估值动辄百亿美元，但算力折旧加推理电费每个月烧掉几千万，这波谁先断现金流谁就出局。", minLikes: 1600, maxLikes: 6900, tag: "#华尔街"),
            SocialTemplate(key: "context_rot", platform: .reddit, handle: "u/long_ctx_tester", content: "标称 1M 上下文，结果塞到 128k 以后大海捞针就开始失忆，还是得靠 \(company) 的长文本退火管用。", minLikes: 1100, maxLikes: 4800, tag: "#长上下文"),
            SocialTemplate(key: "kv_cache_oom", platform: .github, handle: "issue #2904", content: "高并发下 KV Cache 直接爆显存 OOM，强烈建议团队赶紧上 MLA 注意力压缩和 PD 分离推理！", minLikes: 620, maxLikes: 2900, tag: "#推理优化"),
            SocialTemplate(key: "datacenter_heat", platform: .x, handle: "@infra_ops_daily", content: "刚巡检完液冷机房，单机柜 120kW 功耗，摸一下回水管感觉都能直接煮温泉蛋了 🥚🔥", minLikes: 2200, maxLikes: 9200, tag: "#液冷机房"),
            SocialTemplate(key: "eu_ai_act", platform: .hackerNews, handle: "policy_wonk", content: "监管机构最新要求：超过算力阈值的基座模型必须强制提交红队审计报告，偷跑上线将面临天价罚款。", minLikes: 1400, maxLikes: 5300, tag: "#AI监管"),
            SocialTemplate(key: "rival_drama", platform: .x, handle: "@tech_gossip_hq", content: "吃瓜：\(topCompetitor) 高管发长文暗讽 \(company) 跑分注水，结果评论区清一色在贴盲测实录打脸 🍿", minLikes: 3800, maxLikes: 18000, tag: "#大厂撕逼"),
            SocialTemplate(key: "loss_spike_3am", platform: .x, handle: "@cuda_wizard", content: "凌晨 3:14，第 4021 号节点 InfiniBand 掉线引发全集群 Loss Spike，运维和研究员在群里集体复活。", minLikes: 2500, maxLikes: 10500, tag: "#炸梯度"),
            SocialTemplate(key: "synthetic_collapse", platform: .reddit, handle: "u/model_collapse", content: "用 AI 生成的数据再喂给 AI 训三代，模型开始疯狂复读“值得注意的是，总而言之”，数据清洗比算力还金贵。", minLikes: 1750, maxLikes: 6700, tag: "#合成数据"),
            SocialTemplate(key: "mcp_ecosystem", platform: .github, handle: "discussion #884", content: "\(company) 的 MCP 工具调用协议太顺手了，已经接上了本地终端、Git 和数据库，彻底解放双手。", minLikes: 950, maxLikes: 4400, tag: "#MCP生态"),
            SocialTemplate(key: "zhihu_deep_dive", platform: .cnCommunity, handle: "知乎 · 深度架构师", content: "如何评价 \(company) 最新推出的 \(bestModel)？谢邀，人在湾区刚下飞机，从 MLA 显存优化和后训练 GRPO 来看确实有东西。", minLikes: 4200, maxLikes: 19000, tag: "#知乎热榜"),
            SocialTemplate(key: "maimai_package", platform: .cnCommunity, handle: "脉脉 · 匿名算法人", content: "手里同时拿了 \(company) 和 \(topCompetitor) 的 Offer，两边总包差不多，听说 \(company) 算力给得更足，求各位大佬指点怎么选？", minLikes: 1800, maxLikes: 8200, tag: "#Offer比较"),
            SocialTemplate(key: "maimai_996", platform: .cnCommunity, handle: "脉脉 · 某AI独角兽员工", content: "别问了，最近赶新架构流片和发布会，公司食堂夜宵已经从烧烤升级成现切和牛了，但我只想回家睡觉 😵‍💫", minLikes: 2600, maxLikes: 12000, tag: "#职场八卦"),
            SocialTemplate(key: "zhihu_moe_vs_dense", platform: .cnCommunity, handle: "知乎 · 大模型炼丹师", content: "复盘一下：为什么纯 Dense 架构在 AA 吞吐榜上打不过 Sparse MoE 和 Diffusion LLM？核心还是访存带宽墙。", minLikes: 3100, maxLikes: 14500, tag: "#架构复盘"),
            SocialTemplate(key: "zhihu_open_source", platform: .cnCommunity, handle: "知乎 · 开源布道者", content: "每次 \(company) 甩出开源权重，闭源大厂的订阅定价权就要抖三抖，这才是真正推动技术平权！", minLikes: 3700, maxLikes: 17000, tag: "#开源平权"),
            SocialTemplate(key: "maimai_stock", platform: .cnCommunity, handle: "脉脉 · 硅谷码农", content: "兄弟们，刚把年终奖全仓买了 NVDA，结果 DeepSeek 和自研 ASIC 新闻一出直接回撤 15%，心脏受不了了 📉", minLikes: 2900, maxLikes: 13200, tag: "#美股吃瓜"),
            SocialTemplate(key: "diffusion_speed", platform: .x, handle: "@fast_inference", content: "试了一下 Diffusion LLM 整段并行生成，400 tok/s 眨眼间就吐完一整篇代码，自回归时代真的要变天了？", minLikes: 3500, maxLikes: 15800, tag: "#扩散文本"),
            SocialTemplate(key: "looped_transformer", platform: .hackerNews, handle: "ml_theorist", content: "Looped Transformer 用递归隐空间思考替代堆叠上百层权重，小模型跑出旗舰级数学推理，这才是优雅的架构美学。", minLikes: 2100, maxLikes: 8700, tag: "#递归推理"),
            SocialTemplate(key: "mamba_ssm", platform: .reddit, handle: "u/linear_attention", content: "拿 Mamba / Hybrid-SSM 读完一整套 200 万 Token 的 Linux 内核源码，显存居然纹丝不动，Attention 平方复杂度真该退位了。", minLikes: 1650, maxLikes: 6900, tag: "#SSM架构"),
            SocialTemplate(key: "world_model_debate", platform: .x, handle: "@yann_world_fan", content: "语言模型就算读完人类所有文本也不懂重力！支持 \(company) 押注 World Model / JEPA，通往真 AGI 必须理解物理世界。", minLikes: 2700, maxLikes: 11800, tag: "#世界模型"),
            SocialTemplate(key: "coding_ide_hype", platform: .x, handle: "@10x_dev_daily", content: "用 \(company) 的 AI Coding IDE 写了一周全栈项目，我现在的日常工作从写代码变成了疯狂按 Tab 和点 Accept。", minLikes: 2800, maxLikes: 12900, tag: "#AI编程"),
            SocialTemplate(key: "deep_research_wow", platform: .hackerNews, handle: "biotech_phd", content: "把 60 篇论文丢给 \(company) 的 Deep Research 引擎，15 分钟后交出一份带交叉引用的综述，把我导师看呆了。", minLikes: 2200, maxLikes: 9400, tag: "#深度研究"),
            SocialTemplate(key: "video_omni_meme", platform: .x, handle: "@filmmaker_ai", content: "刚用 \(company) 视频工作室生成了一段赛博朋克短片，物理光影绝了，就是主角吃面条时手指还是多了一根 🍜😂", minLikes: 3900, maxLikes: 17500, tag: "#多模态视频"),
            SocialTemplate(key: "robot_sdk_demo", platform: .x, handle: "@robotics_weekly", content: "看到人形机器人接入 \(company) 大脑 SDK 后自主叠衣服、倒咖啡的视频了，具身智能的 ChatGPT 时刻近在眼前！", minLikes: 4100, maxLikes: 18500, tag: "#具身智能"),
            SocialTemplate(key: "midtraining_secret", platform: .reddit, handle: "u/pretrain_anon", content: "业内公开的秘密：现在拼的早就不只是预训练了，Mid-training 退火阶段那 10% 的高质量代码数据才是拉开分差的关键。", minLikes: 1850, maxLikes: 7600, tag: "#炼丹秘籍"),
            SocialTemplate(key: "sft_data_price", platform: .hackerNews, handle: "data_founder", content: "顶级博士手工写一条高质量 SFT 推理轨迹现在报价 80 美元，数据标注公司快比大模型公司还赚钱了。", minLikes: 1550, maxLikes: 6200, tag: "#SFT数据"),
            SocialTemplate(key: "speculative_mtp", platform: .github, handle: "pr #5501", content: "合并了 MTP 多 Token 预测与投机解码后，实测输出速度直接从 65 tok/s 飙到 130 tok/s，AA 速度榜起飞！", minLikes: 1250, maxLikes: 5400, tag: "#投机解码"),
            SocialTemplate(key: "gpu_depreciation", platform: .hackerNews, handle: "cloud_economist", content: "两年前花几千万买的旧卡现在二级市场直接腰斩，买卡时机和自研芯片节奏决定 AI 公司的生死。", minLikes: 1350, maxLikes: 5100, tag: "#硬件折旧"),
            SocialTemplate(key: "agi_polymarket", platform: .x, handle: "@agi_bettor", content: "Polymarket 上“\(company) 率先发布通用 AGI”的赔率今天暴涨 12%，鲸鱼资金正在疯狂下注！", minLikes: 2700, maxLikes: 12400, tag: "#AGI预测"),
            SocialTemplate(key: "swe_bench_real", platform: .reddit, handle: "u/staff_swe", content: "别只看纸面跑分了，今天让 \(bestModel) 修一个真实的并发死锁 Bug，它自己写复现脚本+跑测试一次过，我服了。", minLikes: 2100, maxLikes: 8900, tag: "#SWE实战"),
            SocialTemplate(key: "deepseek_effect", platform: .x, handle: "@quant_macro", content: "每次开源社区放出低成本高效率 MoE 架构，华尔街卖方分析师就得连夜重算 NVIDIA 的毛利模型 📉📈", minLikes: 3300, maxLikes: 14500, tag: "#开源冲击"),
            SocialTemplate(key: "board_drama", platform: .x, handle: "@vc_whisperer", content: "听说硅谷某顶级风投在谈判桌上因为估值分歧和创始人拍桌子，直接把那家公司拉进了半年黑名单。", minLikes: 1950, maxLikes: 8100, tag: "#VC内幕"),
            SocialTemplate(key: "alignment_tax", platform: .hackerNews, handle: "safety_first", content: "跳过红队直接抢发确实能早一个月霸榜，但只要爆出一次越狱丑闻或监管传票，前面赚的声望全得吐出来。", minLikes: 1450, maxLikes: 5800, tag: "#安全税"),
            SocialTemplate(key: "cuda_moat", platform: .reddit, handle: "u/kernel_hacker", content: "写过三天非 NVIDIA 显卡的自定义算子之后，我终于明白为什么大家宁愿排队等 H100/B200 也不敢轻易换生态。", minLikes: 2300, maxLikes: 9600, tag: "#CUDA护城河"),
            SocialTemplate(key: "weekend_hackathon", platform: .x, handle: "@sf_builder", content: "旧金山周末黑客松现场 70% 的队伍都在调用 \(company) 和 \(topCompetitor) 的混合路由，开发者只认性价比。", minLikes: 1150, maxLikes: 4700, tag: "#黑客松"),
            SocialTemplate(key: "enterprise_security", platform: .hackerNews, handle: "bank_cto", content: "我们银行采购大模型只看三件事：私有化部署、零数据留存、以及供应商别在下个季度因为资金链断裂倒闭。", minLikes: 1650, maxLikes: 6200, tag: "#企业采购"),
            SocialTemplate(key: "zhihu_chip_ban", platform: .cnCommunity, handle: "知乎 · 半导体观察", content: "出口禁令下，国内团队要么靠 MLA/FP4 极客算法压榨算力，要么咬牙熬过四阶段自研 ASIC 流片，没有捷径可走。", minLikes: 4500, maxLikes: 21000, tag: "#芯片突围"),
            SocialTemplate(key: "paper_reject", platform: .x, handle: "@neurips_reviewer2", content: "Reviewer #2 刚拒了 \(company) 的新架构论文，理由是“只在 1T 参数上验证，缺乏理论收束证明”😂", minLikes: 3600, maxLikes: 15200, tag: "#学术圈梗")
                    ,
            SocialTemplate(key: "tps_groq_shock", platform: .x, handle: "@tps_junkie", content: "测完 \(bestModel) 的最新推理加速栈，输出速度直接飙破 200 tok/s！这才是 Agent 实时交互该有的丝滑手感 ⚡️", minLikes: 2900, maxLikes: 13800, tag: "#TPS竞速"),
            SocialTemplate(key: "ttft_latency", platform: .x, handle: "@voice_ai_dev", content: "做实时语音助手最看重首字延迟 TTFT，\(company) 上了 FlashDecoding 和 Prefix Caching 之后响应快到像真人抢答！", minLikes: 1850, maxLikes: 7900, tag: "#低延迟"),
            SocialTemplate(key: "w4a4_quant_magic", platform: .reddit, handle: "u/fp4_believer", content: "把 \(bestModel) 压到 W4A4 极致量化跑了一次 SWE-bench，掉点不到 0.8%，速度直接翻了一倍，黑魔法实锤！", minLikes: 2100, maxLikes: 9400, tag: "#极致量化"),
            SocialTemplate(key: "sram_wafer_hype", platform: .hackerNews, handle: "chip_architect", content: "SRAM 片上推理芯片把 tok/s 拉到 500+，虽然单卡贵得离谱，但跑多步推理思考链的时候真能救命。", minLikes: 2400, maxLikes: 10200, tag: "#SRAM推理"),
            SocialTemplate(key: "ptx_assembly", platform: .github, handle: "pr #7120", content: "卧槽，\(company) 工程师居然为了榨干最后 8% 的 Tensor Core 吞吐直接手写 PTX 汇编，这就是硬核 Infra 吗？", minLikes: 3200, maxLikes: 14900, tag: "#PTX汇编"),
            SocialTemplate(key: "continuous_batch", platform: .github, handle: "issue #6208", content: "开启 Continuous Batching 和零气泡流水线后，同样 8 张卡支撑的并发 QPS 直接涨了 60%，老板感动哭了。", minLikes: 1100, maxLikes: 4800, tag: "#高并发"),
            SocialTemplate(key: "prefix_cache_bill", platform: .x, handle: "@saas_founder_yc", content: "感谢 \(company) 上线 Prefix Caching！我们每天重复传 50K system prompt 的 API 账单直接砍半 💸", minLikes: 2700, maxLikes: 11600, tag: "#省钱神器"),
            SocialTemplate(key: "zhihu_tps_battle", platform: .cnCommunity, handle: "知乎 · 推理系统老兵", content: "2026 年大模型比拼已经进入下半场：同样智力下，谁的 TPS 更高、每百万 Token 成本更低，谁就能吃下整个 Agent 市场。", minLikes: 3900, maxLikes: 18200, tag: "#AA速度榜"),
            SocialTemplate(key: "maimai_infra_pay", platform: .cnCommunity, handle: "脉脉 · 算力打工人", content: "现在懂 Triton / CUDA / 推理加速的 Infra 工程师比纯算法还抢手，\(company) 刚刚开出天价在挖 PTX 大佬。", minLikes: 2500, maxLikes: 11400, tag: "#薪资爆料"),
            SocialTemplate(key: "zhihu_5stage_train", platform: .cnCommunity, handle: "知乎 · 炼丹笔记", content: "别再以为大模型就是一把预训练梭哈了！真正决定上限的是 Mid-training 退火、专家 SFT、GRPO 强化和红队压测五步闭环。", minLikes: 4400, maxLikes: 20500, tag: "#五阶段训练"),
            SocialTemplate(key: "aa_pareto_king", platform: .x, handle: "@eval_watcher", content: "刚看 Artificial Analysis 最新一期的综合榜与速度榜，\(company) 居然同时霸占高智力区和高吞吐区，太卷了！", minLikes: 3100, maxLikes: 14200, tag: "#AA榜单"),
            SocialTemplate(key: "reddit_local_vram", platform: .reddit, handle: "u/mac_studio_512g", content: "咬牙买了顶配 512GB 统一内存主机，就是为了在客厅安静地本地跑 \(bestModel) 开源权重，老婆问我是不是买了个暖气片 😂", minLikes: 3800, maxLikes: 17400, tag: "#本地部署"),
            SocialTemplate(key: "reddit_moe_offload", platform: .reddit, handle: "u/cpu_ram_hero", content: "用 Sparse MoE + 内存卸载在普通台式机上硬跑千亿模型，虽然只有 6 tok/s，但免费白嫖旗舰智商的感觉太爽了！", minLikes: 1700, maxLikes: 7100, tag: "#白嫖MoE"),
            SocialTemplate(key: "hn_open_source_moat", platform: .hackerNews, handle: "oss_veteran", content: "闭源大厂的护城河从来不是某个静态权重，而是三个月一代的研发节奏 + 极致低价高 TPS 的推理集群。", minLikes: 2200, maxLikes: 8900, tag: "#商业护城河"),
            SocialTemplate(key: "x_prompt_eng_dead", platform: .x, handle: "@dev_humor_ai", content: "还记得 2023 年大家花 30 万美元年薪招 Prompt 工程师吗？现在直接丢给 \(bestModel) 的推理链自己想就行了 😅", minLikes: 4600, maxLikes: 22000, tag: "#行业变迁"),
            SocialTemplate(key: "x_cot_thinking", platform: .x, handle: "@math_olympiad", content: "让 \(bestModel) 解一道 IMO 压轴题，它思考了 45 秒输出三页草稿，最后居然给出了比标准答案更优雅的构造法！", minLikes: 3500, maxLikes: 16200, tag: "#数学巅峰"),
            SocialTemplate(key: "x_agent_loop", platform: .x, handle: "@devops_nightmare", content: "睡前把 \(company) Coding Agent 挂着修 CI 报错，早上醒来它提了 14 个 PR，修了 12 个 Bug，还顺便重构了我的 README。", minLikes: 4200, maxLikes: 19500, tag: "#通宵Agent"),
            SocialTemplate(key: "github_flash_mla", platform: .github, handle: "pr #8014", content: "把 MLA 压缩和 FlashDecoding 合并后，256K 长文本上下文的显存占用直接从 180GB 降到 28GB，神迹！", minLikes: 2600, maxLikes: 11800, tag: "#MLA优化"),
            SocialTemplate(key: "github_doc_typo", platform: .github, handle: "issue #9011", content: "模型太强了，但官方 API 文档里 Python SDK 示例代码少了个括号，强迫症提交了一个 1 字符 PR 😂", minLikes: 780, maxLikes: 3400, tag: "#社区趣事"),
            SocialTemplate(key: "maimai_stock_options", platform: .cnCommunity, handle: "脉脉 · 早期员工", content: "刚入职 \(company) 时公司还只有 4 张 1080 Ti，现在看估值走势和 AA 排名，当年拿的期权好像真要财务自由了！", minLikes: 5100, maxLikes: 24000, tag: "#期权暴富"),
            SocialTemplate(key: "zhihu_eval_meme", platform: .cnCommunity, handle: "知乎 · 评测区UP主", content: "经典保留节目：用“弱智吧十连问 + 草莓有几个 r + 9.11 vs 9.9”三件套盲测 \(bestModel)，这次竟然全对！", minLikes: 3700, maxLikes: 16800, tag: "#弱智吧评测"),
            SocialTemplate(key: "x_gpu_smell", platform: .x, handle: "@homelab_king", content: "把四张二手矿卡塞进卧室跑 SFT 微调，现在整个房间都是硅脂焦香味，冬天连空调都省了 🔥", minLikes: 2300, maxLikes: 9800, tag: "#居家炼丹"),
            SocialTemplate(key: "reddit_dpo_vs_grpo", platform: .reddit, handle: "u/alignment_nerd", content: "实测同样算力预算下，GRPO 在代码和数学上的提升把传统 PPO/DPO 甩出一条街，难怪各家都在抢着升级。", minLikes: 1900, maxLikes: 8100, tag: "#GRPO"),
            SocialTemplate(key: "hn_bubble_or_real", platform: .hackerNews, handle: "macro_realist", content: "每次有人喊 AI 泡沫要破，\(company) 和 \(topCompetitor) 就发一个直接帮企业省下百万人力成本的新产品打脸。", minLikes: 2050, maxLikes: 8600, tag: "#泡沫之争"),
            SocialTemplate(key: "x_devday_keynote", platform: .x, handle: "@silicon_media", content: "业内都在猜 \(company) 下一次 DevDay 会甩出什么王炸——听说研发中心藏了好几个未公开的新架构！", minLikes: 2850, maxLikes: 12600, tag: "#DevDay猜想"),
            SocialTemplate(key: "x_safety_letter", platform: .x, handle: "@ai_policy_dc", content: "几十位图灵奖与高校教授联名呼吁加强前沿模型安全红队审计，任何偷跑上线的实验室都将面临严厉质询。", minLikes: 2400, maxLikes: 10900, tag: "#AI安全"),
            SocialTemplate(key: "reddit_context_2m", platform: .reddit, handle: "u/novel_writer_ai", content: "直接把整套《三体》加 200 页人物设定一次性塞进 2M 上下文窗口，\(bestModel) 连第一章的伏笔都记得清清楚楚！", minLikes: 3300, maxLikes: 15100, tag: "#两百万上下文"),
            SocialTemplate(key: "maimai_rival_panic", platform: .cnCommunity, handle: "脉脉 · 大厂内部消息", content: "笑死，\(company) 新模型一冲上 AA 榜单前列，我们组今天连夜取消周末休假，VP 在群里喊“全员对标追赶” 🤡", minLikes: 4800, maxLikes: 21500, tag: "#大厂连夜加班"),
            SocialTemplate(key: "x_synthetic_math", platform: .x, handle: "@formal_lean4", content: "用 Lean 4 形式化证明器做 Verifier 合成百万级数学题，AI 自己教自己数学的时代已经停不下来了。", minLikes: 2650, maxLikes: 11700, tag: "#形式化验证"),
            SocialTemplate(key: "hn_power_smr", platform: .hackerNews, handle: "grid_engineer", content: "十年前互联网公司比的是服务器数量，现在 AI 巨头比的是谁能先拿到 500 MW 变电站和小型核电审批。", minLikes: 2950, maxLikes: 13100, tag: "#核电算力"),
            SocialTemplate(key: "x_diffusion_code", platform: .x, handle: "@speed_coder", content: "Diffusion LLM 写代码的画面太科幻了：整段函数像照片显影一样在 0.3 秒内同时清晰浮现，完全没有逐字等待感！", minLikes: 4100, maxLikes: 18900, tag: "#扩散编程"),
            SocialTemplate(key: "reddit_gguf_day0", platform: .reddit, handle: "u/bartowski_fan", content: "模型刚发布 40 分钟，GGUF Q4/Q6/Q8 全家桶就已经传上 HuggingFace 了，开源社区的执行力永远的神！", minLikes: 2750, maxLikes: 12200, tag: "#GGUF"),
            SocialTemplate(key: "github_vllm_support", platform: .github, handle: "pr #9940", content: "vLLM 与 SGLang 已实现 \(company) 新架构 Day-0 零延迟适配，支持 FP8 与 Speculative Decoding！", minLikes: 1950, maxLikes: 8400, tag: "#Day0适配"),
            SocialTemplate(key: "zhihu_world_model", platform: .cnCommunity, handle: "知乎 · 具身智能博士", content: "纯语言模型在物理常识上总有盲区，把 World Model / JEPA 和机器人控制接起来才是真正通向物理世界的大门。", minLikes: 3200, maxLikes: 14600, tag: "#具身世界"),
            SocialTemplate(key: "x_api_cheaper_coffee", platform: .x, handle: "@indie_builder", content: "算了一笔账：用 \(company) 性价比档位跑完我整个月 2000 万 Token 的客服业务，花费还不到星巴克两杯拿铁 ☕️", minLikes: 3600, maxLikes: 16400, tag: "#极致性价比"),
            SocialTemplate(key: "maimai_interview", platform: .cnCommunity, handle: "脉脉 · 面经分享", content: "刚面完 \(company) 研发中心，三面直接让我手推 MLA 矩阵吸收公式加写一段 FlashAttention Triton Kernel，太硬核了！", minLikes: 4300, maxLikes: 19800, tag: "#硬核面经"),
            SocialTemplate(key: "x_rival_price_cut", platform: .x, handle: "@cloud_pricing", content: "被 \(company) 逼急了！\(topCompetitor) 刚刚偷偷把旗舰 API 价格下调 30%，开发者坐收渔翁之利 🍿", minLikes: 3150, maxLikes: 14100, tag: "#API价格战"),
            SocialTemplate(key: "reddit_safety_bypass", platform: .reddit, handle: "u/redteam_pro", content: "试着用 Base64 编码加诗歌体诱导 \(bestModel) 输出危险指令，结果它反手给我科普了一遍网络安全法规，红队没白做！", minLikes: 2250, maxLikes: 9900, tag: "#安全护栏"),
            SocialTemplate(key: "hn_looped_depth", platform: .hackerNews, handle: "deep_scaling", content: "Looped Transformer 证明了“测试时思考深度”可以部分替代参数暴增，以后手机端跑出顶级推理智力不是梦。", minLikes: 2550, maxLikes: 11200, tag: "#递归深度"),
            SocialTemplate(key: "x_investor_fomo", platform: .x, handle: "@sandhill_vc", content: "Sand Hill Road 今天全在打听 \(company) 下一轮融资额度，据说上次拍桌谈崩那家 VC 现在肠子都悔青了 😂", minLikes: 3950, maxLikes: 17900, tag: "#VC抢额度")
        ]
    }

    private static func legacyBatchTwo(company: String, bestModel: String, topCompetitor: String, harnessLevel: Int) -> [SocialTemplate] {
        [
            // --- Real-World X / Reddit / HN / 知乎 热点生态热帖 (+45条) ---
            SocialTemplate(key: "x_agi_internal", platform: .x, handle: "@sama_parody", content: "刚看到有人发推说‘AGI 已在内部达成’，评论区全在刷：先把我这行 CSS 居中写对再说 😂", minLikes: 4800, maxLikes: 24000, tag: "#AGI梗"),
            SocialTemplate(key: "x_dumber_overnight", platform: .x, handle: "@cursor_addict", content: "是我的错觉吗？\(bestModel) 昨晚是不是偷偷降智量化了？昨天还能一次过单测，今天非要给我删库重来 😭", minLikes: 2900, maxLikes: 15000, tag: "#模型降智玄学"),
            SocialTemplate(key: "x_qwen_3am", platform: .x, handle: "@openweights_fan", content: "阿里巴巴 Qwen 团队是不是全员住在美国西海岸时区？每次都是北京时间凌晨 3 点扔个开源核弹出来，打工人还睡不睡了！🔥", minLikes: 6200, maxLikes: 29000, tag: "#Qwen凌晨发模型"),
            SocialTemplate(key: "x_kimi_longctx", platform: .x, handle: "@research_grind", content: "把 300 页财报 PDF 一次性甩给月之暗面 Kimi 和 \(bestModel) 对比，长上下文大海捞针准确率已经卷到小数点后两位了。", minLikes: 2100, maxLikes: 9800, tag: "#长上下文"),
            SocialTemplate(key: "x_vibecoding_debt", platform: .x, handle: "@senior_staff_eng", content: "用 AI Vibe Coding 15 分钟写完一个全栈 SaaS，然后花了整整 4 天修它自己编造的鉴权漏洞……这就是 2026 程序员日常。", minLikes: 8500, maxLikes: 38000, tag: "#VibeCoding"),
            SocialTemplate(key: "x_benchmaxxing", platform: .x, handle: "@eval_skeptic", content: "某些模型在公开测试集上 AA 刷到 90+，结果我让它写个稍微冷门点的 Swift 宏直接胡言乱语。求求别再刷题库了！", minLikes: 5400, maxLikes: 22000, tag: "#刷榜争议"),
            SocialTemplate(key: "x_200_sub", platform: .x, handle: "@indie_builder", content: "咬牙开了 $200/月 的 Pro 订阅，结果发现 80% 的日常需求拿 \(company) 的轻量模型 + 本地部署就够了，血亏。", minLikes: 3600, maxLikes: 16000, tag: "#订阅刺客"),
            SocialTemplate(key: "x_leather_jacket", platform: .x, handle: "@gpu_rich_club", content: "老黄又穿着那件皮衣上台喊 ‘The more you buy, the more you save’，台下所有 AI CEO 一边鼓掌一边看自己快见底的银行余额 💸", minLikes: 9200, maxLikes: 42000, tag: "#老黄皮衣"),
            SocialTemplate(key: "x_ascend_cann", platform: .cnCommunity, handle: "知乎 · 算子工程师", content: "实测华为昇腾 Ascend 910C 跑万卡 MoE 预训练：CANN 算子适配前期确实掉头发，但跑通后彻底告别老美禁令卡脖子，京杭团队狂喜！", minLikes: 3200, maxLikes: 14500, tag: "#国产算力"),
            SocialTemplate(key: "x_claude_limit", platform: .x, handle: "@ship_fast_dev", content: "写代码写到最关键的重构步骤，弹窗提示‘您已达到 5 小时用量上限，请 3 小时后再试’——我直接原地切到 \(bestModel) API！", minLikes: 7100, maxLikes: 31000, tag: "#限流崩溃"),
            SocialTemplate(key: "x_911_vs_99", platform: .x, handle: "@ai_qa_tester", content: "2026 年了，我测任何新模型的第一句依然是：‘9.11 和 9.9 哪个大？strawberry 里有几个 r？’ 经典永不过时 🍓", minLikes: 4100, maxLikes: 19000, tag: "#草莓测试"),
            SocialTemplate(key: "x_muon_opt", platform: .x, handle: "@ml_papers_daily", content: "刚复现了 Muon 二阶优化器训练 7B 模型，收敛速度比 AdamW 快了一大截！看来今年大家都要卷优化器和过训练了。", minLikes: 2800, maxLikes: 12000, tag: "#Muon优化器"),
            SocialTemplate(key: "x_linkedin_slop", platform: .reddit, handle: "u/tired_of_slop", content: "现在的 LinkedIn 和 X 上 90% 的长文都是‘🚀 深入探讨：为什么 XX 将彻底改变一切’——一眼 AI 味，求模型厂商加个去味按钮。", minLikes: 4400, maxLikes: 18500, tag: "#AI味"),
            SocialTemplate(key: "hn_local_mac", platform: .hackerNews, handle: "m4_max_user", content: "在 128GB 内存的 Mac Studio 上跑 4-bit 量化开源模型，吐字速度 65 tok/s，彻底断网写代码的感觉太爽了。", minLikes: 1900, maxLikes: 8400, tag: "#本地部署"),
            SocialTemplate(key: "gh_gguf_when", platform: .github, handle: "bartowski_fan", content: "模型刚发布 4 分钟，评论区已经整齐划一刷屏：‘GGUF when? EXL2 when? MLX 4bit when?’ 😂", minLikes: 2600, maxLikes: 11200, tag: "#GGUF催更"),
            SocialTemplate(key: "cn_maimai_offer", platform: .cnCommunity, handle: "脉脉 · 算法岗求职", content: "手握 \(company)、字节 Seed 和月之暗面三个算法 Offer，\(company) 股票期权诱人但项目节奏极硬核，求大佬帮选！", minLikes: 1800, maxLikes: 7900, tag: "#Offer比较"),
            SocialTemplate(key: "x_aa_refresh_hype", platform: .x, handle: "@bench_watcher", content: "Artificial Analysis 每次换新题库都像照妖镜，昨天还吹自己是全宇宙第一的模型，换完题库直接现出原形 💀", minLikes: 5100, maxLikes: 23000, tag: "#AA榜单"),
            SocialTemplate(key: "x_world_model_debate", platform: .x, handle: "@yann_debate_club", content: "自回归派和世界模型派又在 X 上吵了 200 层楼，最后发现两派都在悄悄买更多 GPU 和招更多研究员。", minLikes: 3900, maxLikes: 17000, tag: "#路线之争"),
            SocialTemplate(key: "rd_overtrain_small", platform: .reddit, handle: "u/chinchilla_rebel", content: "事实证明 Chinchilla 法则早就过时了！拿 2.5x Token 极限过训练出来的 7B/32B 模型，实战吊打两年前的 175B 巨无霸。", minLikes: 2700, maxLikes: 11800, tag: "#过训练"),
            SocialTemplate(key: "x_ipo_rumor", platform: .x, handle: "@tech_ipo_tracker", content: "华尔街投行已经在打听 \(company) 的上市时间表了，据说路演 PPT 里全是 AA 榜单截图和自研算力中心航拍图 📈", minLikes: 3500, maxLikes: 16500, tag: "#IPO传闻"),

            // --- Real-World Commercial, Pricing, B2B, SLA & Developer Culture Posts (+55条) ---
            SocialTemplate(key: "x_sub_switch_plus", platform: .x, handle: "@saas_minimalist", content: "刚刚退订了三家竞品会员，只留了 \(company) 的订阅——同样干活，\(bestModel) 响应快还不动不动弹 5 小时限流，省心！", minLikes: 3800, maxLikes: 17500, tag: "#会员真香"),
            SocialTemplate(key: "x_free_tier_hero", platform: .x, handle: "@cs_undergrad", content: "作为穷学生必须夸一句：\(company) 免费档给的额度居然够我写完整个毕业设计的代码调试，以后上班一定买 Pro 报恩 🙏", minLikes: 5600, maxLikes: 26000, tag: "#学生党福音"),
            SocialTemplate(key: "x_pro_whale", platform: .x, handle: "@quant_alpha_dev", content: "有人吐槽 $200/月 的 Pro 会员太贵？笑死，\(bestModel) 帮我一天跑完过去团队两周的回测脚本，这性价比简直白送！", minLikes: 3200, maxLikes: 15200, tag: "#Pro会员"),
            SocialTemplate(key: "x_api_bill_shock", platform: .x, handle: "@weekend_indie", content: "救命！忘了给 Agent 循环加最大步数限制，一觉睡醒看到 API 账单烧掉 400 美元，还好 \(company) 的单价不算离谱 😅", minLikes: 6400, maxLikes: 29500, tag: "#API账单"),
            SocialTemplate(key: "x_cursor_default", platform: .x, handle: "@fullstack_zen", content: "刚发现身边 80% 的工程师已经把 IDE 默认补全模型从 \(topCompetitor) 切到了 \(bestModel)，生态切换往往就在一个月内完成。", minLikes: 4500, maxLikes: 20500, tag: "#开发者迁移"),
            SocialTemplate(key: "x_enterprise_rfp", platform: .x, handle: "@f500_cio_notes", content: "我们公司今天结束了年度 AI 供应商招标：\(company) 在私有云零留存、安全审计和总拥有成本三项全拿第一，直接签单！", minLikes: 2900, maxLikes: 13200, tag: "#企业采购"),
            SocialTemplate(key: "x_status_page_meme", platform: .x, handle: "@devops_sarcasm", content: "当某家大厂模型宕机时，全球程序员统一动作：1. 刷新 Status Page 2. 上 X 确认不是自家网断了 3. 切到 \(company) API 继续干活 😂", minLikes: 7800, maxLikes: 36000, tag: "#宕机日常"),
            SocialTemplate(key: "x_ceo_subtweet", platform: .x, handle: "@sv_drama_alert", content: "吃瓜！\(topCompetitor) 联创凌晨发了一条谜语推文“有些公司只靠营销炒作”，评论区秒回：先把你们的延迟降到 \(company) 水平再说 🍿", minLikes: 5900, maxLikes: 27000, tag: "#硅谷吃瓜"),
            SocialTemplate(key: "x_voice_demo_viral", platform: .x, handle: "@tech_creator_yt", content: "拿 \(company) 的实时语音模式跟它吵了一架，它甚至会叹气和抢话，我妈在旁边以为我在跟真人打电话 🤯", minLikes: 8200, maxLikes: 39000, tag: "#实时语音"),
            SocialTemplate(key: "x_openrouter_top1", platform: .x, handle: "@openrouter_stats", content: "本周全球聚合路由调用榜新鲜出炉：\(bestModel) 单周处理 Token 突破 2.4 万亿，首次登顶编程分类第一！🔥", minLikes: 4700, maxLikes: 21500, tag: "#Token霸榜"),
            SocialTemplate(key: "x_computer_use_pizza", platform: .x, handle: "@agent_tester", content: "让 \(company) 的桌面操控 Agent 帮我比价点外卖，它真的自己打开浏览器凑满减券下了单，顺便帮我清了 300 封垃圾邮件！", minLikes: 6100, maxLikes: 28000, tag: "#ComputerUse"),
            SocialTemplate(key: "x_sysprompt_leak", platform: .x, handle: "@prompt_sleuth", content: "才上线两小时就有人把竞品的 System Prompt 掏出来了，足足 12 页免责声明；反观 \(bestModel) 干净利落得多。", minLikes: 3400, maxLikes: 15600, tag: "#提示词考古"),
            SocialTemplate(key: "x_wallst_arr", platform: .x, handle: "@saas_multiples", content: "听说 \(company) 的年化经常性收入 (ARR) 增速已经跑赢同期所有 SaaS 传奇，B 端大单加 C 端订阅双轮驱动太稳了 📈", minLikes: 4200, maxLikes: 19200, tag: "#ARR增长"),
            SocialTemplate(key: "x_multimodal_pdf", platform: .x, handle: "@legal_tech_ai", content: "把一份 180 页扫描版并购合同直接拖进 \(bestModel)，三秒找出第 142 页隐藏的对赌条款陷阱，律所合伙人直接签了团队版！", minLikes: 3600, maxLikes: 16800, tag: "#多模态实战"),
            SocialTemplate(key: "x_tokenizer_cn", platform: .x, handle: "@cjk_nlp_dev", content: "必须给 \(company) 的词表点赞：同样一段中文技术文档，\(bestModel) 消耗的 Token 数比 \(topCompetitor) 少了近 30%，变相打七折！", minLikes: 5100, maxLikes: 23500, tag: "#中文优化"),
            SocialTemplate(key: "x_weekend_ship", platform: .x, handle: "@indie_maker_jp", content: "周五晚上立项，全程靠 \(company) API + Coding IDE，周日晚上 App 已经通过审核上架收费了——一人公司的黄金时代！", minLikes: 4900, maxLikes: 22400, tag: "#一人公司"),
            SocialTemplate(key: "rd_api_vs_local", platform: .reddit, handle: "u/selfhost_realist", content: "算了一笔电费和显卡折旧账：\(company) 把 API 单价卷到这个份上，我机箱里四张二手卡的电费都快比调 API 贵了 🤔", minLikes: 2800, maxLikes: 12400, tag: "#本地vs云端"),
            SocialTemplate(key: "rd_sillytavern_rp", platform: .reddit, handle: "u/rp_connoisseur", content: "r/LocalLLaMA 实测报告：\(bestModel) 的文风居然没有那种油腻的“不仅如此，更深层次地”，写长篇科幻小说逻辑稳得一批！", minLikes: 3100, maxLikes: 14200, tag: "#文风评测"),
            SocialTemplate(key: "rd_lora_finetune", platform: .reddit, handle: "u/unsloth_user", content: "用单张 24GB 显存显卡给 \(company) 的开源权重挂了个 LoRA 微调，跑医疗问答直接超了闭源老旗舰，开源生态永远充满惊喜！", minLikes: 2200, maxLikes: 9800, tag: "#LoRA微调"),
            SocialTemplate(key: "rd_sub_cancel_thread", platform: .reddit, handle: "u/frugal_ai_user", content: "大家现在每月在 AI 订阅上花多少钱？我之前 Plus + Pro + IDE 一个月干掉 $260，现在全整合到 \(company) 省了一大半。", minLikes: 3700, maxLikes: 16500, tag: "#订阅账单"),
            SocialTemplate(key: "rd_quant_perplexity", platform: .reddit, handle: "u/imatrix_geek", content: "刚跑完 imatrix Q4_K_M 困惑度测试，\(bestModel) 的权重分布非常抗量化，估计预训练阶段加了专门的量化感知优化。", minLikes: 1600, maxLikes: 7200, tag: "#困惑度测试"),
            SocialTemplate(key: "rd_thinking_budget", platform: .reddit, handle: "u/cot_watcher", content: "笑死，问了 \(bestModel) 一个简单脑筋急转弯，它居然认真思考了 1200 个推理 Token 最后自信给出正确答案，像极了考场上的学霸。", minLikes: 4200, maxLikes: 19000, tag: "#思考链趣事"),
            SocialTemplate(key: "rd_apple_rumor", platform: .reddit, handle: "u/cupertino_leak", content: "供应链小道消息：消费电子大厂正在秘密测试把 \(company) 的云端模型接入下一代系统级语音助手，就看隐私协议怎么签了 👀", minLikes: 5300, maxLikes: 24500, tag: "#行业传闻"),
            SocialTemplate(key: "rd_context_needle", platform: .reddit, handle: "u/needle_haystack", content: "把整个 40 万行开源项目塞进 \(bestModel) 找一个跨 17 个文件的内存泄漏，它居然一把定位到根因，彻底服气。", minLikes: 2900, maxLikes: 13100, tag: "#代码检索"),
            SocialTemplate(key: "rd_price_anchor", platform: .reddit, handle: "u/token_counter", content: "记住今天这个历史时刻：三年前同等智力的 API 每百万 Token 要卖 $60，现在被 \(company) 和开源社区联手打到了白菜价。", minLikes: 3500, maxLikes: 15800, tag: "#算力平权"),
            SocialTemplate(key: "hn_b2b_lockin", platform: .hackerNews, handle: "enterprise_arch", content: "大企业采购模型最看重的从来不是社交媒体热度，而是三个词：SLA 99.95%、零数据留存、以及透明可预测的年度合同价。", minLikes: 2100, maxLikes: 8900, tag: "#企业架构"),
            SocialTemplate(key: "hn_unit_economics", platform: .hackerNews, handle: "margin_analyst", content: "仔细算过 \(company) 的单位经济模型：只要把推理栈和 Prefix Caching 做到极致，哪怕打价格战依然能维持 65%+ 的健康毛利。", minLikes: 1950, maxLikes: 8400, tag: "#单位经济"),
            SocialTemplate(key: "hn_wrapper_death", platform: .hackerNews, handle: "yc_alumni_21", content: "每次 \(company) 在研发中心上线一个官方原生产品（IDE / Deep Research），硅谷就会有 30 家薄套壳创业公司连夜转型。", minLikes: 3400, maxLikes: 14800, tag: "#套壳危机"),
            SocialTemplate(key: "hn_sdk_ergonomics", platform: .hackerNews, handle: "rust_backend", content: "终于有一家 AI 厂商把 API 协议完全兼容 OpenAI SDK 格式并且文档零废话了！切到 \(company) 只改了一行 Base URL 和 Key。", minLikes: 2700, maxLikes: 11900, tag: "#开发体验"),
            SocialTemplate(key: "hn_sub_pricing", platform: .hackerNews, handle: "pricing_nerd", content: "消费级 $20/月 订阅其实是算力补贴模型：轻度用户补贴重度 Agent 用户；而 $200 Pro 档才是真正把重度用户定价权拿回来的妙招。", minLikes: 2400, maxLikes: 10500, tag: "#定价策略"),
            SocialTemplate(key: "hn_post_training_moat", platform: .hackerNews, handle: "rl_engineer", content: "预训练的配方在论文里早就半公开了，真正让 \(company) 和 \(topCompetitor) 拉开差距的是高质量 SFT 专家数据与 RL 环境沙盒。", minLikes: 2250, maxLikes: 9600, tag: "#后训练壁垒"),
            SocialTemplate(key: "hn_energy_reality", platform: .hackerNews, handle: "power_grid_ph", content: "硅谷软件工程师第一次不得不去研究高压变电站、液冷 CDU 和小型核电审批，这大概是本世纪最魔幻的跨界。", minLikes: 2600, maxLikes: 11200, tag: "#硬核基建"),
            SocialTemplate(key: "hn_api_caching", platform: .hackerNews, handle: "latency_obsessed", content: "开启 Prompt Caching 之后，我们把 80K 长度的业务文档缓存进 \(company) 推理节点，P95 延迟从 4.2 秒直接掉到 380 毫秒！", minLikes: 1850, maxLikes: 7900, tag: "#延迟优化"),
            SocialTemplate(key: "hn_open_vs_closed_26", platform: .hackerNews, handle: "pragmatic_cto", content: "我们的生产环境策略很务实：核心涉密业务本地跑开源权重，高难复杂规划走 \(company) 旗舰商业 API，两手都要硬。", minLikes: 2050, maxLikes: 8800, tag: "#混合架构"),
            SocialTemplate(key: "gh_batch_api", platform: .github, handle: "issue #10421", content: "强烈建议 \(company) 推出异步 Batch API 50% 折扣档！夜间跑百万级离线数据清洗任务对实时性没要求，还能帮你们填满夜间闲置显卡。", minLikes: 1450, maxLikes: 6200, tag: "#BatchAPI"),
            SocialTemplate(key: "gh_function_call", platform: .github, handle: "pr #10884", content: "实测 \(bestModel) 的并行 Function Calling 与 JSON Schema 严格模式 1000 次调用零格式错误，生产环境终于敢全量上了！", minLikes: 1900, maxLikes: 8300, tag: "#工具调用"),
            SocialTemplate(key: "gh_ollama_pull", platform: .github, handle: "discussion #3319", content: "一行 `ollama run` 直接在笔记本跑起 \(company) 最新开源版，星标一小时涨了 5000，这才是真正的开发者影响力！", minLikes: 2800, maxLikes: 12600, tag: "#Ollama"),
            SocialTemplate(key: "gh_rate_limit_header", platform: .github, handle: "issue #11205", content: "赞一个细节：\(company) API 响应头清晰返回了 `x-ratelimit-remaining-tokens` 和动态退避时间，写高并发客户端爽多了。", minLikes: 920, maxLikes: 4100, tag: "#工程口碑"),
            SocialTemplate(key: "gh_agent_eval", platform: .github, handle: "pr #12040", content: "开源了基于 \(bestModel) 的全自动端到端测试 Agent，把我们整个前端仓库 400 个 E2E 用例全自动维护起来了！", minLikes: 2300, maxLikes: 10100, tag: "#开源Agent"),
            SocialTemplate(key: "gh_sglang_radix", platform: .github, handle: "pr #12490", content: "SGLang RadixAttention 现已完整适配 \(company) 新架构，多轮对话 KV 复用命中率高达 91%！", minLikes: 1750, maxLikes: 7600, tag: "#SGLang"),
            SocialTemplate(key: "cn_zhihu_sub_worth", platform: .cnCommunity, handle: "知乎 · 独立开发者老王", content: "实测对比了市面 6 家 AI 会员：如果只买一个主力订阅，\(company) 的综合智商 + Coding 稳定度 + API 价格确实是最均衡的。", minLikes: 4600, maxLikes: 21000, tag: "#会员测评"),
            SocialTemplate(key: "cn_maimai_b2b_bonus", platform: .cnCommunity, handle: "脉脉 · \(company)商业化同学", content: "刚签下一家顶级大厂的年度模型授权大单，销售和解决方案团队全员发了超额季度奖，听说下个月还要扩招 Infra 保 SLA！🎉", minLikes: 5400, maxLikes: 25000, tag: "#大单喜报"),
            SocialTemplate(key: "cn_zhihu_price_war", platform: .cnCommunity, handle: "知乎 · 商业洞察", content: "很多人看不懂大模型为什么敢打价格战：其实底层推理栈每升一级、加上自研 ASIC 和 MLA 压缩，成本能降一个数量级，卷死的是没做工程优化的对手。", minLikes: 5200, maxLikes: 23800, tag: "#商业本质"),
            SocialTemplate(key: "cn_maimai_gpu_rich", platform: .cnCommunity, handle: "脉脉 · 某AI博士", content: "刚从传统大厂跳槽到 \(company)，第一天入职最震撼的不是零食水果，而是老板直接批了 64 张旗舰卡让我随便跑消融实验 😭🔥", minLikes: 6800, maxLikes: 31000, tag: "#算力自由"),
            SocialTemplate(key: "cn_zhihu_vibe_real", platform: .cnCommunity, handle: "知乎 · 十年架构师", content: "客观说，用 \(bestModel) 写 CRUD 和单测效率至少提升 3 倍，但真正复杂的分布式事务和系统边界还是得人类架构师把关。", minLikes: 3900, maxLikes: 17800, tag: "#AI编程实录"),
            SocialTemplate(key: "cn_maimai_ipo_wait", platform: .cnCommunity, handle: "脉脉 · 匿名吃瓜群众", content: "听说 \(company) 内部已经开始做上市前财务审计了？前两年降薪去拿早期期权那批老哥怕是要彻底起飞了 🛫", minLikes: 4900, maxLikes: 22500, tag: "#IPO传闻"),
            SocialTemplate(key: "cn_zhihu_apple_collab", platform: .cnCommunity, handle: "知乎 · 消费电子观察", content: "如果手机和电脑大厂选择接入第三方独立模型实验室，说明垂直大模型正在变成像芯片和屏幕一样的新一代核心供应链！", minLikes: 4100, maxLikes: 18600, tag: "#AI供应链"),
            SocialTemplate(key: "cn_maimai_rival_copy", platform: .cnCommunity, handle: "脉脉 · 大厂产品经理", content: "绷不住了，\(company) 昨天刚发完新功能和新定价，今天早会我们老板就把他们的官网截图贴 PPT 第一页说‘月底前必须像素级对齐’ 😂", minLikes: 7200, maxLikes: 33000, tag: "#大厂内卷"),
            SocialTemplate(key: "cn_zhihu_safety_trust", platform: .cnCommunity, handle: "知乎 · 金融科技总监", content: "为什么银行和药企宁可多花 30% 预算也选 \(company)？因为人家红队报告透明、合规对齐拉满，出事不用 CTO 坐牢啊。", minLikes: 3300, maxLikes: 15200, tag: "#B端信任"),
            SocialTemplate(key: "cn_maimai_oncall", platform: .cnCommunity, handle: "脉脉 · 推理运维值班", content: "每次发爆款新模型或者签了大客户，我们 SRE 团队就得抱紧咖啡盯 SLA 大屏——好在公司刚升级了 PD 分离集群，今晚稳如老狗！☕️", minLikes: 3600, maxLikes: 16400, tag: "#SRE日常"),
            SocialTemplate(key: "cn_zhihu_student_ai", platform: .cnCommunity, handle: "知乎 · 科研狗日记", content: "用 \(company) 的深度研究引擎帮我梳理了 80 篇英文顶会论文的实验对比表格，以前要熬三个通宵，现在喝杯奶茶的功夫搞定。", minLikes: 4400, maxLikes: 20200, tag: "#科研效率"),
            SocialTemplate(key: "cn_xhs_ai_creative", platform: .xiaohongshu, handle: "小红书 · 独立设计师", content: "姐妹们救命！用 \(company) 出的多模态生图加视频工作室做品牌视觉方案，甲方一稿过还夸高级，订阅费一天就回本啦 ✨", minLikes: 5800, maxLikes: 26500, tag: "#AI设计变现"),
            SocialTemplate(key: "cn_v2ex_api_route", platform: .cnCommunity, handle: "V2EX · 独立站长", content: "把网站后台翻译、摘要和客服全切到 \(company) 的高性价比 API 档位后，月成本从 $1,800 直接降到 $240，延迟还低了一半！", minLikes: 2900, maxLikes: 13400, tag: "#独立开发"),
            SocialTemplate(key: "x_robotics_future", platform: .x, handle: "@embodied_today", content: "看了一眼最新机器人工厂实拍视频，机械手接入 \(company) 的策略模型后自己学会了整理打结的数据线，寒毛都竖起来了 🤖", minLikes: 5500, maxLikes: 25500, tag: "#具身突破"),
            SocialTemplate(key: "x_synthetic_scale", platform: .x, handle: "@scaling_frontier", content: "今年最震撼的结论：结合形式化验证器的合成数据飞轮根本没撞墙，\(company) 下一代模型怕是要直接掀桌子！", minLikes: 4300, maxLikes: 19600, tag: "#合成数据飞轮")
        ]
    }

    // MARK: - B站 · 评测区 (+24)
    private static func bilibiliTemplates(company: String, bestModel: String, topCompetitor: String, harnessLevel: Int) -> [SocialTemplate] {
        [
            SocialTemplate(
                key: "bili_aa_pareto_video",
                platform: .bilibili,
                handle: "极客湾 · 算力实测",
                content: "【深度横评】把全球 22 家实验室、50+ 款模型全塞进 Artificial Analysis 价格-智力帕累托图！\(bestModel) 这根曲线直接把老旗舰踩进土里，建议三连收藏！",
                minLikes: 18500, maxLikes: 68000, tag: "#AA榜单",
                replies: [
                    "热评：来了来了，极客湾一发大模型横评就知道今晚不用睡了🔥",
                    "代码打工人：空降 08:42 看帕累托前沿，\(company) 这性价比太离谱了",
                    "UP主回复：完整 JSON 测速脚本已放简介 GitHub，欢迎各位复现打脸！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "bili_mercury_1000tps",
                platform: .bilibili,
                handle: "影视飓风 · AI实验室",
                content: "实拍 1000 tok/s 到底有多离谱？我们把 Inception Labs Mercury 扩散语言模型和传统自回归模型同屏对比，还没眨眼 800 行代码就显影完了！",
                minLikes: 21000, maxLikes: 79000, tag: "#扩散模型",
                replies: [
                    "弹幕护体：这哪是打字机，这是直接拿拍立得把代码冲印出来了🤯",
                    "前端老哥：快得我都来不及趁 AI 生成的时候摸鱼刷手机了，差评（狗头）",
                    "炼丹学徒：扩散模型并行出词爽归爽，长逻辑数学还是得看 \(bestModel) 这种推理链"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "bili_ttft_redblack",
                platform: .bilibili,
                handle: "秋芝2046",
                content: "2026 大模型首字延迟 TTFT 红黑榜！同样问一句话，快的 0.28 秒直接开喷，慢的推理模型转圈思考 42 秒还在反思人生😂",
                minLikes: 9400, maxLikes: 36000, tag: "#AA榜单",
                replies: [
                    "语音助手开发者：做实时口语陪练，TTFT 超过 0.8 秒用户就以为掉线了",
                    "夜猫子程序员：\(company) 这波 Prefix Caching 确实稳，连续追问几乎零等待",
                    "吐槽君：某推理模型想了 3 分钟最后回我一句「你好，请问有什么可以帮您」💀"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "bili_mini_beats_old_flagship",
                platform: .bilibili,
                handle: "程序员鱼皮",
                content: "太魔幻了！我拿今年的 Mini / Flash 轻量模型去盲测 18 个月前卖 $60/1M 的顶级旗舰，结果全栈建站+改 Bug 居然反杀 7:3！",
                minLikes: 12000, maxLikes: 45000, tag: "#价格战",
                replies: [
                    "独立站长：去年花钱买的大额 Token 充值卡直接贬值 90%，血泪教训😭",
                    "架构师：这就是 AA 帕累托前沿的恐怖之处，小模型蒸馏+过训练太卷了",
                    "学生党：现在拿 Gemini Flash 和 \(company) 轻量档写毕业项目几乎等于免费！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "bili_blind_test_fail",
                platform: .bilibili,
                handle: "硬核评测阿伟",
                content: "【盲测打假】花 3 天自己出了 50 道全新私有编程题测 12 家网红模型：有两家 AA 纸面刷得飞高的模型现场全翻车，倒是 \(bestModel) 和 Claude 4 稳得一批！",
                minLikes: 15600, maxLikes: 54000, tag: "#盲测翻车",
                replies: [
                    "吃瓜群众：快把翻车那两家的名字打在公屏上，我这就去退订🍿",
                    "NLP 研究生：经典训练集污染实锤了，一换私有题库立刻原形毕露",
                    "UP主回复：评测原则是不拉踩，大家看 14:20 控制台报错录像自己品！"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "bili_cn_labs_royale",
                platform: .bilibili,
                handle: "同济子豪兄",
                content: "国产大模型大乱斗！DeepSeek R1/V4、Qwen3、Kimi K2、百度文心 X1、腾讯混元 T1、阶跃 Step-3、零一 Yi-2 同台竞技，谁才是中文编程与长文之王？",
                minLikes: 14200, maxLikes: 52000, tag: "#国产大模型",
                replies: [
                    "熬夜党：Qwen3 每次都是半夜三点突袭发权重，搞得评测 UP 主集体掉头发",
                    "文字工作者：Kimi K2 和文心 X1 写中文长文确实顺，混元 T1 速度也卷起来了",
                    "全栈大佬：再加上 \(company) 的 \(bestModel)，今年开发者简直幸福到选择困难！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "bili_nemotron_phi_nova",
                platform: .bilibili,
                handle: "跟李沐学AI",
                content: "很多人只盯着那几家明星实验室，其实 NVIDIA Nemotron、Microsoft Phi-4/MAI、AWS Nova 和 Cohere Command A 已经在企业圈悄悄铺满了！一期讲透四家技术路线。",
                minLikes: 11800, maxLikes: 42000, tag: "#技术科普",
                replies: [
                    "课代表：省流——老黄靠合成数据喂 Nemotron，微软卷端侧小钢炮 Phi，AWS 靠 Nova 打企业低价，Cohere 死磕 RAG",
                    "老粉打卡：沐神级精读！每次看这种产业链分析比看八卦爽十倍",
                    "企业 CTO：AWS Nova 在 Bedrock 上便宜到离谱，跑离线文档抽取真香"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "bili_reasoning_overthink",
                platform: .bilibili,
                handle: "毕导THU · AI特辑",
                content: "我问了几个顶级推理模型「我洗车厂离家 50 米，我该开车去还是走路去」，结果 o3 和 DeepSeek R1 狂想 1800 字讨论碳排放和油价，差点忘了车得开过去洗😂",
                minLikes: 28000, maxLikes: 95000, tag: "#推理翻车",
                replies: [
                    "笑死我了：模型想了三分钟：步行省油环保！车主：那我扛着车去洗吗🤣",
                    "实测党：刚拿 \(bestModel) 测了一下，它思考了 4 秒就反问我车是不是自己会瞬移",
                    "哲学系学生：人类过度思考和 AI 思考链过长，本质上都是算力溢出"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "bili_apple_afm_test",
                platform: .bilibili,
                handle: "科技美学 · AI频道",
                content: "实测 Apple AFM 端侧模型 + 私有云计算 PCC：离线总结邮件和修图丝滑得像原生功能，但真写复杂代码和长文推理还得切回 \(bestModel) 或 Claude 4。",
                minLikes: 13500, maxLikes: 47000, tag: "#AppleAFM",
                replies: [
                    "果粉实话：端侧隐私确实没得黑，就是 Siri 啥时候能彻底告别「已为您在网页搜索」",
                    "iOS 开发者：苹果最聪明的是把轻任务放 NPU，重任务外包给头部云模型",
                    "数码区老哥：\(company) 要是能拿下苹果云端接入合作，估值直接原地起飞🛫"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "bili_trash_gpu_local",
                platform: .bilibili,
                handle: "图拉丁垃圾佬AI版",
                content: "花 3500 块拼了一台 4 卡魔改洋垃圾主机，强行本地跑 Qwen3 和 Llama 4 量化版！开机瞬间全宿舍电表转成电风扇，但白嫖开源的快乐谁懂啊！",
                minLikes: 16800, maxLikes: 61000, tag: "#开源",
                replies: [
                    "宿管阿姨：302 寝室是不是私自接电磁炉了，功率干到 1400W 了⚡",
                    "硬件党：老哥这散热风道比我当年挖矿还硬核，建议冬天不开暖气",
                    "API 党：算上电费和显卡贬值，感觉不如直接充 \(company) API 划算哈哈"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "bili_ma_consolidation_doc",
                platform: .bilibili,
                handle: "小Lin说 · 科技金融",
                content: "【深度拆解】为什么今年 AI 行业疯狂爆发百亿级 M&A 并购和反向人才收购？算完一次预训练的账单，你就明白中小模型厂根本熬不过淘汰赛！",
                minLikes: 24000, maxLikes: 88000, tag: "#M&A",
                replies: [
                    "金融狗：听小 Lin 讲科技财报太上头了，买不到算力又融不到资只能卖身大厂",
                    "吃瓜路人：最惨的是小厂普通员工，核心创始人拿现金套现，剩下的期权直接归零💀",
                    "投资人视角：能独立走通 ARR 闭环的只有 \(company) 和 \(topCompetitor) 这几家了"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "bili_esop_explained",
                platform: .bilibili,
                handle: "硬核半佛仙人",
                content: "魔幻现实：AI 独角兽动辄给你画几百万 ESOP 期权大饼，但融资五轮稀释完加回购限制，最后到手够不够买辆代步车？一期讲清期权池套路！",
                minLikes: 19500, maxLikes: 72000, tag: "#内推",
                replies: [
                    "大厂 HR：半佛你别说了，我司刚发出去的 Offer 候选人已经在问稀释条款了😂",
                    "前独角兽员工：血泪忠告！看期权先问清当前估值、行权价和有没有老股回购窗口",
                    "理性讨论：如果是 \(company) 这种 AA 排名前列的明星厂，早期 ESOP 还是真香的"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "bili_vibe_coding_24h",
                platform: .bilibili,
                handle: "独立开发老K",
                content: "挑战 24 小时一行代码不手写！全程只用 \(bestModel) + Agent Harness (Lv.\(harnessLevel)) 从零搓出一款 iOS 记账 App 并提交审核，过程太抓马了！",
                minLikes: 14800, maxLikes: 53000, tag: "#VibeCoding",
                replies: [
                    "前排围观：第 6 小时 AI 把整个 SwiftUI 导航栈全重构崩了那段我笑出眼泪",
                    "产品经理：完了，以后我提需求程序员不会直接让我自己 Vibe Coding 吧",
                    "iOS 工程师：Harness 等级高了以后自动跑单测+修报错确实猛，省了一半加班"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "bili_gpt5_claude4_gemini25",
                platform: .bilibili,
                handle: "模型打榜侠",
                content: "巅峰四强宿命对决！GPT-5、Claude 4、Gemini 2.5 Pro、\(bestModel) 同测 10 万行真实开源仓库修 Bug，谁写出的代码最像十年资深架构师？",
                minLikes: 17200, maxLikes: 64000, tag: "#AA榜单",
                replies: [
                    "代码洁癖：Claude 4 的代码审美依旧顶级，\(bestModel) 速度和性价比太能打了",
                    "长上下文党：Gemini 2.5 直接把整个仓库连日志一把塞进去，省得配 RAG 了",
                    "吃瓜：GPT-5 思考完改了 3 行精准命中死锁，就是 API 账单让我心绞痛💸"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "bili_antitrust_hearing",
                platform: .bilibili,
                handle: "差评君",
                content: "巨头吞并 AI 独角兽终于引爆反垄断调查！监管听证会上议员直接拷问算力垄断和排他协议，这波对独立实验室反而是超级利好？",
                minLikes: 13100, maxLikes: 48000, tag: "#M&A",
                replies: [
                    "法律系路人：以前叫收购，现在巨头全改叫「技术授权 + 雇佣团队」，监管直接看穿了",
                    "行业观察：巨头被捆住手脚，像 \(company) 这种独立前沿实验室才有出头之日",
                    "吃瓜：听证会直播间里全是华尔街交易员盯着做空按钮👀"
                ],
                sentiment: "吃瓜"
            ),
            SocialTemplate(
                key: "bili_safety_ethics_audit",
                platform: .bilibili,
                handle: "AI安全观察室",
                content: "某大厂模型被曝出未经红队审计抢跑上线，引爆全网 AI 安全伦理调查！实测越狱 5 分钟就吐出危险脚本，安全护栏真不是摆设！",
                minLikes: 8900, maxLikes: 34000, tag: "#安全",
                replies: [
                    "红队工程师：为了抢两周发布会跳过安全压测，最后赔的罚款够训三代模型了",
                    "金融从业者：我们银行招标第一条就是看红队报告，翻车的厂直接拉黑三年",
                    "开发者：希望安全对齐别变成「一问 kill 进程就拒绝」的智障护栏就行🙏"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "bili_stepfun_yi_multimodal",
                platform: .bilibili,
                handle: "多模态玩家小宇",
                content: "被严重低估的宝藏！实测阶跃星辰 Step 多模态理解 + 零一万物 Yi-Lightning 极速推理，一个识图准到离谱，一个快到像本地缓存！",
                minLikes: 7600, maxLikes: 29000, tag: "#国产大模型",
                replies: [
                    "设计师：阶跃看 UI 截图找像素对齐问题的能力真的把我惊到了",
                    "出海开发：Yi 的英文和多语种性价比一直很顶，做跨境客服省大钱",
                    "全都要党：我路由里挂了 5 家模型，重逻辑走 \(bestModel)，识图走 Step，稳！"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "bili_grok_unhinged",
                platform: .bilibili,
                handle: "硅谷吃瓜大队长",
                content: "笑不活了！把 Grok、\(bestModel) 和 \(topCompetitor) 丢进同一个辩论直播间互喷，Grok 疯狂玩梗嘴毒到像贴吧十年老哥，评论区笑到缺氧！",
                minLikes: 22500, maxLikes: 81000, tag: "#吃瓜",
                replies: [
                    "热评第一：建议以后 Artificial Analysis 加一个「阴阳怪气指数」赛道😂",
                    "观众：\(bestModel) 还在认真列 123 点逻辑反驳，Grok 已经开始人身攻击了",
                    "UP主回复：下一期安排 8 个模型玩狼人杀，已经剪完一半了，记得点关注！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "bili_cohere_rag_enterprise",
                platform: .bilibili,
                handle: "企业级架构师老陈",
                content: "为什么很多跨国银行和制造企业悄悄用上了 Cohere Command A 和 \(company) 私有化方案？一期讲透企业级 RAG 引文溯源到底有多重要！",
                minLikes: 6400, maxLikes: 24500, tag: "#企业合作",
                replies: [
                    "B端售前：老板根本不关心模型会不会写诗，只关心合同条款能不能精准标出处",
                    "数据工程师：Cohere 的 Rerank + Command A 配上 \(bestModel) 做路由，幻觉率掉到 1% 以下",
                    "收藏吃灰党：已收藏，等哪天老板让我搭公司知识库就拿出来抄作业👍"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "bili_ernie_hunyuan_free",
                platform: .bilibili,
                handle: "大耳朵TV · 科技频道",
                content: "百度文心 ERNIE X1 和腾讯混元 T1 卷到全员免费+开源了！普通打工人现在根本不用花冤枉钱买山寨套壳会员，5 分钟教你白嫖全套顶配 AI！",
                minLikes: 15100, maxLikes: 56000, tag: "#价格战",
                replies: [
                    "省钱达人：那些在朋友圈卖 199 块套壳 AI 会员的微商这下彻底失业了👏",
                    "微信重度用户：混元接进微信搜一搜和公众号总结之后，我妈都会用 AI 了",
                    "重度程序员：日常查资料白嫖免费档，核心写代码我还是老老实实买 \(company) Pro"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "bili_sub_tier_guide",
                platform: .bilibili,
                handle: "效率软件测评君",
                content: "2026 AI 订阅防坑指南！$20 Plus、$200 Pro 和按量 API 到底怎么买最省钱？算完这笔账我当场退掉了三个吃灰会员！",
                minLikes: 13800, maxLikes: 49000, tag: "#订阅",
                replies: [
                    "月光程序员：每个月自动扣费 4 个 AI 会员，结果 90% 的活都是 \(bestModel) 干的",
                    "省流大师：轻度用户免费+单买一个 Plus，重度编码直接上 API + 开源客户端",
                    "富哥发言：$200 会员只要每个月帮我少加两次班，时薪早就回本十倍了"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "bili_hardware_unified_ram",
                platform: .bilibili,
                handle: "硬件茶谈",
                content: "为什么 2026 年买电脑显存和统一内存比 CPU 还重要？实测 128GB vs 512GB 机器本地跑 DeepSeek R1 和 Llama 4，带宽瓶颈一目了然！",
                minLikes: 16200, maxLikes: 59000, tag: "#开源",
                replies: [
                    "果粉泪目：苹果内存卖得比黄金还贵，结果被本地大模型硬生生卖成了性价比神器😂",
                    "学生党：看完了，结论是我继续老老实实调 \(company) 的云端 API 吧",
                    "硬核极客：MLA 压缩救了大命，同样显存现在能塞进两倍长度的上下文了"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "bili_deepseek_v4_teardown",
                platform: .bilibili,
                handle: "卡卡的炼丹房",
                content: "连夜拆解 DeepSeek V4 论文里的底层架构黑科技：FP4 原生训练 + 细粒度 MoE 路由 + 极致通信重叠，难怪 API 价格能卷到这个份上！",
                minLikes: 18900, maxLikes: 67000, tag: "#开源",
                replies: [
                    "Infra 老哥：别人靠堆十万张卡，他们靠手写底层算子把每张卡榨出火星子🔥",
                    "吃瓜网友：华尔街芯片分析师昨晚又被一份免费开源论文吓得连夜加班",
                    "研究员：听说 \(company) 的新架构也在卷同款稀疏路由，这波双向奔赴了"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "bili_agent_game_npc",
                platform: .bilibili,
                handle: "老戴在此 · AI游戏测评",
                content: "把 \(bestModel) 和 Mercury 极速扩散模型接进开放世界 RPG 当 NPC，我跟酒馆老板聊了半小时人生，他居然背着我偷偷联合铁匠把村长弹劾了🤣",
                minLikes: 23400, maxLikes: 84000, tag: "#AI应用",
                replies: [
                    "玩家狂喜：以后玩老滚 6 再也不用听 NPC 复读「膝盖中了一箭」了！",
                    "游戏策划：前提是推理单价够便宜，不然一个话痨玩家一天能把工作室聊破产💸",
                    "延迟党：这种实时对话必须靠 TTFT < 0.4s 的极速模型，思考 10 秒直接出戏"
                ],
                sentiment: "爆火"
            )
        ]
    }

    // MARK: - 小红书 · AI圈 (+24)
    private static func xiaohongshuTemplates(company: String, bestModel: String, topCompetitor: String, harnessLevel: Int) -> [SocialTemplate] {
        [
            SocialTemplate(
                key: "xhs_sub_avoid_pitfall",
                platform: .xiaohongshu,
                handle: "小红书 · AI避坑指南",
                content: "救命！别再乱买 $200/月 的 AI 顶配会员了姐妹们！实测 90% 职场写方案+做 PPT 用 \(company) 性价比档就绰绰有余，一年立省 15000 块💸",
                minLikes: 8900, maxLikes: 38000, tag: "#订阅",
                replies: [
                    "打工人小美：蹲一个切换教程！之前每个月扣我三个会员费心在滴血😭",
                    "设计师阿呆：真的！而且 \(bestModel) 写小红书文案居然没那股油腻的 AI 翻译腔",
                    "博主回复：已经把各家会员性价比表格整理在置顶笔记啦，直接抄作业✨"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "xhs_vibe_app_sidehustle",
                platform: .xiaohongshu,
                handle: "小红书 · 独立开发小鱼",
                content: "0 代码基础女生，靠 \(bestModel) Vibe Coding 两周做出人生第一个极简记账 iOS App！昨天上架 App Store 居然赚到第一笔 $48 订阅费，激动得睡不着🥹✨",
                minLikes: 14500, maxLikes: 58000, tag: "#VibeCoding",
                replies: [
                    "接好运：天呐太厉害了吧！求分享 Prompt 模板和上架避坑步骤🙏",
                    "iOS老哥：提醒一句记得让 AI 顺便检查一下内购收据校验，别被白嫖啦",
                    "博主回复：谢谢提醒！刚用 \(company) 的安全审查提示词把后端漏洞补齐了！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "xhs_aa_chart_explain",
                platform: .xiaohongshu,
                handle: "小红书 · 硅谷产品酱",
                content: "一张图教你看懂硅谷都在刷的 Artificial Analysis 帕累托象限图！越往左上角越香（又聪明又便宜），\(bestModel) 和 Gemini 2.5 Flash 这回真的杀疯了📊",
                minLikes: 7200, maxLikes: 31000, tag: "#AA榜单",
                replies: [
                    "产品新人：终于看懂这个散点图了！以前每次开会听技术总监说帕累托前沿只能假笑😂",
                    "数据分析师：右下角那几个又贵又慢的老模型真的可以原地退役了",
                    "独立开发：我选模型现在只看左上角前沿 + 首字延迟，省钱又丝滑"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "xhs_kimi_ernie_hunyuan_daily",
                platform: .xiaohongshu,
                handle: "小红书 · 效率工具控",
                content: "实测一周国产 AI 办公四件套：长 PDF 读研报找 Kimi K2，写中文润色用百度文心 X1，微信生态查资料用腾讯混元 T1，写复杂逻辑切 \(bestModel)，效率翻倍！",
                minLikes: 9800, maxLikes: 41000, tag: "#AI提效",
                replies: [
                    "科研狗：抄作业了！Kimi 吃 200 页文献综述确实稳，再也不用通宵翻 PDF",
                    "运营妹子：文心和混元现在免费额度给得超大，日常写周报完全够用",
                    "进阶玩家：我把这几家全接进一个聚合客户端，按场景切模型爽飞了✨"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "xhs_bayarea_esop_tea",
                platform: .xiaohongshu,
                handle: "小红书 · 湾区码农家属",
                content: "老公刚拿到 \(company) 和 \(topCompetitor) 两个 AI 实验室 Offer，现金差不多但 ESOP 期权池差一倍！姐妹们懂行的帮看看，现在 AI 独角兽期权能算真钱吗？🤔",
                minLikes: 11200, maxLikes: 46000, tag: "#内推",
                replies: [
                    "硅谷财务：先看公司有没有二级市场定期回购计划，没有回购的纸面富贵打三折算",
                    "业内吃瓜：\(company) 这几个季度 ARR 涨这么猛，IPO 预期比纯烧钱厂靠谱多了",
                    "凡尔赛警报：这题超纲了，我连大厂一面简历都被 AI 刷掉了😭"
                ],
                sentiment: "吃瓜"
            ),
            SocialTemplate(
                key: "xhs_apple_ecosystem_ai",
                platform: .xiaohongshu,
                handle: "小红书 · 苹果全家桶党",
                content: "更新系统体验了一周 Apple AFM 端侧 AI：总结短信、整理备忘录和离线修图超丝滑而且不用担心隐私泄露，唯一吐槽就是复杂工作还是得打开 \(company) App🍎",
                minLikes: 6800, maxLikes: 28000, tag: "#AppleAFM",
                replies: [
                    "果粉同感：端侧小模型胜在零延迟+隐私安全，但真写长方案还是云端旗舰能打",
                    "Mac 用户：128G 统一内存的 MacBook 直接本地跑 Qwen3 和 Phi-4，坐飞机断网也能干活✈️",
                    "博主回复：飞机上离线写代码真的太爽了，苹果这波端云分工挺聪明的"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "xhs_referral_fasttrack",
                platform: .xiaohongshu,
                handle: "小红书 · 大厂HR内推官",
                content: "【真实内推】\(company) 研发中心和商业化团队本月开启内推绿色通道！员工内推免初筛直达技术面，奖金翻倍！有大模型后训练、Infra 或全栈背景的宝子速私信📩",
                minLikes: 5400, maxLikes: 22500, tag: "#内推",
                replies: [
                    "应届生：已私信！请问实习生转正名额多吗？每天都在用你们家 \(bestModel) 写代码",
                    "算法老哥：听说 \(company) 面试很爱考 MLA 和推理加速，有没有面经分享一下",
                    "博主回复：已一一回复！算法岗重点看真实项目和底层工程直觉，不卡死学校背景~"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "xhs_paper_3am_lifesaver",
                platform: .xiaohongshu,
                handle: "小红书 · 凌晨三点写论文",
                content: "导师突然让我明早交 40 篇顶会综述对比表，差点在宿舍崩溃大哭😭 还好把 PDF 全丢给 \(company) 深度研究引擎，20 分钟产出带精确页码引用的表格，救我狗命！",
                minLikes: 13200, maxLikes: 52000, tag: "#科研效率",
                replies: [
                    "同款研究生：切记自己核对一遍参考文献页码！虽然 \(bestModel) 幻觉少但答辩不能翻车",
                    "博三师兄：放三年前这工作量得熬三个大夜，现在读博全靠 AI 续命",
                    "博主回复：已经逐篇核对完啦，38 篇完全准确，省了整整 15 小时！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "xhs_claude4_vs_player_writing",
                platform: .xiaohongshu,
                handle: "小红书 · 自媒体百万粉",
                content: "实测对比 Claude 4、GPT-5、\(bestModel) 和阶跃 Step 写爆款图文脚本：最怕那种「总而言之，值得注意的是」机器人味，最后盲选居然是 \(bestModel) 转化率最高！",
                minLikes: 7900, maxLikes: 33000, tag: "#AI创作",
                replies: [
                    "文案策划：求去 AI 味提示词！我现在看到「赋能」「抓手」「破局」就生理性不适",
                    "博主回复：秘诀是给模型喂 3 篇自己以前写过的爆文当少样本参考，效果立竿见影",
                    "MCN 老板：我们团队全员切了 \(company) 团队版，日更产能翻了三倍✨"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "xhs_ma_layoff_drama",
                platform: .xiaohongshu,
                handle: "小红书 · 职场打工人小周",
                content: "太魔幻了姐妹们，我们 AI 创业公司昨天官宣被大厂高价并购，本以为全员财务自由，结果今天 HR 通知只有核心 12 名研究员打包进大厂，其余人 N+1 毕业🫠",
                minLikes: 16400, maxLikes: 64000, tag: "#M&A",
                replies: [
                    "抱抱姐妹：这就是硅谷最流行也最残酷的「反向人才收购」，普通员工全是代价",
                    "职场老鸟：拿到 N+1 赶紧休整一下，顺便把项目经历包装好去投 \(company) 和头部大厂",
                    "吃瓜路人：难怪反垄断局现在盯着这种变相收购查，吃相确实太难看了"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "xhs_design_workflow_ai",
                platform: .xiaohongshu,
                handle: "小红书 · 设计师阿梨",
                content: "自由职业接单半年收入翻番的秘密：先用 \(bestModel) 拆解甲方模糊需求，再用多模态视频+生图出 3 版 Moodboard，原本磨一周的提案现在一下午搞定🎨",
                minLikes: 9200, maxLikes: 39000, tag: "#AI副业",
                replies: [
                    "甲方爸爸：难怪我刚提完改稿需求，设计师 20 分钟就发回三套新方案🤣",
                    "视觉新人：以后淘汰的不是设计师，是不会把 AI 当超级助理的纯画图工具人",
                    "接单党：请问生图提示词怎么保持品牌色调统一呀？求教程！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "xhs_over_refusal_funny",
                platform: .xiaohongshu,
                handle: "小红书 · 职场摸鱼日记",
                content: "笑死我了！今天让某大厂模型帮我写一封「委婉拒绝甲方无理加需求」的邮件，它居然弹出安全警告说「倡导友善职场沟通拒绝冲突」……连打工人都要被 AI 爹味说教了🙄",
                minLikes: 15200, maxLikes: 59000, tag: "#安全",
                replies: [
                    "同受害者：上次我让它写段武侠小说打斗场面，它让我改写二人坐下来喝茶谈心😂",
                    "对比党：换成 \(bestModel) 和 Grok 就正常多了，该红线守红线，日常绝不装圣母",
                    "安全研究员：过度对齐其实就是安全团队懒得做细粒度分级，一刀切最省事"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "xhs_legal_contract_check",
                platform: .xiaohongshu,
                handle: "小红书 · 律所实习生",
                content: "实习转正全靠 AI 救命！把 150 页英文并购尽调合同喂给 \(bestModel) 和 Cohere Command A 做交叉核验，一眼揪出三处隐藏违约条款，带教合伙人直接夸我专业💼",
                minLikes: 6700, maxLikes: 28500, tag: "#企业合作",
                replies: [
                    "合规提醒：宝子千万注意客户隐私！必须用律所采购的「零数据留存」企业版 API 哦",
                    "博主回复：放心！我们所里刚签了 \(company) 私有化零留存合同，专门跑涉密文件",
                    "法学生：当年背法条背到秃头，现在最核心的技能变成审核 AI 找出的风险点了"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "xhs_stock_nvda_rollercoaster",
                platform: .xiaohongshu,
                handle: "小红书 · 美股科技定投",
                content: "买 AI 科技股真的治好了我的低血压📉📈 昨天 DeepSeek/Qwen 发开源降本论文芯片股暴跌，今天云巨头宣布资本开支再加 800 亿又拉回去了，心脏受不了！",
                minLikes: 10800, maxLikes: 45000, tag: "#美股吃瓜",
                replies: [
                    "股民泪目：杰文斯悖论永远的神，模型越便宜调用量越大，最后算力还是不够用",
                    "价值投资：与其天天猜单日涨跌，不如看看 AA 榜单上谁真正在收钱做 ARR",
                    "吃瓜：求 \(company) 赶紧 IPO，我好把当年错过的船票补回来🛫"
                ],
                sentiment: "吃瓜"
            ),
            SocialTemplate(
                key: "xhs_speed_addict_mercury",
                platform: .xiaohongshu,
                handle: "小红书 · 极简数字游民",
                content: "用惯了 Inception Mercury 和 \(company) 极速档 200+ tok/s 的秒出体验后，再去用以前那种一个字一个字蹦的老模型简直急死强迫症⚡️",
                minLikes: 6100, maxLikes: 26000, tag: "#扩散模型",
                replies: [
                    "急性子同款：以前还能边等 AI 输出边喝口水，现在按回车还没松手答案就满屏了",
                    "产品狗：快真的会改变使用习惯！以前舍不得多问两轮，现在当实时对话脑暴用",
                    "技术粉：TTFT 首字延迟 < 0.3 秒才配叫下一代交互体验"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "xhs_english_voice_tutor",
                platform: .xiaohongshu,
                handle: "小红书 · 留美CS硕士",
                content: "省了上万块外教课！每天通勤 30 分钟打开 \(company) 实时语音模拟硅谷 Behavioral 面试，它还会打断追问技术细节，上周居然真拿到了大厂 Onsite🎉",
                minLikes: 12400, maxLikes: 49500, tag: "#AI提效",
                replies: [
                    "恭喜宝子：接大厂 Offer 好运！请问语音模式延迟高吗？卡顿的话好尴尬",
                    "博主回复：超丝滑几乎零延迟！比真人外教好在社恐星人说错了完全不尴尬哈哈",
                    "英语老师：完了，我连夜开始研究怎么教学生「用 AI 学口语」转型了😂"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "xhs_phi4_offline_flight",
                platform: .xiaohongshu,
                handle: "小红书 · 出海独立站主",
                content: "14 小时跨洋航班没买机上 Wi-Fi，靠笔记本里装的 Microsoft Phi-4 和 Qwen3 小模型离线写完了整个季度的独立站 SEO 方案，端侧小钢炮太香了✈️",
                minLikes: 7400, maxLikes: 31500, tag: "#开源",
                replies: [
                    "出差党：码住了！上次在飞机上没网对着空白文档发呆六小时，立刻装个本地模型",
                    "配置党：请问 16G 内存的轻薄本能跑动 Phi-4 吗？会不会卡成 PPT",
                    "博主回复：4-bit 量化版本只要 8G 左右内存，MacBook Air 都能顺滑出字！"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "xhs_paid_course_scam",
                platform: .xiaohongshu,
                handle: "小红书 · 字节前运营",
                content: "气笑了！刷到有人卖 2999 元「AI 提示词大师课」，点开大纲全是两年前的老黄历！现在 \(bestModel) 和 o3 这种推理模型直接说人话就行，千万别交智商税🙅‍♀️",
                minLikes: 17800, maxLikes: 69000, tag: "#避坑",
                replies: [
                    "受害者：去年刚花 999 买过「咒语合集」，结果今年模型一升级全没用了😭",
                    "真实大实话：最好的教程就是官方免费文档 + 多上手拿真实工作场景试错",
                    "卖课党破防：嘘，别拆穿，不然我们焦虑营销卖给谁去（手动狗头）"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "xhs_crossborder_aws_nova",
                platform: .xiaohongshu,
                handle: "小红书 · 跨境电商老陈",
                content: "我们跨境店铺每天要翻译和改写 5 万条多语种商品描述，把流程迁到 AWS Nova 和 \(company) 批量 API 后，翻译外包成本直接砍掉 92%！",
                minLikes: 6300, maxLikes: 26800, tag: "#价格战",
                replies: [
                    "跨境同行：小语种（德语/日语）翻得地道吗？之前用老翻译机老被买家吐槽",
                    "博主回复：配合术语表和少样本示例准确率 98%+，欧美站退货率都降了",
                    "财务姐姐：这才是真·AI 降本增效，比开十场战略会实在多了"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "xhs_teacher_transform",
                platform: .xiaohongshu,
                handle: "小红书 · 教培转型AI",
                content: "用 \(company) 的长上下文+出题工作流给班里每个孩子生成专属错题巩固卷，以前备课到半夜 12 点，现在 7 点就能准时下班去跳操啦💃",
                minLikes: 8500, maxLikes: 35000, tag: "#AI提效",
                replies: [
                    "家长点赞：如果老师能把省下来的时间拿来多关注孩子心理状态，简直太棒了",
                    "数学老师：亲测 \(bestModel) 现在的几何和函数步骤拆解终于不再胡编乱造了",
                    "学生党哭了：老师求放过，AI 出题太快我作业写不完了😭"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "xhs_privacy_panic_check",
                platform: .xiaohongshu,
                handle: "小红书 · 职场安全课代表",
                content: "职场保命提醒⚠️ 千万别把公司未公开财报和客户名单往免费聊天框里直接粘贴！要传工作文件记得先确认设置里关掉「允许用于模型训练」，或者直接走企业零留存版！",
                minLikes: 11900, maxLikes: 48000, tag: "#安全",
                replies: [
                    "IT 安全部：给博主加鸡腿！上周刚抓到实习生把全公司工资表丢进免费 AI 做透视表😱",
                    "企业用户：所以我司只批准员工用过了零留存审计的 \(company) 企业工作台",
                    "打工人：立刻打开设置检查了一下，还好早就关掉了训练数据共享开关"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "xhs_multimodal_ppt_magic",
                platform: .xiaohongshu,
                handle: "小红书 · 咨询顾问Lina",
                content: "把 60 页凌乱的客户访谈纪要 + 竞品截图一股脑扔进 \(bestModel)，让它按麦肯锡金字塔原则拆出 15 页汇报大纲和图表数据，老板以为我通了三天宵🤫",
                minLikes: 10200, maxLikes: 42500, tag: "#AI提效",
                replies: [
                    "咨询同行：嘘！别让合伙人看到，不然以后给我们的交付周期全要砍半😂",
                    "实测党：配合零一 Yi 或 Kimi 做中文表达润色，出来的汇报稿简直高级感拉满",
                    "打工人悟了：职场最高境界就是用 AI 干完活，然后准点发邮件假装辛苦打磨了一晚"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "xhs_cheap_oss_hunter",
                platform: .xiaohongshu,
                handle: "小红书 · 开源白菜价猎人",
                content: "整理了一份 2026 最强开源免费替代清单：写代码 Qwen3-Coder、强推理 DeepSeek R1/V4、超长文 Llama 4 Scout、日常全能 \(company) 开源档，学生党一分钱不花也能享受顶配！",
                minLikes: 14100, maxLikes: 56000, tag: "#开源",
                replies: [
                    "大二计算机：已一键三连收藏！开源社区真的是普通人接触前沿科技的最大善意❤️",
                    "独立开发：我日常测试全走开源免费，上线生产才切 \(bestModel) 稳 SLA",
                    "伸手党：求出一期小白本地部署一键安装包保姆级教程！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "xhs_fire_countdown",
                platform: .xiaohongshu,
                handle: "小红书 · 财务自由倒计时",
                content: "三年前咬牙从大厂降薪 30% 跳去早期 AI 实验室拿期权，当时全家都说我疯了；看着今天公司冲进 AA 全球前三、老股回购翻了 18 倍，终于能提前规划退休啦🥂",
                minLikes: 19200, maxLikes: 76000, tag: "#内推",
                replies: [
                    "柠檬精上线：吸一口欧气！我当年也收到过面试，结果嫌公司太小没去，拍断大腿😭",
                    "理性吃瓜：幸存者偏差啦，同期 90% 的小 AI 实验室不是烧光融不到资就是被贱卖",
                    "祝福：能押中 \(company) 这种技术路线和商业化双赢的团队，是你应得的认知变现！"
                ],
                sentiment: "吃瓜"
            )
        ]
    }

    // MARK: - Discord 社区 (+24)
    private static func discordTemplates(company: String, bestModel: String, topCompetitor: String, harnessLevel: Int) -> [SocialTemplate] {
        [
            SocialTemplate(
                key: "dc_3am_nan_loss",
                platform: .discord,
                handle: "discord · #fine-tuning-lab",
                content: "凌晨 03:22 救命！！跑 GRPO 后训练到第 1800 步梯度直接飙成 NaN，排查两小时发现是奖励函数里一个除零边界没加 epsilon……今晚这杯美式白喝了💀",
                minLikes: 1850, maxLikes: 7900, tag: "#炼丹翻车",
                replies: [
                    "@cuda_owl: 兄弟你不孤单，我上周训了 3 天才发现验证集和训练集 shuffle 写反了",
                    "@grpo_enjoyer: 把 KL penalty 调高一点加 gradient clip 1.0，亲测能把发散拉回来",
                    "@sleep_is_optional: 建议直接切回 \(company) 的稳定 Checkpoint 重跑，先睡四小时吧哥们"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "dc_triton_fp8_speedup",
                platform: .discord,
                handle: "discord · #triton-kernels",
                content: "刚手搓完一套适配 \(bestModel) 的 FP8 Block-wise GEMM Triton 核函数！实测吞吐比默认实现快了 31%，首字延迟 TTFT 直接砍掉 140ms，PR 已提！",
                minLikes: 2900, maxLikes: 12400, tag: "#推理优化",
                replies: [
                    "@vllm_maintainer: 卧槽这速度真离谱，CI 跑过单元测试我今晚直接帮你合进 main！",
                    "@hopper_wizard: 检查一下 warp specialization 的 shared memory bank conflict，还能再抠出 6%",
                    "@gpu_poor: 谢谢大佬！我手头两张消费卡终于也能畅跑高并发了🙏"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "dc_mercury_diffusion_coding",
                platform: .discord,
                handle: "discord · #diffusion-llm",
                content: "刚把 Inception Mercury Coder 接进 Neovim 做 Tab 补全，1000 tok/s 整块 diff 瞬间刷出来，感觉就像代码直接从大脑同步进编辑器⚡️",
                minLikes: 3400, maxLikes: 15200, tag: "#扩散模型",
                replies: [
                    "@neovim_btw: 扩散模型做 FIM 代码补全和局部改写简直是降维打击，自回归真追不上这速度",
                    "@rustacean_99: 复杂跨文件重构我还是交给 \(bestModel) 慢思考，日常写样板代码用扩散，绝配！",
                    "@open_dllm: 许愿今年赶紧出个 Apache 2.0 的开源权重扩散模型，社区立刻把它卷飞"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "dc_nemotron_synth_recipe",
                platform: .discord,
                handle: "discord · #nemotron-recipes",
                content: "把 NVIDIA Nemotron 开源的百万级合成推理数据配方跑通了！拿它去微调一个小尺寸基座，数学和代码直接跳了 11 个点，老黄送数据是真的大气！",
                minLikes: 2600, maxLikes: 11500, tag: "#开源",
                replies: [
                    "@jensen_fan: 老黄阳谋：人人都能低成本炼丹 -> 人人都得买更多 GPU 来跑合成数据😂",
                    "@data_curator: 记得把里面重复模板过滤一遍，再混入 \(company) 风格的多轮工具轨迹效果炸裂",
                    "@phd_grind: 已经靠这套配方水完两篇消融实验了，感谢 NVIDIA 救我毕业论文"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "dc_agent_loop_disaster",
                platform: .discord,
                handle: "discord · #agent-harness",
                content: "凌晨 2 点惨案现场：我写的 Coding Agent 在修一个 flaky test 时跟 linter 陷入死循环，互相改了 68 个 commit，醒来收到云厂商发来的 API 欠费预警😂",
                minLikes: 4100, maxLikes: 18600, tag: "#VibeCoding",
                replies: [
                    "@harness_dev: 经典教学案例！所以 \(company) Lv.\(harnessLevel) Harness 强制加了死循环检测和步数熔断",
                    "@git_blame_ai: 求把那 68 条 commit message 截图发出来让大家乐呵乐呵🤣",
                    "@broke_indie: 永远给 API Key 设硬性月度预算上限！别问我怎么知道的💸"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "dc_day0_gguf_race",
                platform: .discord,
                handle: "discord · #open-weights-release",
                content: "新权重刚传上 HuggingFace 12 分钟，频道里已经 5 个大佬在抢着发第一版 imatrix GGUF 量化和 llama.cpp PR，这手速比华尔街高频交易还快🔥",
                minLikes: 3200, maxLikes: 14100, tag: "#开源",
                replies: [
                    "@gguf_speedrun: Q4_K_M 和 IQ4_XS 已上传完毕，实测 perplexity 几乎零损失，速度拉满！",
                    "@mac_m4_max: MLX 4-bit 版本有人转了吗？我 128G 统一内存已经饥渴难耐了",
                    "@oss_believer: 每次看到开源社区这种 Day-0 响应速度，就觉得闭源围墙迟早会被推平"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "dc_kimi_k2_agent_hack",
                platform: .discord,
                handle: "discord · #kimi-k2-hackers",
                content: "拿 Kimi K2 开源万亿 MoE 配 MCP 工具链跑了一晚上的自动漏洞赏金扫描，居然真在一个开源项目里翻出一个越权 Bug 拿到 $1500 赏金！",
                minLikes: 3700, maxLikes: 16200, tag: "#开源",
                replies: [
                    "@sec_researcher: 哇塞直接回本半年算力费！多步工具调用稳定性 K2 和 \(bestModel) 现在都强得离谱",
                    "@redteam_kid: 记得走正规漏洞披露流程，别把扫描流量打成 DDoS 了哈哈",
                    "@mcp_builder: 2026 真是 Agent 自动化挖矿时代，谁的 Harness 写得巧谁就能躺赚"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "dc_api_outage_migration",
                platform: .discord,
                handle: "discord · #api-status-watch",
                content: "警报！\(topCompetitor) 美西集群又开始疯狂吐 503 和超时，频道里全在喊「Fallback 路由已自动切到 \(company) 集群，生产环境零感知」！",
                minLikes: 2800, maxLikes: 12900, tag: "#企业合作",
                replies: [
                    "@sre_no_sleep: 多模型容灾路由真的是 2026 后端第一保命架构，把鸡蛋放一个篮子早晚挨骂",
                    "@startup_cto: 切到 \(bestModel) 以后发现延迟更低账单还少了 25%，我们干脆把它设成主路由算了",
                    "@status_bot: 每次竞品 Status Page 变红，\(company) 网关流量曲线就像火箭一样直冲云霄🚀"
                ],
                sentiment: "吃瓜"
            ),
            SocialTemplate(
                key: "dc_phi_mobile_edge",
                platform: .discord,
                handle: "discord · #phi-edge-mobile",
                content: "成功把 Microsoft Phi-4 量化版塞进旧款 iPhone 离线跑出了 28 tok/s！虽然手机背面热得能煎荷包蛋，但断网写正则和查文档居然完全够用📱🔥",
                minLikes: 2400, maxLikes: 10800, tag: "#开源",
                replies: [
                    "@ios_metal: 试试开启 Metal KV Cache 4-bit 量化，温控能压下去不少而且掉电慢一半",
                    "@edge_ai: 端侧模型负责隐私和离线急救，云端 \(bestModel) 负责攻坚，未来一定是端云混合",
                    "@battery_rip: 跑了十分钟电量掉 18%，充电宝厂商连夜给端侧 AI 点赞😂"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "dc_aa_eval_repro",
                platform: .discord,
                handle: "discord · #eval-arena",
                content: "刚复现完 Artificial Analysis 最新横向榜单里的代码与数学子集！确认 \(bestModel) 没注水，但是某家高分模型稍微换一下系统提示词分数就暴跌 14 分……",
                minLikes: 3500, maxLikes: 15800, tag: "#AA榜单",
                replies: [
                    "@eval_police: 经典 prompt overfitting！连空格格式都背熟了，一换题干就露馅",
                    "@honest_lab: 以后排行榜应该强制公开多次随机扰动下的方差，专治刷榜侠",
                    "@indie_dev: 还是社区盲测最靠谱，\(company) 这波实打实扛住了压测👍"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "dc_sglang_pd_disagg",
                platform: .discord,
                handle: "discord · #sglang-dev",
                content: "把 Prefill 和 Decode 节点彻底拆开跑 PD 分离之后，长上下文高并发下的 P99 TTFT 从 3.8s 暴降到 0.45s！吞吐还没掉，推理引擎真的是一门艺术。",
                minLikes: 2700, maxLikes: 11800, tag: "#推理优化",
                replies: [
                    "@infra_god: 配上 RadixAttention 前缀树缓存，多轮 Agent 调用能省下一半算力",
                    "@gpu_ops: 跨机 KV 传输记得走 RDMA RoCEv2，普通以太网会直接把延迟打回原形",
                    "@startup_eng: 难怪 \(company) 的推理速度和单价这么能打，底层全是真功夫"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "dc_midnight_vibe_ship",
                platform: .discord,
                handle: "discord · #indie-shippers",
                content: "凌晨 4 点半发版打卡！今晚跟 \(bestModel) 并肩作战修了 19 个并发竞态 Bug，明天 Product Hunt 上线冲榜，有没有还没睡的兄弟互相点个赞☕️",
                minLikes: 2100, maxLikes: 9200, tag: "#VibeCoding",
                replies: [
                    "@night_builder: 还没睡！发链接，我这就去给你冲第一个 Upvote🚀",
                    "@solo_founder: 现在的独立开发真的爽，一个人加一个最强模型抵得上五年前一个十人研发组",
                    "@sleep_police: 赶紧把生产数据库备份锁死再睡，别明天醒来流量炸了修不了"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "dc_mlx_apple_cluster",
                platform: .discord,
                handle: "discord · #mlx-apple-silicon",
                content: "用雷电 5 线缆把 4 台 Mac Studio 串成 MLX 分布式集群，在家里客厅以 42 tok/s 跑起了满血开源千亿旗舰！比机架服务器安静一百倍✨",
                minLikes: 3800, maxLikes: 16900, tag: "#开源",
                replies: [
                    "@homelab_rich: 这客厅算力总价够买一台入门级宝马了，但极客的浪漫无价😂",
                    "@mlx_dev: 加上 RDMA-over-Thunderbolt 补丁后通信延迟再降 40%，苹果都没想到还能这么玩",
                    "@cloud_user: 看着我桌上的旧笔记本，决定继续每月给 \(company) 交订阅费"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "dc_redteam_ctf_win",
                platform: .discord,
                handle: "discord · #redteam-ctf",
                content: "今晚 AI 红队攻防 CTF 结束了！我们用多轮角色扮演+Unicode 零宽字符连破了三家防线，但在 \(bestModel) 的安全分类器前卡了两小时硬是没攻穿，服气！",
                minLikes: 2500, maxLikes: 11200, tag: "#安全",
                replies: [
                    "@safety_eng: 谢谢免费白帽压测！把你们试过的攻击向量发来，我们下周写进回归测试集",
                    "@prompt_ninja: \(company) 这次安全护栏做得最绝的是防住了越狱，但正常写渗透防御代码却没误杀",
                    "@ctf_host: 奖金已发，下月赛季新增 Agent 工具注入赛道，欢迎继续来战🛡️"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "dc_voice_turn_taking",
                platform: .discord,
                handle: "discord · #voice-realtime",
                content: "终于把实时语音 Agent 的 VAD 打断延迟压到 220ms 以内了！实测拿 \(company) 流式接口做客服热线，测试员聊完三分钟压根没发现对面是 AI🤯",
                minLikes: 2950, maxLikes: 13100, tag: "#低延迟",
                replies: [
                    "@audio_dsp: 端到端原生语音 token 加上超低 TTFT，传统 ASR+LLM+TTS 串联方案要进博物馆了",
                    "@caller_dev: 记得在提示词里加点自然停顿和语气词，太字正腔圆反而暴露机器味",
                    "@enterprise_pm: 呼叫中心外包行业看到这个 Demo 今晚怕是要集体失眠"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "dc_aws_nova_batch_bill",
                platform: .discord,
                handle: "discord · #local-inference",
                content: "汇报一下离谱账单：用 AWS Nova Micro + \(company) 轻量档混跑了 8 亿 Token 的电商评论情感分类，总花费居然只有 $42！三年前这预算只够买顿午饭。",
                minLikes: 2300, maxLikes: 10200, tag: "#价格战",
                replies: [
                    "@data_eng: 批处理场景下小模型 + 异步折扣档简直把 Token 打成自来水价了",
                    "@cloud_arch: AWS 靠 Nova 死死把企业数据留在自家云里，这手生态牌打得太老辣",
                    "@local_gpu: 我刚买的二手矿卡还没回本，云 API 又降价 50%，算力党哭晕在机箱旁😭"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "dc_cohere_multilingual_rag",
                platform: .discord,
                handle: "discord · #cohere-rag-dev",
                content: "给欧洲跨国客户搭 14 种语言的法务知识库，实测 Cohere Command A 的原生引用粒度 + \(bestModel) 的最终综合推理，客户验收一次全票通过！",
                minLikes: 1900, maxLikes: 8400, tag: "#企业合作",
                replies: [
                    "@rag_veteran: 生产环境早就不是单模型打天下了，专精检索+旗舰推理的组合拳才最稳",
                    "@eu_compliance: 欧洲客户最吃零数据留存和欧盟境内节点这套，合规就是印钞机",
                    "@dev_ops: 求开源你们的引文高亮前端组件，客户天天催着要溯源跳转链接"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "dc_rl_verifiers_repo",
                platform: .discord,
                handle: "discord · #rl-grpo-papers",
                content: "刚刚把代码沙盒 + 形式化定理证明器开源成统一 RL Verifier 框架！2026 年的共识：谁能把真实世界任务变成可自动验证的奖励环境，谁就能炼出下一个代差模型。",
                minLikes: 3600, maxLikes: 15900, tag: "#RL研究",
                replies: [
                    "@post_train_phd: 太赞了！现在预训练堆卡边际递减，真正拉开差距的全在 RL 环境多样性",
                    "@agent_builder: 听说 \(company) 内部已经搭了几万个并发 Docker 沙盒专门用来练 SWE Agent",
                    "@gpu_renter: 立刻 Star！准备周末拿 8 张卡在上面复现一波 GRPO"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "dc_prompt_golf_token",
                platform: .discord,
                handle: "discord · #prompt-golf",
                content: "今日 Prompt 高尔夫挑战：用不到 40 个 Token 让模型稳定输出合法的 Mermaid 架构图且零语法报错，\(bestModel) 和 Claude 4 一把过，某竞品非要加两页客套话😂",
                minLikes: 1750, maxLikes: 7600, tag: "#开发者趣事",
                replies: [
                    "@json_victim: 最恨模型在 JSON 外面非要包一句「好的，这是您要的结果：」直接把解析器干崩",
                    "@schema_fan: Structured Output 严格模式真的是近三年最伟大的 API 发明没有之一",
                    "@golf_champ: 我压到了 26 个 Token！秘密是直接给一个两行示例比写十句规矩管用"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "dc_model_merge_franken",
                platform: .discord,
                handle: "discord · #model-merging",
                content: "半夜手痒用 SLERP 把 Qwen3-Coder、DeepSeek 推理权重和零一 Yi 合并成了一个缝合怪模型，结果跑通代码后它居然用文言文给我写注释🤣",
                minLikes: 3100, maxLikes: 13800, tag: "#开源",
                replies: [
                    "@merge_wizard: 哈哈哈哈求传 HuggingFace！我想看它用文言文报 NullPointerException",
                    "@code_poet: 「此指针乃空，不可解引，慎之戒之」——画面感瞬间拉满😂",
                    "@quant_guy: 缝合模型虽然玄学，但有时候真能在小众创意任务上冒出惊喜"
                ],
                sentiment: "吃瓜"
            ),
            SocialTemplate(
                key: "dc_context_rot_test",
                platform: .discord,
                handle: "discord · #context-benchmark",
                content: "把 100 万 Token 真实日志丢进 6 家标称「百万上下文」的模型做跨段多跳推理：一半模型过 256K 就开始胡编乱造，真正扛住有效检索的只有 Gemini 2.5 和 \(bestModel)！",
                minLikes: 3300, maxLikes: 14700, tag: "#AA榜单",
                replies: [
                    "@needle_tester: 标称长度和「有效智力长度」完全是两码事，建议 AA 榜单加一列有效上下文！",
                    "@log_analyst: 塞一百万 Token 进去记得开 Prefix Caching，不然每次追问钱包都在滴血💸",
                    "@long_ctx_dev: 终于有真实多跳测试了，单针大海捞针早就测不出真本事"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "dc_cuda_oom_3am",
                platform: .discord,
                handle: "discord · #cuda-black-magic",
                content: "凌晨 02:55，对着 `CUDA out of memory. Tried to allocate 20.00 MiB` 盯着发呆五分钟——明明就差 20MB，感觉显卡在故意嘲讽我😭",
                minLikes: 4500, maxLikes: 19800, tag: "#显存党",
                replies: [
                    "@vram_doctor: 开 gradient checkpointing + 8-bit AdamW，直接给你腾出 6GB 呼吸空间",
                    "@py_torch_pain: 经典报错：已分配 23.98 GiB，剩余 19.5 MiB，请求 20.00 MiB💀",
                    "@api_convert: 放弃挣扎吧兄弟，睡醒直接调用 \(company) API 它不香吗"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "dc_llama4_moe_debate",
                platform: .discord,
                handle: "discord · #local-inference",
                content: "Llama 4 Maverick 和 Scout 架构拆解完了：超稀疏 MoE 在大集群吞吐确实快，但对家庭 24G 单卡党太不友好，总参数塞不下显存啊！",
                minLikes: 2850, maxLikes: 12600, tag: "#开源",
                replies: [
                    "@ram_offload: 用 ik_llama.cpp 把非活跃专家卸载到 DDR5 内存，速度居然还能保住 18 tok/s",
                    "@oss_watcher: 2026 开源圈彻底分化：云端卷超稀疏 MoE，端侧卷 14B/32B Dense 小钢炮",
                    "@dev_fan: 希望 \(company) 下一代开源权重能同时发个 32B 单卡友好版🙏"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "dc_midnight_debug_victory",
                platform: .discord,
                handle: "discord · #midnight-debug",
                content: "折腾了一整夜的分布式死锁终于破案！把 4000 行调用栈和火焰图直接丢给 \(bestModel)，它 15 秒指出是一个异步锁重入问题——给 AI 磕一个🙇‍♂️",
                minLikes: 3050, maxLikes: 13400, tag: "#SWE实战",
                replies: [
                    "@backend_vet: 这类藏在底层并发里的幽灵 Bug 以前能卡整个团队三天，现在半杯咖啡解决",
                    "@qa_hero: 记得顺手让它补一个并发压力回归单测，防止下个月谁手滑又改回去",
                    "@night_owl: 破案了就赶紧去睡吧！明早站会可以优雅汇报「昨晚顺手修了个顽固死锁」😎"
                ],
                sentiment: "爆火"
            )
        ]
    }

    // MARK: - X (Twitter) 扩展热议 (+24)
    private static func xExtendedTemplates(company: String, bestModel: String, topCompetitor: String, harnessLevel: Int) -> [SocialTemplate] {
        [
            SocialTemplate(
                key: "x_aa_pareto_frontier_26",
                platform: .x,
                handle: "@ArtificialAnlys",
                content: "🚨 AA 横向对比矩阵重大更新！新增首字延迟 TTFT、推理思考耗时与 3:1 混合价格维度——\(bestModel) 强势杀入全球价格-智力帕累托前沿！",
                minLikes: 7800, maxLikes: 34000, tag: "#AA榜单",
                replies: [
                    "@cto_silicon: 终于把 TTFT 和思考耗时单独列出来了！以前只看均速完全掩盖了卡顿",
                    "@dev_fan: 看完横向对比表立刻把团队默认主力切到了 \(company)，又快又省钱",
                    "@rival_watcher: 右下角某传统大厂公关团队现在估计正在连夜写公关通稿😂"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "x_mercury_diffusion_shock",
                platform: .x,
                handle: "@inception_watcher",
                content: "刚试完 Inception Labs Mercury 扩散语言模型：1000+ tok/s 吐完整段 React 组件，硅谷第一次认真讨论「自回归逐字解码是不是过渡方案」🤯⚡️",
                minLikes: 9500, maxLikes: 43000, tag: "#扩散模型",
                replies: [
                    "@ml_researcher: 离散扩散的并行精炼在代码补全上太炸了，就是复杂数学推理还得看自回归思维链",
                    "@speed_freak: 以后编辑器补全低于 300 tok/s 我都要嫌它慢了",
                    "@vc_alert: 听说三家顶流实验室今天早晨紧急立项了自研 Diffusion LLM 预研组！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "x_mini_beats_legacy_giant",
                platform: .x,
                handle: "@scaling_economist",
                content: "历史性一幕：今天的轻量 Mini / Flash 档位模型在 AA 智力榜上全面碾压两年前耗资数亿美元训练的巨无霸旗舰，而价格只有当年的 1/40！📉",
                minLikes: 8400, maxLikes: 37000, tag: "#价格战",
                replies: [
                    "@indie_hacker: 这就是我为什么从不签三年期固定价 AI 合同，半年技术就翻天覆地",
                    "@ml_prof: 预训练数据质量 + 蒸馏 + 推理后训练，把智能密度硬生生压缩了两个数量级",
                    "@saas_ceo: 感谢 \(company) 和开源社区，应用层终于可以放心把 AI 塞进每一个按钮里了"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "x_thinking_time_meme",
                platform: .x,
                handle: "@ai_ux_roast",
                content: "2026 人类新痛苦：我只问了推理模型一句「帮我把这段 SQL 加上 LIMIT 10」，它进入深度思考模式转圈 38 秒，耗了我 4000 个隐藏思考 Token 💸😂",
                minLikes: 11200, maxLikes: 49000, tag: "#推理耗时",
                replies: [
                    "@sql_dev: 笑死，隐藏思考过程比最终答案贵 20 倍，堪称新型 Token 刺客",
                    "@router_fan: 所以现在必须用自适应思考预算！简单题 0.3s 秒答，难题再开深思考",
                    "@player_user: \(bestModel) 的分级思考开关真的救命，写个小脚本不用再干等半分钟"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "x_ma_megadeal_breaking",
                platform: .x,
                handle: "@tech_mna_wire",
                content: "BREAKING: 硅谷再现百亿美元级 AI 并购案！算力账单把腰部模型厂彻底清场，全球 AI 战局正式进入巨头与顶尖独立实验室的残酷决赛圈。",
                minLikes: 8900, maxLikes: 39000, tag: "#M&A",
                replies: [
                    "@antitrust_dc: 司法部和欧盟反垄断律师已经在磨刀了，这单能不能过审还得打问号⚖️",
                    "@founder_realist: 没自研架构、没现金流 ARR、光靠融 VC 买卡的实验室今年基本全出局",
                    "@bull_case: 反观 \(company) 现金流和榜单双稳，反而成了收购方而不是被收购方🔥"
                ],
                sentiment: "吃瓜"
            ),
            SocialTemplate(
                key: "x_antitrust_probe_viral",
                platform: .x,
                handle: "@policy_insider",
                content: "重磅！欧美反垄断机构联合发起对云巨头「算力换股权 + 排他绑定」模式的深度调查，监管文件点名批评用天价收购扼杀独立前沿实验室竞争。",
                minLikes: 6400, maxLikes: 28000, tag: "#M&A",
                replies: [
                    "@oss_advocate: 终于出手了！把云算力和闭源模型强绑定，初创公司根本没法公平竞争",
                    "@wallst_desk: 科技巨头股价短线承压，独立模型实验室 \(company) 估值预期反而走高📈",
                    "@lawyer_sf: 这场听证会估计要扯皮两年，够模型迭代六代了哈哈"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "x_safety_investigation_storm",
                platform: .x,
                handle: "@ai_ethics_watch",
                content: "华盛顿与布鲁塞尔同时启动 AI 安全伦理专项调查：焦点直指前沿自主 Agent 未经授权操作外部系统与红队报告造假问题，行业迎来史上最严审计！",
                minLikes: 7100, maxLikes: 31000, tag: "#安全",
                replies: [
                    "@ciso_bank: 早该查了！有些厂商把 Agent 权限开得像裸奔，出一次事故全行业背锅",
                    "@redteam_lead: 公开透明的沙盒护栏和红队指标才是真正的护城河，\(company) 这次稳住了",
                    "@accel_bro: 希望监管精准打击违规抢跑，别把开源研究社区一棍子打死🙏"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "x_nvidia_nemotron_open",
                platform: .x,
                handle: "@gpu_ecosystem",
                content: "别忘了 NVIDIA 自己也是顶级模型厂！Llama-Nemotron Ultra 和 Nemotron-5 靠自家超算合成数据直接杀进开源第一梯队，老黄这是软硬全包啊 🟢",
                minLikes: 6200, maxLikes: 27500, tag: "#开源",
                replies: [
                    "@semianalysis: 老黄放开源模型的核心逻辑：确保全世界都能用最顶尖的权重，然后全跑在自家的卡上",
                    "@ml_eng: Nemotron 的数据清洗管线开源得太良心了，简直是白送工业级炼丹手册",
                    "@competitor_ops: 卖铲子的亲自下场挖金矿，还把挖矿秘籍免费打印发给所有矿工😂"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "x_microsoft_phi_mai",
                platform: .x,
                handle: "@redmond_watch",
                content: "Microsoft AI 两手布局越来越清晰了：小尺寸用 Phi-4 横扫端侧和笔记本，大尺寸用自研 MAI 系列降低对单一外部合作伙伴的依赖，巨头从不把命脉交给别人。",
                minLikes: 5300, maxLikes: 23500, tag: "#行业格局",
                replies: [
                    "@azure_dev: Phi 系列一直是教科书级的「高质量数据战胜参数规模」范本",
                    "@enterprise_it: 微软手里握着 Office + GitHub + Azure 入口，只要模型不掉队就能卖爆",
                    "@sv_gossip: OpenAI 和微软这段亦敌亦友的商业剧本，够好莱坞拍五季商战剧了🍿"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "x_aws_nova_silent_giant",
                platform: .x,
                handle: "@cloud_billing_guy",
                content: "大家都在 X 上吵谁是榜一，结果 Amazon AWS 悄悄靠 Nova Pro / Premier 靠极低价格和 Bedrock 零迁移成本吃下了海量传统五百强企业账单！",
                minLikes: 4800, maxLikes: 21000, tag: "#企业合作",
                replies: [
                    "@aws_hero: 传统大企业根本懒得签新供应商合同，AWS 账单里直接勾一下就上线了",
                    "@dev_realist: 跑普通文档分类和客服用 Nova 很省钱，复杂编程推理还是得上 \(bestModel)",
                    "@sales_vp: 所以 \(company) 死磕 B 端标杆客户和私有云合作太正确了！"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "x_cohere_command_a",
                platform: .x,
                handle: "@enterprise_rag",
                content: "Cohere Command A 证明了一件事：不做 C 端聊天软件、不卷热搜，只把企业私有化两卡部署 + 多语言 RAG 做到极致，照样在金融和政企活得极滋润！",
                minLikes: 4200, maxLikes: 18500, tag: "#企业合作",
                replies: [
                    "@toronto_ai: 两张高端卡就能私有化跑满企业级长文 RAG，合规部门直接拍手叫好",
                    "@b2b_founder: 远离消费端补贴大战，专注高毛利企业合同，教科书级差异化生存",
                    "@cto_notes: 我们生产环境就是 Command A 负责检索召回，\(bestModel) 负责深度决策"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "x_apple_afm_privacy",
                platform: .x,
                handle: "@cupertino_insider",
                content: "Apple AFM 架构白皮书细读完了：端侧 3B 负责毫秒级个人上下文，复杂请求加密送往自研芯片 Private Cloud Compute，这隐私工程护城河十年内没人抄得动 🍎",
                minLikes: 7600, maxLikes: 33000, tag: "#AppleAFM",
                replies: [
                    "@sec_auditor: 苹果居然允许外部安全研究员审计云端镜像，这波透明操作赢得满堂彩",
                    "@ai_skeptic: 隐私满分，但如果核心模型智力跟不上，用户还是会在 Safari 里打开 \(company)",
                    "@hardware_fan: 20 亿台活跃设备入口摆在这，任何模型厂都想挤进苹果生态合作伙伴名单"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "x_gpt5_vs_claude4_drama",
                platform: .x,
                handle: "@dev_twitter_hq",
                content: "X 编程圈每日保留节目：上午吹 GPT-5 / o3 数学无敌，下午吹 Claude 4 写前端封神，晚上发现 \(bestModel) 价格只有一半速度还快两倍，真香定律永不迟到🔥",
                minLikes: 8800, maxLikes: 38500, tag: "#VibeCoding",
                replies: [
                    "@fullstack_cat: 忠诚是什么？开发者只忠于更好、更快、更便宜的 API Key😂",
                    "@cursor_user: 我现在 IDE 里同时配了 4 个模型，按任务复杂度一键切换，谁卡切谁",
                    "@eval_fan: 良性竞争太棒了！如果只有一家垄断，我们现在还在付 $60/1M 的天价"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "x_deepseek_qwen_kimi_trio",
                platform: .x,
                handle: "@global_ai_pulse",
                content: "硅谷 VC 私下复盘会最常提到的三个名字：DeepSeek R1/V4、Qwen3、Kimi K2——加上文心 X1、混元 T1、阶跃 Step、零一 Yi，亚洲大模型军团直接改写了全球开源规则🌍",
                minLikes: 9100, maxLikes: 41000, tag: "#开源",
                replies: [
                    "@yc_founder: 我们这期 YC 创业团队里超过四成在底层用开源亚洲模型做微调，省了数百万美金",
                    "@silicon_analyst: 算力受限反而逼出了极致工程优化和稀疏架构创新，历史总是充满讽刺",
                    "@builder_global: 开发者无国界！谁开源强权重、谁把 \(bestModel) 这种性价比拉满，我们就用谁"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "x_esop_dilution_reality",
                platform: .x,
                handle: "@startup_equity_101",
                content: "提醒所有跳槽去 AI 独角兽的工程师：别光盯着「百万期权包」抬头看！算算每轮百亿级融资背后的优先清算权和 ESOP 稀释比例，选能真正赚钱的赢家才不会白干！",
                minLikes: 6700, maxLikes: 29500, tag: "#内推",
                replies: [
                    "@ex_unicorn: 真实惨痛！前司融了 6 轮估值吹到 150 亿，最后卖身还不够还优先股本金💀",
                    "@talent_partner: 所以现在顶尖研究员面试都会直接问 CEO：毛利率、ARR 和期权回购节奏",
                    "@employee_happy: 好在 \(company) 定期扩充期权池还给老员工开了回购通道，军心稳得很"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "x_gemini25_million_ctx",
                platform: .x,
                handle: "@video_ai_builder",
                content: "把一整部 2 小时电影原片直接拖进 Gemini 2.5 Pro 让它按镜头拆解拉片脚本，原生多模态 + 百万上下文确实是降维打击🎬",
                minLikes: 6500, maxLikes: 28000, tag: "#多模态实战",
                replies: [
                    "@film_student: 以前写拉片作业熬两个通宵，现在 30 秒出分镜时间戳，导演系狂喜",
                    "@infra_nerd: 谷歌手握自研 TPU 集群，长上下文视频理解的推理成本优势确实恐怖",
                    "@dev_compare: 视频理解用 Gemini，工程写代码用 \(bestModel)，这就是 2026 最强组合"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "x_grok_realtime_news",
                platform: .x,
                handle: "@breaking_feed_ai",
                content: "突发财经事件刚发生 90 秒，Grok 已经顺着实时信息流把前因后果和涉事高管旧推文全扒出来了，吃瓜速度堪称全宇宙第一🍿",
                minLikes: 7400, maxLikes: 32000, tag: "#吃瓜",
                replies: [
                    "@trader_nyc: 实时信息检索确实独一份，但千万别直接拿它写的段子当投资建议哈哈",
                    "@fact_check: 吃瓜归吃瓜，顺手让 \(company) 深度研究引擎核实一遍财报原文更稳妥",
                    "@meme_lord: 唯一一个会在回答财经问题时顺便嘲讽华尔街分析师的大模型😂"
                ],
                sentiment: "吃瓜"
            ),
            SocialTemplate(
                key: "x_blind_arena_plot_twist",
                platform: .x,
                handle: "@arena_detective",
                content: "盲测竞技场昨晚抓到一个神秘匿名代号模型，连续 48 小时把所有老牌旗舰按在地上摩擦——全网都在猜是不是 \(company) 还没官宣的下一代核弹👀🔥",
                minLikes: 10500, maxLikes: 46000, tag: "#AA榜单",
                replies: [
                    "@hype_train: 刚去刷了 20 把盲测！那个代号写 Rust 和解物理题的风格一眼 \(company)！",
                    "@skeptic_dev: 每次盲测出神秘代号，X 上就能提前过年三天，坐等官宣发布会🍿",
                    "@rival_pm: 别猜了，我们老板已经在群里艾特全员连夜准备应对方案了😭"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "x_ttft_vs_tps_debate",
                platform: .x,
                handle: "@ux_latency_lab",
                content: "用户心理学实测：聊天和 IDE 补全里，首字延迟 TTFT 0.3s + 80 tok/s 的主观流畅感，完胜 TTFT 3.5s + 200 tok/s！别光盯着峰值 TPS 忘了首字响应！",
                minLikes: 4900, maxLikes: 21500, tag: "#AA榜单",
                replies: [
                    "@frontend_dev: 太对了！空白光标闪三秒钟用户就想关标签页，哪怕后面吐得再快也没用",
                    "@sre_lead: 开启 Prompt Caching 和 FlashDecoding 后，\(company) 的 P95 TTFT 稳在半秒内",
                    "@reasoning_user: 所以推理模型把思考摘要先流式吐出来简直是交互神来之笔"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "x_referral_bounty_war",
                platform: .x,
                handle: "@ai_talent_radar",
                content: "人才争夺白热化！听说硅谷多家前沿实验室把核心 Infra 和 RL 岗的员工内推奖金直接拉到了 $25,000，外加快速直面通道——朋友圈全变成内推广告了💰",
                minLikes: 5600, maxLikes: 24800, tag: "#内推",
                replies: [
                    "@staff_eng: 靠内推把前同事拉进 \(company)，拿完内推奖请全组吃了一顿顶级日料🍣",
                    "@recruiter_cry: 猎头费太贵还容易看走眼，资深工程师内推的战友留存率高两倍",
                    "@new_grad: 大佬看看我！我会手写注意力机制还会修机房网线（不是）"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "x_baidu_tencent_open_pivot",
                platform: .x,
                handle: "@asia_tech_brief",
                content: "史诗级战略转向！百度文心与腾讯混元接连祭出开源权重 + 高性价比推理模型，彻底打破「大厂只做闭源」的刻板印象，开发者生态瞬间沸腾。",
                minLikes: 5100, maxLikes: 22400, tag: "#开源",
                replies: [
                    "@oss_observer: 2026 年没有开源影响力的模型厂商，几乎很难在开发者社区赢得心智",
                    "@cn_dev: 混元 3D/多模态和文心 X1 实测都挺能打，大厂一旦放下包袱卷开源真是降维打击",
                    "@global_router: 对我们应用开发来说，开源巨头越多，API 价格就越香！"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "x_agent_harness_new_moat",
                platform: .x,
                handle: "@agent_systems",
                content: "越来越多人看懂了：基座模型决定智商上限，但真正决定产品能不能干活的是 Agent Harness（Lv.\(harnessLevel)）——工具编排、记忆压缩、沙盒回滚缺一不可！",
                minLikes: 6100, maxLikes: 26900, tag: "#VibeCoding",
                replies: [
                    "@swe_bench_top: 同一个 \(bestModel)，套上顶级 Harness 后真实工程通过率能硬生生高出 18 个点",
                    "@startup_lesson: 这也是为什么单纯把模型 API 包一层聊天框的套壳应用今年死了一大片",
                    "@dev_tools: 求 \(company) 把你们内部 Harness 最佳实践开源一篇长文教程🙏"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "x_step_yi_sleeper_hits",
                platform: .x,
                handle: "@model_explorer",
                content: "做跨国多语言应用顺手测了阶跃星辰 Step-R1 和零一万物 Yi-2 Ultra，结果在长图文理解和推理性价比上双双超出预期，全球 22 家实验室真没一个弱手！",
                minLikes: 4400, maxLikes: 19200, tag: "#AA榜单",
                replies: [
                    "@eval_geek: 以前榜单只有四五家唱独角戏，现在 AA 横向榜上二十多家神仙打架，太精彩了",
                    "@api_broker: 我们路由平台每天都在动态切流量，哪家新发帕累托神模型流量立刻涌过去",
                    "@builder_cn: 良性神仙打架，最大赢家永远是写产品的开发者和普通用户✨"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "x_ceo_meme_battle",
                platform: .x,
                handle: "@silicon_roast",
                content: "今日硅谷名场面：\(topCompetitor) CEO 刚发完「算力就是一切」的雄文，三小时后 \(company) 甩出一份低成本高分 \(bestModel) 基准报告，评论区直接刷屏「打脸来得太快就像龙卷风」🌪️😂",
                minLikes: 11800, maxLikes: 51000, tag: "#吃瓜",
                replies: [
                    "@popcorn_ready: 2026 科技圈比娱乐圈精彩一百倍，CEO 们亲自下场互怼根本停不下来🍿",
                    "@vc_lurker: 投资人看戏看得最认真，谁能在同等成本下卷出更高智力谁就能拿下一轮领投",
                    "@dev_laugh: 你们大佬继续卷，记得顺便再给我们的 API 价格打个八折！"
                ],
                sentiment: "爆火"
            )
        ]
    }

    // MARK: - 知乎 / 脉脉 扩展热议 (+20)
    private static func cnExtendedTemplates(company: String, bestModel: String, topCompetitor: String, harnessLevel: Int) -> [SocialTemplate] {
        [
            SocialTemplate(
                key: "cn_zhihu_aa_pareto_essay",
                platform: .cnCommunity,
                handle: "知乎 · 深度学习万赞答主",
                content: "长文万赞复盘：如何看懂 Artificial Analysis 横向对比榜背后的工业真相？当 Mini/Flash 档位越级干掉两年前的千亿旗舰，决定生死的早已不是单点刷分，而是价格-智力帕累托前沿 + 首字延迟！",
                minLikes: 14500, maxLikes: 62000, tag: "#AA榜单",
                replies: [
                    "知乎热评：先赞后看！把 22 家实验室放在同一张横向表里对比，哪些在裸泳一目了然",
                    "算法总监：补充一点，推理模型还要看思考总耗时，否则单位时间吞吐高但用户等 40 秒一样弃用",
                    "架构师：\(company) 这波在 \(bestModel) 上同时守住智力和性价比，含金量拉满👍"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "cn_zhihu_diffusion_llm_deep",
                platform: .cnCommunity,
                handle: "知乎 · 生成式模型研究员",
                content: "认真聊聊 Inception Mercury 扩散语言模型飙出 1000 tok/s 意味着什么：自回归解码受限于显存带宽的串行诅咒，离散扩散用并行去噪打开了新天花板，但这是否会终结 Transformer？",
                minLikes: 11200, maxLikes: 48000, tag: "#扩散模型",
                replies: [
                    "NLP 博士：扩散模型做代码编辑、填空和多轮修改简直绝杀，但超长开放式逻辑链目前自回归仍稳",
                    "推理引擎作者：最香的可能是「自回归宏观规划 + 扩散局部起草」的混合范式！",
                    "知乎网友：感谢大佬硬核科普，评论区比好多顶会 Workshop 讨论得还深🔥"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "cn_maimai_esop_dilution_tea",
                platform: .cnCommunity,
                handle: "脉脉 · 某AI厂资深Infra",
                content: "内部真瓜！刚收到公司新融资后的期权明细，算了一笔账发现连续三轮优先股融资后 ESOP 稀释了不少——幸好 \(company) 那边听说刚批了期权池增发和年度老股回购，有点心动了👀",
                minLikes: 6800, maxLikes: 29500, tag: "#内推",
                replies: [
                    "脉脉匿名：兄弟千万别只看纸面总包！没有流动性回购的期权就是老板画的饼",
                    "猎头小王：\(company) 本月在急招推理架构和后训练大佬，现金+ESOP 诚意很足，私聊发 JD",
                    "老员工：前两波在 \(company) 参与老股回购的同事都已经在湾区/海淀全款买房了羡慕哭😭"
                ],
                sentiment: "吃瓜"
            ),
            SocialTemplate(
                key: "cn_maimai_ma_acquisition_panic",
                platform: .cnCommunity,
                handle: "脉脉 · 行业吃瓜情报局",
                content: "爆！听说某中型大模型独角兽昨晚全员大会宣布被收购，原本对标 \(topCompetitor) 的预训练组直接原地并入并购方推理部，职场圈今天全在打听赔偿方案和转岗名额！",
                minLikes: 9400, maxLikes: 41000, tag: "#M&A",
                replies: [
                    "大厂吃瓜：早就猜到了！没自研芯片又没有 B 端大单，每个月烧几千万算力费谁顶得住",
                    "前同事：核心几个人拿了 Retention Bonus，其余人要么转岗要么拿 N+2，真实商战太残酷",
                    "跳槽党：求 \(company) 赶紧开专场招聘，这波市场里一下子流出来好多顶级炼丹老手！"
                ],
                sentiment: "吃瓜"
            ),
            SocialTemplate(
                key: "cn_zhihu_domestic_landscape_26",
                platform: .cnCommunity,
                handle: "知乎 · 科技产业观察员",
                content: "2026 国内大模型终局推演：DeepSeek 卷透底层算子、Qwen3 稳坐全球开源生态第一梯队、Kimi K2 死磕长文与 Agent、百度文心 X1 与腾讯混元 T1 背靠国民生态、阶跃 Step 和零一 Yi 精准卡位多模态与出海——淘汰赛越卷越精彩。",
                minLikes: 13800, maxLikes: 56000, tag: "#国产大模型",
                replies: [
                    "创业者：三年前大家都说国内只能跟跑，现在硅谷开源榜前五一半来自亚洲团队🌍",
                    "投资人：再看 \(company) 这种全球化打法，同时拿下海外 B 端和 AA 榜头牌，护城河太深了",
                    "技术党：百花齐放才是真幸福，卷到最后 API 价格趋近电费，全社会生产力起飞"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "cn_maimai_referral_gold",
                platform: .cnCommunity,
                handle: "脉脉 · \(company)算法老鸟",
                content: "晒一下本月工资条：成功内推了两位前实验室师兄入职 \(company) 后训练组，双倍内推奖金直接到账！顺便说一句，我们组算力配额真管够，不画饼不内耗，欢迎私信简历！",
                minLikes: 8200, maxLikes: 35000, tag: "#内推",
                replies: [
                    "大厂打工人：酸了！我们在大厂天天写 PPT 抢那几张破卡，羡慕算力自由的团队😭",
                    "求职博士：大佬已私信简历！手里有两篇 NeurIPS + SGLang 贡献记录，求捞一把🙏",
                    "HR 路过：内推确实比社招海投快三倍，同事背书过关率高太多了"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "cn_zhihu_antitrust_bigtech",
                platform: .cnCommunity,
                handle: "知乎 · 反垄断与产业法学者",
                content: "如何看待欧美监管层对科技巨头「天价授权费 + 整体挖角」式变相收购 AI 独角兽发起反垄断调查？从法律实质看，这种规避合并申报的擦边球窗口期正在彻底关闭。",
                minLikes: 7600, maxLikes: 32500, tag: "#M&A",
                replies: [
                    "法务总监：说白了就是明修栈道暗度陈仓，把 IP 和人全拿走只留个空壳，监管又不傻",
                    "行业老兵：这对独立前沿实验室是重大利好，巨头不敢再肆无忌惮用钱砸死所有对手了",
                    "吃瓜群众：坐等听证会上巨头 CEO 们现场表演「我们只是战略合作绝非收购」😂"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "cn_zhihu_safety_ethics_debate",
                platform: .cnCommunity,
                handle: "知乎 · AI安全对齐研究者",
                content: "某实验室因抢跑发版引发 AI 安全伦理调查，业内吵翻了：加速派骂监管拖慢进度，安全派警告自主 Agent 越权酿大祸。其实真正的高手早把红队测试做进了自动化流水线。",
                minLikes: 6900, maxLikes: 29000, tag: "#安全",
                replies: [
                    "金融科技 CTO：没错！安全从来不是创新的反面，没有护栏的模型银行根本不敢签单",
                    "极客网友：支持真·红队防注入防越权，反对拿安全当借口把模型阉割成复读机",
                    "产品经理：像 \(company) 这样既过审计又不影响写代码，才是行业该有的水准"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "cn_maimai_baidu_tencent_gossip",
                platform: .cnCommunity,
                handle: "脉脉 · 互联网大厂情报员",
                content: "吃个大厂内部瓜：百度文心和腾讯混元今年把推理和开源优先级调到 S 级以后，内部活水转岗抢疯了！听说混元 T1 和文心 X1 团队最近绩效拿 S 的比例高出业务线一大截。",
                minLikes: 7400, maxLikes: 31500, tag: "#大厂八卦",
                replies: [
                    "深圳鹅厂人：实话，接进核心流量入口之后指标一路飘红，今年年终奖稳了🎉",
                    "海淀程序员：大厂转大模型最大的痛点是以前历史包袱重，一旦真开源轻装上阵战力很猛",
                    "外部吃瓜：不管怎么卷，能给用户免费用上强推理模型就是大好事！"
                ],
                sentiment: "吃瓜"
            ),
            SocialTemplate(
                key: "cn_zhihu_nvidia_aws_msft_cohere",
                platform: .cnCommunity,
                handle: "知乎 · 云计算架构观察",
                content: "为什么说 B 端 AI 战场跟 C 端完全是两个世界？NVIDIA 靠 Nemotron 绑定硬件生态，AWS 靠 Nova 吃透云账单，微软靠 Phi/MAI 霸占办公席位，Cohere 靠 Command A 死磕企业检索——每家都在闷声发大财。",
                minLikes: 8500, maxLikes: 36000, tag: "#企业合作",
                replies: [
                    "B端老兵：C 端天天在 X 上吵谁榜一，B 端 CIO 只在乎数据不出域、SLA 达标和 TCO 最低",
                    "独立实验室视角：所以 \(company) 同时做强模型和 B 端标杆大单，路子走得非常正",
                    "收藏党：太透彻了，发给公司战略部老板看省得他天天追着热搜瞎改规划😂"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "cn_maimai_overnight_price_war",
                platform: .cnCommunity,
                handle: "脉脉 · 某云厂商产品经理",
                content: "惨绝人寰的一周！周二 \(company) 把 \(bestModel) 的推理单价再降一波冲上 AA 性价比第一，周三老板直接把我们定价组拉进小黑屋重算毛利表，连外卖都是边哭边吃的😭",
                minLikes: 9800, maxLikes: 43000, tag: "#价格战",
                replies: [
                    "同行安慰：别哭了兄弟，我们家 API 价格表一个月改了四版，官网前端都写烦了😂",
                    "Infra 老哥：别人靠自研推理优化和低比特量化降本，纯买卡硬拼价格战肯定亏穿",
                    "开发者路过：谢谢各位卷王！我小破站的月度 API 账单已经降到买不起奶茶以下了☕️"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "cn_zhihu_step_yi_strategy",
                platform: .cnCommunity,
                handle: "知乎 · AI创业复盘师",
                content: "聊聊阶跃星辰 Step 和零一万物 Yi 给创业者的启示：在巨头环伺的 2026 年，中小实验室要么在多模态长链路（如 Step-3）做到不可替代，要么把极致推理性价比做到出海第一（如 Yi-Lightning），平庸者没有生存空间。",
                minLikes: 6200, maxLikes: 26500, tag: "#行业格局",
                replies: [
                    "产品负责人：确实，没有鲜明长板的「全能二流模型」现在连 API 路由备用池都进不去",
                    "出海开发：Yi 的低延迟多语言和阶跃的多模态识图都在我们的生产路由里占了一席之地",
                    "投资分析：而像 \(company) 这样能同时在多维度冲顶的头部独立实验室，估值溢价会越来越恐怖"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "cn_maimai_salary_inversion",
                platform: .cnCommunity,
                handle: "脉脉 · 匿名职场人",
                content: "彻底破防了！部门刚招进来的 25 岁 RL 后训练应届博士，总包直接比我这个写了 8 年 Java 后端的 P8 高出 40%，而且入职直接配独立算力卡池……兄弟们现在转行学强化学习还来得及吗🫠",
                minLikes: 15600, maxLikes: 65000, tag: "#薪资爆料",
                replies: [
                    "大实话：时代风口就是这么不讲道理，十年前移动端工程师也这样，现在轮到 AI Infra 和 RL 了",
                    "后端老哥：别焦虑！把 Java 高并发功底拿去写大模型分布式调度和 Agent Harness，照样香得很",
                    "过来人：去 \(company) 这种高速扩张的 AI 公司做工程底座，机会比在传统业务线卷 CRUD 多十倍"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "cn_zhihu_blind_test_truth",
                platform: .cnCommunity,
                handle: "知乎 · 评测工程老炮",
                content: "为什么很多模型在公开刷分榜单上高歌猛进，一上真实盲测就原形毕露？因为数据泄露和针对性 SFT 刷题已经成了行业潜规则，只有像 AA 新版盲测和真实工程仓库才能验出真金！",
                minLikes: 8900, maxLikes: 38500, tag: "#AA榜单",
                replies: [
                    "测试开发：我们公司选模型从来不看发布会 PPT，直接拿过去半年真实的线上工单盲测 500 题",
                    "实测反馈：盲测下来 \(bestModel) 的一次通过率和边界异常处理确实稳坐第一梯队",
                    "吃瓜：某些大厂发布会柱状图纵坐标从 88% 开始画，差点把我看笑了😂"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "cn_maimai_harness_team_boom",
                platform: .cnCommunity,
                handle: "脉脉 · AI产品总监",
                content: "爆料：硅谷和京沪大厂今年都在狂建 Agent Harness 专项组！基座团队训出 \(bestModel) 级别的强模型后，谁能先把工具沙盒、长记忆和自主规划（Lv.\(harnessLevel)）做顺，谁就能收割企业续费。",
                minLikes: 6400, maxLikes: 27800, tag: "#VibeCoding",
                replies: [
                    "全栈工程师：太真实了，现在招懂编译器+沙盒+Prompt编排的复合型工程师比招纯炼丹师还难",
                    "企业采购：我们买单买的是「能自动交活的 Agent」，不是一个只会陪聊的对话框",
                    "内部人：\(company) 早在研发早期就重仓 Harness 路线，现在看简直是神预判👏"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "cn_zhihu_apple_afm_supplychain",
                platform: .cnCommunity,
                handle: "知乎 · 硬件供应链研究员",
                content: "从 Apple AFM 的端云分工看消费电子 AI 未来：30 亿参数端侧负责系统意图路由与隐私摘要，高难推理则开放给顶级云端实验室接入。谁能拿下苹果生态合作，等于直接触达十亿高净值用户。",
                minLikes: 7800, maxLikes: 33500, tag: "#AppleAFM",
                replies: [
                    "果链观察：苹果一贯的作风——绝不让任何单一云供应商卡脖子，一定会引入多模型博弈",
                    "玩家视角：\(company) 只要把隐私零留存、安全审计和低延迟做到极致，绝对是首选伙伴",
                    "普通用户：我只求明年 Siri 别再把「帮我订明天闹钟」听成「播放明天会更好」了😂"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "cn_maimai_sre_launch_night",
                platform: .cnCommunity,
                handle: "脉脉 · \(company) SRE 小哥",
                content: "新模型发版夜实况：AA 横向榜刚一更新，我们网关 QPS 五分钟飙了 9 倍！还好提前上了弹性扩缩容 + PD 分离 + Prefix Caching，P99 延迟纹丝不动，老板刚给全组点了凌晨海鲜粥🦀",
                minLikes: 7100, maxLikes: 31000, tag: "#SRE日常",
                replies: [
                    "同行致敬：发布日零 503 零限流，你们这帮 Infra 兄弟是真神人啊🙇‍♂️",
                    "开发者：怪不得今晚调 \(bestModel) 丝滑得离谱，原来背后有 SRE 兄弟喝咖啡扛流量",
                    "运维老兵：只要不半夜报警把我从床上叫起来，海鲜粥我天天请老板喝哈哈"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "cn_zhihu_sub_economics_2026",
                platform: .cnCommunity,
                handle: "知乎 · SaaS 商业化专家",
                content: "深度算账：为什么 $20 Plus 会员都在亏钱赚吆喝，而 $200 Pro + 按量 API + B 端授权才是大模型公司的真正印钞机？因为重度 Coding Agent 用户的单月推理成本能轻松突破 $150。",
                minLikes: 8400, maxLikes: 36500, tag: "#订阅",
                replies: [
                    "重度用户：不好意思，我就是那个用 $20 会员每个月跑出 $180 API 等值 Token 的羊毛党😅",
                    "商业观察：这也是为什么很多厂动不动弹出「5 小时限流」，不限流真得被码农撸破产",
                    "理性玩家：\(company) 用低成本推理栈撑住合理价格还少限流，留存率自然碾压同行"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "cn_maimai_poach_counteroffer",
                platform: .cnCommunity,
                handle: "脉脉 · 硅谷跳槽日记",
                content: "刚收到 \(topCompetitor) 猎头开出的 1.6 倍现金挖角，拿着 Offer 找 \(company) 老板聊完，公司二话不说批了额外 ESOP 期权包 + 独立 128 卡研究预算——果断留下继续干大事！",
                minLikes: 10900, maxLikes: 47000, tag: "#内推",
                replies: [
                    "研究僧：对于真正想发重磅工作的研究员，128 张不受干扰的独占卡比多给十万现金香多了🔥",
                    "职场老鸟：能爽快给 Counter Offer 说明你在核心架构上不可替代，恭喜大佬！",
                    "大厂社畜：我提离职的时候老板只给我画了张明年晋升的大饼，人与人差距太大了😭"
                ],
                sentiment: "吃瓜"
            ),
            SocialTemplate(
                key: "cn_zhihu_vibe_coding_junior",
                platform: .cnCommunity,
                handle: "知乎 · 计算机系教授",
                content: "这学期带本科生软件工程课有感：以前大家卡在语法报错，现在全班靠 \(bestModel) 一周写出上线级项目，但一问「并发一致性怎么保证」全员沉默——AI 越强，扎实的基础架构教育反而越稀缺。",
                minLikes: 12100, maxLikes: 51000, tag: "#VibeCoding",
                replies: [
                    "资深面试官：太有同感了！最近面试好多候选人 GitHub 满屏酷炫项目，白板手写个 LRU 都写不利索",
                    "大三学生：老师说得对，我现在强制自己先让 AI 讲透设计原理，自己画完状态机再让它生成代码",
                    "工程总监：未来最值钱的是「懂底层原理、又能指挥十个 Coding Agent 协同作战」的超级工程师"
                ],
                sentiment: "热议"
            )
        ]
    }

    // MARK: - Hacker News 硬核辩论 (+14)
    private static func hackerNewsExtendedTemplates(company: String, bestModel: String, topCompetitor: String, harnessLevel: Int) -> [SocialTemplate] {
        [
            SocialTemplate(
                key: "hn_diffusion_vs_ar_debate",
                platform: .hackerNews,
                handle: "systems_skeptic",
                content: "Show HN: 深度剖析 Inception Mercury 等离散扩散语言模型为什么能突破 1000 tok/s——并行迭代去噪彻底打破了自回归的内存带宽墙，但长程因果一致性仍是悬而未决的硬骨头。",
                minLikes: 2800, maxLikes: 11800, tag: "#扩散模型",
                replies: [
                    "dist_ml_eng: 在代码 diff 重写和结构化补全上扩散已经是压倒性体验优势，未来肯定是混合解码架构",
                    "compiler_guy: 配合投机解码，把扩散模型当 Draft Model、\(bestModel) 当 Verifier，两全其美！",
                    "old_lisp_hacker: 1995 年我们在论文里就讨论过非自回归并行生成，终于等到硬件算力把理论变成现实"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "hn_aa_pareto_economics",
                platform: .hackerNews,
                handle: "token_economist",
                content: "Artificial Analysis 最有价值的图表不是单科最高分，而是对数坐标下的价格-智力帕累托前沿：\(company) 把同一智力的推理成本砍掉一个数量级，直接解锁了过去算不过账的 Agent 场景。",
                minLikes: 2400, maxLikes: 10400, tag: "#AA榜单",
                replies: [
                    "startup_founder: 完全同意！我们把 20 步复杂工作流迁到帕累托前沿模型后，单客毛利从 -15% 翻正到 +68%",
                    "ml_ops: 而且必须按 3:1 输入输出加权混合价算，很多厂商把输入标极低却在输出价上悄悄收割",
                    "quant_eng: Mini / Flash 模型越级吊打老旗舰的曲线，堪称软件界的摩尔定律"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "hn_ttft_thinking_tradeoff",
                platform: .hackerNews,
                handle: "latency_purist",
                content: "推理模型的「隐藏思考耗时」正在摧毁软件交互延迟标准：当你为一个简单 API 调用等上 25 秒时，150 tok/s 的后续输出速度毫无意义。行业必须标准化端到端 P95 响应指标。",
                minLikes: 2600, maxLikes: 11200, tag: "#AA榜单",
                replies: [
                    "api_builder: 正解！我们在网关层做了自动路由：简单意图走 0.3s TTFT 极速档，难题才进长思维链",
                    "ux_engineer: 流式输出可读思考摘要能显著缓解用户焦虑，但根本解法还是自适应思考深度",
                    "perf_nerd: \(bestModel) 的低 TTFT + 可控 reasoning_effort 参数是目前体验最舒服的工程实践"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "hn_antitrust_acqhires",
                platform: .hackerNews,
                handle: "antitrust_reader",
                content: "巨头用「数十亿美元非独家授权 + 整体挖走核心团队」绕过反垄断并购审查，本质上是在摧毁独立创业生态。监管层终于立案调查，希望这次别只是罚点零花钱了事。",
                minLikes: 3100, maxLikes: 13500, tag: "#M&A",
                replies: [
                    "founder_bay: 最受伤的是被留在空壳里的早期普通员工和跟投小 VC，期权瞬间变废纸",
                    "econ_phd: 如果允许云巨头把所有挑战者买光，API 定价很快就会回到垄断高价时代",
                    "oss_dev: 这也是为什么我们需要 \(company) 这样财务独立的强力玩家和繁荣的开源社区"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "hn_apple_pcc_audit",
                platform: .hackerNews,
                handle: "crypto_auditor",
                content: "花了一个周末审阅 Apple AFM Private Cloud Compute 的公开验证镜像：无持久化存储 + 硬件级远程证明确实做到了目前云端隐私推理的工程天花板，哪怕你不喜欢封闭生态也得服气。",
                minLikes: 2950, maxLikes: 12900, tag: "#AppleAFM",
                replies: [
                    "sec_arch: 相比之下，某些 AI 创业公司连租户隔离都没做好就敢吹企业级隐私，差距太大",
                    "ios_hacker: 缺点是端侧小模型能力天花板明显，复杂任务还是得授权转发给 \(company) 这种云端旗舰",
                    "privacy_first: 希望 Confidential Computing 机密计算能尽快成为全行业云推理标配"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "hn_aws_cohere_enterprise",
                platform: .hackerNews,
                handle: "boring_tech_cto",
                content: "HN 上大家总在追最炫的新模型，但现实里我们银行和供应链系统一半跑在 AWS Nova 和 Cohere Command A 上，另一半核心逻辑走 \(company) 私有化部署——稳定、合规、可审计比热搜重要一万倍。",
                minLikes: 2200, maxLikes: 9600, tag: "#企业合作",
                replies: [
                    "fintech_vp: 真正签百万美元支票的客户，最怕的是供应商明天突然偷偷换权重导致线上回归崩盘",
                    "devops_gray: 固定版本快照 + 12 个月弃用预警期，谁把这两点做好谁就能拿走 B 端江山",
                    "sre_lead: \(company) 承诺的 99.95% SLA 和零数据留存协议确实帮我们省了三个月法务扯皮"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "hn_distillation_copyright",
                platform: .hackerNews,
                handle: "ip_law_dev",
                content: "小模型蒸馏大模型的合成数据争议彻底引爆：用闭源旗舰 API 的输出去批量训自家低价 Mini 模型，在法律上算合理使用还是违约窃取？各大实验室已经在条款里互相亮剑了。",
                minLikes: 2700, maxLikes: 11900, tag: "#安全",
                replies: [
                    "ml_irony: 拿全人类公开网页训练的巨头，突然开始义正词严控诉别人蒸馏自己的输出，这太讽刺了😂",
                    "data_scientist: 真正厉害的实验室早就转向形式化验证器（数学/编译器）自产合成数据，根本不用抄别家",
                    "oss_fan: 像 NVIDIA Nemotron 那样直接把合成数据集开源，才是格局打开的打法"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "hn_esop_tax_trap",
                platform: .hackerNews,
                handle: "silicon_cpa",
                content: "给所有刚拿 AI 独角兽高额期权 Offer 的工程师一个忠告：搞清楚 ISO/NSO 行权窗口、AMT 税和 409A 估值，别等离职 90 天内掏不出几十万美元行权税而被迫放弃干了四年的期权。",
                minLikes: 3400, maxLikes: 14800, tag: "#内推",
                replies: [
                    "early_eng: 强烈建议入职前问清楚有没有 10 年离职行权期和定期二级市场 Tender Offer！",
                    "founder_fair: 现代头部实验室（比如 \(company)）开始提供灵活回购和更友好行权条款，这是留住人才的正道",
                    "eu_dev: 看完美国期权税法，突然觉得我们欧洲多给点现金少画点饼也没那么糟哈哈"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "hn_safety_eval_theater",
                platform: .hackerNews,
                handle: "security_realist",
                content: "许多大厂的 AI 安全白皮书正在沦为「合规剧场」：一方面发 200 页哲学宣言讨论百年后毁灭人类，另一方面连最基础的 Prompt Injection 导致 Agent 删库漏凭证都防不住。",
                minLikes: 3200, maxLikes: 14100, tag: "#安全",
                replies: [
                    "appsec_eng: 终于有人说真话了！当下最紧迫的安全问题是沙盒隔离、最小权限原则和工具调用二次确认",
                    "redteam_pro: 监管伦理调查如果只看 PPT 宣言不测真实攻防表现，根本筛不出偷工减料的厂商",
                    "harness_arch: 这也是为什么 \(company) 把沙盒权限和红队自动化直接焊死在 Agent Harness 底层"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "hn_phi_small_models_win",
                platform: .hackerNews,
                handle: "edge_compiler",
                content: "Microsoft Phi-4 和一系列 7B–14B 过训练小模型证明了一件事：如果你只为了做分类、提取 JSON 或本地代码补全，调用万亿参数巨兽纯属拿火箭送外卖。",
                minLikes: 2350, maxLikes: 10100, tag: "#开源",
                replies: [
                    "backend_rust: 我们把 70% 的简单请求拆给本地小模型，只把 30% 硬骨头路由给 \(bestModel)，总账单降了 80%",
                    "ml_eng: 教科书级级联推理架构（Cascading Router），延迟更低、成本更省、故障面更小",
                    "laptop_dev: 能在断网高铁上跑 40 tok/s 辅助写代码，这就是小模型的终极魅力"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "hn_vibe_coding_maintenance",
                platform: .hackerNews,
                handle: "graybeard_dev",
                content: "我们接手了一个全靠 Vibe Coding 三周写出来的创业项目代码库：功能居然全都能跑，但里面有 4 套互不兼容的状态管理库和 17 个重复写的日期格式化函数……代码审查永远不会失业。",
                minLikes: 3900, maxLikes: 17200, tag: "#VibeCoding",
                replies: [
                    "staff_swe: 哈哈哈哈太真实了！AI 写代码的速度是人类十倍，制造架构债的速度也是十倍",
                    "agent_fan: 给它配一份严格的架构约束文档 + 自动化 CI Linter，\(bestModel) 写出来的代码其实比很多外包干净得多",
                    "pm_lurker: 只要能比竞争对手早三个月验证市场活下来，拿了 A 轮再花钱重构也值啊！"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "hn_open_weights_commoditize",
                platform: .hackerNews,
                handle: "commoditize_comp",
                content: "DeepSeek、Qwen3、Kimi K2、Llama 4、Nemotron 轮番免费放开源旗舰，彻底把纯基座文本生成打成了水电煤。未来闭源实验室的溢价只能来自极速低价推理集群、原生多模态与顶级 Agent 产品。",
                minLikes: 2850, maxLikes: 12400, tag: "#开源",
                replies: [
                    "strategy_nerd: 经典「互补品商品化」法则！模型权重开源化，反而让算力优化和企业级 Harness 更值钱",
                    "indie_saas: 只要开源永远紧咬闭源屁股后面 3 个月，闭源巨头就再也不敢把 API 涨回天价",
                    "player_observer: \(company) 这波闭源旗舰+开源生态+多产品线并行，格局明显比纯卖接口高一层"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "hn_blind_bench_gaming",
                platform: .hackerNews,
                handle: "stat_rigor",
                content: "警惕某些厂商专门针对盲测竞技场做「迎合式微调」：满屏 Emoji、超长 Markdown 列表、疯狂夸奖用户提问深刻——人类盲测投票率瞬间暴涨，真拿去修生产 Bug 却一塌糊涂。",
                minLikes: 3500, maxLikes: 15600, tag: "#盲测翻车",
                replies: [
                    "eval_nerd: 「谄媚偏差」(Sycophancy Bias) 是人类盲测最大的死穴，所以必须结合自动代码/数学可验证基准！",
                    "dev_tired: 每次看到模型回复「这是一个极具洞察力的绝妙问题！🚀」我都想一巴掌拍死它😂",
                    "aa_reader: 这也是为什么 Artificial Analysis 把真实 Coding 和 Math 自动化评分放进综合指数权重里"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "hn_c_compiler_vs_1t_llm",
                platform: .hackerNews,
                handle: "minimalist_unix",
                content: "今天用 \(bestModel) 在 90 秒内帮我排查完一个折磨我两天的 Linux eBPF 校验器报错。作为用了三十年 Vim 的老顽固，我不得不承认：只要不强行塞进弹窗广告，这确实是革命性工具。",
                minLikes: 2650, maxLikes: 11600, tag: "#SWE实战",
                replies: [
                    "kernel_dev: eBPF verifier 报错信息向来像天书，大模型能一口指出寄存器边界证明缺口是真的神",
                    "cli_lover: 只要有纯终端 CLI 工具 + 极速响应，哪怕最硬核的 Unix 老兵也会真香",
                    "unix_fan: 终于有一个不是靠营销吹出来的真实生产力案例了，点赞！"
                ],
                sentiment: "热议"
            )
        ]
    }

    // MARK: - r/LocalLLaMA 开源与本地党 (+14)
    private static func redditExtendedTemplates(company: String, bestModel: String, topCompetitor: String, harnessLevel: Int) -> [SocialTemplate] {
        [
            SocialTemplate(
                key: "rd_nemotron_open_joy",
                platform: .reddit,
                handle: "u/green_team_local",
                content: "NVIDIA 刚放出的 Llama-Nemotron Ultra 权重 + 完整后训练合成数据集简直是开源圈圣诞节！压成 Q4 塞进本地机器跑推理链，老黄这回真没藏私 🟢🔥",
                minLikes: 3100, maxLikes: 13800, tag: "#开源",
                replies: [
                    "u/dataset_hoarder: 权重我会换，但那套清洗好的合成推理数据集才是无价之宝，连夜拉下来备份！",
                    "u/vram_poor: 啥时候把 32B/70B 蒸馏版也一起发了，我双 3090 已经等不及了",
                    "u/cuda_realist: 老黄：免费送最强开源模型 -> 你们全得买 5090/RTX Pro 显存升级，赢麻了😂"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "rd_phi4_laptop_beast",
                platform: .reddit,
                handle: "u/thinkpad_local",
                content: "在我的旧款无独显轻薄本上跑 Microsoft Phi-4 Q4_K_M，纯 CPU 居然飚出 22 tok/s，离线写 Python 脚本和解高数题准确到离谱——小模型过训练真是黑魔法！",
                minLikes: 2700, maxLikes: 12100, tag: "#开源",
                replies: [
                    "u/train_commuter: 通勤地铁没信号时拿它刷 LeetCode 和查文档简直神体验",
                    "u/math_nerd: 14B 体积打出两年前 70B 的推理水平，数据合成质量真是质的飞跃",
                    "u/hybrid_user: 本地小事找 Phi-4，超大仓库重构切 \(bestModel) API，完美分工"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "rd_qwen3_deepseek_v4_bench",
                platform: .reddit,
                handle: "u/local_eval_king",
                content: "熬通宵在自家 4 卡机架上跑完 Qwen3、DeepSeek V4/R1、Llama 4 和 \(company) 开源档的全套本地量化基准！总结：开源生态已经把闭源中端模型彻底干碎了。",
                minLikes: 4200, maxLikes: 18900, tag: "#AA榜单",
                replies: [
                    "u/bartowski_fan: 感谢大佬自费电费跑完这么细的 perplexity 和代码通过率对比表格🙇‍♂️",
                    "u/oss_forever: 现在闭源模型如果不做到全宇宙顶尖或者极致便宜，根本没人愿意付费了",
                    "u/selfhost_bro: 看到 \(company) 的开源版本抗量化表现这么稳，立刻下载进 Ollama！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "rd_mercury_open_weights_plz",
                platform: .reddit,
                handle: "u/diffusion_dreamer",
                content: "看完 Inception Mercury 1000 tok/s 扩散模型演示我彻底坐不住了！求求开源界哪位神仙赶紧复现一个能跑在消费级 24GB 显卡上的开源 Diffusion LLM 权重吧🙏⚡️",
                minLikes: 3500, maxLikes: 15600, tag: "#扩散模型",
                replies: [
                    "u/arxiv_daily: 已经有高校实验室放出 8B 开源离散扩散基座了，代码补全速度确实恐怖",
                    "u/llama_cpp_dev: 坐等 llama.cpp 合并扩散采样器后端，到时候本地党直接原地起飞",
                    "u/skeptic_ml: 提醒一下扩散模型的 KV Cache 复用方式和自回归不同，长上下文显存还得再优化"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "rd_reasoning_90s_wrong",
                platform: .reddit,
                handle: "u/overthink_meme",
                content: "本地跑某开源推理模型问「今天周三，前天的明天是星期几」，它先是在 `<think>` 里自我怀疑了 90 秒、画了三张真值表，最后极其自信地回答「星期五」……我直接把电源拔了🤣",
                minLikes: 5600, maxLikes: 24800, tag: "#推理翻车",
                replies: [
                    "u/cot_watcher: 经典「本来第一秒就想对了，结果非要反复验证把自己绕晕」综合征😂",
                    "u/quant_tip: 检查一下是不是量化太狠（Q2/Q3）或者 temperature 设高了，推理链最怕精度崩塌",
                    "u/player_fan: 拿 \(bestModel) 试了一遍，1.2 秒秒答周二，看来后训练防死循环调得真好"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "rd_hunyuan_yi_step_local",
                platform: .reddit,
                handle: "u/asia_weights_fan",
                content: "别只盯着欧美权重！把腾讯混元开源大 MoE、零一万物 Yi 和阶跃星辰多模态权重塞进本地测试了一轮，中英双语指令遵循和识图细节惊艳到我了！",
                minLikes: 2400, maxLikes: 10900, tag: "#开源",
                replies: [
                    "u/multilingual_dev: 做亚太本地化项目简直是救星，英文权重转中文总有一股机翻味",
                    "u/vision_local: 阶跃的视觉编码器解析密集表格和截图文字的准确率真的顶",
                    "u/hf_downloader: 我家 8TB NAS 硬盘已经被今年源源不断的新开源权重塞满了😭"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "rd_mini_beats_70b_old",
                platform: .reddit,
                handle: "u/vram_minimalist",
                content: "恍如隔世！两年前为了在本地跑出像样点的代码补全，我咬牙配了双卡 48G 显存；今年一个 12B 小模型塞进单张二手旧卡，写代码直接把当年的 70B 老旗舰按在地上打。",
                minLikes: 3800, maxLikes: 16800, tag: "#价格战",
                replies: [
                    "u/gpu_collector: 这就是我永远只买性价比二手卡不冲溢价新卡的原因，软件算法一年顶三年硬件",
                    "u/pretrain_nerd: 高质量合成代码语料 + 极致退火配方的威力，简直像给小模型开了智",
                    "u/api_switcher: 云端 \(company) 轻量档也是同理，又便宜又聪明，本地党都要动摇了"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "rd_llama4_context_ram",
                platform: .reddit,
                handle: "u/context_hoarder",
                content: "尝试在本地把 Llama 4 Scout 拉到超长上下文窗口，结果模型权重才占 60GB，KV Cache 一瞬间吃掉我 140GB 内存直接触发 Linux OOM Killer 把我桌面环境杀没了💀",
                minLikes: 3300, maxLikes: 14500, tag: "#显存党",
                replies: [
                    "u/kv_quant_hero: 赶紧开启 Q4_0 KV Cache 量化 + FlashAttention，显存占用立减 70%！",
                    "u/mla_believer: 所以大家现在才这么吹 MLA 隐空间压缩，长上下文没有 KV 压缩根本跑不动",
                    "u/linux_victim: 经典 OOM Killer 永远精准击杀你的浏览器和桌面，唯独留着报错终端嘲笑你😂"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "rd_blind_test_hype_bust",
                platform: .reddit,
                handle: "u/no_more_hype",
                content: "r/LocalLLaMA 铁律：永远别信发布会首日 X 网红吹上天的「颠覆 AGI」宣传帖！等 48 小时看社区独立盲测 + GGUF 实跑结果，今年至少有三款网红模型首日吹爆、三天现原形。",
                minLikes: 4900, maxLikes: 21500, tag: "#盲测翻车",
                replies: [
                    "u/skeptic_ml: 唯二让我服气的指标：1. 我自己私有代码库里的修 Bug 实测 2. Artificial Analysis 盲测更新",
                    "u/eval_veteran: \(bestModel) 刚发的时候我也怀疑过，亲自拿十个历史棘手 Issue 跑完彻底真香了",
                    "u/meme_enjoyer: 发布会第一天：AGI 已来！发布会第三天：怎么连 JSON 括号都配不平？🤡"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "rd_kimi_k2_tool_local",
                platform: .reddit,
                handle: "u/agent_homelab",
                content: "用量化版 Kimi K2 搭了一套纯本地断网家居+代码代理，连着调用了 14 个本地 MCP 工具没出错一次——开源权重终于在 Agent 稳定度上追平顶级闭源了！",
                minLikes: 2950, maxLikes: 13200, tag: "#开源",
                replies: [
                    "u/home_assistant: 卧槽接进 Home Assistant 岂不是彻底隐私无云端？求一份 Docker Compose 配置！",
                    "u/mcp_fan: 只要工具调用不幻觉参数名，本地 Agent 的可玩性瞬间拉满",
                    "u/hybrid_arch: 日常家居走本地开源，复杂工作流切 \(company) Lv.\(harnessLevel) Harness，爽爆"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "rd_ernie_open_surprise",
                platform: .reddit,
                handle: "u/unexpected_oss",
                content: "今年最大的反转之一：谁能想到曾经最坚持闭源的大厂百度文心 ERNIE 也把权重开源了！拉下来跑了一遍中文历史、古诗词和逻辑题，表现远超预期。",
                minLikes: 2600, maxLikes: 11400, tag: "#开源",
                replies: [
                    "u/oss_wins: 事实证明一旦行业进入开源飞轮，坚持死守封闭高价的壁垒根本挡不住开发者用脚投票",
                    "u/cn_learner: 拿它做中文学习伴侣和长文润色特别地道，比纯英文基座强太多了",
                    "u/hf_watcher: 2026 HuggingFace 热门榜简直成了全球大厂开源军备竞赛现场🔥"
                ],
                sentiment: "热议"
            ),
            SocialTemplate(
                key: "rd_esop_oss_maintainer",
                platform: .reddit,
                handle: "u/oss_dev_hired",
                content: "喜报分享！我在社区维护了半年推理量化插件和 PR，昨天居然直接收到了 \(company) 研发中心的内推直通 Offer！感谢 r/LocalLLaMA 老哥们一直以来的 Issue 反馈和 PR Review 🎉",
                minLikes: 4700, maxLikes: 20800, tag: "#内推",
                replies: [
                    "u/community_mod: 实至名归！你写的那个量化核函数救了全版块几万个显存党的命，恭喜大佬！",
                    "u/recruiter_note: 开源 GitHub 提交记录就是最好的简历，比刷 500 道八股算法题管用一万倍",
                    "u/oss_dreamer: 别忘了入职以后继续帮我们把 \(bestModel) 的开源适配做得更丝滑啊哈哈❤️"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "rd_ma_fear_oss_kill",
                platform: .reddit,
                handle: "u/worried_oss_fan",
                content: "每次看到一家优秀开源初创实验室被巨头高价并购，我就慌得一批——历史经验告诉我们，被吞并之后大概率下一代权重就变闭源专供自家云了……",
                minLikes: 3200, maxLikes: 14100, tag: "#M&A",
                replies: [
                    "u/archiver_bot: 放心，只要以前发过的 Apache/MIT 权重在社区手里，谁也收不回去！",
                    "u/optimist_ml: 倒下一家开源初创，马上会有三家新实验室为了抢开发者心智继续开源",
                    "u/player_watcher: 希望 \(company) 壮大之后千万别忘初心，继续给开源社区留一条活路🙏"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "rd_local_electricity_wife",
                platform: .reddit,
                handle: "u/garage_cluster",
                content: "车库里 8 张卡满载跑了一个月 LoRA 微调，今天电网账单寄到家，老婆盯着上面的数字问我是不是在车库里偷偷开了一家烘焙面包房😂",
                minLikes: 5100, maxLikes: 22900, tag: "#显存党",
                replies: [
                    "u/solar_homelab: 赶紧给车库装套屋顶光伏，对外宣称「绿色家庭科研实验室」就过关了☀️",
                    "u/api_realist: 兄弟，你这一个月电费够买 \(company) API 跑一整个季度的旗舰模型了哈哈",
                    "u/winter_hero: 坚持到冬天把排风管接进客厅，直接省下全屋暖气费，净赚！（狗头）"
                ],
                sentiment: "吐槽"
            )
        ]
    }

    // MARK: - GitHub Issues / PR / RFC (+12)
    private static func githubExtendedTemplates(company: String, bestModel: String, topCompetitor: String, harnessLevel: Int) -> [SocialTemplate] {
        [
            SocialTemplate(
                key: "gh_aa_harness_eval_pr",
                platform: .github,
                handle: "pr #13104",
                content: "feat(eval): 完整复现 Artificial Analysis 横向多维基准脚本（含 P50/P95 TTFT 首字延迟、有效输出 TPS 与 3:1 混合价格计算），欢迎各实验室提交自动化 CI 评测！",
                minLikes: 2400, maxLikes: 10800, tag: "#AA榜单",
                replies: [
                    "@maintainer_eval: 代码极干净！已经跑通 \(bestModel) 和 20+ 主流模型回归验证，合入 main！",
                    "@perf_reviewer: 建议把推理模型的 `thinking_tokens` 耗时与正文生成速度拆分统计，避免误导",
                    "@dev_user: 终于有一键本地复现 AA 横向对比表的开源工具了，Star 点爆⭐"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "gh_think_tag_stream_bug",
                platform: .github,
                handle: "issue #13482",
                content: "Bug: 当推理模型输出超长 `<think>` 思维链超过 16K Token 时，前端流式 SSE 解析器因缓冲溢出崩溃——建议官方 SDK 原生拆分 `reasoning_content` 与 `content` 字段！",
                minLikes: 1650, maxLikes: 7400, tag: "#推理优化",
                replies: [
                    "@sdk_core: 收到！已在 v2.4 SDK 把 `delta.reasoning_content` 独立成标准流式字段，兼容 o3/R1/\(bestModel)",
                    "@frontend_fix: 顺便给折叠思考框加个实时耗时计时器，用户体验立马提升一个档次",
                    "@indie_dev: 救命，刚在线上遇到一模一样的 SSE 截断 Bug，升级新 SDK 立刻好了！"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "gh_diffusion_backend_rfc",
                platform: .github,
                handle: "discussion #4820",
                content: "RFC: 如何在开源推理引擎中统一支持非自回归 Diffusion LLM（如 Inception Mercury 范式）的块级并行去噪调度与显存复用？欢迎引擎开发者来拍砖！",
                minLikes: 2900, maxLikes: 13200, tag: "#扩散模型",
                replies: [
                    "@sglang_committer: 核心难点在动态去噪步数下的 Continuous Batching 组批，已有初步设计文档",
                    "@cuda_author: 只要把双向注意力块掩码和 FlashAttention 融合好，消费卡也能跑出 400+ tok/s",
                    "@future_watcher: 见证历史贴留名！就像当年 PagedAttention RFC 一样，这帖子两年后会封神🔥"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "gh_multi_provider_router",
                platform: .github,
                handle: "pr #13950",
                content: "feat(router): 一次性补全全球 22 家模型厂商适配器！新增 AWS Nova、Cohere Command A、NVIDIA Nemotron、Microsoft Phi/MAI、文心 X1、混元 T1、阶跃 Step、零一 Yi、Apple AFM 与 \(company) 自动熔断路由！",
                minLikes: 3800, maxLikes: 16900, tag: "#开源",
                replies: [
                    "@cto_oss: 太强了！现在按「最低价格 / 最低 TTFT / 最高编程分」一键切路由，彻底告别厂商锁定",
                    "@sre_happy: 内置 429/503 自动毫秒级降级切流，昨晚竞品宕机我们线上 0 报错👏",
                    "@contributor: 下个 PR 准备把实时 AA 性价比权重接进来做动态流量分配！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "gh_mcp_sandbox_security",
                platform: .github,
                handle: "issue #14112",
                content: "Security Advisory: 发现多个第三方 MCP Server 插件存在命令注入风险，恶意网页内容可诱导 Coding Agent 执行未授权 Shell 命令！强烈建议强制启用最小权限沙盒！",
                minLikes: 3100, maxLikes: 14200, tag: "#安全",
                replies: [
                    "@sec_lead: 感谢负责任披露！已发布 CVE 补丁并在 Agent Harness 中强制开启高危命令二次审批",
                    "@dev_scared: 吓得我赶紧把本地 MCP 插件的写文件权限全缩回到项目子目录里了😱",
                    "@enterprise_sec: 这就是为什么企业级客户极度看重 \(company) 的原生红队沙盒审计"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "gh_ttft_streaming_opt",
                platform: .github,
                handle: "pr #14288",
                content: "perf(gateway): 优化长提示词分块预填充（Chunked Prefill）与连接池复用，调用 \(bestModel) 的 P95 首字延迟 TTFT 实测从 1.15s 压低至 0.34s！",
                minLikes: 1950, maxLikes: 8600, tag: "#低延迟",
                replies: [
                    "@voice_app_dev: 升级完新版本语音机器人终于不再抢话卡顿了，作者牛逼！",
                    "@infra_reviewer: 顺手加上 HTTP/3 QUIC 支持的话跨国链路的握手延迟还能再少 80ms",
                    "@saas_eng: 0.34 秒首字响应配上高吞吐，这手感已经跟本地原生软件没区别了⚡️"
                ],
                sentiment: "硬核"
            ),
            SocialTemplate(
                key: "gh_license_change_drama",
                platform: .github,
                handle: "discussion #5109",
                content: "某网红模型仓库在被巨头并购后悄然把开源协议从 Apache 2.0 改成「月活超百万强制商业付费」，评论区两小时炸出 600 楼抗议——开源信任一旦透支就再也回不来了。",
                minLikes: 4400, maxLikes: 19500, tag: "#M&A",
                replies: [
                    "@foss_lawyer: 经典「先靠开源吸干社区 PR 贡献，收编之后立刻关门收费」剧本，社区立刻 Fork！",
                    "@startup_cto: 还好我们在生产路由保留了 \(company) 和真 Apache 2.0 开源权重的无缝切换能力",
                    "@oss_veteran: 永远在选型第一天检查 `LICENSE` 文件里的隐藏商业限制条款！"
                ],
                sentiment: "争议"
            ),
            SocialTemplate(
                key: "gh_mlx_metal_4bit_pr",
                platform: .github,
                handle: "pr #14602",
                content: "feat(mlx): 为 Apple Silicon 统一内存新增异步 Metal 4-bit 矩阵反量化核函数，本地跑 Qwen3、Phi-4 与 \(company) 开源权重速度再涨 38%，风扇几乎不转！",
                minLikes: 2750, maxLikes: 12100, tag: "#开源",
                replies: [
                    "@mac_dev: 实测 M4 Max 跑 32B 模型冲上 48 tok/s，端侧开发体验封神了🍎🔥",
                    "@metal_guru: 利用 SIMD-group matrix 指令把访存带宽利用率干到了 87%，艺术品级代码",
                    "@student_mac: 宿舍断网也能丝滑跑本地代码助手，给贡献者献上膝盖！"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "gh_swe_agent_harness_oss",
                platform: .github,
                handle: "pr #14890",
                content: "开源了一套轻量级 Agent Harness 评测套件：自动拉起隔离 Docker 容器跑真实 GitHub Issue 修复，实测 \(bestModel) 在 Lv.\(harnessLevel) 编排下一次解决率飙升至新高！",
                minLikes: 3300, maxLikes: 14600, tag: "#VibeCoding",
                replies: [
                    "@swe_researcher: 终于不用手动配几十个 Python 依赖环境了，一键跑完跨仓库真实回归测试",
                    "@qa_lead: 拿去测我们公司内部私有 Rust 仓库居然自动修掉了 6 个陈年边界 Bug！",
                    "@builder: 这才是硬核评测，把那些只会背公开题库的模型直接照出原形👍"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "gh_cohere_aws_sdk_parity",
                platform: .github,
                handle: "issue #15021",
                content: "Feature Request: 统一 Cohere Command A 引文元数据、AWS Nova Converse API 与 \(company) 工具调用返回格式，不然我们多云企业应用里全是 `if/else` 兼容胶水代码😭",
                minLikes: 1450, maxLikes: 6400, tag: "#企业合作",
                replies: [
                    "@sdk_maintainer: 非常痛的痛点！正在推进 v3 统一 Citation & Tool Schema 规范，欢迎参与草案评审",
                    "@cloud_dev: 真希望所有大模型厂商能坐下来定一个像 SQL 一样稳定的跨云标准接口",
                    "@player_fan: 点赞 \(company) 至少把 OpenAI 兼容层和原生扩展字段都做得很规范，省了我半周活"
                ],
                sentiment: "吐槽"
            ),
            SocialTemplate(
                key: "gh_cost_guardrail_plugin",
                platform: .github,
                handle: "pr #15310",
                content: "feat(billing): 新增 Agent 循环 Token 熔断器与单次任务成本上限插件！再也不怕半夜 Vibe Coding 失控烧穿信用卡，超额前自动暂停并推送告警！",
                minLikes: 2850, maxLikes: 12700, tag: "#价格战",
                replies: [
                    "@burned_once: 要是你上周发这个 PR，我就不会睡一觉起来痛失 $380 API 账单了😭",
                    "@indie_dev: 建议再加一个自动降级规则：预算烧过 70% 自动从旗舰切到 \(company) 极速性价比档！",
                    "@maintainer: 好主意！降级路由已加入 Milestone，欢迎提 PR 一起共建🔥"
                ],
                sentiment: "爆火"
            ),
            SocialTemplate(
                key: "gh_open_telemetry_llm",
                platform: .github,
                handle: "pr #15540",
                content: "feat(otel): 完整接入 OpenTelemetry LLM 可观测性埋点——实时追踪每个模型的 TTFT、思考链占比、缓存命中率与单次请求成本，生产环境排障一目了然！",
                minLikes: 2100, maxLikes: 9300, tag: "#企业合作",
                replies: [
                    "@sre_architect: 接进 Grafana 面板以后一眼看出 Prompt Caching 帮我们省了 54% 账单，老板大喜！",
                    "@backend_eng: 终于不用靠 `print` 打时间戳猜到底是网络慢还是模型思考慢了",
                    "@devops_pro: 2026 做 AI 应用没有全链路 Token 可观测性，跟闭着眼睛开车没区别👍"
                ],
                sentiment: "硬核"
            )
        ]
    }

    // MARK: - Dynamic Contextual Community Replies (楼中楼热评引擎)
    static func contextualReplies(for tag: String?, company: String, bestModel: String) -> [String] {
        let normalized = (tag ?? "").lowercased()

        if normalized.contains("aa") || normalized.contains("榜单") || normalized.contains("跑分") || normalized.contains("速度") || normalized.contains("盲测") || normalized.contains("延迟") {
            let variants: [[String]] = [
                [
                    "热评：刚去 Artificial Analysis 刷了一遍横向对比表，\(bestModel) 的价格-智力曲线确实稳居前沿🔥",
                    "代码老哥：别光看纸面综合分，首字延迟 TTFT 和实测代码通过率才是硬通货",
                    "吃瓜路人：某竞品公关今晚怕是要连夜加班画新的对比柱状图了😂"
                ],
                [
                    "评测党：亲测有效！把 \(bestModel) 拉进私有盲测集跑了一轮，性价比和速度完全没虚标",
                    "架构师：现在选型只看帕累托左上角，又贵又慢的老旗舰真的该退场了",
                    "围观群众：\(company) 这迭代速度太卷了，隔壁大厂周末又别想放假了🍿"
                ]
            ]
            return variants.randomElement() ?? variants[0]
        }

        if normalized.contains("价格") || normalized.contains("降价") || normalized.contains("性价比") || normalized.contains("账单") || normalized.contains("省钱") || normalized.contains("溢价") {
            let variants: [[String]] = [
                [
                    "独立开发：API 单价卷成白菜价，最大赢家永远是我们写应用的开发者💸🔥",
                    "财务视角：底层推理栈 + Prefix Caching 没做到位的话，跟着打价格战只会流血亏损",
                    "羊毛党：已经把主力流量全切到 \(company) 网关，月账单直接砍半真香！"
                ],
                [
                    "SaaS 老板：同等智力下谁便宜 30% 我就立刻切谁，开发者忠诚度就是这么现实😂",
                    "Infra 老兵：这哪是单纯价格战，拼的是 FP4 量化、MLA 压缩和自研算力的硬功夫",
                    "学生党：现在花两杯咖啡的钱就能跑完一整个毕业设计，放在两年前不敢想🙏"
                ]
            ]
            return variants.randomElement() ?? variants[0]
        }

        if normalized.contains("开源") || normalized.contains("gguf") || normalized.contains("量化") || normalized.contains("本地") || normalized.contains("ollama") || normalized.contains("mlx") || normalized.contains("lora") {
            let variants: [[String]] = [
                [
                    "显存党：模型刚发 20 分钟 GGUF Q4 量化版就出来了，开源社区执行力永远的神！",
                    "极客玩家：已经塞进本地工作站跑起来了，断网写代码的感觉太爽了✨",
                    "技术观察：\(company) 这波开源口碑直接拉满，GitHub Star 涨得比股价还猛🚀"
                ],
                [
                    "开源布道者：闭源围墙越砌越高，开源生态反而越卷越强，技术平权万岁！",
                    "Mac 用户：请问 MLX 4-bit 版本适配了吗？128G 统一内存已经准备就绪",
                    "生产运维：涉密业务本地跑开源权重，复杂攻坚走 \(bestModel) 商业 API，完美组合"
                ]
            ]
            return variants.randomElement() ?? variants[0]
        }

        if normalized.contains("企业") || normalized.contains("合作") || normalized.contains("b端") || normalized.contains("大单") || normalized.contains("采购") || normalized.contains("sla") || normalized.contains("生态") {
            let variants: [[String]] = [
                [
                    "B端老兵：大客户签支票只认三件事——零数据留存、99.95% SLA 和稳健现金流",
                    "投资人视角：拿下顶级标杆企业年框合同，\(company) 的 ARR 含金量直接上一个台阶📈",
                    "售前同学：客户法务审完红队报告和隐私协议一次过，这单签得太丝滑了🎉"
                ],
                [
                    "CIO 笔记：多模型招标已经成为五百强标配，\(company) 在综合拥有成本上优势明显",
                    "运维值班：大单进来了，SRE 兄弟们今晚把弹性扩容阈值调高一点保平安☕️",
                    "行业吃瓜：能从传统云巨头嘴里抢下大单，说明 \(bestModel) 的实战口碑真的硬"
                ]
            ]
            return variants.randomElement() ?? variants[0]
        }

        if normalized.contains("m&a") || normalized.contains("并购") || normalized.contains("收购") || normalized.contains("反垄断") {
            let variants: [[String]] = [
                [
                    "华尔街吃瓜：算力通胀加速淘汰赛，腰部实验室融不到下一轮只能排队找买家🍿",
                    "法律观察：欧美反垄断机构现在紧盯巨头变相收购，监管审查越来越不好糊弄了⚖️",
                    "行业老兵：能保持独立、靠真实收入反哺研发的 \(company) 反而成了稀缺筹码"
                ],
                [
                    "前创业员工：并购最怕反向人才收购，核心团队套现，普通员工只剩 N+1 毕业🫠",
                    "分析师：整合完多模态与垂直工具链之后，头部格局基本彻底定型了",
                    "吃瓜群众：坐等明天开盘科技板块和二级市场老股报价怎么反应📈"
                ]
            ]
            return variants.randomElement() ?? variants[0]
        }

        if normalized.contains("安全") || normalized.contains("红队") || normalized.contains("越狱") || normalized.contains("对齐") || normalized.contains("监管") || normalized.contains("合规") {
            let variants: [[String]] = [
                [
                    "红队白帽：实战压测了半小时没绕过安全护栏，而且正常写代码零误杀，这对齐水平服气🛡️",
                    "合规顾问：前沿模型跳过安全审计偷跑上线的时代已经结束了，出事罚款直接伤筋动骨",
                    "开发者吐槽：只求安全护栏别过度敏感，别我查个 Linux `kill` 命令就给我上思政课😂"
                ],
                [
                    "企业安全官：公开透明的红队基准 + 严格 Agent 沙盒隔离，才是金融医疗敢采购的前提",
                    "AI 伦理观察：安全与能力从来不是零和博弈，\(company) 这波稳健路线赢了口碑",
                    "吃瓜路人：某些偷跑翻车的厂现在正在听证会上疯狂擦汗呢🍿"
                ]
            ]
            return variants.randomElement() ?? variants[0]
        }

        if normalized.contains("内推") || normalized.contains("期权") || normalized.contains("esop") || normalized.contains("offer") || normalized.contains("抢人") || normalized.contains("薪资") || normalized.contains("面经") {
            let variants: [[String]] = [
                [
                    "大厂社畜：听说 \(company) 算力配额管够还开老股回购通道，大佬求内推码！📩",
                    "职场老鸟：看 AI 独角兽 Offer 一定要问清 ESOP 稀释比例和行权窗口，别光听画饼",
                    "算法博士：能跟顶尖团队一起训 \(bestModel) 这种全球前排模型，成长曲线比薪资还香🔥"
                ],
                [
                    "HR 吃瓜：现在顶尖 RL 和 Infra 工程师全靠内部老同事内推，猎头都抢不动了",
                    "早期员工：当年咬牙降薪进来的兄弟们，看着公司估值一路狂飙现在睡觉都在笑🛫",
                    "应届生：已连夜把 MLA 推导和 Triton 算子复习三遍，准备冲一面！"
                ]
            ]
            return variants.randomElement() ?? variants[0]
        }

        if normalized.contains("订阅") || normalized.contains("会员") || normalized.contains("限流") || normalized.contains("pro") {
            let variants: [[String]] = [
                [
                    "精明用户：刚把另外两家动不动弹 5 小时限流的会员退了，只留 \(company) 一个主力订阅真省心",
                    "学生党：免费档够写课设，上班第一件事就是升 Plus 报恩🙏",
                    "重度码农：只要 \(bestModel) 每个月帮我少加两个通宵，订阅费简直等于白送！"
                ],
                [
                    "产品狗：消费级订阅拼的早就不只是智商，还有稳定度、响应速度和不耍猴的额度策略",
                    "吃瓜路人：谁还没被「已达用量上限，请 3 小时后再试」在发版前夜气到摔键盘呢😂",
                    "独立开发：轻度用 Plus，批量自动化跑 API，组合拳最划算！"
                ]
            ]
            return variants.randomElement() ?? variants[0]
        }

        if normalized.contains("vibe") || normalized.contains("编程") || normalized.contains("agent") || normalized.contains("swe") || normalized.contains("coding") || normalized.contains("harness") {
            let variants: [[String]] = [
                [
                    "全栈老哥：用 \(bestModel) + Agent Harness 写全栈爽飞了，只要记得把数据库迁移锁好别让它手滑😂",
                    "架构师提醒：AI 写 CRUD 快十倍，但边界条件、鉴权和并发安全一定要人类 Review！",
                    "一人公司：以前要五个人干一个月的 MVP，现在一个周末就上线收款了🚀"
                ],
                [
                    "程序员日常：2026 写代码三大动作——写清需求文档、狂按 Tab、跑完 CI 合并 PR",
                    "工具链粉：同样的模型套上高阶 Harness 后真实修 Bug 成功率暴涨，工程编排太关键了",
                    "产品经理：完了，以后提需求研发会不会直接甩我一个 \(company) IDE 链接让我自己改🤣"
                ]
            ]
            return variants.randomElement() ?? variants[0]
        }

        if normalized.contains("扩散") || normalized.contains("mercury") {
            let variants: [[String]] = [
                [
                    "极速党：1000 tok/s 整屏瞬间显影的视觉冲击力太炸了，用完真的回不去逐字打字机⚡️",
                    "算法研究员：扩散语言模型在代码编辑和局部重写上已经封神，坐等与深度思考链融合",
                    "吃瓜网友：快得我连趁 AI 输出时偷偷喝口咖啡的时间都没了😂"
                ]
            ]
            return variants[0]
        }

        if normalized.contains("画饼") || normalized.contains("预告") || normalized.contains("官号") {
            let variants: [[String]] = [
                [
                    "吃瓜前排：官号亲自下场了！瓜子花生小板凳已搬好，坐等下一代大招实测🍿",
                    "社区老哥：嘴上说得再酷炫不如直接把 API 开放出来让大家跑一轮盲测！",
                    "忠实粉丝：冲冲冲！上次 \(bestModel) 已经够炸了，期待 \(company) 这次再掀桌子🔥"
                ]
            ]
            return variants[0]
        }

        let defaults: [[String]] = [
            [
                "前排吃瓜：2026 AI 圈一天顶过去一年，刚睡醒一觉整个榜单格局又变天了🍿",
                "开发者实测：刚把 \(bestModel) 接进生产工作流跑了一轮，综合手感和性价比确实能打🔥",
                "行业观察：这波神仙打架卷到最后，最开心的永远是拿低价强模型做产品的普通开发者！"
            ],
            [
                "热评第一：客观说，\(company) 这几个季度的工程交付节奏在全行业都属于顶流级别👏",
                "技术老哥：少点营销热搜、多点实打实的架构创新和低延迟 API，开发者自然用脚投票",
                "路人围观：收藏了，准备明早站会拿去跟团队同步最新行业动态✨"
            ],
            [
                "硅谷吃瓜：这帖子半小时冲上热榜，评论区里怕是蹲了半个行业的产品经理和研究员😂",
                "独立开发：不管各家怎么卷，只要 \(bestModel) 保持稳定低价不降智我就一直续费",
                "极客网友：见证人工智能加速演进的每一天，这剧本比科幻小说还精彩🚀"
            ]
        ]
        return defaults.randomElement() ?? defaults[0]
    }
}
