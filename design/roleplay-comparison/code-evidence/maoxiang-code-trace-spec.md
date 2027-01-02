# 猫箱（Parallel Odyssey v2.39.0）全 15 模块代码追溯、路由与状态机实证规范

> **适用范围**：本文件为 Product Builder（开发助手）面向 **设计师、数据分析师、文案助手及 Mira Bot** 输出的一手逆向代码证据库，用于逐项核对功能入口、页面路由、触发条件、状态切换、异常分支与代码依据。  
> **数据来源**：`references/parallel-odyssey-2.39.0/apks/parallel-odyssey-2.39.0.apk`（SHA-256 `f2b96b15df48d5e26a57de7f868c80dbf98bd58421c25a3ef87e34a2c1f82805`）、33 个 DEX 反汇编 Smali（`com.story.ai` 47,294 类 + `com.saina` 15,072 类）、`AndroidManifest.xml`、全量 `res/` 与 `assets/parallel_lynx_config.json`。  
> **配套机读清单**：[maoxiang-routes-and-activities.json](maoxiang-routes-and-activities.json) · [15-modules-state-inventory.json](15-modules-state-inventory.json)

## 证据分级标准（严禁将推测当实证）

- **`[CODE]` 代码实证**：直接在 Smali 类/方法/行号、AndroidManifest、`RouteTable`、`StoryApiService` 802 个 RPC、`com.saina.story_api.model` 576 个状态枚举或 `ErrorCode`（482 项）中定位到控制流与字段定义。
- **`[RESOURCE]` 资源/文案佐证**：在 `res/layout/`、`res/values/strings.xml`、`assets/`（如 `parallel_lynx_config.json`）存在明确布局、文案或配置，但前端渲染或服务端条件未在客户端本地完全闭环。
- **`[UNVERIFIED]` 未实机验证/远端动态**：由 ByteDance Gecko CDN 下发的远端 Lynx/Ivy 模板像素布局、线上 A/B 灰度策略、真实支付回调、服务端审核策略、实机动效时序与软键盘高度。

## 全包覆盖总览

| 维度 | 实测计数 | 工程说明 |
|---|---:|---|
| 第一方 Activity（`com.story.ai` / `com.saina` / `com.parallel`） | 87 | 100% 完成宿主与渲染类型归因（已补齐先前 25 个未直接关联 XML 的入口，见文末总表） |
| `parallel://` SmartRouter 路由 URI | 96 | 覆盖全部原生主业务、弹窗、二级页与调试入口 |
| `OpenLoginFrom` 登录拦截入口 | 32 | 明确界定未登录点击后跳 `parallel://login` 的全量业务边界 |
| `IvyPluginService`（Lynx/Ivy 动态容器）调用方 | 41 | 覆盖朋友圈、皮肤装扮、会员中心、猫粮面板、心声、对话快照、视频创作等动态业务 |
| `StoryApiService` RPC 接口 | 802 | 覆盖聊天、剧情、记忆、朋友圈（15 个）、衍生内容、创作、商业化、风控 |
| 协议状态枚举 / 业务错误码 | 576 / 482 | `com.saina.story_api.model.*` 与 `com.saina.story_editor.model.ErrorCode` |

---

## 重点旗舰拆解：模块 7 · 猫箱朋友圈（FriendCircle / Moments）

> **核心工程结论（给设计师、数据分析师与文案助手的关键红线）**：
> 1. **容器架构 `[CODE]`**：猫箱朋友圈的**入口挂件、未读红点、首次引导弹窗、未登录拦截、状态路由分发、JSB 事件桥接、全部 15 个后端 RPC 与 59 个数据模型/状态枚举、81 条原生字符串**均在 APK 中 `[CODE]` 实证；但朋友圈**主列表页、首次欢迎页、载入等待页、单角色朋友圈主页**的界面本体通过 `FriendCircleConfig.pagesUrl`（`FriendCirclePages` 的 4 个 URL）在运行时由 `IvyPluginService`（Lynx/Gecko CDN，见 `assets/parallel_lynx_config.json`：`ai_friend_cycle` / `momentsDetail` / `userInfo`，白名单 `lf0-geckocdn.bytedance.net`、`lf-sourcecdn-tos.bytegecko.com`）或 `WebActivity` 远端加载。
> 2. **还原边界 `[UNVERIFIED]`**：APK 内 `assets/` **不含**朋友圈的离线 `.lynx` 前端包。因此设计师绘制朋友圈主页面 12 态 PNG 时，**必须显式标注为「基于原生协议模型 + 81 条原生文案 + 猫箱设计令牌的代码推演还原图」**，不能标注为原生 XML 还原或实机截图；仅入口挂件（`home_moments_layout.xml`）与引导弹窗（`home_moments_guide_dialog_layout.xml`）属于原生 XML 还原。

### 7.1 入口与双路由分发链 `[CODE]`

1. **最近页顶部入口**：`MomentsEntranceWidget`（`home_moments_layout.xml`）+ `MomentsEntranceViewModel` + 红点桥 `MomentsEntranceBadgeBridge`（`ve6/a.smali`，badge key=`"moment"`，最大展示 `"99+"`）+ 首次引导 `MomentsGuideDialog`（`home_moments_guide_dialog_layout.xml`，`home_moments_guide_desc_text`="快来发布动态和探索角色朋友圈吧～"）。
2. **角色详情面板入口**：`BotMomentsWidget` + `BotMomentsViewModel`（`parallel_moments_profileentrance`="Ta 的朋友圈" / `parallel_moments_enter_moments`="查看Ta的朋友圈"）。
3. **点击后精确状态分发**（`MomentsEntranceViewModel.HK()` L579–L735，`BotMomentsViewModel` L699–L770）：
   - **未登录拦截**：检查 `LoginStatusApi.isLogin()`，为 `false` 时跳转 `parallel://login?open_login_from=moments`（`RouteTable$Login$OpenLoginFrom.MOMENTS`）。
   - **状态预检**：已登录时调用 `StoryApiService.getFriendCircleStatus()`，若 `statusCode != 0` 弹错误 Toast；若 `statusCode == 0`，按 `FriendCircleStatus` 三路分发：
     - `FriendCircleStatus.Disabled` → 打开 `FriendCirclePages.welcomePageUrl`（首次开启/邀请角色引导页）
     - `FriendCircleStatus.Initializing` → 打开 `FriendCirclePages.loadingPageUrl`（朋友圈初始化载入页）
     - `FriendCircleStatus.Enabled` → 打开 `FriendCirclePages.friendCirclePageUrl`（朋友圈主动态流）
   - **单角色入口**：从 `BotMomentsViewModel` 进入时打开 `FriendCirclePages.characterFriendCirclePageUrl` 并传参 `story_id`。
   - **容器选择**：拼接 `from_page`、`entrance="main"` 后，URL 含 `"webview"` 走 `SmartRouter`（`WebActivity`），否则走 `IvyPluginService` 并注入缓存键 `momentsDetail`、`userInfo`（来自 `storypanel/detail/extend/moments/f.smali` 的 `moments_user_sp`）。

### 7.2 猫箱朋友圈 12 项必核状态 + 4 项独有扩展状态逐条实证

