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
    static func allTemplates(company: String, topCompetitor: String) -> [IndustryNewsTemplate] {
        [
            IndustryNewsTemplate(key: "news_groq_tps", tag: "速度竞赛", headline: "专用 SRAM 推理云将大模型输出推上 800 tok/s，开发者对延迟彻底零容忍", detail: "Artificial Analysis 速度榜迎来大洗牌，慢于 60 tok/s 的模型正遭到 Agent 开发者抛弃。", stockTicker: "NVDA", stockDelta: -0.02),
            IndustryNewsTemplate(key: "news_tsmc_2nm", tag: "晶圆动态", headline: "台积电 2nm 与 CoWoS-L 先进封装产能被 AI 巨头抢订一空", detail: "自研 ASIC 流片排队周期拉长，顶级芯片架构师身价再度暴涨。", stockTicker: "NVDA", stockDelta: 0.04),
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
            IndustryNewsTemplate(key: "news_talent_retention_war", tag: "人才博弈", headline: "硅谷头部 AI 实验室掀起期权加码潮，士气管理成守住核心班底的关键", detail: "多位知名研究员表示，算力配额与健康的研发文化比单纯高薪更具吸引力。", stockTicker: nil, stockDelta: 0)
        ]
    }
}
