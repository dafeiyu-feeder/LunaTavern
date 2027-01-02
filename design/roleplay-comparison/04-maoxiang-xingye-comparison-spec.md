# 猫箱 2.39.0 vs 星野 2.65.213 全界面与功能链路双产品对照规范

- **规范编号**：`04`（同序号中文简版见 [04-猫箱与星野双产品对照.md](04-猫箱与星野双产品对照.md)）
- **关联单品详/简版与审计证据**：
  - 猫箱 2.39.0：[04-maoxiang-ui-states-spec.md](../../references/parallel-odyssey-2.39.0/04-maoxiang-ui-states-spec.md) · [04-猫箱全界面逐状态拆解.md](../../references/parallel-odyssey-2.39.0/04-猫箱全界面逐状态拆解.md) · [maoxiang-code-trace-spec.md](code-evidence/maoxiang-code-trace-spec.md) · [maoxiang-routes-and-activities.json](code-evidence/maoxiang-routes-and-activities.json)
  - 星野 2.65.213：[04-xingye-ui-states-spec.md](../../references/xingye-2.65.213/04-xingye-ui-states-spec.md) · [04-星野全界面逐状态拆解.md](../../references/xingye-2.65.213/04-星野全界面逐状态拆解.md) · [xingye-code-trace-spec.md](code-evidence/xingye-code-trace-spec.md) · [xingye-routes-and-activities.json](code-evidence/xingye-routes-and-activities.json)
  - 覆盖审计与状态总表：[04-coverage-audit.md](04-coverage-audit.md) · [15-modules-state-inventory.json](code-evidence/15-modules-state-inventory.json)
- **交付口径声明（严禁混同实机与静态还原）**：
  - 本文不链接任何 `.html` 静态图册，所有视觉对照均直接指向已落盘 PNG 原图。
  - **两款应用实机截图均为 `0` 张**；全部 PNG 严格分为 `reconstructed`（代码/XML/H5 脚本还原）、`native`（原生 XML 结构参考）与 `inferred`（依据包内文案与 RPC 逻辑推测）三类。

---

## 一、双产品资产规模、架构与证据盘点总表

| 核查维度 | 猫箱 2.39.0（`com.parallel.odyssey`） | 星野 2.65.213（`com.xingye.app`） | 架构对比结论 |
| --- | --- | --- | --- |
| APK 体积与 SDK | 209.0 MB（`minSdk=26 / targetSdk=34`） | 166.6 MB（`minSdk=26 / targetSdk=36`） | 两者均为超大型商业客户端，LunaTavern 单栈约 30 MB 保持轻盈优势 |
| DEX 与一方类 | 33 DEX / 310,515 总类（一方 62,366 类） | 38 DEX / 107,718 总类（一方 12,188 类） | 猫箱夹带大量抖音/电商/直播共享底座，拆包已过滤 |
| 渲染引擎栈 | 五引擎（Native + Compose + Lynx + RelaxUI + Gecko）+ 20 MB 端侧 Pitaya Python | 四引擎（Native + Compose + 6 RN bundle + 离线 H5 `xingye_h5_next`） | 两家均用动态容器承接运营与扩展页：猫箱朋友圈走 Lynx，星野朋友圈走离线 H5 |
| 路由与接口规模 | 87 一方 Activity（25 无直接 XML）、96 条 `parallel://`、802 Story API RPC、15 朋友圈 RPC | 168 一方 Activity、62 原生子路由、18 唯一 RN 屏、208 H5 路由、7 实验室入口 | 猫箱靠强类型 Protobuf/RPC，星野靠 REST + RN/H5 模块化路由 |
| 存储与 IM 底座 | Room + Keva + Cronet + SSE/WebSocket + 插件化 `ChatEngine` | RocksDB + SQLCipher + MMKV + 环信 IM + `im.sdk_v2` | 猫箱强调流式状态机与滚动空闲门控，星野强调 RocksDB 本地吞吐与动效队列 |
| 本轮独立 PNG 资产 | **916 张**（朋友圈 47 [4 还原+43 推测] + 流程 25 [16 还原+9 推测] + 原生结构 844） | **1,913 张**（核心 29 组 116 单态 + 29 拼板；新增朋友圈 41 [27 还原+14 推测] + 原生结构 1,756） | 均已按还原/推测分目录隔离，零 HTML 图册交付 |
| 核心产品主线 | **作品版本 + 游玩进度 + 剧情衍生**（`storyId / versionId / playId / planId`） | **智能体本体 + 设定版本 + 平行存档 + 关系生态**（`NPC / 星之印 / ChatSlot / TxWorld`） | 猫箱偏“入戏看剧与衍生内容”，星野偏“长期养成与社交沙盒” |