| 序号 | 状态名称 | 存在性判定 | 进入条件与触发动作 | 状态切换与数据流 | 异常分支与限制 | 代码与资源依据 | 证据等级 |
|---|---|---|---|---|---|---|---|
| 1 | 首次进入（未开通 / 引导） | 存在 | ① 最近页首次露出 `MomentsGuideDialog`；② 点击入口后 `GetFriendCircleStatusResponse.status == Disabled` | 弹出引导确认「知道了」→ 进 `welcomePageUrl` → 展示「探索角色朋友圈」「发布你的朋友圈」「观察角色间互动」→ 调 `getFriendCircleCandidates` 拉取聊过的角色 → `inviteFriendCircleCharacter(storyIds, canInteract)` → 进入 `Initializing` | 暂无聊过角色：`parallel_moments_no_chatted_characters`（「暂无聊过的角色」+「快去找角色聊天吧～」）；只选 1 位二次确认「确认只邀请 {num} 位角色吗？」；超额提示「最多邀请 {num} 位」「剩余 {num} 位角色名额将作废」 | `MomentsGuideDialog.smali`、`MomentsEntranceViewModel.smali:L606-618`、`FriendCircleStatus.Disabled`、`FriendCirclePages.welcomePageUrl`、`InviteFriendCircleCharacterRequest` | `[CODE]`（流程与文案）/`[UNVERIFIED]`（Lynx 像素） |
| 2 | 加载中（初始化载入 / 历史加载） | 存在 | ① 刚邀请角色后 `status == Initializing`；② 单角色解锁中；③ 列表翻页拉历史 | ① 打开 `loadingPageUrl`：「朋友圈载入中...」「退出不影响载入，完成后将通知你」；后台经 JSB `FriendCircleCharacterInit` → `FriendCircleCharacterInitDone` / `FriendCircleDone` 推进；② 单角色 `FriendCircleCharacterStatus.Initializing` 展示「解锁中，稍后回来再看」；③ 下拉/上拉展示「历史动态载入中」 | 网络失败由远端页重试；离开页面后台继续初始化并推送「朋友圈载入完成」通知 | `MomentsEntranceViewModel.smali:L624-635`、`FriendCircleStatus.Initializing`、`FriendCircleCharacterStatus.Initializing`、`JSBMsgSubType.FriendCircleCharacterInit/Done`、`parallel_moments_loading_status`、`parallel_moments_history_loading` | `[CODE]`/`[UNVERIFIED]` |
| 3 | 空列表（无角色 / 无动态） | 存在 | 已开通或候选为空，且 `GetFriendCirclePostsResponse.posts` 为空或未邀请有效角色 | 引导「快去邀请角色加入朋友圈吧～」或「暂无聊过的角色 / 快去找角色聊天吧～」；点击拉起角色邀请列表 | 所有已邀角色均过期或冻结时转为续期/冻结态引导 | `GetFriendCirclePostsResponse`、`parallel_moments_invite_info`、`parallel_moments_no_chatted_characters`、`parallel_moments_go_chat_with_characters` | `[CODE]`/`[RESOURCE]` |
| 4 | 角色发布动态（AI 主动发帖） | 存在 | 角色已加入且在有效期内（`validityEndTime` 未到期）、未被冻结（`frozen=false`）且 `FriendCircleCharacterSettings.canSendPost == true` | 服务端按 `FriendCircleTopicType`（`ChatReview` 聊天回忆 / `ShareLife` 日常生活）与 `FriendCircleContentType`（`Text` / `ImageAndText`）生成动态，通过 `JSBMsgSubType.FriendCirclePostDone` 与 `BadgeOverview.friend_circle_badge_cnt` 推红点/新消息数，客户端 `home_moments_layout` 刷新红点与未读头像 | 角色被封禁/违规冻结（`FriendCircleCharacterStatus.Frozen`）后停止发帖，不扣除剩余天数；用户可在角色管理关闭「是否允许角色发朋友圈」 | `FriendCircleCharacterSettings.canSendPost`、`FriendCircleTopicType`、`FriendCircleContentType`、`JSBMsgSubType.FriendCirclePostDone`、`BadgeOverview`、`parallel_moments_allow_ai_post` | `[CODE]` |
| 5 | 用户发布动态与查看动态 | 存在 | 点击「发布新动态」进入发帖态；在 `friendCirclePageUrl` / `characterFriendCirclePageUrl` 浏览 `GetFriendCirclePostsResponse.posts` | **用户发帖**：输入文案（限 `FriendCircleBasicInfo.maxWordCount`、剩 `remainingPostCount` 条）+ 选图（`FriendCircleImage`）+ 谁可以看（`FriendCirclePostVisibleType`：`Public`/`PartlyVisible`/`Private` + `FriendCircleVisibleScope.storyIds`）+ 提醒谁看（`mentionedUserIds`）→ `sendFriendCirclePost` → 经 `ReviewScene.FriendCircle` 审核（`FriendCirclePostStatus`：`Draft`/`ReviewWaiting`/`ReviewPass`/`ReviewUnPass`）。**查看动态**：渲染 `senderInfo`（`actorType` 区分角色/用户）、正文、`images`（含宽高）、`sendTime`、`likedUsers`、`comments`、`mentionedUsers` | 未填内容：`parallel_moments_empty_content_error`；超字数：`parallel_moments_max_length_error`；达今日上限：`FriendCirclePostLimitExceeded` / `parallel_moments_max_publish_error` / `parallel_moments_info_maxpublishtoast`；无免费名额忙碌：`FriendCirclePostBusyNoFreeInvite`；敏感词审核不通过：`FriendCirclePostReviewNotPass` / `parallel_moments_sensitive_content_error` | `SendFriendCirclePostRequest`、`FriendCirclePost`、`FriendCircleBasicInfo`、`FriendCirclePostStatus`、`FriendCirclePostVisibleType`、`ErrorCode.FriendCircle*`、`ReviewScene.FriendCircle` | `[CODE]` |
| 6 | 用户点赞 | 存在 | 点击动态卡片点赞按钮 | 调 `StoryApiService.likeFriendCirclePost(postId, like=true/false)`，乐观或回包更新 `FriendCirclePost.userLike` 与 `likedUsers` 列表 | 动态被删、角色冻结或网络失败返回非 0 `statusCode` 回滚状态 | `LikeFriendCirclePostRequest`、`LikeFriendCirclePostResponse`、`FriendCirclePost.userLike/likedUsers` | `[CODE]` |
| 7 | 用户评论（含回复他人评论） | 存在 | 点击评论图标（默认占位「发表评论：」）或点击某条评论（占位「回复{name}：」） | 调 `StoryApiService.postFriendCircleComment(postId, content, repliedCommentId)`，提交后经 `ReviewScene.FriendCircleComment` 校验，成功返回 `FriendCircleComment` 插入列表 | 评论失败提示 `parallel_moments_comment_fail_toast`（「评论失败」）；敏感内容拦截 `parallel_moments_sensitive_message`；目标含敏感内容角色无法互动 `parallel_moments_safetycheck_char_ban_toast` | `PostFriendCircleCommentRequest/Response`、`FriendCircleComment`、`ReviewScene.FriendCircleComment`、`parallel_moments_reply_to_default/name` | `[CODE]` |
| 8 | 角色回复评论 & 角色间互评（修罗场） | 存在 | 用户发动态或评论后，满足 `canReplyUser == true`；多角色同时在场且 `canInteract == true` | 服务端生成角色评论（`FriendCircleComment` 中 `actorInfo` 为角色，`repliedCommentActorInfo` 指向被回复者），经 `JSBMsgSubType.FriendCircleNotice` / `UnreadFriendCircleNoticeInfo`（`imageUrl`, `unreadCount`）推送「{num}条新消息」，更新互动消息箱与单角色角标（`getFriendCircleCharacterNoticeNum`） | 角色冻结/过期或用户关闭 `canReplyUser`/`canInteract` 时不触发；带 `@提醒谁看`（`mentionedUserIds`）提高回复优先级与速度 | `FriendCircleCharacterSettings.canReplyUser/canInteract`、`FriendCircleNoticeJSBMsgBody`、`UnreadFriendCircleNoticeInfo`、`StoryApiService.getFriendCircleInteractCharacters`、`parallel_moments_character_interaction` | `[CODE]` |
| 9 | 查看大图 | 推断存在（远端 Lynx / 原生桥） | 点击 `FriendCirclePost.images` 中任意缩略图 | `FriendCircleImage` 明确携带 `url`/`uri`/`width`/`height`；猫箱原生具备全屏看图宿主 `PreviewPhotoHostActivity` 与 `PictureViewerActivity`（`parallel://ugc_picture_viewer`） | 图片加载失败或远端 Lynx 自研灯箱手势细节无法仅凭 APK 确认 | `FriendCircleImage.smali`、`PreviewPhotoHostActivity`、`PictureViewerActivity` | `[RESOURCE]`/`[UNVERIFIED]` |
| 10 | 跳转私聊 / 角色主页联动 | 存在 | 在朋友圈点击角色头像/名称，或从角色详情点击「Ta 的朋友圈」反向互通 | 从角色面板经 `BotMomentsViewModel` 传 `story_id` 进入 `characterFriendCirclePageUrl`；反向由 Lynx 调 `SmartRouter` 跳 `parallel://bot_gameplay_new` 或 `parallel://gameplay_new` 进入聊天 | 角色已被封禁时提示 `parallel_moments_char_ban_toast`（「角色被封禁」）或展示冻结说明 | `BotMomentsViewModel.smali`、`FriendCirclePages.characterFriendCirclePageUrl`、`parallel_moments_char_ban_toast` | `[CODE]`（进入链）/`[UNVERIFIED]`（Lynx 回跳按钮样式） |
| 11 | 操作菜单与角色管理 | 存在（角色设置/权限实证；单帖删除/举报未在 RPC 独立暴露） | 进入「角色管理」（`parallel_moments_character_management`）或单帖详情 | **已代码实证**：`getFriendCircleCharacterSettings` / `updateFriendCircleCharacterSettings` 可开关三项权限（`canSendPost`、`canReplyUser`、`canInteract`）；支持可见性设置（公开/部分可见/私密）。**需注意**：`StoryApiService` 15 个 FriendCircle RPC 中**未出现**独立的 `deleteFriendCirclePost` 或 `reportFriendCirclePost` 方法名（可能复用了通用 `reportComment` / 远端 H5 接口或当前版本未开放单帖删除） | 严禁编造未经证实的「隐藏/屏蔽」菜单项，UI 标注需区分已确认的「角色管理/权限设置」与未验证的单帖菜单 | `Get/UpdateFriendCircleCharacterSettingsRequest`、`FriendCircleCharacterSettings`、`StoryApiService` 15 个 FriendCircle RPC 全表 | `[CODE]`（权限管理）/`[UNVERIFIED]`（单帖删除/举报） |
| 12 | 加载失败与网络异常 | 存在 | 入口状态预检失败或动态流/评论请求异常 | ① 入口 `getFriendCircleStatus` 非 0 或抛异常：`MomentsEntranceViewModel$doClickEntrance$1$1` 打日志 `queryMomentsEntranceStatus error:` 并弹 Toast；`BotMomentsViewModel$processEntranceClick$1$a` 弹 `xv5/n` Toast；② 远端 Lynx 页承接列表/详情失败与重试 | `FriendCircleConfig.pagesUrl == null` 时直接 `return` 静默拦截，防止空指针崩溃 | `MomentsEntranceViewModel.smali:L585-589`、`MomentsEntranceViewModel$doClickEntrance$1$1.smali`、`BotMomentsViewModel$processEntranceClick$1$a.smali:L90-165` | `[CODE]` |
| 13（扩展） | 角色朋友圈解锁 / 有效期 / 猫粮续期 | 存在（猫箱独有核心商业化闭环） | 角色未解锁（「待解锁」「解锁后查看更多」）或活跃时间到期（「已过期」「剩余活跃时间」） | 弹解锁窗「解锁 {x} 的朋友圈」→ 展示「免费解锁 {num} 次」或 `{price}猫粮` → 续期调 `renewFriendCircleCharacters(storyIds)` 返回 `goodsId` 走猫粮支付 → 提示「解锁成功」/「续期成功」；支持优惠券场景 `CouponUseScene.AIFriendCircle` | 角色冻结期间不扣除有效天数（`FriendCircleCharacterValidityInfo`） | `RenewFriendCircleCharactersRequest/Response`、`FriendCircleCharacterValidityInfo`、`CouponUseScene.AIFriendCircle`、`AssetType.AIFriendCircle`、`parallel_moments_botpopup_*`、`parallel_moments_renew*` | `[CODE]` |

