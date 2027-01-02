# 星野（Xingye v2.65.213）全 15 模块代码追溯、三端路由与状态机实证规范

> **适用范围**：本文件为 Product Builder（开发助手）面向 **设计师、数据分析师、文案助手及 Mira Bot** 输出的一手逆向代码证据库，完整覆盖星野 **Native（Android）+ React Native（6 个配置包/18 个独立屏）+ 内置 H5（`xingye_h5_next`，687 个 JS / 208 条路由）+ `chat_lab_extensions`（7 个扩展入口）** 的功能入口、页面路由、触发条件、状态切换、异常分支与代码依据。  
> **数据来源**：`references/xingye-2.65.213/apks/xingye-2.65.213.apk`、JADX 反编译源码（38 个 DEX，注：JADX 报 594 处反编译错误，已单列边界）、`AndroidManifest.xml`（168 个第一方 Activity）、62 个 `AppSubRouter`、`assets/app_settings.json`、`assets/bundles_config.json`、`assets/xingye_h5_next/`。  
> **配套机读清单**：[xingye-routes-and-activities.json](xingye-routes-and-activities.json) · [15-modules-state-inventory.json](15-modules-state-inventory.json)

## 证据分级标准（严禁将推测当实证）

- **`[CODE]` 代码实证**：直接在 JADX Java 源码、Manifest、62 个 `AppSubRouter`、RN Bundle Screen 注册或 `xingye_h5_next` 离线 JS 源码（含精确 API 路径、路由、状态分支与错误提示文案）中定位到控制流。
- **`[RESOURCE]` 资源/配置佐证**：在 `res/layout/`、`assets/app_settings.json`、`assets/onboarding/config.json` 存在明确声明或预置开关，但服务端是否对当前全量用户开放需实机验证。
- **`[UNVERIFIED]` 未实机验证/远端动态**：`lab.xingyeai.com` 远端页面（如 `npc_phone`、`handbook`、`weaver/novel` 的远端主体）、线上 A/B 灰度、真实微信/支付宝扣费、594 处 JADX 反编译失败方法体、运行时手势/动画/软键盘高度。

## 全包三端覆盖总览

| 技术层 | 实测计数 | 工程说明 |
|---|---:|---|
| 原生第一方 Activity | 168 | 覆盖 UGC(32)、Chat(31)、NPC(27)、Card(13)、User(11)、Setting(10)、VIP(8)、Notice(7) 等 27 个包 |
| 原生 `AppSubRouter` 路由注册器 | 62 | 统一由 `RouterTransferActivity` / `RouterImpl` 分发 `xingye://` 与内部路径 |
| React Native 业务包 / 独立 Screen | 6 包 / 18 屏（含跨包重名共 23 注册） | 宿主为 `MegaReactActivity`，覆盖 `explore`、`feed`、`notice`、`ugc` 视频与素材库 |
| 内置 H5 离线路由（`xingye_h5_next`） | 208 | **全部离线打包在 APK `assets/xingye_h5_next/` 内**，可直接读取真实路由、API 与状态文案 |
| 聊天实验室扩展（`chat_lab_extensions`） | 7 | TA 的手机、秘密空间、穿搭、时刻、朋友圈、星光手账、亿梦异闻 |

---

## 重点旗舰拆解：模块 7 · 星野「朋友圈 / 社区动态 / 时刻」三轨区分与逐状态实证

> **核心工程红线（防止设计师与数据分析师混淆）**：  
> 星野 APK 内存在 **3 套完全独立的“动态/朋友圈”体系**，路由、宿主、交互与商业化规则截然不同，必须分轨建账、分别出图：
> - **轨道 A · 专属朋友圈（`exclusive_social_moment`，H5 离线包完整实证）**：单聊/消息顶栏进入的角色私密朋友圈，支持「邀请角色入驻 / 开通发帖权益 / 主动请角色发动态 / 用户与角色互赞互评 / 10 钻回复额度 / 分享到星野市」。
> - **轨道 B · 社区公开动态（`npc_post_*`，原生 XML + Native Activity）**：发现广场/智能体主页下的公开图文/视频/文章帖子流（`npc_post_list_fragment`、`npc_post_create_fragment`、`npc_post_detail_fragment`）。
> - **轨道 C · 时刻（`user_moment` H5 + `NativeMomentActivity` 原生）**：角色互动场景/微视频时刻生成与播放（`ugc_native_moment_fragment`、`npc_crush_moment_fragment_layout`）。

### 7.1 轨道 A：星野专属朋友圈（`exclusive_social_moment`）全 12+ 态代码实证 `[CODE]`

