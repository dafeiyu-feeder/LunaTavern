# 猫箱（`com.parallel.odyssey` v2.39.0）全界面逐状态 UI 与功能链路规范

- **规范编号**：`04`（同序号简版见 [04-猫箱全界面逐状态拆解.md](04-猫箱全界面逐状态拆解.md) · 双产品对照见 [04-maoxiang-xingye-comparison-spec.md](../../design/roleplay-comparison/04-maoxiang-xingye-comparison-spec.md)）
- **取证对象**：`references/parallel-odyssey-2.39.0/apks/parallel-odyssey-2.39.0.apk`（209,035,460 bytes，SHA-256 `f2b96b15df48d5e26a57de7f868c80dbf98bd58421c25a3ef87e34a2c1f82805`，`versionCode=2390050`，`minSdk=26`，`targetSdk=34`）
- **静态资产与代码路由口径**：
  - 33 个 DEX（310,515 总类，含 `com.story.ai.*` 47,294 类与 `com.saina.*` 15,072 类，共 62,366 个一方业务类）；已溯源 **87 个一方 Activity**（其中 25 个无直接原生 XML，靠动态容器/Fragment/Lynx 承载）、**96 条 `parallel://` SmartRouter 路由**、**41 处 Ivy Lynx 调用方**、**32 个登录门控入口**、**802 个 Story API RPC**、**576 个协议枚举**及 **15 个朋友圈专属 RPC**（代码追溯详表见 [maoxiang-code-trace-spec.md](../../design/roleplay-comparison/code-evidence/maoxiang-code-trace-spec.md) 与 [maoxiang-routes-and-activities.json](../../design/roleplay-comparison/code-evidence/maoxiang-routes-and-activities.json)）。
  - 布局资源共 6,138 份（6,076 默认 + 62 限定变体，已剔除抖音/直播/电商/广告 SDK 冗余；业务候选 1,008 份，重点整理 263 份 / 44 组场景）。
- **独立状态 PNG 验收盘点**：汇总 `design/roleplay-states/maoxiang/` 下本轮产出的独立 PNG 共 **916 张**（零 HTML 静态图册），按证据来源严格分目录存放：
  - **朋友圈专项（`moments/`，47 张）**：`reconstructed/` **4 张**（原生 XML 代码还原）+ `inferred/` **43 张**（基于 76 条包内文案与 15 个朋友圈 RPC 逻辑推测）。
  - **核心流程专项（`flows/`，25 张）**：`reconstructed/` **16 张**（登录 12 态 + 记忆 4 态原生代码还原）+ `inferred/` **9 张**（记忆 4 态 + 贴纸 5 态逻辑推测）。
  - **原生布局结构参考（`native/`，844 张）**：覆盖 **555 个独立原生 XML 布局**的初始态、显隐分支与 `ViewStub` 展开态。
- **证据与图示分级（严格区分，禁止混同）**：
  - **`[E1·实机截图]`**：本轮未连接 Android 设备登录截屏，实机截图数量为 `0`。
  - **`[E2·代码还原 PNG（reconstructed / native）]`**：直接依据 APK 原生 XML 层级、色值/字号/间距令牌与 Smali 显隐分支工程还原。
  - **`[E2/E3·逻辑推测 PNG（inferred）]`**：开发助手已在 `lynx_config` 中证实猫箱朋友圈内页通过字节 **Lynx 动态渲染**（`lynx_init_data_keys` 含 `ai_friend_cycle`、`momentsDetail`），并调用 15 个朋友圈 RPC，本地无原生内页 XML；因此 `moments/inferred/`（43 张）与 `flows/inferred/`（9 张）属于依据文案与接口状态绘制的推测效果图，**不等于原版实机像素**。
  - **`[E3·未实机验证边界]`**：服务端远程下发的 Lynx/Gecko 页面、实时模型与猫粮售价、陪伴空间触摸反馈、互动装扮、线上灰度实验与软键盘手势时序均未实机确认。

---

## 一、底层数据模型、五引擎架构与视觉令牌（E2）

### 1.1 底层对象分层（以「作品与游玩进度」为主线）

| 对象 | 职责 | 影响的关键状态 |
| --- | --- | --- |
| `storyId` / `versionId` | 作品稳定标识与版本号 | 作品更新版本时可能要求清空旧游玩进度 |
| `playId` | 单次游玩记录与进度 | 同一作品支持新建、继续、重开、分享接管覆盖 |
| `dialogueId` / `messageIndex` | 单条对话记录与排序 | 按轮次删除（`DeleteDialogueRoundsRequest`）、逐条改写（`replaceDialogue`） |
| `sectionId` / `nodeId` / `plotWireId` | 章节、节点与剧情线路 | 多章节目标挑战、剧情回溯（传 `plotWireId`）与衍生章节冲突判定 |
| `planId` / `sessionId` | 异步生图/视频任务与上下文 | 离开生成页后靠浮动快照卡持续追踪多任务进度 |
| `characterId` | 多角色发言者标识 | 多角色故事、伙伴切换、开场白发言者约束 |