---

## 全 15 模块逐项代码追溯总表（猫箱 v2.39.0）

### 模块 1 · 启动与登录（启动页、隐私、登录、年龄/实名、防沉迷、冷启动偏好）

- **功能入口**：桌面图标冷启动 / 外部深链 `DeeplinkActivity`（`parallel://`, `myparallelstory.com/share/`, `parallel.onelink.me`, `myparallelstory.zlinkurl.cn`）/ 32 处业务登录门禁（`OpenLoginFrom`）。
- **页面路由与宿主 `[CODE]`**：
  - 启动与隐私：`HomeActivity`（`home_splash_layout`）→ `MainProcessPrivacyAgreeActivity` / `SubProcessPrivacyTransferActivity`（`privacy_agreement`）→ `MainProcessPolicyPreviewActivity`（`BaseWebPolicyActivity`）。
  - 登录与区号：`LoginActivity`（`parallel://login`，`activity_login` + `fragment_login_center` + `fragment_onekey_login` + `fragment_phone_number` + `fragment_verification_code`）+ `AccountCountryPickerActivity`（`parallel://account_country_picker`）。
  - 首次偏好：`home_dialog_gender_selection`、`home_dialog_interests_selection`、`home_dialog_notification_guide_layout`。
  - 封禁/合规拦截：`ProbitActivity`（`parallel://probit`，`prohibit_code`）。
- **触发条件与状态切换 `[CODE]`**：
  - 首次启动链：隐私同意 → 年龄核验（`AgeCheckNextAction`：`NORMAL` / `IDENTITY` / `NOT_ADULT_MODE` / `EMERGENCY_CONTACT`）→ 性别与兴趣偏好（`saveUserGender` / `saveUserTags` / `preferencePopupChecked`）→ 推荐流首刷 → 滑动手势引导 → 通知权限引导。
  - 登录态切换：一键登录（`phone_one_click`）↔ 手机号输入 ↔ 6 位分格验证码（发送倒计时灰态 `#8A929C` → 可重发黑态，登录键 56dp 初始禁用 + 32dp 加载动画占位）↔ 第三方渠道；支持 `IvyPluginService` 手机号输入动态页（`phone_input_schema_empty` 降级原生）。