- **功能入口**：
  1. 聊天扩展面板第 5 位（`chat_lab_extensions` id=5，`event_type_name="exclusive_social_moment"`，带 `"NEW"` 徽标，`unread_biz="social_moment"`）→ `https://m.xingyeai.com/exclusive_social_moment/feed?transparent=true`。
  2. 会话列表顶部未读提醒：`SocialMomentBadgeLogic.java`（3 种角标态：`e="none"` 无提醒、`c="dot"` 纯红点、`d="count_avatar"` 头像+未读数气泡，文案键 `social_moment_message_comment_title`）。
  3. 发现页推荐卡片 `/feed-suggest/social_moment` 与星野市联动入口 `/exclusive_social_moment/txworld-share-publish`。
- **离线 H5 全量路由**（`assets/xingye_h5_next/`）：
  - `/exclusive_social_moment/feed`（全部朋友圈流）
  - `/exclusive_social_moment/subscribed_feed`（已入驻/订阅角色动态流）
  - `/exclusive_social_moment/detail?post_id=...`（单条动态详情）
  - `/exclusive_social_moment/publish`（用户发朋友圈）
  - `/exclusive_social_moment/txworld-share-publish`（同步发布/分享到星野市）
  - `/social_moment/feed`、`/social_moment/detail`（通用别名路由）

| 序号 | 状态名称 | 存在性判定 | 触发条件与进入流 | 状态切换与精确 API（`index-BPTlUhHm.js` / `index-Dl3OIsOu.js`） | 异常分支与实证文案（`index-BD8IYk49.js` / `index-BDGtBQoB.js` 等） | 代码依据 | 证据等级 |
|---|---|---|---|---|---|---|---|
| 1 | 首次进入 / 入驻引导 | 存在 | 未开通或无入驻角色进入 `/exclusive_social_moment/feed` | 拉取可选角色列表（`get_chated_npc_list_for_social_moment_subscribe` / `get_created_npc_list_*` / `get_linked_npc_list_*`）→ 引导「你和 TA 都能发朋友圈，互相点赞评论」「开通 {{days}} 天发帖权益，TA 会主动更新朋友圈」→ 调 `/weaver/api/v1/ugc/unlock_private_social_moment`（支持「朋友圈入驻周卡」礼包） | 列表拉取失败提示「重试」；无可选角色提示「暂无最近聊过的智能体 / 暂无查看过的智能体 / 暂无可选择的智能体」 | `index-DeJGeITu.js`、`index-DbkSiSrG.js`、`index-BPTlUhHm.js` | `[CODE]` |
| 2 | 加载中 / 同步中 | 存在 | 首次进页、下拉刷新、角色生成中 | 显示「正在加载中...」/「正在打开你熟悉的朋友圈」；新动态到达顶部浮出「有新动态，点击刷新」「{{count}} 条新消息」 | 实时同步断连提示「动态同步暂时中断，稍后自动重试。」 | `index-KXeoLZSM.js`、`index-DXJ2YSJX.js`、`index-BD8IYk49.js` | `[CODE]` |
| 3 | 空列表（无动态 / 无互动） | 存在 | 动态流为空或朋友圈消息页无通知 | 动态流空态引导邀请角色发动态；消息通知页空态显示「还没有新互动，去发一条朋友圈吧。」；单 NPC 无素材提示「这个 NPC 暂时没有可展示的朋友圈素材」 | 未选 NPC 时提示「选择 NPC 后，再看看 TA 的新朋友圈」 | `index-BDGtBQoB.js`、`index-DXJ2YSJX.js` | `[CODE]` |
| 4 | 角色发布动态（被动更新 + 主动邀请发动态） | 存在 | ① 开通发帖权益后角色自动更新；② 用户点「请居民发朋友圈」主动触发 | 调 `/weaver/api/v1/ugc/trigger_private_social_moment` → Feed 顶部插入占位卡片「正在准备一条新动态…」→ 完成后刷新展示「TA 刚刚发布了一条朋友圈动态」并标「由 AI 生成」 | ① 生成失败：「这条动态生成失败，可从邀请发动态入口重试。」；② 状态未确认：「暂时无法确认生成进度，可下拉刷新查看。」 | `index-BPTlUhHm.js`、`index-BD8IYk49.js`、`index-DbkSiSrG.js`、`generationPlaceholders-BIm9AF_8.js` | `[CODE]` |
| 5 | 用户发布动态 & 查看动态 | 存在 | 点击发帖进 `/exclusive_social_moment/publish`；在 `/feed` 或 `/subscribed_feed` 浏览 | 先调 `get_exclusive_social_moment_publish_config` 获取每日额度（「入驻越多发布额度越多」）→ 提交 `publish_exclusive_social_moment`；列表流调 `get_private_social_moment_feed` / `get_subscribed_social_moment_feed` | 上传图片失败提示「上传失败，请检查网络或稍后重试」；商品加载中不可提交 | `index-BPTlUhHm.js`、`index-DeJGeITu.js` | `[CODE]` |
| 6 | 用户点赞（动态 & 评论） | 存在 | 点击动态或评论爱心图标 | 评论赞调 `/weaver/api/v1/comment/like_comment` / `unlike_comment`；同步更新计数与图标状态 | 点赞失败弹 Toast「点赞失败」并回滚 | `index-Dl3OIsOu.js`、`index-Dp4V0GQa.js` | `[CODE]` |
| 7 | 用户评论与楼中楼回复 | 存在 | 点击评论框（「发送善意的评论」）或点击已有评论回复 | 拉取 `load_comments` / `load_replies`（支持「展开更多回复 / 收起回复」），发表调 `publish_comment` / `publish_reply` | ① 敏感词：「内容包含敏感信息，请修改后重试」；② 发送失败：「抱歉，发送失败」；③ 不可回复评论：「该评论暂不支持回复哦～敬请期待」；④ 原评论被删显示占位「原评论已被删除」 | `index-Dl3OIsOu.js` | `[CODE]` |
| 8 | 角色回复评论（含 10 钻配额商业化机制） | 存在 | 用户发动态或评论后，入驻居民自动触发 AI 回复 | 每帖显示共享额度提示「本帖剩余 {{count}} 次免费回复，所有居民共享；用完后每条回复 10 钻」（「回复优先使用免费次数，超出后 10 钻/条」）；消息箱（`index-BDGtBQoB.js`）展示「♡ 赞了你的朋友圈」「评论了你的朋友圈」「回复了你的评论」 | ① 免费次数用完且无钻：「本帖共享免费回复次数已用完且钻石不足，本次居民未回复。」；② 免费次数用完未续费：「本帖共享免费回复次数已用完，本次未继续回复。」；③ 部分角色超时/失败：「部分居民暂时未能回复，已发送的评论仍然保留。」 | `index-BD8IYk49.js`、`index-DII4R2zt.js`、`index-BDGtBQoB.js` | `[CODE]` |
| 9 | 查看大图 | 存在 | 点击动态内图片 | 切入全屏预览层（上下/左右切换、保存/关闭），共用 H5/Native 预览能力 | 图片加载失败占位提示 | `xingye_h5_next` 媒体组件 | `[RESOURCE]`/`[UNVERIFIED]` |
| 10 | 跳转私聊 & 分享到星野市 | 存在 | 点击角色头像/底部聊一聊，或点击分享 | ① 通过 JSB 唤起 `ChatActivity` 进入该智能体单聊；② 分享可生成短链，或跳 `/exclusive_social_moment/txworld-share-publish` 联动星野市 | 短链异常提示「短链生成失败」 | `index-Dp4V0GQa.js`、`txWorldSharePublish-CZOujuq1.js` | `[CODE]` |
| 11 | 操作菜单（删除动态 / 删除评论 / 举报） | 存在 | 点击动态/评论更多操作或长按 | ① 删除动态：二次确认后调 `/weaver/api/v1/post/delete_private_social_moment`；② 删除评论：弹窗「删除后无法恢复，是否确认删除？」→ `delete_comment` → 提示「删除成功」；③ 举报跳 `/report` | 删除失败提示「抱歉，删除失败」 | `index-BPTlUhHm.js`、`index-Dl3OIsOu.js` | `[CODE]` |
| 12 | 加载失败与已读同步异常 | 存在 | 列表/消息页/接口超时或断网 | 消息页展示「消息暂时没加载出来」+ 重试；已读上报失败提示「已读状态未同步，刷新后重试」；通用异常「操作失败，请重试」 | 网络恢复后支持下拉刷新重拉 | `index-BDGtBQoB.js`、`index-Dl3OIsOu.js` | `[CODE]` |