### 1.2 五引擎栈与设计系统令牌

- **渲染引擎**：Native Android View（`ConstraintLayout` / Fresco / Markwon / 字节 DUX）+ Jetpack Compose（6,587 类）+ 字节 Lynx（2,272 类，承接朋友圈内页、会员、充值与动态卡）+ RelaxUI（1,489 类）+ TTWebView/Gecko/Forest；另含约 20 MB 端侧 Pitaya Python/NumPy/OpenCV/ByteNN 运行时。
- **色值令牌（`colors.json`，267 色）**：品牌柠檬黄 `Brand10 #FFEE00` / `ShapeLemon #FFDD00`、暖橙 `Brand30 #E07800`；暗色主底 `BGPrimary #161823`、卡片 `#1D1F2A`；浅色聊天顶栏 `#EBEBEB`（44dp）、输入层 `#F5F5F5`；气泡字色 `#E60B1426`（90% 深墨蓝）/ `#7A172631`（思考区与改写提示）；沉浸遮罩分 4 档黑透（`#26/#40/#80/#BF000000`）与灰透（`#4D/#99/#D9333333`）。
- **四段沉浸渐变遮罩与排版（气泡零实时毛玻璃）**：顶部 `120dp`（`#57000000→0`）+ IM 列表顶部 `200dp` 滚出渐隐（`#80000000→0`）+ 亮图 20% 暗层 + 底部 `72dp + 96dp` 双段托底；NPC 气泡 `marginStart=12dp`、`marginEnd=56dp`（右侧留透气与灵感位）、正文 `16sp` + `4dp` 行距、深度思考左侧 `2dp` 竖线 + `15sp` 低对比字；输入栏 V2 高 `56dp`，键盘收起底距 `22dp`、弹出收紧至 `10dp`。
- **不对称干脆动效（`animations.json`，22 组）**：快捷面板进 `200ms`（仅滑后 60%）/ 出 `150ms`；抽屉 `260ms` `Cubic(0.0,0.4,0.2,1.0)`；通知/记忆弹窗双轨错拍（透明 `210ms` + 缩放 `420ms`，退场 `120ms`）；IM ↔ AVG 切换 `500ms` 纯透明交叉淡化，立绘静止不动。

---

## 二、猫箱朋友圈专项拆解（47 态全覆盖 · 角色发布 vs 用户查看分离）

### 2.1 原生外壳 + Lynx 内页 + 15 个 RPC 完整证据链（E2）

- **原生入口与引导 XML**：`home_moments_layout.xml`（44dp 热区、22.5dp 图标，整体入口 `cl_root` 与 `small_red_dot_view` / `middle_red_dot_view` 独立受控）、`home_moments_guide_dialog_layout.xml`（配 60fps `moments_guide/data.json`）。
- **客户端胶水类（`classes24.dex`）**：`BotMomentsWidget.showRedDot`、`BotMomentsViewModel`、`getMomentsDetail`、`MomentsGuideDialog`、`MomentsEntranceBadgeBridge`、`queryMomentsEntranceStatus`。
- **Lynx 内页与 15 个后端 RPC**：`lynx_init_data_keys` 命中 `ai_friend_cycle` 与 `momentsDetail`；15 个朋友圈 RPC 为：`getFriendCircleBasicInfo`、`getFriendCircleCandidates`、`getFriendCircleCharacterNoticeNum`、`getFriendCircleCharacterSettings`、`getFriendCircleInteractCharacters`、`getFriendCircleInvitedCharacters`、`getFriendCirclePost`、`getFriendCirclePosts`、`getFriendCircleStatus`、`inviteFriendCircleCharacter`、`likeFriendCirclePost`、`postFriendCircleComment`、`renewFriendCircleCharacters`、`sendFriendCirclePost`、`updateFriendCircleCharacterSettings`。
- **关键机制结论**：代码已实证用户点赞（`likeFriendCirclePost`）、用户评论（`postFriendCircleComment`）、用户发帖（`sendFriendCirclePost`）与角色开关配置（`updateFriendCircleCharacterSettings`）均存在独立 RPC，但**不存在角色手动发帖编辑器 RPC**——角色发动态的真实链路为「邀请解锁期限 + 开启自动发布开关 → 角色自动生成动态并触发外层红点提醒」。

### 2.2 对照验收基准的 12 个核心状态逐项映射