- **异常分支 `[CODE]`**：
  - 地区禁用：`ErrorCode.BannedCountryAccess`、`BannedCountryAccessWithFeedback`、`EditorBannedCountryAccess` → 跳转 `ProbitActivity`（`ProhibitCode`：`BIZ_PROHIBIT` / `BIZ_PROHIBIT_WITH_FEED_BACK` / `TLB_PROHIBIT`）。
  - 封禁与防沉迷：`BanStatus`（`Normal`/`PreBan`/`Banned`/`Appealing`/`AppealFail`）、`AntiAddictionStatus`（`Addicted`/`None`）、`ErrorCode.AntiAddictionBan`、`AntiAddictionPreWarning`、`UserBanned`、`multi_device_login_limit`。
  - 强更与版本兼容：`MainlandUpdateDialogActivity`（`parallel://update`，`update_dialog_activity`）。

### 模块 2 · 首页与发现（推荐流、分类、搜索、探索、负反馈、活动入口）

- **功能入口**：`HomeActivity`（`parallel://home`）底部主 Tab、右上搜索图标、活动浮标 `home_layout_activity_entrance`。
- **页面路由与宿主 `[CODE]`**：
  - 推荐卡流：`HomeActivity` → `fragment_feed_item_card` / `fragment_bot_game_view_feed_light` / `home_fragment_feed_item_feedback`。
  - 搜索与探索：`SearchMainActivity`（`parallel://search`，`search_main_activity` / `search_main_layout_v2` / `search_history_fragment` / `search_result_fragment` / `search_result_child_fragment`）+ `SearchDiscoverActivity`（`parallel://discover`，支持 `SearchDiscoveryPageResolver` 动态 Lynx 发现页，Schema 失效时降级原生）+ 内流连滑 `ExploreInnerFlowActivity`（`parallel://search_explore/inner_flow`）、`SearchResultInnerFlowActivity`（`parallel://search_result/inner_flow`）。
  - 榜单与话题：`StoryRankType`（`ALL`/`FemaleRank`/`MaleRank`）、`queryRankPage`、`queryTopic`。
- **触发条件与状态切换 `[CODE]`**：
  - 上下滑动切换卡片（支持 `StoryBizType` 12 类内容：`Default`/`Drama`/`BranchVideo`/`VideoPlot`/`VideoVotePGC`/`UGCVideo`/`MicroAnimation`/`Partner`/`Assistant`/`CreationAgent`/`Ad`/`FullScreenAd`）。
  - 长按卡面触发 `home_fragment_feed_item_feedback` 负反馈（立绘隐藏，保留底图与原因选项，提交写入后续 `GetFeedListRequest`）；双击点赞；左滑进作者主页（`BaseSwipeOtherProfileActivity`）。
  - 搜索：空输入态（历史记录 + 发现/热词）→ 联想/提交 → 分类结果 Tab（全部/角色与故事/仅角色/仅剧情/仅故事）→ 点击结果进内流无缝游玩。
- **异常分支 `[CODE]`**：
  - Lynx 发现页异常：`SearchDiscoveryPageResolver` 检测 `lynx_schema_missing` / `lynx_schema_invalid` 后丢弃动态页回落原生；搜索结果子页独立承载空态/网络错误重试；未成年人模式拦截活动 `ActivityTeenModeIntercept`。

### 模块 3 · 角色（角色卡、详情面板、专属设定、关联作品、AI 朋友/伙伴）

- **功能入口**：聊天顶栏/名称点击、首页作品卡片点击、伙伴中心入口。
- **页面路由与宿主 `[CODE]`**：
  - 角色详情与专属设定：`NewBotSettingActivity`（`parallel://bot_setting`，`botchat_activity_new_bot_setting`、`botchat_layout_special_setting_container`、空/可编辑/禁用三套 stub）、`CharacterSettingActivity`（`parallel://character_setting`，`activity_character_setting`）。
  - 关联作品：`BotRelatedStoryListActivity`（`parallel://bot_related_story_list`，含 `bot_related_story_ban_creator` 创作者受限模板）。
  - 专属 AI 伙伴：`BotPartnerActivity`（`parallel://bot_partner`）、`BotPartnerChangeActivity`（`parallel://bot_partner_change`，`bot_partner_activity_bot_change`）、`DebugBotPartnerActivity`（`parallel://bot_partner_debug`）。
- **触发条件与状态切换 `[CODE]`**：
  - 详情面板聚合扩展模块（`ExtendFunctionsWidget`）：相册、心声（`StoryHeartWidget`）、朋友圈（`BotMomentsWidget`）、陪伴空间（`CompanionSpaceEntryWidget`）、装扮（`CreatorSkinViewModel`）、关联故事、模型设置。
  - 伙伴创建与切换状态机：`PartnerStatus`（`ToBeCreated` → `Creating` → `Created` / `CreateFailed`），聊天中通过特殊消息行体现更换（`bot_partner_item_bot_change`）、设定更新（`bot_partner_bot_item_setting_update`）、通话提示（`bot_partner_bot_item_call_tips`）。
- **异常分支 `[CODE]`**：
  - 角色/创作者受限：`bot_related_story_ban_creator`（区分「不可查看」与「无作品」）、`bot_partner_widget_review_not_passed`（伙伴审核未通过）、`botchat_layout_bot_setting_disable`（设定不可编辑态）、`ErrorCode.UserStoryInfoDeleted` / `UserStoryInfoPermError`。

### 模块 4 · 聊天（IM / AVG / 浅色 MxChat、消息流式生成、输入栏、重试、改写、删除、回溯）

- **功能入口**：首页卡流直接输入、最近聊天点击、角色/故事详情进入、手机聊天入口。
- **页面路由与宿主 `[CODE]`**：
  - 沉浸角色聊天：`BotGameActivity`（`parallel://bot_gameplay`）、`BotGameNewActivity`（`parallel://bot_gameplay_new`，宿主 `BotGameNewFragment`，布局 `fragment_bot_game_view` + `bot_fragment_im_bot` / `bot_chat_avg_fragment_layout`）。
  - 故事聊天：`StoryGameActivity`（`parallel://gameplay`）、`StoryGameNewActivity`（`parallel://gameplay_new`）。
  - 浅色手机聊天：`MxChatActivity`（`parallel://mx_chat` / `parallel://local_mx_chat` 经 `MxChatEntryActivity` 中转，L1249–1290 实例化 `ChatMxRootFragment`，顶栏 `#EBEBEB` 44dp + 底部 `#F5F5F5` 输入层）。
  - 多选删除：`DeleteChatActivity`（`parallel://bot-delete-rounds`，`botchat_activity_delete`）。
  - 聊天回放：`botchat.replay.ReplayActivity`（`parallel://bot_chat/replay`）与 `game_bot.replay.ReplayActivity`（`parallel://game_bot/replay`）。
