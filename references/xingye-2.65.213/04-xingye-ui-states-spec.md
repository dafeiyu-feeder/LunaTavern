# 星野（`com.xingye.app` v2.65.213）全界面逐状态 UI 与功能链路规范

- **规范编号**：`04`（同序号简版见 [04-星野全界面逐状态拆解.md](04-星野全界面逐状态拆解.md) · 双产品对照见 [04-maoxiang-xingye-comparison-spec.md](../../design/roleplay-comparison/04-maoxiang-xingye-comparison-spec.md)）
- **取证对象**：`references/xingye-2.65.213/apks/xingye-2.65.213.apk`（166,552,738 bytes，SHA-256 `c01668d7184a1e46251af932f53f0365a5c4e87a674e71e4024de33409ca5f84`，`versionCode=2650213`，`minSdk=26`，`targetSdk=36`）
- **静态资产与代码路由口径**：38 个 DEX（107,718 类，含 `com.weaver.*` 与 `com.xingye.*` 一方类 12,188 个）、**168 个一方 Activity**、**62 条原生子路由**、2,028 份原生 XML 布局（1,996 默认 + 32 设备变体，含第三方广告/基础组件与复用行）、1,804 份 Shape Drawable、15,407 条中文资源串、6 个 React Native bundle（去重 18 个 Screen / 23 项注册）、687 个离线 H5 JS 文件与 326 个 CSS 文件（208/209 条 H5 路由声明）、7 个聊天实验室扩展入口、811 条跨端去重业务路径片段（代码追溯详表见 [xingye-code-trace-spec.md](../../design/roleplay-comparison/code-evidence/xingye-code-trace-spec.md) 与 [xingye-routes-and-activities.json](../../design/roleplay-comparison/code-evidence/xingye-routes-and-activities.json)）。
- **渲染验收范围（两套独立 PNG 产线合并索引，零 HTML 图册）**：
  - **10 大功能域 29 组核心界面（`ui-renders/`）**：**29 张 4 态横向对比板**（`ui-renders/boards/*.png`）+ **116 张 780×1688 单态原图**（`ui-renders/screens/*.png`），合计 **145 张 PNG**，机器索引见 [manifest.json](ui-renders/manifest.json)，自动化布局溢出校验 0 告警。
  - **设计师本轮新增细粒度单态与原生结构库（`design/roleplay-states/xingye/`）**：**41 张朋友圈专项细粒度单态 PNG**（`moments/reconstructed/` 27 张代码还原 + `moments/inferred/` 14 张逻辑推测，`xy-01-strong.png` 至 `xy-41-refresh.png`）+ **1,756 张原生 XML 布局结构参考 PNG**（覆盖 1,217 个布局）。
- **证据与图示分级（严格区分，禁止混同）**：
  - **`[E1·代码还原 PNG]`**：本规范链接的 145 张 PNG 均依据 APK 原生 XML 层级、提取色值/字体/间距令牌、H5 CSS 及反编译分支逻辑工程还原，用于结构、状态与交互验收，**不等于真机实拍截图**。
  - **`[E1·实机截图]`**：本轮未在真机登录账号截屏，实机截图数量为 `0`。
  - **`[E2·静态证据可核]`**：已在 XML、DEX、`app_settings.json`、`onboarding/config.json`、RN bundle 或 H5 JS/CSS 中定位到明确控件、状态枚举、计时参数或文案。
  - **`[E3·未实机验证 / 推测边界]`**：远端热更新页面、服务端灰度实验与实时计费阈值、PAG/Lottie 实机帧率、软键盘顶起时序、以及 JADX 反编译报告的 594 条错误均未做真机实测，文中逐项标明边界。

---

## 一、核心设计令牌与四引擎架构约束

### 1.1 四引擎渲染分工（E2）

| 渲染层 | 关键产物 | 承接业务界面 |
| --- | --- | --- |
| 原生 Android View | `ConstraintLayout`、`RecyclerView`、`ViewPager2`、`Markwon`（366 类） | 单聊主屏、群聊、剧情/小说、抽卡开卡、语音通话、存档、个人主页、VIP/钱包 |
| Jetpack Compose | `androidx.compose.*`（7,896 类） | 提示词编排（`ChatPromptComposeActivity`）、新版创角（`NativeUgcComposeActivity`） |
| React Native（Hermes + Fabric） | 5 份 `.bundle`（10.03 MB）：`v2`、`explore`、`feed`、`notice`、`ugc` | 发现页动态模块、通知订阅流、UGC 视频预览与素材库 |
| 离线 H5（`xingye_h5_next`） | 1,845 文件（`bundle_version=786`） | 专属朋友圈、TA 的手机、秘密空间、穿搭、时刻、星野市、Xclaw、记忆 V2、签到、背包、举报申诉 |

### 1.2 颜色、排版、间距与动效基线（E2）

- **暗黑基础表面**：底布 `bg_c1 #121214`、浮层/弹层 `bg_c2 #1C1D20`、卡片/气泡/输入框 `bg_c3 #282A2E`、抬升控件 `bg_c4 #33353B`、拖拽指示条 `bg_c6 #494C54`、暖金暗底 `bg_c11 #433C2E`。
- **品牌色与告警**：主操作星光金 `mc1/mc2 #FFD980`、高亮金 `mc7 #FFE4A6`、香槟金 `mc5 #D6BC97`、次级青色 `main_c2_1 #2EA7FF`、告警与点赞红 `mc3/mc4 #F55762`。
- **五级柔白字阶**：`text_c1 #E6FFFFFF`（90% 主文）、`text_c2 #BFFFFFFF`（75% 副文）、`text_c3 #99FFFFFF`（60% 说明）、`text_c4 #80FFFFFF`（50% 弱提示）、`text_c5 #59FFFFFF`（35% 思考独白与极弱辅助）。
- **专属主题色系**：
  - 星野市与朋友圈：`chat_tx_world_city_bg #07101F` + 右上径向星光 `rgba(255,217,128,.14)`、居民卡 `#111C2B`（描边 `#223247`）、未读胶囊 `#263040`、暖白主字 `#F4EEE4`、居民名 `#DCCDAF`、28px 标题配 `rgba(255,217,128,.18)` 金色底纹下划线、顶栏操作比 `3fr : 7fr`。
  - VIP 流光：`#08010F` 深紫底 + `#FFFBF2 → #FFEFCE → #FFDCCD → #E2A6EE`（星辰卡）与 `#E2FFFA → #ECDAFF → #E3BEFF → #CF92FF`（极光）。
  - 每日签到 H5：`#161823` 底布 + `#5ED5FF → #9FFFF1 → #B9F7DB` Gilroy 渐变数字 + 64px 任务行（`#3E372B` 邀请 / `#36394F` 视频）。
- **聊天几何参数**：气泡圆角 `14dp`、气泡上下间距 `12dp`、可选头像 `32dp`、顶部渐变遮罩 `133dp`（`#CC000000 → #00000000`）、角色状态胶囊 `32dp`、AI 下方浮动操作胶囊圆角 `20dp`（`#66000000`、`marginEnd=77dp`）、正文 `15sp`、特殊旁白 `14sp`、普通旁白 `12sp`、发言人名 `11sp`、小说标题 `20sp`。数字与展示字体采用 `Barlow`、`Gilroy`、`Roboto`。
- **标志性二段弹性动效**：底部面板入场分两拍（`233ms` 滑入底部 30% 并沿底边轻拉伸 `scaleY 0.98→1.02` + `500ms` 按 `Cubic(0.20,0.00,0.04,1.61)` 弹性落稳）；关闭统一 `167ms` 纯淡出。导航 Tab 与消息加载 Lottie 按 `120fps` 制作；重粒子特效（存档加载、升级、彩蛋）走腾讯 PAG，由 `IChatAnimationQueueService` 串行排队防打架。

---

## 二、15 大业务模块与 29 组界面映射总表

| 业务模块 | 对应界面组（对比板 PNG） | 涵盖状态数 | 主技术载体 | 核心链路摘要 |
| --- | --- | ---: | --- | --- |
| 启动与登录 | [01 手机登录](ui-renders/boards/01-login-telephone-states.png)、[02 兴趣冷启动](ui-renders/boards/02-main-onboarding-states.png) | 8 | 原生 XML + JSON 配置 | 地区版本与隐私检查 → 号码/验证码/密码认证 → 性别≤3/题材≤5/画风/未成年分级 |
| 首页与发现 | [03 发现推荐流](ui-renders/boards/03-main-feed-discover-states.png)、[04 搜索广场结果](ui-renders/boards/04-npc-search-states.png) | 8 | 原生 XML + RN | 全屏推荐/双列瀑布流（顶对齐防切头）→ 负反馈/手势引导 → 6 类标签检索与独立重试 |
| 角色主页 | [21 智能体主页与星之印](ui-renders/boards/21-npc-profile-versions-states.png) | 4 | 原生 XML | 立绘+模糊层 → 简介/人设分离 → 多版本「星之印」→ 作者编排/违规青少年降级 |
| 单聊核心 | [05 单聊主屏](ui-renders/boards/05-chat-single-main-states.png)、[06 AI 气泡与思考](ui-renders/boards/06-chat-ai-message-states.png)、[07 输入底栏面板](ui-renders/boards/07-chat-bottom-panels-states.png)、[08 重说改写回溯](ui-renders/boards/08-chat-rephrase-backtrack-states.png)、[09 模型设置背景](ui-renders/boards/09-chat-model-settings-bg-states.png) | 20 | 原生 XML + Compose | 独立首段等待行 vs 原位续写、内心 OS 思考链、回溯(保该条) vs 撤回(删该条)、模型/背景分栏 |
| 剧情与存档 | [10 平行存档](ui-renders/boards/10-chat-parallel-slots-states.png)、[12 剧情挑战小说](ui-renders/boards/12-story-challenge-novel-states.png) | 8 | 原生 XML + PAG | 平行 `ChatSlot` 读档版本冲突校验、100 分阶段挑战解锁、无输入栏长文小说 |
| 记忆系统 | [11 长期记忆 V2](ui-renders/boards/11-memory-v2-states.png) | 4 | H5 + 原生 XML | `idle/running/succeeded/no_updates/failed` 5 态轮询、画像锁定(防覆盖) vs 事件固定(优先参考) |
| 朋友圈 | [15 专属朋友圈互动](ui-renders/boards/15-moments-social-states.png)、[15b 朋友圈扩展态](ui-renders/boards/15b-moments-extended-states-states.png) | 8 | 离线 H5 + 实时推送 | 角色生成动态/用户发帖/居民回复/无额度沉默/首次空态/撰写/大图带上下文私聊/菜单与关闭降级 |
| 创作中心 | [23 创角与形象](ui-renders/boards/23-ugc-create-figure-states.png)、[24 音色视频素材](ui-renders/boards/24-ugc-voice-video-materials-states.png) | 8 | 原生 + Compose + RN | 7 入口聚合、简介 2000 / 设定 4000 分离、LoRA 训练、声音混音复刻、视频生成与审核分离、素材权限复用 |
| 陪伴实验室 | [17 TA 的手机](ui-renders/boards/17-npc-phone-states.png)、[18 秘密空间穿搭时刻](ui-renders/boards/18-secret-dressup-moment-states.png) | 8 | 离线 H5 + 原生 | 模拟手机 15 项子应用与轮次触发、秘密空间模板/次卡、穿搭部件拆解、时刻视频与旋转引导 |
| 语音与社交 | [13 语音通话](ui-renders/boards/13-voice-phone-call-states.png)、[14 群聊与会话列表](ui-renders/boards/14-group-chat-contacts-states.png)、[16 社区动态评论](ui-renders/boards/16-community-post-comments-states.png) | 12 | 原生 XML + Agora | 通话内无缝切文字、多智能体关系排序、会话同步引导/空态分离、社区评论 5 项治理 |
| 衍生内容 | 分布于 [12 小说](ui-renders/boards/12-story-challenge-novel-states.png)、[17 日记相册](ui-renders/boards/17-npc-phone-states.png)、[18 时刻](ui-renders/boards/18-secret-dressup-moment-states.png)、[24 视频](ui-renders/boards/24-ugc-voice-video-materials-states.png) | — | 跨原生/RN/H5 | 多选聊天蒸馏记忆/文章/视频/星途札记（100–300 条对话定制） |
| 商业化与成长 | [22 星念抽卡交易](ui-renders/boards/22-star-card-gacha-detail-states.png)、[25 等级与签到](ui-renders/boards/25-level-daily-checkin-states.png)、[26 会员钱包支付](ui-renders/boards/26-vip-wallet-payment-states.png) | 12 | 原生 XML + H5 + PAG | 星念三态互斥底栏、每日签到 4 态（含双倍激励弹窗）、非会员/会员双头切换、星钻与支付 |
| 个人中心与治理 | [27 个人主页与背包](ui-renders/boards/27-user-profile-backpack-states.png)、[28 通知青少年举报](ui-renders/boards/28-notice-setting-governance-states.png) | 8 | 原生 + RN + H5 | 69 节点多背景层主页、全局人设防覆盖开关、4 位未成年密码、举报/申诉独立进度轴 |
| 独有生态 | [19 星野市主城](ui-renders/boards/19-txworld-city-states.png)、[20 Xclaw 空间](ui-renders/boards/20-xclaw-agent-space-states.png) | 8 | 原生 XML + H5 | 城市居民/群聊(≤8人)/朋友圈三层解耦；Xclaw 独立隔离存档、心跳任务与 QQ/微信渠道 |