| 指定验收状态 | 对应 PNG（按 `reconstructed` / `inferred` 严格分目录） | 图示类型与证据分级 | 触发条件、布局交互要点与下一状态 |
| --- | --- | --- | --- |
| 首次进入与引导 | [mx-01-entry.png](../../design/roleplay-states/maoxiang/moments/reconstructed/mx-01-entry.png) · [mx-04-guide.png](../../design/roleplay-states/maoxiang/moments/reconstructed/mx-04-guide.png) · [mx-26-intro.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-26-intro.png) | `mx-01/04` 为原生 XML 代码还原（E2）；`mx-26` 为文案推测（E2/E3） | 入口由 `gone` 转可见，红点默认隐藏；首次进入弹引导弹窗与「探索角色朋友圈」介绍，确认后进入列表 |
| 加载中 | [mx-23-loading.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-23-loading.png) · [mx-27-history.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-27-history.png) | 文案与接口推测（E2/E3） | 调用 `getFriendCirclePosts` 呈「朋友圈载入中...」及「历史动态载入中」，完成后切 `mx-24-ready` 或失败态 |
| 空列表 | [mx-25-empty.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-25-empty.png) | 文案推测（E2/E3） | 无已邀请角色或无动态时呈「快去邀请角色加入朋友圈吧～」，点击进入角色候选邀请流程 |
| 角色发布动态（授权与提醒） | [mx-05-auto-on.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-05-auto-on.png) · [mx-06-auto-off.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-06-auto-off.png) · [mx-09-new.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-09-new.png) · [mx-02-small.png](../../design/roleplay-states/maoxiang/moments/reconstructed/mx-02-small.png) · [mx-03-middle.png](../../design/roleplay-states/maoxiang/moments/reconstructed/mx-03-middle.png) | `mx-02/03` 为原生 XML 代码还原（E2）；其余为 RPC/文案推测（E2/E3） | `updateFriendCircleCharacterSettings` 控「允许角色发布」开/关；有效期内角色自动发图文，外层切小红点/中红点并推新动态提醒 |
| 用户查看动态 | [mx-10-view.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-10-view.png) · [mx-14-detail.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-14-detail.png) · [mx-24-ready.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-24-ready.png) | 文案与 RPC 推测（E2/E3） | `getFriendCirclePosts` 与 `getFriendCirclePost` 支撑列表与详情：头像、名称、时间、正文、图文排版、赞评区 |
| 用户点赞 | [mx-11-like.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-11-like.png) | RPC 实证（`likeFriendCirclePost`）+ 界面推测（E2/E3） | 点击调用 `likeFriendCirclePost` 切换图标高亮与计数，异常回滚 |
| 用户评论 | [mx-12-comment.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-12-comment.png) · [mx-19-write.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-19-write.png) · [mx-20-target.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-20-target.png) · [mx-21-failed.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-21-failed.png) · [mx-22-filter.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-22-filter.png) | RPC 实证（`postFriendCircleComment`）+ 文案推测（E2/E3） | 区分发表评论、回复指定角色、评论发送失败与敏感词拦截，提交成功回填列表 |
| 角色回复评论 | [mx-13-reply.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-13-reply.png) · [mx-07-reply-off.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-07-reply-off.png) · [mx-08-mutual-off.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-08-mutual-off.png) | 文案与设置开关推测（E2/E3） | 受「停用角色回复」与「关闭角色间互动」独立开关控制，开启时角色回复并推互动通知 |
| 查看大图 | [mx-15-photo.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-15-photo.png) | 界面推测（E3，仅证图文内容） | 全屏查看动态配图，支持缩放与退出返回原动态 |
| 跳转私聊 | [mx-17-chat.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-17-chat.png) | 文案推测（E2/E3） | 入口「前往聊天」从动态跳回对应角色私聊，具体上下文参数需真机核实（E3） |
| 操作菜单 | [mx-16-menu.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-16-menu.png) | 界面推测（E3，菜单归属待真机核） | 按本人与角色帖子区分删除、隐藏、权限或举报操作 |
| 加载失败 | [mx-18-load-error.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-18-load-error.png) | 界面推测（E3，失败布局未证） | 拉取失败展示错误占位与重试按钮，防止页面死锁 |

### 2.3 用户发布、解锁与续期生命周期全集（其余 20 态，均为 `inferred` 推测图）