- **触发条件与状态切换 `[CODE]`**：
  - **引擎生命周期**：`com.story.ai.chatengine`（1,450 类），`EngineInstanceState`（`Idle` → `AttachedActive` ↔ `AttachedInactive` → `Destroyed`），SSE + WebSocket 双通道（`SseService`、`WebSocketEventDispatcher`、`ChatEventQueue`、`HistoryMessageQueue`、`StreamTextWriter`）。
  - **单条 AI 消息状态**：姓名区 + 正文区 + 深度思考折叠区（`game_common_layout_chat_chard_deep_think_area`）+ 展开区 + 状态区（正常 / 流式打字 / 继续说图标 / 懒加载重试区 `game_common_role_play_new_style_chat_card_status_retry_area`）。
  - **输入栏多态切换**：编辑态（文字+括号快捷键+图片槽 60dp+通话+贴纸+发送）↔ 语音按住态 ↔ ASR 实时识别波形态（`new_input_common_biz_layout_asr_anim`）↔ 剧情播放态 ↔ 选项展开态 ↔ 不可用遮罩态（`unavailable`）↔ 不可操作态（`unusable`）。
  - **灵感状态机**：`InspirationStatus`（`LOADING` → `FINISHED` / `FAILED` → `RETRY`）。
  - **扩展输入面板入口**（13 个已实证 Widget）：图片发送、对话快照、礼物、轻剧情、动态照片、手机聊天、小说、玩法指令、广播剧等。
  - **消息级操作**：长按菜单（`LongClickPopupLogicWidget`）支持复制、重生成、改写（`replaceDialogue`）、删除（`DeleteChatActivity`）、回溯（`storyBackTrack` / `storyPlotBackTrack`）、选段分享、举报（`reportDialogue`）。
  - **模型选择**：`game_common_chatmodel_selected_dialog_layout`（普通项与 VIP 会员项分离，`OpenLoginFrom.LLM_MODEL_SELECT`）。
- **异常分支 `[CODE]`**：
  - 传输与超时：`SendTransportException`、区分首包无响应与流式中断重试。
  - 频控与广告锁：`ChatLimitReason` 10 种原因（`RemainMsgZero`、`ReachIncentiveAdTime`、`ReachTickGlobalMsg`、`ReachTickStoryMsg`、`ReachUserWeightedMsgMax` 等）、`SendLimitStatus`（`Normal`/`Reach90Percent`/`ModelSlowEarlyWarning`/`ModelSlow`/`Reached`/`PartnerDeepthinkReached`）、`ResourceLimitStatus`（LLM/TTS/ASR/Voice/MixVoice 限流与恢复）、广告锁倒计时 `botchat_ad_lock_countdown_layout`。
  - 内容安全拦截：`ErrorCode.ModelInputTextSensitiveContentDetected`、`ModelInputImageSensitiveContentDetected`、`ModelInputAudioSensitiveContentDetected`、`BackTrackError`、`InputNotLatestPlay`。

### 模块 5 · 剧情（多章节、目标挑战、分支结局、版本升级、对话演出、互动漫剧）

- **功能入口**：故事卡片进入、聊天内章节进度条（`PlotChapterEntryWidget`）、轻剧情入口（`LightStoryEntryWidget`）、互动剧信息流。
- **页面路由与宿主 `[CODE]`**：
  - 故事主容器：`StoryGameNewActivity`（`parallel://gameplay_new`）、`game_common_item_chat_ending`、`new_input_explore_other_endings`。
  - 剧情演出：`PerformChatActivity`（`parallel://perform/chat`，`chat_perform_all_root_layout` + `chat_perform_im_root_layout`，含旁白/NPC/开场白/章节目标/结局五类带选段模板）。
  - 互动剧：`DramaActivity`（`parallel://drama/single_page`，`drama_fragment_container_play`、`drama_dialog_drama_selection`、`drama_layout_interactive_branch`、`drama_layout_interactive_branch_video`、`drama_layout_interactive_branch_video_end`）+ `DramaInnerFlowActivity`（`parallel://drama/inner_flow`）+ 接续组件 `DramaRelayTailWidget`（Lynx 弹层）。
- **触发条件与状态切换 `[CODE]`**：
  - 底层四层解耦：`storyId` → `versionId` → `playId` → `sectionId` / `nodeId` / `plotWireId`。
  - 游玩实例状态机：`StoryInstanceStatus`（`Init`/`Active`/`CanComplete`/`Completed`/`Failed`/`Reset`/`Refunded`）、`StoryInstanceChapterStatus`（`LOCKED`/`ACTIVE`/`CAN_COMPLETE`/`COMPLETED`）、`StoryInstanceChapterNodeStatus`（`LOCKED`/`AVAILABLE`/`PROCESSING`/`COMPLETED`/`FAILED`）。
  - 挑战与结局：`ChatChallengeStatus`（`Success`/`Failed`/`OffTopicFailed`）、`PlayEndingType`（`Passed`/`Failed`/`OffTopicFailed`）→ 触发结局卡与「探索其他结局」。
  - 作品升级：`MainBotUpgradeDialog` + `upgradeStoryVersion`（检测到作者发布新 `versionId` 时提示升级，可能要求重置或新建 `playId`）。
  - 互动剧分支与投票：`selectInteractiveDramaBranch`、`submitInteractiveDramaOption`、`submitInteractiveDramaVote`、`postDanmaku`。
- **异常分支 `[CODE]`**：
  - 版本不兼容与下线：`ErrorCode.InteractiveDramaBranchOffline`、`InteractiveDramaEpisodeUnfinished`、`InteractiveDramaNotEnabled`、`VoteActivityClosed`、`VoteSlotsFull`、`VoteAlreadyCast`、`GamePlayRightsInsufficient`、`GamePlayRightsInsufficientOldVersion`。

### 模块 6 · 记忆（长期记忆详情、资料/事件分层编辑、记忆卡、历史冲突）

- **功能入口**：聊天顶栏/角色详情进入记忆页；聊天内生成/接收记忆卡弹窗。
- **页面路由与宿主 `[CODE]`**：
  - 记忆管理页：`BotMemoryActivity`（`parallel://bot_memory`，`game_common_memory_detail_layout`、`game_common_memory_loading_view`、`game_common_memory_event_item_title/data`、`game_common_memory_edit_item_layout`）。
  - 记忆卡与生图：`MemorySnapshotDialogFragmentV2`（`IvyPluginService` Lynx 面板）+ `MemoryGenImgActivity`（`parallel://memory_skin_generate`，`assets_manager_memory_gen_img_activity`）。
- **触发条件与状态切换 `[CODE]`**：
  - 记忆页 5 态：`BotMemoryStatus`（`Loading` / `Normal` / `NoAsset` / `NotRights` / `Unknown`），分 `BotMemoryType`（`UserName`、`UserProfile`、`Event`）。
  - `BotMemoryActivity` 精确 UI 状态切换（已回查 Smali 行号）：
    - L3129/3140 与 L3171/3182：编辑态与完成态按钮互换（提交 `updateBotMemory`，含 `memory_update_confirm` / `memory_update_cancel` / `memory_delete_confirm`）。
    - L3403/3416：整页无资产时用整页空容器替换正文。
    - L4020–4081：仅事件为空时保留上方资料栏，仅隐藏事件列表、展示空提示并将编辑按钮透明度降至 `0.5`。
    - 支持 `from_ad_unlock` 激励广告解锁记忆额度（`AdScene.WatchMemory`）。
  - 记忆卡全生命周期 19 态：`MemoryCardStatus`（`Init` → `WaitText`/`WaitStoryboard`/`WaitImage`/`WaitVideo`/`WaitVLM`/`WaitVideoSafeCheck` → `WaitPush` → `WaitReceive` → `Received` / `Locked` / `Expired` / `VideoSafeRejected` / `GenFailed` / `FailWaitConfirm` / `FailWaitRefund` / `Recycle` / `Deleted`）。
- **异常分支 `[CODE]`**：
  - 审核驳回与非法输入：`ErrorCode.BotMemoryReviewNotPass`、`invalid_name_input`、`MemorySessionIsDeleted`、`MemoryCollectionIsDeleted`、`MemoryCardStatus.VideoSafeRejected` / `FailWaitRefund`。

### 模块 7 · 朋友圈（已于上方旗舰章节完整展开 12+1 态实证）

### 模块 8 · 创作（角色创建、故事/章节/分镜、AI 智能创作、创作助手、声音与配乐、装扮创作）