---

## 二、15 大业务模块逐项对照矩阵

| 模块 | 猫箱 2.39.0 实现与状态特征 | 星野 2.65.213 实现与状态特征 | 代表 PNG 对照 | 对 LunaTavern 的工程建议 |
| --- | --- | --- | --- | --- |
| 1. 启动与登录 | 100dp 启动动画 + 隐私宿主；手机号/验证码 12 态代码还原；性别与兴趣 52dp 确认键吸底 | 地区版本/隐私/未成年分支；手机页 36 节点互斥分组（号码/验证码/密码/邀请码）；冷启动性别≤3、题材≤5、6 大画风 | 猫箱 [mx-flow-login-04.png](../roleplay-states/maoxiang/flows/reconstructed/mx-flow-login-04.png) · 星野 [s01-02-sms-countdown.png](../../references/xingye-2.65.213/ui-renders/screens/s01-02-sms-countdown.png) | 本地客户端免登录墙；首次使用先看角色与开场白，发消息前再引导配置模型 Key |
| 2. 首页与发现 | 全屏竖刷卡片流 + 活动展开收起浮标 + 细分原因负反馈；搜索 5 分类与关联作品创作者受限态 | 全屏推荐 + 双列瀑布流（`TopCropImageView` 顶对齐防切头）+ 120fps 右滑引导；搜索 6 类 Tab 与独立重试区（不吞 Tab） | 猫箱 [search-main-fragment-00.png](../roleplay-states/maoxiang/native/search-main-fragment-00.png) · 星野 [s03-02-waterfall-square.png](../../references/xingye-2.65.213/ui-renders/screens/s03-02-waterfall-square.png) | 融合星野顶对齐瀑布流与猫箱全屏刷卡；搜索异常时保留顶部筛选栏，仅列表区报错重试 |
| 3. 角色主页 | 详情页作多玩法与权限总枢纽；「专属设定」无损叠加层仅自己生效 | 立绘+模糊层；公开简介（≤2000）与内部设定（≤4000）分离；多版本设定与「星之印」永久持有 | 猫箱 [botchat-layout-special-setting-stub-editable-00.png](../roleplay-states/maoxiang/native/botchat-layout-special-setting-stub-editable-00.png) · 星野 [s21-02-npc-persona-versions.png](../../references/xingye-2.65.213/ui-renders/screens/s21-02-npc-persona-versions.png) | **双收**：公开简介/隐藏设定分离（星野）+ 无损「专属设定」叠加层（猫箱），不改坏导入的 V2 原卡 |
| 4. 单聊核心 | IM ↔ AVG 500ms 纯淡入淡出同引擎 + 浅色聊天；4 段纯渐变遮罩零毛玻璃；请求超时与展示超时分离；`DialogueProperty` 消息级权限；`2dp` 竖线思考区 | 133dp 顶遮罩 + 90%→35% 柔白字阶；首段等待独立行 vs 续写原位转圈；20dp 浮动操作胶囊；回溯（保 AI 条）vs 撤回（删用户条）；阻断提醒全屏加暗 | 猫箱 [fragment-bot-game-view-03.png](../roleplay-states/maoxiang/native/fragment-bot-game-view-03.png) · 星野 [s06-03-inline-continue-loading.png](../../references/xingye-2.65.213/ui-renders/screens/s06-03-inline-continue-loading.png) | **核心必抄区**：IM/AVG 柔切 + 4 段渐变遮罩 + 首段占位/原位续写分离 + 请求/展示超时解耦 + 回溯/撤回边界预览 |
| 5. 剧情与存档 | `StartPlayRequest` 管游玩进度，作品更新可能清档；章节目标与成功条件、自由探索（永不结束）、轻剧情、互动漫剧 | 平行存档位 `ChatSlot`（PAG 星海底）+ 读档设定版本冲突三分支提醒；100 分阶段挑战（包内 `enable_ugc_challenge_mode=false`）+ 新式带数值剧本编辑器 | 猫箱 [game-item-target-chat-01.png](../roleplay-states/maoxiang/native/game-item-target-chat-01.png) · 星野 [s10-03-slot-mismatch-warning.png](../../references/xingye-2.65.213/ui-renders/screens/s10-03-slot-mismatch-warning.png) | 本地无限免费平行存档（星野）+ 读档/切版本兼容提示；进阶补章节目标与自由探索 |
| 6. 记忆系统 | 双轨：「Ta 的记忆」（称呼/资料/事件）+「Ta 的心声」（独白肖像卡可换背景）；整页空与仅事件空分离（编辑键透明度降 0.5）；防截屏 | 三层：回溯 + 画像锁定（禁自动覆盖）+ 事件固定（优先参考，取消不删）+ 记忆簿；`MemoryV2Page` 5 态轮询，查询异常与生成失败分离 | 猫箱 [mx-flow-memory-03.png](../roleplay-states/maoxiang/flows/reconstructed/mx-flow-memory-03.png) · 星野 [s11-02-memory-gen-states.png](../../references/xingye-2.65.213/ui-renders/screens/s11-02-memory-gen-states.png) | 画像锁定 + 事件固定（写入 SillyTavern 世界书）+ 整页空/局部空分级 + 查状态失败保留旧数据；**绝不抄禁截屏** |
| 7. 朋友圈 | **原生红点外壳 + Lynx 动态内页 + 15 RPC**；无角色手动编辑器，靠授权期限+自动开关触发更新；独立 47 态（4 还原+43 推测） | **离线 H5 + 实时增量推送**；`#07101F` 深夜金下划线视觉；发帖成功与角色反应 7 态解耦（含无额度沉默、大图带上下文私聊）；41 细粒度单态（27 还原+14 推测）+ 8 态对比板 | 猫箱 [mx-05-auto-on.png](../roleplay-states/maoxiang/moments/inferred/mx-05-auto-on.png) · 星野 [xy-04-generating.png](../roleplay-states/xingye/moments/reconstructed/xy-04-generating.png) | 若做轻量本地朋友圈：采用“后台摘要生成角色动态 + 看大图带上下文回私聊 + 发帖与回复异步解耦”，免期限续费与钻石墙 |
| 8. 创作中心 | 1 万余类重工坊：手动/智能/模板/AI 创作助手（`UGCAgent`）；共享角色同步修改警示；多角色互动剧情分镜与 Seedance 2.5 视频 | 底部 7 入口聚合；简介/设定分离与 AI 填充覆盖二次确认；LoRA 立绘训练等待；RN 素材库同组件按权限切可编辑/只读 | 猫箱 [ugc-common-role-form-fragment-01.png](../roleplay-states/maoxiang/native/ugc-common-role-form-fragment-01.png) · 星野 [s23-02-ugc-persona-form.png](../../references/xingye-2.65.213/ui-renders/screens/s23-02-ugc-persona-form.png) | 保持 V2 角色卡简洁表单，增加 AI 填充覆盖确认与基础/高级字段折叠 |
| 9. 陪伴玩法 | 心动指令（小剧场/日记/查手机/自定义）、手机聊天、陪伴空间（触摸待实机验）、有效轮数礼物 | 聊天实验室：TA 的手机（15 子应用+轮次进度条）、秘密空间（无新对话不自动跑）、穿搭部件拆解+耐久、时刻同款回跳 | 猫箱 [playmode/原生见 04 详版](../../references/parallel-odyssey-2.39.0/04-maoxiang-ui-states-spec.md) · 星野 [s17-01-phone-desktop.png](../../references/xingye-2.65.213/ui-renders/screens/s17-01-phone-desktop.png) | 轻量借鉴「基于聊天生成角色日记/心声卡」，不引入复杂耐久与次卡经济 |
| 10. 语音与社交 | 字节 SAMI + 11.18 MB 音效库，后台通话、推荐流预加载 TTS、跳过括号朗读；最近列表移除与按轮删消息分离；参演授权 | 声网 Agora RTC（30+ MB）含口型同步/空间音频/哄睡定时，通话中无缝切文字；多智能体群聊排序与关系；会话漫游同步与空态容器分离 | 猫箱 [fragment-bot-real-time-call-00.png](../roleplay-states/maoxiang/native/fragment-bot-real-time-call-00.png) · 星野 [s13-03-call-text-input.png](../../references/xingye-2.65.213/ui-renders/screens/s13-03-call-text-input.png) | 不接重型 RTC；用 BYOK 流式 TTS 朗读单条气泡（借鉴猫箱跳过括号配置），并引入群聊发言排序 |
| 11. 衍生内容 | 聊天转小说/手帐（跳回原文）、转广播剧（熄屏收听）、对话快照浮动多任务卡、8 阶段记忆卡、合拍、可接管扮演的分享剧情 | 多选聊天蒸馏记忆/笔记/文章/高亮视频；实体「星途札记」（建议 100–300 条）；视频生成、审核、配置到角色三态分离 | 猫箱 [layout-dialogue-snapshot-float-00.png](../roleplay-states/maoxiang/native/layout-dialogue-snapshot-float-00.png) · 星野 [s12-04-novel-reader.png](../../references/xingye-2.65.213/ui-renders/screens/s12-04-novel-reader.png) | 引入「多选消息 → 一键整理章节手账（可跳回原轮次）」与后台异步任务 ID 持久化 |
| 12. 商业化与成长 | 猫粮 + VIP/SVIP + 单角色会员 + 激励视频；锁深度思考、记忆编辑、聊天能量；生成失败单独走资源退回态 | 星钻 + 星月/星辰卡 + 多家广告聚合 + 星念抽卡二级市场 + 星守望；多套并存成长体系；每日签到 4 态含双倍激励弹窗 | 猫箱 [ui-watch-ad-for-coin-01.png](../roleplay-states/maoxiang/native/ui-watch-ad-for-coin-01.png) · 星野 [s26-01-vip-non-member.png](../../references/xingye-2.65.213/ui-renders/screens/s26-01-vip-non-member.png) | **核心反模式红线**：两家都在深度思考、记忆编辑、重说回溯上设付费墙；LunaTavern 全部本地免费是最大差异化优势 |
| 13. 个人中心与治理 | 本人/访客双头、合集、两级评论；未成年人设密/时间锁/宵禁；隐私四独立开关；审核分 5 态（作者删作品部分允旧用户续聊） | 69 节点多背景层个人主页、全局人设防覆盖开关、背包装扮；4 位未成年密码；举报与创作者申诉独立进度轴 | 猫箱 [teen-protection-activity-set-password-00.png](../roleplay-states/maoxiang/native/teen-protection-activity-set-password-00.png) · 星野 [s27-03-edit-profile-sheet.png](../../references/xingye-2.65.213/ui-renders/screens/s27-03-edit-profile-sheet.png) | 借鉴「全局用户人设不覆盖已定制角色设定」与按使用频率分组的设置页 |
| 14. 全局组件与异常 | `SendLifecycleTerminalState` 区分请求/展示超时；贴纸区分整页与单项失败；应用内推送高优先级队列 | `IChatAnimationQueueService` 防动效打架；区分整页加载失败、状态查询失败与局部操作等待 | 猫箱 [ui-common-dialog-layout-00.png](../roleplay-states/maoxiang/native/ui-common-dialog-layout-00.png) · 星野 [s25-04-checkin-skeleton-error.png](../../references/xingye-2.65.213/ui-renders/screens/s25-04-checkin-skeleton-error.png) | 统一建立「整页失败 / 局部失败 / 查询重试」三层错误反馈规范，绝不吞错误或覆写损坏数据 |
| 15. 独有功能 | 演出剧场（`PerformChatActivity`）、AI 互动漫剧投票续集、合拍、可接管扮演的对话剧情、豆包角色迁移（2026-10-15 已结束） | **星野市（TxWorld）**（居民/≤8 人群聊/朋友圈三层解耦）、**Xclaw 独立智能体空间**（隔离存档+定时心跳+QQ/微信桥接）、星念抽卡与二级交易 | 猫箱 [drama-layout-interactive-branch-video-end-00.png](../roleplay-states/maoxiang/native/drama-layout-interactive-branch-video-end-00.png) · 星野 [s19-04-txworld-resident-rules.png](../../references/xingye-2.65.213/ui-renders/screens/s19-04-txworld-resident-rules.png) | 仅汲取星野市的关系解耦思路与猫箱的演出剧场视觉；不盲目复制重运营生态与外部渠道桥接 |

