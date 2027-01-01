# LunaTavern v1.7.0 副模型、定向重说、软重置与世界书时序规范

开发规范 06 · 实施版 · 2027-01-01 · Android 基线 `321ccba38` (v1.6.0+10)

[产品简版](06-v1.7.0-副模型与控流升级.md)｜[v1.6.0 规范](04-v160-immersion-gameplay-spec.md)

## 1. 目标与范围

将类星野与猫箱 18 款竞品调研中回报最高的 4 项工程与体验拼图落地至 **LunaTavern v1.7.0**，同时保持 Rust Core（`crates/luna-core`）、FFI（`crates/luna-ffi`）与 Dart Fallback（`apps/flutter_app/lib/core/rust_bridge.dart`）三层严格一致，严守 SillyTavern V2/V3 兼容与本地零破坏数据契约。

### 范围清单
1. **轻量副模型槽位（Auxiliary Model）**：
   - 在本地设置持久化 `auxiliaryProfileId`（可选绑定已有 `ConnectionProfile`），未绑定或无有效 Key 时静默回退主模型 `activeProfile`。
   - 将 AI 剧情总结、事件羁绊提炼、行动选项灵感、软重置终章摘要全部路由至 `effectiveAuxiliaryProfile`，大幅降低辅助调用延迟与 Token 账单。
   - 保留主对话与 AI 创角草稿继续走主模型，确保正文文笔与角色卡质量不降级。
2. **带指令重说（Directed Reroll）**：
   - 在最新 AI 回复气泡胶囊（长按重说或独立定向重说图标）、AVG 剧场栏与长按消息菜单中提供「带要求重说」入口，支持快捷导演标签与单行自由指令。
   - Rust `PromptBuildInput.reroll_directive` 与 Dart `RustBridge.buildPrompt(..., rerollDirective: ...)` 在 `postHistory` 尾部注入一次性系统指令 `identifier: "luna:reroll_directive"`（支持宏替换）。
   - 指令仅存活于该次生成请求，**严禁写入 `ChatMessage`、`ChatSession` 或后续对话上下文**。
3. **软重置新篇章（Chat Break）+ 分支记忆隔离**：
   - **记忆作用域**：`StoryMemoryEntry.sessionId == null`（或空）为「角色全局记忆」，跨篇章与软重置自动共享；`sessionId != null` 为「当前篇章专属记忆」。
   - `_assemblePrompt` 改为按 `memoriesForSession(char.id, session.id)` 精准过滤，彻底消除平行分支之间的记忆串味；记忆本支持一键切换条目的「全局共享 / 仅当前线」作用域。
   - **平行分支记忆控制**：`branchFromMessage` 新增 `inheritSessionMemories`（默认 `true`），开启时克隆父线专属记忆归属新分支，关闭时开启干净支线（仅保留全局记忆）。
   - **软重置新篇章（Chat Break）**：`softResetToNewChapter` 归档当前跑偏/复读会话（零删除），可选调用**副模型**提炼「上篇终章摘要」写入角色全局记忆（`sessionId: null`），再新建干净会话继承预设、篇幅、括号频率、行动开关与世界书绑定，支持自定义续篇开场白或选用原开场白。
4. **世界书时序状态机（`sticky / cooldown / delay`）+ 前缀缓存友好注入**：
   - Rust `WorldInfoEntry` / `CharacterBookV2Entry` 与 Dart `WorldInfoEntry` / `CharacterBookEntry` 补齐 SillyTavern 标准字段 `sticky`、`cooldown`、`delay`（均 `Option<usize>` / `int?`，默认缺省零破坏，兼容导入导出）。
   - **确定性历史重放时序算法**：无易失运行态，直接按当前历史 `messages[0..n]` 推演每条配置了时序参数的词条状态，保证编辑、重说、回溯、分支与提示词预览 100% 幂等一致：
     - `delay`：当历史长度 `< delay` 时禁止激活（含常驻与递归）。
     - `sticky`：词条在下标 `t` 有效触发后，在 `elapsed = current - t < sticky` 期间保持粘滞激活，不重置触发起点。
     - `cooldown`：粘滞期结束后，在 `sticky <= elapsed < sticky + cooldown` 期间进入冷却态，禁止关键词或递归重复激活。
   - **前缀缓存友好注入（`prefix_cache_friendly`）**：
     - Rust `PromptBuildInput.prefix_cache_friendly`（默认 `false` 兼容旧单测）与 Dart `AppState.worldInfoPrefixCacheFriendly`（默认 `true` 开启省费优化，可在世界书中心一键开关）。
     - 开启时，静态常驻词条（`constant == true`）保留在 `before_char` / `after_char` 维持系统前缀字节稳定；原位于 `before_char` / `after_char` 的动态触发词条（`constant == false`）改道聚合为深度 `depth = 2` 的 `<lorebook_context>` 系统块（`identifier: "wi:dynamic_tail"`），保护大模型 Prompt Prefix Cache 命中率。