---

## 三、29 组核心界面 × 116 个独立状态逐项拆解

> 下文每张 PNG 均标明 `[代码还原 PNG]`，路径相对 `references/xingye-2.65.213/`，可直接打开逐态验收。

### D01 · 启动与账号认证

#### 01-login-telephone · 手机登录页

- **对比板（代码还原 PNG）**：![](ui-renders/boards/01-login-telephone-states.png)
- **APK 来源**：`login_telephone_fragment.xml`、`login_one_key_dialog_layout.xml`、`verify_telephone_fragment.xml`
- **代码与逻辑依据**：`LoginTelephoneFragment`；`login_telephone_fragment` 共 36 个节点，将手机号、密码、验证码、邀请码拆分为互斥显隐分组；提交文字与等待图标解耦；获取验证码与倒计时为独立控件（E2）。
- **设计链路**：启动地区/版本与隐私校验 → 一键登录或手机页 → 验证码/密码认证 → 建号并拉取用户资料；同步承接换绑（新旧同号/已绑定/失败）、重置密码与风控拦截。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 手机号输入未满态 | [s01-01-phone-input.png](ui-renders/screens/s01-01-phone-input.png) | 未登录冷启动进入，号码不足 11 位或未勾选协议 | 顶栏仅保留关闭与「密码登录」；号码区含 `+86` 与输入框，验证码/密码分组 `gone`；主按钮置灰禁用 | 补满 11 位并勾选协议后解锁获取验证码 |
| 02 验证码输入与倒计时态 | [s01-02-sms-countdown.png](ui-renders/screens/s01-02-sms-countdown.png) | 输入有效号码、勾选协议并点击获取验证码 | 验证码分组展开；原获取键切换为独立倒计时控件「56s 后重发」；底部主按钮点亮 `#FFD980` | 填完验证码提交进入校验，或倒计时归零重发 |
| 03 密码登录切换态 | [s01-03-password-mode.png](ui-renders/screens/s01-03-password-mode.png) | 点击右上角「密码登录」 | 验证码分组隐藏，密码组显现（含密文切换与找回密码入口）；顶部切换文案变为「验证码登录」 | 提交认证或跳转找回密码 |
| 04 校验报错与提交加载态 | [s01-04-error-loading.png](ui-renders/screens/s01-04-error-loading.png) | 提交请求进行中，或密码/验证码校验与风控失败 | 按钮内文案隐藏、独立 loading 显现；输入框边框转 `#F55762` 并展示红字报错与风控提示 | 成功后进冷启动/首页；失败留在原页修正重试 |

#### 02-main-onboarding · 首次兴趣偏好冷启动

- **对比板（代码还原 PNG）**：![](ui-renders/boards/02-main-onboarding-states.png)
- **APK 来源**：`main_onboarding_fragment_v2.xml`、`assets/onboarding/config.json`
- **代码与逻辑依据**：`MainOnboardingFragmentV2`（24 节点，`age_all_sub_title` 初始 `gone`）；`onboarding/config.json` 写死上限：性别偏好≤3、类型偏好≤5，风格按多配置组展示（E2）。实际推荐权重属服务端逻辑（E3）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 初始空选与跳过态 | [s02-01-gender-age-init.png](ui-renders/screens/s02-01-gender-age-init.png) | 新账号首次登录进入引导页 | 招呼头图 + 性别三选项 + 年龄段未选；`age_all_sub_title` 为 `gone`；右上「跳过」，底栏「进入星野」弱化 | 点跳过直达发现页，或勾选偏好进入下一步 |
| 02 性别与题材偏好选中态 | [s02-02-interest-tags.png](ui-renders/screens/s02-02-interest-tags.png) | 勾选性别（≤3）与题材标签（≤5） | 选中标签加 `#FFD980` 描边与 14% 金色底，右上计数「3/5」，底部主按钮点亮 | 提交标签进入画风选择或首页 |
| 03 视觉画风偏好选择态 | [s02-03-style-group.png](ui-renders/screens/s02-03-style-group.png) | 进入画风配置组（精选/动漫/写实/国风/可爱/创意） | 2 列视觉预览卡网格替代纯字标签，选中卡带金色角标勾与外光晕 | 提交兴趣画像并拉取首屏推荐流 |
| 04 全年龄入口与未成年提示态 | [s02-04-minor-all-age.png](ui-renders/screens/s02-04-minor-all-age.png) | 点选「18 岁以下」或触发全年龄保护确认 | `age_all_sub_title` 转为 `visible`，展开青少年分级限制说明，底栏文案切为「以全年龄模式进入」 | 绑定分级策略后进入受限发现流 |

---

### D02 · 发现推荐与搜索

#### 03-main-feed-discover · 首页主框架与发现推荐流

- **对比板（代码还原 PNG）**：![](ui-renders/boards/03-main-feed-discover-states.png)
- **APK 来源**：`main_fragment.xml`、`feed_fragment_v2.xml`、`feed_water_fall_npc_item.xml`
- **代码与逻辑依据**：`MainFragment` 分离内容区与底部导航模板；`FeedFragmentV2` 将翻页区、空占位、入口容器与侧栏按钮共置一层，外侧挂通用状态视图；瀑布流使用 `TopCropImageView` 顶对齐防切头，`type_icon` 初始 `gone`（E2）。底部线上 Tab 数量受远程配置控制（E3）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 全屏沉浸角色推荐流 | [s03-01-immersive-feed.png](ui-renders/screens/s03-01-immersive-feed.png) | 进入默认「推荐」频道竖向翻页浏览 | 全屏立绘 + 顶栏频道/搜索/侧栏 + 右侧悬浮互动条（关注/赞/星念/分享）+ 左下简介开场白 + 底栏 5 Tab | 上下滑切换智能体，点击进入单聊或主页 |
| 02 双列瀑布流发现广场 | [s03-02-waterfall-square.png](ui-renders/screens/s03-02-waterfall-square.png) | 切至「广场」浏览角色/剧情/记忆混排 | 2 列不等高瀑布流，封面顶部对齐防切脸；`type_icon` 显示类型角标，底部叠头像/名称/作者/连接数 | 点击卡片进入单聊、剧情详情或群聊 |
| 03 负反馈与减少推荐弹层 | [s03-03-dislike-feedback.png](ui-renders/screens/s03-03-dislike-feedback.png) | 长按推荐卡或点更多呼出负反馈 | 全屏暗遮罩覆底部面板：独立列出「不感兴趣」「减少此类题材」「屏蔽该作者」「举报」 | 回传推荐流并切下一条，或进举报表单 |
| 04 首访右滑引导与空态降级 | [s03-04-swipe-guide-skeleton.png](ui-renders/screens/s03-04-swipe-guide-skeleton.png) | 首访触发手势引导，或弱网展示通用状态视图 | 叠加半透引导浮层（对应 Lottie `feed_right_swipe_drag_guide`）与下方骨架卡，底部导航不抖动 | 完成手势关闭引导，或网络恢复替换真实流 |

#### 04-npc-search · 搜索广场与分类结果页

- **对比板（代码还原 PNG）**：![](ui-renders/boards/04-npc-search-states.png)
- **APK 来源**：`npc_search_square_fragment.xml`、`npc_search_result_fragment.xml`
- **代码与逻辑依据**：`NpcSearchSquareFragment` 用单容器在推荐/联想/结果间切换，清除与「取消」键初始 `gone`；`NpcSearchResultFragment` 将顶部 Tab 置于重试容器之外，确保断网重试不丢失分类栏（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 搜索广场默认态 | [s04-01-search-square.png](ui-renders/screens/s04-01-search-square.png) | 点发现页搜索图标进入 | 顶部搜索框仅现放大镜，清除与「取消」为 `gone`；单容器加载搜索历史、猜你想搜与热榜 | 点击热词直出结果，或键入文字进联想态 |
| 02 输入关键词实时联想态 | [s04-02-search-suggest.png](ui-renders/screens/s04-02-search-suggest.png) | 键入「谢清」触发即时联想 | 清除图标与右侧「取消」转为 `visible`；单容器换入高亮联想词列表 | 点击联想词或键盘搜索键进入结果页 |
| 03 多标签分类搜索结果态 | [s04-03-search-results.png](ui-renders/screens/s04-03-search-results.png) | 提交搜索词加载结果 | 顶部展开 6 类 Tab（综合/智能体/剧情/群聊/动态/用户），下方为刷新列表与直达聊天气泡键 | 切 Tab 筛选，或直达智能体单聊/主页 |
| 04 结果断网异常与重试态 | [s04-04-search-error-retry.png](ui-renders/screens/s04-04-search-error-retry.png) | 结果接口超时或断网 | 搜索框与 6 类 Tab 保留在重试区外，仅列表区切换为错误图 +「抱歉，网络错误」+ 金色「再试试」 | 点「再试试」原 Tab 重新拉取 |

