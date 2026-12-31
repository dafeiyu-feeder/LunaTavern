# 星野 (Xingye `com.xingye.app` v2.65.213) 提取资源目录索引

本目录包含从 `/Users/fatwhale/0-workspace/proj/LunaTavern/references/xingye-2.65.213/apks/xingye-2.65.213.apk` 精选提取、已剔除广告聚合/第三方推送/登录 SDK 杂项后的星野全维度核心参考资源。

## 文档入口

- 面向 yupian 的简明全维度对照报告（B+C · 含星野 vs 猫箱 vs LunaTavern 横评）：[01-星野拆包与全维度横评参考.md](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/xingye-2.65.213/01-星野拆包与全维度横评参考.md)
- 面向开发/设计的详版全维度技术拆包规格：[01-xingye-apk-teardown-spec.md](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/xingye-2.65.213/01-xingye-apk-teardown-spec.md)
- 完整提取清单（机器可读）：[manifest.json](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/xingye-2.65.213/unpacked/manifest.json)

## 可视化预览拼图 (`unpacked/previews/`)

- [sheet-01-chat-core-ui.png](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/xingye-2.65.213/unpacked/previews/sheet-01-chat-core-ui.png) — 核心聊天图标、语音通话与通用控件（48 项）
- [sheet-02-card-ugc-feed.png](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/xingye-2.65.213/unpacked/previews/sheet-02-card-ugc-feed.png) — 星念卡牌、UGC 创作工坊、发现流与 VIP 权益图标（48 项）
- [sheet-03-vector-icons-svg.png](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/xingye-2.65.213/unpacked/previews/sheet-03-vector-icons-svg.png) — 从 Android VectorDrawable 还原的矢量 SVG 图标抽样图鉴（48 项）

## 分类资源目录

| 目录 | 数量 | 核心内容 |
| --- | ---: | --- |
| `unpacked/design-tokens/` | 5 份 JSON | `colors.json` (620 色，含 `bg_c*`/`text_c*`/`mc*`/`mask_c*`/`chat_tx_world_*`)、`typography.json` (字号与字体族)、`dimensions.json` (171 尺寸)、`animations.json` (XML 二段弹性曲线 + 54 份 Lottie 帧率参数)、`product-config.json` (非敏感 UX 计时与 RN/H5 路由拓扑) |
| `unpacked/lottie/` | 54 文件 | 120fps 底部导航 (`home_tab_*.json`) 与新消息加载 (`chat_ai_message_loading_new.json`)、深度思考星光 (`chat_thinking_blingbling.json`)、多套声波 (`chat_audio_playing_waveform_*.json`)、小说点击继续 (`chat_novel_click_to_continue.json`)、手势引导 (`gesture/*`, `feed_right_swipe_*`) |
| `unpacked/pag/` | 9 文件 | 腾讯 PAG 显卡加速特效：平行存档位 (`chat_slot_load.pag`, `chat_slot_list_bg.pag`)、聊天彩蛋 (`chat_easter_egg.pag`)、双击视频背景 (`chat_play_video_double_tap.pag`)、等级升级 (`level_detail_*.pag`) |
| `unpacked/ui-vectors-svg/` | 1,319 SVG | 1,122 个由 Android VectorDrawable 自动还原的标准 SVG + 197 个来自 `xingye_h5_next` 的去重精选矢量 SVG (`h5-next/`) |
| `unpacked/ui-images/` | 464 张 | 去重后保留最高清晰度（`xxxhdpi`/`xxhdpi`），按 `chat-core` (76) / `voice-call` (37) / `card-gacha` (76) / `ugc-studio` (45) / `feed-npc` (53) / `vip-economy` (81) / `common-ui` (96) 7 类存放 |
| `unpacked/audio/` | 7 个 | `chat_thinking_world.mp3`（思考模型环境音）、`phone_call_notice.mp3`（通话提示音）、`chat_statement_voice.mp3`、`phase_upgrade_wav.wav`（阶段升级）、`card_voice1/2.wav`、`level_detail_raw_entrance_voice.mp3` |
| `unpacked/fonts/` | 8 个 | `common_barlow_*.ttf`、`Barlow-ExtraBold.subset.ttf`、`common_gilroy_*.otf`、`common_roboto_*.ttf` |

> 版权边界：色值体系、二段弹性动效曲线、遮罩公式、排版间距与交互设计可直接参考实现；原图/原 SVG/原 Lottie/原 PAG/原音频/原字体属于 MiniMax 版权资产，仅限内部研究与原型对照，正式对外发布请使用原创或开源可商用资产。