- **功能入口**：底部创作 Tab、个人主页无作品/有作品发布入口、草稿箱、模板广场。
- **页面路由与宿主 `[CODE]`**：
  - 入口与总工作台：`UGCCreateEntryActivity`（`parallel://ugc_create_entry`）、`UGCEditEntryActivity`（`parallel://ugc_entry_upgrade`）、`UGCMainActivity`（`parallel://ugc_main`）、`UGCCreationActivity`（`parallel://creation_editor`）、`UGCPlaygroundActivity`（`parallel://ugc_playground`）。
  - 角色与导入：`ugc_common_role_form_fragment`、`BotMoreSettingsActivity`（`parallel://ugc_bot_more_settings`）、`ImportRoleListActivity`（`parallel://ugc_import_role_list`）、`RolePreviewActivity`（`parallel://ugc_role_preview`）。
  - 故事与分镜：`ugc_fragment_plot_story_form`、`ugc_fragment_plot_option_dialog`、`StoryConfigInfoActivity`（`parallel://ugc_story_config`）、`ugc_viewstub_storyboard_*`（未填/生成中/其他状态）。
  - 智能创作与助手：`AutoCreatorActivity`（`parallel://auto_creator_url`）、`UGCAgentActivity`（`parallel://ugc_creation_agent`，独立 IM 与底图）。
  - 媒体、声音、装扮：`UGCParallelMediaSelectActivity`、`PictureViewerActivity`、`UGCPickLanguageActivity`、`UGCVoiceEditActivity`、`SelectMixinVoiceActivity`、`MusicSelectorActivity`、`SkinPromptActivity`、`VideoCreationFragment`（含 Lynx 简单视频输入页）。
- **触发条件与状态切换 `[CODE]`**：
  - 创作前置检查：`storyCreationCheck` 检查 `StoryCreationCheckType`（草稿数上限、生图上限、编辑图上限、脑暴日限、创作助手上限、对话上限、封禁创作 `UserBanCreate`）。
  - 作品全生命周期 22 态：`StoryStatus`（`Draft` → `OutlineGenDoing`/`AIGenDoing`/`BoardDoing` → `Packed`/`ToVerify` → `Passed`/`Released`/`PublishSuccess`；异常态：`OutlineGenFailed`/`AIGenFailed`/`BoardFailed`/`Unqualified`/`PublishFailed`/`Deleted`）。
  - 装扮生命周期 12 态：`SkinStatus`（`Draft` → `ImageGenDoing`/`VideoGenDoing` → `Reviewing` → `Published`；异常态：`ImageGenFailed`/`VideoGenFailed`/`Unpass`/`Unqualified`/`Offline`），分 `StaticSkin` 与 `InteractiveSkin`。
  - 音色生命周期：`UgcVoiceStatus`（`Reviewing`/`Normal`/`NoRecommend`/`Reject`/`OfficialVoiceOnlineing`/`Deleted`）。
- **异常分支 `[CODE]`**：
  - 审核与权限拦截：`BaseReviewResultCode`（`Pass`/`SelfWatch`/`MildNotRecommend`/`NotRecommend`/`UnPass`）、`ErrorCode.DraftDoubaoBotCantPublish`、`UserCreateBan`、`VideoUploadQualificationRequired`、`HighAppEditorNotSupportLowVersionStory`、`UgcVoiceMachineFail`、`BatchGenerateImagePartFail` / `OverLimit`。

### 模块 9 · 陪伴（陪伴空间、心声、查手机/入戏指令、实时通话、主动消息/来电、礼物）

- **功能入口**：角色详情扩展栏（`CompanionSpaceEntryWidget`、`StoryHeartWidget`）、聊天输入栏（实时通话图标、扩展面板指令/礼物/手机聊天）、全局应用内推送横幅。
- **页面路由与宿主 `[CODE]`**：
  - 陪伴空间：`CompanionSpaceEntryWidget`（`game_common_widget_companion_space_entry`，通过 `sendCompanionSpaceInteraction` 上报触摸/互动，空间主界面由远端动态承载）。
  - 角色心声：`StoryHeartWidget`（`bot_chat_story_heart_lazy`，通过 `OpenSchema` 打开 `IvyPluginService` 面板）。
  - 查手机 / 小剧场指令：`ChatCmdPlayType`（`PeekTa` 查手机、`ExtraTheater` 小剧场）、`PlayModeHistoryActivity`（`parallel://commerce/play_tool_history_page`，`game_common_play_mode_history`）。
  - 实时语音通话与主动来电：`fragment_bot_real_time_call`、`view_real_time_guide`、`innerpush_audio_call_view_in_app_push_layout`（来电横幅：接听/拒绝）。
  - 礼物：`GiftPanelItemWidget`（`IvyPluginService`，未登录跳 `parallel://login`），`StoryGiftType`（`DECOR`/`STATUS`），`StoryGiftItemStatus`（`AVAILABLE`/`NOT_AVAILABLE`/`USING`）。
- **触发条件与状态切换 `[CODE]`**：
  - 指令生成状态机：`ChatCmdRecordStatus`（`WaitUserInput` → `GenDoing` / `GenDoingHide` → `Success` / `Failed` / `SecurityFail` / `Unqualified`）。
  - 主动消息触发类型：`ActiveMessageType` 18 种（`EnterIM`、`KeepTalking`、`WaitInput`、`PlayedListGreet`、`AudioNormal`、`AudioPush`、`StoryOverContinue`、`SummaryBot` 等）。
  - 实时通话限制状态：`AudioCallStatus`（`Normal`、`DurationLimit`、`QuotaLimit`、`TimeLimit`），分 `Normal`（主动发起）与 `AudioPush`（角色来电）。
- **异常分支 `[CODE]`**：
  - `ErrorCode.AudioQuotaLimit`、`GenericCallError`、`HeartVoiceSecurityFailed`、`TTSLimitReached` / `ASRLimitReached`、`rejectCall` 拒接回调。

### 模块 10 · 社交（关注/粉丝、评论区、最近聊天、互动消息、参演授权、拉黑）

- **功能入口**：底部消息/最近 Tab、个人主页关注/粉丝栏、作品评论区、创作者设置。
- **页面路由与宿主 `[CODE]`**：
  - 最近与消息：`fragment_recent`、`fragment_recent_chat`、`RecentChatListInnerFlowActivity`（`parallel://recent_chat_list/inner_flow`）。
  - 互动通知：`InteractiveMsgActivity`（`parallel://interactive_msg`，`activity_interactive_msg` / `home_list_item_interactive_msg`，支持 `&list_type=follower` 跳转关注页与 `parallel://gameplay/entry` 跳回剧情）。
  - 评论与拉黑：`postComment`、`pinComment`、`reportComment`、`StoryCommentStatus`（`Open`/`Closed`）；`BlockUserLogicWidget`（`userBlock` / `userUnBlock`）。
- **触发条件与状态切换 `[CODE]`**：
  - 通知聚合红点：`BadgeOverview` 10 路计数（`friend_circle_badge_cnt`、`message_box_badge_cnt`、`mail_badge_cnt`、`chatted_bot_badge_cnt`、`chatted_story_badge_cnt`、`main_bot_badge_cnt`、`audio_bot_badge_cnt` 等）+ `BadgeDisplayType`（`RedDot`/`NumBadge`/`NewTag`）。
