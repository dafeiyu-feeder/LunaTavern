# LunaTavern v1.6.0 沉浸体验与核心玩法升级规范

开发规范 04 · 实施版 · 2027-01-01 · Android 基线 `38fc69143` (v1.5.0+9)

[产品简版](04-v1.6.0-沉浸与玩法升级.md)｜[星野拆包参考](../references/xingye-2.65.213/01-星野拆包与全维度横评参考.md)｜[猫箱拆包参考](../references/parallel-odyssey-2.39.0/01-猫箱拆包与LunaTavern参考.md)

## 1. 目标与范围

将星野（v2.65.213）与猫箱（v2.39.0）两份全维度拆包中经过验证、适合轻量单栈（Flutter + Rust）落地的视觉、动效与角色扮演核心玩法整合进 **LunaTavern v1.6.0**，同时严守现有阅读规范（`docs/mobile-chat-reading.md`）、聊天篇幅与分支规范（`docs/03-chat-controls-spec.md`）与 SillyTavern V2 数据兼容边界。

### 范围边界
- **做（P0 视觉与动效）**：
  1. `LunaMotion` 统一动效常量表与路由/面板曲线，替换进入聊天页的 `Duration.zero` 瞬切，并兼容 120Hz 掉帧自动降级 `_reduced` 与系统减弱动效。
  2. 发现页瀑布流立绘顶对齐防切头（`Alignment.topCenter`），沉浸刷立绘偏上取景防裁脸。
  3. 聊天页顶部 `133dp` 柔暗渐变遮罩（`#CC000000 → 透明`）+ 顶栏图标外投影 + 底部双段遮罩 + 键盘弹出 `22dp↔10dp` 动态底距。
  4. 暗色气泡 `90%` 柔白主字色回退、深度思考区改 `2dp` 左侧竖线零毛玻璃排版、编辑消息左下角「已被改写」极简标、最新 AI 回复下方紧凑零毛玻璃操作胶囊（切换/重说/续写/编辑/分支）。
- **做（P1 核心差异化玩法）**：
  1. **「专属设定」无损覆盖层（`customOverlay`）**：按角色持久化在本地独立配置中，支持一键开关，不污染原始角色卡数据与 V2 导出；Rust Core（`crates/luna-core`）与 Dart fallback（`rust_bridge.dart`）双端在 `charDescription` / 角色档案之后稳定注入。
  2. **无限免费平行存档位（`ChatSlot`）**：在「历史」抽屉与消息操作中支持一键保存当前进度为命名平行存档、从任意楼层创建带备注分支、查看各槽位消息数/备注/父分支来源，并继承预设、篇幅、行动选项与括号频率。
  3. **多选对话一键沉淀「事件羁绊」并打通世界书**：在聊天页进入多选模式勾选多轮对话，支持「AI 提炼事件羁绊」或「零 Token 手动记入」，并可一键转存/同步为角色关联的世界书（WorldInfo）词条。
  4. **IM 连续流 ↔ AVG 视觉小说贴底态 `500ms` 纯淡入淡出柔切**：背景立绘纹丝不动，上半屏留给立绘面部，底部视觉小说对白框支持流式演绎、前后句翻阅、换回复与直接输入续聊。
  5. **流式打字机平滑缓冲队列（`StreamTextBuffer`）+ 滚动空闲门控**：按屏幕帧节拍匀速吐字消除第三方 API 网络抖动蹦字，支持点气泡/停止即时全量落盘，`_reduced` 降级或开关关闭时零开销直通；高速滚动历史时暂缓重绘开销。
  6. **写作控场三件套**：`/旁白 <内容>` 指令与星野风左右细线居中旁白条、括号描写频率三档（高/默认/低，Rust+Dart 双端提示词注入且分支继承）、创角工坊「公开简介（仅展示）vs 隐藏人设（驱动 AI）」分离。
- **不做（明确红线）**：
  - 不引入多渲染引擎、端侧 Python、重型实时语音 RTC SDK（30+ MB）、氪金限次、广告激励或禁止截屏。
  - 不改动桌面端 UI，不执行正式合并、推送 Release 或删库操作。

## 2. 架构与数据契约

### 2.1 `LunaMotion`（`apps/flutter_app/lib/theme/luna_motion.dart`）
- 曲线与时长：
  - `panelEnter = 200ms` / `panelExit = 150ms` / `panelCurve = Cubic(0.2, 0.0, 0.0, 1.0)`（猫箱快捷面板）
  - `drawerDuration = 260ms` / `drawerCurve = Cubic(0.0, 0.4, 0.2, 1.0)`（猫箱半屏抽屉）
  - `sheetSpringIn = 233ms` / `sheetSettle = 500ms` / `sheetExit = 167ms`（星野轻弹进 + 利落淡出）
  - `chatRouteEnter = 240ms` / `chatRouteExit = 180ms`（淡入 + 0.985→1.0 轻缩放，降级态纯淡入 140ms）
  - `avgCrossFade = 500ms`（IM ↔ AVG 纯透明柔切）
  - `pressFeedback = 90ms`（按钮按压 `0.95` 回弹）