---

### D03 · 单聊核心引擎

#### 05-chat-single-main · 单聊主屏全场景与背景层

- **对比板（代码还原 PNG）**：![](ui-renders/boards/05-chat-single-main-states.png)
- **APK 来源**：`chat_page_with_bg_v2.xml`、`chat_page_background_view_v2.xml`、`chat_page_container.xml`
- **代码与逻辑依据**：`ig3:5840-5863` 控制 `alertContainer`：提醒数据为空或标志位为 0 时隐藏继续，有效时加暗覆盖背景并填标题副标题；`topMask` 高 `133dp`，`npcStatusEntryBtn` 高 `32dp`，`toNewMsgBtn`（44dp）与 `phaseUpgradeAnimView` 初始 `gone`（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 常规沉浸对话态 | [s05-01-normal-chat.png](ui-renders/screens/s05-01-normal-chat.png) | 进入智能体单聊会话 | `ChatPageBackgroundViewV2` 铺底，`topMask` 133dp 顶渐变压暗；消息夹于 `topBarrier` 与 `bottomView` 之间；状态胶囊/回底键/阻断层均 `gone` | 浏览、发消息、展开设置或实验室 |
| 02 动态视频背景双击沉浸态 | [s05-02-video-bg-immersive.png](ui-renders/screens/s05-02-video-bg-immersive.png) | 启用视频背景并双击空白区（`enable_chat_video_background: 1`） | 消息流与底栏渐隐退场；`bgControllerView` 与 `videoPrTagView` 显现「动态背景」角标、静音与退出全屏浮控 | 再次点击或点退出浮控恢复对话层 |
| 03 阻断提醒加暗覆层态 | [s05-03-alert-overlay.png](ui-renders/screens/s05-03-alert-overlay.png) | 命中有效提醒（`ig3:5840-5863`：版本变更/合规/分级） | `alertContainer` 全屏压于顶栏与消息之上；`blurIv` 模糊加暗，居中 `280dp` 弹窗（`#282A2E`），16sp 标题 + 14sp 副标题 + 0.5dp 分隔线 + 48dp `#FFD980` 确认键 | 点确认关闭阻断层进入对话或跳转处理 |
| 04 角色状态胶囊与回底浮标态 | [s05-04-status-pill-newmsg.png](ui-renders/screens/s05-04-status-pill-newmsg.png) | 上翻历史时收到新回复，且角色触发状态更新 | 顶栏下展开 `32dp` 半透胶囊 `npcStatusEntryBtn`（`#FFD980`「查看TA的状态」+ emoji）；右下角 `44dp` `toNewMsgBtn` 浮出未读回底 | 点胶囊看状态详情，点浮标平滑滚回底端 |

#### 06-chat-ai-message · AI 消息气泡与思考/多选态

- **对比板（代码还原 PNG）**：![](ui-renders/boards/06-chat-ai-message-states.png)
- **APK 来源**：`chat_ai_message_item_v2.xml`、`chat_ai_message_loading_item_v2.xml`、`chat_thinking_view.xml`、`chat_bad_feedback_fragment.xml`
- **代码与逻辑依据**：`adapter.f:1181-1189` 与 `673-676` 证实续写只将气泡操作条内 `goOnIc` 原位换为 `goon_loading`，而首段等待走独立行 `chat_ai_message_loading_item_v2`；`chat_reply_loading_time_ms=60000`；反馈页预置 10 类质量原因（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 等待首段内容独立占位行 | [s06-01-loading-first-chunk.png](ui-renders/screens/s06-01-loading-first-chunk.png) | 用户发出消息等待首段 token | 列表末尾插入独立占位行 `chat_ai_message_loading_item_v2`（120fps 三点动画）；底栏发送键切为「停止生成」 | 收到首段即替换为正文气泡，或点停止中止 |
| 02 深度思考「内心OS」与流式输出 | [s06-02-thinking-streaming.png](ui-renders/screens/s06-02-thinking-streaming.png) | 思考模型输出思维链与正文 | 气泡顶部嵌入 `chat_thinking_view`：「内心OS」`#59FFFFFF` + 12dp 箭头 + 思考正文 + 0.5dp `#19FFFFFF` 分隔线；下方实时打字机输出对白与旁白 | 思考区可折叠；完成后露出底部 `20dp` 操作胶囊 |
| 03 原位续写加载态 | [s06-03-inline-continue-loading.png](ui-renders/screens/s06-03-inline-continue-loading.png) | 点 AI 气泡底部「继续回复」（`adapter.f:1181-1189`） | 保留原气泡正文与滚动位置，仅 `rephraseLayout` 内 `goOnIc` 原位切换旋转 `goon_loading`，不另起占位行 | 续写文本追加进同气泡尾部，图标还原 |
| 04 长按菜单与多选制作记忆态 | [s06-04-longpress-multiselect.png](ui-renders/screens/s06-04-longpress-multiselect.png) | 长按消息呼出操作栏，或开启多选模式 | 气泡外侧显现 `selectView` 多选圆框与 32dp 头像；菜单含重说/改写/回溯/复制/多选/质量反馈；底栏切换多选工具栏 | 一键沉淀记忆/笔记/文章/视频，或提交 10 类质量反馈 |

#### 07-chat-bottom-panels · 单聊输入底栏与扩展面板

- **对比板（代码还原 PNG）**：![](ui-renders/boards/07-chat-bottom-panels-states.png)
- **APK 来源**：`chat_view_bottom_bar_layout.xml`、`chat_recommend_pager_lyt.xml`、`chat_voice_input_dialog.xml`、`product-config.json`
- **代码与逻辑依据**：`SingleChatBottomView:1733-1752` 在推荐面板动画展开时隐藏输入框内推荐图标，收起后按 `getEnableRecommendReal` 恢复；`functionPanel` 初始 `invisible` 保留高度测量，而 `recommendPanel` / `emojiPanel` 初始 `gone` 不占位；文字输入上限 500 字，录音器最长 60s、静默检测 1.5s（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 默认输入与历史同步提示 | [s07-01-default-input.png](ui-renders/screens/s07-01-default-input.png) | 键盘收起常态且存在历史可同步提示 | 上方 `syncAsideLyt` 半透条提示同步记录；46dp 主行含语音键、500 字输入框、灵感星标与带红点「+」 | 点输入框弹键盘、点语音切录音、点「+」展实验室 |
| 02 按住说话语音录制态 | [s07-02-voice-recording.png](ui-renders/screens/s07-02-voice-recording.png) | 切语音输入并长按说话（≤60s） | 弹出实时声波与转写浮层，按住区金色脉冲，上滑显现红色取消热区与计时 | 松手发送转写/语音消息；上滑取消；超时自动截断 |
| 03 回复灵感推荐面板态 | [s07-03-recommend-inspiration.png](ui-renders/screens/s07-03-recommend-inspiration.png) | 点击输入框内灵感星标（`SingleChatBottomView:1733`） | 展开 `recommendPanel` 并隐藏原星标；展示 3 张带括号动作的候选发言卡 + 换一批 + 关联星念槽位 | 点选卡片填入或直发；消耗灵感额度 |
| 04 聊天实验室「+」功能面板态 | [s07-04-lab-function-grid.png](ui-renders/screens/s07-04-lab-function-grid.png) | 点击底栏「+」按 `chat_function_order` 排序展开 | `functionPanel` 由 `invisible` 切 `visible`，4 列宫格排布 TA 的手机、秘密空间、穿搭、时刻、朋友圈(NEW)、手账、平行存档、重置 | 跳转对应子模块，保持会话上下文 |

#### 08-chat-rephrase-backtrack · 重说、手动改写与回溯撤回

- **对比板（代码还原 PNG）**：![](ui-renders/boards/08-chat-rephrase-backtrack-states.png)
- **APK 来源**：`chat_rephrase_dialog_fragment.xml`、`chat_rephrase_input_fragment.xml`、`product-config.json`
- **代码与逻辑依据**：重说弹层将翻页器、断网重试区、星念卡片入口（初始 `gone`）解耦；手动改写上限 500 字；包内并存旧版 3 天与新版 30 天 / 500 条用户消息回溯参数（E2），账号实际可用额度以线上为准（E3）。回溯作用于 AI 消息且**保留该条**，撤回作用于用户消息且**从该条起清除**。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 重说候选翻页选择态 | [s08-01-rephrase-candidates.png](ui-renders/screens/s08-01-rephrase-candidates.png) | 点 AI 气泡重说图标 | 居中/底部面板含 ViewPager、前后按钮与页码「2/3」，底部分离免费/VIP 额度与星念槽位入口 | 选中候选原位替换当前回复，不改动前置历史 |
| 02 重说断网异常重试态 | [s08-02-rephrase-offline.png](ui-renders/screens/s08-02-rephrase-offline.png) | 拉取候选回复超时或断网 | 翻页区隐藏，切出独立断网图文与「再试试」键；底部「手动改写」保持可用不阻断 | 点重试恢复拉取，或切本地手动改写 |
| 03 手动改写编辑态 | [s08-03-manual-rewrite.png](ui-renders/screens/s08-03-manual-rewrite.png) | 点「手动改写」打开编辑框 | 保留原 AI 文本与实时计数「78 / 500」，支持插入括号动作 | 提交后原位替换该条回复文本 |
| 04 回溯与撤回边界确认态 | [s08-04-backtrack-vs-recall.png](ui-renders/screens/s08-04-backtrack-vs-recall.png) | 对历史 AI 消息点回溯，或对用户消息点撤回 | 确认框预览最后保留的一条消息边界、待清除条数与回溯额度消耗 | 确认后截断后续消息，无法直接撤销 |

#### 09-chat-model-settings-bg · 模型切换、聊天设置与背景