### 明确不做
- 不改动桌面端 UI，不引入 SQLite 迁移、TTS 语音或端侧推理。
- 不修改或删除其他并行任务创建的文档，不执行 `git merge`、`git push` 或发版操作（本地完成后由用户拍板）。

## 2. 数据契约与双端接口

### 2.1 Rust Core（`crates/luna-core`）
- `models.rs`：
  - `WorldInfoEntry` & `CharacterBookV2Entry` 新增：
    - `sticky: Option<usize>`
    - `cooldown: Option<usize>`
    - `delay: Option<usize>`
- `world_info.rs`：
  - `normalize_entry`：从顶层与 `extensions` 读取 `sticky / cooldown / delay`。
  - `export_world_info_json`：输出 `sticky / cooldown / delay` 保持 SillyTavern 互通。
  - `activate_world_info`：支持 `delay` 门控与基于消息历史回放的 `sticky / cooldown` 状态机；冷却中的词条同样被递归阶段拦截。
- `prompt.rs`：
  - `PromptBuildInput` 新增：
    - `#[serde(default, alias = "reroll_directive")] pub reroll_directive: Option<String>`
    - `#[serde(default, alias = "prefix_cache_friendly")] pub prefix_cache_friendly: bool`
  - `build_prompt`：
    - `prefix_cache_friendly == true` 时分离 `constant` 与动态 `before_char / after_char` 词条，动态词条聚合至 `depth = 2` 的 `wi:dynamic_tail`（保持 `order` 升序）。
    - `reroll_directive` 非空时经宏替换追加至 `after_history` 末尾，identifier 为 `luna:reroll_directive`。

### 2.2 Flutter / Dart（`apps/flutter_app`）
- `models/world_info.dart` & `models/character.dart`：同步 `sticky`、`cooldown`、`delay` 字段的 `fromJson / toJson / toSTJson / copyWith`。
- `core/rust_bridge.dart`：`buildPrompt` 与 `_dartActivateWorldInfo` / `_dartBuildPrompt` 与 Rust Core 逐项对齐。
- `state/app_state.dart`：
  - 副模型：`auxiliaryProfileId`、`auxiliaryProfile`、`effectiveAuxiliaryProfile`、`isUsingAuxiliaryProfile`、`setAuxiliaryProfile(String?)`。
  - 前缀缓存开关：`worldInfoPrefixCacheFriendly`、`setWorldInfoPrefixCacheFriendly(bool)`。
  - 定向重说：`regenerateLastResponse({String? directive})`。
  - 分支记忆隔离与软重置：`memoriesForSession(characterId, sessionId)`、`toggleMemoryScope(id, sessionId: ...)`、`branchFromMessage(..., inheritSessionMemories: true)`、`softResetToNewChapter(...)`。
- 界面层：
  - `connection_profiles_screen.dart`：副模型槽位卡片 + 方案级设为/取消副模型操作。
  - `message_bubble.dart` / `avg_stage_view.dart` / `chat_drawers.dart` / `chat_screen.dart`：定向重说弹窗与快捷导演标签、分支记忆继承开关、软重置新篇章弹窗、记忆本全局/当前线作用域切换与副模型提示。
  - `world_info_screen.dart`：前缀缓存友好开关卡片、词条列表 `sticky / cooldown / delay` 徽标与编辑器输入项。

## 3. 验收标准

1. `cargo test --manifest-path crates/Cargo.toml`（含新增时序状态机、前缀缓存分流、定向重说注入测试）与 `luna-ffi` 集成测试 100% 通过。
2. 重新编译宿主机 `luna-ffi` 动态库，确保 `test/luna_core_test.dart` 原生 FFI 路径真实执行并通过（非静默跳过）。
3. `flutter analyze` 零 Error / 零 Warning。
4. `flutter test`（既有回归 + 新增 `test/v170_features_test.dart`）全量通过，覆盖：
   - 副模型路由与无 Key 自动回退主模型；
   - 定向重说单轮注入且下一轮自动清空、不污染上下文；
   - 分支记忆隔离（继承 vs 干净支线）与软重置新篇章（归档旧线 + 副模型终章摘要写入全局记忆 + 清空短期污染）；
   - 世界书 `sticky / cooldown / delay` 状态机与 `prefix_cache_friendly` 在 Rust FFI 与 Dart Fallback 双端行为一致；
   - 界面组件交互测试（副模型设置、定向重说弹窗、软重置入口、世界书时序编辑）。
5. 同步更新根 `README.md` 与 `apps/flutter_app/pubspec.yaml` 版本号至 `1.7.0+11`。