### 2.2 无损「专属设定」覆盖层（`CharacterOverlay`）
- 存储位置：`AppState` 经 `LocalDataRepository` 读写 `settings['characterOverlays']`（`Map<String, {text: String, enabled: bool, updatedAt: int}>`），独立于 `LunaCharacter` 实体，确保 `toCardV2Json()` 与 PNG 导出零污染。
- 提示词注入位置：
  - Rust `PromptBuildInput.custom_overlay: Option<String>`（`#[serde(default, alias = "custom_overlay")]`）与 Dart `RustBridge.buildPrompt(..., customOverlay: ...)` 保持完全一致。
  - 在 `charDescription` / `charPersonality` / `scenario` 之后（紧接 `worldInfoAfter` 之前，若未配置对应 marker 则在 `before_history`）以 `identifier: "luna:custom_overlay"` 注入 `[用户专属补充设定（仅对本次互动生效）]\n<content>`，支持 `{{char}}` / `{{user}}` 宏替换。

### 2.3 括号描写频率（`BracketStyle`）
- 会话 `extra['bracketStyle']`：`default`（不额外注入）｜`high`（增加细腻的动作、神态与环境括号描写）｜`low`（减少括号动作描写，以更直接紧凑的对白推进剧情）。
- 通过 `PromptBuildInput.bracket_style: Option<String>`（Rust & Dart 双端）在 `postHistory`（`identifier: "luna:bracket_style"`）注入轻量规则；创建分支与平行存档时显式继承。

### 2.4 平行存档位（`ChatSlot`）与多选事件羁绊
- `ChatSession.extra` 新增可选字段：`slotNote`（存档备注）、`messageCount`（冗余缓存，便于列表展示），分支继承逻辑显式白名单拷贝：`wordRange`、`actionOptions`、`bracketStyle`、`slotNote`（新备注）、`parentSessionId`、`branchedFromMessageId`。
- `ChatMessage.extra` 新增可选字段：
  - `edited: true`：调用 `editMessage` 时自动写入，气泡左下角展示极简「已被改写」标记（不改变导出原文）。
  - `isNarration: true`：`role == 'system'` 的 `/旁白` 消息，渲染为居中双细线旁白条；发给模型时保留 `system` 角色作为场景推进旁白。
- 多选「事件羁绊」：
  - `StoryMemoryEntry.tags` 标记 `'事件羁绊'`。
  - 支持从已选 `List<ChatMessage>` 调用户自带 LLM 提炼 1–2 句精炼羁绊，或直接拼接手工保存；支持一键将任意记忆条目写入该角色专属世界书（若无关联世界书则自动创建 `<角色名> · 事件羁绊书` 并绑定到角色 `worldBookIds`）。

### 2.5 公开简介 vs 隐藏人设分离
- `LunaCharacter.extensions['luna_public_intro']` 保存创角工坊填写的公开展示简介。
- `LunaCharacter.publicIntro` getter 返回该字段；`StoryIntro` 与角色档案卡优先展示 `publicIntro`，无则回退原有 `tagline` / `description`。
- Prompt 组装器只读取 `description`（标准 V2 字段），从不把 `luna_public_intro` 发给模型。

### 2.6 流式打字机平滑队列（`StreamTextBuffer`）
- `ReadingStore` 默认键 `'smoothStream': true`，可在阅读设置关闭；当 `_reduced == true` 或系统开启减弱动效时自动直通零缓冲。
- 缓冲器按 `Ticker` 每帧依据积压字符数动态计算步进（`backlog <= 8` 每帧 1 字，随积压平滑加速至每帧 8–24 字），支持 `flush()` 立即落盘，并在 `isStreaming == false` 时立即停止 Ticker，避免后台耗电或测试挂起。

## 3. 验收标准

1. `cargo test`（Rust Core 全部单测，含新增 `custom_overlay`、`bracket_style` 注入与顺序测试）全量通过。
2. `flutter analyze` 零 Error / 零 Warning。
3. `flutter test`（既有 78 条回归 + 新增 v1.6.0 单测/组件测）全量通过：
   - 无损专属设定在 Rust/Dart 双端注入且不污染 V2 角色卡导出；
   - 括号频率、分支/平行存档继承、`edited` 标、`/旁白` 居中渲染；
   - 多选沉淀事件羁绊与一键转存世界书；
   - IM ↔ AVG 柔切与流式平滑缓冲器收敛行为；
   - 既有 360px 大字号与 1,000 条长历史烟雾测试零回归。
4. 实机 120Hz 真机流畅度、真机键盘联动与视觉观感列为「待真机验收项」，不在无真机环境下虚报已测。