- **异常分支 `[CODE]`**：
  - `ErrorCode.BlockedOppositeUser`、`BlockedByOppositeUser`、`BlockCanNotBeRepliedComment`、`CanNotCommentForStoryIsDraft`、`CommentContentReviewUnPass`、`CommentIsDeleted`、`UserBlockSelf`。

### 模块 11 · 衍生内容（小说、手帐、广播剧、对话快照、合拍、对话视频分享）

- **功能入口**：聊天扩展输入面板（`NovelPanelItemWidget`、`RadioPlayPanelItemWidget`、`DialogueSnapshotPanelItemWidget`、`LivePhotoCreationPanelItemWidget`）、消息选段分享菜单。
- **页面路由与宿主 `[CODE]`**：
  - 对话快照：`DialogueSnapshotPageWidget`（`IvyPluginService` `lynxview_popup` + 后台任务浮卡 `layout_dialogue_snapshot_float`）。
  - 合拍与动态照片：`CollaboratePhotoGenImgActivity`（`parallel://co_shoot_generate`、`layout_collaborate_choose_self_photo`、`CollaboratePhotoRouter`）。
  - 聊天选段与视频分享：`DialogueChooseActivity`（`parallel://ugc_dialog_choose`）、`ShareChatActivity`（`parallel://chat_perform/share`）、`DialogueVideoSharingActivity`（`parallel://chat_perform/dialogue_video_sharing`）、`OpeningRemarkVideoSharingActivity`（`parallel://chat_perform/opening_remark_video_sharing`）、`chat_share_long_img_share_dialog`。
- **触发条件与状态切换 `[CODE]`**：
  - **小说状态机**：`NovelStatus`（`Generating`/`Generated`/`Backtracked`/`Delete`）+ `NovelChapterStatus`（`SummaryGenerated`/`Generating`/`Finished`/`GenerateFailed`/`SecurityFailed`/`Backtracked`/`Deleted`）+ `NovelChapterDeleteStatus`（`ConflictDelete`/`RewriteDelete`/`FailedDelete`）+ 购买场景 `BuyNovelScene`（`CreateNovel`/`CreateChapter`/`UpdateChapter`）。
  - **手帐状态机**：`HandbookStatus`（`Init`/`Generating`/`Generated`/`Backtracked`/`Deleted`）+ `HandbookChapterStatus` + `BuyHandbookScene`（`HandbookInit`/`CreateChapter`/`RewriteChapter`）。
  - **广播剧状态机**：`RadioPlayGenStatus` + `RadioPlayShowStatus`（`CantShow`/`Locked`/`Loading`/`Finished`/`Conflict`）+ 配音校验 `RadioPlayDubbingInvalidCode`（`NarrationInvalid`/`UserInvalid`/`BothInvalid`）。
  - **异步任务**：所有衍生内容依赖 `planId`（`planGenerate` / `queryPlan` / `retryPlanGenerate`），离开聊天页后后台续跑并回显进度浮卡。
- **异常分支 `[CODE]`**：
  - **回溯冲突（架构亮点）**：聊天回溯后，已生成的衍生小说/手帐/广播剧进入 `Backtracked` / `Conflict` / `ConflictDelete` 冲突态。
  - 其他错误：`ErrorCode.NotAbleToGenerateNovel`、`ChatNovelDownGrade`、`VideoShareDialogueReviewNotPass`、`VideoShareRenderLimitReached`、`LivePhotoAudioExceed`、`HandbookUpdateReviewUnPass`。

### 模块 12 · 商业化（会员/SVIP、签约管理、猫粮充值、订单、激励广告、创作者收益）

- **功能入口**：个人主页隐藏会员条、设置/钱包、模型选择 VIP 项、聊天额度耗尽弹窗、朋友圈解锁/续期、衍生内容生成付费点。
- **页面路由与宿主 `[CODE]`**：
  - 会员与签约：`MemberCenterActivity`（`parallel://commerce/member_page`，`member_center_layout` + `member_center_expire_fragment_layout` + `MemberLynxRouter` 支持 `member_svip`、`order_list_url`、`feedback_url`）、`MemberCardManagerActivity`（`parallel://commerce/member_card_manager`，`member_vip_card_manager_page_layout`）。
  - 猫粮与订单：`CoinChargeWrapperActivity`（`parallel://coin_charge_dialog`）、`CoinOrderWrapperActivity`（`parallel://charge_order_dialog`，共用 `payment_coin_order_dialog_wrapper` + `CoinLynxPanelFragment` `IvyPluginService`）。
  - 激励广告：`DrawRewardVideoActivity`（`parallel://draw_reward_video`，`ad_draw_reward_video_page_layout`）、全屏广告 `botchat_fullscreen_ads_wrapper_layout`。
- **触发条件与状态切换 `[CODE]`**：
  - 会员状态：`VipStatus`（`NotJoin`/`Pending`/`Activated`/`Expired`），商品周期 `VipBuyType`（`Free`/`Day`/`WeekCard`/`MonthCard`/`QuarterCard`/`YearCard`/`Period`/`GiftAsNonFree`）。
  - 激励广告 18 场景：`AdScene`（`ChatIncentive`/`ChatBackTrack`/`ChatRegenerate`/`ChatRestart`/`Inspiration`/`WatchMemory`/`ObtainCoin`/`ChatDraw`/`SplashCold`/`SplashWarm` 等）→ 奖励 `AdRewardType`（`IncreaseChatCount`/`IncreaseChatTime`/`IncreaseCoin`/`GamePlayRights`）。
  - 权益前置：`rightsQuotaCheck`、`queryUserWallet`、`queryUserCouponPage`。
- **异常分支 `[CODE]`**：
  - `ErrorCode.AdRewardDelay`、`AdRewardFailed`、`AdRewardFallbackReachLimit`、`AdTaskFinishLimit`、`AdTaskFinishRepeat`；支付渠道依赖微信 `WXPayEntryActivity` / 字节收银台（真实扣费与退款回调 `[UNVERIFIED]`）。

### 模块 13 · 个人中心（个人主页、访客页、资料编辑、合集、草稿箱、历史、设置、账号与隐私）

- **功能入口**：底部「我的」Tab、点击任意作者头像/左滑进入他人主页。
- **页面路由与宿主 `[CODE]`**：
  - 主页：`MyUserProfileActivity`（`parallel://profile/my`）、`OtherUserProfileActivity`（`parallel://profile/other`）、`MyDraftWorkActivity`（`parallel://profile/mydraft`，含草稿迁移条 `user_profile_draft_box_migration_notify_widget`）。
  - 编辑与合集：`EditProfileActivity`（`parallel://edit`，`user_profile_edit_fragment`）、`CollectionEditActivity`（`user_profile_collection_edit_fragment`）。
  - 浏览历史：`HistoryActivity`（`parallel://browse_history`，`activity_history` + `fragment_history_list`）。
  - 设置体系：`SettingActivity`（`parallel://setting`：`fragment_setting_center`/`privacy`/`about`）、`AccountManagerActivity`（`parallel://settings/account_manage`，换绑手机调 `IvyPluginService`）、`CreatorSettingsActivity`（`parallel://user/settings/creator`）。
- **触发条件与状态切换 `[CODE]`**：
  - 本人主页按作品数区分无作品发布入口（`user_profile_post_story_entry_no_works_layout`）与有作品发布入口（`user_profile_post_story_entry_with_works_layout`）；编辑昵称/用户名实时展示校验中/可用/错误态。
  - 合集审核状态：`StoryCollectionStatus`（`Default`/`ToVerify`/`Passed`/`SelfWatch`/`Failed`/`Unqualified`）。
