# LunaTavern v1.7.0 版本研发规格与内测筹备方案

开发与运营规范 06 · 实施详版 · 2027-01-01 · 基线 `feat/luna-app@321ccba38`（`v1.6.0+10`）

[给 yupian 看的简版 B+C](06-v1.7.0-版本规划与内测筹备.md)｜[v1.6.0 规范](04-v160-immersion-gameplay-spec.md)｜[视觉与动效 05](05-visual-motion-spec.md)｜[开源与隐私 07](07-open-source-byok-spec.md)｜[社区增长 20](20-community-growth-spec.md)

---

## 1. 目标、术语与范围边界

### 1.1 版本目标
在保持 Flutter + Rust 单栈轻架构与 SillyTavern V2/V3 兼容前提下，`v1.7.0` 重点补齐四类高杠杆能力，并为首批 Android 小规模公开内测扫清隐私与安全前置项：
1. **省钱控流**：轻量副模型（Auxiliary Model）路由 + 带指令重说（Directed Reroll）。
2. **长聊防崩**：软重置新篇章（Chat Break）+ 平行存档分支记忆隔离。
3. **重度卡兼容与降本**：世界书时序控制（`sticky / cooldown / delay`）+ 前缀缓存友好注入模式。
4. **内测前置加固**：跨 Host 生图密钥与自定义请求头隔离、备份导出默认脱敏对齐、系统减弱动效全覆盖。

### 1.2 术语表
- **Auxiliary Model（副模型）**：专用于记忆总结、事件羁绊提炼、行动选项建议与软重置收官摘要的轻量模型绑定，未配置时回退当前会话主连接。
- **Directed Reroll（带指令重说）**：在重生成最新 AI 回复时附带单轮临时导演指令（ephemeral directive），仅用于本次生成，完成后即焚，不入库、不写入历史。
- **Chat Break（软重置新篇章）**：将当前长对话归档为只读/历史槽位，可选调用副模型总结收官记忆，随后基于同一角色与既有记忆本/世界书开启干净新会话。
- **Branch Memory Isolation（分支记忆隔离）**：创建平行分支时控制是否继承父会话专属记忆，避免多条平行剧情线相互污染。
- **Prefix-Cache Friendly（前缀缓存友好）**：保持 prompt 顶部静态区块（系统提示、角色设定、常驻世界书）字节级稳定，将动态触发世界书与近期记忆尽量后置，提高云端模型前缀缓存命中率。

### 1.3 明确不做（推迟至 v1.8.0+）
- 不做 SQLite 存储迁移与 WebDAV 同步（避免与玩法改动耦合引发迁移风险）。
- 不做流式 TTS 朗读、群聊小剧场、端侧推理或实时 RTC 通话。
- 不改动桌面端（`apps/desktop`）UI，不在本阶段创建 `main` 分支，不擅自对外发帖。

---

## 2. 分模块技术规格（基于现有源码核验）

### 2.1 M1：跨服务生图密钥隔离与导出脱敏加固（P0 · 内测硬前置）
针对 `07-open-source-byok-spec.md` 核查出的高风险代码路径：
- **改动文件**：
  - `apps/flutter_app/lib/core/providers/llm_provider.dart`（`generateImage`）
  - `apps/flutter_app/lib/widgets/profile/connection_profiles_screen.dart`
  - `apps/flutter_app/lib/state/app_state.dart`（`exportBackupJson`）
- **行为约束**：
  1. 解析聊天 `profile.baseUrl` 与 `imageGen.baseUrl` 的 `Uri.host`（大小写不敏感）。
  2. 若 `imageGen.baseUrl` 非空且与主连接 `host` 不同：
     - **禁止**回退使用 `profile.apiKey`；若 `imageGen.apiKey` 为空，直接抛出明确本地校验错误（提示“生图服务与聊天服务域名不同，请单独填写生图 API Key”）。
     - **禁止**透传主连接的 `profile.customHeaders`（避免把主服务 Authorization/Cookie/代理头泄露给第三方生图站）。
  3. 在 `connection_profiles_screen.dart` 中，当用户修改生图地址为不同域名且密钥为空时，显示内联警示条。
  4. 将 `AppState.exportBackupJson({bool includeApiKeys = false})` 的默认参数与 UI 默认值统一改为 `false`，并同时脱敏 `customHeaders` 中键名匹配 `authorization` / `api-key` / `x-api-key` / `token` / `cookie`（忽略大小写）的值。