- **对比板（代码还原 PNG）**：![](ui-renders/boards/09-chat-model-settings-bg-states.png)
- **APK 来源**：`chat_model_switch_v2_dialog_fragment.xml`、`chat_model_switch_v2_card.xml`、`chat_full_settings_fragment.xml`、`chat_background_setting_dialog_fragment_layout.xml`
- **代码与逻辑依据**：模型切换页 `introIv` / `divider` / `globalSwitch` 初始 `gone`（切模型未必全局生效）；聊天设置页流式开关与互动分组初始隐藏；背景面板拆分为普通背景与星念卡片背景两栏，预览与确认键独立（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 模型选择卡片弹层态 | [s09-01-model-switch.png](ui-renders/screens/s09-01-model-switch.png) | 点击模型切换入口 | `chat_model_switch_v2_card` 分区呈现名称、NEW/权益标、星钻价、限额计数与勾选，底部挂可选全局开关 | 切换后续回复所用模型并校验兼容性 |
| 02 聊天全量设置页态 | [s09-02-chat-full-settings.png](ui-renders/screens/s09-02-chat-full-settings.png) | 点击单聊右上角「···」 | 顶部独立「我的对话设定」身份卡；下方分组展示模型、气泡、背景、自动朗读、续说、主动消息、流式开关 | 进入子配置页或即时生效当前角色偏好 |
| 03 聊天背景分栏设置态 | [s09-03-background-picker.png](ui-renders/screens/s09-03-background-picker.png) | 点击设置中「聊天背景」 | 上下分栏排布「普通背景」与「星念卡片背景」，各自附创建/获取入口；底部单列「设为聊天背景」确认键 | 确认后替换当前单聊底图（出售中星念不可用） |
| 04 模型额度耗尽与不兼容降级态 | [s09-04-model-quota-fallback.png](ui-renders/screens/s09-04-model-quota-fallback.png) | 思考模型额度耗尽，或与双语/模拟器模式冲突 | 弹出 `chat_model_unavailable_dialog` 说明冲突原因，给出回退基础模型、看广告领次、升级星辰卡三出口 | 切回默认模型继续聊，或补额度恢复 |

---

### D04 · 平行存档、记忆与剧情

#### 10-chat-parallel-slots · 平行存档列表与读档校验

- **对比板（代码还原 PNG）**：![](ui-renders/boards/10-chat-parallel-slots-states.png)
- **APK 来源**：`chat_slot_list_activity.xml`、`chat_slot_list_unlocked_item.xml`、`chat_slot_list_locked_item.xml`、`chat_slot_detail_activity.xml`、`chat_slot_create_activity.xml`
- **代码与逻辑依据**：存档列表叠 PAG 星海背景（`chat_slot_list_bg.pag`），标题与槽位数量分离；新建存档提示「我的对话设定」将被重置；读档时若历史设定版本与当前智能体设定不一致，触发强阻断兼容校验（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 平行存档列表常态 | [s10-01-slot-list.png](ui-renders/screens/s10-01-slot-list.png) | 从实验室进入平行存档页 | PAG 动态星海底图 + 渐变标题「存档 · 3/5」；已解锁卡标对话数/时间/使用中，锁定卡挂星钻/会员解锁键 | 点卡进详情，点锁定槽解锁，点新建开平行线 |
| 02 存档详情与读取确认态 | [s10-02-slot-detail.png](ui-renders/screens/s10-02-slot-detail.png) | 点击历史存档项 | 角色立绘叠主色渐变；中段呈存档名、末条摘要、绑定设定与人设快照；底栏独立放置应用按钮 | 点应用校验版本并播放 `chat_slot_load.pag` 切档 |
| 03 设定版本不匹配警告态 | [s10-03-slot-mismatch-warning.png](ui-renders/screens/s10-03-slot-mismatch-warning.png) | 目标存档设定版本与当前激活设定冲突 | 强阻断确认框警示记忆混乱风险，提供「仍用当前设定继续」「切回原星之印设定」「新建匹配存档」三选一 | 按所选分支安全切换或新建 |
| 04 新建存档与清空二次确认态 | [s10-04-slot-create-clear.png](ui-renders/screens/s10-04-slot-create-clear.png) | 新建存档或清空已有存档 | 上半区呈新档命名与人设重置须知；下半区呈不可恢复清空警示（精确标明 186 条对话） | 创建独立空白时间线或永久清空目标槽位 |

#### 11-memory-v2 · 长期记忆 V2（画像锁定与生成状态）

- **对比板（代码还原 PNG）**：![](ui-renders/boards/11-memory-v2-states.png)
- **APK 来源**：`MemoryV2Page-GMBhrbtC.js`、`MemoryV2Page-CqduM0oN.css`、`chat_memory_feed_fragment.xml`、`npc_memories_fragment.xml`
- **代码与逻辑依据**：`MemoryV2Page-GMBhrbtC.js` 明确定义 5 种任务态 `idle / running / succeeded / no_updates / failed`；提交 15s 超时、查询 10s 超时、常态 3s 轮询、连续异常降频、页面重显自动重查，且把「查询异常」与「生成失败」隔离处理；`memory_create_max_count=200`（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 记忆主页：画像锁定与固定事件 | [s11-01-memory-profile-events.png](ui-renders/screens/s11-01-memory-profile-events.png) | 打开智能体长期记忆 V2 页 | 顶部角色卡 + 三分区：用户画像（带锁图标防自动覆盖）、动态状态字段、共同事件档案（带图钉优先注入） | 点条目编改/锁控，或发起增量生成 |
| 02 自动记忆生成 5 态流转对比 | [s11-02-memory-gen-states.png](ui-renders/screens/s11-02-memory-gen-states.png) | 发起或轮询自动记忆任务 | 同屏拆解 `running / succeeded / no_updates / failed / 查询超时` 五类状态条：保留旧结果并防重复提交 | 任务完成后刷新条目；查询失败仅重查不覆旧 |
| 03 画像编辑锁定与事件固定弹层 | [s11-03-profile-lock-edit.png](ui-renders/screens/s11-03-profile-lock-edit.png) | 点击画像或事件卡片编辑 | 底部弹层将「锁定画像（禁自动覆写）」与「固定事件（优先参考，取消不删除）」做成独立开关 | 保存后立即写回记忆分层配置 |
| 04 记忆簿沉浸阅读态 | [s11-04-memory-feed-reader.png](ui-renders/screens/s11-04-memory-feed-reader.png) | 打开已发布或收藏的记忆簿（`chat_memory_feed_fragment`） | 立绘全屏铺底，顶 100dp 遮罩单列角色信息，中部精选对话节选，底 256dp 遮罩放点赞、导入模板与评论 | 导入记忆框架或跳回角色对话 |

#### 12-story-challenge-novel · 剧情详情、挑战阶段与小说阅读

- **对比板（代码还原 PNG）**：![](ui-renders/boards/12-story-challenge-novel-states.png)
- **APK 来源**：`chat_story_detail_fragment.xml`、`chat_story_target_fragment.xml`、`chat_phase_success_dialog_fragment.xml`、`chat_novel_detail_page.xml`
- **代码与逻辑依据**：剧情字段默认限额：标题 30、目标 30、条件 250、开场 500、描述 2000；挑战达 100 分解锁第二阶段（`enable_ugc_challenge_mode` 预置 `false`，属带完整实现的条件功能，线上创作开放度 E3）；小说阅读页 `chat_novel_detail_page` 采用 `FixedFadingBottomEdgeNestedScrollView` 且无输入栏（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 剧情详情底部面板态 | [s12-01-story-detail.png](ui-renders/screens/s12-01-story-detail.png) | 点击角色主页或广场剧情卡 | 底部圆角面板含关闭/举报、剧情名/编号/作者及 4 项统计（订阅/连接/聊天/成就），下方 Tab 切简介与成就 | 点击开始游玩或订阅剧情 |
| 02 剧情目标与挑战计分进度态 | [s12-02-story-target-progress.png](ui-renders/screens/s12-02-story-target-progress.png) | 剧情或挑战对话中查看当前任务进度 | 独立浮层呈 0–100 阶段分进度条、加减分规则、达成条件勾选项与剩余回合提示 | 返回对话继续推进，或达 100 分触解锁 |
| 03 阶段突破解锁与结算态 | [s12-03-phase-unlock-modal.png](ui-renders/screens/s12-03-phase-unlock-modal.png) | 挑战达 100 分触发 `chat_phase_success_dialog_fragment` | 全屏星光压暗覆层展示第二阶段新立绘预览，双出口：「进入第二阶段对话」与「转自由普通聊天（解除回合限制）」 | 切换二阶段人设/形象，或脱离挑战约束 |
| 04 对话衍生小说纯净阅读态 | [s12-04-novel-reader.png](ui-renders/screens/s12-04-novel-reader.png) | 打开多选聊天生成的长篇小说/文章 | `20sp` 标题与退出键置于滚动区外，长文带底边渐隐且无聊天输入栏，底角放点击继续 Lottie 与进度 | 连续阅读、编辑、发布或删除（删除不可恢复） |

---

### D05 · 语音通话、群聊与消息中心

#### 13-voice-phone-call · AI 实时语音通话全状态

- **对比板（代码还原 PNG）**：![](ui-renders/boards/13-voice-phone-call-states.png)
- **APK 来源**：`chat_voice_phone_call_activity.xml`、`chat_voice_call_mode_page_item.xml`、`chat_voice_call_sleep_mode_charge_dialog.xml`
- **代码与逻辑依据**：51 节点拆分 `pre_call_ui`、`office_call_ui`、`mini`、`bottomInputLyt`；`VoicePhoneCallActivity.T9:1822-1857` 实证切文字时隐藏键盘入口、展开底栏输入获焦，切回语音清焦点并收输入栏；`duration_limit_seconds=600`（E2）；具体星钻单价以线上为准（E3）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 来电与接通前 `pre_call_ui` 态 | [s13-01-call-ringing-precall.png](ui-renders/screens/s13-01-call-ringing-precall.png) | 拨号或角色主动来电尚未建连 | 全屏角色模糊遮罩 + 头像/名字/连接状态；底部 `pre_call_ui` 并列挂断与接听（各自带独立 loading 位） | 接通转主通话，拒接/超时退出 |
| 02 主通话进行态 | [s13-02-call-active-voice.png](ui-renders/screens/s13-02-call-active-voice.png) | 音频通道建立进入实时通话 | 切至 `office_call_ui`：顶栏最小化与免费时长胶囊；中部实时字幕与声波；底栏静音/免提/切文字/挂断 4 键 | 实时语音对答、切文字或最小化悬浮 |
| 03 通话中切换文字输入态 | [s13-03-call-text-input.png](ui-renders/screens/s13-03-call-text-input.png) | 点击 `keyboard_btn`（`T9:1822-1857`） | `need_clean_in_text_input` 与原键盘入口隐藏，`bottomInputLyt` 展开获焦，右留「切回语音」与发送键，音频不断 | 边听声音边打字，点切回语音恢复原控键 |
| 04 悬浮小窗与哄睡/计费结算态 | [s13-04-call-mini-billing.png](ui-renders/screens/s13-04-call-mini-billing.png) | 点最小化，或哄睡定时/免费时长用尽 | 聊天页右上悬浮可拖迷你通话胶囊（头像+声波+计时）；底部呈哄睡定时与免费/会员/星钻结算弹层 | 续费/定时继续，或挂断完成结算 |

