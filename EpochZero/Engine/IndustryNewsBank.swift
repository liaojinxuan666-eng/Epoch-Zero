import Foundation

struct IndustryNewsTemplate {
    let key: String
    let tag: String
    let headline: String
    let detail: String
    let stockTicker: String?
    let stockDelta: Double
}

enum IndustryNewsBank {
    static func allTemplates(company: String, topCompetitor: String, bestModel: String = "旗舰模型") -> [IndustryNewsTemplate] {
        [
            IndustryNewsTemplate(key: "news_groq_tps", tag: "速度竞赛", headline: "专用 SRAM 推理云将大模型输出推上 800 tok/s，开发者对延迟彻底零容忍", detail: "Artificial Analysis 速度榜迎来大洗牌，慢于 60 tok/s 的模型正遭到 Agent 开发者抛弃。", stockTicker: "NVDA", stockDelta: -0.02),
            IndustryNewsTemplate(key: "news_tsmc_2nm", tag: "晶圆动态", headline: "台积电 2nm 与 CoWoS-L 先进封装产能被 AI 巨头抢订一空", detail: "自研 ASIC 流片排队周期拉长，顶级芯片架构师身价再度暴涨。", stockTicker: "TSM", stockDelta: 0.05),
            IndustryNewsTemplate(key: "news_sovereign_ai", tag: "全球市场", headline: "中东与欧洲主权基金宣布追加 400 亿美元采购主权 AI 算力与私有化模型", detail: "合规且高安全对齐的模型实验室成为最大受益者。", stockTicker: "MSFT", stockDelta: 0.03),
            IndustryNewsTemplate(key: "news_coding_agent_boom", tag: "开发者生态", headline: "全球超过 65% 的软件团队开始在生产环境部署自主 Coding Agent", detail: "SWE-bench 与 Harness 工具链成为企业选型的第一核心指标。", stockTicker: "MSFT", stockDelta: 0.03),
            IndustryNewsTemplate(key: "news_open_weights_surge", tag: "开源浪潮", headline: "HuggingFace 单月模型下载量破 20 亿次，开源权重正式进入商业主力阵营", detail: "闭源大厂被迫持续下调 API 单价以守住开发者份额。", stockTicker: "META", stockDelta: 0.04),
            IndustryNewsTemplate(key: "news_power_bottleneck", tag: "能源警报", headline: "北美与亚洲核心算力枢纽变电站排队并网长达 4 年，电力成 AI 终极护城河", detail: "手握大型液冷机房与绿电/核电协议的实验室估值溢价显著提升。", stockTicker: "GOOGL", stockDelta: 0.02),
            IndustryNewsTemplate(key: "news_ptx_kernels", tag: "底层极客", headline: "绕过高层框架直接手写 PTX / Triton 汇编核函数成为顶尖实验室标配", detail: "硬件压榨能力直接决定同等卡数下能否多榨出 40% 的吞吐速度。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_synthetic_data", tag: "数据革命", headline: "行业报告指出公开高质量互联网文本已接近枯竭，可验证合成数据成破局关键", detail: "拥有数学/代码自动验证器 (Verifier) 的实验室正迅速拉开代差。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_inference_cost_drop", tag: "成本曲线", headline: "得益于 FP4 量化与 MLA 注意力压缩，同等智力模型的推理成本同比暴跌 78%", detail: "低成本高 TPS 让实时语音与多 Agent 并发成为可能。", stockTicker: "GOOGL", stockDelta: 0.03),
            IndustryNewsTemplate(key: "news_rival_outage", tag: "竞品事故", headline: "\(topCompetitor) 商业 API 遭遇全球范围 3 小时宕机，大量开发者紧急切流", detail: "多模型容灾路由再次成为创业公司标配，\(company) 趁机收获一波新注册流量。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_redteam_standard", tag: "安全合规", headline: "国际 AI 安全峰会发布新版前沿模型红队测试基准，未通过审计将面临禁售", detail: "安全对齐度与机械可解释性研究正从成本项变成准入门槛。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_edge_quant", tag: "端侧革命", headline: "手机与笔记本端 NPU 算力翻倍，7B–14B 四比特量化模型实现本地 60 tok/s", detail: "开源小模型与端侧部署生态持续蚕食低端云端 API 市场。", stockTicker: "META", stockDelta: 0.02),
            IndustryNewsTemplate(key: "news_vc_selectivity", tag: "资本动向", headline: "硅谷顶级 VC 宣布收紧“套壳应用”投资，资金全面向全栈模型与 Harness 头部集中", detail: "具备核心架构自研能力与真实 ARR 的公司依旧享受高估值溢价。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_multimodal_video", tag: "多模态", headline: "广告与影视行业加速接入原生多模态视频模型，制作成本骤降 85%", detail: "原生 Omni 架构与视频生成工作室成为新的商业化吸金引擎。", stockTicker: "GOOGL", stockDelta: 0.03),
            IndustryNewsTemplate(key: "news_robotics_funding", tag: "具身智能", headline: "全球人形机器人赛道单季融资破百亿美元，急需通用物理世界模型大脑", detail: "布局 World Model / JEPA 与机器人 SDK 的 AI 公司迎来历史性窗口。", stockTicker: "NVDA", stockDelta: 0.04),
            IndustryNewsTemplate(key: "news_memory_bandwidth", tag: "硬件瓶颈", headline: "HBM4 显存产能紧缺推高高端卡报价，KV Cache 压缩技术身价水涨船高", detail: "掌握 MLA 与 Prefix Caching 的团队在推理毛利率上遥遥领先。", stockTicker: "NVDA", stockDelta: 0.03),
            IndustryNewsTemplate(key: "news_benchmark_overfit", tag: "评测风暴", headline: "Artificial Analysis 推出全盲测私有代码与数学评测集，多家刷榜模型原形毕露", detail: "真正扎实做好 Mid-training、SFT 与 RL 后训练的实验室口碑大涨。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_enterprise_mcp", tag: "企业落地", headline: "MCP 协议成为企业内部数据库、ERP 与大模型互联的事实标准", detail: "原生支持沙盒与 MCP 工具编排的模型在 B 端续费率高出同行 40%。", stockTicker: "MSFT", stockDelta: 0.02),
            IndustryNewsTemplate(key: "news_tsm_cowos_expand", tag: "晶圆扩产", headline: "台积电宣布 CoWoS-L 先进封装产能再扩 40%，高端 AI 芯片交期有望缩短", detail: "TSM 财报大超预期，全球超算集群建设继续全速狂飙。", stockTicker: "TSM", stockDelta: 0.06),
            IndustryNewsTemplate(key: "news_amd_rocm_surge", tag: "算力替代", headline: "AMD Instinct 大显存推理集群获云巨头大单，ROCm 生态加速追赶 CUDA", detail: "性价比推理市场迎来新变量，AMD 股价盘后走强。", stockTicker: "AMD", stockDelta: 0.07),
            IndustryNewsTemplate(key: "news_secondary_gpu_market", tag: "二手显卡", headline: "上一代训练卡在二级市场依然抢手，中小实验室纷纷抄底淘旧卡腾电力", detail: "及时出清老旧高耗电显卡、换装新一代旗舰卡成为头部实验室的标配动作。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_talent_retention_war", tag: "人才博弈", headline: "硅谷头部 AI 实验室掀起期权加码潮，士气管理成守住核心班底的关键", detail: "多位知名研究员表示，算力配额与健康的研发文化比单纯高薪更具吸引力。", stockTicker: nil, stockDelta: 0),

            // --- 30 New Real-World Commercial, Pricing, B2B & Industry News Templates ---
            IndustryNewsTemplate(key: "news_sub_fatigue", tag: "订阅博弈", headline: "外媒调研：普通用户平均只愿保留 1.4 个 $20/月 AI 会员，“订阅疲劳”席卷消费端", detail: "定价过高或频繁限流的实验室遭遇退订潮，性价比高且稳定的产品转化率逆势飙升。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_pro_200_tier", tag: "商业模式", headline: "$200/月 Pro 重度推理会员成新趋势：投行与核心码农撑起头部实验室 40% 订阅利润", detail: "深度思考链消耗海量推理算力，分层定价正迅速改写 AI 消费级商业账本。", stockTicker: "MSFT", stockDelta: 0.02),
            IndustryNewsTemplate(key: "news_cio_multi_model", tag: "B端采购", headline: "Gartner 报告：82% 的财富 500 强 CIO 放弃单一模型绑定，全面推行多模型 API 招标", detail: "这为 \(company) 等新锐前沿实验室切入苹果、投行、SaaS 独角兽供应链打开了黄金窗口。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_ai_search_shift", tag: "搜索变天", headline: "Z 世代用户超过一半的信息检索已转向 AI 问答与深度研究，传统搜索广告承压", detail: "高速低延迟推理与精准引用能力成为新一代搜索入口的核心门槛。", stockTicker: "GOOGL", stockDelta: -0.04),
            IndustryNewsTemplate(key: "news_sla_fines", tag: "运维警钟", headline: "某明星 AI 厂商因晚高峰连续 6 小时 HTTP 503 宕机，遭两家头部 SaaS 客户索赔解约", detail: "B 端企业级客户不仅看 Elo 跑分，更把 99.9%+ 高可用 SLA 写进了硬性违约条款。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_openrouter_stats", tag: "调用榜单", headline: "OpenRouter 季度调用量报告出炉：代码补全与 Agent 编排占比突破 58%", detail: "\(bestModel) 在开发者实测口碑榜热度攀升，多模型路由流量持续向高性价比梯队倾斜。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_gpu_spot_crash", tag: "云算力", headline: "海外中小云厂商 H100 现货时租价格跌破 $1.6/小时，初创团队推理毛利显著改善", detail: "算力从绝对稀缺转向精细化运营，推理栈优化与电费控制成为胜负手。", stockTicker: "NVDA", stockDelta: -0.03),
            IndustryNewsTemplate(key: "news_ai_browser_war", tag: "应用入口", headline: "AI 原生浏览器与桌面 Computer Use Agent 爆发，操作系统级入口争夺战全面打响", detail: "谁能同时做好低延迟 GUI 视觉识别与沙盒安全护栏，谁就能定义下一代个人电脑。", stockTicker: "GOOGL", stockDelta: 0.02),
            IndustryNewsTemplate(key: "news_hollywood_ai_deal", tag: "影视革命", headline: "好莱坞多家独立制片厂正式签下 AI 视频大模型商业授权，用于特效预演与分镜制作", detail: "随着物理一致性大幅提升，视频生成模型首次进入好莱坞院线工业级流水线。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_pharma_ai_drug", tag: "科学突破", headline: "首个由 AI 科学模型全程设计的新靶点小分子进入三期临床，药企研发预算疯狂涌入", detail: "AI4Science 成为最受监管欢迎、且企业客户毛利率最高的前沿赛道之一。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_free_tier_burn", tag: "商业账本", headline: "分析师拆解头部 AI App 财报：免费用户贡献 70% 病毒传播，却吃掉过半推理电费", detail: "是否开启免费层、如何引导免费用户转化为 Plus/Pro 会员，考验每位 AI 创始人的算账功力。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_datacenter_transformer", tag: "基建短缺", headline: "全球大型工业变压器交付周期飙升至 130 周，多座 AI 超算中心被迫推迟通电", detail: "提前拿下核电、地热与变电站配额的实验室手握真正的物理护城河。", stockTicker: "TSM", stockDelta: 0.02),
            IndustryNewsTemplate(key: "news_apple_privacy_cloud", tag: "终端生态", headline: "消费电子巨头加速在手机与 PC 系统层引入端云协同 AI，严苛要求零数据留存协议", detail: "安全对齐得分高的模型实验室在消费硬件大厂招标中获得显著加分。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_wallst_ai_capex", tag: "华尔街", headline: "华尔街四大云巨头全年 AI 资本开支突破 3,200 亿美元，分析师追问“商业变现 ROI 在哪”", detail: "资本市场正从纯看参数规模转向看真实订阅 MRR、B 端合同与毛利率。", stockTicker: "MSFT", stockDelta: -0.02),
            IndustryNewsTemplate(key: "news_music_copyright_pact", tag: "版权合规", headline: "全球三大唱片集团与 AI 音频实验室达成版税分成框架，合法化音乐生成商业大门开启", detail: "购买合规授权语料与积极应对版权谈判的厂商有望独占商业音乐市场。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_cn_open_wave", tag: "全球格局", headline: "多款来自亚洲的超强开源 MoE 权重席卷硅谷创业公司，斯坦福与 YC 孵化器广泛采用", detail: "全球 AI 竞争进入极致工程效率与开源生态双轮驱动的新阶段。", stockTicker: "META", stockDelta: 0.02),
            IndustryNewsTemplate(key: "news_autonomous_swe", tag: "研发变革", headline: "科技大厂披露新提交代码中已有 45% 由 AI 辅助生成，初级工程师招聘结构剧变", detail: "Coding Agent IDE 与高 SWE-bench 模型的企业席位渗透率再创新高。", stockTicker: "MSFT", stockDelta: 0.03),
            IndustryNewsTemplate(key: "news_bank_ai_audit", tag: "金融合规", headline: "华尔街顶级投行启用 AI 财报推理终端，要求供应商通过严格金融幻觉压测", detail: "数学与逻辑推理能力成为高客单价金融大单的敲门砖。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_humanoid_factory", tag: "具身量产", headline: "首批搭载通用 VLA 世界模型的人形机器人进入汽车总装车间试岗，分拣精度达 99.2%", detail: "机器人本体厂商正四处寻找最强模型大脑签下长期装机授权。", stockTicker: "NVDA", stockDelta: 0.05),
            IndustryNewsTemplate(key: "news_api_latency_ttft", tag: "工程细节", headline: "实时语音与游戏 NPC 开发者呼吁行业公布 P99 首字延迟，高延迟模型惨遭淘汰", detail: "FlashDecoding、Prefix Caching 与低比特量化已成为商业 API 留存命门。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_vc_secondary_boom", tag: "一级市场", headline: "头部 AI 独角兽老股转让在二级市场溢价 40% 遭疯抢，早期员工期权套现潮起", detail: "健康增长的 ARR 与清晰 IPO 路径让顶尖 AI 实验室成为最稀缺资产。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_zero_retention_b2b", tag: "隐私信任", headline: "欧盟与北美大型企业明确表态：绝不采购将企业 API 数据用于二次训练的供应商", detail: "零数据留存（Zero Data Retention）与独立红队审计正成为大单标配。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_quantum_photonics", tag: "前沿互联", headline: "硅光共封装 (CPO) 与超高速片间互联技术落地万卡集群，跨机通信瓶颈大幅缓解", detail: "硬件自研与底层互联投入正在帮头部实验室甩开纯买卡对手。", stockTicker: "TSM", stockDelta: 0.03),
            IndustryNewsTemplate(key: "news_dev_pricing_sensitivity", tag: "开发者调研", headline: "2026 全球开发者调研：当两款模型智力差距小于 3% 时，86% 的团队会直接选用更便宜的一方", detail: "在 AA 榜单上同时守住高智商与低每百万 Token 单价，才能稳坐 API 流量之王。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_rival_board_rumor", tag: "硅谷八卦", headline: "传闻 \(topCompetitor) 内部就“激进商业化 vs 安全慢行”再度爆发路线分歧", detail: "核心研究团队动荡期往往是同行猎头出手挖角的绝佳窗口。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_education_ai_tutors", tag: "教育科技", headline: "全球在线教育平台全面接入多模态 AI 互动导师，语音实时交互调用量暴涨 5 倍", detail: "具备全双工实时语音能力的模型正成为教育与社交 App 争抢的香饽饽。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_custom_silicon_margin", tag: "芯片账本", headline: "投行研报：部署自研推理 ASIC 后，超大规模 AI 公司的单次 Token 推理毛利可提升 28 个百分点", detail: "自研芯片前期流片九死一生，但一旦量产就能构筑难以逾越的成本护城河。", stockTicker: "AMD", stockDelta: -0.02),
            IndustryNewsTemplate(key: "news_open_eval_arena", tag: "社区评测", headline: "盲测竞技场引入真实多轮 Agent 任务评测，单靠背题刷分的模型排名断崖下跌", detail: "\(company) 等注重真实工程 Harness 与后训练打磨的团队备受好评。", stockTicker: nil, stockDelta: 0),
            IndustryNewsTemplate(key: "news_gaming_npc_wave", tag: "游戏生态", headline: "多家顶级游戏引擎官宣原生接入实时 LLM NPC 插件，单款爆款游戏日消耗 Token 破千亿", detail: "游戏与互动娱乐正迅速成长为大模型 API 消耗量最大的垂直行业之一。", stockTicker: "NVDA", stockDelta: 0.02),
            IndustryNewsTemplate(key: "news_ai_ipo_window", tag: "资本盛宴", headline: "纳斯达克与港交所纷纷为高速成长的硬核 AI 科技公司开辟绿色上市审核通道", detail: "营收多元化（订阅 + API + B 端授权）的实验室最受公开市场机构追捧。", stockTicker: "MSFT", stockDelta: 0.02)
        ]
    }
}