### 2.2 M2：轻量副模型路由槽位（P0）
- **数据结构**：
  - 存入全局 `settings['auxModel']`（`AuxModelConfig`）：
    ```json
    {
      "enabled": true,
      "profileId": "prof_xxx",
      "modelOverride": "gemini-2.5-flash"
    }
    ```
  - 避免另存明文密钥；复用 `ConnectionProfile` 列表，`modelOverride` 为空时使用目标方案默认 `model`。
  - 若目标 `profileId` 已被删除或 `enabled == false`，优雅回退到当前活跃主连接，不报错中断。
- **路由接入点（`apps/flutter_app/lib/state/app_state.dart`）**：
  - 新增统一解析方法 `ConnectionProfile? resolveAuxiliaryProfile()`。
  - 接入以下辅助调用，并在调用入口/结果提示中标注实际所用模型名（便于用户感知省费）：
    1. `summarizeActiveChatToMemory()`（记忆本总结）
    2. 多选事件羁绊 AI 提炼（v1.6.0 新增）
    3. 行动选项生成（若走独立辅助请求）
    4. `startNewChapterFromActiveChat()` 的可选收官摘要（见 M4）
- **UI 入口**：在「我的 → 多 API 连接方案」顶部或「默认路由」卡片提供「辅助/副模型」选择器（支持一键测试连接）。

### 2.3 M3：带指令重说 Directed Reroll（P0）
- **现状核验**：`app_state.dart:702` 的 `continueLastResponse()` 已实现临时注入 `continuePrompt`（`identifier: 'luna:continue'`）；`regenerateLastResponse()`（`app_state.dart:719`）目前无指令入参。
- **接口扩展**：
  - `Future<void> regenerateLastResponse({String? directive})`
  - `previewPreset` 与 `_streamReply` 新增可选参数 `String? rerollDirective`，当非空时在 `postHistory` 尾部注入临时系统片段：
    - `identifier: 'luna:reroll_directive'`
    - `role: 'system'`
    - `content: '[本次重说临时导演要求（仅用于重新生成当前一条回复，不要在正文中复述指令）]：\n<directive>'`
  - **即焚保证**：`directive` 仅存在于本次内存请求参数，绝不写入 `ChatMessage.content`、`ChatMessage.extra`、`ChatSession.extra` 或任何持久化 JSON。
- **UI 交互（`message_bubble.dart` / `chat_screen.dart`）**：
  - 最新 AI 气泡紧凑胶囊中的「重说」：轻点仍为快速普通重说（保持零阻力）；**长按「重说」或点右侧微按钮「按要求重说」**弹出轻量底部输入条，附 3 个常用快捷标签（「别替我做动作」「语气更克制」「推进剧情别复读」）与“沿用上次指令”记忆（仅存内存，不落盘）。

### 2.4 M4：软重置新篇章（Chat Break）与分支记忆隔离（P1）
- **分支记忆隔离**：
  - `StoryMemoryEntry`（`lib/models/chat.dart:387`）核对是否含 `sessionId` / `scope` 字段（若现有为角色级，新增可选 `sessionId: String?`；`null` 表示角色全局记忆，非空表示会话专属记忆）。
  - `branchFromMessage(...)` 新增参数 `bool inheritSessionMemories = true`：
    - `true`：复制父会话专属记忆到新分支（附新 `sessionId`）+ 共享角色全局记忆。
    - `false`：仅共享角色全局记忆，不带入父分支专属记忆。
  - 在「平行存档 / 创建分支」弹窗提供直观开关：“继承当前支线记忆（默认开）”。
