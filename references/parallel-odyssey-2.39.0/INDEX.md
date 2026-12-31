# Parallel Odyssey v2.39.0 全维度拆包与提取资源目录索引

本目录包含从 `/Users/fatwhale/0-workspace/proj/LunaTavern/references/parallel-odyssey-2.39.0/apks/parallel-odyssey-2.39.0.apk`（字节跳动「猫箱」v2.39.0）完成全维度拆包分析后的文档与精选素材，已彻底剔除抖音/电商/直播/广告 SDK 冗余。

> Git 策略：仅以下 3 份 Markdown 文档纳入 Git 版本追踪；`apks/` 与 `unpacked/` 已由仓库根 [.gitignore](file:///Users/fatwhale/0-workspace/proj/LunaTavern/.gitignore) 屏蔽，不入库。

## 文档入口（Git 追踪）

- 面向 yupian 的简明全维度对照报告（B+C + 三方横评）：[01-猫箱拆包与LunaTavern参考.md](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/parallel-odyssey-2.39.0/01-猫箱拆包与LunaTavern参考.md)
- 面向开发/设计的详版全维度技术拆包规格：[01-odyssey-apk-teardown-spec.md](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/parallel-odyssey-2.39.0/01-odyssey-apk-teardown-spec.md)
- 姊妹拆包对照（MiniMax 星野 v2.65.213）：[01-星野拆包与全维度横评参考.md](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/xingye-2.65.213/01-星野拆包与全维度横评参考.md)

## 本地解包与提取目录（Git 忽略）

- 原 APK：`apks/parallel-odyssey-2.39.0.apk`（209,035,460 bytes，SHA-256 `f2b96b15...1f82805`）
- 完整提取清单（机器可读）：[manifest.json](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/parallel-odyssey-2.39.0/unpacked/manifest.json)

### 可视化预览拼图 (`unpacked/previews/`)

- [sheet-01-chat-core-ui.png](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/parallel-odyssey-2.39.0/unpacked/previews/sheet-01-chat-core-ui.png) — 核心聊天图标、结局卡、带外投影浮层图标、LLM 状态图（48 项）
- [sheet-02-voice-ugc-home.png](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/parallel-odyssey-2.39.0/unpacked/previews/sheet-02-voice-ugc-home.png) — 语音通话、角色创作工作台与首页辅助图标（42 项）
- [sheet-03-vector-icons-svg.png](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/parallel-odyssey-2.39.0/unpacked/previews/sheet-03-vector-icons-svg.png) — 从 Android VectorDrawable 还原的矢量 SVG 图鉴（含括号快捷键、气泡凹角、音浪等，48 项）

### 分类资源目录 (`unpacked/`)

| 目录 | 数量 | 核心内容 |
| --- | ---: | --- |
| `unpacked/design-tokens/` | 5 份 JSON | `colors.json` (267 色)、`typography.json` (11 级字号)、`dimensions.json` (38 尺寸)、`animations.json` (22 动效 XML 曲线)、`architecture-and-features.json` (全维度架构/模块/能力拓扑) |
| `unpacked/lottie/` | 115 文件 | AI 加载 (`ai_agent_loading.json`)、音频波形 (`raw/audio_wave.json`, `raw/drama_play_wave_lottie.json`, `raw/ugc_bgm_play_lottie.json`)、手势引导 (`gesture/*`, `swipe_upDown/*`, `swipe_leftRight/*`)、点赞微交互 (`like/*`)、生图与快照星光 (`ugc_photo_generating/*`, `dialogue_snapshot/*`)、启动与会员猫 (`launch/*`, `member_anim/*`) |
| `unpacked/ui-vectors-svg/` | 71 SVG | 自动转出的标准矢量 SVG（含 `game_common_bracket_v2.svg`、`background_content_character_saying_top.svg`、`game_common_deep_think_loading.svg` 等） |
| `unpacked/ui-images/` | 131 张 | 去重后保留最高清晰度（`xxxhdpi`/`xxhdpi`），按 `chat-core` / `bubble-status` / `memory-card` / `drama-perform` / `voice-call` / `ugc-studio` / `home-misc` 7 类存放 |
| `unpacked/audio/` | 4 个 | `chat_perform_player_typing_sound.mp3`（演出打字音）、`inner_push_memory_card_open.mp3`（记忆卡打开音）、`inner_push_memory_receive_sound.mp3`（收到记忆音）、`realtime_alert.pcm` |
| `unpacked/fonts/` | 10 个 | `douyinsansbold.ttf`、`douyin_number_*.otf`、`avenir_next_lt_pro_bold.ttf`、`clarity_mono_bold.otf`、`DIN_Alternate.ttf` 等 |

> 版权边界：设计令牌、动效曲线、遮罩公式、架构模式与交互结构可直接参考实现；原图/原 SVG/原 Lottie/原音频/原字体仅限内部研究与原型对照，正式对外发布请使用原创或开源可商用资产。