- **用户发动态与表单校验（8 态，`sendFriendCirclePost`）**：空白稿 [mx-30-editor.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-30-editor.png)、图文已填 [mx-31-filled.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-31-filled.png)、私密动态 [mx-32-private.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-32-private.png)、空内容校验 [mx-33-empty-error.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-33-empty-error.png)、发布上限 [mx-34-limit.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-34-limit.png)、长度超限 [mx-35-long.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-35-long.png)、提醒角色 [mx-36-mention.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-36-mention.png)、选择可见性 [mx-37-visibility.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-37-visibility.png)。
- **邀请解锁、续期与封禁（12 态，`inviteFriendCircleCharacter` / `renewFriendCircleCharacters`）**：待解锁 [mx-28-lock.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-28-lock.png)、解锁中 [mx-29-unlocking.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-29-unlocking.png)、解锁确认 [mx-38-unlock.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-38-unlock.png)、免费解锁 [mx-39-free.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-39-free.png)、续期确认 [mx-40-renew.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-40-renew.png)、角色冻结 [mx-41-frozen.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-41-frozen.png)、仅邀 1 位二次确认 [mx-42-invite.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-42-invite.png)、已过期 [mx-43-expired.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-43-expired.png)、角色被封禁 [mx-44-ban.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-44-ban.png)、邀请成功 [mx-45-success.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-45-success.png)、续期成功 [mx-46-renewed.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-46-renewed.png)、解锁成功 [mx-47-unlocked.png](../../design/roleplay-states/maoxiang/moments/inferred/mx-47-unlocked.png)。
- **原生入口 XML 结构对照（4 张，E2）**：[home-moments-guide-dialog-layout-00.png](../../design/roleplay-states/maoxiang/native/home-moments-guide-dialog-layout-00.png)、[home-moments-layout-00.png](../../design/roleplay-states/maoxiang/native/home-moments-layout-00.png)、[home-moments-layout-01.png](../../design/roleplay-states/maoxiang/native/home-moments-layout-01.png)、[home-moments-layout-02.png](../../design/roleplay-states/maoxiang/native/home-moments-layout-02.png)。

---

## 三、其余 14 大业务模块逐状态拆解与 PNG 证据索引

### 3.1 启动与登录（专题 1、60）

- **链路**：启动 `100dp` Lottie → 隐私协议与年龄确认 → 登录中心/一键登录/手机号区号+分格验证码（标题 `22sp`、输入 `24sp`、56dp 登录键初始禁用、重发禁用灰 `#8A929C`）→ 性别与兴趣偏好（52dp 确认键吸底）→ 首屏与通知引导。
- **代码依据**：`UserLandingSubStep@classes24.dex`、`GetFeedListRequest@classes18.dex`、`LoginActivity`、`AccountCountryPickerActivity`、32 个登录门控入口（E2）。
- **核心流程 PNG（12 态，全部 `reconstructed` 代码还原，E2）**：
  - 手机号空白/输入中/就绪：[mx-flow-login-01.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-01.png)、[mx-flow-login-02.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-02.png)、[mx-flow-login-03.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-03.png)
  - 验证码倒计时/输入中/就绪/校验中/重发可用：[mx-flow-login-04.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-04.png)、[mx-flow-login-05.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-05.png)、[mx-flow-login-06.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-06.png)、[mx-flow-login-07.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-07.png)、[mx-flow-login-08.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-08.png)
  - 错误/超时/发送失败/发送频繁：[mx-flow-login-09.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-09.png)、[mx-flow-login-10.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-10.png)、[mx-flow-login-11.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-11.png)、[mx-flow-login-12.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-12.png)
- **原生布局结构参考（E2）**：[fragment-login-center-00.png](../../design/roleplay-states/maoxiang/native/fragment-login-center-00.png) / [01](../../design/roleplay-states/maoxiang/native/fragment-login-center-01.png) / [02](../../design/roleplay-states/maoxiang/native/fragment-login-center-02.png)、[fragment-phone-number-00.png](../../design/roleplay-states/maoxiang/native/fragment-phone-number-00.png) / [01](../../design/roleplay-states/maoxiang/native/fragment-phone-number-01.png)、[fragment-verification-code-00.png](../../design/roleplay-states/maoxiang/native/fragment-verification-code-00.png)、[home-dialog-gender-selection-01.png](../../design/roleplay-states/maoxiang/native/home-dialog-gender-selection-01.png)、[home-dialog-interests-selection-00.png](../../design/roleplay-states/maoxiang/native/home-dialog-interests-selection-00.png)、[privacy-webview-00.png](../../design/roleplay-states/maoxiang/native/privacy-webview-00.png)。

### 3.2 首页、发现与搜索（专题 2、3、4）

- **链路**：推荐/角色/故事/对话剧情/视频多频道卡片流 → 上下滑切换/双击赞/长按原因反馈回传 → 活动展开收起浮标与通知引导 → 搜索（全部/角色与故事/仅角色/仅剧情/仅故事）→ 关联作品连续流（单独区分创作者受限态与无作品态）。
- **代码依据**：`DataLayerRepoImpl@classes20.dex`、`SearchType@classes13.dex`、`SearchMainActivity`、`BotRelatedStoryListActivity`（E2）。
- **原生布局 PNG（E2）**：[home-fragment-feed-item-feedback-00.png](../../design/roleplay-states/maoxiang/native/home-fragment-feed-item-feedback-00.png)、[home-layout-activity-entrance-00.png](../../design/roleplay-states/maoxiang/native/home-layout-activity-entrance-00.png)、[home-dialog-notification-guide-layout-00.png](../../design/roleplay-states/maoxiang/native/home-dialog-notification-guide-layout-00.png) / [01](../../design/roleplay-states/maoxiang/native/home-dialog-notification-guide-layout-01.png)、[search-main-fragment-00.png](../../design/roleplay-states/maoxiang/native/search-main-fragment-00.png) / [01](../../design/roleplay-states/maoxiang/native/search-main-fragment-01.png)、[bot-related-story-list-layout-00.png](../../design/roleplay-states/maoxiang/native/bot-related-story-list-layout-00.png) / [01](../../design/roleplay-states/maoxiang/native/bot-related-story-list-layout-01.png) / [02](../../design/roleplay-states/maoxiang/native/bot-related-story-list-layout-02.png)。