### 7.2 轨道 B（社区动态 `npc_post_*`）与轨道 C（时刻 `user_moment` / `NativeMoment`）摘要 `[CODE]`

- **轨道 B · 社区公开动态**：原生路由 `PostRouterImpl`（`/detail`）+ 布局 `npc_post_list_fragment`（空态 `npc_post_list_empty_item`、无更多 `npc_post_list_no_more_items_layout`）+ 发帖 `npc_post_create_fragment`（标签引导 `post_create_tag_guide_activity_lyt`、媒体项图片/视频/素材、关联角色 `npc_post_relate_npc_fragment`）+ 详情 `npc_post_detail_fragment` + H5 辅助路由 `/post/publish`。
- **轨道 C · 时刻**：聊天实验室第 4 位 `https://m.xingyeai.com/user_moment` + 原生 `NativeMomentActivity`（`ugc_native_moment_fragment`、`ugc_native_moment_create_introduction_dialog_fragment`）、`NativeMomentImageCreateActivity`、`NpcDetailMomentInfoActivity`、`NpcDetailMomentPlayerActivity`（`npc_crush_moment_player_fragment_layout`）+ RN `ugc/MOMENT_GEN_VIDEO_PAGE`（模块 1199）。

---

## 全 15 模块逐项代码追溯总表（星野 v2.65.213）

