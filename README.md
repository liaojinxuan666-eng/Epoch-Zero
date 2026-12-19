# Epoch Zero (奇点纪元) — iOS AI 创业模拟经营游戏

一款竖屏单手操作、基于真实 2017–2026 AI 行业时间线的硬核模拟经营游戏。

## 核心特性
- **真实历史起点**：从 **2017 年 1 月**（*Attention Is All You Need* 发表前 5 个月）起步，先熟悉算力、团队与早期 LSTM/RNN 模型研发，随后亲历 Transformer、GPT-3、ChatGPT、芯片禁令、OpenAI 宫斗、Claude 3.5、o1 推理与 DeepSeek-R1 开源革命。
- **高自由度开局**：自由组合主角出身地、背景、公司总部选址（硅谷/北京/杭州/伦敦/东京/新加坡，含真实地缘算力与薪资差异）以及双核心天赋。
- **开源 vs 闭源路线**：训练完模型后自主决定完全开源（Apache 2.0 引爆 GitHub 生态）、开放权重或闭源 API/订阅变现。
- **真实竞争对手**：与 OpenAI、Google DeepMind、Anthropic、Meta AI、xAI、Mistral、DeepSeek 在实时 Arena 榜单、融资估值、API 价格战和人才挖角中正面交锋。
- **数据驱动**：所有历史新闻事件保存在 `EpochZero/Resources/historical_events.json`，随时可以自定义扩展。

## GitHub Actions 自动编译 `.ipa`
1. 将本项目上传到你的 GitHub 仓库（推送到 `main` 分支）。
2. 在 GitHub 仓库页面点击 **Actions** → **Build iOS Unsigned IPA**。
3. 构建完成后，在底部 **Artifacts** 下载 `EpochZero-iOS-IPA`，解压即可得到 `EpochZero.ipa`（支持 TrollStore / AltStore / SideStore 等方式安装）。