- **软重置新篇章（`startNewChapterFromActiveChat`）**：
  - **流程**：
    1. 弹出确认框，支持填写“新篇章标题 / 备注”、选择“开场白”（沿用角色默认开场白 / 选择备用开场白 / 自定义新开场白）、勾选“先用副模型总结本篇要点记入角色全局记忆（默认开）”。
    2. 保留原会话完整历史并自动加上 `[已收官]` 标记（绝不删除旧记录）。
    3. 若勾选摘要，先通过 `resolveAuxiliaryProfile()` 生成 1 条带 `'篇章收官'` 标签的角色全局记忆（失败时允许用户选择“重试”或“直接跳过摘要开新篇”）。
    4. 创建全新 `ChatSession`，继承当前角色的 `presetId`、`wordRange`、`actionOptions`、`bracketStyle` 及 `CharacterOverlay`，历史消息清空仅保留新开场白，设为当前活跃会话。

### 2.5 M5：世界书时序控制与前缀缓存友好模式（P1）
- **数据模型同步（`crates/luna-core/src/world_info.rs` + `apps/flutter_app/lib/models/world_info.dart`）**：
  - `WorldInfoEntry` 新增三个可选兼容字段（默认 `0`，兼容既有 V2/V3 导出与导入，同时兼容 `extensions` 下同义键）：
    - `sticky: u32`（触发后连续保持激活的轮数）
    - `cooldown: u32`（失效后禁止再次触发的冷却轮数）
    - `delay: u32`（会话消息轮数未达到该值时不激活）
  - 新增会话级运行态 `WorldInfoTimedState`（按 `sessionId` 持久化在 `ChatSession.extra['wiTimedState']`，记录各条目 `stickyUntilTurn` / `cooldownUntilTurn`；分支时深拷贝，回溯时按轮次重置）。
- **前缀缓存友好模式**：
  - 在 `ReadingStore` 或预设高级项新增 `prefixCacheFriendly: bool`（默认 `false` 保持旧行为一致，开启后在提示词预览页显示“缓存友好已开启”提示）。
  - 开启时：常驻（`constant == true`）世界书保留原位；动态触发世界书与近期非固定记忆优先聚合至 `at_depth`（默认深度 `1` 或 `2`）注入，避免每次关键词变化导致开头系统提示与角色主设定失效。

### 2.6 M6：减弱动效全覆盖（P1 · 接续 05 号规范）
- 在 `apps/flutter_app/lib/theme/luna_motion.dart` 统一封装 `LunaMotion.shouldReduce(BuildContext context, bool perfReduced)`，同步读取 `MediaQuery.maybeDisableAnimationsOf(context)`。
- 接入按压微缩按钮（跳过缩放动画）与 `StreamTextBuffer`（直接直通零分帧），确保系统无障碍开关全局生效。

---

## 3. 建议开发拆步与依赖顺序

按依赖拆为 4 个可独立验收的原子步骤，每步自测后独立提交：

| 步骤 | 内容 | 涉及范围 | 独立验收点 |
| --- | --- | --- | --- |
| **Step 1** | M1 跨服务生图密钥隔离 + 导出默认脱敏 + M6 减弱动效统一 | Flutter providers / backup / motion | 跨 host 生图空密钥被拦截、自定义头不透传；`exportBackupJson()` 默认不含密钥与敏感头；减弱动效下打字机直通 |
| **Step 2** | M2 轻量副模型槽位 + M3 带指令重说 | Flutter connection / app_state / message_bubble | 副模型生效且删除目标方案后自动回退；带指令重说注入 `luna:reroll_directive` 且落盘历史零残留 |
| **Step 3** | M4 软重置新篇章（Chat Break）+ 分支记忆隔离 | Flutter models / app_state / chat_drawers | 旧会话无损留存、全局记忆带入新篇；关闭继承开关时子分支不带入父线专属记忆 |
| **Step 4** | M5 世界书 `sticky / cooldown / delay` + 前缀缓存友好注入 + 版本升级 `1.7.0+11` | Rust `luna-core` + Flutter `world_info` / `rust_bridge` | `cargo test` 新增时序状态机与前缀稳定单测通过；`flutter test` 与 `flutter analyze` 全绿 |