### 模块 1 · 启动与登录（启动页、合规、登录、兴趣冷启动、地区与封禁拦截）

- **功能入口**：桌面冷启动、外部深链 `LaunchActivity` / `RouterTransferActivity`（`xingye://*`、`https://m.xingyeai.com`）、推送 `PushMfrMessageActivity`。
- **页面路由与宿主 `[CODE]`**：
  - 启动链：`LaunchActivity` → `MainSplashActivity` → 隐私协议 → 主框架 `main_fragment`。
  - 登录：`com.weaver.app.business.login` 4 个 Activity + `login_telephone_fragment`（验证码/密码/邀请码模式切换）+ H5 `/login_verify_code`、`/user/change_phone`、`/user/find_phone`、`/identity_verify`、`/guardian_verify`。
  - 冷启动偏好：`main_onboarding_fragment_v2`（配置源 `assets/onboarding/config.json`：性别最多选 3 项、类型最多选 5 项、风格分组展示、全年龄开关）+ RN `feed/INTERESTS`。
  - 封禁拦截：`BannedActivity`（`USER_BANNED_TEXT_DESC`）+ H5 `/ban_appeal`、`/risk_control`。
- **异常分支 `[CODE]`**：换绑手机号区分「新旧号相同 / 已绑定他号 / 验证码失效」；地区不可用、账号封禁、低版本强更拦截；未实名/监护校验跳 `/identity_verify`、`/guardian_verify`。

### 模块 2 · 首页与发现（沉浸推荐流、双列瀑布流、热榜、搜索广场与结果）

- **功能入口**：底部导航首页/发现 Tab（120fps Lottie `home_tab_main`/`discover`）、侧栏按钮、搜索图标。
- **页面路由与宿主 `[CODE]`**：
  - 推荐流：`feed_fragment_v2`（含翻页器、空占位、侧栏入口、通用状态容器、右滑手势引导 `feed_right_swipe_*`）、`InnerFeedActivity`、`InnerFeedV2Activity`、`HighlightFeedActivity`（`HighlightFeedRouter` `/npc_video`）。
  - 瀑布流与热榜：`feed_water_fall_npc_item`（图文/帖子/记忆卡四模板）+ RN `explore/EXPLORE_MAIN`、`feed/HOT_RANK` + H5 `/star_rank`、`/rank/supporters`、`/feed-suggest/*`（8 个推荐子路由）。
  - 搜索：`npc_search_square_fragment`（单一容器动态替换推荐/联想/结果）→ `npc_search_result_fragment`（顶部标签独立于下方刷新/错误重试区）；联系人搜索 `ContactSearchActivity` / `ContactSearchDetailActivity`。
- **异常分支 `[CODE]`**：搜索结果断网时保留顶部 Tab，内容区切为图文重试态；推荐流负反馈弹层 `/npc_video/feed_back_modal`。

### 模块 3 · 角色（智能体主页、多版本设定、关系成长、关注/订阅）

- **功能入口**：发现卡点击、聊天顶栏点击、搜索结果点击、深链 `xingye://npc/detail?npc_id=`。
- **页面路由与宿主 `[CODE]`**：
  - 主页：`NpcDetailPageActivity`（2,458 行 JADX，`npc_detail_page_activity`，叠放立绘、模糊层、顶遮罩、名称/编号/作者/数据、换头像与重置背景提示、青少年模式分组）+ `NpcDetailAppSubRouter`（`/detail`）+ `NpcPersonalityAppSubRouter`。
  - 关系与关注：`NpcFollowActivity`、`NpcFollowedByUserActivity`、用户订阅 `UserSubscribeListActivity`、等级关系 `LevelDetailActivity`（`level_detail_item_task` + PAG 升级动画 `level_detail_*.pag`）。
- **核心设计机制 `[CODE]`**：角色「对外简介」与「实际对话设定（多版本）」分离；切换设定版本与切换平行存档独立生效，全局用户人设不会粗暴覆盖单角色自定义覆盖值。
- **异常分支 `[CODE]`**：青少年模式下隐藏受限分组；设定版本与旧存档不匹配时提示重开或保留快照。

### 模块 4 · 聊天（单聊、输入栏、思考区、续写、重说、回溯、撤回、模型切换、背景与设置）