#### 14-group-chat-contacts · 多智能体群聊与会话列表

- **对比板（代码还原 PNG）**：![](ui-renders/boards/14-group-chat-contacts-states.png)
- **APK 来源**：`chat_group_page_v2.xml`、`chat_group_detail_fragment.xml`、`chat_contact_list_fragment.xml`
- **代码与逻辑依据**：群聊单独声明背景与阴影，不复用单聊阻断提醒层；群名上限 18、描述 2000、开场白 500、关系 20；会话列表独立拆分骨架、刷新列表、空态、重试、`syncGuideLyt`（同步引导）、`chatSyncLyt`（同步中），避免把同步态误画成空列表（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 多智能体群聊主界面 | [s14-01-group-chat-main.png](ui-renders/screens/s14-01-group-chat-main.png) | 进入普通多智能体群聊 | 顶栏群名 + 成员头像栈；每条气泡外配角色头像与 11sp 姓名；底栏附指定发言人选择条与旁白插入 | 指定或自然推进群聊，点顶栏进群详情 |
| 02 群聊成员关系与异常管理态 | [s14-02-group-detail-relations.png](ui-renders/screens/s14-02-group-detail-relations.png) | 打开 `chat_group_detail_fragment` | 呈可拖拽发言顺序、20 字成员关系标、违规下架成员提示横幅及底部「重启群聊」入口 | 调排序、移异常成员或重置群对话 |
| 03 消息会话列表常态 | [s14-03-contact-list-normal.png](ui-renders/screens/s14-03-contact-list-normal.png) | 点击底部「消息」Tab | 顶栏标题/搜索/通知红点；快捷入口条（互动通知/星野市朋友圈）；列表区分置顶底色、群聊标、红字草稿与未读数 | 进单聊/群聊，或长按置顶/删除会话 |
| 04 历史漫游同步与空态/重试容器 | [s14-04-contact-sync-empty.png](ui-renders/screens/s14-04-contact-sync-empty.png) | 换机漫游同步或无历史会话 | 同屏区分 3 套独立容器：`syncGuideLyt` 开始同步引导卡、`chatSyncLyt` 同步中动画条、无会话空态占位 | 同步完成后切回常态列表，异常可重试 |

---

### D06 · 朋友圈与社区动态

#### 15-moments-social · 专属朋友圈与角色/用户多状态互动

- **对比板（代码还原 PNG）**：![](ui-renders/boards/15-moments-social-states.png)
- **APK 来源**：`index-BD8IYk49.js`、`index-Zj2uNs2I.css`、`index-DeJGeITu.js`、`useTxWorldMomentsRealtime-D4Ze-yoH.js`
- **代码与逻辑依据**：CSS 实提 `#07101F` 底色、28px `#F4EEE4` 金色底纹标题、`3fr : 7fr` 操作栏与 `#263040` 未读胶囊；`useTxWorldMomentsRealtime` 明确将帖子发布成功与角色反应拆为独立状态机：`published / generating / generated / silent / no_quota / insufficient_balance / failed`（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 用户查看朋友圈常规态 | [s15-01-moments-user-browse.png](ui-renders/screens/s15-01-moments-user-browse.png) | 用户打开专属/星野市朋友圈浏览居民动态 | `#07101F` 深夜底 + 金底纹标题「朋友圈」+ `3fr`「订阅 TA 的日常」/`7fr`「请 TA 发一条」+ `#263040` 未读胶囊 + 图文与角色互评 | 点赞/评论/看大图/带上下文私聊或邀请发帖 |
| 02 角色正在发朋友圈与生成中态 | [s15-02-moments-npc-generating.png](ui-renders/screens/s15-02-moments-npc-generating.png) | 点「请 TA 发一条」或角色触发主动发帖（`generating`） | 顶部弹「有新动态，点击刷新」浮条；首条插入「正在准备一条新动态」脉冲骨架卡；底部呈「动态同步暂时中断」异常兜底条 | 生成完成插入正式动态，或断流手动刷新 |
| 03 用户发朋友圈与角色回复反应态 | [s15-03-moments-user-publish-reply.png](ui-renders/screens/s15-03-moments-user-publish-reply.png) | 用户发布动态触发多位居民实时评论 | 右上显「已发布」与「免费回复余 2 次，超出后 10 钻」；评论区逐条展示「正在输入评论…」与已完成互评，单角色失败保留已发评论 | 实时追加点赞评论，用户可继续追评 |
| 04 无额度沉默态与邀请入驻引导 | [s15-04-moments-quota-empty-invite.png](ui-renders/screens/s15-04-moments-quota-empty-invite.png) | 免费回复用尽且钻石不足（`silent/no_quota`），或尚未邀请居民 | 明确呈「免费回复已用完且钻石不足，本次居民未回复」沉默提示，并列「入驻周卡（当天必发 1 条）」引导卡 | 充值补钻触发回复，或邀角色入驻解锁发帖 |

#### 15b-moments-extended-states · 朋友圈扩展状态（空态/撰写/看大图联动私聊/操作菜单与降级）

- **对比板（代码还原 PNG）**：![](ui-renders/boards/15b-moments-extended-states-states.png)
- **APK 来源**：`index-BD8IYk49.js`、`index-BDGtBQoB.js`、`index-Zj2uNs2I.css`、`postPublish-CXdJrymC.js`
- **代码与逻辑依据**：覆盖首次进入空态与骨架、`postPublish` 发布表单、`comment_id` 详情定位、大图预览带上下文跳私聊，以及「动态暂时没加载出来」「世界功能已关闭」双异常降级（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 首次进入空列表与加载骨架态 | [s15b-01-moments-first-empty-skeleton.png](ui-renders/screens/s15b-01-moments-first-empty-skeleton.png) | 首次打开无动态（`empty`）或下拉加载（`loading`） | 保留顶部 `#07101F` 标题与操作栏；上呈加载骨架占位，下呈「还没有新动态 · 邀请一位熟悉的 TA 吧」空态引导 | 进居民邀请或加载完成切入常规流 |
| 02 用户撰写发布朋友圈编辑态 | [s15b-02-moments-user-compose.png](ui-renders/screens/s15b-02-moments-user-compose.png) | 点「我也发一条」进入图文撰写 | 顶栏取消与金色「发布」；正文 + 最多 9 图/定位 + 可见居民勾选 + 底部「本帖共享免费回复次数」提示 | 发布后跳回信息流并触发角色反应态 |
| 03 查看大图预览与跳转私聊联动态 | [s15b-03-moments-photo-to-chat.png](ui-renders/screens/s15b-03-moments-photo-to-chat.png) | 点击动态配图全屏预览 | `#000000` 全屏看图 + 页码「1/2」与保存；底半透文案摘要配「带着这条动态去私聊」直达键 | 携带动态摘要与上下文跳入单聊继续聊 |
| 04 操作菜单与加载失败/关闭降级态 | [s15b-04-moments-menu-error.png](ui-renders/screens/s15b-04-moments-menu-error.png) | 点动态更多菜单，或遇网络失败/世界关闭 | 上呈操作菜单（删除/暂停 TA 发朋友圈/举报）；下还原异常文案「动态暂时没加载出来」与「世界功能已关闭，请返回消息列表」 | 执行管理操作、点击重试或退回消息页 |

- **设计师新增 41 张星野朋友圈超细粒度单态 PNG 索引（按 `reconstructed` 27 张 / `inferred` 14 张严格区分）**：
  - **代码还原（27 张，依据 `index-BD8IYk49.js` / `index-BDGtBQoB.js` / `index-CYGOZFHb.js` / `index-DII4R2zt.js` 及配套 CSS）**：邀角色强引导 [xy-01-strong.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-01-strong.png)、列表加载 [xy-02-loading.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-02-loading.png)、列表空态 [xy-03-empty.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-03-empty.png)、角色生成中 [xy-04-generating.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-04-generating.png)、生成失败重试 [xy-05-failed.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-05-failed.png)、进度未知待刷新 [xy-06-unknown.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-06-unknown.png)、入口失败 [xy-07-entry-failed.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-07-entry-failed.png)、消息载入 [xy-08-loading.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-08-loading.png)、消息报错 [xy-09-error.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-09-error.png)、无互动空态 [xy-10-empty.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-10-empty.png)、点赞通知 [xy-11-like.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-11-like.png)、回复通知 [xy-12-reply.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-12-reply.png)、评论通知 [xy-13-comment.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-13-comment.png)、已读未同步 [xy-14-sync.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-14-sync.png)、空白发帖 [xy-15-draft.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-15-draft.png)、已输文字 [xy-16-input.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-16-input.png)、传图中 [xy-17-upload.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-17-upload.png)、配图完成 [xy-18-picture.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-18-picture.png)、提醒列表载入 [xy-19-select-load.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-19-select-load.png)、无可提醒 [xy-20-select-empty.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-20-select-empty.png)、未选提醒 [xy-21-select-none.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-21-select-none.png)、已选一位 [xy-22-select-one.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-22-select-one.png)、已选满两位 [xy-23-select-max.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-23-select-max.png)、名单回填 [xy-24-selected.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-24-selected.png)、免费额度用尽 [xy-25-cost.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-25-cost.png)、动态操作菜单 [xy-35-menu.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-35-menu.png)、删除二次确认 [xy-36-delete.png](../../design/roleplay-states/xingye/moments/reconstructed/xy-36-delete.png)。
  - **逻辑推测（14 张，依据包内脚本状态字面量补全）**：发布中 [xy-26-posting.png](../../design/roleplay-states/xingye/moments/inferred/xy-26-posting.png)、发布失败 [xy-27-failed.png](../../design/roleplay-states/xingye/moments/inferred/xy-27-failed.png)、发布成功 [xy-28-success.png](../../design/roleplay-states/xingye/moments/inferred/xy-28-success.png)、上传失败 [xy-29-upload-failed.png](../../design/roleplay-states/xingye/moments/inferred/xy-29-upload-failed.png)、需先邀请 [xy-30-need-invite.png](../../design/roleplay-states/xingye/moments/inferred/xy-30-need-invite.png)、用户阅读 [xy-31-feed.png](../../design/roleplay-states/xingye/moments/inferred/xy-31-feed.png)、点赞后 [xy-32-like.png](../../design/roleplay-states/xingye/moments/inferred/xy-32-like.png)、已评论 [xy-33-comment.png](../../design/roleplay-states/xingye/moments/inferred/xy-33-comment.png)、角色回复 [xy-34-reply.png](../../design/roleplay-states/xingye/moments/inferred/xy-34-reply.png)、回复额度用尽 [xy-37-quota.png](../../design/roleplay-states/xingye/moments/inferred/xy-37-quota.png)、余额不足 [xy-38-no-diamond.png](../../design/roleplay-states/xingye/moments/inferred/xy-38-no-diamond.png)、部分角色未回复 [xy-39-partial.png](../../design/roleplay-states/xingye/moments/inferred/xy-39-partial.png)、同步中断 [xy-40-sync.png](../../design/roleplay-states/xingye/moments/inferred/xy-40-sync.png)、有新动态提示 [xy-41-refresh.png](../../design/roleplay-states/xingye/moments/inferred/xy-41-refresh.png)。