### 全量验收标准（Definition of Done）
1. `cd crates && cargo test --workspace` 全绿（含新增 `sticky / cooldown / delay` 与 `prefix_cache_friendly` 单测）。
2. `cd apps/flutter_app && flutter analyze` 零 Error / 零 Warning。
3. `cd apps/flutter_app && flutter test` 全绿（含 M1–M6 新增单测/组件测 + 原有 82 项回归）。
4. `cd packages/core && pnpm test` 全绿。
5. 真机实测清单（打包后必记未测/已测状态）：跨域名生图拦截提示、带指令重说弹框与键盘联动、软重置后立绘/记忆表现、减弱动效开关实机效果。

---

## 4. 对外两周内测招募帖成稿（仅本地留存，待审批后发布）

> 合规前置红线：本稿对齐 `20-community-growth-spec.md` 与 `07-open-source-byok-spec.md`；**在补齐方括号内容、确认 M1 跨服务密钥隔离落地并获 yupian 明确授权前，严禁在任何平台外发。**

### 拟用发帖文案（单帖双路线版）

```markdown
【Android 小范围体验招募】LunaTavern [v1.7.0]：本地直连自带密钥的手机互动故事客户端

想在手机上用自己的角色卡和模型写互动故事，但不想搭酒馆服务器、也不想被平台限次或卡广告？欢迎参加 LunaTavern 为期两周的 Android 小范围体验。

- **开源协议**：GNU AGPL-3.0（对应版本源码与构建说明：[固定版本 Tag 链接]）
- **体验时间**：[起止日期，北京时间，如 2027-01-04 至 2027-01-17]
- **安装包下载**：[GitHub Release 固定版本链接]（近年安卓手机选 `arm64-release.apk`，不确定架构选 `universal-release.apk`）
- **发布方与反馈联系**：[发布主体 / 维护者称呼]｜隐私与问题联系：[私密联系渠道]

### 怎么参与（两条路线二选一，随时退出）
在本帖回复 **「报名＋预览」** 或 **「报名＋对话」** 即可，不用转发、不用点星，也不用上传你自己的老角色卡：

1. **路线 A · 零成本预览（不用填 API Key）**
   - 安装后在「发现」选内置角色 **林汐**，输入一句“请给我一个雨夜故事的开头”，点「预设 → 预览提示词」看看最终拼装出的提示词与阅读界面（全程不联网、不花钱）。
2. **路线 B · 自带密钥完整试聊（BYOK）**
   - 在「我的 → 多 API 连接方案」填入你自己的模型服务地址与 API Key，试发一条对话，体验贴底剧场切换、带要求重说、平行存档或新篇章软重置。

### 隐私与数据边界提醒
- 提示词预览不调用任何外部服务。
- 「测试连接」和「发送消息」会由你的设备直接向你填的服务地址（或中转站）发起请求，发送内容可能包含聊天记录、角色设定与记忆；费用与数据政策按你所选服务商规则执行。
- 反馈问题请只用虚构样例，**切勿在回复或截图中贴出 API Key、完整中转地址、整库备份或私人聊天记录**。

### 回帖反馈格式
> 版本｜路线（预览 / 对话）｜设备型号与 Android 版本｜完成，或卡在哪一步

值班人会在工作日集中回复，每周五在本帖汇总本周最集中的卡点与修复进展。
```

### 发帖前 5 项必核检查表
- [ ] 已决定以 `v1.6.0` 还是 `v1.7.0`（推荐，已修 M1 跨服务密钥隔离）作为首轮内测包；
- [ ] 已补齐文案中全部 5 处方括号（版本号、固定 Tag 源码链接、固定 Release 链接、起止日期、发布主体与私密联系渠道）；
- [ ] 已在 Release 页同步核对对应 Tag 源码与构建说明满足 AGPL-3.0 第 6(d) 条要求；
- [ ] 已确认唯一发帖渠道与值班接收人；
- [ ] 已获得 yupian 针对该帖正文与目标渠道的明确发布确认。