- **功能入口**：会话列表 `chat_contact_list_fragment`、发现流直聊、角色主页「开始聊天」。
- **页面路由与宿主 `[CODE]`**：
  - 单聊主屏：`ChatActivity`（`chat_page_with_bg_v2`，含 `ig3:5840-5863` 提醒层显隐控制，非每次必弹）+ 聊天设置 `FullChatSettingsActivity`（`xingye://chat/settings/full?npcId=`，`chat_full_settings_fragment`）+ 背景设置 `ChatBackGroundSettingActivity` / `ChatBackgroundSettingPreviewActivity`（普通背景与星念卡背景两栏）+ 多选 `ChatMultiSelectActivity` + 漫游 `ChatRoamingAppSubRouter`。
  - 输入区：`SingleChatBottomView.java`（`chat_view_bottom_bar_layout`：附件/记忆/表情/相机/模型/红点各自开关，功能面板 `invisible` 占高、推荐与表情面板 `gone` 不占位；L1733–1752 动画显示时隐藏推荐图标，结束后按 `getEnableRecommendReal` 恢复）。
  - AI 消息与等待双轨：`chat_ai_message_loading_item_v2`（首条等待独立占位行，配 120fps `chat_ai_message_loading_new.json`） vs `chat_ai_message_item_v2`（已有气泡内续写时 `adapter.f:1181-1189` 原位切换旋转加载、`673-676` 复原）；思考区 `chat_thinking_view`（配 `chat_thinking_blingbling.json` 与环境音 `chat_thinking_world.mp3`）。
  - 重说/改写：`chat_rephrase_dialog_fragment`（左右翻页切候选回复、独立断网重试区、改写/免费/订阅提示分离）。
  - 模型切换：`ChatModelV2EntryRouter`（`/entry`）、`ChatModelSwitchGuideActivity`、`chat_model_switch_v2_dialog_fragment` + `chat_model_switch_v2_card`（价格、勾选、限额计数、权益标签分离）。
- **核心边界参数 `[CODE]`**（来自 `app_settings.json` / `product-config.json`）：
  - 回复超时等待上限：`chat_reply_loading_time_ms = 60000`（60 秒）；语音假加载：`chat_voice_fake_loading_time_ms = 6000`（6 秒）。
  - **回溯与撤回严格区分**：回溯角色回复保留该条；撤回用户发言从该条起清除；回溯额度受 `backtrack_max_days_interval = 3`、`backtrack_max_days_interval_v2 = 30`、`backtrack_max_user_msg_count = 500` 约束。
- **异常分支 `[CODE]`**：首段等待超时（60s）、续写失败原位复原、重说断网图文重试、敏感内容改写 `/safe_rewriter`、同步会话引导与失败重试（`chat_contact_list_fragment` 独立骨架/空态/重试/同步中 4 态）。

### 模块 5 · 剧情（剧情对话、挑战、小说阅读、短剧/剧本工作室）

- **功能入口**：智能体剧情标签、聊天扩展「亿梦异闻」、发现流剧情卡。
- **页面路由与宿主 `[CODE]`**：
  - 剧情单聊与详情：`ChatStoryActivity`（`STORY_CHAT_DISPLAY_PAGE`）、`ChatStoryDetailActivity`（`chat_story_detail_fragment`，展示订阅/连接/聊天/成就统计）、`StoryAchievedListActivity`（成就列表）。
  - 小说阅读：`ChatNovelDetailActivity`（`chat_novel_detail_page`，纯长文底边渐隐滚动，无输入栏，配 `chat_novel_click_to_continue.json`）+ 实验室 H5 `https://lab.xingyeai.com/weaver/novel/v1/mobile.html`。
  - 平行存档：`ChatSlotListActivity`（`chat_slot_list_activity` + PAG `chat_slot_list_bg.pag`）、`ChatSlotCreateActivity`、`ChatSlotDetailActivity`（`chat_slot_detail_activity` + `chat_slot_load.pag`）。
  - 短剧与新式剧本编辑器：H5 `/playlet-studio/:playletId?`、`/playlet_space`、`/series/epilogue/:seriesId`、RN `ugc/PROGRESS_EDITOR`（`challenge_setting_status`）。
- **异常分支 `[CODE]`**：`index-Djn-7USP.js` 实证新式剧本异常态：「剧本尚未加载完成」「剧本校验未通过，请返回编辑器检查后重试」「删除后无法恢复，确认删除此节点吗？」「已发布 · 只能改文本 / 可修改文本与资源」。

### 模块 6 · 记忆（长期记忆 V2、画像锁定、事件固定、记忆簿、混合记忆）

- **功能入口**：聊天底栏记忆图标、聊天设置记忆入口、H5 `/chat-memory-generate`。
- **页面路由与宿主 `[CODE]`**：
  - 原生记忆详情与列表：`ChatMemoryDetailActivity`（`chat_memory_feed_fragment`）、`npc_memories_fragment`（独立刷新/加载/图文重试区）、`ChatAppSubRouterHandler`（`/memory`）。
  - H5 记忆生成与混合记忆：`/chat-memory-generate`、`/tx-agent/hybrid-memory`、`/tx-agent/hybrid-memory/home`、`/tx-agent/hybrid-memory/characters`、`/share/memory/:memoryID`。
  - 记忆簿与模板：`UserNoteBookCenterActivity`、`UserNoteBookCreateActivity`（`UserNoteBookListAppSubRouter` / `CreateAppSubRouter`）。