### 3.3 聊天核心：IM/AVG 双模、浅色聊天、深度思考与输入 V2（专题 5–13）

- **核心机制与代码依据（E2）**：
  - `GamePlayStoryMode` 控制 IM 与 AVG 在 500ms 纯淡入淡出中共用聊天引擎；`MxChatActivity` 提供 `#EBEBEB` 浅色聊天。
  - `SendLifecycleTerminalState` 将「请求链路超时」与「打字机展示超时」分离，避免已收到内容误发重连。
  - `chat_item_action_config_default.json` 配 11 项默认菜单，但每条消息由 `DialogueProperty` 逐条开关权限。
  - `replaceDialogue` 改写写入角色记忆；按轮删除（`DeleteDialogueRoundsRequest`）保留已生成记忆；回溯带 `needRegenerate` 与 `plotWireId`，可能使衍生小说/广播剧进入历史冲突章节态。
  - 贴纸面板拆分为整页加载/失败与单张加载/失败加页脚翻页等待。
- **原生与流程 PNG**：
  - 沉浸、AVG 与浅色聊天（E2 原生）：[fragment-bot-game-view-03.png](../../design/roleplay-states/maoxiang/native/fragment-bot-game-view-03.png)、[bot-chat-avg-fragment-layout-01.png](../../design/roleplay-states/maoxiang/native/bot-chat-avg-fragment-layout-01.png)、[mxchat-activity-main-00.png](../../design/roleplay-states/maoxiang/native/mxchat-activity-main-00.png)、[mxchat-layout-custom-toolbar-00.png](../../design/roleplay-states/maoxiang/native/mxchat-layout-custom-toolbar-00.png)、[mxchat-layout-risk-tip-00.png](../../design/roleplay-states/maoxiang/native/mxchat-layout-risk-tip-00.png)。
  - NPC 气泡（8 态）、思考区与玩家输入（E2 原生）：[game-item-npc-chat-00.png](../../design/roleplay-states/maoxiang/native/game-item-npc-chat-00.png) / [01](../../design/roleplay-states/maoxiang/native/game-item-npc-chat-01.png) / [02](../../design/roleplay-states/maoxiang/native/game-item-npc-chat-02.png) / [03](../../design/roleplay-states/maoxiang/native/game-item-npc-chat-03.png)、[game-common-layout-chat-chard-deep-think-area-00.png](../../design/roleplay-states/maoxiang/native/game-common-layout-chat-chard-deep-think-area-00.png)、[game-common-role-play-new-style-chat-card-widget-00.png](../../design/roleplay-states/maoxiang/native/game-common-role-play-new-style-chat-card-widget-00.png)、[layout-player-saying-00.png](../../design/roleplay-states/maoxiang/native/layout-player-saying-00.png) / [02](../../design/roleplay-states/maoxiang/native/layout-player-saying-02.png)。
  - 输入栏 V2（E2 原生）与贴纸流程（5 态 `inferred` 推测）：[game-common-layout-content-input-view-input-layout-v2-00.png](../../design/roleplay-states/maoxiang/native/game-common-layout-content-input-view-input-layout-v2-00.png) / [01](../../design/roleplay-states/maoxiang/native/game-common-layout-content-input-view-input-layout-v2-01.png) / [02](../../design/roleplay-states/maoxiang/native/game-common-layout-content-input-view-input-layout-v2-02.png) / [03](../../design/roleplay-states/maoxiang/native/game-common-layout-content-input-view-input-layout-v2-03.png)、[new-input-common-biz-layout-new-input-edit-mode-00.png](../../design/roleplay-states/maoxiang/native/new-input-common-biz-layout-new-input-edit-mode-00.png)、[mx-flow-sticker-01.png](../../design/roleplay-states/maoxiang/flows/inferred/mx-flow-sticker-01.png) / [02](../../design/roleplay-states/maoxiang/flows/inferred/mx-flow-sticker-02.png) / [03](../../design/roleplay-states/maoxiang/flows/inferred/mx-flow-sticker-03.png) / [04](../../design/roleplay-states/maoxiang/flows/inferred/mx-flow-sticker-04.png) / [05](../../design/roleplay-states/maoxiang/flows/inferred/mx-flow-sticker-05.png)。
  - 模型与删除页（E2 原生）：[game-common-chatmodel-selected-item-layout-00.png](../../design/roleplay-states/maoxiang/native/game-common-chatmodel-selected-item-layout-00.png)、[game-common-chatmodel-vip-entrance-item-layout-00.png](../../design/roleplay-states/maoxiang/native/game-common-chatmodel-vip-entrance-item-layout-00.png)、[botchat-activity-delete-00.png](../../design/roleplay-states/maoxiang/native/botchat-activity-delete-00.png) / [01](../../design/roleplay-states/maoxiang/native/botchat-activity-delete-01.png)、[llm-status-dialog-layout-ad-limit-00.png](../../design/roleplay-states/maoxiang/native/llm-status-dialog-layout-ad-limit-00.png)。