#### 16-community-post-comments · 社区动态发布与评论区治理

- **对比板（代码还原 PNG）**：![](ui-renders/boards/16-community-post-comments-states.png)
- **APK 来源**：`npc_post_create_fragment.xml`、`npc_post_detail_fragment.xml`、`npc_comment_list_fragment.xml`、`npc_comment_setting_dialog.xml`
- **代码与逻辑依据**：发帖页 `articleView` 与 `selectedNpcAvatarsLyt` 初始 `gone`，顶部与底部各设发布位（底部 60dp + 44dp `#FFD980` 按钮）；评论治理支持置顶、删评、禁言单用户、隐藏关系等级与关闭全区 5 项独立开关（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 发动态图文与关联角色编辑态 | [s16-01-post-create.png](ui-renders/screens/s16-01-post-create.png) | 社区发动态并关联智能体 | 顶底双发布位；滚动区含话题条、15sp 正文、3 列媒体网格、48dp 关联智能体行（头像组显出） | 提交机审后写入主页与社区流 |
| 02 动态详情与 `@智能体` 评论态 | [s16-02-post-detail-comments.png](ui-renders/screens/s16-02-post-detail-comments.png) | 打开社区动态详情浏览评论 | 正文下挂可跳转关联角色卡；评论含置顶标、关系等级标与二级回复，底部支持 `@提及智能体` | 发评、点赞、回复或跳角色聊天 |
| 03 作者评论区治理与关闭态 | [s16-03-comment-moderation.png](ui-renders/screens/s16-03-comment-moderation.png) | 创作者长按评论或开评论设置 | 弹层独立呈置顶、删评、禁言单用户、隐藏关系等级、关闭评论区 5 开关 | 立即生效治理策略并可随时恢复 |
| 04 动态审核中/私密/违规申诉态 | [s16-04-post-audit-takedown.png](ui-renders/screens/s16-04-post-audit-takedown.png) | 发帖后进入审核、转私密或违规下架 | 顶部横幅区分三类治理状态，明示删除分享动态不误删原素材库图片 | 进 `/appeal` 申诉或修改重提 |

---

### D07 · 聊天扩展实验室

#### 17-npc-phone · TA 的手机（角色生活模拟桌面与子应用）

- **对比板（代码还原 PNG）**：![](ui-renders/boards/17-npc-phone-states.png)
- **APK 来源**：`index-Br8e1h8T.js`、`index-B9sAurlF.css`、`product-config.json`（`chat_lab_extensions`）
- **代码与逻辑依据**：CSS 使用 `--npc-bottom-color` / `--npc-mask-color` 随角色动态着色配磨砂底栏；包内说明列出 15 类子应用与轮次节奏（心率 20–50 轮、绘画/鱼缸/告白 20 轮、花园 50–100 轮，E2；实际服务端概率 E3）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 模拟手机桌面总览态 | [s17-01-phone-desktop.png](ui-renders/screens/s17-01-phone-desktop.png) | 从实验室进入「TA 的手机」 | 角色动态色调壁纸 + 时间/心率/倒数日组件 + 4 列应用图标网格（日记/相册/短信/联系人/语音/浏览/档案/花园/绘画/鱼缸），带红点更新 | 点任一图标进入对应角色生活子应用 |
| 02 角色日记与剧情相册查看态 | [s17-02-phone-diary-album.png](ui-renders/screens/s17-02-phone-diary-album.png) | 打开日记与相册子应用 | 信纸卡片呈第一人称私密日记，下接剧情照片九宫格，支持一键回跳原对话 | 回跳对应聊天轮次或收藏保存 |
| 03 模拟短信、浏览记录与隐藏档案 | [s17-03-phone-sms-browser.png](ui-renders/screens/s17-03-phone-sms-browser.png) | 查看短信、搜索记录与隐藏档案 | 多标签视图切换：与 NPC 的模拟短信、搜索关键词与关系备注、已解锁隐藏档案条目 | 继续浏览或带着梗回到单聊提及 |
| 04 轮次未达标与手动生成等待态 | [s17-04-phone-locked-rounds.png](ui-renders/screens/s17-04-phone-locked-rounds.png) | 对话轮次未满触发阈值，或点手动更新 | 展示模块轮次进度条（绘画/鱼缸 14/20、花园 38/50）与体验卡手动触发加载反馈 | 继续聊天攒轮次，或立即消耗体验卡生成 |

#### 18-secret-dressup-moment · 秘密空间、穿搭与角色时刻

- **对比板（代码还原 PNG）**：![](ui-renders/boards/18-secret-dressup-moment-states.png)
- **APK 来源**：`index-DYkj4NGX.js`、`ugc_native_moment_fragment.xml`、`useRemakeMomentNavigation-CUU_TxRr.js`
- **代码与逻辑依据**：秘密空间 `/instruction` 支持自动生成开关（无新对话不触发）与次卡；穿搭 `/dressup/outfit` 将基础形象、部件与拆解结果解耦，含耐久度；时刻同款跳转携带角色与任务 ID 以便生成后回跳；原生时刻旋转手势层默认 `gone`（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 秘密空间指令模板与自定义态 | [s18-01-secret-space.png](ui-renders/screens/s18-01-secret-space.png) | 从实验室进入秘密空间 | 顶栏角色与自动生成开关；中部官方模板卡 + 自定义输入；底栏次卡余量、广告解锁与执行历史 | 生成结果存入历史或直接插入聊天 |
| 02 穿搭部件组合与拆解态 | [s18-02-dressup-studio.png](ui-renders/screens/s18-02-dressup-studio.png) | 进入「穿搭」换装与部件管理 | 上半屏大画幅预览 + 耐久度标 +「设为聊天背景」；下半屏部件托盘（上衣/外袍/配饰/拆解件）与任务历史 | 提交穿搭生成、应用形象或设背景 |
| 03 时刻视频生成与同款制作态 | [s18-03-moment-video-gen.png](ui-renders/screens/s18-03-moment-video-gen.png) | 进入时刻选模板或点「拍同款」 | 顶呈角色与同款来源标；中呈模板预览、计费明细与排队条，明示「审核不通过自动返还次数/星钻」 | 完成后跳回作品页设为当前时刻 |
| 04 原生场景时刻与旋转手势引导态 | [s18-04-native-moment-rotate.png](ui-renders/screens/s18-04-native-moment-rotate.png) | 打开 `ugc_native_moment_fragment` 首次触发旋转引导 | 全屏场景预览上叠关闭与角色名，默认 `gone` 的旋转手势引导层显现，底留独立设为当前时刻与删除栏 | 完成引导后自由交互或删除（不可恢复） |

---

### D08 · 星野市与 Xclaw 空间

#### 19-txworld-city · 星野市主城、今日动态与居民群聊

- **对比板（代码还原 PNG）**：![](ui-renders/boards/19-txworld-city-states.png)
- **APK 来源**：`chat_tx_world_root_fragment.xml`、`chat_tx_world_city_fragment.xml`、`chat_tx_world_directory_fragment.xml`、`chat_tx_world_group_chat_fragment.xml`、`index-CRMaRs-E.js`、`index-Cgu8PziM.css`
- **代码与逻辑依据**：新用户默认进入 `today`，初始化等待 1500ms；城市群聊上限 8 位居民，成员变更下轮生效；明确解耦「城市居民」「群聊成员」「朋友圈关系」三层边界（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 新用户城市引导与今日首页 | [s19-01-txworld-intro-today.png](ui-renders/screens/s19-01-txworld-intro-today.png) | 新用户首次进入星野市 `today` | `#07101F` 夜色 + 右上暖金星光渐变；呈「星野市 · 今天」「今天的小热闹」与邀熟悉角色入驻引导卡 | 邀请历史聊过角色带记忆入住城市 |
| 02 城里居民名册与群聊目录态 | [s19-02-txworld-directory.png](ui-renders/screens/s19-02-txworld-directory.png) | 切至「名册」查看居民与城市群聊 | 分节排布居民名册与群聊；`#111C2B` 卡片带 `#223247` 描边，挂朋友圈订阅标与快捷私聊/拉群键 | 进入单聊、城市群聊或建新群 |
| 03 星野市居民群聊与灵感面板态 | [s19-03-txworld-group-chat.png](ui-renders/screens/s19-03-txworld-group-chat.png) | 进入城市群聊并开灵感面板 | 56dp 暖金渐变顶栏 + 头像栈；居民专属气泡色 + `txWorldGroupBillingStatus` 权益条 + 底部 `@` 与 260dp 深蓝灵感面板 | 最多 8 居民互动，同步处理游标/空响应异常 |
| 04 居民档案与关系解耦规则态 | [s19-04-txworld-resident-rules.png](ui-renders/screens/s19-04-txworld-resident-rules.png) | 打开居民档案或移出群聊/城市确认 | 明示三层独立边界：移出群聊不失居民身份，解散群不逐出城市，移出城市将影响朋友圈且订阅期内受保护 | 安全执行移出或取消操作 |

#### 20-xclaw-agent-space · Xclaw 独立智能体空间