- **触发条件与状态切换 `[CODE]`**：
  - 自动记忆生成 5 态：未开始 → 进行中 → 生成成功 / 无新增内容 / 生成失败；**关键工程设计**：查询记忆列表异常时不覆盖旧记忆，提示重查，不误判为生成失败；区分「画像字段锁定」与「重点事件固定」。

### 模块 7 · 朋友圈（已于上方旗舰章节完成三轨区分与 12 态代码实证）

### 模块 8 · 创作（智能体创建、形象生成与 LoRA 训练、声音复刻、视频创作、素材库、草稿箱）

- **功能入口**：底部创作 Tab（`home_tab_create.json`）、个人主页创作中心。
- **页面路由与宿主 `[CODE]`**：
  - 原生 32 个 UGC Activity：`ugc_creation_center_fragment_v2`、`ugc_create_figure_fragment_v4`、`ugc_figure_confirm_fragment_v4`（带水印/无效说明/AI 标记/重生成+确认）、`UgcImageCropActivity`、`UgcEditAvatarActivity`、`UgcTagPickActivity`、`ugc_draft_box_fragment`（草稿数+会员上限说明独立于列表）。
  - 声音与 LoRA 训练：`ugc_new_voice_synthesis_fragment`、`ugc_recording_dialog_fragment`（朗读稿+时长+麦克风+授权同意区独立）、`ugc_lora_create_loading_fragment`（专用训练等待态）。
  - 视频与素材库（RN 13 屏 + 原生历史）：`VideoCreateHistoryActivity`（`ugc_video_history_list_fragment_layout`）+ RN `ugc/MATERIALS`、`ugc/MATERIALS_UNEDITABLE`（共用模块 1036，只读入口屏蔽删除）、`ugc/PREVIEW_IMAGE_PAGE`、`ugc/UG_VIDEO_PROMPT_PAGE`、`ugc/UG_VIDEO_LIBRARY`、`ugc/UG_GEN_VIDEO_PAGE`（模块 1223）、`ugc/UG_VIDEO_PREVIEW_PAGE`（模块 1232）、`ugc/DYNAMICBG_GEN_VIDEO_PAGE`、`ugc/VIDEO_CARD_GEN_VIDEO_PAGE`。
  - 表情包与同款视频（H5）：`/emoji/*`（7 条路由）、`/npc_video_create`、`/npc_video/same_create_modal/*`（8 条路由）、`/ugc_sign`。
- **异常分支 `[CODE]`**：
  - **生成状态与审核状态解耦**：RN `ugc/UG_GEN_VIDEO_PAGE` 与 `UG_VIDEO_PREVIEW_PAGE` 同时维护 `EVideoStatus`（生成态）与 `EUGVideoModerationStatus`（审核态），生成成功不等于审核通过。
  - 自动抠图/立绘上传/封面上传均具备独立失败与单张重试文案（`index-Djn-7USP.js`）；录音未授权阻止启动；草稿超额引导开通会员。

### 模块 9 · 陪伴（TA 的手机、秘密空间、穿搭、星光手账、语音通话、FM 朗读）

- **功能入口**：单聊扩展面板 `chat_lab_extensions`（顺序由 `chat_function_order` 控制：`reset` → `mobile` → `secrect_space` → `exclusive_social_moment` → `dress_up` → `handbook` → `ai_novel` → `call` → `pic` → `chat_slots` → `share` → `report`）。
- **页面路由与宿主 `[CODE]`**：
  - **TA 的手机**：`https://lab.xingyeai.com/npc_phone/detail?transparent=true` + 推荐流 `/feed-suggest/npc_phone`（远端页主体细节 `[UNVERIFIED]`，原生入口/图标/配置 `[CODE]`）。
  - **秘密空间**：`https://m.xingyeai.com/instruction?transparent=true`（离线 H5 含配置与交互指令）。
  - **穿搭**：`https://m.xingyeai.com/dressup/outfit?transparent=true&source=chat` + `/dressup/breakdown`（拆解装扮）。
  - **星光手账**：`https://lab.xingyeai.com/handbook?transparent=true`（远端页 `[UNVERIFIED]`）。
  - **实时语音通话**：`VoicePhoneCallActivity`（2,837 行 JADX，`chat_voice_phone_call_activity`，含接通前/主通话/迷你浮窗三组控件、接听与挂断独立加载位；`T9:1822-1857` 切文字输入时收键盘入口、展输入栏、抢焦点并交换两组可见性，切回语音清空焦点并受模式限制）。
  - **FM 广播**：`FMFeedActivity`（`NpcFMFeedRouter` `/feed`）、`FMPlayerActivity`（`NpcFMAppSubRouter` `/playing`）。