### 3.4 故事剧情、演出剧场与互动漫剧（专题 14–17、48–49）

- **链路**：`StartPlayRequest` 区分新建/续玩/跳章 → 章节目标与成功条件挑战 → 多结局解锁（继续聊/回选项点/探索其他结局/永不结束的自由探索/分享结局）→ 轻剧情进出；演出模式（`PerformChatActivity`）对旁白、NPC、开场、目标、结局各设带勾选模板；互动剧支持分集倍速锁、弹幕、投票与自写续集。
- **原生布局 PNG（E2）**：[game-item-target-chat-01.png](../../design/roleplay-states/maoxiang/native/game-item-target-chat-01.png)、[chat-perform-all-root-layout-02.png](../../design/roleplay-states/maoxiang/native/chat-perform-all-root-layout-02.png)、[chat-perform-avg-npc-item-layout-00.png](../../design/roleplay-states/maoxiang/native/chat-perform-avg-npc-item-layout-00.png)、[chat-perform-widget-im-receive-content-01.png](../../design/roleplay-states/maoxiang/native/chat-perform-widget-im-receive-content-01.png)、[drama-dialog-drama-group-select-interactive-episode-item-02.png](../../design/roleplay-states/maoxiang/native/drama-dialog-drama-group-select-interactive-episode-item-02.png)、[drama-item-interactive-relay-option-02.png](../../design/roleplay-states/maoxiang/native/drama-item-interactive-relay-option-02.png)、[drama-layout-interactive-branch-video-end-00.png](../../design/roleplay-states/maoxiang/native/drama-layout-interactive-branch-video-end-00.png) / [01](../../design/roleplay-states/maoxiang/native/drama-layout-interactive-branch-video-end-01.png)。

### 3.5 双轨记忆、「专属设定」与 AI 伙伴（专题 18–21）

- **链路与代码依据（E2）**：
  - `BotMemoryActivity` 行 `3129/3140` 与 `3171/3182` 互换编辑/完成键；行 `3403/3416` 整页空容器替换正文；行 `4020–4081` 仅事件为空时保留顶部资料并把编辑键透明度降至 `0.5`。记忆页与专属设定页均带防截屏录屏约束。
  - 「Ta 的心声」生成独白与肖像卡（配收到/打开音效），可一键替换聊天背景；「专属设定」无损叠加在作者原卡之上，仅自己生效。
- **核心流程 PNG（记忆 8 态：4 张 `reconstructed` 代码还原 + 4 张 `inferred` 推测）**：
  - 代码还原（E2）：整页无记忆 [mx-flow-memory-02.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-memory-02.png)、有资料无事件 [mx-flow-memory-03.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-memory-03.png)、查看记忆 [mx-flow-memory-04.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-memory-04.png)、管理事件 [mx-flow-memory-05.png](../../design/roleplay-states/maoxiang/flows/reconstructed/mx-flow-memory-05.png)
  - 逻辑推测（E2/E3）：记忆生成中 [mx-flow-memory-01.png](../../design/roleplay-states/maoxiang/flows/inferred/mx-flow-memory-01.png)、确认遗忘 [mx-flow-memory-06.png](../../design/roleplay-states/maoxiang/flows/inferred/mx-flow-memory-06.png)、容量上限 [mx-flow-memory-07.png](../../design/roleplay-states/maoxiang/flows/inferred/mx-flow-memory-07.png)、会员已到期 [mx-flow-memory-08.png](../../design/roleplay-states/maoxiang/flows/inferred/mx-flow-memory-08.png)