- **对比板（代码还原 PNG）**：![](ui-renders/boards/20-xclaw-agent-space-states.png)
- **APK 来源**：`clawActions-sIKObFrJ.js`、`useClawNewUser-BCAV5H-c.js`、`ClawContext-DauL_zyn.js`、`product-config.json`（`claw_platforms`）
- **代码与逻辑依据**：`clawActions-sIKObFrJ.js` 严格定义空间周期 `created / running / paused` 与回复态 `idle / waiting / streaming / error`；接入渠道含 `qqbot` / `weixin`；产品明示独立存档隔离，后续对话不污染原角色（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 初始化与记忆导入向导态 | [s20-01-xclaw-init-wizard.png](ui-renders/screens/s20-01-xclaw-init-wizard.png) | 从 `/claw-create` 新建独立空间 | 3 步向导：选已有角色 → 导入记忆与专属设定 → 隔离须知（后续对话不影响原角色） | 创建空间并进入运行态 |
| 02 运行态对话、技能与渠道面板 | [s20-02-xclaw-running-skills.png](ui-renders/screens/s20-02-xclaw-running-skills.png) | 空间 `running`，正运行定时任务与技能 | 顶栏「运行中」绿点；消息内嵌技能执行卡与流式片段；上方常驻心跳频率与 QQBot/微信接入入口 | 正常对话、调心跳频次或绑外部渠道 |
| 03 空间冻结与暂停运行态 | [s20-03-xclaw-paused-frozen.png](ui-renders/screens/s20-03-xclaw-paused-frozen.png) | 手动暂停或额度耗尽触发冻结（`paused`） | 顶栏切琥珀「已冻结」；全宽暂停条说明定时任务与主动消息全停，底栏替换为「一键恢复运行」主按钮 | 补额度或点恢复重新激活任务 |
| 04 删除空间警示与生成错误态 | [s20-04-xclaw-delete-error.png](ui-renders/screens/s20-04-xclaw-delete-error.png) | 技能执行报错（`error`）或点彻底删除空间 | 上呈可重试错误气泡；下呈强警示删空间弹窗，明示会清除对话、已装技能与主动策略（不同于删会话） | 点重试恢复或永久销毁空间 |

---

### D09 · 智能体主页、星念与 UGC 创作

#### 21-npc-profile-versions · 智能体主页与多版本设定（星之印）

- **对比板（代码还原 PNG）**：![](ui-renders/boards/21-npc-profile-versions-states.png)
- **APK 来源**：`npc_detail_page_activity.xml`、`npc_detail_info_fragment.xml`、`npc_personality_consumer_copy_slot_list_fragment.xml`
- **代码与逻辑依据**：54 节点叠放立绘、模糊层与顶遮罩；`avatar_change_hint`、`reset_background_hint` 与青少年模式分组默认 `gone`；角色本体与具体设定版本分离，星之印支持保留特定版本使用权（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 智能体主页常规浏览态 | [s21-01-npc-profile-browse.png](ui-renders/screens/s21-01-npc-profile-browse.png) | 点头像或推荐流详情进入主页 | 全屏立绘 + 模糊层 + 顶部关闭/分享/更多；信息区含名称/编号/作者/连接数，Tab 切剧情/星念/FM/动态，底栏「开始聊天」 | 开始聊天、关注订阅或查看衍生作品 |
| 02 多版本设定与「星之印」刻印态 | [s21-02-npc-persona-versions.png](ui-renders/screens/s21-02-npc-persona-versions.png) | 点「设定版本」查看多套人设 | 底部面板并列默认主线与多套星之印版本，标明已刻印资格及切换是否要求新开存档 | 刻印或切换设定版本（触发存档校验） |
| 03 作者编辑视角 | [s21-03-npc-author-controls.png](ui-renders/screens/s21-03-npc-author-controls.png) | 创作者本人查看自建角色主页 | 默认 `gone` 的换头像提示、重置背景提示及快捷创作入口（新建剧情/FM/动态）全部展开 | 调展示构图、管理版本或发布关联内容 |
| 04 形象违规下架与青少年限制态 | [s21-04-npc-violation-teenager.png](ui-renders/screens/s21-04-npc-violation-teenager.png) | 角色形象违规或未成年模式访问受限 | 立绘叠暗色违规警示与 `npc_figure_status` 标牌；底部替换为重生成/申诉或青少年受限分组 | 创作者申诉重生成，普通访客退回上页 |

#### 22-star-card-gacha-detail · 星念抽卡开卡与详情交易三态

- **对比板（代码还原 PNG）**：![](ui-renders/boards/22-star-card-gacha-detail-states.png)
- **APK 来源**：`card_open_fragment.xml`、`card_detail_activity.xml`、`market_center_fragment.xml`
- **代码与逻辑依据**：`store.open.chat.b:445-471` 独立调节遮罩、翻页、背景透明度；`card_detail_activity` 含三版操作栏（初始均 `gone`），按持有/出售/他人态互斥展示；出售中星念禁用背景与部分重写功能（E2）。实际抽卡概率与保底属服务端黑箱（E3）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 星念许愿池与定向抽取态 | [s22-01-gacha-pool-target.png](ui-renders/screens/s22-01-gacha-pool-target.png) | 进入卡池选择定向卡与抽取方式 | 顶呈星钻与抽取记录；中呈卡面轮播 + 可换定向心愿标；底并列免费抽、60 钻抽、看广告领机会 | 发起抽取进入开卡揭晓流程 |
| 02 开卡动效分层与翻面揭晓态 | [s22-02-card-open-reveal.png](ui-renders/screens/s22-02-card-open-reveal.png) | 触发抽取进 `card_open_fragment` | 跳过键与卡区分离；`cardLyt` 由 `invisible` 显出，静态/动画图、星芒遮罩、翻面结果与底栏「详情/动态化/确认」分层 | 入库收藏、看详情或触发动态化 |
| 03 星念详情：持有态操作栏 | [s22-03-card-detail-owned.png](ui-renders/screens/s22-03-card-detail-owned.png) | 查看本人未上架星念 | 支持翻面看背面故事与编号；仅激活持有态操作栏（设聊天背景/装入重说槽/定价上架），另两版保持 `gone` | 应用至聊天或上架二级市场 |
| 04 星念交易市场与出售中限制态 | [s22-04-card-market-listed.png](ui-renders/screens/s22-04-card-market-listed.png) | 本人已标价出售，或浏览他人市场卡 | 切换市场/出售态操作栏：标明出售期间暂不可设背景或用于重写，需停售恢复；他人卡呈售价与「立即购买」 | 停止出售恢复使用，或支付购买转移归属 |

#### 23-ugc-create-figure · UGC 创作中心、形象生成与确认

- **对比板（代码还原 PNG）**：![](ui-renders/boards/23-ugc-create-figure-states.png)
- **APK 来源**：`ugc_creation_center_fragment_v2.xml`、`ugc_create_figure_fragment_v4.xml`、`ugc_figure_confirm_fragment_v4.xml`、`ugc_lora_create_loading_fragment.xml`
- **代码与逻辑依据**：表单字段限额：名称 18、公开简介 2000、内部设定 4000、形象描述 3000、开场白 500、示例对话 500、标签 4–14；明确分离对外展示简介与决定回复的内部设定；图片生成模拟等待参数 17s、卡片 27s（E2，非真实服务端耗时 E3）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 创作中心底部聚合入口面板 | [s23-01-ugc-center-sheet.png](ui-renders/screens/s23-01-ugc-center-sheet.png) | 点底部导航金色「+」呼出 | 圆角面板顶显 `ugcDraft` 草稿箱与关闭键；聚合智能体、群聊、剧情、作者星念、声音复刻、视频、动态背景 7 入口 | 进入对应创作流或打开草稿继续编 |
| 02 角色表单：简介与设定分离 + AI 覆盖提示 | [s23-02-ugc-persona-form.png](ui-renders/screens/s23-02-ugc-persona-form.png) | 填写角色卡或点 AI 辅助填充 | 清晰拆栏「公开简介（≤2000，仅展示）」与「内部核心设定（≤4000，决定回复）」；AI 填充已填项时弹覆盖确认 | 存草稿、进形象生成或提交审核发布 |
| 03 形象生成配置与 LoRA 训练等待态 | [s23-03-ugc-figure-gen-loading.png](ui-renders/screens/s23-03-ugc-figure-gen-loading.png) | 选 6 大画风生图，或传多图训练 LoRA | 顶部 6 画风标签 + 提示词与参考图；底部叠 LoRA 专属等待卡（排队进度 + 不可撤销提交提示） | 生成完成跳转形象确认页 |
| 04 形象确认页：面部裁剪与违规分支 | [s23-04-ugc-figure-confirm.png](ui-renders/screens/s23-04-ugc-figure-confirm.png) | 形象生成后进入确认（`v4`） | 主图带 AI 标记与水印，右侧独立「智能体面部」裁剪卡；常态呈重生成+确认双键，违规时仅显单独重生成键 | 确认入库绑定角色，或重生成替换 |

#### 24-ugc-voice-video-materials · 声音复刻、视频生成与草稿素材库

- **对比板（代码还原 PNG）**：![](ui-renders/boards/24-ugc-voice-video-materials-states.png)
- **APK 来源**：`ugc_new_voice_synthesis_fragment.xml`、`ugc_recording_dialog_fragment.xml`、`ugc/UG_GEN_VIDEO_PAGE`、`ugc/MATERIALS`、`ugc_draft_box_fragment.xml`
- **代码与逻辑依据**：录音复刻要求安静环境 10–60s 且独立分离声纹授权勾选；RN 视频页将「生成成功」「审核状态」「配置到角色」拆为三步；RN 素材库 `MATERIALS` 与 `MATERIALS_UNEDITABLE` 共用组件按权限决定编辑删除，删除原素材会连带删关联动态（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 声音合成与多音色混音态 | [s24-01-voice-synthesis.png](ui-renders/screens/s24-01-voice-synthesis.png) | 进入音色创作按比例混音调情绪 | 上方音色描述与混音比例滑条，下方标签声音库与试听波纹，底栏确认键独立于滚动区 | 保存定制音色并绑定角色（替换不可撤销） |
| 02 声音复刻录音授权弹窗态 | [s24-02-voice-record-auth.png](ui-renders/screens/s24-02-voice-record-auth.png) | 点声音复刻打开录制引导 | 遮罩面板依次列示范稿、10–60s 进度、按住/松手麦克风区与独立「声纹授权勾选区」 | 达标上传训练音色，未勾选禁提交 |
| 03 视频生成成功 vs 审核状态分离态 | [s24-03-video-gen-audit.png](ui-renders/screens/s24-03-video-gen-audit.png) | RN 页查看视频任务与审核回执 | 全屏预览叠顶底控件，明确拆标「生成已完成」与「审核中/驳回返星钻」，未手动配置不覆角色主页 | 审过可发布或配置到角色展示 |
| 04 素材库可编辑 vs 只读与草稿箱 | [s24-04-materials-drafts.png](ui-renders/screens/s24-04-materials-drafts.png) | 打开 RN 素材库或草稿箱 | `#121214` 底 + 16dp 边距；上呈草稿数与会员扩容说明；下呈 3 列素材网格，多选删除带「同步删关联动态」强警示 | 续编草稿、选用素材或确认清理 |

---

### D10 · 成长、会员、主页与治理

#### 25-level-daily-checkin · 关系等级任务与每日签到面板