- **异常分支 `[CODE]`**：通话中权限不足/断线重连/挂断等待态；实验室扩展页加载失败回退重试。

### 模块 10 · 社交（普通群聊、居民群聊、关注/粉丝、通知中心）

- **功能入口**：底部消息 Tab、群聊入口、通知铃铛。
- **页面路由与宿主 `[CODE]`**：
  - 普通智能体群聊：`ChatGroupActivity`（`chat_group_page_v2`，独立背景与阴影，不含单聊提醒层）、`ChatGroupDetailActivity`、`ChatGroupNpcListActivity`、`GroupChatAppSubRouterHandler`（`/group`）。
  - 通知中心：`com.weaver.app.business.notice` 7 个 Activity（`notice_fragment`）+ RN `notice/TRADE_NOTICE`（模块 579）、`notice/SUBSCRIBE_NOTICE`（模块 744，深底 `#1C1D20`，独立 `EResultStatus` 与错误提示）。
  - 关注与私密社媒链接：`UserFollowAppSubRouter`、`/social_link_submit`。

### 模块 11 · 衍生内容（对话生成长文、实体/电子星途札记、直播工坊、分享卡片）

- **功能入口**：单聊多选导出、个人主页/作品页。
- **页面路由与宿主 `[CODE]`**：
  - 对话生成长文：`ArticleRouterImpl` + H5 `/long_article/generate`、`/long_article/publish/:longArticleId`、`/long_article/list`、`/long_article/detail/:detailId`、`/long_article/list_all`。
  - 星途札记与实体周边：H5 `/goods/exchange`、`/goods/list`、`/goods/detail/:goozyID`、`/departure_together`。
  - 互动视频与直播：`/interactive_video`、`/live/home`、`/live/play`、`/livestudio/gen`、`/livestudio/moments`。
  - 分享页矩阵：`/share/chat`、`/share/image`、`/share/material`、`/share/memory/:memoryID`、`/share/chat_history/:memoryID`、`/share/template`、`/share/video`、`/uni_video_share`。

### 模块 12 · 商业化（星守望 VIP、钱包、每日签到、星途通行证、广告激励、发图付费）

- **功能入口**：个人主页 VIP 卡、模型/回溯/朋友圈/抽卡额度墙、每日签到浮标。
- **页面路由与宿主 `[CODE]`**：
  - 会员体系：`com.weaver.app.business.vip` 8 个 Activity（`MemberDetailAppSubRouter`、`SubscriptionAppSubRouterUnified`、`WalletAppSubRouter`、`TransactionRecordAppSubRouter`）+ `vip_detail_fragment_v3`（非会员与会员两套头部初始隐藏、权益正文复用）+ H5 `/user/vip_benefit`、`/spend_level/rule`。
  - 每日签到：H5 `/daily-checkin`、`/daily-checkin/full`、`/daily-checkin/double-popup`（骨架字/异常态/禁用/视频进度/双倍奖励独立弹层）。
  - 航行通行证（创作者商业权益）：`VoyageDetailActivity` + H5 `/voyage_pass/*`（9 条路由：作者管理、申诉、权益编辑、NPC 管理、计划）。
  - 广告与魔法发图：`WatchAdRouter`、`LevelAdRouter`（`com.weaver.app.business.ad` 2 个 Activity）；H5 `/magic/npc-send-images/purchase-confirm`；各类限时活动礼包（`/new-user-gift-pack`、`/back_gift_v2`、`/dragon_boat_festival`、`/qixi_2026` 等）。
- **异常分支 `[CODE]`**：商品未加载完成拦截、余额/钻石不足阻断、广告未播完不发放双倍奖励（真实微信 `WXPayEntryActivity` 与支付宝扣费 `[UNVERIFIED]`）。

### 模块 13 · 个人中心（个人主页、编辑资料、背包装扮、资产、设置、青少年模式、举报与申诉）

- **功能入口**：底部「我的」Tab（`home_tab_me.json`）、他人头像点击。
- **页面路由与宿主 `[CODE]`**：
  - 个人主页与资料：`UserMyPersonalActivity`、`UserPersonalActivity`（`user_profile_fragment`：纯色/图/动态背景/压暗/渐变/模糊 6 候选层 + 可折叠头部）、`UserProfileModifyActivity`、`UserProfileModifyItemActivity`、`UserSchoolSearchActivity`、`UserBlocklistActivity`、`user_assets_fragment`、`user_edit_profile_fragment`。
  - 背包装扮：H5 `/user/backpack`（顶部资料预览卡 + 装扮分类 + 锁定卡片/徽标/空态/等待态）。
  - 设置与青少年模式：`SettingActivity`（`setting_fragment`，动态适配列表，调试项默认隐藏）、`TeenagerOpenActivity`、`TeenagerCloseActivity`（`setting_teenager_open_password_fragment`，独立开启/确认/关闭/找回布局）、`PersonaVerificationActivity`（`xingye://teen_mode/persona`）。
  - 治理与注销：H5 `/report`（原因勾选+图片证据+提交进度/成功/失败）、`/appeal`、`/user/appeal_form`、`/ban_appeal`、`/app/delete`、`/app/delete/new`、`/feedback_help/*`。