- **原生布局 PNG（E2）**：[assets-memory-snapshot-dialog-layout-v2-00.png](../../design/roleplay-states/maoxiang/native/assets-memory-snapshot-dialog-layout-v2-00.png)、[assets-memory-card-item-layout-v2-01.png](../../design/roleplay-states/maoxiang/native/assets-memory-card-item-layout-v2-01.png) / [02](../../design/roleplay-states/maoxiang/native/assets-memory-card-item-layout-v2-02.png) / [03](../../design/roleplay-states/maoxiang/native/assets-memory-card-item-layout-v2-03.png)、[assets-memory-loading-view-00.png](../../design/roleplay-states/maoxiang/native/assets-memory-loading-view-00.png)、[activity-character-setting-00.png](../../design/roleplay-states/maoxiang/native/activity-character-setting-00.png)、[botchat-layout-special-setting-stub-editable-00.png](../../design/roleplay-states/maoxiang/native/botchat-layout-special-setting-stub-editable-00.png) / [01](../../design/roleplay-states/maoxiang/native/botchat-layout-special-setting-stub-editable-01.png)、[bot-partner-activity-bot-change-00.png](../../design/roleplay-states/maoxiang/native/bot-partner-activity-bot-change-00.png)、[bot-partner-bot-item-llm-summary-chat-01.png](../../design/roleplay-states/maoxiang/native/bot-partner-bot-item-llm-summary-chat-01.png)。

### 3.6 语音通话、扩展玩法与聊天衍生（专题 22–27、29–36）

- **链路**：语音消息/ASR、TTS（跳过括号）、1–3 音色混音与实时通话（`RealtimeCallSessionImpl@classes26.dex`）；心动指令（`PlayModeServiceImpl@classes20.dex`）、手机聊天（包内文案现 2 猫粮/次，线上为准 E3）、查角色手机、陪伴空间（触摸反馈待实机验 E3）、礼物（有效轮数与售罄态）；衍生小说/手帐/广播剧、浮动多任务快照卡、8 阶段记忆卡、合拍与分享剧情接管（覆盖原作旧聊天带不可恢复确认）。
- **原生布局 PNG（E2）**：[fragment-bot-real-time-call-00.png](../../design/roleplay-states/maoxiang/native/fragment-bot-real-time-call-00.png)、[view-real-time-guide-00.png](../../design/roleplay-states/maoxiang/native/view-real-time-guide-00.png)、[game-common-layout-content-input-view-voice-layout-v2-00.png](../../design/roleplay-states/maoxiang/native/game-common-layout-content-input-view-voice-layout-v2-00.png)、[create-voice-fragment-00.png](../../design/roleplay-states/maoxiang/native/create-voice-fragment-00.png)、[layout-dialogue-snapshot-float-00.png](../../design/roleplay-states/maoxiang/native/layout-dialogue-snapshot-float-00.png) / [01](../../design/roleplay-states/maoxiang/native/layout-dialogue-snapshot-float-01.png) / [02](../../design/roleplay-states/maoxiang/native/layout-dialogue-snapshot-float-02.png) / [03](../../design/roleplay-states/maoxiang/native/layout-dialogue-snapshot-float-03.png)、[layout-collaborate-choose-self-photo-00.png](../../design/roleplay-states/maoxiang/native/layout-collaborate-choose-self-photo-00.png)、[chat-share-activity-dialogue-video-sharing-00.png](../../design/roleplay-states/maoxiang/native/chat-share-activity-dialogue-video-sharing-00.png) / [01](../../design/roleplay-states/maoxiang/native/chat-share-activity-dialogue-video-sharing-01.png)、[chat-share-media-type-choose-dialog-layout-00.png](../../design/roleplay-states/maoxiang/native/chat-share-media-type-choose-dialog-layout-00.png)、[fragment-video-preview-layout-01.png](../../design/roleplay-states/maoxiang/native/fragment-video-preview-layout-01.png)。

### 3.7 UGC 创作工坊、素材与装扮（专题 37–47）

- **链路**：手动/智能/模板/AI 创作助手（`UGCAgent`、`CreationAgent`）→ 独立角色表单（含共享角色同步修改警示与私密开关）或多角色互动故事 → AI 生图（1.0–4.0/画风/参考图）与 AI 视频（Seedance 2.5）→ 草稿/送审/版本回滚 → 装扮限量上架。
- **原生布局 PNG（E2）**：[ugc-common-role-form-fragment-01.png](../../design/roleplay-states/maoxiang/native/ugc-common-role-form-fragment-01.png) / [02](../../design/roleplay-states/maoxiang/native/ugc-common-role-form-fragment-02.png) / [03](../../design/roleplay-states/maoxiang/native/ugc-common-role-form-fragment-03.png) / [05](../../design/roleplay-states/maoxiang/native/ugc-common-role-form-fragment-05.png)、[ugc-fragment-plot-block-00.png](../../design/roleplay-states/maoxiang/native/ugc-fragment-plot-block-00.png)、[ugc-fragment-plot-option-dialog-00.png](../../design/roleplay-states/maoxiang/native/ugc-fragment-plot-option-dialog-00.png)、[ugc-fragment-plot-story-00.png](../../design/roleplay-states/maoxiang/native/ugc-fragment-plot-story-00.png)、[ugc-viewstub-storyboard-edit-view-empty-01.png](../../design/roleplay-states/maoxiang/native/ugc-viewstub-storyboard-edit-view-empty-01.png) / [02](../../design/roleplay-states/maoxiang/native/ugc-viewstub-storyboard-edit-view-empty-02.png)、[ugc-gen-image-edit-gen-style-bottom-fragment-00.png](../../design/roleplay-states/maoxiang/native/ugc-gen-image-edit-gen-style-bottom-fragment-00.png)、[ugc-gallery-main-fragment-01.png](../../design/roleplay-states/maoxiang/native/ugc-gallery-main-fragment-01.png) / [02](../../design/roleplay-states/maoxiang/native/ugc-gallery-main-fragment-02.png)。