---

## 三、焦点专题深挖：猫箱朋友圈 vs 星野朋友圈全链路对照

| 对比点 | 猫箱 2.39.0 朋友圈 | 星野 2.65.213 朋友圈 | 设计差异实质 |
| --- | --- | --- | --- |
| 渲染载体与代码证据 | 原生 XML 外壳（红点/引导）+ **Lynx 动态内页**（`ai_friend_cycle` / `momentsDetail`）+ **15 个朋友圈 RPC** | **离线 H5**（`index-BD8IYk49.js` 等 + `#07101F` 专属 CSS）+ 实时推送 Hook（`useTxWorldMomentsRealtime`） | 星野本地保留完整前端渲染逻辑与状态字面量（27 张代码还原）；猫箱内页由 Lynx 动态承载（4 张外壳还原 + 43 张文案/RPC 推测） |
| 角色发动态机制 | 邀请解锁期限 + 开启「允许角色发布」开关后自动触发，**无角色手动编辑器** | 入驻星野市/周卡触发主动发帖，或用户主动点「请 TA 发一条」（`7fr` 主按钮）进入「正在准备一条新动态…」生成骨架 | 星野把“等角色发动态”做成显式可观测的生成中/失败/进度未知 3 态，避免用户盲等 |
| 用户发动态与角色互动 | 经 `sendFriendCirclePost` 发布，支持可见性、私密与 `@提醒`；角色回复受「停用回复」「关闭互评」双开关约束 | 撰写页支持配图与提醒最多 2 位居民（`xy-23-select-max`）；帖子发布成功与角色反应完全解耦，单角色失败保留已发评论，无额度进沉默态 | 星野对“发帖成功 ≠ 角色必回”的异常拆分最细，极适合作为本地异步生成参考 |
| 私聊联动与降级 | 含「前往聊天」入口与载入中/空态/到期/封禁态；大图预览与加载失败布局需真机复核 | 看大图页底部直挂「带着这条动态去私聊」；独立区分「动态暂时没加载出来」「已读未同步」「世界功能已关闭」 | 星野的“大图直达带上下文私聊”是最顺滑的跨模块回流入口 |