### 模块 14 · 全局组件（WebView、RN 容器、路由中转、主题预览、隐私与下载）

- **页面路由与宿主 `[CODE]`**：
  - `RouterTransferActivity`（全局路由中转，含 `xingye://base/exit`）
  - `WebActivity`（`xingye://web?url=`）与 `TencentVerifyActivity`（人机验证码容器）
  - `MegaReactActivity`（全量 6 个 RN Bundle 统一承载宿主）
  - H5 静态合规簇 `/static/*`（22 条：隐私协议、第三方共享清单、个人信息收集清单、AI 生成声明）与 `/theme/preview`、`/apk/permission`

### 模块 15 · 星野独有业务模块

| 独有模块 | 路由 / 代码依据 | 核心业务链路与状态 | 证据等级 |
|---|---|---|---|
| **星念卡牌抽卡、详情与交易市场（Star Card / Gacha）** | `com.weaver.app.business.card` 13 个 Activity + `CardDrawAppSubRouter` / `CardDetailAppSubRouter` / `CardStoreAppSubRouter` + `card_open_fragment`（`store.open.chat.b:445-471` 分层控透明度）+ `card_detail_activity`（三版操作栏初始隐藏）+ `MarketRouterImpl` + H5 `/extract_card`、`/record/card` | 抽卡跳过/静态图/动画图/翻面/结果集 → 卡牌详情（翻面/作者追加/交易/设为聊天背景或参与聊天）→ 交易市场与认证卡 | `[CODE]` |
| **星野市 & 居民群聊（TxWorld）** | `TxWorldRouter`（`/group_chat`）→ `TxWorldGroupChatActivity`、`TxWorldGroupMembersActivity`、`TxWorldResidentDetailActivity` + H5 `/txworld/summary`、`/txworld/introduction` + `useTxWorldMomentsRealtime-D4Ze-yoH.js` | 多智能体常驻的虚拟城市世界观 + 居民群聊 + 实时动态与朋友圈互发联动 | `[CODE]` |
| **Xclaw 独立智能体空间（Claw / Tx-Agent）** | H5 `/claw/:nameAndNpcId`、`/claw-create`、`/claw-create-loading`、`/claw-guide`、`/claw-usage-guide`、`/claw-online-season`、`/claw-settings/heartbeat`、`/claw-settings/profile`、`/claw-settings/proactive-msg`、`/xclaw-invite` + `/tx-agent/*`（15 条路由含混合记忆、探索、历史、消息） | 独立于普通聊天之外的自治 Agent 空间，支持心跳调度（heartbeat）、主动消息策略、混合长期记忆与创建等待态 | `[CODE]`（H5 路由与脚本）/ `[UNVERIFIED]`（线上全量开放状态） |
| **平行存档位（Chat Slots）** | `ChatSlotListActivity`、`ChatSlotCreateActivity`、`ChatSlotDetailActivity` + PAG `chat_slot_load.pag` / `chat_slot_list_bg.pag` | 同一智能体并行维护多条互不干扰的剧情存档槽位，可独立创建、查看详情并一键切换应用 | `[CODE]` |

---

## 明确未验证边界（供数据分析师审计与最终验收标注）

1. **JADX 反编译缺口**：本次反编译共报告 **594 个方法级错误**（不等于缺页数，但涉及部分混淆极深的控制流方法未能还原为完整 Java 语句）。
2. **远端 `lab.xingyeai.com` 页面**：`TA 的手机`（`lab.xingyeai.com/npc_phone/detail`）、`星光手账`（`lab.xingyeai.com/handbook`）、`亿梦异闻`（`lab.xingyeai.com/weaver/novel/v1/mobile.html`）的入口与配置为 `[CODE]`，但远端页面实时渲染内容不在本地离线包内，属 `[UNVERIFIED]`。
3. **预置灰度/历史活动入口**：208 条 H5 路由中包含节日活动（如 `dragon_boat_festival`、`qixi_2026`、`anniv3`）、测试页（`/jsb_test`）及 Xclaw/星野市部分子页，静态代码存在**不代表当前线上全量账号均已开放**。
4. **实机运行时表现**：所有 120fps Lottie/PAG 播放时序、软键盘顶起与遮挡、真实支付回调、审核驳回实时回包需真机验证。