### 3.8 社区消息、商业化、个人中心与安全治理（专题 50–64）

- **链路**：本人/访客主页与合集、两级评论（仅一级可置顶）、角色参演授权与退出、拉黑；最近列表移除与按轮删消息接口分离；应用内推送高优先级队列；会员中心有效/过期/签约、猫粮与激励广告、生成失败独立退款态、创作者收益分三栏；未成年模式（引导/介绍/设密/时间锁/宵禁）与隐私四开关；豆包角色迁移（2026-10-15 已结束，列为历史能力）。
- **原生布局 PNG（E2）**：[list-item-recent-chat-00.png](../../design/roleplay-states/maoxiang/native/list-item-recent-chat-00.png) / [04](../../design/roleplay-states/maoxiang/native/list-item-recent-chat-04.png)、[activity-interactive-msg-00.png](../../design/roleplay-states/maoxiang/native/activity-interactive-msg-00.png)、[fragment-history-list-00.png](../../design/roleplay-states/maoxiang/native/fragment-history-list-00.png)、[innerpush-view-in-app-push-layout-00.png](../../design/roleplay-states/maoxiang/native/innerpush-view-in-app-push-layout-00.png)、[member-center-during-fragment-layout-00.png](../../design/roleplay-states/maoxiang/native/member-center-during-fragment-layout-00.png)、[member-benifits-card-view-layout-01.png](../../design/roleplay-states/maoxiang/native/member-benifits-card-view-layout-01.png)、[payment-coin-charge-dialog-fragment-00.png](../../design/roleplay-states/maoxiang/native/payment-coin-charge-dialog-fragment-00.png)、[ui-watch-ad-for-coin-01.png](../../design/roleplay-states/maoxiang/native/ui-watch-ad-for-coin-01.png) / [02](../../design/roleplay-states/maoxiang/native/ui-watch-ad-for-coin-02.png)、[user-profile-edit-fragment-00.png](../../design/roleplay-states/maoxiang/native/user-profile-edit-fragment-00.png) / [04](../../design/roleplay-states/maoxiang/native/user-profile-edit-fragment-04.png)、[fragment-setting-privacy-00.png](../../design/roleplay-states/maoxiang/native/fragment-setting-privacy-00.png)、[teen-protection-activity-introduce-00.png](../../design/roleplay-states/maoxiang/native/teen-protection-activity-introduce-00.png)、[teen-protection-activity-set-password-00.png](../../design/roleplay-states/maoxiang/native/teen-protection-activity-set-password-00.png)、[teen-protection-fragment-introduce-05.png](../../design/roleplay-states/maoxiang/native/teen-protection-fragment-introduce-05.png)、[ui-common-dialog-layout-00.png](../../design/roleplay-states/maoxiang/native/ui-common-dialog-layout-00.png) / [05](../../design/roleplay-states/maoxiang/native/ui-common-dialog-layout-05.png)。

---

## 四、覆盖边界与未实机验证清单

1. **严格区分还原与推测**：916 张猫箱独立 PNG 中，`native/` 844 张、`flows/reconstructed/` 16 张、`moments/reconstructed/` 4 张共 **864 张**为原生 XML 代码还原；`moments/inferred/` 43 张与 `flows/inferred/` 9 张共 **52 张**为依据文案与 RPC 逻辑绘制的推测态；**实机截图为 0 张**。
2. **未逐一展开的布局分母**：全包 6,076 份默认布局混有大量抖音/电商/直播/广告底座组件，25 个一方 Activity 无直接原生 XML（动态载入 Fragment 或 Lynx/Web 页面），不把布局文件数当作应用屏数。
3. **未实机确认项（E3）**：服务端 Lynx 远端页面实际像素排版、实时猫粮/会员售价与广告频次、陪伴空间触摸反馈、互动装扮、推荐与记忆摘要服务端算法、以及 64 号专题（豆包角色迁移已于 2026-10-15 结束）之外部分历史开关的现行状态。