- **对比板（代码还原 PNG）**：![](ui-renders/boards/25-level-daily-checkin-states.png)
- **APK 来源**：`level_detail_item_task.xml`、`index-xo5Af77T.js`、`index-CS8Wu5z9.css`
- **代码与逻辑依据**：关系等级任务右侧动作位由 `Barrier` 对齐并拆分未完成/可领/已领；每日签到 CSS 实提 `#161823` 底、青绿渐变 Gilroy 数字与 64px 任务行，独立路由 `/daily-checkin/double-popup` 承接双倍激励，骨架保留按钮槽高度防抖（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 关系等级成长与任务三态 | [s25-01-level-tasks.png](ui-renders/screens/s25-01-level-tasks.png) | 从聊天星缘胶囊进入成长详情 | 顶呈 PAG 升级头图与进度条；任务列表右对齐区分「去完成」「可领取（金亮）」「已领取（灰态）」 | 领取等级权益或跳任务场景 |
| 02 每日签到面板常规态 | [s25-02-daily-checkin-normal.png](ui-renders/screens/s25-02-daily-checkin-normal.png) | 打开 H5 `/daily-checkin` | `#161823` 底布 + 7 日签到格 + 64px 任务行（`#3E372B` 邀请 / `#36394F` 视频）+ 青绿渐变数字高光 | 点击签到领钻，成功后触双倍弹窗 |
| 03 签到双倍激励弹窗态 | [s25-03-checkin-double-popup.png](ui-renders/screens/s25-03-checkin-double-popup.png) | 签到成功拉起 `/daily-checkin/double-popup` | 居中弹窗呈已领 `+10 钻`，主按钮「看视频立即翻倍至 +20 钻」配弱化「直接收下」 | 播激励视频翻倍入账，或直接关闭 |
| 04 签到骨架占位与加载异常态 | [s25-04-checkin-skeleton-error.png](ui-renders/screens/s25-04-checkin-skeleton-error.png) | 首次加载中或接口异常 | 上半骨架保留标题与按钮高度防跳动；下半异常态切错误图、说明与「重新加载」键 | 点重载恢复面板，不锁死页面 |

#### 26-vip-wallet-payment · 会员中心、星钻钱包与支付选择

- **对比板（代码还原 PNG）**：![](ui-renders/boards/26-vip-wallet-payment-states.png)
- **APK 来源**：`vip_detail_fragment_v3.xml`、`wallet_fragment.xml`、`payment_chooser_fragment.xml`
- **代码与逻辑依据**：会员页 `#08010F` 底色，非会员头 `not_vip_header_layout_0` 与会员头 `vip_header_layout_0` 初始均 `gone` 互斥激活，权益正文复用（E2）。具体套餐售价、首充加赠比例与支付通道以线上服务端为准（E3）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 非会员开通态 | [s26-01-vip-non-member.png](ui-renders/screens/s26-01-vip-non-member.png) | 非会员进入 `vip_detail_fragment_v3` | `#08010F` 深紫底 + 顶部星月/星辰卡胶囊 Tab；激活非会员头（26sp 渐变标题 + 套餐卡 + 权益矩阵 + 续费协议） | 选中套餐拉起支付选择弹层 |
| 02 已开通会员管理与权益余量态 | [s26-02-vip-active-member.png](ui-renders/screens/s26-02-vip-active-member.png) | 有效会员访问会员中心 | 切至会员头（49dp 头像 + 20sp 昵称 + 到期日 + 徽标）；正文复用并新增当月额度进度与续费管理 | 查看余额、续费或取消自动续订 |
| 03 星钻钱包与充值档位态 | [s26-03-wallet-diamonds.png](ui-renders/screens/s26-03-wallet-diamonds.png) | 打开钱包页 `wallet_fragment` | 顶呈星钻余额大字与临期提醒；中呈 2 列充值档位（首充加赠标）；右上保留交易明细 | 选档拉起支付或查历史流水 |
| 04 支付渠道选择与安全确认态 | [s26-04-payment-chooser.png](ui-renders/screens/s26-04-payment-chooser.png) | 提交订单呼出 `payment_chooser_fragment` | 底部确认单含商品明细、实付额、微信/支付宝单选与未成年人消费限制说明 | 调起三方支付，回执后刷新权益 |

#### 27-user-profile-backpack · 个人主页、资料编辑与背包装扮

- **对比板（代码还原 PNG）**：![](ui-renders/boards/27-user-profile-backpack-states.png)
- **APK 来源**：`user_profile_fragment.xml`、`user_edit_profile_fragment.xml`、`user_assets_fragment.xml`、`/user/backpack`
- **代码与逻辑依据**：`user_profile_fragment` 含 69 节点、21 处初始 `gone`，分别控制纯色/静图/PAG 动态背景、压暗/模糊、邀请与背包入口；编辑资料明确「全局人设不覆盖已单独修改的角色专属设定」，昵称限 18、关于我限 2000（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 本人主页展开态 | [s27-01-profile-expanded.png](ui-renders/screens/s27-01-profile-expanded.png) | 点击底部「我的」Tab | 可折叠多背景头图 + 顶栏受控邀请/背包/设置键；中呈统计与智能体/动态/星念/橱窗/收藏多 Tab | 编辑资料、换装扮或管理作品 |
| 02 主页折叠顶栏与访客/拉黑态 | [s27-02-profile-collapsed-visitor.png](ui-renders/screens/s27-02-profile-collapsed-visitor.png) | 上滑折叠，或访问他人/被拉黑主页 | 顶栏折叠为迷你头像昵称与关注键；下对照访客「订阅作者」入口与被拉黑后资料/作品全隐藏空态 | 关注订阅或退出受限主页 |
| 03 个人资料与全局对话人设编辑 | [s27-03-edit-profile-sheet.png](ui-renders/screens/s27-03-edit-profile-sheet.png) | 点编辑资料呼出底部面板 | 编辑头像、昵称（≤18）、性别与全局「关于我」（≤2000），附「同步不覆盖专属设定」开关说明 | 保存并按规则同步至未定制会话 |
| 04 背包装扮预览与穿戴/锁定态 | [s27-04-backpack-cosmetics.png](ui-renders/screens/s27-04-backpack-cosmetics.png) | 进入 H5 `/user/backpack` | 顶部实时资料预览卡；下方分类（头像框/背景/气泡/称号）分标「穿戴中」「已拥有」「未解锁锁定」 | 穿戴卸下装扮，或跳获取路径 |

#### 28-notice-setting-governance · 通知中心、青少年密码与举报申诉

- **对比板（代码还原 PNG）**：![](ui-renders/boards/28-notice-setting-governance-states.png)
- **APK 来源**：`notice_fragment.xml`、`notice/SUBSCRIBE_NOTICE`、`setting_fragment.xml`、`setting_teenager_open_password_fragment.xml`、`/report`、`/appeal`
- **代码与逻辑依据**：RN `notice.bundle` 实现 `#1C1D20` 深底订阅流、展开/收起全部与取消订阅确认；未成年模式设开启/二次确认/关闭/找回 4 套独立布局；`/report` 与 `/appeal` 复用图片证据模块但独立流转状态（E2）。

| 状态 | 独立单态 PNG（代码还原） | 触发条件 | 布局、视觉与交互变化 | 操作结果与下一状态 |
| --- | --- | --- | --- | --- |
| 01 通知中心分类与订阅通知态 | [s28-01-notice-center.png](ui-renders/screens/s28-01-notice-center.png) | 从消息页进入通知中心 | 顶呈 4 分类（评论/点赞/交易/审核生成）；下呈 `#1C1D20` 订阅列表，支持展开/收起全部与退订二次确认 | 点击条目直达对应作品、订单或生成结果 |
| 02 未成年模式密码设置态 | [s28-02-teenager-password.png](ui-renders/screens/s28-02-teenager-password.png) | 通用设置中开启未成年保护 | 标题「未成年模式」+「设置密码」说明 + 4 位独立密码格 + 底部监护人绑定入口 | 二次确认密码后立即启用全年龄与功能限制 |
| 03 内容举报原因与图片证据态 | [s28-03-report-form.png](ui-renders/screens/s28-03-report-form.png) | 从角色/评论/群聊/星念点举报进 `/report` | 按对象动态拉取原因勾选列表；下挂图片证据模块（添加/删除/计数 `2/4`），区分提交中、成功、失败 | 提交受理回执，处理结果进通知中心 |
| 04 创作者申诉与进度查询态 | [s28-04-creator-appeal-status.png](ui-renders/screens/s28-04-creator-appeal-status.png) | 创作者查看受限原因并进 `/appeal` | 展示违规依据、申诉原因单选、复用图片证据区，底部独立呈「受理中 → 人工复核 → 恢复展示」进度轴 | 提交申诉或跟踪审核结论 |

---

## 四、覆盖边界与未实机验证清单

1. **未逐一单独出图的长尾资产**：全包 2,028 份 XML 中包含大量第三方广告与基础库布局（`ksad`、`sdm`、`anythink`、`mtrl`、`abc`、`exo`、`media3`）及公共列表行；209 条 H5 路由包含已结束的节日活动页（春节/端午/七夕/国庆/三周年等）。本规范聚焦 **10 大常驻功能域的 29 组核心界面、116 个业务状态**，不把原始 XML 文件数或 811 条业务路径片段混算为页面数。
2. **明确预置关闭的条件功能（不可默认线上全量开放）**：`app_settings.json` 中普通群聊自动回复（`0`）、新式混合聊天入口（`false`）、本地聊天页（`false`）、新版聊天 V2（`0`）、星念分支（`false`）、智能体领养（`0`）、UGC 挑战模式（`false`）、UGC 预览（`false`）、流式语音播放（`0`）均为关闭态。
3. **首轮审计复核记录（对齐 [04-coverage-audit.md](../../design/roleplay-comparison/04-coverage-audit.md)）**：
   - 历史 `ui-renders/manifest.json` 中 07、08、17、20 组引用的 `product-config.json` 系拆包提取文件（位于 `references/xingye-2.65.213/unpacked/design-tokens/product-config.json`，源自 APK 内 `assets/app_settings.json`），并非 APK 原始同名文件；
   - 116 张历史单态图中存在 24 张将相邻子态合并呈现（如 `s15b-01` 合并首次空态与加载、`s15b-04` 合并菜单与降级），设计师本轮已通过 `design/roleplay-states/xingye/moments/` 41 张纯单态图拆分补齐朋友圈分支；
   - 03 号功能拆解的 68 个专题中，尚有 18 个专题未设独立主对比板（如回复质量反馈、FM 朗读、星途札记、星守望等，部分在相关组局部呈现）。
4. **未通过真机确认的运行项（E3）**：
   - 真机实拍像素、不同屏幕密度下的软键盘顶起时序、PAG/Lottie 实机帧率与手势跟手度；
   - 服务端动态下发的 A/B 实验分组、远程热更新 RN/H5 页面与实时运营开关；
   - 真实账号下的星钻售价、回溯天数（3 天 vs 30 天）、消息漫游天数（30/120/180 天）、抽卡概率与保底规则；
   - JADX 静态反编译报告的 594 条代码解析错误所涉分支。