---

## 四、视觉与动效双体系融合建议（面向 LunaTavern）

- **色彩与遮罩融合**：采纳星野暗黑底布 `#121214` + 90%→35% 五级柔白字阶（护眼防刺眼）+ `TopCropImageView` 顶对齐防切头；叠合猫箱 4 段纯渐变立绘遮罩（顶 120/200dp + 亮图 20% 暗层 + 底 72/96dp）与气泡零实时毛玻璃，保障 120Hz 帧率稳定。
- **动效双性格表**：高频工具与快捷面板采用猫箱的干脆不对称曲线（进 `200ms` 仅滑后 60% / 出 `150ms`）与 IM↔AVG `500ms` 纯透明柔切；重要底部面板与弹窗采用星野的二段轻弹起跳（`233ms`）+ 极速纯淡出（`167ms`），掉帧时统一降级纯淡入淡出。

---

## 五、全量验收边界与遗漏透明声明

1. **当前审计结论**：依据 [04-coverage-audit.md](04-coverage-audit.md) 与四角色交叉核对，**本轮已完成全量静态代码溯源、2,829 张独立 PNG（星野 1,913 + 猫箱 916）及全套 04 号详/简/对照规范，但尚不满足“全量真机验收通过”**。
2. **明确未覆盖与待真机核验项**：
   - 两款应用真机实拍截图均为 `0`；
   - 猫箱 Lynx 动态内页（含朋友圈内页 43 张推测图）、陪伴空间触摸反馈、互动装扮、线上灰度开关与真实定价；
   - 星野 68 个功能专题中未设独立对比板的 18 个专题（部分已归入 1,756 张原生结构参考库，仍待逐一归档核对）、12 项预置关闭开关的线上实际状态，以及 JADX 反编译报出的 594 条错误分支。