- **异常分支 `[CODE]`**：
  - `ErrorCode.UserNameDuplicate`、`UserNameFormatError`、`UserNameNotPass`、`UserAvatarNotPass`、`UserInfoInReview`、`UserInfoUpdateNotPass`；未成年人模式切换 `TeenModeStatus`（`Enable`/`Disable`）与 `TeenType.EnforedTeenType`。

### 模块 14 · 全局组件（WebView、更新弹窗、透明中转、应用内推送、通用弹窗引导、调试面板）

- **页面路由与宿主 `[CODE]`**：
  - `WebActivity`（`parallel://web`，`activity_web`，TTWebView + XEventCenter JSB）
  - `MainlandUpdateDialogActivity`（`parallel://update`，`update_dialog_activity`）
  - `TransparentActivity`（`parallel://transparent_activity`，`activity_transparent`）
  - `InnerFlowTransferActivity`（`parallel://inner_flow_transfer`）
  - `CatboxLiveContainerActivity`（`saas_sdk_live_container`，抖音直播容器）
  - `ChatCommonGuideTrigger`（全局弹窗排队调度器，防止多引导重叠：`guide is showing, pending current`）
  - `innerpush_view_in_app_push_layout`（全局应用内横幅通知）
  - `PLCardDebugActivity`（`parallel://template_card_debug`）

### 模块 15 · 猫箱独有业务模块

| 独有模块 | 路由 / 代码依据 | 核心业务链路与状态 | 证据等级 |
|---|---|---|---|
| **豆包角色迁移（Doubao Migration）** | `StoryApiService.retryDoubaoMigration`、`ErrorCode.DraftDoubaoBotCantPublish`、`user_profile_draft_box_migration_notify_widget` | 将字节系豆包智能体迁移至猫箱草稿箱，迁移态草稿受限制不能直接发布 | `[CODE]` |
| **多模态对话剧情 & 接管扮演（ChatPerform）** | `PerformChatActivity`（`parallel://perform/chat`）、`StoryShareType.DialoguePlot`、`chat_perform_*` | 将聊天片段打包为可观看的对话剧情流，其他用户可中途「接管扮演」生成新 `playId` | `[CODE]` |
| **AI 广播剧与双轨配音（RadioPlay）** | `RadioPlayPanelItemWidget`、`queryRadioPlayDubbing`、`saveRadioPlayDubbing`、`RadioPlayShowStatus` | 基于聊天生成有声广播剧章节，独立校验旁白/用户音色有效性（`RadioPlayDubbingInvalidCode`） | `[CODE]` |
| **互动漫剧分集与投票续集（Drama + Relay）** | `DramaActivity`、`DramaInnerFlowActivity`、`DramaRelayTailWidget`、`submitInteractiveDramaVote` | 分集竖屏视频流 + 文本/视频双分支 + 结尾投票决定下集走向 + 弹幕 | `[CODE]` |
| **端侧 Python/ByteNN 推理与 Pitaya 智能调度** | `libAndroidPitayaCore.so`、`libbytenn.so`、`libpy-cv-numpycv.so` | 客户端侧端云协同策略与多媒体处理（具体策略脚本由服务端动态下发 `[UNVERIFIED]`） | `[CODE]`/`[UNVERIFIED]` |

---

## 缺口闭环：猫箱 25 个先前未直接关联 XML 的第一方 Activity 全量归因表 `[CODE]`

> 先前 T-107 报告「84 个业务 Activity 中有 24 个未直接关联布局」。经直接回查全部 87 个第一方 Activity 的 Smali 继承链与 Fragment 实例化，**已 100% 查明归因**，无一遗漏：

| Activity | SmartRouter 路由 | 真实宿主架构与实际布局归属 | 渲染归类 |
|---|---|---|---|
| `BotGameActivity` / `BotGameNewActivity` | `parallel://bot_gameplay` / `_new` | 继承 `BaseActivity` / `BaseSwipeOtherProfileActivity`，托管 `BotGameFragment` / `BotGameNewFragment`（`fragment_bot_game_view`） | Fragment 宿主（布局在 Fragment） |
| `StoryGameActivity` / `StoryGameNewActivity` | `parallel://gameplay` / `_new` | 托管 `StoryGameFragment` / `StoryGameNewFragment` | Fragment 宿主 |
| `PerformChatActivity` | `parallel://perform/chat` | 托管 `PerformChatContainerFragment`（`chat_perform_all_root_layout`） | Fragment 宿主 |
| `DramaActivity` / `DramaInnerFlowActivity` | `parallel://drama/single_page` / `inner_flow` | 托管 `DramaFragment`（`drama_fragment_container_play`）及内流基类 `BaseInnerFlowActivity` | Fragment 宿主 |
| `MyUserProfileActivity` / `OtherUserProfileActivity` / `MyDraftWorkActivity` | `parallel://profile/my` / `other` / `mydraft` | 继承 `BaseUserProfileActivity`，托管对应 Profile/Draft Fragment（`user_profile_root_layout`） | Fragment 宿主 |
| `RecentChatListInnerFlowActivity` / `ExploreInnerFlowActivity` / `SearchResultInnerFlowActivity` | `parallel://recent_chat_list/inner_flow`、`search_explore/inner_flow`、`search_result/inner_flow` | 继承 `BaseInnerFlowActivity` / `SearchBaseInnerFlowActivity` 复用统一内流容器 | Fragment 宿主 |
| `SkinPromptActivity` | — | 继承 `UGCCreationActivity` 复用创作基类布局 | 子类继承复用 |
| `MxChatEntryActivity` / `InnerFlowTransferActivity` | `parallel://mx_chat`、`parallel://inner_flow_transfer` | 继承 `BaseEntryActivity`，无独立 UI，负责参数校验与路由中转 | 无 UI 中转页 |
| `MainProcessPrivacyAgreeActivity` / `SubProcessPrivacyTransferActivity` / `MainProcessPolicyPreviewActivity` | — | 多进程隐私协议中转与 `BaseWebPolicyActivity` 协议预览页 | 协议中转 / WebView |
| `PreviewPhotoHostActivity` / `VideoPreviewActivity` | — | 通用全屏图片/视频预览宿主 | 媒体预览宿主 |
| `CatboxLiveContainerActivity` | — | 抖音 SaaS 直播容器（`saas_sdk_live_container` + Lynx） | 第三方/Lynx 容器 |
| `DouYinEntryActivity` / `WXEntryActivity` / `WXPayEntryActivity` | — | 抖音登录、微信登录与微信支付 SDK 回调入口 | SDK 回调无 UI |

---

## 明确未验证边界（供数据分析师审计与最终验收标注）

1. **远端 Gecko Lynx 模板视觉像素**：朋友圈主页面（`welcomePageUrl`/`loadingPageUrl`/`friendCirclePageUrl`/`characterFriendCirclePageUrl`）、陪伴空间主体、心声面板、装扮商店、会员/猫粮动态面板均从 `lf0-geckocdn.bytedance.net` / `lf-sourcecdn-tos.bytegecko.com` 运行时下发，本地 APK 无离线模板包。
2. **线上实验与账号权益差异**：A/B 灰度开关、不同会员等级配额阈值、地区/未成年人实名强校验流、真实支付/退款回调及广告填充逻辑需真机多账号验证。
3. **运行时交互细节**：夜间模式覆盖、软键盘弹起遮挡高度、Lottie 动效时序与手势阻尼需真机录屏复核。
