# 双产品覆盖审计

**需补齐后再验收。** 2027-01-01 上海时间，限下列两版 APK、02 界面文档、03 功能文档与当时已落盘的还原图。旧计划 28 组 112 图，实收星野 29 组 116 图，新增 15b。组不是独立页面，图也不一定只表示一个状态。两款产品的全量状态分母尚未建立。

|产品|03 编号专题有相关图|02 重点场景|Manifest 注册名命中|默认布局已列|变体已列|
|---|---:|---:|---:|---:|---:|
|猫箱 2.39.0|0/64|44|84/84 业务候选|1008/6076，16.6%|未逐项核|
|星野 2.65.213|50/68，73.5%|56|326/326 含第三方|1996/1996|32/32|

猫箱 2 张 atlas 为图册预览，星野 29 张 boards 为拼板，均不计。解包素材、Luna 自身设计稿不计。猫箱另有 5068 份默认布局未列入 02 候选表，不等于漏了 5068 个页面。星野另列 23 个脚本入口与 209 条网页路径，未验证可达性。专题粒度不一致，不合并成双产品总覆盖率。

## 缺口优先级

1. 猫箱没有可归属的独立状态图。先核朋友圈内页，再补 64 个专题中的实际状态。下表每行缺独立 PNG 和同号详简文档；未证实的分支先查可达性。
2. 星野还原图 29 × 4 = 116，目录与清单一一对应。图号、路径、解码像素各 116 个唯一值，完全重复 0；未判近似重复。24 张优先复查合并分支，不直接扣成 92 张通过。其余也未验真。116 张均为 780 × 1688。
3. 星野 106 条组级来源引用按出现次数计，96 条命中 APK 文件或布局名，6 条仅核到路由索引，4 条 product-config.json 未找到同名包内文件，涉及 07、08、17、20。需补真实路径、字段及读取处。组级依据不能证明同组四种状态。
4. 现有星野 02、03 文档按图号或文件名精确关联为 0/116；清单中的触发和布局变化不等于同号详简版。未能同时核齐状态代码、独立图、同号文档及下一状态的条目不放行。未实机复现，不推断线上开放。

## 猫箱朋友圈

[专题 28](03-maoxiang-features-spec.md#L425) 说明邀请、期限、发布、浏览与互动。classes24.dex 可检出 BotMomentsViewModel、getMomentsDetail、MomentsGuideDialog、MomentsEntranceBadgeBridge、queryMomentsEntranceStatus。入口与角标不是内页证据。12 个指定核查点，独立图 0/12。

|核查点|现有依据|仍需分开验证|
|---|---|---|
|首次进入|引导布局 home_moments_guide_dialog_layout|首访条件、已读后再次进入|
|加载中|仅有详情查询线索|等待内容及结束条件|
|空列表|待证|未邀请和无动态是否不同|
|角色发布|专题 28，角色发布开关|邀请有效、关闭、生成中、发布结果|
|用户查看|专题 28，详情查询|未读入口、列表、详情与返回|
|用户点赞|仅明确角色点赞|用户能否操作、计数与回滚|
|用户评论|仅笼统互动|输入、提交和失败保留|
|角色回复评论|角色评论及回复开关|评论帖子与回复评论是否两条链路|
|查看大图|仅图文内容|预览、缩放与关闭|
|跳转私聊|待证|入口、上下文、返回位置|
|操作菜单|待证|自己与他人帖子权限|
|加载失败|待证|重试与旧内容保留|

另查邀请到期与续期、发布额度、用户自行发布、未读通知及开关。星野 s15-01、s15-02 分别是用户浏览和角色生成，不能跨产品借用；s15b-01 将首访、空列表与加载合并，s15b-04 将菜单、失败与关闭合并。

## 复算方法

从两份 03 的三级标题取专题；每图按主要用途只归一个专题，按编号去重。候选行提取项目符号、箭头及异常关键词，含非 UI 说明，不作为独立状态数。布局从 resources.arsc 的 layout 类型按默认与非默认配置计数，变体只核名称。入口查二进制 Manifest 全名。文本命中不证明调用关系。详表末尾附复算代码。图号、行号可回查原件。

星野未分到主图的 18 个专题：3.1 启动初始化、4.2 关系对象、5.7 回复质量反馈、6.1 我的对话设定、8.4 新式剧本编辑器、8.5 特殊互动消息、9.4 FM 与作品朗读、12.1 星念类型、12.3 星念参与聊天、12.4 故事星念、12.6 作者星念、13.5 剧情、群聊和卡片创作、13.6 审核与发布生命周期、14.3 对话生成文章、14.4 星途札记、16.4 星守望与星之印、17.1 通用设置、17.4 内容异常与回退。可能在其他图中局部出现，需另核。

## 猫箱功能

[parallel-odyssey-2.39.0.apk](../../references/parallel-odyssey-2.39.0/apks/parallel-odyssey-2.39.0.apk) f2b96b15df48d5e26a57de7f868c80dbf98bd58421c25a3ef87e34a2c1f82805 

专题按原编号。链路摘取首条箭头行，无箭头取首句；证据仅列本节反引号内可在包中找到的标识，最多三个。无命中不代表没有实现。图号按主要用途归类，不代表整个专题已覆盖。

|编号|专题与原文|链路或说明|包内线索|关联图号|
|---|---|---|---|---|
|1|[首次启动](03-maoxiang-features-spec.md#L75)|隐私协议 → 年龄确认 → 性别与兴趣选择 → 推荐内容请求 → 首屏渲染 → 滑动手势引导 → 通知授权引导。|UserLandingSubStep@classes24.dex、GetFeedListRequest@classes18.dex|缺|
|2|[推荐流](03-maoxiang-features-spec.md#L85)|支持的内容分类包括：|DataLayerRepoImpl@classes20.dex|缺|
|3|[搜索](03-maoxiang-features-spec.md#L99)|搜索入口 → 历史记录或探索标签 → 输入关键词 → 分类搜索 → 分页加载 → 进入结果内部连续浏览流。|SearchType@classes13.dex|缺|
|4|[作品详情](03-maoxiang-features-spec.md#L115)|点击角色名称或故事信息栏后，可根据作品类型和权限展示：|待定位|缺|
|5|[IM 与 AVG 双模式](03-maoxiang-features-spec.md#L125)|`GamePlayStoryMode` 明确区分两种表现：|GamePlayStoryMode@classes21.dex|缺|
|6|[发送与接收](03-maoxiang-features-spec.md#L142)|输入文字或媒体 → 检查登录及功能可用性 → 检查消息额度、模型状态、作品版本 → 创建请求 → 展示发送状态 → 接收 AI 内容 → 逐段展示 → 完成朗读及扩展操作 → 同步最新进度。|MessageConsuRequest@classes18.dex、SendLifecycleTerminalState@classes26.dex、HttpMessageHandler@classes25.dex|缺|
|7|[输入方式](03-maoxiang-features-spec.md#L162)|客户端存在：|待定位|缺|
|8|[消息长按菜单](03-maoxiang-features-spec.md#L180)|APK 内置 `assets/chat_item_action_config_default.json`，默认配置为：|assets/chat_item_action_config_default.json、DialogueProperty@classes18.dex|缺|
|9|[重新生成](03-maoxiang-features-spec.md#L202)|`getRegenerateOptions` → 展示候选回复 → 选择更喜欢的内容 → `applyRegenerateOption` → 替换对应回复。|getRegenerateOptions@classes18.dex、applyRegenerateOption@classes18.dex、playId@classes.dex|缺|
|10|[改写](03-maoxiang-features-spec.md#L210)|选择消息 → 打开编辑对话框 → 修改正文 → 检查次数与内容 → `replaceDialogue` → 显示已改写内容。|replaceDialogue@classes18.dex、AbsChatSender@classes25.dex|缺|
|11|[删除、回溯与重开](03-maoxiang-features-spec.md#L218)|这是最需要独立设计的部分。|DeleteDialogueRoundsRequest@classes18.dex、dialogueIdGroups@classes18.dex、needRegenerate@classes18.dex|缺|
|12|[灵感与继续说](03-maoxiang-features-spec.md#L237)|灵感功能有独立的加载、完成、失败、重试、中断状态。|待定位|缺|
|13|[模型及回复风格](03-maoxiang-features-spec.md#L245)|支持基础模型、深度思考、知识模式及其他服务端下发模型。|待定位|缺|
|14|[故事进入与存档](03-maoxiang-features-spec.md#L261)|`StartPlayRequest` 包含作品、版本、节点、游玩记录、是否新建游玩。|StartPlayRequest@classes18.dex、chatengine/plugin/chat/repo/HttpRepo@classes25.dex|缺|
|15|[多章节与挑战](03-maoxiang-features-spec.md#L269)|作者编写全局背景 → 建立章节 → 设置章节内容及目标 → 设置成功条件 → 用户完成目标 → 自动进入下一章。|待定位|缺|
|16|[分支和多结局](03-maoxiang-features-spec.md#L286)|选项包含文本、后续剧情、图片或视频，以及跳转目标。|biz/drama/content/interactive@classes22.dex|缺|
|17|[轻剧情](03-maoxiang-features-spec.md#L303)|具有独立的获取、开始和结束接口。|LightStoryInfo@classes18.dex|缺|
|18|[AI 朋友创建](03-maoxiang-features-spec.md#L313)|选择性别 → 选择性格 → 描述外形 → 生成伙伴 → 获取开场白 → 建立专属聊天。|待定位|缺|
|19|[记忆](03-maoxiang-features-spec.md#L323)|`BotMemoryType` 明确存在：|BotMemoryType@classes18.dex、StoryMemoryDataImpl@classes26.dex|缺|
|20|[专属设定](03-maoxiang-features-spec.md#L339)|用户可以在原角色基础上增加仅自己生效的设定，例如过去经历、习惯、对用户的态度。|待定位|缺|
|21|[状态与亲密关系](03-maoxiang-features-spec.md#L347)|存在角色亲密度、好感变化、内心独白、状态记录、冲突记录、成长值等入口。|待定位|缺|
|22|[语音消息与朗读](03-maoxiang-features-spec.md#L357)|麦克风授权 → 录音或识别 → 形成语音消息或输入文本 → 发送 → 接收语音或文字回复。|待定位|缺|
|23|[实时通话](03-maoxiang-features-spec.md#L367)|创建通话 → 建立连接 → 创建音频会话 → 启动任务 → 接收及发送音频 → 等待末段音频 → 挂断。|RealtimeCallSessionImpl@classes26.dex|缺|
|24|[自定义声音](03-maoxiang-features-spec.md#L379)|选择已有音色、录制并朗读指定文本、校验声音、合成、试听、命名、添加标签、保存。|待定位|缺|
|25|[心动指令与入戏指令](03-maoxiang-features-spec.md#L389)|指令入口 → 选择模板或自行描述主题 → 消耗对应权益 → 生成角色响应 → 保存历史记录 → 再次查看或重新生成。|PlayModeServiceImpl@classes20.dex|缺|
|26|[手机聊天](03-maoxiang-features-spec.md#L405)|资源将其描述为更接近即时通讯的聊天体验：|待定位|缺|
|27|[查看角色手机](03-maoxiang-features-spec.md#L417)|根据角色及对话生成模拟手机信息，例如聊天记录、消费记录、最近搜索、收藏夹、使用时长。|待定位|缺|
|28|[朋友圈](03-maoxiang-features-spec.md#L425)|邀请角色加入 → 解锁对应期限 → 角色发布图文生活动态 → 用户浏览、互动或自行发布 → 角色点赞评论。|BotMomentsViewModel@classes24.dex|缺|
|29|[陪伴空间](03-maoxiang-features-spec.md#L433)|从作品详情进入，判断是否获得资格或需要购买，再进入专属互动空间。|待定位|缺|
|30|[礼物](03-maoxiang-features-spec.md#L441)|挑选礼物 → 检查库存及价格 → 购买或使用已有礼物 → 送出 → 角色反应 → 在后续若干轮对话中产生效果。|待定位|缺|
|31|[小说、手帐和广播剧](03-maoxiang-features-spec.md#L460)|检查作者授权 → 检查聊天数量 → 检查隐私与审核 → 创建或解锁 → 等待生成 → 查看章节 → 后续聊天触发更新。|待定位|缺|
|32|[对话快照](03-maoxiang-features-spec.md#L472)|检查资格 → 等待确认 → 需要充值或提交 → 等待确认回执 → 已受理。|待定位|缺|
|33|[记忆卡](03-maoxiang-features-spec.md#L484)|等待文本 → 等待分镜 → 等待图片 → 等待视频 → 视频审核 → 等待推送 → 等待领取 → 收到或确认。|待定位|缺|
|34|[合拍与动态形象](03-maoxiang-features-spec.md#L494)|选择角色形象 → 选择自己的图片 → 输入动作、姿势及场景描述或使用模板 → 检查额度 → 生成 → 确认 → 加入相册。|待定位|缺|
|35|[聊天分享](03-maoxiang-features-spec.md#L504)|长按消息 → 判断作品分享权限 → 勾选对话 → 检查完整性 → 选择图片、视频或对话剧情 → 生成和发布。|ShareChatServiceImpl@classes20.dex|缺|
|36|[对话剧情](03-maoxiang-features-spec.md#L518)|这项功能区别于普通截图。|待定位|缺|
|37|[创作入口](03-maoxiang-features-spec.md#L530)|客户端具备手动创建、智能创建、角色创建、模板创建、AI 创作助手等路径。|NetRepositoryImpl@classes22.dex|缺|
|38|[独立角色](03-maoxiang-features-spec.md#L543)|名称 → 简介 → 人设 → 用户关系 → 说话风格与示例台词 → 开场白 → 形象 → 音色 → 默认模型 → 权限 → 试玩 → 发布。|待定位|缺|
|39|[多角色故事](03-maoxiang-features-spec.md#L551)|用户可以新建角色、导入合规角色、选择用户扮演角色、指定主角及开场白发言者。|待定位|缺|
|40|[智能创作](03-maoxiang-features-spec.md#L567)|输入创作想法 → 选择主题、画风、写作风格及章节数量 → 生成大纲 → 生成角色 → 调整形象 → 生成开场与故事 → 绘制分镜 → 试玩及发布。|待定位|缺|
|41|[创作助手](03-maoxiang-features-spec.md#L575)|独立使用 `UGCAgent` 及 `CreationAgent` 场景。|UGCAgent@classes25.dex、CreationAgent@classes13.dex|缺|
|42|[互动剧情编辑](03-maoxiang-features-spec.md#L583)|章节 → 发言或旁白 → 选择画面 → 配置选项 → 填写选项后续剧情 → 跳转下一章或指定结局。|待定位|缺|
|43|[草稿、审核与版本](03-maoxiang-features-spec.md#L591)|作品状态包括草稿、大纲生成、AI 生成、分镜生成、打包、待审、通过、不通过、发布中、发布失败、已发布、删除。|PublishNetRepoImpl@classes25.dex|缺|
|44|[AI 生图](03-maoxiang-features-spec.md#L608)|输入提示词 → 选择模型和画风 → 添加参考图 → 指定人物 → 生成 → 比较候选图 → 收藏或应用。|UgcApi@classes22.dex|缺|
|45|[素材库](03-maoxiang-features-spec.md#L616)|支持图库会话、生成历史、收藏图片、角色相册、玩家相册、合拍相册、资源使用和取消使用、设置主图、删除素材。|待定位|缺|
|46|[AI 视频](03-maoxiang-features-spec.md#L622)|输入描述或使用剧情内容 → 转写剧本 → 选择模型 → 配置参演角色与片段 → 生成分镜 → 生成片段 → 组合、重试或下载。|待定位|缺|
|47|[装扮](03-maoxiang-features-spec.md#L635)|作者达到创作资格 → 输入装扮概念 → 生成静态或动态形象 → 设置互动语音、名称、简介、价格、份数 → 审核 → 上架。|待定位|缺|
|48|[分集播放](03-maoxiang-features-spec.md#L645)|包含剧集信息、集数、封面、时长、字幕、BGM、角色、分镜、视频片段。|待定位|缺|
|49|[投票与续集](03-maoxiang-features-spec.md#L653)|播放到互动节点 → 展示选项 → 用户投票或提交剧情想法 → 统计票数 → 达到要求后生成续集 → 通知参与者 → 进入新分支。|待定位|缺|
|50|[主页与合集](03-maoxiang-features-spec.md#L663)|个人主页包含资料、作品、草稿、喜欢、关注、粉丝、创作入口、收益等模块。|待定位|缺|
|51|[评论](03-maoxiang-features-spec.md#L671)|作品评论 → 一级评论 → 回复 → 子评论展开 → 点赞、举报、删除及作者管理。|待定位|缺|
|52|[参演授权](03-maoxiang-features-spec.md#L679)|作者允许角色被引用 → 其他人将角色导入故事或视频 → 原作显示参演作品 → 作者查看参与关系 → 选择退出或批量终止。|待定位|缺|
|53|[拉黑](03-maoxiang-features-spec.md#L687)|拉黑影响推荐、关注、评论、点赞、发送消息、作品分享、角色导入和二次创作。|待定位|缺|
|54|[最近聊天](03-maoxiang-features-spec.md#L697)|支持最近体验、聊天记录恢复、置顶、取消置顶、从最近列表移除、进入内部连续浏览。|SyncLastJobScheduler@classes26.dex|缺|
|55|[通知](03-maoxiang-features-spec.md#L703)|通知包括：|待定位|缺|
|56|[会员与猫粮](03-maoxiang-features-spec.md#L723)|会员涉及广告、消息次数、模型、记忆容量、记忆编辑、专属风格、每日额度等不同权益。|待定位|缺|
|57|[权益检查](03-maoxiang-features-spec.md#L731)|功能入口先判断作者许可、账号状态、内容状态及资源额度。|待定位|缺|
|58|[支付与退款](03-maoxiang-features-spec.md#L739)|创建订单 → 发起支付 → 查询订单状态 → 上报支付结果 → 刷新权益。|OrderManager@classes21.dex|缺|
|59|[创作者收益](03-maoxiang-features-spec.md#L747)|收益来源包括装扮、聊天转小说、回忆心声、授权付费能力、运营奖励。|待定位|缺|
|60|[账户](03-maoxiang-features-spec.md#L759)|支持本机号码、短信验证码、抖音及第三方登录相关实现。|待定位|缺|
|61|[未成年人模式](03-maoxiang-features-spec.md#L765)|具有年龄判断、实名认证、监护密码、内容限制、功能禁止、时长预警和封禁状态。|待定位|缺|
|62|[隐私](03-maoxiang-features-spec.md#L771)|存在分别独立的：|待定位|缺|
|63|[审核与申诉](03-maoxiang-features-spec.md#L786)|创作和聊天均具有内容安全状态。|待定位|缺|
|64|[豆包角色迁移](03-maoxiang-features-spec.md#L794)|客户端保留授权、账号关联、批量迁移、进度、部分成功、失败重试、进入草稿箱的完整历史链路。|待定位|缺|

## 猫箱状态和操作候选


|专题|文档行|原文候选|图证|
|---|---|---|---|
|1|[79](03-maoxiang-features-spec.md#L79)|隐私协议 → 年龄确认 → 性别与兴趣选择 → 推荐内容请求 → 首屏渲染 → 滑动手势引导 → 通知授权引导。|缺|
|2|[89](03-maoxiang-features-spec.md#L89)|推荐、角色、故事、对话剧情、视频。|缺|
|2|[90](03-maoxiang-features-spec.md#L90)|普通角色作品、互动剧情、剧集、营销内容。|缺|
|2|[91](03-maoxiang-features-spec.md#L91)|指定作品首条展示和关联作品连续浏览。|缺|
|2|[97](03-maoxiang-features-spec.md#L97)|还存在浏览超时刷新、实时插入推荐、推荐内容预加载、广告卡片、会员状态监听。|缺|
|3|[101](03-maoxiang-features-spec.md#L101)|搜索入口 → 历史记录或探索标签 → 输入关键词 → 分类搜索 → 分页加载 → 进入结果内部连续浏览流。|缺|
|3|[105](03-maoxiang-features-spec.md#L105)|全部内容。|缺|
|3|[106](03-maoxiang-features-spec.md#L106)|角色与故事。|缺|
|3|[107](03-maoxiang-features-spec.md#L107)|仅角色。|缺|
|3|[108](03-maoxiang-features-spec.md#L108)|仅剧情。|缺|
|3|[109](03-maoxiang-features-spec.md#L109)|仅故事。|缺|
|4|[117](03-maoxiang-features-spec.md#L117)|点击角色名称或故事信息栏后，可根据作品类型和权限展示：|缺|
|4|[121](03-maoxiang-features-spec.md#L121)|详情页实际承担多个功能的导航和权限判断职责。|缺|
|5|[140](03-maoxiang-features-spec.md#L140)|消息类型不止用户与 AI 两类，还包括旁白、开场白、NPC 发言、章节切换、目标、固定选项、总结、成功结局、失败结局、审核拦截、音频事件、系统提示和消息更新。|缺|
|6|[146](03-maoxiang-features-spec.md#L146)|输入文字或媒体 → 检查登录及功能可用性 → 检查消息额度、模型状态、作品版本 → 创建请求 → 展示发送状态 → 接收 AI 内容 → 逐段展示 → 完成朗读及扩展操作 → 同步最新进度。|缺|
|6|[152](03-maoxiang-features-spec.md#L152)|等待首段内容。|缺|
|6|[153](03-maoxiang-features-spec.md#L153)|流式输出。|缺|
|6|[154](03-maoxiang-features-spec.md#L154)|不使用打字机直接展示。|缺|
|6|[155](03-maoxiang-features-spec.md#L155)|非流式替换。|缺|
|6|[156](03-maoxiang-features-spec.md#L156)|完成。|缺|
|6|[157](03-maoxiang-features-spec.md#L157)|请求失败。|缺|
|6|[158](03-maoxiang-features-spec.md#L158)|超时。|缺|
|6|[160](03-maoxiang-features-spec.md#L160)|`SendLifecycleTerminalState` 还区分请求链路超时和展示超时，说明收到内容与界面展示完成是两个阶段。|缺|
|7|[166](03-maoxiang-features-spec.md#L166)|普通文字、括号动作描写。|缺|
|7|[167](03-maoxiang-features-spec.md#L167)|语音输入与语音转文字。|缺|
|7|[168](03-maoxiang-features-spec.md#L168)|发送语音消息。|缺|
|7|[169](03-maoxiang-features-spec.md#L169)|图片消息。|缺|
|7|[170](03-maoxiang-features-spec.md#L170)|表情面板。|缺|
|7|[171](03-maoxiang-features-spec.md#L171)|固定选项与自由输入。|缺|
|7|[172](03-maoxiang-features-spec.md#L172)|继续说。|缺|
|7|[173](03-maoxiang-features-spec.md#L173)|灵感回复。|缺|
|7|[174](03-maoxiang-features-spec.md#L174)|扩展功能面板。|缺|
|7|[176](03-maoxiang-features-spec.md#L176)|输入面板会根据聊天、剧情选项、探索其他结局、不可用状态及手机聊天场景切换。|缺|
|9|[204](03-maoxiang-features-spec.md#L204)|`getRegenerateOptions` → 展示候选回复 → 选择更喜欢的内容 → `applyRegenerateOption` → 替换对应回复。|缺|
|10|[212](03-maoxiang-features-spec.md#L212)|选择消息 → 打开编辑对话框 → 修改正文 → 检查次数与内容 → `replaceDialogue` → 显示已改写内容。|缺|
|12|[239](03-maoxiang-features-spec.md#L239)|灵感功能有独立的加载、完成、失败、重试、中断状态。|缺|
|13|[249](03-maoxiang-features-spec.md#L249)|深度思考具有独立额度及等待状态。|缺|
|13|[250](03-maoxiang-features-spec.md#L250)|达到上限后可以回到基础模型。|缺|
|13|[251](03-maoxiang-features-spec.md#L251)|回复风格可以按维度调整。|缺|
|13|[252](03-maoxiang-features-spec.md#L252)|部分风格需要会员。|缺|
|13|[253](03-maoxiang-features-spec.md#L253)|部分模式不允许修改风格。|缺|
|13|[254](03-maoxiang-features-spec.md#L254)|切换模式可能使已设风格失效。|缺|
|13|[255](03-maoxiang-features-spec.md#L255)|作者可设置作品默认模型，用户也有仅自己生效的选择。|缺|
|14|[267](03-maoxiang-features-spec.md#L267)|存档具有创建、加载、失败、重试、存档并退出等状态。更新版本时存在原存档被清空的明确提示。|缺|
|15|[271](03-maoxiang-features-spec.md#L271)|作者编写全局背景 → 建立章节 → 设置章节内容及目标 → 设置成功条件 → 用户完成目标 → 自动进入下一章。|缺|
|15|[275](03-maoxiang-features-spec.md#L275)|设置成功条件。|缺|
|15|[276](03-maoxiang-features-spec.md#L276)|设置可见目标。|缺|
|15|[277](03-maoxiang-features-spec.md#L277)|限制完成对话轮数。|缺|
|15|[278](03-maoxiang-features-spec.md#L278)|设置挑战成功后的跳转。|缺|
|15|[279](03-maoxiang-features-spec.md#L279)|插入、删除、折叠章节。|缺|
|15|[280](03-maoxiang-features-spec.md#L280)|进入调试模式。|缺|
|15|[282](03-maoxiang-features-spec.md#L282)|挑战失败可以导致提前结束。偏离主线也可能结束故事。|缺|
|16|[292](03-maoxiang-features-spec.md#L292)|结局包括成功、失败、多结局解锁统计；结束后还可进入：|缺|
|16|[294](03-maoxiang-features-spec.md#L294)|继续聊天。|缺|
|16|[295](03-maoxiang-features-spec.md#L295)|返回最近选项点。|缺|
|16|[296](03-maoxiang-features-spec.md#L296)|探索其他结局。|缺|
|16|[297](03-maoxiang-features-spec.md#L297)|自由探索。|缺|
|16|[298](03-maoxiang-features-spec.md#L298)|从头开始。|缺|
|16|[299](03-maoxiang-features-spec.md#L299)|分享结局。|缺|
|18|[317](03-maoxiang-features-spec.md#L317)|选择性别 → 选择性格 → 描述外形 → 生成伙伴 → 获取开场白 → 建立专属聊天。|缺|
|19|[327](03-maoxiang-features-spec.md#L327)|用户称呼。|缺|
|19|[328](03-maoxiang-features-spec.md#L328)|用户身份与个人资料。|缺|
|19|[329](03-maoxiang-features-spec.md#L329)|事件记忆。|缺|
|22|[359](03-maoxiang-features-spec.md#L359)|麦克风授权 → 录音或识别 → 形成语音消息或输入文本 → 发送 → 接收语音或文字回复。|缺|
|22|[361](03-maoxiang-features-spec.md#L361)|TTS 支持开始、播放、暂停、停止、取消、完成及异常。|缺|
|23|[373](03-maoxiang-features-spec.md#L373)|创建通话 → 建立连接 → 创建音频会话 → 启动任务 → 接收及发送音频 → 等待末段音频 → 挂断。|缺|
|23|[375](03-maoxiang-features-spec.md#L375)|异常分支包括拒接、忽略、网络断开、连接失败、会话失败、额度不足、时长限制、拥挤、角色音色不可用。|缺|
|25|[391](03-maoxiang-features-spec.md#L391)|指令入口 → 选择模板或自行描述主题 → 消耗对应权益 → 生成角色响应 → 保存历史记录 → 再次查看或重新生成。|缺|
|25|[395](03-maoxiang-features-spec.md#L395)|惊喜小剧场。|缺|
|25|[396](03-maoxiang-features-spec.md#L396)|自定义小剧场。|缺|
|25|[397](03-maoxiang-features-spec.md#L397)|查看日记。|缺|
|25|[398](03-maoxiang-features-spec.md#L398)|查角色手机。|缺|
|25|[399](03-maoxiang-features-spec.md#L399)|多角色指令。|缺|
|25|[400](03-maoxiang-features-spec.md#L400)|用户自定义指令。|缺|
|25|[401](03-maoxiang-features-spec.md#L401)|节日或限时玩法。|缺|
|26|[409](03-maoxiang-features-spec.md#L409)|角色连续发送多条消息。|缺|
|26|[410](03-maoxiang-features-spec.md#L410)|主动分享生活日常。|缺|
|26|[411](03-maoxiang-features-spec.md#L411)|发送语音、表情及图片。|缺|
|26|[412](03-maoxiang-features-spec.md#L412)|继承角色记忆。|缺|
|26|[413](03-maoxiang-features-spec.md#L413)|与常规聊天共享部分上下文。|缺|
|28|[427](03-maoxiang-features-spec.md#L427)|邀请角色加入 → 解锁对应期限 → 角色发布图文生活动态 → 用户浏览、互动或自行发布 → 角色点赞评论。|缺|
|30|[443](03-maoxiang-features-spec.md#L443)|挑选礼物 → 检查库存及价格 → 购买或使用已有礼物 → 送出 → 角色反应 → 在后续若干轮对话中产生效果。|缺|
|30|[445](03-maoxiang-features-spec.md#L445)|礼物拥有独立的剩余有效轮数，存在售罄、余额不足、已经购买但信息尚未刷新等状态。|缺|
|31|[466](03-maoxiang-features-spec.md#L466)|检查作者授权 → 检查聊天数量 → 检查隐私与审核 → 创建或解锁 → 等待生成 → 查看章节 → 后续聊天触发更新。|缺|
|32|[476](03-maoxiang-features-spec.md#L476)|检查资格 → 等待确认 → 需要充值或提交 → 等待确认回执 → 已受理。|缺|
|32|[478](03-maoxiang-features-spec.md#L478)|后续任务独立显示排队、生成中、成功、失败、移除。|缺|
|32|[482](03-maoxiang-features-spec.md#L482)|失败或内容违规时存在退款或资源退还提示。|缺|
|33|[488](03-maoxiang-features-spec.md#L488)|等待文本 → 等待分镜 → 等待图片 → 等待视频 → 视频审核 → 等待推送 → 等待领取 → 收到或确认。|缺|
|33|[490](03-maoxiang-features-spec.md#L490)|还包括锁定、过期、生成失败、等待退款、审核拒绝、删除等分支。|缺|
|34|[496](03-maoxiang-features-spec.md#L496)|选择角色形象 → 选择自己的图片 → 输入动作、姿势及场景描述或使用模板 → 检查额度 → 生成 → 确认 → 加入相册。|缺|
|34|[498](03-maoxiang-features-spec.md#L498)|已知限制包括单人角色图、作者关闭、审核中、未成年人模式、角色缺图和参考图违规。|缺|
|35|[506](03-maoxiang-features-spec.md#L506)|长按消息 → 判断作品分享权限 → 勾选对话 → 检查完整性 → 选择图片、视频或对话剧情 → 生成和发布。|缺|
|35|[510](03-maoxiang-features-spec.md#L510)|勾选以消息组或轮次组织。|缺|
|35|[511](03-maoxiang-features-spec.md#L511)|系统可以自动补选一句发言以保证完整性。|缺|
|35|[512](03-maoxiang-features-spec.md#L512)|用户可以取消自动补选。|缺|
|35|[513](03-maoxiang-features-spec.md#L513)|视频分享具有单独轮数限制。|缺|
|35|[514](03-maoxiang-features-spec.md#L514)|不合规对话需取消选择。|缺|
|35|[515](03-maoxiang-features-spec.md#L515)|退出不保存当前勾选。|缺|
|35|[516](03-maoxiang-features-spec.md#L516)|私人设定和部分消息禁止分享。|缺|
|36|[526](03-maoxiang-features-spec.md#L526)|原作品下架或删除后，关联对话剧情可能退回草稿箱。作者关闭分享后，旧内容与新建权限存在区别。|缺|
|37|[536](03-maoxiang-features-spec.md#L536)|独立角色。|缺|
|37|[537](03-maoxiang-features-spec.md#L537)|开放故事。|缺|
|37|[538](03-maoxiang-features-spec.md#L538)|互动剧情。|缺|
|37|[539](03-maoxiang-features-spec.md#L539)|对话剧情。|缺|
|37|[540](03-maoxiang-features-spec.md#L540)|视频剧集。|缺|
|37|[541](03-maoxiang-features-spec.md#L541)|单集视频。|缺|
|38|[545](03-maoxiang-features-spec.md#L545)|名称 → 简介 → 人设 → 用户关系 → 说话风格与示例台词 → 开场白 → 形象 → 音色 → 默认模型 → 权限 → 试玩 → 发布。|缺|
|39|[557](03-maoxiang-features-spec.md#L557)|角色关系和世界观。|缺|
|39|[558](03-maoxiang-features-spec.md#L558)|用户姓名、头像及身份。|缺|
|39|[559](03-maoxiang-features-spec.md#L559)|独立角色与故事内部角色。|缺|
|39|[560](03-maoxiang-features-spec.md#L560)|旁白、角色发言。|缺|
|39|[561](03-maoxiang-features-spec.md#L561)|全局背景和章节正文。|缺|
|39|[562](03-maoxiang-features-spec.md#L562)|章节目标及结局。|缺|
|39|[563](03-maoxiang-features-spec.md#L563)|剧情节点与互动选项。|缺|
|40|[569](03-maoxiang-features-spec.md#L569)|输入创作想法 → 选择主题、画风、写作风格及章节数量 → 生成大纲 → 生成角色 → 调整形象 → 生成开场与故事 → 绘制分镜 → 试玩及发布。|缺|
|40|[571](03-maoxiang-features-spec.md#L571)|任务支持等待、执行、失败、取消、重试，部分步骤可转入后台，完成后通过通知返回。|缺|
|42|[585](03-maoxiang-features-spec.md#L585)|章节 → 发言或旁白 → 选择画面 → 配置选项 → 填写选项后续剧情 → 跳转下一章或指定结局。|缺|
|43|[593](03-maoxiang-features-spec.md#L593)|作品状态包括草稿、大纲生成、AI 生成、分镜生成、打包、待审、通过、不通过、发布中、发布失败、已发布、删除。|缺|
|43|[597](03-maoxiang-features-spec.md#L597)|切换部分创作方式时自动保存草稿。|缺|
|43|[598](03-maoxiang-features-spec.md#L598)|试玩会覆盖旧试玩记录。|缺|
|43|[599](03-maoxiang-features-spec.md#L599)|审核中的聊天可能在审核通过后清空。|缺|
|43|[600](03-maoxiang-features-spec.md#L600)|编辑审核中作品会撤回原送审版本。|缺|
|43|[601](03-maoxiang-features-spec.md#L601)|部分更新未通过时回到上一版本。|缺|
|43|[602](03-maoxiang-features-spec.md#L602)|公开发布和私密发布分别受限。|缺|
|43|[603](03-maoxiang-features-spec.md#L603)|私密作品重新编辑发布存在不重复占次数的规则。|缺|
|43|[604](03-maoxiang-features-spec.md#L604)|已游玩用户可能需要主动升级新故事。|缺|
|44|[610](03-maoxiang-features-spec.md#L610)|输入提示词 → 选择模型和画风 → 添加参考图 → 指定人物 → 生成 → 比较候选图 → 收藏或应用。|缺|
|44|[614](03-maoxiang-features-spec.md#L614)|异常包括模型不可用、风格不兼容、参考图违规、人物缺失、生成拥挤、额度不足。|缺|
|46|[624](03-maoxiang-features-spec.md#L624)|输入描述或使用剧情内容 → 转写剧本 → 选择模型 → 配置参演角色与片段 → 生成分镜 → 生成片段 → 组合、重试或下载。|缺|
|46|[628](03-maoxiang-features-spec.md#L628)|大纲生成。|缺|
|46|[629](03-maoxiang-features-spec.md#L629)|视频片段重试。|缺|
|46|[630](03-maoxiang-features-spec.md#L630)|完整视频。|缺|
|46|[631](03-maoxiang-features-spec.md#L631)|私密发布。|缺|
|46|[633](03-maoxiang-features-spec.md#L633)|部分任务可批量生成，支持进度查询、失败重试和结束通知。|缺|
|47|[637](03-maoxiang-features-spec.md#L637)|作者达到创作资格 → 输入装扮概念 → 生成静态或动态形象 → 设置互动语音、名称、简介、价格、份数 → 审核 → 上架。|缺|
|47|[639](03-maoxiang-features-spec.md#L639)|用户浏览 → 判断是否已拥有或售罄 → 支付 → 应用 → 替换或卸下。|缺|
|49|[655](03-maoxiang-features-spec.md#L655)|播放到互动节点 → 展示选项 → 用户投票或提交剧情想法 → 统计票数 → 达到要求后生成续集 → 通知参与者 → 进入新分支。|缺|
|49|[657](03-maoxiang-features-spec.md#L657)|存在选项未胜出、活动结束、票数已满、进度不是最新、续集审核失败、生成失败、分支下架等分支。|缺|
|51|[673](03-maoxiang-features-spec.md#L673)|作品评论 → 一级评论 → 回复 → 子评论展开 → 点赞、举报、删除及作者管理。|缺|
|51|[677](03-maoxiang-features-spec.md#L677)|评论有发送中、成功、失败、原评论删除、敏感信息、禁止评论等状态。|缺|
|52|[681](03-maoxiang-features-spec.md#L681)|作者允许角色被引用 → 其他人将角色导入故事或视频 → 原作显示参演作品 → 作者查看参与关系 → 选择退出或批量终止。|缺|
|52|[685](03-maoxiang-features-spec.md#L685)|授权他人创作与公开私人设定是两个独立权限。|缺|
|55|[707](03-maoxiang-features-spec.md#L707)|点赞、关注、评论、回复。|缺|
|55|[708](03-maoxiang-features-spec.md#L708)|新增体验和扮演。|缺|
|55|[709](03-maoxiang-features-spec.md#L709)|角色朋友圈。|缺|
|55|[710](03-maoxiang-features-spec.md#L710)|作品审核与违规。|缺|
|55|[711](03-maoxiang-features-spec.md#L711)|AI 生成任务完成或失败。|缺|
|55|[712](03-maoxiang-features-spec.md#L712)|投票及续集。|缺|
|55|[713](03-maoxiang-features-spec.md#L713)|装扮和购买情况。|缺|
|55|[714](03-maoxiang-features-spec.md#L714)|会员、猫粮及活动。|缺|
|55|[715](03-maoxiang-features-spec.md#L715)|角色主动来电。|缺|
|55|[719](03-maoxiang-features-spec.md#L719)|应用内推送支持点击、关闭、上滑、超时、高优先级内容替换。|缺|
|57|[735](03-maoxiang-features-spec.md#L735)|随后可能出现免费、会员免费次数、观看广告、消耗猫粮、购买会员、暂不可用等结果。|缺|
|58|[741](03-maoxiang-features-spec.md#L741)|创建订单 → 发起支付 → 查询订单状态 → 上报支付结果 → 刷新权益。|缺|
|58|[743](03-maoxiang-features-spec.md#L743)|订单状态包含初始化、创建失败、处理中、支付成功、支付失败、超时、退款。|缺|
|58|[745](03-maoxiang-features-spec.md#L745)|生成失败还可能进入独立的资源退回或退款中状态，不能简单等同于订单支付失败。|缺|
|59|[753](03-maoxiang-features-spec.md#L753)|客户端存在手机号绑定、实名认证、账户绑定、提现申请、维护、失败退回等约束。|缺|
|62|[775](03-maoxiang-features-spec.md#L775)|个性化推荐。|缺|
|62|[776](03-maoxiang-features-spec.md#L776)|数据用于模型改进。|缺|
|62|[777](03-maoxiang-features-spec.md#L777)|语音服务改进。|缺|
|62|[778](03-maoxiang-features-spec.md#L778)|黑名单。|缺|
|62|[779](03-maoxiang-features-spec.md#L779)|麦克风、相机、相册和通知权限。|缺|
|62|[780](03-maoxiang-features-spec.md#L780)|内容截图及录屏限制。|缺|
|62|[781](03-maoxiang-features-spec.md#L781)|角色与故事设定可见性。|缺|
|62|[782](03-maoxiang-features-spec.md#L782)|二创、分享和商业授权。|缺|
|63|[790](03-maoxiang-features-spec.md#L790)|作品可能进入审核中、不通过、仅自己可见、限制传播、下架等状态。申诉过程中修改作品可能撤销正在进行的申诉。|缺|
|63|[792](03-maoxiang-features-spec.md#L792)|不能直接将作者删除、平台下架、审核失败理解成同一种不可用状态。部分作者删除场景仍允许已有用户继续聊天。|缺|
|64|[796](03-maoxiang-features-spec.md#L796)|客户端保留授权、账号关联、批量迁移、进度、部分成功、失败重试、进入草稿箱的完整历史链路。|缺|

## 猫箱页面与场景


|场景与原文|APK 默认布局命中|布局或页面线索|状态判读|
|---|---|---|---|
|[启动与隐私](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L17)|2/2|home_splash_layout、privacy_agreement|启动层用 100dp 动画承接等待；隐私宿主另有独立布局，不把启动动画当作同意按钮。协议内容及出现次数需运行确认。|
|[登录选择](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L23)|4/4|activity_login、fragment_login_center、fragment_login_center_button_item、fragment_onekey_login|44dp 导航下是品牌图和渠道列表，底部把协议勾选与反馈并排。备用手机入口和顶部提示默认收起；一键登录改成号码、运营商和其他渠道。|
|[手机号与验证](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L29)|4/4|fragment_phone_number、login_activity_account_country_picker、fragment_country_picker_item、fragment_verification_code|先在区号旁录入号码，再切到分格验证码。验证码页标题 22sp、输入 24sp，红色提示与重发倒计时分开。56dp 登录键初始禁用，32dp 动画隐身占位；重发文字禁用灰 #8A929C，启用黑。|
|[首次偏好](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L35)|2/2|home_dialog_gender_selection、home_dialog_interests_selection|性别选项装入横向或纵向容器，确认留在末端；兴趣项单独滚动，上下遮罩提示还有内容，52dp 确认键不随列表滚走。关闭或跳过默认不显示。|
|[首页卡流](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L41)|3/3|fragment_feed_item_card、home_fragment_feed_item_feedback、home_layout_activity_entrance|卡片内部承载独立页面；反馈态保留底图，立绘默认隐藏，选择区和上划提示分开。活动入口有展开、收起两份图片和独立关闭热区。|
|[首页提醒](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L47)|5/5|home_dialog_notification_guide_layout、home_moments_layout、home_moments_guide_dialog_layout、home_new_user_publish_pop、home_creator_tips_bubble_layout|通知引导把标题、说明和双操作分区，猫图可隐藏；动态入口整体与两种红点分别受控。引导层另带动画和确认，不等同于列表未读。|
|[最近与互动](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L53)|4/4|fragment_recent、fragment_recent_chat、activity_interactive_msg、home_list_item_interactive_msg|顶栏、页签、动态入口在翻页区之前。会话内容包裹刷新和加载状态；互动行把红点、头像、人数、两行说明与封面拆开，右侧图和用户名可缺省。|
|[搜索入口](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L59)|6/6|search_main_activity、search_main_fragment、search_main_layout_v2、search_discover_activity、search_discover_fragment、search_history_fragment|输入行有返回、放大镜、清除；分隔、搜索、取消和两个发现容器默认隐藏。结果另有宿主，V2 为页签加分页。两个发现版本不能据此判定同时出现。|
|[搜索结果](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L65)|6/6|search_result_fragment、search_result_child_fragment、search_normal_list_story_item、search_creation_card_item、search_label_banner_widget、search_discover_item|父层组织结果页，子层单独刷新并承接加载状态。普通故事、创作卡与标签横幅各有模板；榜单内容和空态文案由数据决定。|
|[角色关联作品](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L71)|3/3|bot_related_story_list_layout、bot_related_story_list_header、bot_related_story_ban_creator|头部与列表分离；另有创作者受限模板，不能把不可查看当成无作品。|
|[沉浸聊天](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L77)|4/4|fragment_bot_game_view、fragment_bot_game_view_feed_light、fragment_background、botchat_fragment_foreground|底图铺满，底部两段遮罩分别高 72 和 96dp；手势、会话、信息条、前景逐层叠加。IM 底图、提示、展开状态、加载层初始收起。轻量流有同名槽位，不能据此断定动效相同。|
|[对话表现](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L83)|7/7|bot_fragment_im_bot、bot_widget_chat_list、bot_chat_avg_fragment_layout、layout_introduction_v2、layout_narration、layout_player_saying、layout_player_saying_typing|IM 是消息列表和可隐藏遮罩；AVG 在同一框内放介绍与气泡。介绍默认隐藏。背景单独管理全屏蒙层和 AI 风险提示，不能只换气泡样式。|
|[浅色聊天](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L89)|5/5|mxchat_activity_main、mxchat_layout_custom_toolbar、mxchat_layout_risk_tip、chat_max_root_fragment_layout、chat_mx_chat_list_layout|顶部 #EBEBEB 的 44dp 工具栏含名称和 AI 标志；消息容器按权重占余高，底部 #F5F5F5 输入层上留 12dp、主区两侧 12dp。MxChatActivity 第 1249–1290 行实例化并替换 ChatMxRootFragment。|
|[消息与思考](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L95)|7/7|game_common_role_play_new_style_chat_card_widget、game_common_role_play_new_style_chat_card_name_area、game_common_role_play_new_style_chat_card_content_area、game_common_role_play_new_style_chat_card_expand_area、game_common_layout_chat_chard_deep_think_area、game_common_role_play_new_style_chat_card_status_area、game_common_role_play_new_style_chat_card_status_retry_area|角色名、正文、展开、状态分模块；思考区有提示、16dp 图标、竖线和独立正文。继续图标与按需加载的重试区分开，后者再分状态图和文案。|
|[输入栏](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L101)|6/6|new_input_common_biz_layout_new_input、new_input_common_biz_layout_new_input_main、new_input_common_biz_layout_new_input_bottom、new_input_common_biz_layout_new_input_edit_mode、new_input_common_biz_layout_new_input_voice_mode、new_input_common_biz_layout_asr_anim|主区按需载入编辑、语音识别或动态视图；下层预留键盘和贴纸、扩展面板。编辑态的 60dp 图片槽、通话、贴纸、括号、发送等默认隐藏；语音态把输入中心换成长按提示，识别态另有波形。|
|[输入替代态](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L107)|4/4|new_input_common_biz_layout_content_input_view_conversation_layout、new_input_common_biz_layout_content_input_view_options_open_layout、new_input_common_biz_layout_content_input_view_unavailable_layout、new_input_common_biz_layout_content_input_view_unusable_layout|剧情播放提供图标和操作文字；选项打开时用提示和头像。不可用与不可操作分别有遮罩、说明布局，不能把它们等同于发送按钮置灰。|
|[附件与贴纸](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L113)|6/6|new_input_common_biz_image_input_container、new_input_common_biz_layout_new_input_sticker_panel、new_input_common_biz_layout_new_input_sticker_panel_item、new_input_common_biz_layout_sticker_panel_refresh_footer、new_input_common_biz_send_panel_item、new_input_common_biz_send_panel_root|待发图把加载进度覆盖在图上，删除另设入口。贴纸面板有整页加载和整页重试；单张贴纸还有自己的加载和重试，翻页等待另用页脚。扩展项的点状、计数提示分开。|
|[模型与结局](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L119)|8/8|game_common_chatmodel_selected_dialog_layout、game_common_chatmodel_selected_item_layout、game_common_chatmodel_vip_entrance_item_layout、game_common_item_player_chat、game_common_item_image_player_chat、game_common_item_summary_chat、game_common_item_chat_ending、new_input_explore_other_endings|模型选择项与会员入口分开；玩家图文消息、摘要、结局各用独立单元，探索其他结局有独立文本入口。资源不证明每个模型均可切换。|
|[记忆详情](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L125)|6/6|game_common_memory_detail_layout、game_common_memory_loading_view、game_common_memory_event_item_title、game_common_memory_event_item_data、game_common_memory_edit_item_layout、game_common_memory_profile_title_bar|肖像和阴影在折叠资料栏后，下面是事件标题、编辑与事件列表。BotMemoryActivity：3129/3140 与 3171/3182 互换编辑和完成；3403/3416 整页空容器替换正文；4020–4081 仅事件为空时隐藏列表、显示空提示，编辑透明度降至 0.5。|
|[回看与删除](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L131)|7/7|activity_history、fragment_history_list、game_common_play_mode_history、botchat_activity_delete、bot_activity_reply、game_activity_reply、botchat_item_replay_new_npc|历史页时间区与刷新区分开，居中加载默认收起；玩法历史另有空容器。删除页保留底图，顶部展示已选数和取消，消息区之外另设删除、水印和等待层。两套 Replay 资源按角色和故事分开。|
|[角色设置](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L137)|6/6|botchat_activity_new_bot_setting、botchat_layout_special_setting_container、botchat_layout_special_setting_stub_empty、botchat_layout_special_setting_stub_editable、botchat_layout_bot_setting_disable、activity_character_setting|背景头像覆顶遮罩，滚动区内普通设定和特殊设定各有容器，默认都隐藏。特殊设定分空、可编辑模板；角色详情另列名称、设定、开场、简介、对话与声音。|
|[伙伴切换](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L143)|7/7|bot_partner_activity_bot_change、bot_partner_fragment_pre_selecting_partner_list、bot_partner_fragment_chat_im、bot_partner_item_bot_change、bot_partner_bot_item_setting_update、bot_partner_bot_item_call_tips、bot_partner_widget_review_not_passed|预选列表和对话分开；更换页把重建、确认固定在同一操作区，加载状态层默认隐藏。聊天里用特殊行表现更换、设置更新、通话提示，审核未通过有单独组件。|
|[演出与选段](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L149)|9/9|chat_perform_all_root_layout、chat_perform_im_root_layout、chat_perform_cell_narration、chat_perform_cell_narration_with_selection、chat_perform_cell_npc、chat_perform_cell_npc_with_selection、chat_perform_cell_openingremarks_with_selection、chat_perform_cell_chaptertarget_with_selection、chat_perform_cell_ending_with_selection|背景、IM 底板、手势、会话、错误与加载层独立。旁白、角色、开场、目标和结局各有带选择的模板，选段不是整页覆盖一张截图。|
|[导出与分享](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L155)|7/7|layout_choose_dialog、chat_perform_layout_share_activity、chat_perform_layout_share_fragment、chat_share_activity_dialogue_video_sharing、chat_share_activity_opening_remark_video_sharing、chat_share_long_img_share_dialog、chat_share_media_type_choose_dialog_layout|选段页把消息与选择操作拆开；对话视频版有视频视图、底图和立绘，临时播放键及进度默认隐藏。开场白版是导航加合成容器，也有单独进度。长图和媒体选择另用弹层。|
|[短剧与分支](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L161)|9/9|drama_fragment_container_play、drama_layout_root_bottom_action_area、drama_layout_video_time_wrapper、drama_dialog_drama_selection、drama_dialog_drama_group_select_episode_item、drama_layout_interactive_branch、drama_layout_interactive_branch_video、drama_layout_interactive_branch_video_end、drama_item_interactive_relay_option|播放底层接手势与媒体，底部控制和时间各有容器。选集弹窗有标题、关闭和列表；文本分支与视频分支分别列选项。视频结尾切到上下渐暗的图卡，另有接续选项。|
|[创作入口](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L167)|10/10|ugc_common_create_entrance_activity、ugc_common_template_list_detail_activity、ugc_entry_activity、ugc_creation_activity、ugc_creation_fragment、ugc_main_activity、ugc_edit_entry_activity、ugc_auto_creator_fragment、ugc_auto_creator_done、ugc_activity_generating_page|入口和模板详情是承载层；创作页内部用页签与分页切换。自动创作同时预留进行中、完成、加载三块，前两块默认收起；生成页另有标题、提示、加载和确认。|
|[角色表单](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L173)|6/6|ugc_common_role_form_fragment、ugc_edit_more_settings_layout、ugc_import_role_list_activity、ugc_common_import_role_list_fragment、ugc_role_preview、ugc_fragment_simple_mode_dialog|滚动区从形象、名称、身份到设定、开场、简介和声音。同步提醒、高级选项、私密入口和水印默认隐藏；导航和底部操作独立。导入角色走列表，预览改用可滚动角色卡。|
|[故事编辑](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L179)|9/9|ugc_fragment_plot_story_form、ugc_fragment_plot_option_dialog、ugc_fragment_plot_block、ugc_fragment_plot_story_preview、ugc_fragment_plot_story_chapter_preview、ugc_item_plot_story_preview_chapter_title、ugc_item_plot_story_preview_chapter_option、ugc_item_plot_story_preview_storyboard_thumbnail、ugc_activity_story_config_info|表单以列表承载章节内容，菜单初始隐藏；选项弹窗有页签与分页，音乐选择区按需显示。章节、选项、分镜缩略图分别用不同的预览行。|
|[分镜与生图](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L185)|8/8|ugc_gen_image_root_fragment、ugc_gen_image_background_fragment、ugc_gen_image_bottom_op_fragment、ugc_layout_storyboard_preview_view、ugc_viewstub_storyboard_edit_view_empty、ugc_viewstub_storyboard_preview_view_generating、ugc_viewstub_storyboard_preview_view_other_status、game_common_activity_image_generate_detail|生成页分背景、遮罩、前景和工具栏，收藏、图片、视频和等待提示各占独立区域。分镜把未填、生成中、其他状态拆成不同模板；详情层另有百分比、成图、水印、标题和解释。|
|[媒体与合照](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L191)|8/8|ugc_gallery_main_fragment、ugc_gallery_list_fragment、ugc_picture_viewer_fragment、ugc_fragment_pinch_image、ugc_parallel_media_select_activity、layout_collaborate_choose_self_photo、collaborate_photo_gen_img_activity、assets_manager_memory_gen_img_activity|图库、看图、缩放编辑、选择本人照片和生成结果分别有宿主；合照 Activity 自身只给出片段容器，不能从宿主判断最终照片构图。|
|[声音与配乐](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L197)|9/9|ugc_voice_language_pick、ugc_voice_edit_activity、ugc_voice_tuning_fragment、ugc_select_voice_fragment、ugc_select_mix_voice_fragment、ugc_activity_select_mixin_voice、ugc_activity_music_selector、ugc_select_bg_music_fragment、ugc_select_bg_music_child_fragment|语言页是工具栏加列表；普通选声、混音、背景音乐有各自子页。调音层用两根滑条分别调音高与语速，试听区有播放图标和动画，确认键单独放置。|
|[创作助手](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L203)|6/6|ugc_agent_main_activity_layout、ugc_agent_main_fragment_layout、ugc_agent_fragment_bot_game_view、ugc_agent_bot_fragment_im_bot、ugc_agent_fragment_background、ugc_agent_bot_item_call_tips|卡片内分背景与玩法容器，导航和输入是外层兄弟节点。助手有独立 IM、底图及通话提示模板，不能假定跟普通角色页共享全部状态。|
|[个人主页](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L209)|6/6|user_profile_root_layout、user_profile_my_user_info_header_view、user_profile_other_user_info_header_view、user_profile_post_story_entry_no_works_layout、user_profile_post_story_entry_with_works_layout、user_profile_works_item_status_layout|导航下预留隐藏会员条，下层是可刷新的作品区。本人头部包含审核、第三方链接、获赞、关注、粉丝、创作与编辑；访客头部另有模板。作品为空和已有作品的发布入口不同。|
|[编辑与合集](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L215)|9/9|user_profile_edit_activity、user_profile_edit_fragment、user_profile_collection_edit_activity、user_profile_collection_edit_fragment、user_profile_edit_collection_header_view、user_profile_collection_work_import_item、user_profile_drafts_list_root_layout、user_profile_work_draft_union_item_layout、user_profile_draft_box_migration_notify_widget|昵称输入的清除、错误提示与用户名的可用、校验中图标分开。合集编辑另有头部、作品、导入行；草稿列表、草稿合并行和迁移通知分别承载不同信息。|
|[设置](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L221)|10/10|activity_setting、fragment_setting_center、fragment_setting_privacy、fragment_setting_about、setting_activity_account_manager、fragment_setting_account、setting_activity_setting_creator、setting_fragment_setting_creator、setting_item_text_arrow_view、setting_item_text_view|设置首页用导航和动态列表组织；隐私、关于、账号与创作者配置另有片段。箭头行和纯文本行分模板，不能仅凭首页 XML 确认开关顺序。|
|[会员与签约](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L227)|8/8|member_center_layout、member_center_expire_fragment_layout、member_commodity_dialog_layout、member_commodity_item_card_layout、member_benifits_checker_layout、member_pay_confirm_view_layout、member_pay_agreement_layout、member_vip_card_manager_page_layout|会员中心在导航下切内容和错误层，过期另有片段。商品卡、权益和确认分开；确认按钮动画默认隐藏，协议在同一组件。签约管理独立控制卡片、取消和错误。|
|[支付与广告](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L233)|4/4|payment_coin_order_dialog_wrapper、ad_draw_reward_video_page_layout、botchat_ad_lock_countdown_layout、botchat_fullscreen_ads_wrapper_layout|订单与充值复用同一包装布局，不能由此推出金额或支付渠道；激励页用广告容器、默认隐藏的加载层、导航与底部操作区，聊天内另有锁定倒计时。|
|[外部承载](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L239)|4/4|activity_web、update_dialog_activity、saas_sdk_live_container、activity_transparent|网页、更新、直播和透明跳转只提供本地外框或容器。内容可能由运行时注入；这里不把空容器画成业务完成页。|
|[来电与通话](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L245)|4/4|innerpush_audio_call_view_in_app_push_layout、fragment_bot_real_time_call、view_real_time_guide、innerpush_view_in_app_push_layout|来电横幅将头像、姓名和说明与接听、拒绝并列；通话层在肖像上叠顶遮罩、AI 提示和导航，对话文字下方是加载动画、音波、提示与挂断。打断提示默认隐藏，不能据此认定始终可打断。|
|[心声卡与记忆资产](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L251)|5/5|assets_memory_snapshot_dialog_layout_v2、assets_memory_card_item_layout_v2、assets_memory_loading_view、assets_memory_load_more_loading、assets_manager_remember_noti|卡库在上下背景间放刷新区、空态和底部创建入口。封面可切占位、动画或失败标识；使用中、动态标签、标题分别控制，描述与到期信息另列。整页等待与追加加载使用不同模板。|
|[对话快照](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L257)|5/5|layout_dialogue_snapshot_float、layout_dialogue_snapshot_media_group、layout_dialogue_snapshot_media_item、layout_dialogue_snapshot_media_host、new_input_common_biz_dialogue_snapshot_revisit_tip|浮卡封面之外有等待、失败和成功星光；多项时另用叠放层、计数与展开尾部。媒体项的视频角标、时长底衬与生成状态分别隐藏，不能用一项失败推断整组失败。|
|[视频预览](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L263)|2/2|activity_video_preview_layout、fragment_video_preview_layout|宿主只给片段容器；内容层上方是遮罩、标题和关闭，下方提供下载、重新生成和设为聊天背景。设置区域另有默认隐藏的进度控件。|
|[灵感与额度](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L269)|4/4|ugc_agent_inspiration_layout、ugc_llm_picker_dialog_layout、ugc_llm_picker_item_layout、llm_status_dialog_layout_ad_limit|助手灵感区把角色发言和建议容器分开；创作模型列表每行有名称、描述和单选。额度弹窗则有单独故事头图、能量图标、关闭和上下两个按钮，故事头默认收起。|
|[青少年保护](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L275)|9/9|teen_protection_dialog_guide_normal、teen_protection_activity_introduce、teen_protection_fragment_introduce、teen_protection_activity_set_password、teen_protection_fragment_set_password、teen_protection_activity_time_lock、teen_protection_fragment_time_lock、teen_protection_fragment_curfew、teen_protection_activity_webview|引导弹窗提供开启与知道了；介绍页分别预留开启、关闭标识。设密、宵禁、时间锁分别有密码输入与找回入口；后两者模板相似，触发时段不从布局推断。|

## 猫箱入口和布局索引


|类型|条目|原文行|包内复核|初始状态或关联|
|---|---|---|---|---|
|入口|com.story.ai.ad.drawvideo.activity.DrawRewardVideoActivity|[287](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L287)|命中| ad_draw_reward_video_page_layout  ·  ad/common/dialog/RetentionDialog |
|入口|com.story.ai.commercial.assets.memorysnapshot.generate.MemoryGenImgActivity|[288](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L288)|命中| assets_manager_memory_gen_img_activity  ·   |
|入口|com.story.ai.biz.botpartner.debug.DebugBotPartnerActivity|[289](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L289)|命中| bot_partner_layout_debug_activity  ·   |
|入口|com.story.ai.biz.botpartner.ui.BotPartnerChangeActivity|[290](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L290)|命中| bot_partner_activity_bot_change  ·   |
|入口|com.story.ai.biz.botpartner.ui.BotPartnerActivity|[291](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L291)|命中| 未命中  ·  biz/botpartner/ui/SinglePageBotPartnerContainerFragment |
|入口|com.story.ai.biz.botchat.delete.ui.DeleteChatActivity|[292](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L292)|命中| botchat_activity_delete  ·   |
|入口|com.story.ai.biz.botchat.replay.ReplayActivity|[293](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L293)|命中| bot_activity_reply  ·   |
|入口|com.story.ai.biz.botchat.detail.BotGameActivity|[294](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L294)|命中| 未命中  ·  biz/botchat/detail/BotGameFragment |
|入口|com.story.ai.biz.botchat.setting.CharacterSettingActivity|[295](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L295)|命中| activity_character_setting  ·   |
|入口|com.story.ai.biz.botchat.setting.NewBotSettingActivity|[296](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L296)|命中| botchat_activity_new_bot_setting  ·   |
|入口|com.story.ai.biz.botchat.detail.BotGameNewActivity|[297](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L297)|命中| 未命中  ·  biz/botchat/detail/BotGameNewFragment、biz/game_common/activity/BaseSwipeOtherProfileActivity |
|入口|com.story.ai.biz.chatperform.activity.PerformChatActivity|[298](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L298)|命中| 未命中  ·  biz/chatperform/activity/PerformChatContainerFragment、biz/game_common/activity/BaseSwipeOtherProfileActivity |
|入口|com.story.ai.biz.chatshare.ShareChatActivity|[299](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L299)|命中| chat_perform_layout_share_activity  ·  biz/chatshare/ShareChatFragment |
|入口|com.story.ai.biz.chatshare.DialogueVideoSharingActivity|[300](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L300)|命中| chat_share_activity_dialogue_video_sharing  ·   |
|入口|com.story.ai.biz.chatshare.OpeningRemarkVideoSharingActivity|[301](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L301)|命中| chat_share_activity_opening_remark_video_sharing  ·   |
|入口|com.story.ai.biz.deeplink.DeeplinkActivity|[302](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L302)|命中| 未命中  ·   |
|入口|com.story.ai.biz.drama.detail.DramaActivity|[303](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L303)|命中| 未命中  ·  biz/drama/detail/DramaFragment、biz/game_common/activity/BaseSwipeOtherProfileActivity |
|入口|com.story.ai.biz.drama.innerflow.DramaInnerFlowActivity|[304](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L304)|命中| 未命中  ·  biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity |
|入口|com.story.ai.biz.game_bot.home.StoryGameActivity|[305](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L305)|命中| 未命中  ·  biz/game_bot/home/StoryGameFragment |
|入口|com.story.ai.biz.game_bot.replay.ReplayActivity|[306](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L306)|命中| game_activity_reply  ·   |
|入口|com.story.ai.biz.game_bot.home.StoryGameNewActivity|[307](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L307)|命中| 未命中  ·  biz/game_bot/home/StoryGameNewFragment、biz/game_common/activity/BaseSwipeOtherProfileActivity |
|入口|com.story.ai.biz.history.ui.HistoryActivity|[308](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L308)|命中| activity_history  ·  biz/history/ui/HistoryFragment |
|入口|com.story.ai.biz.home.ui.HomeActivity|[309](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L309)|命中| 未命中  ·  biz/home/ui/HomeActivityViewBinding |
|入口|com.story.ai.biz.login.ui.LoginActivity|[310](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L310)|命中| activity_login  ·  biz/login/ui/widget/AccountLoadingDialog |
|入口|com.story.ai.biz.login.ui.countrypicker.AccountCountryPickerActivity|[311](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L311)|命中| login_activity_account_country_picker  ·   |
|入口|com.story.ai.commercial.member.membercenter.view.MemberCenterActivity|[312](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L312)|命中| member_center_layout  ·  commercial/member/membercenter/view/MemberCenterBaseFragment、commercial/member/membercenter/view/MemberDuringFragment、commercial/member/membercenter/view/MemberExpireFragment|
|入口|com.story.ai.commercial.member.membercenter.view.MemberCardManagerActivity|[313](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L313)|命中| member_vip_card_manager_page_layout  ·   |
|入口|com.story.ai.biz.mxchat.MxChatActivity|[314](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L314)|命中| mxchat_activity_main  ·  commonbiz/chatmx/ui/ChatMxRootFragment |
|入口|com.story.ai.commercial.payment.coin.CoinOrderWrapperActivity|[315](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L315)|命中| payment_coin_order_dialog_wrapper  ·  commercial/payment/ui/CoinChargeDialogFragment |
|入口|com.story.ai.commercial.payment.coin.CoinChargeWrapperActivity|[316](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L316)|命中| payment_coin_order_dialog_wrapper  ·  commercial/payment/ui/CoinChargeDialogFragment |
|入口|com.story.ai.biz.playmode.history.PlayModeHistoryActivity|[317](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L317)|命中| game_common_play_mode_history  ·  biz/playmode/widget/BasePortraitBgActivity |
|入口|com.story.ai.biz.probit.ProbitActivity|[318](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L318)|命中| activity_probit  ·   |
|入口|com.story.ai.biz.profile.ui.OtherUserProfileActivity|[319](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L319)|命中| 未命中  ·  biz/profile/ui/BaseUserProfileActivity、biz/profile/ui/OtherUserProfileFragment |
|入口|com.story.ai.biz.profile.ui.MyUserProfileActivity|[320](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L320)|命中| 未命中  ·  biz/profile/ui/BaseUserProfileActivity、biz/profile/ui/MyUserProfileFragment |
|入口|com.story.ai.biz.profile.ui.MyDraftWorkActivity|[321](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L321)|命中| 未命中  ·  biz/profile/ui/BaseUserProfileActivity、biz/profile/ui/MyDraftWorksFragment |
|入口|com.story.ai.biz.edit.ui.EditProfileActivity|[322](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L322)|命中| user_profile_edit_activity  ·   |
|入口|com.story.ai.biz.profile.ui.CollectionEditActivity|[323](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L323)|命中| user_profile_collection_edit_activity  ·   |
|入口|com.story.ai.biz.recent.ui.interactive.InteractiveMsgActivity|[324](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L324)|命中| activity_interactive_msg  ·   |
|入口|com.story.ai.biz.recent.viewmodel.innerFlow.RecentChatListInnerFlowActivity|[325](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L325)|命中| 未命中  ·  biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity |
|入口|com.story.ai.biz.related_story.BotRelatedStoryListActivity|[326](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L326)|命中| bot_related_story_ban_creator、bot_related_story_list_layout  ·   |
|入口|com.story.ai.biz.search.ui.discover.SearchDiscoverActivity|[327](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L327)|命中| search_discover_activity  ·  biz/search/ui/discover/SearchTopicFragment |
|入口|com.story.ai.biz.search.ui.SearchMainActivity|[328](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L328)|命中| search_main_activity  ·  biz/search/ui/IndependentSearchMainFragment |
|入口|com.story.ai.biz.search.innerflow.explore.ExploreInnerFlowActivity|[329](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L329)|命中| 未命中  ·  biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity、biz/search/innerflow/SearchBaseInnerFlowActivity |
|入口|com.story.ai.biz.search.innerflow.result.SearchResultInnerFlowActivity|[330](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L330)|命中| 未命中  ·  biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity、biz/search/innerflow/SearchBaseInnerFlowActivity |
|入口|com.story.ai.biz.setting.SettingActivity|[331](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L331)|命中| activity_setting  ·   |
|入口|com.story.ai.biz.setting.AccountManagerActivity|[332](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L332)|命中| setting_activity_account_manager  ·  biz/setting/AccountFragment |
|入口|com.story.ai.biz.setting.CreatorSettingsActivity|[333](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L333)|命中| setting_activity_setting_creator  ·  biz/setting/CreatorSettingsFragment |
|入口|com.story.ai.biz.template_card.debug.PLCardDebugActivity|[334](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L334)|命中| parallel_card_debug_activity_layout  ·   |
|入口|com.story.ai.biz.ugc.ui.view.mix.SelectMixinVoiceActivity|[335](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L335)|命中| ugc_activity_select_mixin_voice  ·  biz/ugc/ui/view/mix/SelectMixinVoiceFragment |
|入口|com.story.ai.biz.ugc.ui.view.UGCMainActivity|[336](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L336)|命中| ugc_main_activity  ·  biz/ugc/ui/UGCBizBaseActivity、biz/ugc/ui/view/UGCCreateEntryActivity、biz/ugc/ui/view/UGCEditEntryActivity、biz/ugc/ui/view/UGCPublishBaseActivity、biz/ugccommon/activity/UGCBaseAc|
|入口|com.story.ai.biz.creation.ui.UGCCreationActivity|[337](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L337)|命中| ugc_creation_activity  ·  biz/ugccommon/activity/UGCBaseActivity |
|入口|com.story.ai.biz.ugc.skin.SkinPromptActivity|[338](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L338)|命中| 未命中  ·  biz/creation/ui/UGCCreationActivity |
|入口|com.story.ai.biz.ugc.genimage.openmedia.UGCParallelMediaSelectActivity|[339](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L339)|命中| ugc_parallel_media_select_activity  ·  biz/ugc/genimage/fragment/GenImageRootFragment、biz/ugccommon/activity/UGCBaseActivity |
|入口|com.story.ai.biz.ugc.ui.view.UGCCreateEntryActivity|[340](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L340)|命中| ugc_entry_activity  ·   |
|入口|com.story.ai.biz.ugc.plotoption.activity.MusicSelectorActivity|[341](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L341)|命中| ugc_activity_music_selector  ·  biz/ugc/ui/view/bgm/SelectTaggedBGMMusicFragment |
|入口|com.story.ai.biz.ugc.page.picture_viewer.PictureViewerActivity|[342](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L342)|命中| ugc_picture_viewer_fragment  ·   |
|入口|com.story.ai.biz.ugc.ui.view.UGCEditEntryActivity|[343](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L343)|命中| ugc_edit_entry_activity  ·  biz/ugc/page/auto_creator/AutoCreatorActivity、biz/ugc/ui/UGCBizBaseActivity、biz/ugc/ui/contract/UGCEditEntryEffects$ShowIntelligentStoryMaxCountDialog、biz/ugc/ui/contract/|
|入口|com.story.ai.biz.ugc.page.auto_creator.AutoCreatorActivity|[344](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L344)|命中| ugc_auto_creator_done、ugc_auto_creator_fragment  ·  biz/ugc/ui/UGCBizBaseActivity、biz/ugccommon/activity/UGCBaseActivity |
|入口|com.story.ai.biz.ugc.page.storyconfig.StoryConfigInfoActivity|[345](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L345)|命中| ugc_activity_story_config_info  ·  biz/ugc/ui/UGCBizBaseActivity、biz/ugccommon/activity/UGCBaseActivity |
|入口|com.story.ai.biz.ugc.page.playground.UGCPlaygroundActivity|[346](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L346)|命中| ugc_playground_activity  ·  biz/ugc/ui/view/UGCPublishBaseActivity、biz/ugccommon/activity/UGCBaseActivity |
|入口|com.story.ai.biz.ugc.ui.view.RolePreviewActivity|[347](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L347)|命中| ugc_common_text_edit_view、ugc_image_edit_view、ugc_role_preview  ·  biz/ugc/databinding/UgcImageEditViewBinding、biz/ugc_common/databinding/UgcCommonTextEditViewBinding、biz/ugccommon/activity/UGCBaseAc|
|入口|com.story.ai.biz.ugc.page.edit.UGCVoiceEditActivity|[348](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L348)|命中| ugc_voice_edit_activity  ·  biz/ugc/ui/view/VoicePublicDialogFragment |
|入口|com.story.ai.biz.ugc.page.language.UGCPickLanguageActivity|[349](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L349)|命中| ugc_voice_language_pick  ·   |
|入口|com.story.ai.biz.ugc.ui.view.ImportRoleListActivity|[350](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L350)|命中| ugc_import_role_list_activity  ·  biz/ugccommon/activity/UGCBaseActivity |
|入口|com.story.ai.biz.ugc.ui.card.common.BotMoreSettingsActivity|[351](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L351)|命中| ugc_edit_more_settings_layout  ·  biz/ugc/ui/UGCBizBaseActivity、biz/ugccommon/activity/UGCBaseActivity |
|入口|com.story.ai.biz.ugc.dialoguechoose.DialogueChooseActivity|[352](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L352)|命中| layout_choose_dialog  ·   |
|入口|com.story.ai.biz.ugc.collaboratephoto.generate.CollaboratePhotoGenImgActivity|[353](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L353)|命中| collaborate_photo_gen_img_activity  ·  biz/ugc/collaboratephoto/generate/CollaboratePhotoGenImageFragment |
|入口|com.story.ai.biz.ugc_agent.UGCAgentActivity|[354](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L354)|命中| ugc_agent_main_activity_layout  ·  biz/ugc_agent/container/UGCAgentContainerFragment、biz/ugccommon/activity/UGCBaseActivity |
|入口|com.story.ai.biz.update.MainlandUpdateDialogActivity|[355](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L355)|命中| update_dialog_activity  ·   |
|入口|com.story.ai.biz.web.WebActivity|[356](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L356)|命中| activity_web  ·  biz/web/WebFragment |
|入口|com.story.ai.biz.game_common.memory.BotMemoryActivity|[357](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L357)|命中| game_common_memory_detail_layout、game_common_memory_loading_view  ·  biz/game_common/databinding/GameCommonMemoryLoadingViewBinding、biz/game_common/memory/view/MemoryVipGuideDialog |
|入口|com.story.ai.biz.game_common.pagetransfer.GamePlayEntryActivity|[358](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L358)|命中| 未命中  ·  biz/game_common/pagetransfer/BaseEntryActivity、biz/game_common/pagetransfer/EmptyActivityViewBinding |
|入口|com.story.ai.biz.game_common.pagetransfer.MxChatEntryActivity|[359](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L359)|命中| 未命中  ·  biz/game_common/pagetransfer/BaseEntryActivity |
|入口|com.story.ai.biz.game_common.pagetransfer.InnerFlowTransferActivity|[360](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L360)|命中| 未命中  ·  biz/game_common/pagetransfer/BaseEntryActivity |
|入口|com.story.ai.biz.game_common.widget.image_gen.detail.view.ImageGenerateDetailActivity|[361](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L361)|命中| game_common_activity_image_generate_detail  ·   |
|入口|com.story.ai.biz.components.activity.TransparentActivity|[362](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L362)|命中| activity_transparent  ·   |
|入口|com.story.ai.biz.components.picture_viewer.preview.PreviewPhotoHostActivity|[363](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L363)|命中| 未命中  ·  biz/components/picture_viewer/preview/PreviewPhotoViewerDialog |
|入口|com.story.ai.biz.components.videopreview.VideoPreviewActivity|[364](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L364)|命中| 未命中  ·   |
|入口|com.story.ai.biz.ugccommon.entrance_v2.UGCCreateEntranceV2Activity|[365](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L365)|命中| ugc_common_create_entrance_activity  ·  biz/ugccommon/activity/UGCBaseActivity |
|入口|com.story.ai.biz.ugccommon.entrance_v2.detail.TemplateListDetailActivity|[366](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L366)|命中| ugc_common_template_list_detail_activity  ·  biz/ugccommon/activity/UGCBaseActivity |
|入口|com.story.ai.biz.privacy.newplan.MainProcessPrivacyAgreeActivity|[367](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L367)|命中| privacy_agreement  ·  biz/privacy/newplan/SubProcessPrivacyTransferActivity |
|入口|com.story.ai.biz.privacy.newplan.MainProcessPolicyPreviewActivity|[368](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L368)|命中| 未命中  ·  biz/privacy/base/BaseWebPolicyActivity |
|入口|com.story.ai.biz.privacy.newplan.SubProcessPrivacyTransferActivity|[369](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L369)|命中| 未命中  ·   |
|入口|com.story.ai.saas.CatboxLiveContainerActivity|[370](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L370)|命中| saas_sdk_live_container  ·   |
|布局|activity_character_setting|[376](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L376)|命中|状态：移除 character_mix_voice；移除 load_state_view|
|布局|activity_debug_panel|[382](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L382)|命中|状态：未见显式分支，见属性与代码|
|布局|activity_history|[388](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L388)|命中|状态：未见显式分支，见属性与代码|
|布局|activity_interactive_msg|[394](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L394)|命中|状态：未见显式分支，见属性与代码|
|布局|activity_login|[400](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L400)|命中|状态：未见显式分支，见属性与代码|
|布局|activity_probit|[406](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L406)|命中|状态：未见显式分支，见属性与代码|
|布局|activity_setting|[412](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L412)|命中|状态：未见显式分支，见属性与代码|
|布局|activity_transparent|[418](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L418)|命中|状态：未见显式分支，见属性与代码|
|布局|activity_ui_game_play|[424](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L424)|命中|状态：未见显式分支，见属性与代码|
|布局|activity_video_preview_layout|[430](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L430)|命中|状态：未见显式分支，见属性与代码|
|布局|activity_web|[436](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L436)|命中|状态：未见显式分支，见属性与代码|
|布局|ad_draw_bottom_btn_container|[442](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L442)|命中|状态：移除 tv_origin_back_chat；移除 ll_watch_more_task_wrapper；移除 ll_video_wrapper；移除 tv_task_desc|
|布局|ad_draw_dialog_retention_layout|[448](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L448)|命中|状态：未见显式分支，见属性与代码|
|布局|ad_draw_reward_video_page_layout|[454](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L454)|命中|状态：移除 ll_loading_wrapper|
|布局|app_update_force_progress_dialog|[460](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L460)|命中|状态：tvDialogCancel 状态表 @drawable/bg_update_bottom_button|
|布局|assets_manager_memory_gen_img_activity|[466](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L466)|命中|状态：未见显式分支，见属性与代码|
|布局|assets_memory_card_item_layout_v2|[472](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L472)|命中|状态：移除 cover_placeholder_container；移除 lottie_cover_loading；移除 iv_cover_fail；移除 tv_using_tag；移除 ll_dynamic_tag|
|布局|assets_memory_load_more_loading|[478](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L478)|命中|状态：未见显式分支，见属性与代码|
|布局|assets_memory_loading_view|[484](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L484)|命中|状态：未见显式分支，见属性与代码|
|布局|assets_memory_snapshot_dialog_layout_v2|[490](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L490)|命中|状态：移除 empty_view|
|布局|bg_uiloadingdialog|[496](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L496)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_activity_reply|[502](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L502)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_chat_avg_fragment_layout|[508](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L508)|命中|状态：移除 layout_introduction|
|布局|bot_chat_story_heart_lazy|[514](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L514)|命中|状态：移除 story_heart_view|
|布局|bot_fragment_im_bot|[520](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L520)|命中|状态：移除 it_mask|
|布局|bot_game_load_view|[526](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L526)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_login_engine_retry|[532](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L532)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_partner_activity_bot_change|[538](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L538)|命中|状态：移除 load_state_view|
|布局|bot_partner_bot_item_call_tips|[544](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L544)|命中|状态：移除 bottom_padding|
|布局|bot_partner_bot_item_llm_summary_chat|[550](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L550)|命中|状态：移除 iv_selected；移除 expand_collapse_icon；移除 icon_like_lottie；移除 icon_message_error；移除 chat_bottom_action_bar；移除 btn_to_publish|
|布局|bot_partner_bot_item_npc_chat|[556](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L556)|命中|状态：移除 iv_selected；移除 icon_like_lottie；移除 icon_message_error；移除 chat_bottom_action_bar；移除 btn_summary|
|布局|bot_partner_bot_item_placeholder_chat|[562](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L562)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_partner_bot_item_player_chat|[568](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L568)|命中|状态：移除 iv_selected；移除 icon_message_error|
|布局|bot_partner_bot_item_setting_update|[574](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L574)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_partner_bot_item_summary_chat|[580](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L580)|命中|状态：移除 iv_selected|
|布局|bot_partner_bot_widget_chat_list|[586](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L586)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_partner_fragment_chat_avg|[592](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L592)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_partner_fragment_chat_im|[598](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L598)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_partner_fragment_container|[604](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L604)|命中|状态：移除 iv_right_btn；移除 tv_title；移除 iv_audio_switch；移除 iv_input_history；移除 iv_back_track|
|布局|bot_partner_fragment_pre_selecting_partner_list|[610](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L610)|命中|状态：移除 load_state_view|
|布局|bot_partner_item_bot_change|[616](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L616)|命中|状态：iv_select 状态表 @drawable/bot_partner_selector_bot_select_status|
|布局|bot_partner_item_npc_chat|[622](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L622)|命中|状态：移除 iv_selected；移除 icon_like_lottie；移除 icon_message_error；移除 icon_inspiration；移除 fl_message_hint_area；移除 inspiration_view|
|布局|bot_partner_item_placeholder_chat|[628](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L628)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_partner_item_player_chat|[634](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L634)|命中|状态：移除 iv_selected；移除 icon_message_error|
|布局|bot_partner_layout_avg_npc_saying|[640](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L640)|命中|状态：移除 loaded_failure_view|
|布局|bot_partner_layout_avg_player_saying|[646](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L646)|命中|状态：移除 iv_message_status|
|布局|bot_partner_layout_choice|[652](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L652)|命中|状态：移除 loaded_failure_view；移除 single_option_view；移除 multi_option_view；移除 skip_widget|
|布局|bot_partner_layout_creating_mode|[658](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L658)|命中|状态：移除 bcg_view|
|布局|bot_partner_layout_debug_activity|[664](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L664)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_partner_layout_player_saying|[670](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L670)|命中|状态：移除 iv_message_status|
|布局|bot_partner_widget_im_chat_list|[676](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L676)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_partner_widget_opening_remark|[682](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L682)|命中|状态：移除 lottie_view；移除 failure_view|
|布局|bot_partner_widget_review_not_passed|[688](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L688)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_related_story_ban_creator|[694](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L694)|命中|状态：storyCheckBox 状态表 @drawable/ui_black_solid_checkbox|
|布局|bot_related_story_list_header|[700](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L700)|命中|状态：移除 managerStoryBtn|
|布局|bot_related_story_list_layout|[706](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L706)|命中|状态：移除 deleteStoryWrapper；storyCheckBox 状态表 @drawable/ui_trans_solid_checkbox；delRelatedStoryBtn 状态表 @drawable/ui_components_yellow_button_drawable；移除 loading|
|布局|bot_widget_chat_list|[712](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L712)|命中|状态：未见显式分支，见属性与代码|
|布局|bot_widget_im_top_mask|[718](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L718)|命中|状态：未见显式分支，见属性与代码|
|布局|botchat_activity_delete|[724](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L724)|命中|状态：delete 状态表 @color/botchat_delete_button_text_color；delete 状态表 @drawable/botchat_delete_button_background；移除 loading|
|布局|botchat_activity_new_bot_setting|[730](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L730)|命中|状态：移除 bot_setting_container；移除 special_setting_container；移除 load_state_view|
|布局|botchat_ad_lock_countdown_layout|[736](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L736)|命中|状态：未见显式分支，见属性与代码|
|布局|botchat_fragment_foreground|[742](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L742)|命中|状态：未见显式分支，见属性与代码|
|布局|botchat_fullscreen_ads_wrapper_layout|[748](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L748)|命中|状态：未见显式分支，见属性与代码|
|布局|botchat_item_replay_new_npc|[754](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L754)|命中|状态：移除 iv_selected|
|布局|botchat_layout_avg_bottom_common_tips|[760](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L760)|命中|状态：未见显式分支，见属性与代码|
|布局|botchat_layout_bot_setting_disable|[766](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L766)|命中|状态：未见显式分支，见属性与代码|
|布局|botchat_layout_commercial_session_message_widget|[772](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L772)|命中|状态：移除 botchat_commercial_avatar_space；延迟 botchat_commercial_message_status_area|
|布局|botchat_layout_foreground_creator_skin|[778](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L778)|命中|状态：未见显式分支，见属性与代码|
|布局|botchat_layout_special_setting_container|[784](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L784)|命中|状态：延迟 stub_editable_special_setting；延迟 stub_empty_special_setting|
|布局|botchat_layout_special_setting_stub_editable|[790](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L790)|命中|状态：移除 btn_save；移除 btn_cancel|
|布局|botchat_layout_special_setting_stub_empty|[796](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L796)|命中|状态：未见显式分支，见属性与代码|
|布局|botchat_list_item_bot_setting|[802](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L802)|命中|状态：未见显式分支，见属性与代码|
|布局|caijing_sdk_weixin_float_view|[808](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L808)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_cell_card_header_footer_layout|[814](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L814)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_cell_card_root_layout|[820](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L820)|命中|状态：延迟 header_view；延迟 footer_view|
|布局|chat_max_root_fragment_layout|[826](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L826)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_mx_chat_list_layout|[832](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L832)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_all_root_layout|[838](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L838)|命中|状态：移除 im_background；移除 loading_view|
|布局|chat_perform_avg_npc_item_layout|[844](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L844)|命中|状态：移除 ll_continue|
|布局|chat_perform_avg_root_layout|[850](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L850)|命中|状态：移除 layout_conversation_title；移除 tv_ending_title|
|布局|chat_perform_brief_layout|[856](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L856)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_cell_chaptertarget|[862](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L862)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_cell_chaptertarget_with_selection|[868](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L868)|命中|状态：移除 iv_im_selected；移除 tv_tail_hint|
|布局|chat_perform_cell_ending|[874](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L874)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_cell_ending_with_selection|[880](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L880)|命中|状态：移除 iv_im_selected；移除 tv_tail_hint|
|布局|chat_perform_cell_narration|[886](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L886)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_cell_narration_with_selection|[892](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L892)|命中|状态：移除 dsv_group_view2；移除 iv_im_selected；移除 tv_tail_hint|
|布局|chat_perform_cell_npc|[898](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L898)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_cell_npc_with_selection|[904](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L904)|命中|状态：移除 dsv_group_view2；移除 iv_im_selected；移除 tv_tail_hint|
|布局|chat_perform_cell_openingremarks|[910](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L910)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_cell_openingremarks_with_selection|[916](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L916)|命中|状态：移除 dsv_group_view2；移除 iv_im_selected；移除 tv_tail_hint|
|布局|chat_perform_cell_player_image_with_selection|[922](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L922)|命中|状态：移除 iv_im_selected；移除 tv_tail_hint|
|布局|chat_perform_cell_player_saying|[928](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L928)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_cell_player_saying_image|[934](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L934)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_cell_player_with_selection|[940](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L940)|命中|状态：移除 iv_im_selected；移除 tv_tail_hint|
|布局|chat_perform_cell_summary|[946](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L946)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_cell_summary_with_selection|[952](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L952)|命中|状态：移除 iv_im_selected；移除 tv_tail_hint|
|布局|chat_perform_fragment_background_layout|[958](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L958)|命中|状态：移除 iv_full_mask；移除 iv_ending_mask；移除 view_story_ending_card；移除 ll_bottom_mask|
|布局|chat_perform_im_chat_ending_item_layout|[964](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L964)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_im_chat_target_item_layout|[970](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L970)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_im_npc_item_layout|[976](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L976)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_im_placeholder_item_layout|[982](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L982)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_im_player_item_layout|[988](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L988)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_im_root_layout|[994](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L994)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_im_summary_item_layout|[1000](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1000)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_layout_conversation_title|[1006](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1006)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_layout_edit_title|[1012](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1012)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_layout_image_error|[1018](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1018)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_layout_share_activity|[1024](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1024)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_layout_share_fragment|[1030](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1030)|命中|状态：移除 btn_share_cvs；移除 ll_btns_space；移除 btn_share_video|
|布局|chat_perform_layout_share_info_bar|[1036](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1036)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_new_brief_layout|[1042](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1042)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_new_goal_layout|[1048](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1048)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_share_im_list|[1054](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1054)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_widget_im_avatar|[1060](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1060)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_widget_im_list|[1066](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1066)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_widget_im_receive_content|[1072](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1072)|命中|状态：移除 name_wrap；移除 name_wrap_corner；移除 ll_modified_tips；移除 ll_continue|
|布局|chat_perform_widget_im_send_content|[1078](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1078)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_widget_select_below|[1084](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1084)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_perform_widget_spannable_string_content|[1090](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1090)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_share_activity_dialogue_video_sharing|[1096](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1096)|命中|状态：移除 iv_tmp_video_play；移除 progress_view|
|布局|chat_share_activity_opening_remark_video_sharing|[1102](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1102)|命中|状态：移除 progress_view|
|布局|chat_share_choose_item_view|[1108](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1108)|命中|状态：移除 tag|
|布局|chat_share_long_img_share_dialog|[1114](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1114)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_share_media_type_choose_dialog_layout|[1120](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1120)|命中|状态：未见显式分支，见属性与代码|
|布局|chat_share_view_video_task_progress|[1126](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1126)|命中|状态：未见显式分支，见属性与代码|
|布局|collaborate_photo_gen_img_activity|[1132](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1132)|命中|状态：未见显式分支，见属性与代码|
|布局|comment_growth_tag_dialog|[1138](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1138)|命中|状态：未见显式分支，见属性与代码|
|布局|comment_input_dialog|[1144](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1144)|命中|状态：移除 img_comment_send|
|布局|comment_item_actions_dialog_layout|[1150](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1150)|命中|状态：未见显式分支，见属性与代码|
|布局|comment_layout_comment_disable_view|[1156](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1156)|命中|状态：未见显式分支，见属性与代码|
|布局|comment_list_child_item_layout|[1162](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1162)|命中|状态：未见显式分支，见属性与代码|
|布局|comment_list_expand_collapse_item_layout|[1168](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1168)|命中|状态：移除 ll_expand；移除 ll_loading|
|布局|comment_list_item_layout|[1174](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1174)|命中|状态：未见显式分支，见属性与代码|
|布局|comment_list_item_like_layout|[1180](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1180)|命中|状态：移除 lottie_like_anim|
|布局|comment_list_refresh_footer|[1186](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1186)|命中|状态：未见显式分支，见属性与代码|
|布局|comment_loading_layout|[1192](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1192)|命中|状态：移除 view_with_bg；移除 view_without_bg|
|布局|comment_panel_layout|[1198](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1198)|命中|状态：移除 ll_empty_view；移除 comment_disable_view|
|布局|commercial_common_biz_pay_error_noti_layout|[1204](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1204)|命中|状态：移除 ll_click_btn_wrapper|
|布局|commercial_common_biz_quota_available_button|[1210](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1210)|命中|状态：未见显式分支，见属性与代码|
|布局|commercial_common_biz_quota_available_dialog_layout|[1216](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1216)|命中|状态：未见显式分支，见属性与代码|
|布局|commercial_common_biz_quota_unavailable_button|[1222](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1222)|命中|状态：未见显式分支，见属性与代码|
|布局|commercial_common_biz_quota_unavailable_dialog_layout|[1228](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1228)|命中|状态：未见显式分支，见属性与代码|
|布局|common_loading_btn_layout|[1234](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1234)|命中|状态：未见显式分支，见属性与代码|
|布局|common_recent_remove_pop_win|[1240](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1240)|命中|状态：未见显式分支，见属性与代码|
|布局|components_common_biz_edit_photo_viewer_dialog_layout|[1246](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1246)|命中|状态：移除 tv_regen_photo；移除 tv_action；移除 rll_download；移除 iv_edt_img；移除 iv_more；btn_check_radio 状态表 @drawable/components_common_biz_bg_pic_style_radio_button；移除 tv_set_chat_layout；移除 loadingProcess|
|布局|components_common_biz_gen_img_card|[1252](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1252)|命中|状态：移除 tv_risk_tips；移除 errTipsLayout；移除 loadingPercentLayout|
|布局|components_common_biz_gen_img_fragment|[1258](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1258)|命中|状态：移除 ll_btns；移除 loading_progress|
|布局|components_common_biz_image_view_item|[1264](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1264)|命中|状态：移除 tv_risk_tips；移除 big_image_retry_view|
|布局|components_common_biz_view_growth_bubble|[1270](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1270)|命中|状态：移除 view_growth_divider；移除 tv_growth_extend；移除 iv_growth_next|
|布局|components_common_video_item|[1276](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1276)|命中|状态：未见显式分支，见属性与代码|
|布局|create_voice_agreement_fragment|[1282](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1282)|命中|状态：占位 gradient_bg|
|布局|create_voice_container|[1288](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1288)|命中|状态：未见显式分支，见属性与代码|
|布局|create_voice_fragment|[1294](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1294)|命中|状态：移除 loading|
|布局|dialog_account_data_communication|[1300](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1300)|命中|状态：未见显式分支，见属性与代码|
|布局|dialog_account_login_loading|[1306](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1306)|命中|状态：未见显式分支，见属性与代码|
|布局|dialog_cert_age_gate|[1312](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1312)|命中|状态：占位 close_icon|
|布局|dialog_common_detail_charactor_item|[1318](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1318)|命中|状态：移除 img_im_icon|
|布局|dialog_common_detail_story_item|[1324](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1324)|命中|状态：移除 storyCheckBox；storyCheckBox 状态表 @drawable/ui_trans_solid_checkbox；移除 creatorName|
|布局|dialog_custom_view_age_gate|[1330](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1330)|命中|状态：未见显式分支，见属性与代码|
|布局|dialog_dialogue_dislike_reason|[1336](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1336)|命中|状态：移除 iv_delete；移除 tv_input_length；移除 tv_desc|
|布局|dialog_feedback|[1342](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1342)|命中|状态：未见显式分支，见属性与代码|
|布局|dialog_game_item|[1348](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1348)|命中|状态：未见显式分支，见属性与代码|
|布局|dialog_game_load_saving|[1354](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1354)|命中|状态：未见显式分支，见属性与代码|
|布局|dialog_game_reload|[1360](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1360)|命中|状态：未见显式分支，见属性与代码|
|布局|dialog_loading|[1366](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1366)|命中|状态：未见显式分支，见属性与代码|
|布局|dialog_loading_v2|[1372](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1372)|命中|状态：移除 tv_msg|
|布局|dialog_new_age_gate|[1378](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1378)|命中|状态：未见显式分支，见属性与代码|
|布局|dialog_personal_info_protection|[1384](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1384)|命中|状态：gradient_bg 状态表 @drawable/personal_info_protection_gradient_bg|
|布局|dialog_personal_info_protection_ly|[1390](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1390)|命中|状态：gradient_bg 状态表 @drawable/personal_info_protection_gradient_bg|
|布局|drama_dialog_drama_group_select|[1396](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1396)|命中|状态：未见显式分支，见属性与代码|
|布局|drama_dialog_drama_group_select_episode_item|[1402](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1402)|命中|状态：移除 lav_playing|
|布局|drama_dialog_drama_group_select_index_item|[1408](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1408)|命中|状态：tv_index 状态表 @drawable/drama_group_select_index_bg|
|布局|drama_dialog_drama_group_select_interactive_episode_item|[1414](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1414)|命中|状态：占位 iv_cover；占位 view_cover_mask；移除 iv_lock；移除 lav_playing；移除 tv_choose|
|布局|drama_dialog_drama_selection|[1420](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1420)|命中|状态：未见显式分支，见属性与代码|
|布局|drama_dialog_drama_selection_item_layout|[1426](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1426)|命中|状态：未见显式分支，见属性与代码|
|布局|drama_fragment_container_play|[1432](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1432)|命中|状态：未见显式分支，见属性与代码|
|布局|drama_fragment_container_root|[1438](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1438)|命中|状态：移除 interactive_container；移除 load_state_view|
|布局|drama_fragment_single_page|[1444](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1444)|命中|状态：未见显式分支，见属性与代码|
|布局|drama_item_interactive_branch_video|[1450](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1450)|命中|状态：未见显式分支，见属性与代码|
|布局|drama_item_interactive_direction|[1456](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1456)|命中|状态：移除 lock_icon|
|布局|drama_item_interactive_preview_direction|[1462](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1462)|命中|状态：未见显式分支，见属性与代码|
|布局|drama_item_interactive_relay_option|[1468](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1468)|命中|状态：移除 relay_option_progress；移除 relay_edit_icon；移除 relay_card_tag；移除 relay_loading|
|布局|drama_layout_go_chat|[1474](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1474)|命中|状态：移除 ConstraintLayout|
|布局|drama_layout_interactive|[1480](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1480)|命中|状态：移除 FrameLayout；移除 preview_branch_radial_overlay；移除 relay_tail_overlay；移除 preview_widget_container；移除 relay_tail_widget_container；移除 branch_widget_container；移除 branch_video_widget_container；移除 branc|
|布局|drama_layout_interactive_branch|[1486](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1486)|命中|状态：未见显式分支，见属性与代码|
|布局|drama_layout_interactive_branch_video|[1492](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1492)|命中|状态：未见显式分支，见属性与代码|
|布局|drama_layout_interactive_branch_video_end|[1498](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1498)|命中|状态：透明度 View 0.5；透明度 View 0.5；透明度 View 0.5；透明度 View 0.5；移除 branch_video_end_mark_top；透明度 branch_video_end_description 0.55|
|布局|drama_layout_interactive_preview|[1504](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1504)|命中|状态：未见显式分支，见属性与代码|
|布局|drama_layout_interactive_relay_tail|[1510](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1510)|命中|状态：移除 relay_title；移除 relay_footer；移除 relay_footer_hint；移除 relay_footer_divider；移除 relay_footer_link；移除 relay_footer_link_text|
|布局|drama_layout_root_bottom_action_area|[1516](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1516)|命中|状态：移除 danmaku_bottom_input_container|
|布局|drama_layout_root_bottom_video_tool_bar_with_feed|[1522](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1522)|命中|状态：延迟 ll_video_time_wrapper_stub；占位 tv_countdown；延迟 go_chat_entry_stub|
|布局|drama_layout_root_bottom_video_tool_bar_with_secondary|[1528](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1528)|命中|状态：移除 ll_video_time_wrapper；占位 tv_countdown；移除 go_chat_entry|
|布局|drama_layout_video_story_source_anchor|[1534](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1534)|命中|状态：移除 tv_source_emoji|
|布局|drama_layout_video_time_wrapper|[1540](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1540)|命中|状态：移除 LinearLayout|
|布局|dynamic_card_common_biz_layout_container_receive|[1546](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1546)|命中|状态：移除 avatar_view；延迟 message_status_area|
|布局|dynamic_card_common_biz_layout_container_send|[1552](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1552)|命中|状态：延迟 message_status_area|
|布局|feed_component_layout_viewpager_container|[1558](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1558)|命中|状态：延迟 viewstub_global_loading；延迟 viewstub_empty；延迟 viewstub_error|
|布局|fragment_ads_bot_chat_avg|[1564](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1564)|命中|状态：移除 layout_introduction；移除 fl_feed_wrapper|
|布局|fragment_ads_bot_game_view|[1570](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1570)|命中|状态：移除 layout_tips_state；移除 fragment_container_debug_panel；移除 loading_view|
|布局|fragment_background|[1576](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1576)|命中|状态：移除 iv_full_mask|
|布局|fragment_bot_game_view|[1582](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1582)|命中|状态：移除 shadow_view_container；移除 im_background；移除 layout_tips_state；移除 expanded_status_host；延迟 story_heart_stub；移除 fragment_container_debug_panel；移除 loading_view；移除 dialogue_snapshot_float_slot|
|布局|fragment_bot_game_view_feed_light|[1588](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1588)|命中|状态：移除 shadow_view_container；移除 im_background；移除 layout_tips_state；移除 expanded_status_host；延迟 story_heart_stub；移除 fragment_container_debug_panel；移除 loading_view；移除 dialogue_snapshot_float_slot|
|布局|fragment_bot_real_time_call|[1594](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1594)|命中|状态：占位 ave_realtime_audio_data；移除 tv_interrupt|
|布局|fragment_bot_replay_dialog|[1600](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1600)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_chat_replay_dialog|[1606](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1606)|命中|状态：移除 tv_back_to_prev_point|
|布局|fragment_country_picker|[1612](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1612)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_country_picker_header|[1618](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1618)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_country_picker_item|[1624](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1624)|命中|状态：ConstraintLayout 状态表 @drawable/bg_account_button_country_code|
|布局|fragment_debug_chat|[1630](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1630)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_dislike_feedback_dialog|[1636](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1636)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_feed_item_card|[1642](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1642)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_fullscreen_ads_bot_game_view|[1648](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1648)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_history|[1654](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1654)|命中|状态：移除 fl_loading；移除 ll_error|
|布局|fragment_history_list|[1660](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1660)|命中|状态：移除 fl_center_loading|
|布局|fragment_like_chat|[1666](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1666)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_login_center|[1672](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1672)|命中|状态：移除 login_top_note；移除 other_phone_login_button；select_privacy_circle_view 状态表 @drawable/login_select_circle_view|
|布局|fragment_login_center_button_item|[1678](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1678)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_longpress_feedback_dialog|[1684](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1684)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_main_bot_avg|[1690](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1690)|命中|状态：移除 tv_countdown_text；移除 tv_message_tips；移除 layout_introduction|
|布局|fragment_main_bot_game_root|[1696](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1696)|命中|状态：移除 im_background；移除 layout_tips_state；移除 fragment_container_debug_panel；移除 loading_view|
|布局|fragment_main_bot_im|[1702](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1702)|命中|状态：移除 it_mask|
|布局|fragment_model_training_settings|[1708](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1708)|命中|状态：移除 ust_model_training_content|
|布局|fragment_onekey_login|[1714](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1714)|命中|状态：select_privacy_circle_view 状态表 @drawable/login_select_circle_view|
|布局|fragment_phone_number|[1720](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1720)|命中|状态：占位 iv_clear；禁用 button_send；占位 lottie_view|
|布局|fragment_recent|[1726](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1726)|命中|状态：延迟 empty_creator_tips|
|布局|fragment_recent_chat|[1732](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1732)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_setting_about|[1738](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1738)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_setting_account|[1744](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1744)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_setting_center|[1750](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1750)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_setting_privacy|[1756](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1756)|命中|状态：tv_clipboard_title 状态表 @drawable/item_selector；移除 cv_personalization_switcher；itv_personalization_service 状态表 @drawable/item_selector；移除 ust_personalization_service_content；itv_model_training_setti|
|布局|fragment_single_page_innerflow_item_card|[1762](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1762)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_verification_code|[1768](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1768)|命中|状态：tv_count_down 状态表 @drawable/resend_text_color；禁用 button_login；占位 lottie_view|
|布局|fragment_video_preview_layout|[1774](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1774)|命中|状态：移除 loadingProcess|
|布局|fragment_web|[1780](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1780)|命中|状态：未见显式分支，见属性与代码|
|布局|fragment_whole_story_intro|[1786](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1786)|命中|状态：移除 title；移除 avatar_container|
|布局|game_activity_reply|[1792](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1792)|命中|状态：未见显式分支，见属性与代码|
|布局|game_anchor_common_biz_detail_card|[1798](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1798)|命中|状态：未见显式分支，见属性与代码|
|布局|game_anchor_common_biz_feed_card|[1804](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1804)|命中|状态：移除 diver_feed_card_suffix；移除 tv_feed_card_suffix|
|布局|game_anchor_common_biz_old_template_card|[1810](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1810)|命中|状态：未见显式分支，见属性与代码|
|布局|game_anchor_common_biz_story_target|[1816](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1816)|命中|状态：移除 story_target_desc_shrink；移除 story_target_desc_expanded；透明度 story_target_desc_expanded 0.0；移除 story_target_countdown_divider；移除 story_target_countdown；移除 story_target_toggle_btn|
|布局|game_anchor_common_icon_one_text_card|[1822](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1822)|命中|状态：未见显式分支，见属性与代码|
|布局|game_bot_options_layout|[1828](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1828)|命中|状态：未见显式分支，见属性与代码|
|布局|game_bot_view_game_avg_ending_card_layout|[1834](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1834)|命中|状态：移除 ll_content_wrapper|
|布局|game_bot_view_game_im_ending_card_layout|[1840](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1840)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_activity_base_inner_flow|[1846](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1846)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_activity_image_generate_detail|[1852](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1852)|命中|状态：占位 iv_loading；占位 tv_loading_percent；占位 sdv；占位 ll_ai_watermark；占位 tv_title；占位 tv_detail|
|布局|game_common_album_dialog|[1858](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1858)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_avg_reused_conv_common_bubble_layout|[1864](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1864)|命中|状态：移除 click_tips_mask_layer_text；移除 ll_continue|
|布局|game_common_avg_reused_npc_item_layout|[1870](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1870)|命中|状态：移除 click_tips_mask_layer_text；移除 ll_continue；移除 iv_message_status|
|布局|game_common_base_panel_layout|[1876](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1876)|命中|状态：移除 companion_space_video_player；移除 tv_ai_risk_tips；移除 cl_companion_space_entry；移除 growth_character_state_layout；移除 fl_growth_bubble_host；移除 character_state_layout；移除 fl_bottom_container；占位 ai_gener|
|布局|game_common_base_portrait_bg_layout|[1882](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1882)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_bot_item_call_tips|[1888](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1888)|命中|状态：移除 bottom_padding|
|布局|game_common_bottom_action_item_view|[1894](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1894)|命中|状态：移除 red_dot_view|
|布局|game_common_character_item_layout|[1900](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1900)|命中|状态：view_selelct_bg 状态表 @drawable/game_common_character_avartar_bg|
|布局|game_common_character_list_dialog|[1906](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1906)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_character_list_item_layout|[1912](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1912)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_chat_item_bottombar|[1918](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1918)|命中|状态：移除 bar_regenerate_icon；移除 bar_inspiration_icon|
|布局|game_common_chatmodel_selected_dialog_layout|[1924](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1924)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_chatmodel_selected_item_layout|[1930](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1930)|命中|状态：移除 tv_beta_tag；移除 tv_cost_tag；移除 ll_badge；移除 img_vip_before_badge；img_selected 状态表 @drawable/game_common_chat_model_choose_icon|
|布局|game_common_chatmodel_vip_entrance_item_layout|[1936](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1936)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_conversation_list_dialog_footer|[1942](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1942)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_conversation_panel_content_layout|[1948](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1948)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_custom_title_view_layout|[1954](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1954)|命中|状态：移除 tv_all；移除 red_dot_view|
|布局|game_common_dialog_debug_chapter_panel|[1960](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1960)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_empty_loading_widget_layout|[1966](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1966)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_feed_ad_card|[1972](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1972)|命中|状态：移除 fl_retry_container|
|布局|game_common_form_story_card_view|[1978](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1978)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_fragment_base_inner_flow|[1984](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1984)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_fragment_conversation_list_bottom_dialog|[1990](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1990)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_fragment_dialog_style|[1996](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L1996)|命中|状态：移除 lottie_loading；移除 layout_error；移除 layout_normal|
|布局|game_common_game_container|[2002](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2002)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_header_item_placeholder_chat|[2008](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2008)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_history_item_layout|[2014](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2014)|命中|状态：移除 img_loading_view|
|布局|game_common_im_item_new_npc|[2020](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2020)|命中|状态：移除 iv_selected；移除 link_view；移除 markdown_saying_container；移除 icon_like_lottie；移除 icon_message_error；移除 icon_inspiration；移除 bot_bottom_bar；移除 fl_message_hint_area；移除 inspiration_view|
|布局|game_common_image_input_container|[2026](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2026)|命中|状态：移除 pb_loading|
|布局|game_common_image_msg_item|[2032](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2032)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_include_style_error|[2038](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2038)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_include_style_normal|[2044](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2044)|命中|状态：移除 fl_option_list|
|布局|game_common_item_chat_ending|[2050](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2050)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_item_image_player_chat|[2056](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2056)|命中|状态：移除 iv_selected；移除 icon_message_error；移除 send_img_loading|
|布局|game_common_item_option_layout|[2062](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2062)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_item_player_chat|[2068](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2068)|命中|状态：移除 fl_selected_content；移除 iv_selected；移除 icon_message_error；延迟 dialogue_snapshot_media_slot|
|布局|game_common_item_setting_update|[2074](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2074)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_item_simple_tips|[2080](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2080)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_item_summary_chat|[2086](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2086)|命中|状态：移除 iv_selected|
|布局|game_common_item_summary_with_avatar_chat|[2092](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2092)|命中|状态：移除 iv_im_selected；移除 selected_placeholder；移除 iv_selected；移除 share_top_placeholder；移除 share_bottom_placeholder|
|布局|game_common_layout_asr_anim|[2098](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2098)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_audio_card_widget|[2104](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2104)|命中|状态：移除 avatar_view；移除 unread_dot；延迟 message_status_area；移除 ll_bubble_content_container|
|布局|game_common_layout_author_area|[2110](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2110)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_chat_chard_content_link_area|[2116](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2116)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_chat_chard_deep_think_area|[2122](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2122)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_content_input_edit_view_v2|[2128](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2128)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_content_input_view_action_bar|[2134](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2134)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_content_input_view_action_item|[2140](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2140)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_content_input_view_conversation_layout|[2146](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2146)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_content_input_view_input_layout_v2|[2152](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2152)|命中|状态：移除 input_layout_img_container；占位 input_layout_send_img_loading；移除 fl_keyboard_realtime_switcher；透明度 iv_keyboard_prepare_to_listen 1.0；iv_keyboard_prepare_to_listen 状态表 @drawable/icon_prepare_to_lis|
|布局|game_common_layout_content_input_view_options_open_layout|[2158](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2158)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_content_input_view_rtc_layout|[2164](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2164)|命中|状态：移除 ll_realtime_connecting；移除 ll_realtime_speaking；移除 tv_realtime_tap_to_interrupt|
|布局|game_common_layout_content_input_view_unavailable_layout|[2170](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2170)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_content_input_view_unusable_layout|[2176](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2176)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_content_input_view_voice_layout_v2|[2182](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2182)|命中|状态：移除 voice_open_attachment；移除 voice_open_attachment_red_dot；移除 voice_open_attachment_red_dot_with_count；移除 fl_voice_realtime_switcher；透明度 iv_voice_prepare_to_listen 1.0；iv_voice_prepare_to_listen 状态表|
|布局|game_common_layout_conversation_detail_panel|[2188](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2188)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_conversation_detail_panel_author_area|[2194](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2194)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_conversation_detail_panel_bottom_action_area|[2200](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2200)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_conversation_detail_panel_conversation_list_area|[2206](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2206)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_conversation_detail_panel_conversation_list_item|[2212](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2212)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_conversation_detail_panel_original_story_area|[2218](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2218)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_conversation_detail_panel_scroll_area|[2224](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2224)|命中|状态：移除 conversation_list_area|
|布局|game_common_layout_conversation_detail_panel_title_area|[2230](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2230)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_conversation_detail_panel_top_action_area|[2236](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2236)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_conversation_list_item|[2242](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2242)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_conversation_new_detail_panel_original_story_area|[2248](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2248)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_detail_panel_conversation_list_entrance_card|[2254](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2254)|命中|状态：移除 tv_sub_title|
|布局|game_common_layout_empty|[2260](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2260)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_image_generate_card_widget|[2266](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2266)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_image_generate_card_widget_with_avatar|[2272](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2272)|命中|状态：移除 avatar_view|
|布局|game_common_layout_image_widget|[2278](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2278)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_item_story_function|[2284](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2284)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_item_story_function_danmaku_switch|[2290](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2290)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_item_story_function_speed|[2296](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2296)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_light_story_push_session_message_widget|[2302](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2302)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_mx_chat_card_widget|[2308](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2308)|命中|状态：移除 avatar_view；移除 name_wrap；延迟 message_status_area|
|布局|game_common_layout_narration_saying|[2314](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2314)|命中|状态：延迟 icon_like_lottie；移除 bot_bottom_bar；延迟 mtl_message_tips_layout；移除 iv_message_status；移除 ll_inspiration_icon|
|布局|game_common_layout_npc_image_card_widget|[2320](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2320)|命中|状态：移除 avatar_view；延迟 message_status_area|
|布局|game_common_layout_npc_response_choice|[2326](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2326)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_panel_action_item|[2332](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2332)|命中|状态：移除 img_red_icon|
|布局|game_common_layout_receive_audio_style_widget|[2338](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2338)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_send_audio_style_widget|[2344](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2344)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_send_image_card_widget|[2350](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2350)|命中|状态：延迟 message_status_area|
|布局|game_common_layout_simple_tips|[2356](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2356)|命中|状态：移除 tv_message_sub_tips；移除 iv_message_tips_arrow|
|布局|game_common_layout_sticker_panel_refresh_footer|[2362](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2362)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_story_function|[2368](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2368)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_tips_divider_message_widget|[2374](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2374)|命中|状态：移除 bottom_padding|
|布局|game_common_layout_tips_divider_no_bg_message_widget|[2380](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2380)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_layout_tips_session_message_widget|[2386](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2386)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_light_story_dialog|[2392](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2392)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_light_story_entry|[2398](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2398)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_light_story_footer_layout|[2404](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2404)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_light_story_introduction|[2410](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2410)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_light_story_item_layout|[2416](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2416)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_list_item_debug_chapter|[2422](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2422)|命中|状态：移除 iv_selected|
|布局|game_common_main_bot_upgrade_dialog|[2428](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2428)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_memory_detail_layout|[2434](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2434)|命中|状态：移除 tv_event_empty；移除 ai_generated_watermark_empty；移除 fl_empty_wrapper|
|布局|game_common_memory_edit_item_layout|[2440](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2440)|命中|状态：移除 tv_limit|
|布局|game_common_memory_event_item_data|[2446](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2446)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_memory_event_item_title|[2452](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2452)|命中|状态：移除 ll_vip_guide_wrapper|
|布局|game_common_memory_loading_view|[2458](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2458)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_memory_profile_title_bar|[2464](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2464)|命中|状态：移除 tv_memory_modify_left_time|
|布局|game_common_menu_actions_dialog|[2470](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2470)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_menu_item_view|[2476](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2476)|命中|状态：移除 red_dot_view|
|布局|game_common_mode_style_navigation_title|[2482](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2482)|命中|状态：移除 tv_navigation_tag；移除 tv_navigation_subtitle|
|布局|game_common_mode_style_option_item_layout|[2488](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2488)|命中|状态：移除 ll_badge；移除 img_vip_tag；img_selected 状态表 @drawable/game_common_chat_model_choose_icon|
|布局|game_common_mode_style_vip_guide_layout|[2494](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2494)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_more_characters_entry|[2500](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2500)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_narration_bubble_layout|[2506](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2506)|命中|状态：移除 name_wrap_corner；移除 click_tips_mask_layer_text；移除 ll_modified_tips；移除 ll_continue|
|布局|game_common_narration_like_lazy|[2512](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2512)|命中|状态：移除 LikeAndDisLikeLottieView|
|布局|game_common_narration_message_tips_lazy|[2518](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2518)|命中|状态：移除 MessageTipsLayout；移除 ll_inspiration_bubble_layout|
|布局|game_common_new_play_mode_item|[2524](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2524)|命中|状态：ll_text_wrapper 状态表 @drawable/game_common_new_play_mode_item_icon|
|布局|game_common_new_play_mode_main_dialog_layout|[2530](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2530)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_new_play_mode_titlebar|[2536](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2536)|命中|状态：移除 history_entrance；移除 description|
|布局|game_common_option_view_layout|[2542](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2542)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_panel_function_item|[2548](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2548)|命中|状态：移除 tv_tag；移除 img_sub_icon|
|布局|game_common_panel_more_card|[2554](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2554)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_permission_setting_dialog_view|[2560](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2560)|命中|状态：移除 permission_setting_top_shadow|
|布局|game_common_permission_setting_item_unified_view|[2566](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2566)|命中|状态：移除 permission_subtitle；permission_switch 状态表 @drawable/game_common_bg_switch_track|
|布局|game_common_permission_setting_item_v2_view|[2572](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2572)|命中|状态：移除 permission_subtitle；permission_switch 状态表 @drawable/game_common_bg_switch_track|
|布局|game_common_play_mode_consume_button|[2578](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2578)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_play_mode_history|[2584](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2584)|命中|状态：移除 fl_empty_wrapper|
|布局|game_common_play_mode_item|[2590](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2590)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_play_mode_main_dialog_layout|[2596](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2596)|命中|状态：移除 consume_button|
|布局|game_common_play_mode_titlebar|[2602](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2602)|命中|状态：移除 history_entrance；移除 history_entrance_red_dot|
|布局|game_common_player_audio_card_widget|[2608](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2608)|命中|状态：延迟 message_status_area；移除 ll_bubble_content_container|
|布局|game_common_player_card_widget|[2614](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2614)|命中|状态：延迟 message_status_area|
|布局|game_common_playmode_load_more|[2620](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2620)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_plot_avg_ending_card|[2626](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2626)|命中|状态：移除 iv_arrow_right|
|布局|game_common_plot_story_card_view|[2632](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2632)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_regenerate_button_layout|[2638](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2638)|命中|状态：禁用 exchange|
|布局|game_common_regenerate_dialog_title_bar|[2644](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2644)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_regenerate_exchange_dialog|[2650](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2650)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_reminder_tips|[2656](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2656)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_role_play_character_desc|[2662](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2662)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_role_play_new_style_chat_card_content_area|[2668](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2668)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_role_play_new_style_chat_card_expand_area|[2674](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2674)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_role_play_new_style_chat_card_name_area|[2680](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2680)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_role_play_new_style_chat_card_status_area|[2686](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2686)|命中|状态：延迟 status_retry_stub|
|布局|game_common_role_play_new_style_chat_card_status_retry_area|[2692](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2692)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_role_play_new_style_chat_card_widget|[2698](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2698)|命中|状态：延迟 expand_area|
|布局|game_common_select_common_npc_layout|[2704](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2704)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_selection_button_widget_layout|[2710](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2710)|命中|状态：select_btn 状态表 @drawable/ui_components_checkbox_inverse|
|布局|game_common_send_image_entrance|[2716](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2716)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_send_panel_item|[2722](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2722)|命中|状态：移除 panel_red_dot；移除 panel_count_red_dot|
|布局|game_common_send_panel_root|[2728](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2728)|命中|状态：移除 input_function_panel；移除 indicator_view|
|布局|game_common_story_card_view|[2734](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2734)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_story_list_more_view|[2740](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2740)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_story_panel_bottom_layout|[2746](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2746)|命中|状态：移除 ai_generated_watermark_owner|
|布局|game_common_story_panel_content_layout|[2752](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2752)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_story_title_view|[2758](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2758)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_view_content_input_v2|[2764](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2764)|命中|状态：移除 action_bar_view；移除 tv_voice_hint；移除 image_send_panel_mask；移除 input_send_panel|
|布局|game_common_vip_guide_dialog|[2770](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2770)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_widget_ad_free_card|[2776](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2776)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_widget_companion_space_entry|[2782](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2782)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_widget_creator_skin|[2788](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2788)|命中|状态：移除 ConstraintLayout；移除 view_guide_anim|
|布局|game_common_widget_extend_item_layout|[2794](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2794)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_widget_functions|[2800](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2800)|命中|状态：未见显式分支，见属性与代码|
|布局|game_common_widget_story_summary|[2806](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2806)|命中|状态：未见显式分支，见属性与代码|
|布局|game_fragment_avg|[2812](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2812)|命中|状态：延迟 character_desc_stub；移除 tv_countdown_text；移除 tv_message_tips；移除 layout_gameplay_introduction_v2；移除 layout_goal；移除 tv_ending_title；移除 tv_bubble_content；延迟 layout_pause_avg_stub|
|布局|game_fragment_background|[2818](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2818)|命中|状态：移除 iv_full_mask；移除 iv_ending_mask；延迟 view_story_ending_card_stub；移除 ll_bottom_mask；移除 ll_pause_bottom_mask|
|布局|game_fragment_im_bot|[2824](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2824)|命中|状态：占位 pop_win_preview；移除 layout_pause_im|
|布局|game_fragment_roleplay_background|[2830](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2830)|命中|状态：移除 iv_full_mask；移除 iv_ending_mask；移除 view_story_ending_card；移除 ll_bottom_mask；移除 ll_pause_bottom_mask|
|布局|game_fragment_root|[2836](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2836)|命中|状态：移除 shadow_view_container；移除 im_background；移除 layout_tips_state；延迟 options_layout；移除 cv_restart；移除 cv_continue_chat|
|布局|game_fragment_root_feed_light|[2842](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2842)|命中|状态：移除 shadow_view_container；移除 im_background；移除 layout_tips_state；延迟 options_layout；移除 cv_restart；移除 cv_continue_chat|
|布局|game_item_chat_ending|[2848](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2848)|命中|状态：未见显式分支，见属性与代码|
|布局|game_item_npc_chat|[2854](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2854)|命中|状态：移除 iv_im_selected；移除 selected_placeholder；移除 iv_selected；移除 share_top_placeholder；移除 ll_modified_tips；移除 ll_continue；移除 icon_like_lottie；移除 icon_message_error；移除 icon_inspiration；移除 bot_bottom_bar；|
|布局|game_item_placeholder_chat|[2860](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2860)|命中|状态：未见显式分支，见属性与代码|
|布局|game_item_player_chat|[2866](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2866)|命中|状态：移除 iv_im_selected；移除 share_top_placeholder；移除 icon_message_error；移除 ll_role_play_input；移除 share_bottom_placeholder|
|布局|game_item_player_image_chat|[2872](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2872)|命中|状态：移除 iv_im_selected；移除 share_top_placeholder；移除 send_img_loading；移除 share_bottom_placeholder|
|布局|game_item_summary_chat|[2878](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2878)|命中|状态：移除 iv_im_selected；移除 selected_placeholder；移除 iv_selected；移除 share_top_placeholder；移除 share_bottom_placeholder|
|布局|game_item_target_chat|[2884](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2884)|命中|状态：移除 iv_im_selected；移除 selected_placeholder；移除 iv_selected；移除 share_top_placeholder；移除 ll_continue；移除 icon_like_lottie；移除 icon_message_error；移除 icon_inspiration；移除 chat_bottom_action_bar；移除 inspirati|
|布局|game_role_play_fragment_im|[2890](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2890)|命中|状态：移除 btn_share；移除 btn_share_mask；占位 pop_win_preview；移除 layout_pause_im|
|布局|game_story_ending_card_lazy|[2896](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2896)|命中|状态：移除 GameAvgEndingCard|
|布局|game_widget_chat_list|[2902](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2902)|命中|状态：未见显式分支，见属性与代码|
|布局|home_creator_tips_bubble_layout|[2908](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2908)|命中|状态：未见显式分支，见属性与代码|
|布局|home_dialog_gender_selection|[2914](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2914)|命中|状态：移除 iv_close|
|布局|home_dialog_interests_selection|[2920](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2920)|命中|状态：移除 tv_skip_or_close|
|布局|home_dialog_notification_guide_layout|[2926](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2926)|命中|状态：移除 img_cat_icon|
|布局|home_fragment_feed_item_feedback|[2932](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2932)|命中|状态：移除 sdv_tachie|
|布局|home_get_top_creator_benefits_dialog|[2938](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2938)|命中|状态：未见显式分支，见属性与代码|
|布局|home_layout_activity_entrance|[2944](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2944)|命中|状态：未见显式分支，见属性与代码|
|布局|home_list_item_interactive_msg|[2950](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2950)|命中|状态：root 状态表 @drawable/selector_interactive_msg_item_bcg；移除 iv_icon_right|
|布局|home_moments_guide_dialog_layout|[2956](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2956)|命中|状态：未见显式分支，见属性与代码|
|布局|home_moments_layout|[2962](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2962)|命中|状态：移除 cl_root；移除 small_red_dot_view；移除 middle_red_dot_view|
|布局|home_new_user_publish_pop|[2968](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2968)|命中|状态：未见显式分支，见属性与代码|
|布局|home_splash_layout|[2974](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2974)|命中|状态：未见显式分支，见属性与代码|
|布局|image_view_item|[2980](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2980)|命中|状态：移除 big_image_retry_view|
|布局|inappreview_layout_review_dialog|[2986](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2986)|命中|状态：移除 tv_content|
|布局|innerpush_audio_call_view_in_app_push_layout|[2992](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2992)|命中|状态：未见显式分支，见属性与代码|
|布局|innerpush_view_banner_parent|[2998](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L2998)|命中|状态：未见显式分支，见属性与代码|
|布局|innerpush_view_in_app_push_layout|[3004](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3004)|命中|状态：移除 avatar_circle_bg；移除 avatar_circle_ring；移除 tv_red_dot；移除 ll_btn_wrapper|
|布局|item_history_story_card|[3010](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3010)|命中|状态：移除 iv_type_badge_2；移除 iv_type_badge|
|布局|item_history_tab|[3016](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3016)|命中|状态：未见显式分支，见属性与代码|
|布局|item_view_third_party_login|[3022](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3022)|命中|状态：未见显式分支，见属性与代码|
|布局|keyboard_select_role_tools_item|[3028](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3028)|命中|状态：未见显式分支，见属性与代码|
|布局|keyboard_select_role_tools_layout|[3034](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3034)|命中|状态：移除 quote_tools_gradient|
|布局|layout_ads_bottom_button|[3040](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3040)|命中|状态：移除 iv_button_state|
|布局|layout_bottom_tools_bar|[3046](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3046)|命中|状态：移除 inspiration；inspiration 状态表 @drawable/dialogue_snapshot_inspiration_selector|
|布局|layout_chat_card_avatar|[3052](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3052)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_chat_card_content_area|[3058](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3058)|命中|状态：移除 name_wrap_corner；移除 ll_continue；延迟 swipe_light|
|布局|layout_chat_card_content_saying_area|[3064](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3064)|命中|状态：延迟 option1_stub；延迟 option2_stub；移除 markdown_saying_container|
|布局|layout_chat_card_content_saying_option1_area|[3070](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3070)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_chat_card_content_saying_option2_area|[3076](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3076)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_chat_card_like_area|[3082](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3082)|命中|状态：移除 icon_like_lottie|
|布局|layout_chat_card_name_area|[3088](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3088)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_chat_card_player_name_area|[3094](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3094)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_chat_card_scroller_content_area|[3100](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3100)|命中|状态：移除 name_wrap_corner；移除 click_tips_mask_layer_text；延迟 link_area_stub；延迟 deep_think_area_stub；移除 ll_modified_tips；移除 ll_continue；ic_continue_icon 状态表 @drawable/game_common_character_continue_icon_sel|
|布局|layout_chat_card_selected_area|[3106](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3106)|命中|状态：移除 FrameLayout；移除 iv_selected|
|布局|layout_chat_card_status_area|[3112](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3112)|命中|状态：移除 loading_view；移除 iv_message_status；移除 ll_inspiration_icon|
|布局|layout_chat_card_tips_area|[3118](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3118)|命中|状态：移除 ll_inspiration_bubble_layout|
|布局|layout_choose_dialog|[3124](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3124)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_collaborate_choose_self_photo|[3130](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3130)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_collaborate_photo_dialog|[3136](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3136)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_commercial_common_dialog|[3142](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3142)|命中|状态：移除 iv_close_icon|
|布局|layout_commercial_common_dialog_button|[3148](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3148)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_common_im_list|[3154](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3154)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_dialogue_snapshot_float|[3160](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3160)|命中|状态：移除 loading_placeholder；移除 loading；移除 failure_indicator；移除 success_stars|
|布局|layout_dialogue_snapshot_media_group|[3166](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3166)|命中|状态：透明度 stack_back 0.73；移除 expanded_tail|
|布局|layout_dialogue_snapshot_media_host|[3172](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3172)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_dialogue_snapshot_media_item|[3178](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3178)|命中|状态：移除 loading_placeholder；移除 duration_scrim；移除 duration；移除 video_indicator；移除 status_group；移除 loading；移除 failure_indicator；移除 status|
|布局|layout_face_recognize_dialog|[3184](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3184)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_feed_container|[3190](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3190)|命中|状态：移除 tv_empty_tips|
|布局|layout_im_refresh_footer|[3196](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3196)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_im_refresh_header|[3202](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3202)|命中|状态：移除 ll_to_prev|
|布局|layout_image_error|[3208](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3208)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_introduction|[3214](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3214)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_introduction_v2|[3220](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3220)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_item_view_debug_chat_info|[3226](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3226)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_message_top_tips|[3232](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3232)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_narration|[3238](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3238)|命中|状态：延迟 fl_selected_content；移除 avatar_view；移除 name_wrap；延迟 message_status_area；延迟 icon_like_lottie；延迟 mtl_message_tips_layout|
|布局|layout_npc_linkable|[3244](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3244)|命中|状态：延迟 fl_selected_content；移除 avatar_view；移除 name_wrap；延迟 icon_like_lottie；移除 bot_bottom_bar；延迟 bottom_tools_bar_slot；延迟 dialogue_snapshot_media_slot；延迟 mtl_message_tips_layout|
|布局|layout_npc_saying|[3250](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3250)|命中|状态：移除 name_wrap；移除 name_wrap_corner；移除 ll_continue；移除 icon_like_lottie；移除 iv_message_status；移除 ll_inspiration_icon；移除 bot_bottom_bar；移除 mtl_message_tips_layout；移除 ll_inspiration_bubble_layout|
|布局|layout_player_saying|[3256](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3256)|命中|状态：移除 fl_selected_content；移除 iv_selected；移除 layout_player_name；移除 name_wrap_corner；移除 ll_role_play_input；移除 avatar_view|
|布局|layout_player_saying_image|[3262](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3262)|命中|状态：移除 iv_message_status|
|布局|layout_player_saying_typing|[3268](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3268)|命中|状态：移除 name_wrap；移除 click_tips_mask_layer_text；移除 ll_continue；移除 name_wrap_corner；移除 iv_message_status|
|布局|layout_plot_chapter_entry|[3274](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3274)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_rewrite_bubble|[3280](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3280)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_rewrite_dialog|[3286](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3286)|命中|状态：移除 tv_content_hint；移除 ll_coin_tag|
|布局|layout_role_play_im_ending|[3292](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3292)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_roleplay_pause_avg|[3298](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3298)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_roleplay_pause_im|[3304](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3304)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_ugc_hint_word|[3310](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3310)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_ugc_item_hint_word|[3316](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3316)|命中|状态：未见显式分支，见属性与代码|
|布局|layout_widget_background|[3322](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3322)|命中|状态：移除 ll_bottom_mask|
|布局|list_item_feed_longpress_feedback|[3328](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3328)|命中|状态：未见显式分支，见属性与代码|
|布局|list_item_interests_selection_choose|[3334](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3334)|命中|状态：未见显式分支，见属性与代码|
|布局|list_item_notify_guide|[3340](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3340)|命中|状态：未见显式分支，见属性与代码|
|布局|list_item_recent_chat|[3346](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3346)|命中|状态：移除 iv_small_icon；移除 iv_asssitant_icon；移除 growth_bubble_view；移除 private_tag；移除 rtv_review_icon；移除 tv_time；移除 fl_badge_container；移除 v_story_badge；移除 tv_unread_dot；移除 fl_prompt_container；移除 iv_entranc|
|布局|llm_status_dialog_layout_ad_limit|[3352](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3352)|命中|状态：移除 story_header|
|布局|login_activity_account_country_picker|[3358](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3358)|命中|状态：未见显式分支，见属性与代码|
|布局|media_layer_play_error_layer_layout|[3364](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3364)|命中|状态：未见显式分支，见属性与代码|
|布局|member_benifits_card_view_layout|[3370](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3370)|命中|状态：移除 ll_benifits_title|
|布局|member_benifits_checker_item_layout|[3376](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3376)|命中|状态：未见显式分支，见属性与代码|
|布局|member_benifits_checker_layout|[3382](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3382)|命中|状态：未见显式分支，见属性与代码|
|布局|member_benifits_item_layout|[3388](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3388)|命中|状态：未见显式分支，见属性与代码|
|布局|member_center_during_fragment_layout|[3394](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3394)|命中|状态：未见显式分支，见属性与代码|
|布局|member_center_expire_fragment_layout|[3400](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3400)|命中|状态：未见显式分支，见属性与代码|
|布局|member_center_layout|[3406](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3406)|命中|状态：移除 view_error|
|布局|member_center_switchs_wrapper_layout|[3412](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3412)|命中|状态：未见显式分支，见属性与代码|
|布局|member_commodity_card_view_layout|[3418](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3418)|命中|状态：移除 error_noti_view|
|布局|member_commodity_dialog_layout|[3424](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3424)|命中|状态：未见显式分支，见属性与代码|
|布局|member_commodity_item_card_layout|[3430](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3430)|命中|状态：fl_root_view 状态表 @drawable/member_commodity_card_bg_wrapper；tv_commodity_name 状态表 @drawable/member_commodity_card_text_bg；tv_price_discount 状态表 @drawable/member_commodity_card_text_bg；移除 fl_remain_|
|布局|member_new_user_benifit_layout|[3436](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3436)|命中|状态：移除 img_close_icon；移除 view_agreement|
|布局|member_pay_agreement_layout|[3442](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3442)|命中|状态：cb_agreement 状态表 @drawable/member_select_circle_view|
|布局|member_pay_confirm_view_layout|[3448](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3448)|命中|状态：移除 btn_anim_view|
|布局|member_settings_muti_item_layout|[3454](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3454)|命中|状态：未见显式分支，见属性与代码|
|布局|member_settings_single_item_layout|[3460](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3460)|命中|状态：未见显式分支，见属性与代码|
|布局|member_sign_card_view_layout|[3466](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3466)|命中|状态：未见显式分支，见属性与代码|
|布局|member_vip_benifits_item_muti_line|[3472](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3472)|命中|状态：未见显式分支，见属性与代码|
|布局|member_vip_benifits_item_single_line|[3478](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3478)|命中|状态：未见显式分支，见属性与代码|
|布局|member_vip_card_manager_page_layout|[3484](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3484)|命中|状态：移除 ll_sign_card_wrapper；移除 view_error|
|布局|member_vip_card_view_layout|[3490](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3490)|命中|状态：未见显式分支，见属性与代码|
|布局|member_vip_coupon_dialog|[3496](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3496)|命中|状态：未见显式分支，见属性与代码|
|布局|mxchat_activity_main|[3502](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3502)|命中|状态：未见显式分支，见属性与代码|
|布局|mxchat_layout_custom_toolbar|[3508](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3508)|命中|状态：未见显式分支，见属性与代码|
|布局|mxchat_layout_risk_tip|[3514](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3514)|命中|状态：未见显式分支，见属性与代码|
|布局|new_input_common_biz_album_dialog|[3520](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3520)|命中|状态：未见显式分支，见属性与代码|
|布局|new_input_common_biz_dialogue_snapshot_revisit_tip|[3526](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3526)|命中|状态：未见显式分支，见属性与代码|
|布局|new_input_common_biz_image_input_container|[3532](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3532)|命中|状态：移除 pb_loading|
|布局|new_input_common_biz_layout_asr_anim|[3538](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3538)|命中|状态：未见显式分支，见属性与代码|
|布局|new_input_common_biz_layout_content_input_view_conversation_layout|[3544](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3544)|命中|状态：未见显式分支，见属性与代码|
|布局|new_input_common_biz_layout_content_input_view_options_open_layout|[3550](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3550)|命中|状态：未见显式分支，见属性与代码|
|布局|new_input_common_biz_layout_content_input_view_unavailable_layout|[3556](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3556)|命中|状态：未见显式分支，见属性与代码|
|布局|new_input_common_biz_layout_content_input_view_unusable_layout|[3562](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3562)|命中|状态：未见显式分支，见属性与代码|
|布局|new_input_common_biz_layout_new_input|[3568](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3568)|命中|状态：未见显式分支，见属性与代码|
|布局|new_input_common_biz_layout_new_input_bottom|[3574](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3574)|命中|状态：延迟 viewstub_sticker_panel；延迟 viewstub_ext_panel|
|布局|new_input_common_biz_layout_new_input_edit_mode|[3580](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3580)|命中|状态：延迟 viewstub_send_img；移除 entrance_realtime_call；移除 entrance_text_mode；移除 entrance_sticker；移除 entrance_brackets；entrance_brackets 状态表 @drawable/new_input_common_biz_bracket_v2；移除 entrance_ext_panel；移|
|布局|new_input_common_biz_layout_new_input_main|[3586](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3586)|命中|状态：延迟 viewstyb_edit_mode；延迟 viewstub_asr_mode；延迟 viewstub_dynamic_view|
|布局|new_input_common_biz_layout_new_input_sticker_panel|[3592](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3592)|命中|状态：移除 failure_layout；移除 loading_layout|
|布局|new_input_common_biz_layout_new_input_sticker_panel_item|[3598](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3598)|命中|状态：未见显式分支，见属性与代码|
|布局|new_input_common_biz_layout_new_input_voice_mode|[3604](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3604)|命中|状态：占位 entrance_realtime_call；移除 entrance_ext_panel|
|布局|new_input_common_biz_layout_sticker_panel_refresh_footer|[3610](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3610)|命中|状态：未见显式分支，见属性与代码|
|布局|new_input_common_biz_send_panel_item|[3616](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3616)|命中|状态：移除 panel_red_dot；移除 panel_count_red_dot|
|布局|new_input_common_biz_send_panel_root|[3622](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3622)|命中|状态：移除 input_function_panel；移除 indicator_view|
|布局|new_input_explore_other_endings|[3628](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3628)|命中|状态：未见显式分支，见属性与代码|
|布局|notification_guide_dialog_layout|[3634](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3634)|命中|状态：未见显式分支，见属性与代码|
|布局|notify_single_message|[3640](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3640)|命中|状态：移除 square_sdv_icon；移除 top_slot_view|
|布局|parallel_card_container_layout|[3646](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3646)|命中|状态：未见显式分支，见属性与代码|
|布局|parallel_card_debug_activity_layout|[3652](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3652)|命中|状态：未见显式分支，见属性与代码|
|布局|parallel_card_error_view|[3658](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3658)|命中|状态：未见显式分支，见属性与代码|
|布局|payment_charge_item_layout|[3664](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3664)|命中|状态：未见显式分支，见属性与代码|
|布局|payment_coin_charge_dialog_fragment|[3670](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3670)|命中|状态：移除 error_noti_view；cb_protocol 状态表 @drawable/ui_white_solid_checkbox_small|
|布局|payment_coin_order_dialog_wrapper|[3676](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3676)|命中|状态：未见显式分支，见属性与代码|
|布局|privacy_agreement|[3682](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3682)|命中|状态：未见显式分支，见属性与代码|
|布局|privacy_webview|[3688](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3688)|命中|状态：占位 progress_bar|
|布局|record_audio_view|[3694](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3694)|命中|状态：未见显式分支，见属性与代码|
|布局|role_play_fragment_root|[3700](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3700)|命中|状态：移除 shadow_view_container；移除 im_background；移除 layout_tips_state；移除 cv_restart；移除 cv_back_to_prev_interaction；延迟 options_layout|
|布局|saas_sdk_live_container|[3706](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3706)|命中|状态：未见显式分支，见属性与代码|
|布局|search_creation_card_item|[3712](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3712)|命中|状态：未见显式分支，见属性与代码|
|布局|search_discover_activity|[3718](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3718)|命中|状态：未见显式分支，见属性与代码|
|布局|search_discover_banner_item|[3724](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3724)|命中|状态：未见显式分支，见属性与代码|
|布局|search_discover_fragment|[3730](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3730)|命中|状态：未见显式分支，见属性与代码|
|布局|search_discover_header_view|[3736](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3736)|命中|状态：未见显式分支，见属性与代码|
|布局|search_discover_item|[3742](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3742)|命中|状态：未见显式分支，见属性与代码|
|布局|search_discover_item_story_item|[3748](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3748)|命中|状态：未见显式分支，见属性与代码|
|布局|search_discover_item_story_item_footer|[3754](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3754)|命中|状态：未见显式分支，见属性与代码|
|布局|search_history_fragment|[3760](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3760)|命中|状态：未见显式分支，见属性与代码|
|布局|search_label_banner_widget|[3766](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3766)|命中|状态：移除 banner|
|布局|search_label_fragment|[3772](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3772)|命中|状态：移除 empty；移除 failure；移除 sweep_light_view|
|布局|search_main_activity|[3778](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3778)|命中|状态：未见显式分支，见属性与代码|
|布局|search_main_fragment|[3784](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3784)|命中|状态：移除 v_search_divider；移除 tv_search_action；移除 tv_search_cancel；移除 discover_fragment_container_v1；移除 discover_fragment_container_v2|
|布局|search_main_layout_v2|[3790](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3790)|命中|状态：未见显式分支，见属性与代码|
|布局|search_normal_list_story_item|[3796](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3796)|命中|状态：移除 iv_tag；移除 iv_tag_new；移除 tv_introduction|
|布局|search_result_child_fragment|[3802](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3802)|命中|状态：未见显式分支，见属性与代码|
|布局|search_result_fragment|[3808](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3808)|命中|状态：未见显式分支，见属性与代码|
|布局|server_push_ui_service_self_harm_care|[3814](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3814)|命中|状态：未见显式分支，见属性与代码|
|布局|setting_activity_account_manager|[3820](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3820)|命中|状态：未见显式分支，见属性与代码|
|布局|setting_activity_setting_creator|[3826](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3826)|命中|状态：未见显式分支，见属性与代码|
|布局|setting_fragment_setting_creator|[3832](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3832)|命中|状态：移除 ll_settings_wrapper；移除 tv_desc|
|布局|setting_item_text_arrow_view|[3838](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3838)|命中|状态：item_view 状态表 @drawable/item_selector|
|布局|setting_item_text_view|[3844](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3844)|命中|状态：item_view 状态表 @drawable/item_selector|
|布局|setting_layout_setting_center_footer|[3850](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3850)|命中|状态：移除 tv_user_info；移除 tv_workflow_info；移除 tv_llm_tips|
|布局|share_common_share_layout_panel_dialog|[3856](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3856)|命中|状态：移除 iv_close|
|布局|share_common_share_layout_panel_item|[3862](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3862)|命中|状态：未见显式分支，见属性与代码|
|布局|share_common_share_layout_panel_view|[3868](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3868)|命中|状态：移除 iv_close|
|布局|story_panel_common_biz_plot_story_creation_dialog|[3874](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3874)|命中|状态：未见显式分支，见属性与代码|
|布局|tab_common_icon_style_story_tab_item|[3880](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3880)|命中|状态：移除 iv_icon_mask；移除 lottie_view|
|布局|tab_common_red_dot|[3886](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3886)|命中|状态：移除 iv_red_dot；移除 tv_red_dot|
|布局|tab_common_text_style_story_tab_item|[3892](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3892)|命中|状态：未见显式分支，见属性与代码|
|布局|teen_protection_activity_introduce|[3898](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3898)|命中|状态：未见显式分支，见属性与代码|
|布局|teen_protection_activity_set_password|[3904](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3904)|命中|状态：未见显式分支，见属性与代码|
|布局|teen_protection_activity_time_lock|[3910](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3910)|命中|状态：未见显式分支，见属性与代码|
|布局|teen_protection_activity_translucent|[3916](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3916)|命中|状态：未见显式分支，见属性与代码|
|布局|teen_protection_activity_webview|[3922](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3922)|命中|状态：未见显式分支，见属性与代码|
|布局|teen_protection_debug_activity|[3928](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3928)|命中|状态：未见显式分支，见属性与代码|
|布局|teen_protection_dialog_guide_normal|[3934](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3934)|命中|状态：未见显式分支，见属性与代码|
|布局|teen_protection_fragment_curfew|[3940](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3940)|命中|状态：未见显式分支，见属性与代码|
|布局|teen_protection_fragment_introduce|[3946](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3946)|命中|状态：移除 status_icon_enabled；移除 status_icon_disabled；移除 status_content_3；移除 anti_addiction_test_scrollview_shadow；移除 open_anti_addiction_button；移除 close_anti_addiction_button；移除 change_pwd_button|
|布局|teen_protection_fragment_set_password|[3952](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3952)|命中|状态：未见显式分支，见属性与代码|
|布局|teen_protection_fragment_time_lock|[3958](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3958)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_activity_generating_page|[3964](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3964)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_activity_music_selector|[3970](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3970)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_activity_select_mixin_voice|[3976](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3976)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_activity_story_config_info|[3982](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3982)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_agent_bot_fragment_im_bot|[3988](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3988)|命中|状态：移除 it_mask|
|布局|ugc_agent_bot_game_load_view|[3994](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L3994)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_agent_bot_item_call_tips|[4000](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4000)|命中|状态：移除 bottom_padding|
|布局|ugc_agent_bot_item_llm_summary_chat|[4006](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4006)|命中|状态：移除 iv_selected；移除 expand_collapse_icon；移除 icon_like_lottie；移除 icon_message_error；移除 chat_bottom_action_bar；移除 btn_to_publish|
|布局|ugc_agent_bot_item_npc_chat|[4012](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4012)|命中|状态：移除 iv_selected；移除 icon_like_lottie；移除 icon_message_error；移除 chat_bottom_action_bar；移除 btn_summary|
|布局|ugc_agent_bot_item_placeholder_chat|[4018](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4018)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_agent_bot_item_player_chat|[4024](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4024)|命中|状态：移除 iv_selected；移除 icon_message_error|
|布局|ugc_agent_bot_item_setting_update|[4030](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4030)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_agent_bot_item_summary_chat|[4036](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4036)|命中|状态：移除 iv_selected|
|布局|ugc_agent_bot_widget_chat_list|[4042](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4042)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_agent_bot_widget_im_top_mask|[4048](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4048)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_agent_fragment_background|[4054](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4054)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_agent_fragment_bot_game_view|[4060](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4060)|命中|状态：移除 im_background；移除 fragment_container_debug_panel；移除 loading_view|
|布局|ugc_agent_fragment_debug_chat|[4066](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4066)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_agent_inspiration_layout|[4072](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4072)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_agent_layout_item_view_debug_chat_info|[4078](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4078)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_agent_main_activity_layout|[4084](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4084)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_agent_main_fragment_layout|[4090](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4090)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_album_photo_item_layout|[4096](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4096)|命中|状态：移除 ll_not_success_status_cover_layout；移除 fl_tag_top_right|
|布局|ugc_auth_guest_bot_dialog_layout|[4102](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4102)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_auth_guide_dialog_layout|[4108](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4108)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_auto_creator_doing|[4114](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4114)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_auto_creator_done|[4120](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4120)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_auto_creator_fragment|[4126](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4126)|命中|状态：移除 status_doing；移除 status_done|
|布局|ugc_bgm_tagged_item|[4132](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4132)|命中|状态：bgm_cover_ly 状态表 @drawable/ugc_bgm_cover_bg；移除 iv_bgm_select|
|布局|ugc_bord_image_state_ly|[4138](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4138)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_bottom_sheet_role_selection|[4144](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4144)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_bottom_sheet_role_selection_item|[4150](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4150)|命中|状态：ivCheckbox 状态表 @drawable/ugc_multi_role_checkbox|
|布局|ugc_character_ai_gen_tips|[4156](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4156)|命中|状态：移除 aiPromptIcon|
|布局|ugc_common_ai_generate|[4162](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4162)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_board_paragraph_editor_layout|[4168](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4168)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_create_entrance_activity|[4174](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4174)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_import_create_role_item_view|[4180](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4180)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_import_role_item_avatar_view|[4186](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4186)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_import_role_item_view|[4192](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4192)|命中|状态：role_select_check_box 状态表 @drawable/ui_components_checkbox；移除 sub_title；移除 user_play_container|
|布局|ugc_common_import_role_list_fragment|[4198](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4198)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_lottie_60_loading_wrapper_layout|[4204](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4204)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_more_config_view|[4210](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4210)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_paragraph_editor_layout|[4216](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4216)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_paragraph_select_role_tools_layout|[4222](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4222)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_paragraph_tool_bar_add_segement_layout|[4228](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4228)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_paragraph_tool_bar_custom_layout|[4234](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4234)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_paragraph_tool_bar_player_layout|[4240](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4240)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_paragraph_tool_bar_separator_layout|[4246](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4246)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_redraw_tips_btn_layout|[4252](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4252)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_role_form_fragment|[4258](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4258)|命中|状态：移除 botCharacterSyncTips；移除 advanced_settings_title；移除 advanced_settings_list；移除 private_visibility_entry；移除 advanced_settings_divider；移除 ai_generated_watermark；移除 shim_view；移除 role_form_toolbar_sha|
|布局|ugc_common_role_image_view|[4264](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4264)|命中|状态：移除 create_image_layout；移除 loading_layout；移除 role_image；移除 image_library；移除 image_expand_icon|
|布局|ugc_common_role_image_widget|[4270](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4270)|命中|状态：移除 error_tips|
|布局|ugc_common_role_item_avatar_view|[4276](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4276)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_role_item_base_avatar_view|[4282](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4282)|命中|状态：移除 role_avatar；移除 role_empty_avatar；移除 role_avatar_generating_percent；移除 role_add_icon；移除 user_card|
|布局|ugc_common_role_item_view|[4288](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4288)|命中|状态：移除 role_name；移除 role_edit_tag_container；移除 user_tag|
|布局|ugc_common_role_list_layout|[4294](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4294)|命中|状态：移除 role_list；移除 import_role_view|
|布局|ugc_common_role_list_recyclerview|[4300](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4300)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_spokesman_span_layout|[4306](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4306)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_template_list_detail_activity|[4312](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4312)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_template_list_detail_layout|[4318](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4318)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_common_template_list_detail_normal_item|[4324](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4324)|命中|状态：移除 no_template_text|
|布局|ugc_common_text_edit_view|[4330](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4330)|命中|状态：移除 aiPromptView；移除 aiPromptIcon；移除 title_left_icon；移除 tv_debug_chapter；禁用 tv_debug_chapter；移除 tips_icon；移除 tv_input_length；移除 maxLengthTips；移除 tv_tips；移除 slotGroup；移除 customGroup；移除 icon_edit|
|布局|ugc_creation_activity|[4336](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4336)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_creation_fragment|[4342](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4342)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_creation_video_fragement_layout|[4348](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4348)|命中|状态：移除 applyBg；占位 navigation_content_holder|
|布局|ugc_custom_image_upload_view_layout|[4354](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4354)|命中|状态：移除 ll_loading；移除 sd_image|
|布局|ugc_dialog_custom_open_story_guide|[4360](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4360)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_dialog_full_drawing_style_selecting|[4366](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4366)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_dialog_gen_image_model_selecting|[4372](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4372)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_dialog_half_drawing_style_selecting|[4378](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4378)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_drama_read_only_reference_item|[4384](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4384)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_eap_picture_item|[4390](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4390)|命中|状态：移除 errTipsLayout；移除 loadingPercentLayout|
|布局|ugc_edit_auto_picture_preview|[4396](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4396)|命中|状态：移除 cl_select；移除 tvAvatarReview；移除 imageGenerateTips|
|布局|ugc_edit_auto_picture_prompt|[4402](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4402)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_edit_auto_picture_submit|[4408](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4408)|命中|状态：移除 cv_btn_next|
|布局|ugc_edit_entry_activity|[4414](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4414)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_edit_game_icon_fragment|[4420](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4420)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_edit_image_view_bottom_button|[4426](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4426)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_edit_more_settings_layout|[4432](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4432)|命中|状态：移除 botCharacterSyncTips；移除 more_settings_new_view；移除 story_permission_settings_title；移除 more_settings_view|
|布局|ugc_edit_picture_view_pager|[4438](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4438)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_edit_story_role_icon_layout|[4444](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4444)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_entry_activity|[4450](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4450)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_fragment_edit_pic_prompt|[4456](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4456)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_fragment_edit_story_basic|[4462](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4462)|命中|状态：移除 story_introduction|
|布局|ugc_fragment_generate_role|[4468](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4468)|命中|状态：占位 navigation_content_holder；移除 bottomNavLayout；移除 fragment_container|
|布局|ugc_fragment_pinch_image|[4474](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4474)|命中|状态：移除 newGotoPhotoGroup；移除 bottomNavLayout|
|布局|ugc_fragment_plot_block|[4480](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4480)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_fragment_plot_option|[4486](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4486)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_fragment_plot_option_dialog|[4492](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4492)|命中|状态：移除 music_selector_container|
|布局|ugc_fragment_plot_story|[4498](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4498)|命中|状态：移除 bottomNavLayout；延迟 blockViewStub；移除 fragment_container|
|布局|ugc_fragment_plot_story_chapter_preview|[4504](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4504)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_fragment_plot_story_chapter_preview_x_mode|[4510](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4510)|命中|状态：移除 load_state|
|布局|ugc_fragment_plot_story_form|[4516](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4516)|命中|状态：移除 fl_menu|
|布局|ugc_fragment_plot_story_preview|[4522](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4522)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_fragment_simple_mode_dialog|[4528](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4528)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_fragment_simple_mode_dialog_loading_view|[4534](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4534)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_fragment_simple_mode_role_name_item|[4540](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4540)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_fragment_story_combine|[4546](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4546)|命中|状态：占位 navigation_content_holder|
|布局|ugc_gallery_item_layout|[4552](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4552)|命中|状态：占位 gallery_item_image_count_tv；占位 gallery_item_image_illegal_tv；占位 gallery_item_select_check_box；gallery_item_select_check_box 状态表 @drawable/ugc_gallery_item_checkbox|
|布局|ugc_gallery_list_fragment|[4558](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4558)|命中|状态：移除 gallery_list_load_state|
|布局|ugc_gallery_main_fragment|[4564](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4564)|命中|状态：占位 toolbar_manager_tv；移除 gallery_action_container；移除 delete_img_loading|
|布局|ugc_gen_image_add_ly|[4570](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4570)|命中|状态：移除 gen_image_list_item_container|
|布局|ugc_gen_image_background_fragment|[4576](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4576)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_gen_image_bottom_op_fragment|[4582](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4582)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_gen_image_button_entry_ly|[4588](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4588)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_gen_image_edit_gen_style_bottom_fragment|[4594](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4594)|命中|状态：移除 plot_board_text；移除 need_redraw_tips；移除 gen_img_loading|
|布局|ugc_gen_image_list_item_ly|[4600](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4600)|命中|状态：移除 gen_image_sweep_light_container；移除 gen_image_list_selected_border；移除 gen_image_failed_content|
|布局|ugc_gen_image_list_load_more_stub|[4606](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4606)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_gen_image_list_ly|[4612](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4612)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_gen_image_loading_tips|[4618](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4618)|命中|状态：移除 loading_component_ly；loading_retry 状态表 @color/ugc_gen_image_loading_retry_text|
|布局|ugc_gen_image_notice_ly|[4624](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4624)|命中|状态：移除 gen_image_list_container|
|布局|ugc_gen_image_pager_item|[4630](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4630)|命中|状态：占位 gen_image_gradiant_bg；占位 gen_image_solid_bg；移除 tv_ai_risk_tips|
|布局|ugc_gen_image_prompt_ly|[4636](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4636)|命中|状态：移除 prompt_error_iv；移除 prompt_action_iv|
|布局|ugc_gen_image_root_fragment|[4642](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4642)|命中|状态：ugc_collection_img 状态表 @drawable/ugc_collection_icon|
|布局|ugc_gen_image_turing_common_bottom_fragment|[4648](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4648)|命中|状态：移除 customModeLayout；移除 gen_img_loading|
|布局|ugc_gen_img_by_img_bottom_sheet|[4654](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4654)|命中|状态：移除 gen_img_loading|
|布局|ugc_gen_img_by_img_bottom_sheet_v2|[4660](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4660)|命中|状态：移除 img_comment_send|
|布局|ugc_gen_img_i2i_case|[4666](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4666)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_gen_img_role_icon_layout|[4672](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4672)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_gen_prompt_display_bottom_fragment|[4678](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4678)|命中|状态：占位 top_indicator；占位 bottom_indicator|
|布局|ugc_gen_role_costum_mode|[4684](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4684)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_generate_image_title|[4690](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4690)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_goto_photo_group|[4696](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4696)|命中|状态：移除 redDot|
|布局|ugc_icon_edit_view|[4702](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4702)|命中|状态：移除 tv_desc；移除 ivAdd；移除 errorSlotImage|
|布局|ugc_image_edit_view|[4708](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4708)|命中|状态：移除 imageEditGoTop；移除 tipsLayout；移除 bottomReviewTips|
|布局|ugc_image_upload_view_layout|[4714](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4714)|命中|状态：移除 ll_loading；移除 sd_image；移除 refer_image_container|
|布局|ugc_img_gen_video_bottom_fragment|[4720](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4720)|命中|状态：btn_gen_img 状态表 @drawable/ugc_bg_img_gen_video_button；移除 gen_img_loading；tv_gen_img 状态表 @color/ugc_image_gen_video_button_text|
|布局|ugc_import_role_header_view|[4726](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4726)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_import_role_list_activity|[4732](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4732)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_import_role_page|[4738](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4738)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_init_fragment|[4744](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4744)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_drawing_style|[4750](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4750)|命中|状态：移除 sdv_corner|
|布局|ugc_item_game_icon|[4756](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4756)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_gen_img_model|[4762](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4762)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_horizontal_selector|[4768](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4768)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_plot_story_preview_chapter_option|[4774](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4774)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_plot_story_preview_chapter_title|[4780](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4780)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_plot_story_preview_storyboard_thumbnail|[4786](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4786)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_story_chapter|[4792](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4792)|命中|状态：移除 line3|
|布局|ugc_item_story_chapter_character_header|[4798](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4798)|命中|状态：移除 storyCharacterEdit；移除 roleListGenerating|
|布局|ugc_item_story_chapter_character_item|[4804](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4804)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_story_chapter_character_view|[4810](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4810)|命中|状态：移除 characterLogo；移除 imageEmptyView；移除 tvLoadingPercent；移除 addRole；移除 character_title；移除 deleteRole；移除 editRoleIcon|
|布局|ugc_item_story_chapter_footer|[4816](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4816)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_story_chapter_header|[4822](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4822)|命中|状态：移除 global_info_container|
|布局|ugc_item_story_config_base_info|[4828](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4828)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_story_config_base_info_new|[4834](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4834)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_story_config_chapter|[4840](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4840)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_story_config_chapter_new|[4846](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4846)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_story_config_character|[4852](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4852)|命中|状态：移除 view_mix_speaker|
|布局|ugc_item_story_config_character_new|[4858](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4858)|命中|状态：移除 view_mix_speaker|
|布局|ugc_item_story_config_narration|[4864](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4864)|命中|状态：移除 tv_mix_voice|
|布局|ugc_item_story_config_narration_new|[4870](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4870)|命中|状态：移除 tv_mix_voice|
|布局|ugc_item_story_music|[4876](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4876)|命中|状态：占位 progress_animation|
|布局|ugc_item_story_node_img_item|[4882](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4882)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_story_opening_role_footer|[4888](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4888)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_item_story_pic_style|[4894](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4894)|命中|状态：移除 sdv_corner_mark|
|布局|ugc_item_story_role|[4900](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4900)|命中|状态：移除 pick_voice_pre；移除 privateVisibilityEntry；移除 advancedSettingsDivider|
|布局|ugc_item_voice|[4906](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4906)|命中|状态：移除 iv_voice_setup_sub|
|布局|ugc_language_item|[4912](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4912)|命中|状态：占位 language_item_iv_selected|
|布局|ugc_layout_drawing_style_embedded_container|[4918](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4918)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_layout_storyboard_edit_view|[4924](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4924)|命中|状态：延迟 stub_other_status；延迟 stub_empty；延迟 stub_generating|
|布局|ugc_layout_storyboard_preview_view|[4930](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4930)|命中|状态：延迟 stub_other_status；延迟 stub_generating|
|布局|ugc_live_photo_creation_dialog_layout|[4936](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4936)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_live_photo_creation_generate_btn|[4942](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4942)|命中|状态：移除 iv_loading_icon|
|布局|ugc_live_photo_creation_input_edit|[4948](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4948)|命中|状态：移除 et_text_video|
|布局|ugc_live_photo_creation_input_edit_select_dialogue|[4954](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4954)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_live_photo_creation_select_img|[4960](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4960)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_llm_picker_dialog_layout|[4966](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4966)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_llm_picker_item_layout|[4972](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4972)|命中|状态：rb_selected 状态表 @drawable/ugc_llm_pick_item_select_radio_btn_bg|
|布局|ugc_main_activity|[4978](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4978)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_mix_item_voice|[4984](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4984)|命中|状态：占位 lottie_animation；移除 iv_voice_setup_sub|
|布局|ugc_mix_tab_item_tv|[4990](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4990)|命中|状态：tab_name 状态表 @color/ugc_voice_multi_tab_text_color|
|布局|ugc_mix_turing_ll|[4996](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L4996)|命中|状态：占位 lottie_animation|
|布局|ugc_more_settings_new_view|[5002](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5002)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_more_settings_view|[5008](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5008)|命中|状态：移除 advanced_settings_title|
|布局|ugc_multi_chapter_component|[5014](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5014)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_multi_node_img_component|[5020](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5020)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_nav_bottom_button|[5026](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5026)|命中|状态：移除 btn_mid；移除 midLoadingProcess；移除 rightLoadingProcess|
|布局|ugc_navigation_custom_mode_action|[5032](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5032)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_navigation_story_tabs|[5038](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5038)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_navigation_video_quota_action|[5044](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5044)|命中|状态：移除 LinearLayout|
|布局|ugc_new_item_story_config_base_info|[5050](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5050)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_new_item_story_config_base_info_new|[5056](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5056)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_new_item_story_config_chapter|[5062](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5062)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_new_item_story_config_chapter_new|[5068](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5068)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_new_item_story_config_character|[5074](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5074)|命中|状态：移除 view_mix_speaker|
|布局|ugc_new_item_story_config_character_new|[5080](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5080)|命中|状态：移除 view_mix_speaker|
|布局|ugc_new_item_story_config_narration|[5086](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5086)|命中|状态：移除 tv_mix_voice|
|布局|ugc_new_item_story_config_narration_new|[5092](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5092)|命中|状态：移除 tv_mix_voice|
|布局|ugc_node_img_item_view|[5098](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5098)|命中|状态：移除 tvLoadingPercent|
|布局|ugc_npc_chat_view|[5104](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5104)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_npc_chat_view_small|[5110](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5110)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_opening_remark_edit_view|[5116](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5116)|命中|状态：移除 tv_input_length；移除 tv_tips|
|布局|ugc_page_fragment|[5122](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5122)|命中|状态：移除 navBtn|
|布局|ugc_parallel_media_select_activity|[5128](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5128)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_pick_edit_view|[5134](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5134)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_pick_photo_album_layout|[5140](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5140)|命中|状态：移除 rcl_add_btn；移除 loadingProcess|
|布局|ugc_picture_viewer_fragment|[5146](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5146)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_playground_activity|[5152](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5152)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_plot_and_open_story_guide|[5158](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5158)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_plot_option_item_add_plot|[5164](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5164)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_plot_option_item_challenge|[5170](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5170)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_plot_option_item_delete|[5176](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5176)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_plot_option_item_description|[5182](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5182)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_plot_option_item_jump|[5188](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5188)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_plot_option_item_media|[5194](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5194)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_plot_option_item_shim_view|[5200](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5200)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_plot_option_item_speech|[5206](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5206)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_preview_report_dialog|[5212](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5212)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_private_visibility_bottom_sheet|[5218](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5218)|命中|状态：public_selected 状态表 @drawable/ugc_private_visibility_radio；移除 quota_tips；private_selected 状态表 @drawable/ugc_private_visibility_radio|
|布局|ugc_private_visibility_entry_view|[5224](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5224)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_prompt_bottom_sheet_content|[5230](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5230)|命中|状态：禁用 tvConfirm；tvConfirm 状态表 @drawable/ugc_video_prompt_button_bg；移除 tvQuotaBadge；移除 promptEmptyOverlay；移除 promptExtraContainer；移除 promptAtPanelContainer|
|布局|ugc_prompt_submit_button|[5236](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5236)|命中|状态：移除 confirmLoading；tvConfirmText 状态表 @color/ugc_video_prompt_button_text|
|布局|ugc_pv_fixed_background_view|[5242](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5242)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_pv_fixed_npc_view|[5248](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5248)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_refer_image_select_item_view|[5254](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5254)|命中|状态：移除 refer_icon|
|布局|ugc_refer_image_view|[5260](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5260)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_reference_image_upload_dialog_layout|[5266](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5266)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_reference_image_upload_widget_layout|[5272](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5272)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_review_result_popupwindow|[5278](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5278)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_role_pic_re_gen_card|[5284](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5284)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_role_preview|[5290](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5290)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_select_bg_music_child_fragment|[5296](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5296)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_select_bg_music_fragment|[5302](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5302)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_select_bg_tagged_music_fragment|[5308](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5308)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_select_bgm_tagged_child_fragment|[5314](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5314)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_select_mix_load_more|[5320](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5320)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_select_mix_voice_child_fragment|[5326](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5326)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_select_mix_voice_fragment|[5332](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5332)|命中|状态：移除 mix_with_turing；移除 pop_layer|
|布局|ugc_select_pic_style_fragment|[5338](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5338)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_select_voice_child_fragment|[5344](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5344)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_select_voice_fragment|[5350](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5350)|命中|状态：占位 create_voice_lv|
|布局|ugc_simple_creation_template_fragement_layout|[5356](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5356)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_single_bot_style_image|[5362](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5362)|命中|状态：移除 sdv_corner_mark|
|布局|ugc_slide_tips_view|[5368](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5368)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_story_character_independent_bot_new|[5374](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5374)|命中|状态：roleCheckBox 状态表 @drawable/ugc_checkbox；移除 botCharacterCantChangeTips|
|布局|ugc_story_example_child_fragment|[5380](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5380)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_story_example_fragment|[5386](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5386)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_story_import_role_item|[5392](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5392)|命中|状态：roleCheckBox 状态表 @drawable/ui_white_solid_checkbox|
|布局|ugc_story_toolbar_navigation_content|[5398](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5398)|命中|状态：移除 jump_icon；移除 right_icon|
|布局|ugc_switch_edit_view|[5404](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5404)|命中|状态：sc_btn 状态表 @drawable/ugc_bg_switch_track|
|布局|ugc_template|[5410](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5410)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_template_list_detail_layout|[5416](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5416)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_text_input_dialog_view|[5422](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5422)|命中|状态：移除 iv_delete；移除 tv_input_length；移除 tv_desc|
|布局|ugc_timbre_category_layout|[5428](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5428)|命中|状态：占位 more_ly；占位 gradient_bg|
|布局|ugc_toolbar|[5434](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5434)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_tpl_description_component_layout|[5440](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5440)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_two_lines_pick_edit_view|[5446](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5446)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_userguide_page1|[5452](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5452)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_userguide_page2|[5458](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5458)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_userguide_page3|[5464](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5464)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_userguide_page4|[5470](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5470)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_userguide_page5|[5476](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5476)|命中|状态：占位 ugc_userguide_title_sub2；占位 ugc_userguide_line2；占位 ugc_userguide_fill_btn|
|布局|ugc_userguide_page6|[5482](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5482)|命中|状态：占位 ugc_userguide_title_sub2；占位 ugc_userguide_title_sub3；移除 ugc_userguide_next_btn；占位 ugc_userguide_add_chapter|
|布局|ugc_userguide_page7|[5488](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5488)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_userguide_page8|[5494](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5494)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_userguide_page9|[5500](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5500)|命中|状态：移除 ugc_userguide_page9_link|
|布局|ugc_userguide_role_icon_layout|[5506](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5506)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_video_prompt_at_character_item|[5512](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5512)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_video_prompt_at_panel|[5518](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5518)|命中|状态：移除 atPanel；移除 atPanelTitle|
|布局|ugc_video_prompt_extra|[5524](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5524)|命中|状态：移除 modelOptionChip；移除 optionLeftMask；移除 optionRightMask|
|布局|ugc_video_prompt_scene_item|[5530](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5530)|命中|状态：移除 sceneSelectedGap；移除 sceneNoReferenceIcon|
|布局|ugc_video_prompt_scene_picker_dialog|[5536](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5536)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_viewstub_storyboard_edit_view_empty|[5542](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5542)|命中|状态：移除 iv_icon；移除 tv_status|
|布局|ugc_viewstub_storyboard_preview_view_generating|[5548](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5548)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_viewstub_storyboard_preview_view_other_status|[5554](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5554)|命中|状态：移除 tv_status|
|布局|ugc_voice_category_item|[5560](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5560)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_voice_edit_activity|[5566](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5566)|命中|状态：移除 voice_name_text；移除 voice_name_del|
|布局|ugc_voice_item_header|[5572](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5572)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_voice_language_pick|[5578](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5578)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_voice_mix_single|[5584](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5584)|命中|状态：占位 lottie_animation|
|布局|ugc_voice_mix_stick_bar|[5590](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5590)|命中|状态：占位 lottie_animation|
|布局|ugc_voice_mix_turing_ly|[5596](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5596)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_voice_single|[5602](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5602)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_voice_tuning_fragment|[5608](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5608)|命中|状态：占位 lottie_animation|
|布局|ugc_widget_animation_input_prompt|[5614](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5614)|命中|状态：透明度 inputEdit 0.0；移除 tipsContent；移除 referenceRolesSlot；移除 aiAgent；移除 template_list_btn|
|布局|ugc_widget_display_prompt_image|[5620](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5620)|命中|状态：移除 illegal_tips|
|布局|ugc_widget_external_character_select_item|[5626](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5626)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_external_character_select_toolbar|[5632](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5632)|命中|状态：移除 gradientView|
|布局|ugc_widget_generate_image|[5638](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5638)|命中|状态：移除 slot_title_layout；延迟 bottom_slot_view|
|布局|ugc_widget_horizontal_scrollable_selector|[5644](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5644)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_image_gen_video|[5650](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5650)|命中|状态：移除 slot_title_layout|
|布局|ugc_widget_multi_role_picture|[5656](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5656)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_multi_role_picture_empty_item|[5662](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5662)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_open_story_form_node_pic|[5668](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5668)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_basic|[5674](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5674)|命中|状态：移除 previewStoryName；移除 global_info_container；移除 global_info|
|布局|ugc_widget_plot_story_form_chapter_status|[5680](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5680)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_chapter_stuatus|[5686](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5686)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_content_item|[5692](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5692)|命中|状态：移除 story_board_video_mask；移除 expand_area；移除 mask_container|
|布局|ugc_widget_plot_story_form_content_item_loading|[5698](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5698)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_footer|[5704](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5704)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_footer_watermark|[5710](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5710)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_node|[5716](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5716)|命中|状态：移除 combineTipsLayout；移除 redrawLayout；移除 plotNodePicLayout；移除 openNodePicLayout；移除 nodeTargetLayout；移除 nodeInteractiveOptionsLayout；移除 endingLayout|
|布局|ugc_widget_plot_story_form_node_board_item|[5722](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5722)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_node_ending|[5728](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5728)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_node_interactive_options|[5734](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5734)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_node_interactive_options_footer|[5740](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5740)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_node_interactive_options_header|[5746](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5746)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_node_interactive_options_item|[5752](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5752)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_node_interactive_options_item_plot|[5758](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5758)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_node_pic|[5764](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5764)|命中|状态：移除 ll_retry_btn；移除 nodePicRv；移除 nodePicView；移除 plotNodePicTips；移除 warnIcon；移除 imageEditGo|
|布局|ugc_widget_plot_story_form_node_target|[5770](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5770)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_form_prologue|[5776](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5776)|命中|状态：占位 bgmIcon；移除 redrawLayout；移除 prologuePicWidget|
|布局|ugc_widget_plot_story_form_title|[5782](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5782)|命中|状态：占位 bgmIcon|
|布局|ugc_widget_plot_story_form_violation_tip|[5788](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5788)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_plot_story_text_board_info_item|[5794](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5794)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_reference_picture|[5800](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5800)|命中|状态：移除 addIcon；移除 warning_icon；移除 clearBtn|
|布局|ugc_widget_reference_picture_role_item|[5806](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5806)|命中|状态：移除 place_holder_icon|
|布局|ugc_widget_story_name_layout|[5812](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5812)|命中|状态：移除 previewStoryName|
|布局|ugc_widget_story_options_selection|[5818](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5818)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_story_role_list_layout|[5824](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5824)|命中|状态：未见显式分支，见属性与代码|
|布局|ugc_widget_template_config|[5830](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5830)|命中|状态：移除 templateConfigContainer；移除 template_btn；移除 template_btn_divider|
|布局|ugc_widget_template_list_new|[5836](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5836)|命中|状态：移除 templateNote|
|布局|ugc_widget_video_model|[5842](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5842)|命中|状态：移除 addIcon|
|布局|ui_common_dialog_layout|[5848](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5848)|命中|状态：移除 iv_dialog_bg；移除 exit_button；移除 extra_long_text_content；移除 custom_content；移除 button_layout_horizontal；移除 more_btn_divider_for_vertical；移除 more_btn_vertical；移除 divider_for_vertical_third；移除 third_|
|布局|ui_components_button_for_story|[5854](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5854)|命中|状态：移除 iv_front_item_view|
|布局|ui_components_im_pop_menu_item|[5860](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5860)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_layout_floating_menu_container|[5866](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5866)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_layout_floating_menu_item|[5872](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5872)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_layout_new_loading_view|[5878](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5878)|命中|状态：移除 tv_tips|
|布局|ui_components_layout_tab|[5884](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5884)|命中|状态：移除 iv_tab_icon|
|布局|ui_components_load_empty_view|[5890](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5890)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_load_error_view|[5896](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5896)|命中|状态：移除 cancelBtn|
|布局|ui_components_load_loading_view|[5902](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5902)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_load_state_view|[5908](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5908)|命中|状态：延迟 error_stub；延迟 empty_stub；延迟 loading_stub|
|布局|ui_components_menu|[5914](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5914)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_menu_item_icon|[5920](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5920)|命中|状态：移除 left_image_view|
|布局|ui_components_menu_item_image|[5926](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5926)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_menu_item_input|[5932](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5932)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_menu_item_simple_text|[5938](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5938)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_menu_item_switch|[5944](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5944)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_menu_item_text|[5950](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5950)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_mix_pop_menu_item_horizontal|[5956](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5956)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_mix_pop_menu_item_vertical|[5962](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5962)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_new_load_state_view|[5968](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5968)|命中|状态：延迟 error_stub；延迟 empty_stub；延迟 loading_stub|
|布局|ui_components_screen_menu_item_layout|[5974](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5974)|命中|状态：移除 icon_bg；移除 url_menu_icon；移除 slot_view|
|布局|ui_components_toast_layout_iv|[5980](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5980)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_toast_layout_lv|[5986](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5986)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_toast_layout_tv|[5992](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5992)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_video_loading_view|[5998](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L5998)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_components_view_common_refresh_footer|[6004](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6004)|命中|状态：移除 err_view|
|布局|ui_components_view_common_refresh_header|[6010](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6010)|命中|状态：移除 tv_title|
|布局|ui_components_view_common_refresh_header_hor|[6016](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6016)|命中|状态：移除 tv_title|
|布局|ui_components_view_common_refresh_header_ver|[6022](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6022)|命中|状态：移除 tv_title|
|布局|ui_components_vip_icon_bar|[6028](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6028)|命中|状态：移除 tv_before_vip；移除 img_vip；移除 tv_after_vip|
|布局|ui_precise_loading_dialog|[6034](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6034)|命中|状态：移除 loading_progress_bar|
|布局|ui_watch_ad_for_coin|[6040](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6040)|命中|状态：移除 adCoinA；移除 adCoinB|
|布局|ui_watch_ad_for_coin_1|[6046](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6046)|命中|状态：未见显式分支，见属性与代码|
|布局|ui_watch_ad_for_coin_2|[6052](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6052)|命中|状态：未见显式分支，见属性与代码|
|布局|update_dialog_activity|[6058](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6058)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_activity_item_view|[6064](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6064)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_avatar|[6070](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6070)|命中|状态：移除 avatar_review；移除 right_icon|
|布局|user_profile_avatar_viewer|[6076](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6076)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_collection_edit_activity|[6082](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6082)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_collection_edit_fragment|[6088](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6088)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_collection_entry|[6094](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6094)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_collection_entry_item|[6100](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6100)|命中|状态：移除 rll_status|
|布局|user_profile_collection_entry_item_add|[6106](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6106)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_collection_work_import_item|[6112](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6112)|命中|状态：cb_check 状态表 @drawable/ui_white_solid_checkbox_with_disable|
|布局|user_profile_collection_work_item|[6118](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6118)|命中|状态：移除 ll_review_status|
|布局|user_profile_draft_box_migration_notify_widget|[6124](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6124)|命中|状态：移除 notify_failed_icon；移除 retry_text|
|布局|user_profile_drafts_list_root_layout|[6130](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6130)|命中|状态：移除 draft_box_migration_notify_widget|
|布局|user_profile_edit_activity|[6136](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6136)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_edit_collection_header_view|[6142](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6142)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_edit_fragment|[6148](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6148)|命中|状态：透明度 edit_profile_nickname_title 0.45；移除 edit_profile_clear_nickname；透明度 edit_profile_username_title 0.45；移除 edit_profile_username_available_icon；移除 edit_profile_username_loading_icon；移除 edit_profil|
|布局|user_profile_header_banner_item_view|[6154](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6154)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_header_banner_view|[6160](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6160)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_import_story_dialog_fragment|[6166](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6166)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_item_jin_gang|[6172](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6172)|命中|状态：移除 tips_view|
|布局|user_profile_main_activity|[6178](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6178)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_mask_view|[6184](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6184)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_member_view|[6190](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6190)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_my_user_info_header_view|[6196](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6196)|命中|状态：移除 third_app_link_container|
|布局|user_profile_other_user_info_header_view|[6202](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6202)|命中|状态：移除 third_app_link_container|
|布局|user_profile_post_entry_no_works_item_layout|[6208](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6208)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_post_story_entry_no_works_layout|[6214](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6214)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_post_story_entry_with_works_layout|[6220](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6220)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_root_layout|[6226](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6226)|命中|状态：移除 view_vip_bar|
|布局|user_profile_third_app_link_edit_dialog|[6232](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6232)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_third_app_link_select_fragment|[6238](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6238)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_third_app_link_select_item_view|[6244](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6244)|命中|状态：移除 third_app_more_icon|
|布局|user_profile_vip_entrance_tag_view|[6250](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6250)|命中|状态：移除 img_light_anim；移除 view_hole|
|布局|user_profile_work_draft_item_layout|[6256](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6256)|命中|状态：移除 works_type_new；移除 works_type|
|布局|user_profile_work_draft_union_item_layout|[6262](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6262)|命中|状态：移除 works_type_new；移除 works_type|
|布局|user_profile_work_my_item_layout|[6268](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6268)|命中|状态：移除 works_type_new；移除 tv_set_top；移除 works_type|
|布局|user_profile_work_other_item_layout|[6274](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6274)|命中|状态：移除 works_type_new；移除 tv_set_top；移除 works_type；延迟 just_saw_mask|
|布局|user_profile_works_item_status_layout|[6280](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6280)|命中|状态：未见显式分支，见属性与代码|
|布局|user_profile_works_title_widget|[6286](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6286)|命中|状态：移除 ll_creator_skin_container；移除 RedDotView；移除 ll_first_add_collection|
|布局|view_character_state|[6292](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6292)|命中|状态：移除 view_notice|
|布局|view_character_state_growth_item|[6298](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6298)|命中|状态：未见显式分支，见属性与代码|
|布局|view_character_state_item|[6304](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6304)|命中|状态：未见显式分支，见属性与代码|
|布局|view_chat_bottom_action_bar|[6310](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6310)|命中|状态：iv_like 状态表 @drawable/icon_like_selector；iv_dislike 状态表 @drawable/icon_dislike_selector；移除 iv_inspiration|
|布局|view_conversation_im_guide|[6316](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6316)|命中|状态：未见显式分支，见属性与代码|
|布局|view_feed_info|[6322](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6322)|命中|状态：未见显式分支，见属性与代码|
|布局|view_first_like_guide|[6328](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6328)|命中|状态：未见显式分支，见属性与代码|
|布局|view_game_audio_item|[6334](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6334)|命中|状态：未见显式分支，见属性与代码|
|布局|view_gesture_guide|[6340](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6340)|命中|状态：未见显式分支，见属性与代码|
|布局|view_im_guide|[6346](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6346)|命中|状态：未见显式分支，见属性与代码|
|布局|view_item_message_idea|[6352](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6352)|命中|状态：移除 ll_retry_msg|
|布局|view_message_idea|[6358](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6358)|命中|状态：移除 limit_text|
|布局|view_model_training_auth_switch_item|[6364](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6364)|命中|状态：root 状态表 @drawable/item_selector|
|布局|view_new_home_bar|[6370](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6370)|命中|状态：移除 iv_close_im；tab_layout 状态表 @drawable/selector_home_top_tab_background；iv_audio_setting 状态表 @drawable/ui_components_icon_new_audio_switch；iv_audio_setting 状态表 @drawable/ui_components_icon_new_aud|
|布局|view_real_time_guide|[6376](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6376)|命中|状态：未见显式分支，见属性与代码|
|布局|view_story_info_bar_like_lottie_lazy|[6382](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6382)|命中|状态：移除 LottieAnimationView|
|布局|view_story_info_bar_v3|[6388](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6388)|命中|状态：移除 ll_danmaku_entry；移除 fl_banner_wrapper；移除 bannerCombineLayout；移除 storyBannerLayout；移除 ll_template_entrance；移除 ll_common_entry；移除 info_bar_status_host；延迟 icon_like_lottie|
|布局|view_story_title_bar|[6394](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6394)|命中|状态：延迟 cv_recent_play_stub；移除 private_tag；延迟 rl_edit_stub；延迟 switch_view_stub；移除 iv_red_dot；移除 fl_growth_bubble_host|
|布局|view_story_title_bar_edit|[6400](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6400)|命中|状态：移除 rl_edit；移除 iv_import_bot_red_dot_edit|
|布局|view_story_title_bar_played_tag|[6406](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6406)|命中|状态：未见显式分支，见属性与代码|
|布局|view_story_title_bar_switch_lazy|[6412](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6412)|命中|状态：未见显式分支，见属性与代码|
|布局|voice_public_fragment|[6418](../maoxiang-ui-239/02-maoxiang-ui-spec.md#L6418)|命中|状态：未见显式分支，见属性与代码|
## 星野功能

[xingye-2.65.213.apk](../../references/xingye-2.65.213/apks/xingye-2.65.213.apk) c01668d7184a1e46251af932f53f0365a5c4e87a674e71e4024de33409ca5f84 

专题按原编号。链路摘取首条箭头行，无箭头取首句；证据仅列本节反引号内可在包中找到的标识，最多三个。无命中不代表没有实现。图号按主要用途归类，不代表整个专题已覆盖。

|编号|专题与原文|链路或说明|包内线索|关联图号|
|---|---|---|---|---|
|3.1|[启动初始化｜B](03-xingye-features-spec.md#L78)|启动页 → 地区与版本检查 → 隐私状态 → 账号状态 → 兴趣信息 → 首页。|待定位|缺|
|3.2|[登录与账号管理｜B](03-xingye-features-spec.md#L95)|手机号、验证码、第三方账号登录 → 身份确认 → 建立账号 → 获取用户资料与设置。|待定位|s01-01 s01-02 s01-03 s01-04|
|3.3|[兴趣冷启动｜A](03-xingye-features-spec.md#L111)|APK 内 `assets/onboarding/config.json` 包含性别偏好、类型偏好和风格偏好配置。|assets/onboarding/config.json|s02-01 s02-02 s02-03 s02-04|
|3.4|[首页与发现｜B](03-xingye-features-spec.md#L121)|首页栏目配置 → 获取对应内容模块 → 加载内容流 → 用户浏览、切换、进入详情或开始聊天。|待定位|s03-01 s03-02 s03-03 s03-04|
|3.5|[搜索｜B](03-xingye-features-spec.md#L137)|搜索首页 → 热门词与推荐词 → 输入联想 → 搜索结果 → 角色、用户或标签详情 → 同类推荐。|待定位|s04-01 s04-02 s04-03 s04-04|
|4.1|[智能体主页｜B](03-xingye-features-spec.md#L147)|主页承担三个任务：|待定位|s21-01 s21-03 s21-04|
|4.2|[关系对象｜B](03-xingye-features-spec.md#L157)|需要区分：|待定位|缺|
|4.3|[智能体多版本设定｜B](03-xingye-features-spec.md#L173)|作者建立多个设定版本 → 用户查看详情 → 选择、刻印或取消使用 → 切换时校验当前对话及存档兼容性。|待定位|s21-02|
|5.1|[会话列表｜B](03-xingye-features-spec.md#L191)|进入消息页 → 按最近消息或排序规则加载会话 → 展示未读与消息摘要 → 进入具体会话。|待定位|s14-03|
|5.2|[聊天初始化｜B](03-xingye-features-spec.md#L207)|进入角色 → 检查可用状态 → 获取角色资料、会话配置、当前设定、历史消息、背景与权益 → 展示开场白或现有会话。|待定位|s05-01 s05-02 s05-03 s05-04|
|5.3|[消息发送与生成｜B](03-xingye-features-spec.md#L223)|输入文字、动作描述、语音或其他支持内容 → 校验 → 发送 → 等待回复 → 流式展示 → 完成 → 更新会话与消息状态。|chat_reply_loading_time_ms@classes19.dex|s06-01 s06-02 s07-01 s07-03|
|5.4|[消息级操作｜B](03-xingye-features-spec.md#L247)|用户 A → 角色 B → 用户 C → 角色 D|待定位|s06-03 s06-04 s07-04 s08-01 s08-02 s08-03|
|5.5|[回溯额度｜A/B](03-xingye-features-spec.md#L274)|包内配置存在：|待定位|s08-04|
|5.6|[模型与对话风格｜B](03-xingye-features-spec.md#L286)|聊天设置 → 查看可用模型 → 切换 → 判断兼容性和计费 → 确认 → 后续对话使用新模型。|待定位|s09-01 s09-02 s09-04|
|5.7|[回复质量反馈｜A](03-xingye-features-spec.md#L303)|预置反馈原因共 10 类：|待定位|缺|
|6.1|[我的对话设定｜B](03-xingye-features-spec.md#L315)|用户可以维护：|待定位|缺|
|6.2|[存档管理｜B](03-xingye-features-spec.md#L339)|聊天菜单 → 存档列表 → 创建或解锁 → 输入标题 → 进入新档 → 配置对话身份 → 独立聊天。|待定位|s10-01 s10-02 s10-03 s10-04|
|6.3|[消息漫游｜B](03-xingye-features-spec.md#L359)|更换设备或重新安装 → 登录原账号 → 请求可同步的历史记录 → 展示保留期限以内的内容。|待定位|s14-04|
|7.1|[记忆的分层｜A/B](03-xingye-features-spec.md#L373)|／ 层级 ／ 内容 ／ 用途 ／|待定位|s11-01|
|7.2|[自动记忆生成｜A](03-xingye-features-spec.md#L385)|聊天积累 → 达到条件 → 生成记忆 → 查询任务状态 → 更新结果 → 查看或解锁。|MemoryV2Page-GMBhrbtC.js|s11-02|
|7.3|[画像编辑与记忆锁定｜A](03-xingye-features-spec.md#L418)|画像列表 → 查看信息 → 编辑、删除、锁定或解锁。|待定位|s11-03|
|7.4|[记忆簿与模板｜B](03-xingye-features-spec.md#L430)|用户可创建、编辑、分享记忆簿，查看其他记忆内容、点赞、导入模板、管理自己的模板。|memory_create_max_count@classes19.dex、memory_hot_min_count@classes19.dex|s11-04|
|8.1|[普通智能体群聊｜B](03-xingye-features-spec.md#L442)|创建群聊 → 选择智能体 → 检查角色资格 → 设置群名与描述 → 配置成员关系 → 编写各自开场白 → 拖动排序 → 选择公开或私密 → 创建 → 开始群聊。|待定位|s14-01 s14-02|
|8.2|[剧情与故事｜B](03-xingye-features-spec.md#L474)|作者建立剧情 → 配置开场、故事目标和相关角色 → 用户进入 → 对话与选项影响走向 → 达成任务或进入下一场景 → 查看成就或重新开始。|待定位|s12-01 s12-04|
|8.3|[挑战与第二阶段｜C](03-xingye-features-spec.md#L491)|作者配置等级、加减分规则、第二阶段形象及设定 → 用户聊天积累进度 → 达到 100 分 → 解锁新形象、新关系或新人设 → 进入第二阶段对话。|enable_ugc_challenge_mode@classes19.dex、false@classes.dex|s12-02 s12-03|
|8.4|[新式剧本编辑器｜A](03-xingye-features-spec.md#L499)|`DramaCreatePage-DwfNKyDQ.js` 还提供另一套结构化剧情编辑逻辑：|DramaCreatePage-DwfNKyDQ.js|缺|
|8.5|[特殊互动消息｜A/C](03-xingye-features-spec.md#L515)|历史消息适配器还能识别：|待定位|缺|
|9.1|[语音消息｜B](03-xingye-features-spec.md#L535)|请求麦克风权限 → 录音 → 检查有效时长 → 转写或发送 → 获取角色声音 → 播放或自动播放。|待定位|s07-02|
|9.2|[AI 电话｜B](03-xingye-features-spec.md#L550)|聊天页或电话入口 → 查询通话模式与余额 → 麦克风授权 → 接入通话 → 语音互动 → 结束通话 → 结算。|待定位|s13-01 s13-02 s13-03 s13-04|
|9.3|[音色创作｜B](03-xingye-features-spec.md#L566)|选择声音库或自行创建 → 添加基础音色或录音 → 调整音色描述、情绪和语调 → 合成试听 → 保存 → 应用到角色。|待定位|s24-01 s24-02|
|9.4|[FM 与作品朗读｜B](03-xingye-features-spec.md#L582)|角色主页 → FM 作品列表 → 选择音频 → 获取声音并播放 → 收藏、分享或查看作者作品。|待定位|缺|
|10.1|[TA 的手机｜B](03-xingye-features-spec.md#L594)|通过对话产生角色生活记录，再以模拟手机应用的方式查看。|待定位|s17-01 s17-02 s17-03 s17-04|
|10.2|[秘密空间｜A/B](03-xingye-features-spec.md#L630)|打开玩法 → 查看指令模板 → 选择角色或星念 → 执行 → 查看生成结果 → 保留历史或插入聊天。|待定位|s18-01|
|10.3|[穿搭｜A](03-xingye-features-spec.md#L647)|选择基础形象 → 选择或生成服装 → 提交生成任务 → 查询生成进度 → 查看作品 → 应用当前穿搭 → 可设置聊天背景。|待定位|s18-02|
|10.4|[时刻｜A/B](03-xingye-features-spec.md#L664)|进入时刻 → 选择角色与场景 → 获取模板及计费配置 → 创建任务 → 等待生成 → 查看历史 → 选为当前时刻或取消 → 删除。|待定位|s18-03 s18-04|
|10.5|[朋友圈｜A](03-xingye-features-spec.md#L674)|邀请角色 → 加入朋友圈 → 开通发帖权益或用户主动发布 → 获取动态 → 角色生成评论及反应 → 展示未读 → 标为已读。|useTxWorldMomentsRealtime-D4Ze-yoH.js|s15-01 s15-02 s15-03 s15-04 s15b-01 s15b-02 s15b-03 s15b-04|
|11.1|[星野市｜A/B](03-xingye-features-spec.md#L707)|首页栏目 → 加载城市资料 → 邀请曾经聊过的角色入住 → 查看居民名册 → 私聊、群聊或朋友圈互动。|today@classes.dex|s19-01 s19-02 s19-04|
|11.2|[城市群聊｜A/B](03-xingye-features-spec.md#L722)|选择已入住居民 → 创建群聊 → 分配成员 → 开始互动 → 查看成员与居民档案 → 管理或解散。|待定位|s19-03|
|11.3|[Xclaw 独立智能体空间｜A/B](03-xingye-features-spec.md#L739)|选择已有角色 → 初始化独立空间 → 导入此前记忆及专属设定 → 开始独立对话 → 使用技能、任务及渠道能力。|clawActions-sIKObFrJ.js|s20-01 s20-02 s20-03 s20-04|
|12.1|[星念类型｜B](03-xingye-features-spec.md#L772)|存在基础星念、主题星念、作者星念、故事星念、独家星念、动态星念、灵动星念以及新式星念相关资源。|待定位|缺|
|12.2|[星念抽取｜B](03-xingye-features-spec.md#L788)|角色或许愿池入口 → 获取主题、可用卡和剩余机会 → 准备抽取 → 选择免费、星钻或广告方式 → 抽取 → 选择或确认卡片 → 入库。|待定位|s22-01 s22-02|
|12.3|[星念参与聊天｜B](03-xingye-features-spec.md#L804)|选择持有星念 → 配置重说或灵感槽位 → 请求生成候选内容 → 选择采用结果。|待定位|缺|
|12.4|[故事星念｜B](03-xingye-features-spec.md#L812)|作者建立故事及星念系列 → 设定星缘门槛 → 用户达到条件 → 领取卡片 → 开启对应剧情 → 集齐后解锁作者隐藏内容。|待定位|缺|
|12.5|[星念交易与展示｜B](03-xingye-features-spec.md#L818)|持有星念 → 查看详情 → 定价上架 → 进入橱窗或市场 → 其他用户购买 → 转移持有关系及收益。|待定位|s22-03 s22-04|
|12.6|[作者星念｜B](03-xingye-features-spec.md#L826)|作者选择角色 → 创建卡面或上传素材 → 设置描述与故事 → 预览 → 审核 → 发布及进入卡池。|待定位|缺|
|13.1|[创建智能体｜A/B](03-xingye-features-spec.md#L836)|创建入口 → 选择基础形象或模板 → 填写名称、简介、内部设定、开场白 → 配置声音、标签、示例 → 预览或审核 → 发布 → 进入管理。|待定位|s23-01|
|13.2|[AI 辅助创作｜B](03-xingye-features-spec.md#L858)|用户给出初始材料 → AI 建议角色设定、声音描述、剧情或目标 → 用户预览和编辑 → 保存。|待定位|s23-02|
|13.3|[形象生成与图片学习｜B](03-xingye-features-spec.md#L864)|选择风格 → 输入描述或上传参考图 → 调整脸部标记及构图 → 安排生成 → 查询预览 → 选择并保存。|待定位|s23-03 s23-04|
|13.4|[草稿与素材库｜B](03-xingye-features-spec.md#L874)|草稿保存 → 再次编辑 → 内容审核 → 提交发布。|待定位|s24-04|
|13.5|[剧情、群聊和卡片创作｜B](03-xingye-features-spec.md#L885)|创作中心还承担：|待定位|缺|
|13.6|[审核与发布生命周期｜B](03-xingye-features-spec.md#L903)|草稿 → 文本、图片或元信息检查 → 提交 → 审核中 → 发布成功。|待定位|缺|
|14.1|[智能体视频｜A/B](03-xingye-features-spec.md#L923)|选择角色 → 获取视频模板、模型和价格 → 选择图片或输入动作描述 → 创建任务 → 轮询进度 → 生成完成 → 编辑信息 → 发布或配置到角色。|待定位|s24-03|
|14.2|[动态背景｜B](03-xingye-features-spec.md#L940)|创建动态背景 → 选择作为当前背景 → 进入聊天播放 → 双击空白区域沉浸观看 → 更换或取消。|待定位|s09-03|
|14.3|[对话生成文章｜A/B](03-xingye-features-spec.md#L946)|多选聊天记录 → 判断是否有生成资格 → 提交任务 → 等待及查询状态 → 系统通知 → 打开文章 → 编辑、发布、分享或删除。|待定位|缺|
|14.4|[星途札记｜B](03-xingye-features-spec.md#L952)|角色开启札记授权 → 用户选择聊天记录及素材 → 制作封面和内页 → 预览编辑 → 提交实体定制。|待定位|缺|
|15.1|[动态发布｜B](03-xingye-features-spec.md#L964)|创建动态 → 填写内容 → 关联智能体、作品或素材 → 添加标签 → 发布 → 进入个人主页及内容流。|待定位|s16-01 s16-04|
|15.2|[评论区｜B](03-xingye-features-spec.md#L970)|动态或角色主页 → 评论列表 → 发布评论 → 回复 → 点赞 → 查看更多回复。|待定位|s16-02 s16-03|
|15.3|[个人主页｜B](03-xingye-features-spec.md#L985)|用户资料、作品、角色、群聊、剧情、记忆簿、收藏、订阅、关注、橱窗和创建统计分别存在管理入口。|待定位|s27-01 s27-02 s27-03 s27-04|
|15.4|[通知中心｜A/B](03-xingye-features-spec.md#L991)|通知按照业务类型拆分：|notice.bundle|s28-01|
|16.1|[关系成长｜B](03-xingye-features-spec.md#L1013)|聊天、互动及任务 → 增加成长值 → 达到等级 → 解锁权益或领取奖励 → 继续互动。|待定位|s25-01|
|16.2|[会员｜B](03-xingye-features-spec.md#L1028)|星月卡、星辰卡等不同档位对应：|待定位|s26-01 s26-02|
|16.3|[钱包与订单｜B](03-xingye-features-spec.md#L1046)|余额查询 → 套餐或商品选择 → 创建订单 → 调起支付 → 确认或取消 → 刷新权益 → 查看交易记录。|待定位|s26-03 s26-04|
|16.4|[星守望与星之印｜B](03-xingye-features-spec.md#L1054)|星守望连接角色作者与支持者，提供角色相关订阅权益。|待定位|缺|
|16.5|[广告与任务｜B](03-xingye-features-spec.md#L1062)|功能次数不足 → 展示可选的广告或奖励路径 → 完成观看 → 领取奖励 → 返回功能继续操作。|待定位|s25-02 s25-03 s25-04|
|17.1|[通用设置｜B](03-xingye-features-spec.md#L1074)|账号资料、系统权限、消息偏好、聊天偏好、缓存清理、隐私状态、版本检查、帮助反馈及黑名单。|待定位|缺|
|17.2|[未成年与监护｜B](03-xingye-features-spec.md#L1078)|年龄判断 → 进入未成年模式或监护认证 → 设置密码或绑定监护人 → 应用功能限制 → 验证后关闭或者找回密码。|待定位|s28-02|
|17.3|[举报与申诉｜B](03-xingye-features-spec.md#L1084)|选择被举报对象 → 获取对应原因 → 提交举报 → 等待处理 → 通知结果。|待定位|s28-03 s28-04|
|17.4|[内容异常与回退｜B](03-xingye-features-spec.md#L1092)|星野对不同类型的异常采取不同处理：|待定位|缺|

## 星野状态和操作候选


|专题|文档行|原文候选|图证|
|---|---|---|---|
|3.1|[80](03-xingye-features-spec.md#L80)|启动页 → 地区与版本检查 → 隐私状态 → 账号状态 → 兴趣信息 → 首页。|缺|
|3.1|[84](03-xingye-features-spec.md#L84)|首次隐私授权及已授权状态。|缺|
|3.1|[85](03-xingye-features-spec.md#L85)|匿名账号与正式账号。|缺|
|3.1|[86](03-xingye-features-spec.md#L86)|地区不可用。|缺|
|3.1|[87](03-xingye-features-spec.md#L87)|未成年模式。|缺|
|3.1|[88](03-xingye-features-spec.md#L88)|账号封禁及场景限制。|缺|
|3.1|[89](03-xingye-features-spec.md#L89)|版本过旧，需要升级才能继续使用某项功能。|缺|
|3.1|[90](03-xingye-features-spec.md#L90)|本地内置业务包与远程业务内容更新。|缺|
|3.1|[91](03-xingye-features-spec.md#L91)|剪贴板活动入口、分享链接和外部唤起。|缺|
|3.2|[97](03-xingye-features-spec.md#L97)|手机号、验证码、第三方账号登录 → 身份确认 → 建立账号 → 获取用户资料与设置。|待逐态匹配|
|3.2|[101](03-xingye-features-spec.md#L101)|验证码发送与校验。|待逐态匹配|
|3.2|[102](03-xingye-features-spec.md#L102)|登录状态刷新、退出登录。|待逐态匹配|
|3.2|[103](03-xingye-features-spec.md#L103)|手机号查询、找回、换绑。|待逐态匹配|
|3.2|[104](03-xingye-features-spec.md#L104)|密码重置。|待逐态匹配|
|3.2|[105](03-xingye-features-spec.md#L105)|实名认证。|待逐态匹配|
|3.2|[106](03-xingye-features-spec.md#L106)|监护关系绑定。|待逐态匹配|
|3.2|[107](03-xingye-features-spec.md#L107)|账号注销与申诉。|待逐态匹配|
|3.2|[109](03-xingye-features-spec.md#L109)|换绑手机号明确区分新号码与原号码相同、号码已绑定其他账号、验证失败等情况。|待逐态匹配|
|3.3|[115](03-xingye-features-spec.md#L115)|性别偏好最多选择 3 项。|待逐态匹配|
|3.3|[116](03-xingye-features-spec.md#L116)|类型偏好最多选择 5 项。|待逐态匹配|
|3.3|[117](03-xingye-features-spec.md#L117)|风格偏好按不同配置组展示。|待逐态匹配|
|3.4|[123](03-xingye-features-spec.md#L123)|首页栏目配置 → 获取对应内容模块 → 加载内容流 → 用户浏览、切换、进入详情或开始聊天。|待逐态匹配|
|3.4|[127](03-xingye-features-spec.md#L127)|普通智能体。|待逐态匹配|
|3.4|[128](03-xingye-features-spec.md#L128)|剧情与故事。|待逐态匹配|
|3.4|[129](03-xingye-features-spec.md#L129)|角色视频。|待逐态匹配|
|3.4|[130](03-xingye-features-spec.md#L130)|角色手机玩法。|待逐态匹配|
|3.4|[131](03-xingye-features-spec.md#L131)|社交动态。|待逐态匹配|
|3.4|[132](03-xingye-features-spec.md#L132)|卡片内容。|待逐态匹配|
|3.4|[133](03-xingye-features-spec.md#L133)|专题活动和运营推荐。|待逐态匹配|
|3.5|[139](03-xingye-features-spec.md#L139)|搜索首页 → 热门词与推荐词 → 输入联想 → 搜索结果 → 角色、用户或标签详情 → 同类推荐。|待逐态匹配|
|4.1|[155](03-xingye-features-spec.md#L155)|主页依赖角色状态，可能出现公开、隐藏、仅作者可聊、审核中、下架、违规处理及临时改写版本。|待逐态匹配|
|4.3|[175](03-xingye-features-spec.md#L175)|作者建立多个设定版本 → 用户查看详情 → 选择、刻印或取消使用 → 切换时校验当前对话及存档兼容性。|待逐态匹配|
|4.3|[179](03-xingye-features-spec.md#L179)|智能体身份与具体设定版本分离。|待逐态匹配|
|4.3|[180](03-xingye-features-spec.md#L180)|某些切换需要重新开始对话。|待逐态匹配|
|4.3|[181](03-xingye-features-spec.md#L181)|设定与存档不一致时提示记忆混乱风险。|待逐态匹配|
|4.3|[182](03-xingye-features-spec.md#L182)|用户能够选择继续当前存档，或者新建匹配设定的存档。|待逐态匹配|
|4.3|[183](03-xingye-features-spec.md#L183)|星之印提供特定版本的持有能力；关闭新购买权限不代表已购用户立即失去资格。|待逐态匹配|
|5.1|[193](03-xingye-features-spec.md#L193)|进入消息页 → 按最近消息或排序规则加载会话 → 展示未读与消息摘要 → 进入具体会话。|待逐态匹配|
|5.1|[197](03-xingye-features-spec.md#L197)|联系人检索。|待逐态匹配|
|5.1|[198](03-xingye-features-spec.md#L198)|聊过的角色列表。|待逐态匹配|
|5.1|[199](03-xingye-features-spec.md#L199)|关注与连接列表。|待逐态匹配|
|5.1|[200](03-xingye-features-spec.md#L200)|长按置顶、取消置顶、删除。|待逐态匹配|
|5.1|[201](03-xingye-features-spec.md#L201)|群聊及特殊会话。|待逐态匹配|
|5.1|[202](03-xingye-features-spec.md#L202)|历史消息同步和消息漫游。|待逐态匹配|
|5.1|[203](03-xingye-features-spec.md#L203)|通知与业务红点。|待逐态匹配|
|5.2|[209](03-xingye-features-spec.md#L209)|进入角色 → 检查可用状态 → 获取角色资料、会话配置、当前设定、历史消息、背景与权益 → 展示开场白或现有会话。|待逐态匹配|
|5.2|[213](03-xingye-features-spec.md#L213)|初次聊天。|待逐态匹配|
|5.2|[214](03-xingye-features-spec.md#L214)|继续历史会话。|待逐态匹配|
|5.2|[215](03-xingye-features-spec.md#L215)|新存档。|待逐态匹配|
|5.2|[216](03-xingye-features-spec.md#L216)|原存档加载。|待逐态匹配|
|5.2|[217](03-xingye-features-spec.md#L217)|剧情聊天。|待逐态匹配|
|5.2|[218](03-xingye-features-spec.md#L218)|挑战模式。|待逐态匹配|
|5.2|[219](03-xingye-features-spec.md#L219)|作者预览。|待逐态匹配|
|5.2|[220](03-xingye-features-spec.md#L220)|群聊。|待逐态匹配|
|5.2|[221](03-xingye-features-spec.md#L221)|模型不可用或权益不足。|待逐态匹配|
|5.3|[225](03-xingye-features-spec.md#L225)|输入文字、动作描述、语音或其他支持内容 → 校验 → 发送 → 等待回复 → 流式展示 → 完成 → 更新会话与消息状态。|待逐态匹配|
|5.3|[229](03-xingye-features-spec.md#L229)|普通输入。|待逐态匹配|
|5.3|[230](03-xingye-features-spec.md#L230)|语音录制。|待逐态匹配|
|5.3|[231](03-xingye-features-spec.md#L231)|消息发送中。|待逐态匹配|
|5.3|[232](03-xingye-features-spec.md#L232)|发送失败，可点击重试。|待逐态匹配|
|5.3|[233](03-xingye-features-spec.md#L233)|AI 回复等待。|待逐态匹配|
|5.3|[234](03-xingye-features-spec.md#L234)|思考中。|待逐态匹配|
|5.3|[235](03-xingye-features-spec.md#L235)|流式输出。|待逐态匹配|
|5.3|[236](03-xingye-features-spec.md#L236)|停止生成。|待逐态匹配|
|5.3|[237](03-xingye-features-spec.md#L237)|继续回复。|待逐态匹配|
|5.3|[238](03-xingye-features-spec.md#L238)|内容失败。|待逐态匹配|
|5.3|[239](03-xingye-features-spec.md#L239)|模型不可用。|待逐态匹配|
|5.3|[240](03-xingye-features-spec.md#L240)|次数不足。|待逐态匹配|
|5.3|[241](03-xingye-features-spec.md#L241)|消息反馈。|待逐态匹配|
|5.4|[257](03-xingye-features-spec.md#L257)|／ 撤回 ／ 历史用户消息 ／ 删除该条及后续对话 ／|待逐态匹配|
|5.4|[262](03-xingye-features-spec.md#L262)|最关键的是回溯和撤回的边界：|待逐态匹配|
|5.4|[265](03-xingye-features-spec.md#L265)|用户 A → 角色 B → 用户 C → 角色 D|待逐态匹配|
|5.4|[268](03-xingye-features-spec.md#L268)|撤回 C：保留 A、B|待逐态匹配|
|5.4|[269](03-xingye-features-spec.md#L269)|撤回 A：从 A 开始清除|待逐态匹配|
|5.5|[278](03-xingye-features-spec.md#L278)|旧版回溯时间窗口：3 天。|待逐态匹配|
|5.5|[279](03-xingye-features-spec.md#L279)|新版回溯时间窗口：30 天。|待逐态匹配|
|5.5|[280](03-xingye-features-spec.md#L280)|用户消息数量相关上限：500。|待逐态匹配|
|5.6|[288](03-xingye-features-spec.md#L288)|聊天设置 → 查看可用模型 → 切换 → 判断兼容性和计费 → 确认 → 后续对话使用新模型。|待逐态匹配|
|5.6|[292](03-xingye-features-spec.md#L292)|默认模型与思考模型。|待逐态匹配|
|5.6|[293](03-xingye-features-spec.md#L293)|工具类模型。|待逐态匹配|
|5.6|[294](03-xingye-features-spec.md#L294)|模型选择引导。|待逐态匹配|
|5.6|[295](03-xingye-features-spec.md#L295)|按消息消耗额度。|待逐态匹配|
|5.6|[296](03-xingye-features-spec.md#L296)|免费体验及会员额度。|待逐态匹配|
|5.6|[297](03-xingye-features-spec.md#L297)|模型不可用时返回默认模型。|待逐态匹配|
|5.6|[298](03-xingye-features-spec.md#L298)|双语模式与部分模型不兼容。|待逐态匹配|
|5.6|[299](03-xingye-features-spec.md#L299)|模拟器体验仅适用于特定模型的文案。|待逐态匹配|
|6.1|[319](03-xingye-features-spec.md#L319)|用户名称。|缺|
|6.1|[320](03-xingye-features-spec.md#L320)|性别及身份描述。|缺|
|6.1|[321](03-xingye-features-spec.md#L321)|对话中使用的头像。|缺|
|6.1|[322](03-xingye-features-spec.md#L322)|多套主控形象。|缺|
|6.1|[323](03-xingye-features-spec.md#L323)|全局人设。|缺|
|6.1|[324](03-xingye-features-spec.md#L324)|当前角色专属设定。|缺|
|6.1|[325](03-xingye-features-spec.md#L325)|对话风格与示例。|缺|
|6.2|[341](03-xingye-features-spec.md#L341)|聊天菜单 → 存档列表 → 创建或解锁 → 输入标题 → 进入新档 → 配置对话身份 → 独立聊天。|待逐态匹配|
|6.2|[345](03-xingye-features-spec.md#L345)|查看存档列表。|待逐态匹配|
|6.2|[346](03-xingye-features-spec.md#L346)|查看存档详情。|待逐态匹配|
|6.2|[347](03-xingye-features-spec.md#L347)|查看对话条数。|待逐态匹配|
|6.2|[348](03-xingye-features-spec.md#L348)|修改存档信息。|待逐态匹配|
|6.2|[349](03-xingye-features-spec.md#L349)|读取和切换存档。|待逐态匹配|
|6.2|[350](03-xingye-features-spec.md#L350)|解锁存档位。|待逐态匹配|
|6.2|[351](03-xingye-features-spec.md#L351)|清空指定存档。|待逐态匹配|
|6.3|[361](03-xingye-features-spec.md#L361)|更换设备或重新安装 → 登录原账号 → 请求可同步的历史记录 → 展示保留期限以内的内容。|待逐态匹配|
|7.2|[387](03-xingye-features-spec.md#L387)|聊天积累 → 达到条件 → 生成记忆 → 查询任务状态 → 更新结果 → 查看或解锁。|待逐态匹配|
|7.2|[396](03-xingye-features-spec.md#L396)|failed      生成失败|待逐态匹配|
|7.2|[401](03-xingye-features-spec.md#L401)|正在确认更新状态。|待逐态匹配|
|7.2|[402](03-xingye-features-spec.md#L402)|状态查询暂时不可用。|待逐态匹配|
|7.2|[403](03-xingye-features-spec.md#L403)|已完成但页面刷新失败。|待逐态匹配|
|7.2|[404](03-xingye-features-spec.md#L404)|首轮记忆预约成功或失败。|待逐态匹配|
|7.2|[405](03-xingye-features-spec.md#L405)|达到要求后自动解锁。|待逐态匹配|
|7.2|[406](03-xingye-features-spec.md#L406)|已有任务运行，阻止重复生成。|待逐态匹配|
|7.2|[410](03-xingye-features-spec.md#L410)|发起生成请求有 15 秒超时处理。|待逐态匹配|
|7.2|[411](03-xingye-features-spec.md#L411)|查询任务状态有 10 秒超时处理。|待逐态匹配|
|7.2|[412](03-xingye-features-spec.md#L412)|正常运行中约每 3 秒查询。|待逐态匹配|
|7.2|[413](03-xingye-features-spec.md#L413)|连续查询异常后进入更慢的重试路径。|待逐态匹配|
|7.2|[414](03-xingye-features-spec.md#L414)|页面重新可见时重新检查状态。|待逐态匹配|
|7.2|[416](03-xingye-features-spec.md#L416)|这是本次证据最完整的异步功能之一。**生成失败、查询失败和展示刷新失败被单独处理。**|待逐态匹配|
|7.3|[420](03-xingye-features-spec.md#L420)|画像列表 → 查看信息 → 编辑、删除、锁定或解锁。|待逐态匹配|
|7.3|[422](03-xingye-features-spec.md#L422)|锁定后，该字段不再被自动更新，直到用户主动解除锁定。|待逐态匹配|
|7.3|[424](03-xingye-features-spec.md#L424)|事件固定与画像锁定不同：|待逐态匹配|
|7.3|[426](03-xingye-features-spec.md#L426)|画像锁定：防止自动修改。|待逐态匹配|
|7.3|[427](03-xingye-features-spec.md#L427)|事件固定：增加后续聊天优先参考该事件的机会。|待逐态匹配|
|7.3|[428](03-xingye-features-spec.md#L428)|取消固定：结束优先参考，不等于删除事件。|待逐态匹配|
|8.1|[444](03-xingye-features-spec.md#L444)|创建群聊 → 选择智能体 → 检查角色资格 → 设置群名与描述 → 配置成员关系 → 编写各自开场白 → 拖动排序 → 选择公开或私密 → 创建 → 开始群聊。|待逐态匹配|
|8.1|[457](03-xingye-features-spec.md#L457)|有成员关系。|待逐态匹配|
|8.1|[458](03-xingye-features-spec.md#L458)|有开场白顺序。|待逐态匹配|
|8.1|[459](03-xingye-features-spec.md#L459)|可以指定智能体回复。|待逐态匹配|
|8.1|[460](03-xingye-features-spec.md#L460)|存在成员语音及旁白。|待逐态匹配|
|8.1|[461](03-xingye-features-spec.md#L461)|支持重启群聊。|待逐态匹配|
|8.1|[462](03-xingye-features-spec.md#L462)|有群聊详情和成员列表。|待逐态匹配|
|8.1|[464](03-xingye-features-spec.md#L464)|资格异常：|待逐态匹配|
|8.1|[466](03-xingye-features-spec.md#L466)|仅自己可见的智能体只能用于符合条件的私密群聊。|待逐态匹配|
|8.1|[467](03-xingye-features-spec.md#L467)|下架或审核异常的成员可能被移除。|待逐态匹配|
|8.1|[468](03-xingye-features-spec.md#L468)|公开群聊需要符合公开使用条件。|待逐态匹配|
|8.1|[469](03-xingye-features-spec.md#L469)|成员不足导致无法创建。|待逐态匹配|
|8.1|[470](03-xingye-features-spec.md#L470)|成员违规可能导致整个群聊不可用。|待逐态匹配|
|8.2|[476](03-xingye-features-spec.md#L476)|作者建立剧情 → 配置开场、故事目标和相关角色 → 用户进入 → 对话与选项影响走向 → 达成任务或进入下一场景 → 查看成就或重新开始。|待逐态匹配|
|8.2|[480](03-xingye-features-spec.md#L480)|剧情列表和剧情详情。|待逐态匹配|
|8.2|[481](03-xingye-features-spec.md#L481)|开场文字及语音。|待逐态匹配|
|8.2|[482](03-xingye-features-spec.md#L482)|剧情目标及达成条件。|待逐态匹配|
|8.2|[483](03-xingye-features-spec.md#L483)|回复分支。|待逐态匹配|
|8.2|[484](03-xingye-features-spec.md#L484)|进入下一场景。|待逐态匹配|
|8.2|[485](03-xingye-features-spec.md#L485)|剧情成就。|待逐态匹配|
|8.2|[486](03-xingye-features-spec.md#L486)|作者置顶、取消置顶、隐藏剧情。|待逐态匹配|
|8.2|[487](03-xingye-features-spec.md#L487)|剧情内容更新。|待逐态匹配|
|8.3|[493](03-xingye-features-spec.md#L493)|作者配置等级、加减分规则、第二阶段形象及设定 → 用户聊天积累进度 → 达到 100 分 → 解锁新形象、新关系或新人设 → 进入第二阶段对话。|待逐态匹配|
|8.4|[503](03-xingye-features-spec.md#L503)|剧本标题、封面及背景。|缺|
|8.4|[504](03-xingye-features-spec.md#L504)|用户与角色的初始身份。|缺|
|8.4|[505](03-xingye-features-spec.md#L505)|可变化的情绪或属性数值。|缺|
|8.4|[506](03-xingye-features-spec.md#L506)|多章节标题与概要。|缺|
|8.4|[507](03-xingye-features-spec.md#L507)|必须触发的关键事件。|缺|
|8.4|[508](03-xingye-features-spec.md#L508)|情绪基调。|缺|
|8.4|[509](03-xingye-features-spec.md#L509)|数值达标才能选择的分支。|缺|
|8.4|[510](03-xingye-features-spec.md#L510)|AI 辅助生成或手动撰写。|缺|
|8.4|[511](03-xingye-features-spec.md#L511)|保存草稿与发布。|缺|
|8.5|[519](03-xingye-features-spec.md#L519)|贴纸。|缺|
|8.5|[520](03-xingye-features-spec.md#L520)|红包及领取、拒绝。|缺|
|8.5|[521](03-xingye-features-spec.md#L521)|塔罗请求。|缺|
|8.5|[522](03-xingye-features-spec.md#L522)|火花签到。|缺|
|8.5|[523](03-xingye-features-spec.md#L523)|位置分享。|缺|
|8.5|[524](03-xingye-features-spec.md#L524)|碰拳、碰杯。|缺|
|8.5|[525](03-xingye-features-spec.md#L525)|特殊互动指令。|缺|
|8.5|[526](03-xingye-features-spec.md#L526)|剧情选项。|缺|
|8.5|[527](03-xingye-features-spec.md#L527)|剧情自由输入。|缺|
|9.1|[537](03-xingye-features-spec.md#L537)|请求麦克风权限 → 录音 → 检查有效时长 → 转写或发送 → 获取角色声音 → 播放或自动播放。|待逐态匹配|
|9.1|[539](03-xingye-features-spec.md#L539)|异常状态包含权限关闭、录音启动失败、时长不足、转写失败、语音加载中等。|待逐态匹配|
|9.1|[543](03-xingye-features-spec.md#L543)|普通语音输入最短配置 1,000 毫秒。|待逐态匹配|
|9.1|[544](03-xingye-features-spec.md#L544)|新录音器最长 60 秒。|待逐态匹配|
|9.1|[545](03-xingye-features-spec.md#L545)|静默检测 1.5 秒。|待逐态匹配|
|9.1|[546](03-xingye-features-spec.md#L546)|最低有效录音时长参数 0.2 秒。|待逐态匹配|
|9.2|[552](03-xingye-features-spec.md#L552)|聊天页或电话入口 → 查询通话模式与余额 → 麦克风授权 → 接入通话 → 语音互动 → 结束通话 → 结算。|待逐态匹配|
|9.2|[556](03-xingye-features-spec.md#L556)|免费时长。|待逐态匹配|
|9.2|[557](03-xingye-features-spec.md#L557)|会员时长。|待逐态匹配|
|9.2|[558](03-xingye-features-spec.md#L558)|关系成长额外赠送。|待逐态匹配|
|9.2|[559](03-xingye-features-spec.md#L559)|余额不足。|待逐态匹配|
|9.2|[560](03-xingye-features-spec.md#L560)|切换通话模式。|待逐态匹配|
|9.2|[561](03-xingye-features-spec.md#L561)|版本不支持。|待逐态匹配|
|9.2|[562](03-xingye-features-spec.md#L562)|主动结束与异常退出。|待逐态匹配|
|9.3|[568](03-xingye-features-spec.md#L568)|选择声音库或自行创建 → 添加基础音色或录音 → 调整音色描述、情绪和语调 → 合成试听 → 保存 → 应用到角色。|待逐态匹配|
|9.3|[572](03-xingye-features-spec.md#L572)|标签化声音库。|待逐态匹配|
|9.3|[573](03-xingye-features-spec.md#L573)|按比例混合基础声音。|待逐态匹配|
|9.3|[574](03-xingye-features-spec.md#L574)|文本描述生成声音。|待逐态匹配|
|9.3|[575](03-xingye-features-spec.md#L575)|上传或录制声音素材。|待逐态匹配|
|9.3|[576](03-xingye-features-spec.md#L576)|声音复刻。|待逐态匹配|
|9.3|[577](03-xingye-features-spec.md#L577)|音色改名、删除、容量管理。|待逐态匹配|
|9.3|[578](03-xingye-features-spec.md#L578)|智能推荐声音描述。|待逐态匹配|
|9.4|[584](03-xingye-features-spec.md#L584)|角色主页 → FM 作品列表 → 选择音频 → 获取声音并播放 → 收藏、分享或查看作者作品。|缺|
|10.1|[620](03-xingye-features-spec.md#L620)|心率：每 20～50 轮对话更新。|待逐态匹配|
|10.1|[621](03-xingye-features-spec.md#L621)|花园：每 50～100 轮有概率触发。|待逐态匹配|
|10.1|[622](03-xingye-features-spec.md#L622)|绘画：每 20 轮可触发一次。|待逐态匹配|
|10.1|[623](03-xingye-features-spec.md#L623)|鱼缸：每 20 轮可触发一次更新，每次生成两条鱼。|待逐态匹配|
|10.1|[624](03-xingye-features-spec.md#L624)|告白：每 20 轮可能触发，每日最多一次。|待逐态匹配|
|10.2|[632](03-xingye-features-spec.md#L632)|打开玩法 → 查看指令模板 → 选择角色或星念 → 执行 → 查看生成结果 → 保留历史或插入聊天。|待逐态匹配|
|10.2|[636](03-xingye-features-spec.md#L636)|自定义指令。|待逐态匹配|
|10.2|[637](03-xingye-features-spec.md#L637)|模板详情。|待逐态匹配|
|10.2|[638](03-xingye-features-spec.md#L638)|指令执行历史。|待逐态匹配|
|10.2|[639](03-xingye-features-spec.md#L639)|删除历史记录。|待逐态匹配|
|10.2|[640](03-xingye-features-spec.md#L640)|阶段奖励。|待逐态匹配|
|10.2|[641](03-xingye-features-spec.md#L641)|观看广告。|待逐态匹配|
|10.2|[642](03-xingye-features-spec.md#L642)|次卡与订阅。|待逐态匹配|
|10.2|[643](03-xingye-features-spec.md#L643)|自动生成开关。|待逐态匹配|
|10.3|[649](03-xingye-features-spec.md#L649)|选择基础形象 → 选择或生成服装 → 提交生成任务 → 查询生成进度 → 查看作品 → 应用当前穿搭 → 可设置聊天背景。|待逐态匹配|
|10.3|[653](03-xingye-features-spec.md#L653)|多个基础形象。|待逐态匹配|
|10.3|[654](03-xingye-features-spec.md#L654)|穿搭部件列表。|待逐态匹配|
|10.3|[655](03-xingye-features-spec.md#L655)|生成任务历史。|待逐态匹配|
|10.3|[656](03-xingye-features-spec.md#L656)|正在生成的任务。|待逐态匹配|
|10.3|[657](03-xingye-features-spec.md#L657)|服装拆解。|待逐态匹配|
|10.3|[658](03-xingye-features-spec.md#L658)|保存拆解部件。|待逐态匹配|
|10.3|[659](03-xingye-features-spec.md#L659)|耐久度购买。|待逐态匹配|
|10.3|[660](03-xingye-features-spec.md#L660)|切换当前形象及穿搭。|待逐态匹配|
|10.4|[666](03-xingye-features-spec.md#L666)|进入时刻 → 选择角色与场景 → 获取模板及计费配置 → 创建任务 → 等待生成 → 查看历史 → 选为当前时刻或取消 → 删除。|待逐态匹配|
|10.5|[676](03-xingye-features-spec.md#L676)|邀请角色 → 加入朋友圈 → 开通发帖权益或用户主动发布 → 获取动态 → 角色生成评论及反应 → 展示未读 → 标为已读。|待逐态匹配|
|10.5|[680](03-xingye-features-spec.md#L680)|普通动态。|待逐态匹配|
|10.5|[681](03-xingye-features-spec.md#L681)|专属朋友圈。|待逐态匹配|
|10.5|[682](03-xingye-features-spec.md#L682)|私密动态。|待逐态匹配|
|10.5|[683](03-xingye-features-spec.md#L683)|已订阅角色动态。|待逐态匹配|
|10.5|[684](03-xingye-features-spec.md#L684)|用户自己的帖子。|待逐态匹配|
|10.5|[685](03-xingye-features-spec.md#L685)|角色主动发帖。|待逐态匹配|
|10.5|[691](03-xingye-features-spec.md#L691)|已发布。|待逐态匹配|
|10.5|[692](03-xingye-features-spec.md#L692)|生成中。|待逐态匹配|
|10.5|[693](03-xingye-features-spec.md#L693)|已生成。|待逐态匹配|
|10.5|[694](03-xingye-features-spec.md#L694)|保持沉默。|待逐态匹配|
|10.5|[695](03-xingye-features-spec.md#L695)|没有额度。|待逐态匹配|
|10.5|[696](03-xingye-features-spec.md#L696)|余额不足。|待逐态匹配|
|10.5|[697](03-xingye-features-spec.md#L697)|失败。|待逐态匹配|
|11.1|[709](03-xingye-features-spec.md#L709)|首页栏目 → 加载城市资料 → 邀请曾经聊过的角色入住 → 查看居民名册 → 私聊、群聊或朋友圈互动。|待逐态匹配|
|11.1|[713](03-xingye-features-spec.md#L713)|新用户默认进入 `today`。|待逐态匹配|
|11.1|[714](03-xingye-features-spec.md#L714)|初始化等待参数 1,500 毫秒。|待逐态匹配|
|11.1|[715](03-xingye-features-spec.md#L715)|城市群聊。|待逐态匹配|
|11.1|[716](03-xingye-features-spec.md#L716)|居民朋友圈。|待逐态匹配|
|11.1|[717](03-xingye-features-spec.md#L717)|主动互动。|待逐态匹配|
|11.1|[718](03-xingye-features-spec.md#L718)|城市介绍与总结页。|待逐态匹配|
|11.2|[724](03-xingye-features-spec.md#L724)|选择已入住居民 → 创建群聊 → 分配成员 → 开始互动 → 查看成员与居民档案 → 管理或解散。|待逐态匹配|
|11.2|[728](03-xingye-features-spec.md#L728)|每个群聊最多选择 8 位居民。|待逐态匹配|
|11.2|[729](03-xingye-features-spec.md#L729)|移出群聊不会取消居民身份或朋友圈邀请。|待逐态匹配|
|11.2|[730](03-xingye-features-spec.md#L730)|成员变化从下一轮回复开始生效。|待逐态匹配|
|11.2|[731](03-xingye-features-spec.md#L731)|解散群聊不会把居民移出城市。|待逐态匹配|
|11.2|[732](03-xingye-features-spec.md#L732)|移出城市则会影响朋友圈居民身份。|待逐态匹配|
|11.2|[733](03-xingye-features-spec.md#L733)|正在订阅中的居民可能需要等待订阅结束。|待逐态匹配|
|11.2|[735](03-xingye-features-spec.md#L735)|客户端还会处理群聊数据不匹配、同步游标未推进、空响应、回执不匹配等异常。|待逐态匹配|
|11.3|[741](03-xingye-features-spec.md#L741)|选择已有角色 → 初始化独立空间 → 导入此前记忆及专属设定 → 开始独立对话 → 使用技能、任务及渠道能力。|待逐态匹配|
|11.3|[747](03-xingye-features-spec.md#L747)|独立会话及未读。|待逐态匹配|
|11.3|[748](03-xingye-features-spec.md#L748)|主动消息。|待逐态匹配|
|11.3|[749](03-xingye-features-spec.md#L749)|定时任务。|待逐态匹配|
|11.3|[750](03-xingye-features-spec.md#L750)|技能变更。|待逐态匹配|
|11.3|[751](03-xingye-features-spec.md#L751)|渠道切换。|待逐态匹配|
|11.3|[752](03-xingye-features-spec.md#L752)|推荐回复。|待逐态匹配|
|11.3|[753](03-xingye-features-spec.md#L753)|网页及图片生成相关能力。|待逐态匹配|
|11.3|[754](03-xingye-features-spec.md#L754)|QQ、微信等渠道接入引导。|待逐态匹配|
|11.3|[755](03-xingye-features-spec.md#L755)|主动检查频率和额度管理。|待逐态匹配|
|12.1|[778](03-xingye-features-spec.md#L778)|收藏。|缺|
|12.1|[779](03-xingye-features-spec.md#L779)|对话风格调整。|缺|
|12.1|[780](03-xingye-features-spec.md#L780)|推荐回复。|缺|
|12.1|[781](03-xingye-features-spec.md#L781)|重说。|缺|
|12.1|[782](03-xingye-features-spec.md#L782)|剧情解锁。|缺|
|12.1|[783](03-xingye-features-spec.md#L783)|聊天背景。|缺|
|12.1|[784](03-xingye-features-spec.md#L784)|视频制作。|缺|
|12.1|[785](03-xingye-features-spec.md#L785)|交易。|缺|
|12.1|[786](03-xingye-features-spec.md#L786)|作者收益。|缺|
|12.2|[790](03-xingye-features-spec.md#L790)|角色或许愿池入口 → 获取主题、可用卡和剩余机会 → 准备抽取 → 选择免费、星钻或广告方式 → 抽取 → 选择或确认卡片 → 入库。|待逐态匹配|
|12.2|[794](03-xingye-features-spec.md#L794)|定向抽取。|待逐态匹配|
|12.2|[795](03-xingye-features-spec.md#L795)|更换定向卡。|待逐态匹配|
|12.2|[796](03-xingye-features-spec.md#L796)|抽取记录。|待逐态匹配|
|12.2|[797](03-xingye-features-spec.md#L797)|免费机会。|待逐态匹配|
|12.2|[798](03-xingye-features-spec.md#L798)|抽取中尚未完成选择的恢复。|待逐态匹配|
|12.2|[799](03-xingye-features-spec.md#L799)|未拆封星念的时效提示。|待逐态匹配|
|12.2|[800](03-xingye-features-spec.md#L800)|卡片销毁及相关规则。|待逐态匹配|
|12.3|[806](03-xingye-features-spec.md#L806)|选择持有星念 → 配置重说或灵感槽位 → 请求生成候选内容 → 选择采用结果。|缺|
|12.4|[814](03-xingye-features-spec.md#L814)|作者建立故事及星念系列 → 设定星缘门槛 → 用户达到条件 → 领取卡片 → 开启对应剧情 → 集齐后解锁作者隐藏内容。|缺|
|12.5|[820](03-xingye-features-spec.md#L820)|持有星念 → 查看详情 → 定价上架 → 进入橱窗或市场 → 其他用户购买 → 转移持有关系及收益。|待逐态匹配|
|12.6|[828](03-xingye-features-spec.md#L828)|作者选择角色 → 创建卡面或上传素材 → 设置描述与故事 → 预览 → 审核 → 发布及进入卡池。|缺|
|13.1|[838](03-xingye-features-spec.md#L838)|创建入口 → 选择基础形象或模板 → 填写名称、简介、内部设定、开场白 → 配置声音、标签、示例 → 预览或审核 → 发布 → 进入管理。|待逐态匹配|
|13.2|[860](03-xingye-features-spec.md#L860)|用户给出初始材料 → AI 建议角色设定、声音描述、剧情或目标 → 用户预览和编辑 → 保存。|待逐态匹配|
|13.3|[866](03-xingye-features-spec.md#L866)|选择风格 → 输入描述或上传参考图 → 调整脸部标记及构图 → 安排生成 → 查询预览 → 选择并保存。|待逐态匹配|
|13.4|[876](03-xingye-features-spec.md#L876)|草稿保存 → 再次编辑 → 内容审核 → 提交发布。|待逐态匹配|
|13.4|[882](03-xingye-features-spec.md#L882)|删除原素材可能同步删除关联动态。|待逐态匹配|
|13.4|[883](03-xingye-features-spec.md#L883)|删除分享动态不一定删除原始素材。|待逐态匹配|
|13.5|[889](03-xingye-features-spec.md#L889)|普通剧情及任务。|缺|
|13.5|[890](03-xingye-features-spec.md#L890)|群聊模板。|缺|
|13.5|[891](03-xingye-features-spec.md#L891)|角色关系编辑。|缺|
|13.5|[892](03-xingye-features-spec.md#L892)|作者星念。|缺|
|13.5|[893](03-xingye-features-spec.md#L893)|星念剧情和系列。|缺|
|13.5|[894](03-xingye-features-spec.md#L894)|动态背景。|缺|
|13.5|[895](03-xingye-features-spec.md#L895)|视频卡片。|缺|
|13.5|[896](03-xingye-features-spec.md#L896)|角色时刻。|缺|
|13.5|[897](03-xingye-features-spec.md#L897)|声音合成。|缺|
|13.5|[898](03-xingye-features-spec.md#L898)|模板生成。|缺|
|13.5|[899](03-xingye-features-spec.md#L899)|标签创建。|缺|
|13.6|[905](03-xingye-features-spec.md#L905)|草稿 → 文本、图片或元信息检查 → 提交 → 审核中 → 发布成功。|缺|
|13.6|[907](03-xingye-features-spec.md#L907)|失败路径包括：|缺|
|13.6|[909](03-xingye-features-spec.md#L909)|内容敏感。|缺|
|13.6|[910](03-xingye-features-spec.md#L910)|仅自己可见。|缺|
|13.6|[911](03-xingye-features-spec.md#L911)|生成失败。|缺|
|13.6|[912](03-xingye-features-spec.md#L912)|达到容量上限。|缺|
|13.6|[913](03-xingye-features-spec.md#L913)|已发布作品下架。|缺|
|13.6|[914](03-xingye-features-spec.md#L914)|作者修改后重新提交。|缺|
|13.6|[915](03-xingye-features-spec.md#L915)|用户申诉。|缺|
|13.6|[916](03-xingye-features-spec.md#L916)|审核通过后恢复。|缺|
|13.6|[917](03-xingye-features-spec.md#L917)|已应用内容被撤销后恢复默认形象。|缺|
|14.1|[925](03-xingye-features-spec.md#L925)|选择角色 → 获取视频模板、模型和价格 → 选择图片或输入动作描述 → 创建任务 → 轮询进度 → 生成完成 → 编辑信息 → 发布或配置到角色。|待逐态匹配|
|14.1|[929](03-xingye-features-spec.md#L929)|查看历史生成记录。|待逐态匹配|
|14.1|[930](03-xingye-features-spec.md#L930)|收藏或查看视频资产。|待逐态匹配|
|14.1|[931](03-xingye-features-spec.md#L931)|对其他角色拍同款。|待逐态匹配|
|14.1|[932](03-xingye-features-spec.md#L932)|许愿并查看进度。|待逐态匹配|
|14.1|[933](03-xingye-features-spec.md#L933)|解锁视频。|待逐态匹配|
|14.1|[934](03-xingye-features-spec.md#L934)|删除或取消配置。|待逐态匹配|
|14.1|[935](03-xingye-features-spec.md#L935)|提交生成反馈。|待逐态匹配|
|14.1|[936](03-xingye-features-spec.md#L936)|标记不感兴趣。|待逐态匹配|
|14.2|[942](03-xingye-features-spec.md#L942)|创建动态背景 → 选择作为当前背景 → 进入聊天播放 → 双击空白区域沉浸观看 → 更换或取消。|待逐态匹配|
|14.3|[948](03-xingye-features-spec.md#L948)|多选聊天记录 → 判断是否有生成资格 → 提交任务 → 等待及查询状态 → 系统通知 → 打开文章 → 编辑、发布、分享或删除。|缺|
|14.3|[950](03-xingye-features-spec.md#L950)|生成失败存在不扣除生成机会的说明。文章删除不可恢复。|缺|
|14.4|[954](03-xingye-features-spec.md#L954)|角色开启札记授权 → 用户选择聊天记录及素材 → 制作封面和内页 → 预览编辑 → 提交实体定制。|缺|
|15.1|[966](03-xingye-features-spec.md#L966)|创建动态 → 填写内容 → 关联智能体、作品或素材 → 添加标签 → 发布 → 进入个人主页及内容流。|待逐态匹配|
|15.2|[972](03-xingye-features-spec.md#L972)|动态或角色主页 → 评论列表 → 发布评论 → 回复 → 点赞 → 查看更多回复。|待逐态匹配|
|15.2|[976](03-xingye-features-spec.md#L976)|置顶评论。|待逐态匹配|
|15.2|[977](03-xingye-features-spec.md#L977)|删除评论。|待逐态匹配|
|15.2|[978](03-xingye-features-spec.md#L978)|禁止特定用户评论。|待逐态匹配|
|15.2|[979](03-xingye-features-spec.md#L979)|恢复评论权限。|待逐态匹配|
|15.2|[980](03-xingye-features-spec.md#L980)|关闭整个评论区。|待逐态匹配|
|15.2|[981](03-xingye-features-spec.md#L981)|重新开放。|待逐态匹配|
|15.2|[982](03-xingye-features-spec.md#L982)|控制是否展示自己的关系等级。|待逐态匹配|
|15.2|[983](03-xingye-features-spec.md#L983)|在条件允许时提及智能体。|待逐态匹配|
|15.3|[989](03-xingye-features-spec.md#L989)|主页拥有者与其他访客具备不同操作权限。被拉黑后无法继续查看相关作品和用户信息。|待逐态匹配|
|15.4|[995](03-xingye-features-spec.md#L995)|互动评论。|待逐态匹配|
|15.4|[996](03-xingye-features-spec.md#L996)|点赞。|待逐态匹配|
|15.4|[997](03-xingye-features-spec.md#L997)|关注和连接。|待逐态匹配|
|15.4|[998](03-xingye-features-spec.md#L998)|新订阅。|待逐态匹配|
|15.4|[999](03-xingye-features-spec.md#L999)|星念与交易。|待逐态匹配|
|15.4|[1000](03-xingye-features-spec.md#L1000)|审核结果。|待逐态匹配|
|15.4|[1001](03-xingye-features-spec.md#L1001)|内容生成完成。|待逐态匹配|
|15.4|[1002](03-xingye-features-spec.md#L1002)|系统通知。|待逐态匹配|
|15.4|[1003](03-xingye-features-spec.md#L1003)|活动奖励。|待逐态匹配|
|16.1|[1015](03-xingye-features-spec.md#L1015)|聊天、互动及任务 → 增加成长值 → 达到等级 → 解锁权益或领取奖励 → 继续互动。|待逐态匹配|
|16.1|[1019](03-xingye-features-spec.md#L1019)|用户与角色的关系等级。|待逐态匹配|
|16.1|[1020](03-xingye-features-spec.md#L1020)|星缘。|待逐态匹配|
|16.1|[1021](03-xingye-features-spec.md#L1021)|智能体星光值。|待逐态匹配|
|16.1|[1022](03-xingye-features-spec.md#L1022)|星芒等级。|待逐态匹配|
|16.1|[1023](03-xingye-features-spec.md#L1023)|消费等级。|待逐态匹配|
|16.1|[1024](03-xingye-features-spec.md#L1024)|排行榜和身份称号。|待逐态匹配|
|16.1|[1026](03-xingye-features-spec.md#L1026)|不能把这些合并成单一经验值。不同体系分别影响角色互动、创作者表现、平台权限与消费权益。|待逐态匹配|
|16.2|[1032](03-xingye-features-spec.md#L1032)|更多聊天次数。|待逐态匹配|
|16.2|[1033](03-xingye-features-spec.md#L1033)|思考模型额度。|待逐态匹配|
|16.2|[1034](03-xingye-features-spec.md#L1034)|回复灵感。|待逐态匹配|
|16.2|[1035](03-xingye-features-spec.md#L1035)|重说与改写。|待逐态匹配|
|16.2|[1036](03-xingye-features-spec.md#L1036)|回溯与撤回。|待逐态匹配|
|16.2|[1037](03-xingye-features-spec.md#L1037)|消息漫游。|待逐态匹配|
|16.2|[1038](03-xingye-features-spec.md#L1038)|增强记忆。|待逐态匹配|
|16.2|[1039](03-xingye-features-spec.md#L1039)|免费星念。|待逐态匹配|
|16.2|[1040](03-xingye-features-spec.md#L1040)|语音自动播放。|待逐态匹配|
|16.2|[1041](03-xingye-features-spec.md#L1041)|通话权益。|待逐态匹配|
|16.2|[1042](03-xingye-features-spec.md#L1042)|星钻奖励。|待逐态匹配|
|16.3|[1048](03-xingye-features-spec.md#L1048)|余额查询 → 套餐或商品选择 → 创建订单 → 调起支付 → 确认或取消 → 刷新权益 → 查看交易记录。|待逐态匹配|
|16.5|[1064](03-xingye-features-spec.md#L1064)|功能次数不足 → 展示可选的广告或奖励路径 → 完成观看 → 领取奖励 → 返回功能继续操作。|待逐态匹配|
|17.1|[1076](03-xingye-features-spec.md#L1076)|账号资料、系统权限、消息偏好、聊天偏好、缓存清理、隐私状态、版本检查、帮助反馈及黑名单。|缺|
|17.2|[1080](03-xingye-features-spec.md#L1080)|年龄判断 → 进入未成年模式或监护认证 → 设置密码或绑定监护人 → 应用功能限制 → 验证后关闭或者找回密码。|待逐态匹配|
|17.3|[1086](03-xingye-features-spec.md#L1086)|选择被举报对象 → 获取对应原因 → 提交举报 → 等待处理 → 通知结果。|待逐态匹配|
|17.4|[1094](03-xingye-features-spec.md#L1094)|星野对不同类型的异常采取不同处理：|缺|
|17.4|[1096](03-xingye-features-spec.md#L1096)|／ 异常 ／ 可见处理 ／|缺|
|17.4|[1099](03-xingye-features-spec.md#L1099)|／ 群成员异常 ／ 移除成员或停用群聊 ／|缺|
|17.4|[1101](03-xingye-features-spec.md#L1101)|／ 视频生成审核失败 ／ 部分场景返还权益 ／|缺|
|17.4|[1102](03-xingye-features-spec.md#L1102)|／ 记忆生成失败 ／ 重新生成 ／|缺|
|17.4|[1103](03-xingye-features-spec.md#L1103)|／ 记忆查询失败 ／ 保留任务并重新查询 ／|缺|

## 星野页面与场景


|场景与原文|APK 默认布局命中|布局或页面线索|状态判读|
|---|---|---|---|
|[单聊主屏](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L28)|1/1|chat_page_with_bg_v2|背景在底，消息滚动区由顶栏边界和底部输入区夹住。新消息按钮、阶段升级、角色状态、背景控制器和视频标记初始移除。代码 ig3:5840–5863 在提醒数据缺失、校验失败或标志为零时隐藏 alertContainer 并继续；有效时覆盖背景、加暗并填标题副标题。不是默认每次进场都弹。|
|[单聊输入区](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L32)|1/1|chat_view_bottom_bar_layout|附件、记忆、表情、相机、模型与红点各自开关。功能面板 invisible 保留测量空间；推荐和表情面板 gone 不占空间。SingleChatBottomView:1733–1752 动画显示时隐藏推荐图标，动画隐藏后根据 getEnableRecommendReal 恢复。|
|[AI](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L36)|1/1|chat_ai_message_item_v2|回复 消息容器上下各 12dp；可选 32dp 头像、名称和多选框在气泡外。正文与附加操作分层。adapter.f:1181–1189 续写图标换成旋转加载控件；673–676 可见反向替换。该等待只占操作位。|
|[等待首条内容](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L40)|1/1|chat_ai_message_loading_item_v2|独立的消息占位行，带左箭头和 loading 容器。头像、名称、提示文字初始移除。与现有气泡内续写等待不同。|
|[思考区](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L44)|1/1|chat_thinking_view|标题旁有箭头，正文和分隔线独立；可容纳折叠呈现，是否默认展开不能只凭箭头判断。|
|[换回复](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L48)|1/1|chat_rephrase_dialog_fragment|标题、关闭与提示下方是翻页容器，页码配前后按钮。断网图文与重试按钮另成一组。下方改写、免费和订阅提示与内容翻页分离，卡片入口默认移除。|
|[模型选择](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L52)|1/1|chat_model_switch_v2_dialog_fragment|标题、帮助与副标题下是带状态容器的滚动列表；介绍图、分隔和全局开关初始不占位。不能由弹层推断每次选择都会全局生效。|
|[模型卡](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L56)|1/1|chat_model_switch_v2_card|名称、价格、勾选、描述和权益分区。限额计数、图标、新标记及标签组可独立出现，价格和勾选是不同元素。|
|[语音通话](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L60)|1/1|chat_voice_phone_call_activity|背景遮罩上有迷你、主通话、接通前控件组。接听与挂断各有加载位。VoicePhoneCallActivity.T9:1822–1857 切文字时收键盘入口、展开输入栏、请求焦点并交换两组可见性；返回语音清焦点、收输入栏，入口还受模式限制。|
|[群聊](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L64)|1/1|chat_group_page_v2|群聊单独声明背景图和阴影，消息列表沿用顶部边界与底栏，新消息按钮初始移除。不要把单聊提醒层自动套过来。|
|[会话列表](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L68)|1/1|chat_contact_list_fragment|骨架、刷新列表、空提示、重试各有容器。同步引导含开始和关闭；同步中是动画加两行说明。两组初始都移除，不等于列表为空。|
|[聊天设置](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L72)|1/1|chat_full_settings_fragment|返回与标题下方滚动。身份卡含头像、标签、描述；偏好分模型、气泡、背景、续说、主动消息、全屏等行。流式开关和解释、互动分组初始隐藏。|
|[聊天背景](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L76)|1/1|chat_background_setting_dialog_fragment_layout|遮罩、拖动指示与标题包住滚动内容。普通背景与卡片背景分两栏段，各有创建或获取入口，确认键单列，预览与确认可分开。|
|[存档列表](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L80)|1/1|chat_slot_list_activity|动态背景上并列关闭和帮助，渐变标题配数量，下方状态容器和列表。数量与内容分离。|
|[存档详情](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L84)|1/1|chat_slot_detail_activity|状态容器之外，背景图叠主色层，信息区与应用按钮分离；关闭与更多是不同出口。|
|[小说阅读](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L88)|1/1|chat_novel_detail_page|退出和标题在滚动容器外，长文置于底边渐隐滚动区；该结构没有聊天输入栏。|
|[剧情详情](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L92)|1/1|chat_story_detail_fragment|底部面板上有关闭和举报，剧情名、编号、作者、订阅与连接量、聊天量、成就统计先于标签和分页内容。|
|[记忆阅读](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L96)|1/1|chat_memory_feed_fragment|底图上覆盖消息列表，上下遮罩分隔信息与正文，顶部单独显示角色。与创建记忆的选中数工具栏分属不同布局。|
|[主框架](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L100)|1/1|main_fragment|内容容器与底部导航为两个子层，导航项由独立模板承载；不能由图标文件数推出线上标签数量。|
|[首次偏好](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L104)|1/1|main_onboarding_fragment_v2|滚动区中依次是招呼图、性别说明与三种选项、年龄标签列表、跳过和全年龄入口。全年龄副标题初始不占位。|
|[手机登录](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L108)|1/1|login_telephone_fragment|顶部退出与切换模式；号码、密码、验证码、邀请码分组。获取与倒计时为两个控件，提交文字和等待图标分离。XML 同时声明不表示各种输入同时出现。|
|[首页推荐](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L112)|1/1|feed_fragment_v2|翻页区、空占位、入口容器和侧栏按钮共享一层；外侧有通用状态视图。与瀑布流卡片分开。|
|[发现角色卡](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L116)|1/1|feed_water_fall_npc_item|大图上覆遮罩和角标，下方角色头像、名字、描述、关系、作者及连接数分层；类型图标初始移除。|
|[搜索入口](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L120)|1/1|npc_search_square_fragment|搜索框含搜索和清除图标，取消初始移除。下方单一片段容器可换入推荐、联想或结果。|
|[搜索结果](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L124)|1/1|npc_search_result_fragment|顶部标签之外另有刷新列表、加载提示和含错误图、文案、重试键的区域。标签不在重试容器内。|
|[角色主页](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L128)|1/1|npc_detail_page_activity|立绘、模糊层、顶遮罩与关闭更多按钮叠放；滚动信息含名称、编号、作者与数据。换头像和重置背景提示默认移除，另有青少年模式分组。|
|[发动态](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L132)|1/1|npc_post_create_fragment|关闭和顶部发布位，下方滚动区含标签、正文、引用、媒体和关联角色。长文与已选头像组初始移除；底部另设发布位。|
|[回忆列表](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L136)|1/1|npc_memories_fragment|刷新列表、加载提示、图文重试区分开，重试区初始移除。|
|[创作中心](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L140)|1/1|ugc_creation_center_fragment_v2|底部面板承载分页和标签，工具条有关闭，标题与草稿入口初始隐藏。|
|[生成形象](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L144)|1/1|ugc_create_figure_fragment_v4|可滚动的配置段和底部确认区分开，按钮上方附加提示默认移除。具体输入由动态配置段决定。|
|[形象确认](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L148)|1/1|ugc_figure_confirm_fragment_v4|主图带水印、无效说明、可选举报和 AI 标记；头像另有编辑和无效图标。原图与提示词独立。默认操作组为重生成和确认，单独重生成键初始隐藏。|
|[声音合成](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L152)|1/1|ugc_new_voice_synthesis_fragment|确认按钮独立于协调滚动容器；压缩头部、自定义声音列表和分页区共同承载选声。|
|[录音授权](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L156)|1/1|ugc_recording_dialog_fragment|遮罩上的面板依次给出朗读稿、时长提示、麦克风区与松手提示。时长、结束、进度和同意区独立；控件存在不代表已授权。|
|[训练等待](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L160)|1/1|ugc_lora_create_loading_fragment|动画按钮、进度文本、说明和分隔线构成专用等待态。进度值不由布局决定。|
|[场景创作](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L164)|1/1|ugc_native_moment_fragment|关闭、角色名和引导压在场景区之上，底部操作独立。旋转手势说明层默认移除。|
|[视频历史](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L168)|1/1|ugc_video_history_list_fragment_layout|通用状态页包刷新和列表，底部菜单初始不占位。|
|[草稿箱](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L172)|1/1|ugc_draft_box_fragment|关闭和标题下先呈现草稿数量、两段说明和会员链接，列表在其后。说明区不属于任一草稿行。|
|[开卡](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L176)|1/1|card_open_fragment|跳过按钮与卡区分离。卡区初始隐形占位，静态图、动画图、遮罩、翻面、翻页和结果列表分层。store.open.chat.b:445–471 对遮罩、翻页和背景分开改透明度，部分层取一半值。|
|[卡片详情](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L180)|1/1|card_detail_activity|底图与滚动详情叠放，翻面、作者追加、商品信息、举报、分享和引导分区。三版操作栏初始都隐藏，不能把各版按钮拼成一排。|
|[等级任务](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L184)|1/1|level_detail_item_task|图标、标题、说明、动作文案与图形各自布局，屏障协调右侧占宽。领取后和空权益另有独立条目。|
|[会员详情](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L188)|1/1|vip_detail_fragment_v3|头部返回、标签、帮助之下，非会员区放标题、商品和说明，会员区放头像、名称、到期日及身份。两套头部初始隐藏，权益正文复用。|
|[资产](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L192)|1/1|user_assets_fragment|标签条与分页器纵向排列；切分类与单类列表是两层布局。|
|[个人主页](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L196)|1/1|user_profile_fragment|纯色、图、动态背景、压暗、渐变和模糊均为候选层。刷新区有可折叠头部和迷你头像昵称；邀请、背包、更多、角标分别受控。|
|[个人资料](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L200)|1/1|user_edit_profile_fragment|底部面板内可滚动编辑头像、名称、性别和设定。设定分组初始移除，聊天默认选项与提交分离。|
|[通知](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L204)|1/1|notice_fragment|顶栏返回与标题，正文为列表。评论、关注、交易和订阅还各有独立布局或脚本入口，不能用一张列表概括。|
|[设置](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L208)|1/1|setting_fragment|关闭和标题下是动态设置列表；调试入口初始移除。具体设置行需结合适配器，非固定菜单。|
|[青少年密码](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L212)|1/1|setting_teenager_open_password_fragment|顶栏、密码标题、副标题与专用输入控件；二次确认、关闭和找回有各自的布局资源。|
|[素材管理](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L216)|0/1|ugc/MATERIALS待查|深底 #121214，内容内边距上下 12、左右 16。状态上下文之外有空草稿、错误、选中与删除成功提示。与不可编辑路由共用模块 1036。|
|[素材只读入口](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L220)|0/1|ugc/MATERIALS_UNEDITABLE待查|与管理入口共用组件；模块里的删除提示不能证明此入口允许删除。|
|[视频生成](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L224)|0/1|ugc/UG_GEN_VIDEO_PAGE待查|全屏容器叠绝对定位控件，横向对齐操作。生成状态和审核状态分列；出现生成成功反馈不保证审核通过。|
|[视频预览](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L228)|0/1|ugc/UG_VIDEO_PREVIEW_PAGE待查|预览模块单独注册；同样读取生成和审核状态，并有成功、失败提示。不是另一个生成进度值。|
|[订阅通知](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L232)|0/1|notice/SUBSCRIBE_NOTICE待查|深底 #1C1D20，横向两端对齐，纵向内边距 12。模块含结果状态和错误提示。|
|[签到面板](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L236)|0/1|/daily-checkin待查|sheetWrap 包背景和操作位。加载时有骨架字和按钮槽，异常有图标与说明。签到按钮另有禁用、视频进度与返回样式，双倍弹层独立注册。|
|[背包装扮](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L240)|0/1|/user/backpack待查|顶部返回与资料预览卡，下方装扮分类。锁定卡片、徽标、操作键各有样式，空内容和等待分别处理。|
|[举报](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L244)|0/1|/report待查|原因列表提供勾选态，图片区分添加、删除和计数；脚本含进度、失败和成功标识。|
|[申诉](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L248)|0/1|/appeal待查|原因项含图标、选中标记与说明。图片证据模块与举报共用样式，提交成功和查询状态另有标识。|

## 星野入口和布局索引


|类型|条目|原文行|包内复核|初始状态或关联|
|---|---|---|---|---|
|脚本|explore/EXPLORE_MAIN|[256](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L256)|待核|[562, 779] · 见子模块|
|脚本|feed/INTERESTS|[257](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L257)|待核|[562, 779] · selected、showToast、showsVerticalScrollIndicator、showsHorizontalScrollIndicator|
|脚本|feed/HOT_RANK|[258](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L258)|待核|[562, 787] · statusbar_height|
|脚本|notice/TRADE_NOTICE|[259](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L259)|待核|[562, 579] · EResultStatus、showsVerticalScrollIndicator、status|
|脚本|notice/SUBSCRIBE_NOTICE|[260](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L260)|待核|[562, 744] · Error、error、showToast、status_msg、status、EResultStatus|
|脚本|ugc/PROGRESS_EDITOR|[261](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L261)|待核|[562, 1194] · showToast、status、status_msg、fail、status_message、error、challenge_setting_status、statusbar_height、setLoading|
|脚本|ugc/MATERIALS|[262](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L262)|待核|[562, 1036] · UgcPageStatusContext、visible、status、EResultStatus、ugc_create_center_draft_box_empty、error_here、isSelected、selected、setSelected|
|脚本|ugc/MATERIALS_UNEDITABLE|[263](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L263)|待核|[562, 1036] · UgcPageStatusContext、visible、status、EResultStatus、ugc_create_center_draft_box_empty、error_here、isSelected、selected、setSelected|
|脚本|ugc/PREVIEW_IMAGE_PAGE|[264](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L264)|待核|[562, 1191] · loading、success、error、imageLoading、loadingText、UgcPageStatusContext、visible、subscribe_status、statusbar_height|
|脚本|ugc/UG_VIDEO_PROMPT_PAGE|[265](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L265)|待核|[562, 1212] · selectedText、selected、error、status_code、status_msg、showToast、ugc_upload_image_failed、fail、statusbar_height|
|脚本|ugc/UG_VIDEO_LIBRARY|[266](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L266)|待核|[562, 1218] · statusWrapper、statusText、status_code、status_msg、showToast、fail、generation_status、status、EVideoStatus|
|脚本|ugc/UG_GEN_VIDEO_PAGE|[267](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L267)|待核|[562, 1223] · generation_status、status、EVideoStatus、moderation_status、EUGVideoModerationStatus、status_code、showToast、status_message、fail|
|脚本|ugc/UG_VIDEO_PREVIEW_PAGE|[268](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L268)|待核|[562, 1232] · generation_status、status、EVideoStatus、moderation_status、EUGVideoModerationStatus、showToast、ai_video_h5_success_toast、ai_video_h5_fail_toast、status_message|
|脚本|ugc/MOMENT_GEN_VIDEO_PAGE|[269](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L269)|待核|[562, 1199] · errorContainer、status_code、showToast、status_msg、status、Error、moderation_status、VisibleNone、error_here|
|脚本|ugc/DYNAMICBG_GEN_VIDEO_PAGE|[270](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L270)|待核|[562, 1233] · generateFailTitle、npc_dynamic_creat_8_failed、generateFailSubTitle、npc_dynamic_creat_8_failed_1、reviewFailTitle、reviewFailSubTitle、npc_dynamic_creat_16_failed、emptyTip|
|脚本|ugc/VIDEO_CARD_GEN_VIDEO_PAGE|[271](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L271)|待核|[562, 796] · generateFailTitle、generateFailSubTitle、npc_gacha_create_4_failed_2、reviewFailTitle、reviewFailSubTitle、emptyTip、status_code、status_msg、status|
|脚本|ugc/DYNAMICBG_VIDEO_DETAIL_PAGE|[272](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L272)|待核|[562, 1234] · generateFailTitle、npc_dynamic_creat_8_failed、generateFailSubTitle、npc_dynamic_creat_8_failed_1、emptyTip|
|脚本|ugc/VIDEO_CARD_ATTACHMENT_GEN_VIDEO_PAGE|[273](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L273)|待核|[562, 834] · generateFailTitle、generateFailSubTitle、npc_gacha_create_4_failed_2、reviewFailTitle、reviewFailSubTitle、emptyTip、status_code、status_msg|
|脚本|index/Home|[274](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L274)|待核|[619, 620] · 见子模块|
|脚本|index/LikeNotice|[275](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L275)|待核|[619, 622] · Error、showToast、status_msg、status、EResultStatus|
|脚本|index/MATERIALS|[276](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L276)|待核|[619, 878] · status、EResultStatus、ugc_create_center_draft_box_empty、status_code、selected、setSelected、imageStatus、EImageStatus、status_msg|
|脚本|index/MATERIALS_UNEDITABLE|[277](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L277)|待核|[619, 1040] · status、EResultStatus、status_code、ugc_create_center_draft_box_empty、selected、setSelected、imageStatus、EImageStatus、status_msg|
|脚本|index/PREVIEW_IMAGE_PAGE|[278](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L278)|待核|[619, 662] · loading、success、error、imageLoading、loadingText、showsVerticalScrollIndicator、showsHorizontalScrollIndicator、onError、status|
|网页|/appeal|[284](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L284)|待核|index-CUP7OXvg.js · get_appeal_status、_checked_xa2bb_47、checked、frontend_appeal_page_submitted_successfully、status_msg、showProcess|
|网页|/ban_appeal|[285](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L285)|待核|index-DdvauLNv.js · _checked_rzmia_74、checked、frontend_banappeal_page_submitted_successfully、status_msg、showProcess、success_btn、success_toast|
|网页|/report|[286](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L286)|待核|index-CWJflxNN.js · _status_1plqu_11、_checked_1plqu_62、status、checked、_checked_46hft_36、success、Error|
|网页|/safe_rewriter|[287](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L287)|待核|index-DPTMsxud.js · visible、_statusWrapper_9y5o3_99、_emptyIcon_9y5o3_106、_statusText1_9y5o3_114、_statusText2_9y5o3_119、statusWrapper、emptyIcon|
|网页|/identity_verify|[288](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L288)|待核|index-RIAx0lBV.js · disabled、_disabled_1mvsu_77、status、real_name_auth_status、status_msg、loading|
|网页|/guardian_verify|[289](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L289)|待核|index-epkyjFEW.js · SmsCodeLocked、_disabled_1ui50_245、disabled、status_msg、fail_reason、checked、onLoginFail|
|网页|/login_verify_code|[290](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L290)|待核|index-6D9ptGzR.js · _npcCardSelected_etqia_142、_successBlock_etqia_194、_errorBlock_etqia_224、_errorIcon_etqia_237、_errorText_etqia_250、npcCardSelected、successBlock|
|网页|/bind_card|[291](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L291)|待核|index-DwQONpzC.js · _disabled_xt0w6_26、disabled、status、status_msg、Error、checked|
|网页|/app/delete|[292](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L292)|待核|index-CFmJBEtv.js · 待核|
|网页|/app/delete/new|[293](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L293)|待核|index-mrwiy_UI.js · 待核|
|网页|/risk_control|[294](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L294)|待核|index-FsQ1M6OS.js · _loadingIcon_9k213_31、_disabled_9k213_87、loadingIcon、disabled、statusbar_height、status_msg、status_code|
|网页|/activity/select-npc-entrance|[295](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L295)|待核|index-DYkj4NGX.js · Error、success、failed、error_code、h5_entrance_retry_click、loading、retry|
|网页|/activity/dimensional_weave|[296](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L296)|待核|index-unY9jXwA.js · empty_error、useStatusBarHeight、actionBlocked、dimensional_weave_action_blocked、mediaError、dimensional_weave_media_error、Error|
|网页|/video_gacha_campaign|[297](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L297)|待核|index-BdLj6PZU.js · loading、showcase、Error、LotteryError、status_code、status_msg、pageshow|
|网页|/xingye-h5-next/video_gacha_campaign|[298](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L298)|待核|index-BdLj6PZU.js · loading、showcase、Error、LotteryError、status_code、status_msg、pageshow|
|网页|/departure_together|[299](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L299)|待核|RouteEntry-BhtSX7a4.js · 待核|
|网页|/claim_prize|[300](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L300)|待核|index-CTPA1x8d.js · empty_error、NetworkError、network_error、_empty_nx55t_1、empty、loading、error|
|网页|/new-user-gift-pack|[301](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L301)|待核|index-BVV3oiav.js · promotion_popup_pay_success、promotion_popup_pay_fail、Error、error_message、native_error、error_、loading|
|网页|/anniv3|[302](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L302)|待核|index-Cn7odEpG.js · usePageVisible、usePurchaseBlocked、_lowerContentNativeEmpty_1vope_214、_lowerLoading_1vope_230、_taskItemLocked_1vope_596、_clueCodeLocked_1vope_862、_loadingDot_1vope_1081|
|网页|/anniv3/instructions|[303](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L303)|待核|index-Btl3EqbH.js · visible|
|网页|/anniv3/report|[304](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L304)|待核|index-DI56kVkg.js · _loadingStar_fcbqj_1190、loadingStar、loading、onError、showLabels、savePending、disabled|
|网页|/invite|[305](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L305)|待核|index-6ak85d2o.js · visible、Error、error、failed、loading、showCelebration、showFloat|
|网页|/xclaw-invite|[306](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L306)|待核|index-Zc6xJQE5.js · Success、SystemError、_fillCodeBtnDisabled_1kf8h_245、fillCodeBtnDisabled、disabled、_inputDisabled_10nlm_74、_confirmBtnDisabled_10nlm_96|
|网页|/back_gift|[307](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L307)|待核|index-D9Bjjf4O.js · empty、_empty_13374_76、status_msg、onLoginSuccess、onLoginFail、showRight|
|网页|/back_gift_v2|[308](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L308)|待核|index-C30jHX0G.js · locked、empty、_empty_n572v_82、status_msg、onLoginSuccess、onLoginFail、error|
|网页|/welcome_back_letter|[309](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L309)|待核|index-DBQ8PmuE.js · error、showRight|
|网页|/ny_letter|[310](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L310)|待核|index-CoIFYh63.js · statusbar_height、error、showLeft、showMusic、showShare、visible、keyboardVisible|
|网页|/creator_season|[311](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L311)|待核|index-DLLZcMKN.js · empty、_empty_1mghw_38、status_msg、success、Error、btn_status、showRight|
|网页|/dragon_boat_festival|[312](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L312)|待核|index-Dm5-ygy9.js · Error、success、_zongziCardSelected_mv5tl_275、_zongziCardLocked_mv5tl_282、_actionPending_mv5tl_539、zongziCardSelected、zongziCardLocked|
|网页|/activity/national_day_festival|[313](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L313)|待核|index-3-IHHm5d.js · _diamondChipEmpty_j5p9a_83、_actionPending_j5p9a_177、diamondChipEmpty、actionPending、pendingAction、disabled、loading|
|网页|/activity/double11_new_user_commercialization|[314](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L314)|待核|index-BDqFL8e-.js · statusbar_height、showRuleEntry、loading、_grantStatus_1m07c_222、grantStatus、grant_status、disabled|
|网页|/qixi_topup|[315](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L315)|待核|index-CDSWFq74.js · usePurchaseBlocked、visible、Error、success、failed、empty、fail|
|网页|/qixi_2026|[316](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L316)|待核|index-BkVgumkD.js · _errorPage_1b6h3_1、errorPage、errorText|
|网页|/meow_summer_event|[317](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L317)|待核|index-DeJGeITu.js · empty、empty_ndg2e_1060、status_msg、call_native_fail_error、loading、selected_zongzi_id、selected_card_id|
|网页|/daily-checkin|[318](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L318)|待核|index-Cq9lTLGT.js · _loadingSheet_k4454_31、_loadingSlots_k4454_82、_errorContent_k4454_236、_errorIcon_k4454_247、_errorMsg_k4454_251、loadingSheet、loadingSlots|
|网页|/daily-checkin/full|[319](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L319)|待核|index-xo5Af77T.js · videoDisabled、disabled、visible、success、error、failed、showDoublePopup|
|网页|/daily-checkin/double-popup|[320](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L320)|待核|index-DEqsJ_XT.js · show、h5_daily_checkin_watch_video_fail、visible|
|网页|/interactive_video|[321](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L321)|待核|index-CnToUTty.js · useStatusBarHeight、Error、loading、error、retry、_loading_34ij0_119、_errorPanel_34ij0_193|
|网页|/interactive_video/detail|[322](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L322)|待核|index-CqNalzLi.js · statusbar_height、error、showLeft、showMusic、showShare、visible、successShotId|
|网页|/social_link_submit|[323](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L323)|待核|index-DfLRUDnw.js · disabled、_error_mpq5j_31、error、url_empty、Error、social_link_submit_target_resolve_error、npcStatus|
|网页|/social_link_submit/my|[324](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L324)|待核|index-A7gmF3af.js · pending、social_link_submit_empty_pending、social_link_submit_empty_approved、social_link_submit_empty_rejected、status、social_link_submit_tab_pending、selected|
|网页|/|[325](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L325)|待核|index-DmFJ7SXf.js · _selectedCard_nya8d_130、selectedCard、loading|
|网页|/download|[326](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L326)|待核|index-CeJLwwo_.js · visible|
|网页|/apk|[327](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L327)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/apk/introduction|[328](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L328)|待核|Introduction-ujbfhmf_.js · loading|
|网页|/apk/permission|[329](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L329)|待核|Permission-C4bON6Fr.js · loading|
|网页|/about_stories|[330](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L330)|待核|index-DQuvlGVc.js · 待核|
|网页|/creator_guide|[331](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L331)|待核|index-C3ZDU7jV.js · selected、checked、uploading、_h5StatusBar_55e4j_14、h5StatusBar|
|网页|/claw/:nameAndNpcId|[332](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L332)|待核|index-CyvD7OIM.js · _pending_1h99e_168、_error_1h99e_172、_pendingDot_1h99e_208、_retryBtn_1h99e_227、pending、error、pendingDot|
|网页|/claw-guide|[333](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L333)|待核|index-F6HTJKsT.js · _statusIcon_vgpnx_86、statusIcon、error、failed、_modalMaskVisible_egb9z_28、_modalSheetVisible_egb9z_46、_modalRadioSelected_egb9z_227|
|网页|/claw-usage-guide|[334](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L334)|待核|index-CQQ3HdSV.js · loading|
|网页|/claw-settings/heartbeat|[335](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L335)|待核|index-CsCcJ-O1.js · loading、status_msg、claw_settings_load_failed、claw_settings_save_success、claw_settings_save_failed、visibleHeight、claw_heartbeat_loading|
|网页|/claw-settings/profile|[336](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L336)|待核|index-DzEkT5sQ.js · _loading_1wkeq_57、loading、visibleHeight、claw_settings_save_success、status_msg、claw_settings_save_failed、claw_heartbeat_loading|
|网页|/claw-settings/proactive-msg|[337](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L337)|待核|index-CL465Mvm.js · Error、empty、throwExceptionOnParseError、anErrorOccuredWhenGeneratingTheExpressionD、error、errore、_loadingText_1076d_20|
|网页|/claw-create|[338](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L338)|待核|index-B_UvThV4.js · openclaw_pending、loading、disabled|
|网页|/claw-create-loading|[339](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L339)|待核|index-BeF-AY9J.js · _pending_3w9n3_126、_pendingDot_3w9n3_158、pending、pendingDot、openclaw_pending、Error、claw_create_submit_error|
|网页|/claw-online-season|[340](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L340)|待核|index-CneqDdCY.js · _myStatusMeta_8ab4t_672、myStatusMeta、status、failed、onLoginSuccess、onLoginFail、status_msg|
|网页|/playlet-studio/:playletId?|[341](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L341)|待核|index-Djn-7USP.js · _useButtonSelected_1dgr0_273、useButtonSelected、selectedUrls、onerror、selected、disabled、Error|
|网页|/long_article|[342](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L342)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/long_article/generate|[343](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L343)|待核|index-B3zYu6-K.js · generate_novel_fail_toast_view、_emptyText_1ehkq_16、_emptyBtn_1ehkq_24、_status_1ehkq_82、emptyText、emptyBtn、status|
|网页|/long_article/publish/:longArticleId|[344](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L344)|待核|index-BW2Ze6IP.js · long_article_show_tips_user、statusbar_height、publish_status、success、chat_content_detail_botton_post_success、fail、status_msg|
|网页|/long_article/list|[345](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L345)|待核|index-Ds-ssYQy.js · _emptyContainer_p0xwj_161、_emptyText_p0xwj_178、_emptyBtn_p0xwj_187、_loading_p0xwj_290、emptyContainer、emptyText、emptyBtn|
|网页|/long_article/detail/:detailId|[346](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L346)|待核|index-Cd2m6dZE.js · usePageVisible、onLoginSuccess、status_msg、visible、onOpenAppFail、pageVisible、moderation_status|
|网页|/long_article/list_all|[347](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L347)|待核|index-Ds-ssYQy.js · _emptyContainer_p0xwj_161、_emptyText_p0xwj_178、_emptyBtn_p0xwj_187、_loading_p0xwj_290、emptyContainer、emptyText、emptyBtn|
|网页|/playlet_space|[348](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L348)|待核|index-Cb14n5H6.js · loading、onError、list_unlocked、Error、Unlocked、unlocked、status_code|
|网页|/npc_video/feed_back_modal|[349](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L349)|待核|index-X9vfADZi.js · uniShowToast、_selected_gxxdx_47、selected、selectedReasons、disabled、loading、show_feedback_prompt|
|网页|/npc_video/same_create_modal|[350](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L350)|待核|index-CiLqTLtS.js · useStatusBarHeight、useUserAppearanceStatus、errorMessage、failure_reason、failed、error_message、Error|
|网页|/npc_video/same_create_modal/instruction|[351](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L351)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/npc_video/same_create_modal/user_instruction|[352](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L352)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/npc_video/same_create_modal/user_instruction/detail|[353](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L353)|待核|index-DBBSr5L1.js · loading、onError、_error_8hf2a_13、_retryBtn_8hf2a_22、error、retryBtn、historyLoading|
|网页|/npc_video/same_create_modal/instruction/history|[354](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L354)|待核|index-CNgut7mp.js · loading、loadingMore、success_counts、error、h5_instruction_message_fetch_history_failed、instruction_history_empty_view、status|
|网页|/npc_video/same_create_modal/user_instruction/history|[355](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L355)|待核|index-BcIbr2I3.js · _empty_wmbyf_16、empty、loading、loadingMore、success_counts、h5_instruction_user_instruction_history_loading、status|
|网页|/user_moment|[356](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L356)|待核|index-Do3yNZgZ.js · useStatusBarHeight、useUserAppearanceStatus、loading、_loading_d5f07_47、statusBarHeight、status、showError|
|网页|/chat-memory-generate|[357](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L357)|待核|index-ZJINIxQS.js · loading、onError、_optionCardDisabled_1fwk3_20、optionCardDisabled、Error、chat_memory_success_、chat_memory_fail_|
|网页|/npc_video_gallery|[358](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L358)|待核|index-BB7FDCvn.js · useStatusBarHeight、loading、_loading_n2j67_220、statusBarHeight、errorMessage、h5_npc_video_error_network、error|
|网页|/npc_video_create|[359](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L359)|待核|index-C43I1-MZ.js · useStatusBarHeight、useUserAppearanceStatus、selectedTemplate、selectedNpc、selectedTemplateId、loading、disabled|
|网页|/npc_video|[360](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L360)|待核|index-BXqP9XX6.js · empty_error、useStatusBarHeight、_creatorSafeBottomLocked_u3wh6_24、_creatorTopOverlayPending_u3wh6_142、creatorSafeBottomLocked、creatorTopOverlayPending、creatorMoreVisible|
|网页|/npc_video_feed|[361](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L361)|待核|index-BXqP9XX6.js · empty_error、useStatusBarHeight、_creatorSafeBottomLocked_u3wh6_24、_creatorTopOverlayPending_u3wh6_142、creatorSafeBottomLocked、creatorTopOverlayPending、creatorMoreVisible|
|网页|/livestudio/gen|[362](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L362)|待核|index-Fv5sNCVi.js · status、image__error、failed、loading、onError、disabled、pending|
|网页|/livestudio/moments|[363](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L363)|待核|index-fCRdMHyA.js · visible、disabled、onVisibleChanged、showSwitch、showProgress、onerror、loading|
|网页|/rank|[364](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L364)|待核|index-ti3KVTea.js · _visible_k4w8l_21、visible、defaultVisible、onVisibleChange|
|网页|/rank/supporters|[365](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L365)|待核|Supporters-DxgC90Un.js · 待核|
|网页|/tag/:tagID|[366](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L366)|待核|index-CbFeSeAT.js · empty、_emptyContainer_1iy5s_1、emptyContainer、statusbar_height、statusBarHeight、visible、_emptyCreateBtn_1l563_1|
|网页|/ugc_sign|[367](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L367)|待核|index-Bp7g8oWP.js · disabled、loading、visible、showClose、_disabled_1pz4v_100、_selected_1pz4v_100、_empty_1pz4v_113|
|网页|/discovery/ref_detail|[368](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L368)|待核|index-KXeoLZSM.js · empty_error、empty、selectedNpc、subscribedFeedbackVisible、onError、disabled、error|
|网页|/jsb_test|[369](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L369)|待核|index-BDv-slA0.js · 待核|
|网页|*|[370](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L370)|待核|index-DfPWAShA.js · Error、RouteNotFoundError、http_status、addError|
|网页|/feed-suggest|[371](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L371)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/feed-suggest/npc_video|[372](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L372)|待核|index-DEdhnvK8.js · useStatusBarHeight、useUserAppearanceStatus、Error、failed、error_code、success、loading|
|网页|/feed-suggest/npc_phone|[373](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L373)|待核|index-Br8e1h8T.js · show_more、onError、status_code、Error、status_msg、btn_status、update_success|
|网页|/feed-suggest/playlet|[374](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L374)|待核|index-Gp_O838C.js · Error、status_code、status_msg、failed、onError、h5_feed_playlet_open_failed|
|网页|/feed-suggest/my_corner|[375](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L375)|待核|index-tuJ3jrPD.js · statusBarHeight、isLoading、status、loading、onError、failed、statusbar_height|
|网页|/feed-suggest/social_moment|[376](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L376)|待核|index-DXJ2YSJX.js · locked_content、_npcBackdropLoading_180z2_29、_previewLoading_180z2_56、_pendingMomentCard_180z2_550、npcBackdropLoading、previewLoading、pendingMomentCard|
|网页|/feed-suggest/activity_page|[377](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L377)|待核|index-vufff9v2.js · _loading_belew_1、_loadingSpinner_belew_26、loading、loadingSpinner、status|
|网页|/feed-suggest/feed_card|[378](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L378)|待核|index-Gp_-EQN7.js · _loadingSpinner_vq4kh_220、loadingSpinner、isLoading、loading、onError、Error、status_code|
|网页|/goods|[379](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L379)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/goods/exchange|[380](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L380)|待核|index-BW993Ul8.js · disabled、status_msg、is_success、onLoginSuccess、visible|
|网页|/goods/list|[381](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L381)|待核|index-DT8ebaF1.js · status_msg|
|网页|/goods/detail/:goozyID|[382](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L382)|待核|index-BtidmTng.js · _disabled_1r793_167、disabled、status、status_msg、is_success、error、Error|
|网页|/live|[383](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L383)|待核|index-CncGph86.js · 待核|
|网页|/live/home|[384](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L384)|待核|index-lpiaaaIT.js · session_status、Error、listFailed、emptyLive、emptyLiveHint、loadingRooms、loading|
|网页|/live/play|[385](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L385)|待核|index-BfnOqB_B.js · Locked、Failed、status、Error、failure_reason、error_msg、status_msg|
|网页|/live/share|[386](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L386)|待核|index-Cl4RczIf.js · loading、onError、status、unlocked|
|网页|/magic/npc-send-images/purchase-confirm|[387](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L387)|待核|index-CMyxpSK_.js · statusCode、failed、success、fail、Error、showToast、_error_1g6fw_37|
|网页|/share|[388](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L388)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/share/chat|[389](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L389)|待核|index-XFl-c3g-.js · _loading_1wtql_1、loading、_loading、focusedRef、query_npc_status、_error_74q4o_9、error|
|网页|/share/image|[390](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L390)|待核|index-ByvyC4px.js · visible|
|网页|/share/material|[391](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L391)|待核|index-nMxjeO-g.js · _emptyMaterial_qbumn_1、emptyMaterial、_loading_1bwp3_220、_disabled_1bwp3_226、loading、disabled、handleOpenWxAppFail|
|网页|/share/memory/:memoryID|[392](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L392)|待核|index-BLWV-3mA.js · 待核|
|网页|/share/chat_history/:memoryID|[393](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L393)|待核|index-Bcs2ywq8.js · 待核|
|网页|/share/template|[394](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L394)|待核|index-Bp5VmFjj.js · _loading_1kjoz_203、loading、_loading、handleOpenXingyeAppFail、wav_status、Loading、onerror|
|网页|/share/video|[395](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L395)|待核|index-CnqOH7n3.js · showWeiXinTag、onOpenWxLaunchModalFail、onOpenWxLaunchModalSuccess、visible、user_create_center_video_moment_scene_view_share_open_failed、renderErrorMsg|
|网页|/share/post|[396](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L396)|待核|index-D9BbHbdL.js · _loadingWrapper_b4ghw_49、_videoError_b4ghw_87、loadingWrapper、videoError、onError、visible、showRight|
|网页|/share/voyage_pass/npc|[397](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L397)|待核|index-Cf2flrkj.js · usePageVisible、onSuccess、loading、visible、error、status、fullscreenerror|
|网页|/share/fm|[398](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L398)|待核|index-CC2n1mGD.js · usePageVisible、_disabled_1ktj8_9、disabled、loading、error、empty、onOpenAppFail|
|网页|/uni_video_share|[399](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L399)|待核|index-CoWLhUBI.js · onOpenAppFail、showWeiXinTag、onOpenWxLaunchModalFail、onOpenWxLaunchModalSuccess、visible|
|网页|/social_moment/feed|[400](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L400)|待核|index-CeFqaJ_y.js · usePageVisible、empty_error、empty、_txWorldEmpty_1jecw_146、_txWorldEmptyArt_1jecw_156、_txWorldEmptyGlow_1jecw_174、_txWorldEmptyEyebrow_1jecw_186|
|网页|/social_moment/detail|[401](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L401)|待核|index-CcFTcBvf.js · empty_error、statusbar_height、social_moment_unread_summary_fail、status_msg、statusBarHeight、showComment、onLoginSuccess|
|网页|/my_moment|[402](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L402)|待核|index-D8YFn2fa.js · empty_error、_loading_kfjsz_8、_empty_kfjsz_9、loading、empty、showComment、status_msg|
|网页|/exclusive_social_moment|[403](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L403)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/exclusive_social_moment/txworld-share-publish|[404](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L404)|待核|index-DDaKes2d.js · empty_error、onLoginFail、onPublishSuccess、visible|
|网页|/exclusive_social_moment/feed|[405](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L405)|待核|index-B_cWWFW6.js · empty_error、empty_placeholder、locked_content、usePageVisible、_error_1h70t_1、error、Error|
|网页|/exclusive_social_moment/detail|[406](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L406)|待核|index-B3kLwuiL.js · empty_error、statusbar_height、onLoginSuccess、showRight|
|网页|/exclusive_social_moment/publish|[407](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L407)|待核|index-CYGOZFHb.js · empty_placeholder、_loadingWrapper_1t5vt_181、_empty_1t5vt_195、_emptyIcon_1t5vt_203、_emptyTitle_1t5vt_210、_emptySubtitle_1t5vt_218、_confirmBtnDisabled_1t5vt_258|
|网页|/exclusive_social_moment/subscribed_feed|[408](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L408)|待核|index-BD8IYk49.js · empty_placeholder、usePageVisible、empty_error、Error、visible、visibleRef、loading|
|网页|/post|[409](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L409)|待核|index-Bx2UE1me.js · usePageVisible、empty_error、loading、onError、disabled、Agent_Comment_Section_Toast_Deletion_Successful、_errorPage_19m9m_40|
|网页|/post/publish|[410](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L410)|待核|index-DFPtjCsk.js · _status_1wnrg_16、_retry_1wnrg_26、status、retry、failed、onRetry、h5_npcvideo_operation_failed|
|网页|/emoji|[411](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L411)|待核|index-DHkQHryJ.js · failedIds、selected_emoji_ids、failures、status_code、status、fail_reason、h5_emoji_history_generate_fail|
|网页|/emoji/create|[412](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L412)|待核|index-C6ksrE11.js · _loading_iy201_61、_retry_iy201_68、loading、retry、h5_emoji_global_load_failed、h5_emoji_global_retry、checked|
|网页|/emoji/chat-manage|[413](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L413)|待核|index-CJNxIG0X.js · 待核|
|网页|/emoji/mine|[414](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L414)|待核|index-CJNxIG0X.js · 待核|
|网页|/emoji/history|[415](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L415)|待核|index-CjbBPsoR.js · _status_3dmc6_29、_taskStatus_3dmc6_63、_failed_3dmc6_68、status、taskStatus、failed、loading|
|网页|/emoji/select-npc|[416](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L416)|待核|index-CJNxIG0X.js · 待核|
|网页|/emoji/user-home|[417](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L417)|待核|index-xUbuiaXR.js · _status_1nwpc_115、status、onLoginSuccess、visible、loading、onError、selected|
|网页|/ai-generation-notice|[418](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L418)|待核|index-BOjMcrVM.js · 待核|
|网页|/static|[419](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L419)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/static/personal_info_collection|[420](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L420)|待核|index-7bGmOvVf.js · 待核|
|网页|/static/tripartite_sharing_list|[421](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L421)|待核|index-CHpf99IW.js · 待核|
|网页|/static/ai_generation_notice|[422](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L422)|待核|index-BOjMcrVM.js · 待核|
|网页|/static/service|[423](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L423)|待核|index-3cmJlJRY.js · 待核|
|网页|/static/privacy_adr|[424](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L424)|待核|Android-DXUUv5M6.js · 待核|
|网页|/static/privacy_ios|[425](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L425)|待核|Ios-DMC9j0j6.js · 待核|
|网页|/static/privacy|[426](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L426)|待核|index-LLusv4Lv.js · 待核|
|网页|/static/card_service|[427](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L427)|待核|index-bkorI2iy.js · 待核|
|网页|/static/value_added_service|[428](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L428)|待核|index-BF8h8jW0.js · 待核|
|网页|/static/appeal|[429](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L429)|待核|index-BBqN9YAr.js · 待核|
|网页|/static/image|[430](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L430)|待核|index-HNLYum-3.js · show_create_btn|
|网页|/static/faq|[431](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L431)|待核|index-DYNOc03t.js · 待核|
|网页|/static/story_guide|[432](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L432)|待核|index-CBjHzDyb.js · 待核|
|网页|/static/creator_guide|[433](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L433)|待核|index-C3ZDU7jV.js · selected、checked、uploading、_h5StatusBar_55e4j_14、h5StatusBar|
|网页|/static/moment_guide|[434](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L434)|待核|index-xDIrGpmW.js · loading|
|网页|/static/social_moment_guide|[435](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L435)|待核|index-D3R-nqcE.js · 待核|
|网页|/static/about|[436](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L436)|待核|index-BlUrrpcc.js · Error、disabled、TypeError、ReferenceError、success、error、failed|
|网页|/static/registration|[437](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L437)|待核|index-BS9srEI6.js · 待核|
|网页|/static/vip_contract|[438](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L438)|待核|index-DzPrdFng.js · 待核|
|网页|/static/originality_statement/:npcID|[439](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L439)|待核|index-nx6XV9vf.js · _disabled_1cme5_53、_checked_1cme5_53、disabled、checked、loading、onSuccess、visible|
|网页|/static/minor_info_protection_rule|[440](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L440)|待核|index-DaySWn3D.js · 待核|
|网页|/term/community_covenant|[441](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L441)|待核|index-uJzUZX-A.js · 待核|
|网页|/feedback_help|[442](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L442)|待核|index-DR812sux.js · loading|
|网页|/feedback_help/question/:questionID|[443](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L443)|待核|Question-CWYS1EUW.js · loading|
|网页|/feedback_help/category/:categoryID|[444](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L444)|待核|Category-CtzUc16Y.js · loading|
|网页|/feedback|[445](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L445)|待核|index-DXcbLsn8.js · _checked_lc9fu_57、checked、status_msg、Error、showProcess|
|网页|/tx-agent/hybrid-memory/home|[446](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L446)|待核|TXAgentHybridMemoryHome-BOTQuAiP.js · loading、onError、selected、locked、status、memory_landing_locked、Locked|
|网页|/tx-agent/hybrid-memory/characters|[447](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L447)|待核|TXAgentHybridMemoryCharacters-D5RaDR30.js · _empty_1b4eq_374、_retry_1b4eq_414、empty、retry、status、memory_picker_loading、Loading|
|网页|/tx-agent/hybrid-memory|[448](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L448)|待核|TXAgentHybridMemory-BX5KYl6E.js · 待核|
|网页|/tx-agent/guide|[449](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L449)|待核|index-DL1h59Ql.js · visibleHeight、error、failed、onLoginSuccess|
|网页|/tx-agent/profile-preview|[450](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L450)|待核|index-BWtXcQQw.js · _loading_1gog5_71、loading、Loading|
|网页|/tx-agent/explore|[451](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L451)|待核|index-DHpcSxzF.js · 待核|
|网页|/tx-agent/history|[452](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L452)|待核|index-Bj3W4nad.js · _emptyState_11h05_238、_emptyIcon_11h05_247、_emptyText_11h05_262、_emptyCta_11h05_269、_loadingMore_11h05_287、emptyState、emptyIcon|
|网页|/tx-agent/messages|[453](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L453)|待核|index-CRedWAy7.js · usePageVisible、_emptySection_esf5m_16、emptySection、empty、error、failed、pageVisible|
|网页|/tx-agent/usage-guide|[454](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L454)|待核|index-COtKBqLt.js · 待核|
|网页|/tx-agent/island-preview|[455](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L455)|待核|index-NaN_BUw1.js · unlocked_at_ms|
|网页|/tx-agent/drama|[456](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L456)|待核|DramaOptionsPreview-Ck6-8b1f.js · usePageVisible、keepEmpty、disabled、getFieldError、getFieldsError、error、empty|
|网页|/tx-agent/drama/create|[457](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L457)|待核|DramaCreatePage-DwfNKyDQ.js · _errorTip_camee_652、errorTip、isInsufficientBalanceError、onError、error、success、status|
|网页|/tx-agent/search|[458](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L458)|待核|index-D3cYoyCp.js · _voiceWaveLoading_1y8e9_595、_emptyState_1y8e9_656、_emptyIcon_1y8e9_665、_emptyText_1y8e9_682、_loadingState_1y8e9_689、_loadingMore_1y8e9_696、voiceWaveLoading|
|网页|/tx-agent/feed|[459](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L459)|待核|index-DC77bGok.js · usePageVisible|
|网页|/tx-agent|[460](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L460)|待核|index-aXN6G5NP.js · usePageVisible、Error、error、generatedError、loading、isLocked、onerror|
|网页|/txworld/summary|[461](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L461)|待核|index-CRMaRs-E.js · failed、_failed_mrkrt_97、_empty_mrkrt_331、_retry_mrkrt_369、empty、retry、loading|
|网页|/txworld/introduction|[462](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L462)|待核|index-BzA5wOib.js · loading|
|网页|/record/card|[463](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L463)|待核|index-k6F7Kp99.js · empty_error、loading、error、onError、status_msg、empty|
|网页|/weekly_report|[464](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L464)|待核|index-DxUHc_Yq.js · status_msg、disabled、npc_show_chat_page_ucnt、loading、error、Error、onOpenAppFail|
|网页|/theme/preview|[465](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L465)|待核|index-B93g1-U3.js · white_loading、loading、status_msg、errorText、theme_preview_h5_page_error_title、theme_preview_h5_page_error_btn_text、visible|
|网页|/series/epilogue/:seriesId|[466](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L466)|待核|index-y-mEYv6X.js · loading、error、Error、onError、status_msg、errorText、series_epilogue_h5_error_content|
|网页|/level|[467](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L467)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/level/doc/:docType|[468](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L468)|待核|index-DM37NfVT.js · status_msg、visible|
|网页|/spend_level/rule|[469](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L469)|待核|index-TK15_8Zp.js · selected、showBenefits|
|网页|/star_rank|[470](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L470)|待核|index-Cbe7Vqlf.js · _retryBtn_1qr3q_244、retryBtn、onLoginSuccess、series_epilogue_h5_error_btn_text、visible、showRight、h5_memory_loading|
|网页|/achievement|[471](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L471)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/achievement/npc|[472](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L472)|待核|index-bmSC38MC.js · visible、h5_memory_loading、ranking_npc_pfp_unlocked|
|网页|/achievement/user|[473](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L473)|待核|index-i2KqvAVF.js · unlocked、retryBtn、series_epilogue_h5_error_btn_text、visible、h5_memory_loading、ranking_npc_pfp_unlocked、errorText|
|网页|/user|[474](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L474)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/user/vip_benefit|[475](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L475)|待核|index-XGJ4cFx-.js · usePageVisible、_unclockedTitle_1vc6x_52、_disabled_1vc6x_480、unclockedTitle、disabled、btn_status、mbr_page_claim_successful_check_wallet|
|网页|/user/change_phone|[476](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L476)|待核|index-D29S7Brr.js · onerror、Error、errorcode、errorCode、errormsg、errorMessage、loading|
|网页|/user/find_phone|[477](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L477)|待核|index-XFlfDdXU.js · 待核|
|网页|/user/appeal_form|[478](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L478)|待核|index-CeE_h0Eu.js · _successIcon_14p8i_10、_successTitle_14p8i_15、_successDesc_14p8i_22、successIcon、successTitle、successDesc、appeal_form_submit_success|
|网页|/extract_card|[479](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L479)|待核|index-DhwSd_lH.js · card_status、loading、_loadingWrap_1won2_106、_emptySection_1won2_111、loadingWrap、emptySection、visible|
|网页|/dressup|[480](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L480)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/dressup/outfit|[481](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L481)|待核|index-WqKqoqFG.js · empty_error、uniShowToast、usePageVisible、useStatusBarHeight、TypeError、error、Error|
|网页|/dressup/breakdown|[482](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L482)|待核|index-C-r_Bv06.js · usePageVisible、visible、Success、_itemCardSelected_1n6s2_31、itemCardSelected、selected、status|
|网页|/user/backpack|[483](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L483)|待核|index-DH4-ceSd.js · useStatusBarHeight、subscribe_status、block_status、status_code、Error、status_msg、activity_status|
|网页|/voyage_pass|[484](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L484)|待核|index-Bz0e9Rd_.js · 待核|
|网页|/voyage_pass/author_manage|[485](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L485)|待核|index-DsktOrsk.js · usePageVisible、visible、planInfoLoading、authorManageInfoLoading、matchLaunchConditionNpcListLoading、launchPlanNpcListLoading、loading|
|网页|/voyage_pass/author_appeal|[486](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L486)|待核|index-Cq6PrwXx.js · status_msg、npc_subscription_manage_page_error_revoke_detail_page_top_title、npc_subscription_manage_page_error_revoke_detail_page_title、npc_subscription_manage_page_error_|
|网页|/voyage_pass/benefit_setting|[487](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L487)|待核|index-D4CQZJWY.js · usePageVisible、_disabled_1bj0s_16、disabled、pageVisible、loading、visible、showRight|
|网页|/voyage_pass/benefit_setting/edit|[488](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L488)|待核|index-CxRRtLRM.js · loading、onSuccess、npc_subscription_manage_default_setting_item_page_exit_popup_error_toast_save_success、status_code、npc_subscription_manage_default_setting_item_page_exit|
|网页|/voyage_pass/npc_manage|[489](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L489)|待核|index-C5yz5TXN.js · usePageVisible、statusbar_height、pageVisible、loading|
|网页|/voyage_pass/benefit_desc|[490](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L490)|待核|index-BNcZ9Z7A.js · visible|
|网页|/voyage_pass/plan|[491](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L491)|待核|index-ftCCBTur.js · leave_retention_has_shown、error、is_success、npc_subscription_manage_page_tab_unconfirmed_card_unopened_success_toast、visible、loading|
|网页|/voyage_pass/rank|[492](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L492)|待核|index-Cv8Q8f2B.js · _retryBtn_2fh2r_270、retryBtn、voyage_pass_status、onLoginSuccess、series_epilogue_h5_error_btn_text、visible、showRight|
|入口|com.weaver.app.business.router.impl.RouterTransferActivity|[498](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L498)|命中|未直连，查容器或子页|
|入口|com.alipay.sdk.app.AlipayResultActivity|[499](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L499)|命中|未直连，查容器或子页|
|入口|com.weaver.app.ui.LaunchActivity|[500](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L500)|命中|未直连，查容器或子页|
|入口|com.weaver.app.MainSplashActivity|[501](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L501)|命中|main_splash_activity|
|入口|com.sensorsdata.analytics.android.sdk.dialog.SchemeActivity|[502](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L502)|命中|未直连，查容器或子页|
|入口|com.xingye.service_xingye.push.PushMfrMessageActivity|[503](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L503)|命中|未直连，查容器或子页|
|入口|com.tencent.tauth.AuthActivity|[504](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L504)|命中|未直连，查容器或子页|
|入口|com.tencent.connect.common.AssistActivity|[505](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L505)|命中|未直连，查容器或子页|
|入口|com.xingye.app.wxapi.WXEntryActivity|[506](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L506)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.txworld.TxWorldGroupMembersActivity|[507](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L507)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.txworld.TxWorldGroupChatActivity|[508](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L508)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.txworld.TxWorldResidentDetailActivity|[509](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L509)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.MarkdownActivity|[510](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L510)|命中|chat_markdown_activity|
|入口|com.weaver.app.business.chat.impl.ui.chat_v2.settings.FullChatSettingsActivity|[511](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L511)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.model_switch.guide.ChatModelSwitchGuideActivity|[512](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L512)|命中|chat_model_switch_guide|
|入口|com.weaver.app.business.chat.impl.benefit.ChatBenefitDetailActivity|[513](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L513)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.search.square.ContactSearchActivity|[514](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L514)|命中|contact_search_activity|
|入口|com.weaver.app.business.chat.impl.ui.search.detail.ContactSearchDetailActivity|[515](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L515)|命中|contact_search_detail_activity|
|入口|com.weaver.app.business.chat.impl.chatslot.create.ChatSlotCreateActivity|[516](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L516)|命中|chat_slot_create_activity|
|入口|com.weaver.app.business.chat.impl.chatslot.detail.ChatSlotDetailActivity|[517](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L517)|命中|chat_slot_detail_activity|
|入口|com.weaver.app.business.chat.impl.chatslot.list.ChatSlotListActivity|[518](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L518)|命中|chat_slot_list_activity|
|入口|com.weaver.app.business.chat.impl.ui.story.page.novel.ChatNovelDetailActivity|[519](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L519)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.groupchat.page.ChatGroupNpcListActivity|[520](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L520)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.ChatActivity|[521](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L521)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.story.page.ChatStoryActivity|[522](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L522)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.groupchat.page.ChatGroupActivity|[523](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L523)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.detail.follow.NpcFollowActivity|[524](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L524)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.multi_select.pick.ChatMultiSelectActivity|[525](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L525)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.detail.follow.NpcFollowedByUserActivity|[526](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L526)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.story.page.StoryAchievedListActivity|[527](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L527)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.voicecall.ui.VoicePhoneCallActivity|[528](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L528)|命中|chat_voice_phone_call_activity|
|入口|com.weaver.app.business.chat.impl.ui.contacts.list.ui.ChatContactPopupActivity|[529](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L529)|命中|chat_contact_popup_activity、chat_contact_popup_item|
|入口|com.weaver.app.business.chat.impl.ui.groupchat.page.detail.ChatGroupDetailActivity|[530](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L530)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.story.page.detail.ChatStoryDetailActivity|[531](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L531)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.memory.detail.ChatMemoryDetailActivity|[532](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L532)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.pattern.PatternListActivity|[533](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L533)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.chat_preview.ui.ChatPreviewContainerActivity|[534](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L534)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.background.ChatBackgroundSettingPreviewActivity|[535](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L535)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.ui.background.ChatBackGroundSettingActivity|[536](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L536)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.chat.impl.user_master.UserMasterAvatarManageActivity|[537](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L537)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.web.impl.ui.WebActivity|[538](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L538)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.web.impl.ui.TencentVerifyActivity|[539](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L539)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.feed.impl.highlight.HighlightFeedActivity|[540](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L540)|命中|feed_highlight_activity|
|入口|com.weaver.app.business.feed.impl.ui.InnerFeedActivity|[541](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L541)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.feed.impl.ui.InnerFeedV2Activity|[542](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L542)|命中|未直连，查容器或子页|
|入口|com.facebook.react.devsupport.DevSettingsActivity|[543](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L543)|命中|未直连，查容器或子页|
|入口|com.weaver.app.react_weaver.impl.ui.MegaReactActivity|[544](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L544)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.user.impl.ui.blocklist.UserBlocklistActivity|[545](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L545)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.user.impl.ui.personal.UserPersonalActivity|[546](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L546)|命中|user_personal_layout、user_tag_flow_layout|
|入口|com.weaver.app.business.user.impl.ui.personal.UserMyPersonalActivity|[547](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L547)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.user.impl.ui.notebook.UserNoteBookCenterActivity|[548](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L548)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.user.impl.ui.notebook.create.UserNoteBookCreateActivity|[549](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L549)|命中|user_notebook_create_page|
|入口|com.weaver.app.business.user.impl.ui.subscribe.UserSubscribeListActivity|[550](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L550)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.user.impl.ui.profile.edit.UserProfileModifyActivity|[551](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L551)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.user.impl.ui.profile.edit.childitem.UserProfileModifyItemActivity|[552](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L552)|命中|user_profile_modify_item_activity|
|入口|com.weaver.app.business.user.impl.ui.profile.edit.school.activity.UserSchoolSearchActivity|[553](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L553)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.user.impl.ui.BannedActivity|[554](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L554)|命中|user_device_banned_layout|
|入口|com.weaver.app.business.user.impl.ui.npc.NpcSelectActivity|[555](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L555)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.video.page.VideoCreateHistoryActivity|[556](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L556)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.moment.NativeMomentActivity|[557](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L557)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.moment.NativeMomentImageCreateActivity|[558](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L558)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.figure.edit.UgcImageCropActivity|[559](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L559)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.template.UgcChatTemplateActivity|[560](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L560)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.figure.edit.UgcEditAvatarActivity|[561](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L561)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.tag.UgcTagPickActivity|[562](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L562)|命中|ugc_tag_pick_activity_lyt|
|入口|com.weaver.app.business.ugc.impl.ui.authorcard.upload.AuthorCardUploadActivity|[563](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L563)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.authorcard.figure.AuthorCardFigureActivity|[564](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L564)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.characters.tag.UgcTagInputActivity|[565](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L565)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.lora.create.prompt.UgcLoraCreatePromptActivity|[566](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L566)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.series.UgcSeriesCreateActivity|[567](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L567)|命中|ugc_series_create_card_item、ugc_series_create_page|
|入口|com.weaver.app.business.ugc.impl.ui.groupchat.page.UgcGroupChatCreateActivity|[568](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L568)|命中|ugc_group_chat_create_page|
|入口|com.weaver.app.business.ugc.impl.ui.groupchat.page.UgcAddRelationshipActivity|[569](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L569)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.draft.UgcDraftBoxActivity|[570](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L570)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.translate.UgcTranslateModeEditActivity|[571](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L571)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.create.entrance.other.UgcCreationNpcSelectActivity|[572](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L572)|命中|ugc_creation_npc_select_activity|
|入口|com.weaver.app.business.ugc.impl.ui.pick.UgcPickConsortActivity|[573](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L573)|命中|ugc_pick_consort_activity|
|入口|com.weaver.app.business.ugc.impl.ui.voice_synthesis.ui.voice_material.UgcVoiceSynthesisActivity|[574](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L574)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ugcV2.page.UgcFigureContainerActivity|[575](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L575)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ugcV2.page.UgcChatTemplateActivityV2|[576](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L576)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ugcV2.page.UgcTagInputActivityV2|[577](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L577)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.share.preview.SharePreviewActivity|[578](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L578)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.share.preview.PreviewSharePosterActivity|[579](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L579)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ugc_v3.ui.NativeUgcComposeActivity|[580](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L580)|命中|ugc_activity_native_compose|
|入口|com.weaver.app.business.ugc.impl.ugc_template.ui.TemplateCenterActivity|[581](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L581)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ugc_template.ui.TemplateGenerateActivity|[582](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L582)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ugc_template.ui.TemplateDetailActivity|[583](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L583)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ugc_v3.ui.bgm.NativeUgcBgmActivity|[584](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L584)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.video.page.UgcCreateVideoActivity|[585](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L585)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.dynamic_card.UgcAuthorCardPlotActivity|[586](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L586)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ugc.impl.ui.video.page.CardLiveVideoHistoryActivity|[587](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L587)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.card.impl.ui.gather.CardGatherActivity|[588](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L588)|命中|card_neo_pool_tab_item|
|入口|com.weaver.app.business.card.impl.ui.gather.CardCollectionStandaloneActivity|[589](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L589)|命中|card_collection_standalone_activity|
|入口|com.weaver.app.business.card.impl.card_theme.ui.CardThemeActivity|[590](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L590)|命中|card_activity_theme|
|入口|com.weaver.app.business.card.impl.ui.store.CardStoreActivity|[591](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L591)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.card.impl.ui.store.open.chat.CardOpenActivity|[592](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L592)|命中|card_open_activity|
|入口|com.weaver.app.business.card.impl.ui.store.open.direct.ui.CardDrawActivity|[593](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L593)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.card.impl.ui.store.owner.CardOwnerListActivity|[594](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L594)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.card.impl.ui.notebook.BookSourceSelectActivity|[595](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L595)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.card.impl.card_detail.ui.CardDetailActivity|[596](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L596)|命中|card_detail_activity|
|入口|com.weaver.app.business.card.impl.card_detail.ui.CardInfoModifyActivity|[597](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L597)|命中|card_detail_activity_info_modify|
|入口|com.weaver.app.business.card.impl.card_manage.ui.CardManageActivity|[598](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L598)|命中|card_manage_activity|
|入口|com.weaver.app.business.card.impl.ui.gather.fragment.CardDrawGuideFragment|[599](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L599)|命中|card_draw_guide_fragment|
|入口|com.weaver.app.business.card.impl.card_theme.ui.CardThemeCustomActivity|[600](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L600)|命中|card_theme_activity_custom|
|入口|com.weaver.app.business.vip.impl.ui.detail.vip.VipDetailActivity|[601](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L601)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.vip.impl.ui.detail.vip.VipDebugActivity|[602](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L602)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.vip.impl.billing.WalletActivity|[603](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L603)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.vip.impl.billing.WithDrawActivity|[604](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L604)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.vip.impl.billing.TransactionRecordActivity|[605](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L605)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.vip.impl.billing.GemInvalidRecordActivity|[606](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L606)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.vip.impl.ui.detail.vip3.VipDetailPrivilegeActivity|[607](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L607)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.vip.impl.ui.detail.vip3.VipDetailActivityV3|[608](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L608)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.post.tag.PostCreateTagGuideActivity|[609](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L609)|命中|post_create_tag_guide_activity_lyt|
|入口|com.weaver.app.business.npc.impl.personality.NpcPersonalityManagementActivity|[610](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L610)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.personality.consumer.NpcPersonalityConsumerActivity|[611](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L611)|命中|npc_personality_consumer_activity|
|入口|com.weaver.app.business.npc.impl.moment.NpcDetailMomentPlayerActivity|[612](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L612)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.moment.NpcDetailMomentInfoActivity|[613](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L613)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.search.ui.SearchActivity|[614](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L614)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.comment.ui.NpcCommentActivity|[615](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L615)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.post.create.PostCreateActivity|[616](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L616)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.post.create.npc.PostRelateNpcActivity|[617](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L617)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.post.detail.PostDetailActivity|[618](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L618)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.memories.ui.NpcMemoriesEventBookActivity|[619](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L619)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.memories.ui.NpcMemoriesEventBondsActivity|[620](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L620)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.memories.style.detail.StyleTemplateDetailActivity|[621](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L621)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.memories.style.create.StyleTemplateCreateActivity|[622](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L622)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.memories.style.modify.NpcMemoStyleModActivity|[623](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L623)|命中|common_operation_view、npc_memories_style_modify_activity|
|入口|com.weaver.app.business.npc.impl.memories.style.template.NpcMemoStyleTemplateActivity|[624](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L624)|命中|common_operation_view、common_tab_bar_page_layout|
|入口|com.weaver.app.business.npc.impl.bond.ui.NpcBondCardSelectActivity|[625](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L625)|命中|npc_bond_activity_card_select|
|入口|com.weaver.app.business.npc.impl.detail.NpcDetailPageActivity|[626](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L626)|命中|npc_detail_bubble_tab_view、npc_detail_entrance、npc_detail_page_activity、npc_title_count_text_view|
|入口|com.weaver.app.business.npc.impl.detail.secondpage.NpcDetailAvatarSelectFragment|[627](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L627)|命中|npc_detail_avatar_select_fragment|
|入口|com.weaver.app.business.npc.impl.memories.ui.NpcMemoriesContainerActivity|[628](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L628)|命中|npc_memories_container_activity|
|入口|com.weaver.app.business.npc.impl.follow.NpcFollowedByUserActivity|[629](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L629)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.post.publish.UserPostActivity|[630](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L630)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.fm.ui.player.FMPlayerActivity|[631](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L631)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.fm.ui.fav.UserFavFMActivity|[632](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L632)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.fm.ui.feed.FMFeedActivity|[633](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L633)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.voyage.producer_active.ui.VoyageActiveActivity|[634](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L634)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.npc.impl.voyage.detail.ui.VoyageDetailActivity|[635](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L635)|命中|npc_voyage_detail_activity、npc_voyage_detail_tab_item|
|入口|com.weaver.app.business.setting.impl.ui.teenager.persona.PersonaVerificationActivity|[636](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L636)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.setting.impl.ui.SettingActivity|[637](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L637)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.setting.impl.ui.permission.SystemPermissionActivity|[638](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L638)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.setting.impl.ui.guardian.GuardianControlActivity|[639](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L639)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.setting.impl.ui.teenager.open.TeenagerOpenActivity|[640](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L640)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.setting.impl.ui.teenager.close.TeenagerCloseActivity|[641](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L641)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.setting.impl.ui.teenager.pwd.TeenagerFindPwdActivity|[642](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L642)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.setting.impl.ui.teenager.RealNameAuthenticationActivity|[643](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L643)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.setting.impl.ui.creator.UserCreatorActivity|[644](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L644)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.setting.impl.ui.personality.UserCreatorPersonalityActivity|[645](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L645)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.ad.impl.debug.AdDebugPanelActivity|[646](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L646)|命中|ad_activity_debug_panel|
|入口|com.weaver.app.business.ad.impl.debug.AdDebugComposeActivity|[647](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L647)|命中|ad_debug_compose、ad_debug_compose_item|
|入口|com.weaver.app.business.level.impl.detail.ui.LevelDetailActivity|[648](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L648)|命中|level_detail_activity|
|入口|com.weaver.app.business.market.impl.page.MarketCenterActivity|[649](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L649)|命中|未直连，查容器或子页|
|入口|com.xingye.app.wxapi.WXPayEntryActivity|[650](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L650)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.login.impl.ui.TelephoneLoginActivity|[651](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L651)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.login.impl.ui.NoPhoneNumFacadeActivity|[652](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L652)|命中|login_no_phone_num_facade|
|入口|com.weaver.app.business.login.impl.ui.UnregisterConfirmActivity|[653](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L653)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.login.impl.ui.UnregisterGiveUpActivity|[654](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L654)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.slidebar.impl.slidebar.ui.ChatPromptContainerActivity|[655](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L655)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.slidebar.impl.slidebar.ui.ChatPromptComposeActivity|[656](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L656)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.slidebar.impl.master.ui.UserRoleSettingActivity|[657](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L657)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.notice.impl.ui.comment.NoticeCommentActivity|[658](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L658)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.notice.impl.ui.creator.NoticeLinkAndFollowNoticeActivity|[659](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L659)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.notice.impl.ui.NoticeActivity|[660](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L660)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.notice.impl.ui.follow.NoticeFollowActivity|[661](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L661)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.notice.impl.ui.like.NoticeLikeActivity|[662](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L662)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.notice.impl.ui.transaction.NoticeTransactionActivity|[663](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L663)|命中|未直连，查容器或子页|
|入口|com.weaver.app.business.notice.impl.ui.subscribe.NoticeSubScribeActivity|[664](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L664)|命中|未直连，查容器或子页|
|入口|com.weaver.app.util.ui.input.CommonInputActivity|[665](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L665)|命中|未直连，查容器或子页|
|入口|com.esafirm.imagepicker.features.ImagePickerActivity|[666](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L666)|命中|未直连，查容器或子页|
|入口|com.weaver.app.util.block.RegionBlockActivity|[667](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L667)|命中|common_block_activity|
|入口|com.weaver.app.util.download.ui.InstallApkActivity|[668](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L668)|命中|未直连，查容器或子页|
|入口|com.weaver.app.util.ui.preview.PreviewVideoActivity|[669](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L669)|命中|未直连，查容器或子页|
|入口|com.weaver.app.util.privacy.PrivacySettingHintActivity|[670](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L670)|命中|common_privacy_hint_activity_layout|
|入口|com.minimax.mmsocial.core.share.ui.ShareProxyActivity|[671](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L671)|命中|未直连，查容器或子页|
|入口|net.mikaelzero.mojito.ui.ImageMojitoActivity|[672](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L672)|命中|未直连，查容器或子页|
|入口|com.google.android.tv.ads.controls.FallbackImageActivity|[673](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L673)|命中|未直连，查容器或子页|
|入口|com.google.android.gms.common.api.GoogleApiActivity|[674](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L674)|命中|未直连，查容器或子页|
|入口|com.sina.weibo.sdk.web.WebActivity|[675](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L675)|命中|未直连，查容器或子页|
|入口|com.sina.weibo.sdk.share.ShareTransActivity|[676](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L676)|命中|未直连，查容器或子页|
|入口|com.anythink.core.activity.AnyThinkGdprAuthActivity|[677](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L677)|命中|未直连，查容器或子页|
|入口|com.anythink.core.common.inner.ui.ATLandscapeActivity|[678](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L678)|命中|未直连，查容器或子页|
|入口|com.anythink.core.common.inner.ui.ATPortraitActivity|[679](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L679)|命中|未直连，查容器或子页|
|入口|com.anythink.core.common.inner.ui.ATLandscapeTranslucentActivity|[680](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L680)|命中|未直连，查容器或子页|
|入口|com.anythink.core.common.inner.ui.ATPortraitTranslucentActivity|[681](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L681)|命中|未直连，查容器或子页|
|入口|com.anythink.core.common.inner.ui.activity.ATMixSplashActivity|[682](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L682)|命中|未直连，查容器或子页|
|入口|com.anythink.core.basead.ui.web.WebLandPageActivity|[683](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L683)|命中|未直连，查容器或子页|
|入口|com.ss.android.downloadlib.activity.TTDelegateActivity|[684](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L684)|命中|未直连，查容器或子页|
|入口|com.byazt.ox.JumpKllkActivity|[685](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L685)|命中|未直连，查容器或子页|
|入口|com.ss.android.socialbase.appdownloader.view.DownloadHandleNotificationActivity|[686](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L686)|命中|未直连，查容器或子页|
|入口|com.ss.android.socialbase.appdownloader.view.DownloadTaskDeleteActivity|[687](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L687)|命中|未直连，查容器或子页|
|入口|com.byazt.v.JumpUnknownSourceActivity|[688](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L688)|命中|未直连，查容器或子页|
|入口|com.bytedance.sdk.openadsdk.core.activity.base.TTNativePageActivity|[689](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L689)|命中|未直连，查容器或子页|
|入口|com.bytedance.sdk.openadsdk.core.activity.base.TTWebPageActivity|[690](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L690)|命中|未直连，查容器或子页|
|入口|com.bytedance.sdk.openadsdk.core.activity.base.TTSevenScreenWebPageActivity|[691](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L691)|命中|未直连，查容器或子页|
|入口|com.bytedance.sdk.openadsdk.core.activity.base.TTVideoWebPageActivity|[692](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L692)|命中|未直连，查容器或子页|
|入口|com.bytedance.sdk.openadsdk.core.activity.base.TTVideoScrollWebPageActivity|[693](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L693)|命中|未直连，查容器或子页|
|入口|com.bytedance.sdk.openadsdk.core.activity.base.TTDelegateActivity|[694](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L694)|命中|未直连，查容器或子页|
|入口|com.bytedance.sdk.openadsdk.core.component.reward.activity.TTRewardVideoActivity|[695](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L695)|命中|未直连，查容器或子页|
|入口|com.bytedance.sdk.openadsdk.core.component.reward.activity.TTFullScreenVideoActivity|[696](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L696)|命中|未直连，查容器或子页|
|入口|com.bytedance.sdk.openadsdk.core.component.reward.activity.TTRewardVideoLandscapeActivity|[697](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L697)|命中|未直连，查容器或子页|
|入口|com.bytedance.sdk.openadsdk.core.component.reward.activity.TTFullScreenVideoLandscapeActivity|[698](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L698)|命中|未直连，查容器或子页|
|入口|com.byazt.rp.Stub_Standard_Activity|[699](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L699)|命中|未直连，查容器或子页|
|入口|com.byazt.rp.Stub_Standard_Portrait_Activity|[700](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L700)|命中|未直连，查容器或子页|
|入口|com.byazt.rp.Stub_Standard_Activity_T|[701](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L701)|命中|未直连，查容器或子页|
|入口|com.byazt.rp.Stub_Standard_Landscape_Activity|[702](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L702)|命中|未直连，查容器或子页|
|入口|com.byazt.rp.Stub_Activity|[703](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L703)|命中|未直连，查容器或子页|
|入口|com.byazt.rp.Stub_SingleTask_Activity_T|[704](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L704)|命中|未直连，查容器或子页|
|入口|com.byazt.rp.Stub_SingleTask_Activity|[705](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L705)|命中|未直连，查容器或子页|
|入口|com.byazt.cw.ApiDownloadHandleNotificationActivity|[706](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L706)|命中|未直连，查容器或子页|
|入口|com.bytedance.android.openliveplugin.stub.activity.DouyinAuthorizeActivityProxy|[707](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L707)|命中|未直连，查容器或子页|
|入口|com.bytedance.android.openliveplugin.stub.activity.DouyinAuthorizeActivityLiveProcessProxy|[708](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L708)|命中|未直连，查容器或子页|
|入口|com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait|[709](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L709)|命中|未直连，查容器或子页|
|入口|com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait2|[710](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L710)|命中|未直连，查容器或子页|
|入口|com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait3|[711](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L711)|命中|未直连，查容器或子页|
|入口|com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait4|[712](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L712)|命中|未直连，查容器或子页|
|入口|com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait5|[713](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L713)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_singleTask4|[714](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L714)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_singleTop3|[715](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L715)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_singleTop2|[716](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L716)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_singleTop5|[717](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L717)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_singleTop4|[718](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L718)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_standard|[719](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L719)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_singleTop1|[720](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L720)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_singleTask1|[721](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L721)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_singleTop6|[722](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L722)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_singleTask2|[723](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L723)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_singleTask3|[724](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L724)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_singleTask1|[725](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L725)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_singleTask2|[726](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L726)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_singleTask3|[727](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L727)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_singleTask4|[728](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L728)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_standard|[729](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L729)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_singleTop1|[730](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L730)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_singleTop2|[731](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L731)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_singleInstance1|[732](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L732)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_singleTop5|[733](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L733)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_singleTop6|[734](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L734)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_singleTop3|[735](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L735)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_main_singleTop4|[736](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L736)|命中|未直连，查容器或子页|
|入口|com.byted.live.lite.Activity_bytelive_singleInstance1|[737](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L737)|命中|未直连，查容器或子页|
|入口|com.bytedance.msdk.api.activity.TTDelegateActivity|[738](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L738)|命中|未直连，查容器或子页|
|入口|com.bytedance.msdk.api.activity.TTTransparentActivity|[739](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L739)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.AdWebViewActivity|[740](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L740)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.KsFullScreenVideoActivity|[741](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L741)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.KsFullScreenLandScapeVideoActivity|[742](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L742)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.KsRewardVideoActivity|[743](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L743)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.KSRewardLandScapeVideoActivity|[744](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L744)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.FeedDownloadActivity|[745](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L745)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$KsTrendsActivity|[746](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L746)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$ProfileHomeActivity|[747](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L747)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$ProfileVideoDetailActivity|[748](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L748)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$TubeProfileActivity|[749](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L749)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$ChannelDetailActivity|[750](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L750)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$TubeDetailActivity|[751](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L751)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$EpisodeDetailActivity|[752](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L752)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$RequestInstallPermissionActivity|[753](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L753)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity1|[754](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L754)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$GoodsPlayBackActivity|[755](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L755)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity2|[756](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L756)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity3|[757](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L757)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity4|[758](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L758)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity5|[759](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L759)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity6|[760](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L760)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity7|[761](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L761)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity8|[762](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L762)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity9|[763](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L763)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity10|[764](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L764)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity11|[765](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L765)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity12|[766](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L766)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity13|[767](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L767)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity14|[768](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L768)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity15|[769](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L769)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity16|[770](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L770)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity17|[771](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L771)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity18|[772](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L772)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleTop1|[773](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L773)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleTop2|[774](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L774)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleTop3|[775](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L775)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleInstance1|[776](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L776)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleInstance2|[777](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L777)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleInstance3|[778](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L778)|命中|未直连，查容器或子页|
|入口|com.kwad.auth.login.KwadRouteHandlerActivity|[779](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L779)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$DeveloperConfigActivity|[780](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L780)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivity|[781](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L781)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTop1|[782](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L782)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTop2|[783](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L783)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTask1|[784](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L784)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTask2|[785](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L785)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleInstance1|[786](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L786)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleInstance2|[787](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L787)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.WebPageActivity|[788](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L788)|命中|未直连，查容器或子页|
|入口|com.kwad.sdk.api.proxy.app.PayResultActivity|[789](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L789)|命中|未直连，查容器或子页|
|入口|com.smartdigimkt.china.activity.TransparentActivity|[790](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L790)|命中|未直连，查容器或子页|
|入口|com.smartdigimkt.dlopt.activity.ApkConfirmDialogActivity|[791](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L791)|命中|未直连，查容器或子页|
|入口|com.smartdigimkt.sdk.basead.ui.ATLandscapeActivity|[792](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L792)|命中|未直连，查容器或子页|
|入口|com.smartdigimkt.sdk.basead.ui.ATPortraitActivity|[793](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L793)|命中|未直连，查容器或子页|
|入口|com.smartdigimkt.sdk.basead.ui.ATLandscapeTranslucentActivity|[794](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L794)|命中|未直连，查容器或子页|
|入口|com.smartdigimkt.sdk.basead.ui.ATPortraitTranslucentActivity|[795](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L795)|命中|未直连，查容器或子页|
|入口|com.smartdigimkt.sdk.basead.ui.web.WebLandPageActivity|[796](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L796)|命中|未直连，查容器或子页|
|入口|com.smartdigimkt.sdk.basead.ui.RewardExitConfirmDialogActivity|[797](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L797)|命中|未直连，查容器或子页|
|入口|com.baidu.mobads.sdk.api.AppActivity|[798](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L798)|命中|未直连，查容器或子页|
|入口|com.baidu.oauth.sdkbqt.view.WebViewActivity|[799](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L799)|命中|未直连，查容器或子页|
|入口|com.baidu.mobads.sdk.api.MobRewardVideoActivity|[800](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L800)|命中|未直连，查容器或子页|
|入口|com.baidu.mobads.sdk.api.BdShellActivity|[801](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L801)|命中|未直连，查容器或子页|
|入口|com.qq.e.ads.ADActivity|[802](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L802)|命中|未直连，查容器或子页|
|入口|com.qq.e.ads.PortraitADActivity|[803](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L803)|命中|未直连，查容器或子页|
|入口|com.qq.e.ads.LandscapeADActivity|[804](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L804)|命中|未直连，查容器或子页|
|入口|com.qq.e.ads.RewardvideoPortraitADActivity|[805](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L805)|命中|未直连，查容器或子页|
|入口|com.qq.e.ads.RewardvideoLandscapeADActivity|[806](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L806)|命中|未直连，查容器或子页|
|入口|com.qq.e.ads.DialogActivity|[807](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L807)|命中|未直连，查容器或子页|
|入口|com.umeng.message.component.UmengNotificationClickActivity|[808](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L808)|命中|未直连，查容器或子页|
|入口|com.xiaomi.mipush.sdk.NotificationClickedActivity|[809](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L809)|命中|未直连，查容器或子页|
|入口|com.huawei.hms.support.api.push.TransActivity|[810](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L810)|命中|未直连，查容器或子页|
|入口|com.igexin.sdk.GetuiActivity|[811](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L811)|命中|未直连，查容器或子页|
|入口|com.igexin.sdk.PopupActivity|[812](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L812)|命中|未直连，查容器或子页|
|入口|com.alipay.sdk.app.H5PayActivity|[813](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L813)|命中|未直连，查容器或子页|
|入口|com.alipay.sdk.app.H5AuthActivity|[814](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L814)|命中|未直连，查容器或子页|
|入口|com.alipay.sdk.app.PayResultActivity|[815](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L815)|命中|未直连，查容器或子页|
|入口|com.alipay.sdk.app.H5OpenAuthActivity|[816](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L816)|命中|未直连，查容器或子页|
|入口|com.alipay.sdk.app.APayEntranceActivity|[817](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L817)|命中|未直连，查容器或子页|
|入口|com.mobile.auth.gatewayauth.LoginAuthActivity|[818](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L818)|命中|未直连，查容器或子页|
|入口|com.mobile.auth.gatewayauth.PrivacyDialogActivity|[819](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L819)|命中|未直连，查容器或子页|
|入口|com.mobile.auth.gatewayauth.activity.AuthWebVeiwActivity|[820](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L820)|命中|未直连，查容器或子页|
|入口|com.xingin.xhssharesdk.core.XhsShareActivity|[821](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L821)|命中|未直连，查容器或子页|
|入口|com.huawei.hms.activity.BridgeActivity|[822](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L822)|命中|未直连，查容器或子页|
|入口|com.huawei.hms.activity.EnableServiceActivity|[823](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L823)|命中|未直连，查容器或子页|
|布局|abc_action_bar_title_item|[833](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L833)|命中|action_bar_subtitle / — · 0|
|布局|abc_action_bar_up_container|[834](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L834)|命中|— / — · 0|
|布局|abc_action_menu_item_layout|[835](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L835)|命中|— / — · 0|
|布局|abc_action_menu_layout|[836](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L836)|命中|— / — · 0|
|布局|abc_action_mode_bar|[837](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L837)|命中|ActionBarContextView / — · 0|
|布局|abc_action_mode_close_item_material|[838](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L838)|命中|— / — · 0|
|布局|abc_activity_chooser_view|[839](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L839)|命中|— / — · 0|
|布局|abc_activity_chooser_view_list_item|[840](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L840)|命中|— / — · 0|
|布局|abc_alert_dialog_button_bar_material|[841](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L841)|命中|— / spacer · 0|
|布局|abc_alert_dialog_material|[842](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L842)|命中|scrollIndicatorUp、textSpacerNoTitle、textSpacerNoButtons、scrollIndicatorDown / — · 0|
|布局|abc_alert_dialog_title_material|[843](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L843)|命中|titleDividerNoCustom / — · 0|
|布局|abc_cascading_menu_item_layout|[844](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L844)|命中|submenuarrow / — · 0|
|布局|abc_dialog_title_material|[845](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L845)|命中|— / — · 0|
|布局|abc_expanded_menu_layout|[846](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L846)|命中|— / — · 0|
|布局|abc_list_menu_item_checkbox|[847](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L847)|命中|— / — · 0|
|布局|abc_list_menu_item_icon|[848](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L848)|命中|— / — · 0|
|布局|abc_list_menu_item_layout|[849](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L849)|命中|— / — · 0|
|布局|abc_list_menu_item_radio|[850](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L850)|命中|— / — · 0|
|布局|abc_popup_menu_header_item_layout|[851](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L851)|命中|— / — · 0|
|布局|abc_popup_menu_item_layout|[852](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L852)|命中|submenuarrow / — · 0|
|布局|abc_screen_content_include|[853](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L853)|命中|— / — · 0|
|布局|abc_screen_simple|[854](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L854)|命中|— / — · 0|
|布局|abc_screen_simple_overlay_action_mode|[855](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L855)|命中|— / — · 0|
|布局|abc_screen_toolbar|[856](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L856)|命中|action_context_bar / — · 0|
|布局|abc_search_dropdown_item_icons_2line|[857](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L857)|命中|edit_query、icon2、text2 / icon1 · 0|
|布局|abc_search_view|[858](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L858)|命中|search_badge、search_mag_icon、search_go_btn、search_voice_btn / — · 0|
|布局|abc_select_dialog_material|[859](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L859)|命中|— / — · 0|
|布局|abc_tooltip|[860](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L860)|命中|— / — · 0|
|布局|activity_endisable_service|[866](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L866)|命中|— / — · 0|
|布局|activity_image|[867](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L867)|命中|— / — · 0|
|布局|activity_notice_comment|[868](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L868)|命中|— / — · 0|
|布局|activity_temp|[869](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L869)|命中|— / — · 0|
|布局|activity_xhs_share|[870](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L870)|命中|— / — · 0|
|布局|ad_activity_debug_panel|[876](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L876)|命中|— / — · 0|
|布局|ad_anchor_layout|[877](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L877)|命中|— / — · 2|
|布局|ad_app_download_info_layout|[878](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L878)|命中|— / — · 2|
|布局|ad_at_search_app_large|[879](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L879)|命中|— / — · 14|
|布局|ad_at_search_app_small|[880](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L880)|命中|— / — · 14|
|布局|ad_atnative_app_large_16_9_view|[881](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L881)|命中|— / — · 12|
|布局|ad_atnative_app_small_view|[882](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L882)|命中|— / — · 12|
|布局|ad_debug_compose|[883](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L883)|命中|— / — · 0|
|布局|ad_debug_compose_item|[884](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L884)|命中|— / — · 0|
|布局|ad_debug_panel_table_item|[885](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L885)|命中|— / — · 0|
|布局|ad_gromore_native_view|[886](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L886)|命中|ad_gromore_group、ad_gromore_app_info、ad_gromore_links / — · 10|
|布局|ad_image_item|[887](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L887)|命中|— / — · 0|
|布局|ad_native_app_large_16_9_view|[888](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L888)|命中|— / — · 9|
|布局|ad_native_app_large_9_16_view|[889](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L889)|命中|— / — · 9|
|布局|ad_native_app_large_without_image_view|[890](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L890)|命中|— / — · 9|
|布局|ad_native_app_small_view|[891](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L891)|命中|— / — · 9|
|布局|ad_reward_result_dialog|[892](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L892)|命中|— / — · 0|
|布局|age_pop_btn|[898](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L898)|命中|— / — · 0|
|布局|agentsoul_fragment_main|[904](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L904)|命中|— / — · 0|
|布局|agentsoul_fragment_npc_selector|[905](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L905)|命中|agentsoul_npc_empty / — · 7|
|布局|agentsoul_item_npc|[906](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L906)|命中|— / — · 2|
|布局|ai_writer_suggest_button_layout|[912](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L912)|命中|— / — · 9|
|布局|alert_title_layout|[918](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L918)|命中|— / — · 0|
|布局|anythink_base_myoffer_media_ad_view|[924](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L924)|命中|— / — · 0|
|布局|anythink_interstitial_loading_layout|[925](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L925)|命中|— / — · 0|
|布局|anythink_myoffer_banner_ad_layout_template|[926](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L926)|命中|— / — · 0|
|布局|anythink_myoffer_banner_native_ad_layout_300x250|[927](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L927)|命中|anythink_myoffer_main_resouce_container、anythink_myoffer_banner_ad_from、anythink_myoffer_banner_ad_title、anythink_myoffer_banner_desc / — · 0|
|布局|anythink_myoffer_banner_native_ad_layout_320x50|[928](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L928)|命中|anythink_myoffer_ad_logo、anythink_myoffer_version_name、anythink_myoffer_privacy_agreement、anythink_myoffer_banner_center_line、anythink_myoffer_permission_manage、anythink_ · 0|
|布局|anythink_myoffer_banner_native_ad_layout_320x90|[929](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L929)|命中|anythink_myoffer_main_resouce_container、anythink_myoffer_banner_ad_from / — · 0|
|布局|anythink_myoffer_banner_native_ad_layout_728x90|[930](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L930)|命中|anythink_myoffer_main_resouce_container、anythink_myoffer_banner_ad_from / — · 0|
|布局|anythink_myoffer_banner_native_ad_layout_no_main_res_320x90|[931](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L931)|命中|anythink_myoffer_banner_ad_title、anythink_myoffer_banner_desc / — · 0|
|布局|anythink_myoffer_feedback_button|[932](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L932)|命中|— / — · 0|
|布局|anythink_myoffer_half_screen_empty_info|[933](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L933)|命中|anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_btn_close_shade_id、anythink_myoffer_ad_lable、anythink_myoffer_include_invalid_button / — · 0|
|布局|anythink_myoffer_half_screen_horizontal|[934](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L934)|命中|anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_btn_close_shade_id、anythink_myoffer_ad_lable、anythink_myoffer_include_invalid_button / — · 0|
|布局|anythink_myoffer_half_screen_vertical|[935](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L935)|命中|anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_btn_close_shade_id、anythink_myoffer_ad_lable、anythink_myoffer_include_invalid_button / — · 0|
|布局|anythink_myoffer_include_4_element|[936](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L936)|命中|anythink_myoffer_four_element_container、anythink_myoffer_center_line1、anythink_myoffer_center_line2、anythink_myoffer_ad_logo / — · 0|
|布局|anythink_myoffer_include_4_element_banner|[937](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L937)|命中|anythink_myoffer_publisher_name、anythink_myoffer_version_name、anythink_myoffer_privacy_agreement、anythink_myoffer_banner_center_line、anythink_myoffer_permission_manage、an · 0|
|布局|anythink_myoffer_include_4_element_with_feedback|[938](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L938)|命中|anythink_myoffer_four_element_container、anythink_myoffer_center_line1、anythink_myoffer_center_line2、anythink_myoffer_banner_self_ad_logo_label、anythink_myoffer_ad_logo /  · 0|
|布局|anythink_myoffer_include_guide2click_container|[939](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L939)|命中|— / — · 0|
|布局|anythink_myoffer_include_guide2click_mask|[940](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L940)|命中|anythink_myoffer_guide2click_mask / — · 0|
|布局|anythink_myoffer_include_invalid_button|[941](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L941)|命中|— / — · 0|
|布局|anythink_myoffer_include_splash_ad_layout_ad_label|[942](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L942)|命中|anythink_myoffer_splash_ad_lable_area / — · 0|
|布局|anythink_myoffer_include_splash_ad_layout_skip_area|[943](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L943)|命中|anythink_myoffer_splash_skip_shade_area / — · 0|
|布局|anythink_myoffer_media_ad_view|[944](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L944)|命中|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_media_ad_icon、anythink_myoffer_ad_lable / — · 0|
|布局|anythink_myoffer_panel_view_bottom_banner|[945](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L945)|命中|anythink_myoffer_include_invalid_button / — · 0|
|布局|anythink_myoffer_panel_view_bottom_banner_without_icon|[946](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L946)|命中|anythink_myoffer_iv_banner_icon、anythink_myoffer_include_invalid_button / — · 0|
|布局|anythink_myoffer_panel_view_empty_info|[947](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L947)|命中|— / — · 0|
|布局|anythink_myoffer_panel_view_endcard_horizontal_portrait|[948](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L948)|命中|anythink_myoffer_include_invalid_button / — · 0|
|布局|anythink_myoffer_panel_view_endcard_landscape|[949](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L949)|命中|anythink_myoffer_include_invalid_button / — · 0|
|布局|anythink_myoffer_panel_view_endcard_landscape_without_icon|[950](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L950)|命中|anythink_myoffer_iv_banner_icon、anythink_myoffer_include_invalid_button / — · 0|
|布局|anythink_myoffer_panel_view_endcard_portrait_without_icon|[951](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L951)|命中|anythink_myoffer_include_invalid_button、anythink_myoffer_iv_banner_icon / — · 0|
|布局|anythink_myoffer_panel_view_endcard_vertical_portrait|[952](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L952)|命中|anythink_myoffer_include_invalid_button / — · 0|
|布局|anythink_myoffer_panel_view_full_screen_empty_info|[953](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L953)|命中|anythink_myoffer_include_invalid_button / — · 0|
|布局|anythink_myoffer_panel_view_horizontal|[954](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L954)|命中|— / — · 0|
|布局|anythink_myoffer_panel_view_horizontal_without_icon|[955](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L955)|命中|anythink_myoffer_iv_banner_icon / — · 0|
|布局|anythink_myoffer_panel_view_letter|[956](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L956)|命中|— / — · 0|
|布局|anythink_myoffer_panel_view_vertical|[957](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L957)|命中|— / — · 0|
|布局|anythink_myoffer_panel_view_vertical_without_icon|[958](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L958)|命中|anythink_myoffer_iv_banner_icon / — · 0|
|布局|anythink_myoffer_simple_guide_to_click_cta|[959](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L959)|命中|— / — · 0|
|布局|anythink_myoffer_splash_ad_layout_asseblem_vertical_land|[960](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L960)|命中|anythink_myoffer_splash_bg、anythink_myoffer_splash_ad_content_image_area、anythink_myoffer_player_view_id、anythink_myoffer_btn_mute_id、anythink_myoffer_player_view_cover_i · 0|
|布局|anythink_myoffer_splash_ad_layout_asseblem_vertical_port|[961](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L961)|命中|anythink_myoffer_splash_bg、anythink_myoffer_splash_ad_content_image_area、anythink_myoffer_player_view_id、anythink_myoffer_btn_mute_id、anythink_myoffer_player_view_cover_i · 0|
|布局|anythink_myoffer_template_left_image|[962](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L962)|命中|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_ad_lable / — · 0|
|布局|anythink_myoffer_template_left_text|[963](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L963)|命中|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_ad_lable / — · 0|
|布局|anythink_myoffer_template_text_float|[964](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L964)|命中|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_ad_lable / — · 0|
|布局|anythink_myoffer_template_top_image|[965](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L965)|命中|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_ad_lable / — · 0|
|布局|anythink_myoffer_template_top_text|[966](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L966)|命中|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_ad_lable / — · 0|
|布局|anythink_myoffer_thirdparty_full_screen|[967](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L967)|命中|anythink_myoffer_tv_reward_tip、anythink_myoffer_btn_close_shade_id / — · 0|
|布局|anythink_privace_policy_layout|[968](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L968)|命中|anythink_policy_content_view / — · 0|
|布局|anythink_web_load_fail_refresh|[969](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L969)|命中|— / — · 0|
|布局|authsdk_dialog_layout|[975](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L975)|命中|authsdk_progressBar / — · 0|
|布局|authsdk_loading_dialog_layout|[976](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L976)|命中|— / — · 0|
|布局|autofill_inline_suggestion|[982](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L982)|命中|autofill_inline_suggestion_start_icon、autofill_inline_suggestion_title、autofill_inline_suggestion_subtitle、autofill_inline_suggestion_end_icon / — · 0|
|布局|baidu_mobads_notification_layout|[988](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L988)|命中|— / — · 0|
|布局|book_card_select_item|[994](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L994)|命中|add_card_icon / — · 4|
|布局|book_material_select_item|[995](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L995)|命中|— / — · 3|
|布局|book_npc_select_fragment|[996](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L996)|命中|— / — · 1|
|布局|book_npc_select_item|[997](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L997)|命中|— / — · 5|
|布局|book_npc_select_list_fragment|[998](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L998)|命中|— / — · 5|
|布局|browser_actions_context_menu_page|[1004](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1004)|命中|— / — · 0|
|布局|browser_actions_context_menu_row|[1005](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1005)|命中|— / — · 0|
|布局|card_activity_theme|[1011](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1011)|命中|add、new_tag、tv_tips / — · 6|
|布局|card_available_list_fragment|[1012](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1012)|命中|destroy_entrance / — · 3|
|布局|card_available_list_item|[1013](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1013)|命中|— / — · 0|
|布局|card_available_list_item_holder|[1014](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1014)|命中|— / — · 0|
|布局|card_blank_fragment|[1015](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1015)|命中|— / — · 0|
|布局|card_book_source_fragment|[1016](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1016)|命中|tabLayout / — · 1|
|布局|card_book_source_list_fragment|[1017](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1017)|命中|— / — · 1|
|布局|card_branch_layout|[1018](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1018)|命中|— / — · 0|
|布局|card_branch_select_desc_placeholder|[1019](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1019)|命中|— / — · 0|
|布局|card_collection_standalone_activity|[1020](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1020)|命中|— / — · 0|
|布局|card_detail_activity|[1021](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1021)|命中|authorCardAddLyt、cardOperationV3、reportBtn、share、guideView、card_operation、cardOperationV2 / — · 13|
|布局|card_detail_activity_info_modify|[1022](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1022)|命中|— / — · 10|
|布局|card_detail_dialog_buy|[1023](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1023)|命中|— / — · 8|
|布局|card_detail_dialog_content_confirm|[1024](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1024)|命中|— / — · 0|
|布局|card_detail_dialog_more|[1025](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1025)|命中|— / — · 2|
|布局|card_detail_goods_info|[1026](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1026)|命中|card_price_editable、viewCountTv、card_status / — · 17|
|布局|card_detail_operation_view|[1027](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1027)|命中|— / — · 36|
|布局|card_detail_operation_view_v2|[1028](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1028)|命中|operationBgBtn、operationLiveBtn、operationPublishBtn / — · 54|
|布局|card_detail_operation_view_v3|[1029](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1029)|命中|— / — · 2|
|布局|card_detail_price_input|[1030](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1030)|命中|— / — · 2|
|布局|card_detail_purchase_item_price|[1031](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1031)|命中|— / — · 0|
|布局|card_detail_view_detail|[1032](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1032)|命中|sound、card_status_blur / — · 8|
|布局|card_detail_view_goods_series|[1033](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1033)|命中|— / — · 17|
|布局|card_detail_view_upturn|[1034](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1034)|命中|— / — · 10|
|布局|card_draw_bottom_item|[1035](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1035)|命中|— / — · 3|
|布局|card_draw_discount_dialog|[1036](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1036)|命中|— / — · 12|
|布局|card_draw_fragment|[1037](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1037)|命中|reportIv、level_rewards_chance、exitTv、card_draw_video / cardLyt · 45|
|布局|card_draw_fragment_image|[1038](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1038)|命中|— / — · 0|
|布局|card_draw_fragment_player|[1039](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1039)|命中|— / — · 0|
|布局|card_draw_guide_fragment|[1040](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1040)|命中|bottom_action_container、card_draw_video、card_price_level_rewards_layout、card_discount_countdown_tips、membership_unlock、star_level_view、displayBg、displayMask、displayDesc、c · 50|
|布局|card_draw_item|[1041](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1041)|命中|cardLiveBtn / — · 19|
|布局|card_draw_item_preview|[1042](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1042)|命中|— / — · 1|
|布局|card_draw_level_rewards_confirm_dialog|[1043](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1043)|命中|— / — · 0|
|布局|card_duplicate_intro_dialog_fragment|[1044](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1044)|命中|— / — · 0|
|布局|card_gather_activity|[1045](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1045)|命中|pageTablyt、reportCardsEntrance、retryLyt / — · 0|
|布局|card_gradient_rolling_view|[1046](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1046)|命中|— / — · 0|
|布局|card_hold_item|[1047](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1047)|命中|— / — · 2|
|布局|card_hold_list_fragment|[1048](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1048)|命中|searchBarLyt、destroy_manager / — · 11|
|布局|card_insufficient_dialog|[1049](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1049)|命中|— / — · 0|
|布局|card_layout_fade_loading|[1050](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1050)|命中|— / — · 33|
|布局|card_list_empty|[1051](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1051)|命中|— / — · 1|
|布局|card_live_history_activity|[1052](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1052)|命中|— / — · 0|
|布局|card_live_history_fragment|[1053](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1053)|命中|— / — · 16|
|布局|card_live_status_swtich_view|[1054](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1054)|命中|— / — · 2|
|布局|card_manage_activity|[1055](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1055)|命中|displayGroup、error / — · 4|
|布局|card_manage_fragment_list|[1056](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1056)|命中|smartRefreshLyt / — · 2|
|布局|card_manage_item_selection|[1057](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1057)|命中|— / — · 9|
|布局|card_manage_view_slot|[1058](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1058)|命中|— / — · 24|
|布局|card_more_chance_dialog_fragment|[1059](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1059)|命中|— / — · 0|
|布局|card_neo_pool_tab_item|[1060](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1060)|命中|cardNeoToggleIv / — · 12|
|布局|card_open_activity|[1061](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1061)|命中|— / — · 0|
|布局|card_open_bottom_item|[1062](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1062)|命中|— / — · 0|
|布局|card_open_dialog_discount|[1063](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1063)|命中|price_origin、member_group / — · 6|
|布局|card_open_drop_single_fragment|[1064](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1064)|命中|— / — · 0|
|布局|card_open_fragment|[1065](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1065)|命中|reportIv、cardLiveBtn、exitTv / cardLyt · 26|
|布局|card_open_item|[1066](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1066)|命中|— / — · 2|
|布局|card_owner_detail_list_fragment|[1067](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1067)|命中|exitDuplicateModeBtn、duplicateAuthorCardButtonLyt、duplicateAuthorCardConfirmLyt / — · 6|
|布局|card_owner_detail_list_tab_layout|[1068](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1068)|命中|— / — · 0|
|布局|card_owner_item|[1069](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1069)|命中|— / — · 3|
|布局|card_owner_list_fragment|[1070](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1070)|命中|— / — · 1|
|布局|card_rewards_dialog_daily|[1071](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1071)|命中|— / — · 8|
|布局|card_rewards_item_card|[1072](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1072)|命中|— / — · 0|
|布局|card_rewards_item_indicator|[1073](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1073)|命中|— / — · 3|
|布局|card_sale_list_fragment|[1074](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1074)|命中|shelf_tv / — · 2|
|布局|card_sale_list_item|[1075](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1075)|命中|— / — · 3|
|布局|card_sale_list_item_holder|[1076](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1076)|命中|— / — · 0|
|布局|card_section_divider_item_binder|[1077](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1077)|命中|— / — · 0|
|布局|card_section_item_binder|[1078](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1078)|命中|— / — · 4|
|布局|card_star_level_view_layout|[1079](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1079)|命中|— / — · 0|
|布局|card_store_fragment|[1080](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1080)|命中|cardStoreTitleTv / — · 3|
|布局|card_story_tag_item|[1081](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1081)|命中|— / — · 0|
|布局|card_tab_custom_layout|[1082](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1082)|命中|badge / — · 0|
|布局|card_theme_activity_custom|[1083](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1083)|命中|— / — · 1|
|布局|card_theme_dialog_custom_selection|[1084](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1084)|命中|reportIv / — · 4|
|布局|card_theme_fragment_custom_preview|[1085](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1085)|命中|— / — · 0|
|布局|card_theme_item_custom|[1086](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1086)|命中|— / — · 0|
|布局|card_theme_item_custom_preview|[1087](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1087)|命中|— / — · 0|
|布局|card_theme_item_delete|[1088](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1088)|命中|— / — · 2|
|布局|card_theme_item_display|[1089](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1089)|命中|— / — · 2|
|布局|card_theme_item_empty|[1090](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1090)|命中|— / — · 0|
|布局|card_theme_item_header|[1091](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1091)|命中|add、new_tag / — · 2|
|布局|card_theme_item_select|[1092](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1092)|命中|— / — · 2|
|布局|card_theme_item_theme_filter|[1093](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1093)|命中|— / — · 2|
|布局|card_theme_layout_add|[1094](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1094)|命中|— / — · 1|
|布局|card_theme_manager_entry_view_layout|[1095](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1095)|命中|tag_tv / — · 2|
|布局|card_unopened_fragment|[1096](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1096)|命中|openTv / — · 3|
|布局|card_unopened_item|[1097](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1097)|命中|— / — · 0|
|布局|card_upopen_drop_single_item|[1098](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1098)|命中|— / — · 0|
|布局|card_video_pool_intro_dialog_fragment|[1099](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1099)|命中|— / — · 0|
|布局|chat_achievement_message_item_v2|[1105](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1105)|命中|— / — · 0|
|布局|chat_ad_view_warning|[1106](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1106)|命中|— / — · 0|
|布局|chat_addiction_remind_dialog|[1107](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1107)|命中|— / — · 0|
|布局|chat_ai_image_message_item|[1108](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1108)|命中|— / — · 4|
|布局|chat_ai_message_images_item|[1109](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1109)|命中|— / — · 0|
|布局|chat_ai_message_item_ad|[1110](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1110)|命中|— / — · 2|
|布局|chat_ai_message_item_part_image|[1111](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1111)|命中|multiImageView、emojiIv / — · 71|
|布局|chat_ai_message_item_part_moment|[1112](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1112)|命中|momentInfoLayout / — · 71|
|布局|chat_ai_message_item_part_prologue_video|[1113](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1113)|命中|LinearLayout / — · 71|
|布局|chat_ai_message_item_part_recommend|[1114](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1114)|命中|recommendLayout / — · 71|
|布局|chat_ai_message_item_part_score|[1115](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1115)|命中|— / — · 71|
|布局|chat_ai_message_item_v2|[1116](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1116)|命中|senderAvatar、senderNameTv、selectView、rephraseLayout、goon_loading、quickActionDynamicArea / — · 71|
|布局|chat_ai_message_item_video_card_draw|[1117](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1117)|命中|— / — · 0|
|布局|chat_ai_message_loading_item_v2|[1118](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1118)|命中|senderAvatar、senderNameTv、loading_text / — · 5|
|布局|chat_ai_message_rating_item|[1119](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1119)|命中|— / — · 10|
|布局|chat_ai_message_recommend_item_v2|[1120](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1120)|命中|— / — · 0|
|布局|chat_ai_npc_comment_area_entrance_view|[1121](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1121)|命中|— / — · 0|
|布局|chat_album_ai_card_item|[1122](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1122)|命中|— / — · 0|
|布局|chat_anonymous_text_hint_view|[1123](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1123)|命中|— / — · 0|
|布局|chat_aside_message_item_v2|[1124](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1124)|命中|divider1、divider2、highlightView / — · 5|
|布局|chat_attachment_image_view|[1125](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1125)|命中|— / — · 0|
|布局|chat_attachment_link_view|[1126](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1126)|命中|— / — · 10|
|布局|chat_auto_voice_notice_bar|[1127](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1127)|命中|— / — · 1|
|布局|chat_background_card_empty_item_layout|[1128](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1128)|命中|— / — · 0|
|布局|chat_background_card_item|[1129](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1129)|命中|currentBgTv / — · 3|
|布局|chat_background_normal_item|[1130](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1130)|命中|currentBgTv、aiMarkTv / — · 3|
|布局|chat_background_setting_dialog_fragment_layout|[1131](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1131)|命中|— / — · 8|
|布局|chat_background_setting_preview_fragment_layout|[1132](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1132)|命中|video_container、play_pause_btn、image_container、aiMarkTv、share_btn、download_btn / — · 12|
|布局|chat_background_video_double_tap_intro_view|[1133](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1133)|命中|— / — · 0|
|布局|chat_bad_feedback_fragment|[1134](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1134)|命中|— / — · 0|
|布局|chat_benefit_ability_item_view|[1135](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1135)|命中|— / — · 0|
|布局|chat_benefit_chat_count_progress_bar|[1136](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1136)|命中|— / — · 0|
|布局|chat_benefit_entry_bubble|[1137](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1137)|命中|— / — · 129|
|布局|chat_benefit_guide_bubble|[1138](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1138)|命中|— / — · 0|
|布局|chat_benefit_memory_progress_bar|[1139](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1139)|命中|— / — · 0|
|布局|chat_benefit_status_ability_item|[1140](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1140)|命中|— / — · 0|
|布局|chat_benefit_status_chat_count_item|[1141](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1141)|命中|— / — · 0|
|布局|chat_benefit_status_fragment|[1142](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1142)|命中|— / — · 0|
|布局|chat_benefit_status_header_item|[1143](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1143)|命中|— / — · 0|
|布局|chat_benefit_status_memory_item|[1144](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1144)|命中|— / — · 0|
|布局|chat_benefit_status_model_item|[1145](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1145)|命中|— / — · 0|
|布局|chat_benefit_status_model_more|[1146](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1146)|命中|— / — · 0|
|布局|chat_benefit_voyage_info_view|[1147](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1147)|命中|— / — · 1|
|布局|chat_bottom_action_item|[1148](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1148)|命中|— / — · 4|
|布局|chat_bottom_actions_layout|[1149](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1149)|命中|— / — · 4|
|布局|chat_bubble_expansion_layout|[1150](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1150)|命中|h5_intro_tab_bar、h5_intro_container、h5_intro_image_list、h5_intro_web_container、h5_intro_image_loading、intro_video_thumbnail / — · 19|
|布局|chat_card_guide_fragment|[1151](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1151)|命中|— / — · 0|
|布局|chat_card_series_item|[1152](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1152)|命中|— / — · 0|
|布局|chat_card_series_item_v2|[1153](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1153)|命中|— / — · 13|
|布局|chat_card_series_message|[1154](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1154)|命中|gotcha_group、card_series_gotcha_title、cardRecyclerView、view_more、blackShade、unlock_group、card_series_unlock_title、card_series_unlock_item / — · 13|
|布局|chat_card_series_unlock_item|[1155](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1155)|命中|— / — · 13|
|布局|chat_card_series_unlock_title|[1156](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1156)|命中|— / — · 0|
|布局|chat_challenge_guide_dialog|[1157](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1157)|命中|— / — · 0|
|布局|chat_comment_top_view|[1158](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1158)|命中|— / — · 0|
|布局|chat_contact_box_list_fragment|[1159](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1159)|命中|— / — · 0|
|布局|chat_contact_delete_item|[1160](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1160)|命中|— / — · 0|
|布局|chat_contact_double_menu_item|[1161](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1161)|命中|— / — · 2|
|布局|chat_contact_fragment|[1162](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1162)|命中|chatSearchBtnIv、socialMomentSearchContainer、socialMomentBadge、socialMomentBadgeCount、socialMomentPublishBubble、socialMomentPublishBubbleAvatarGroup、createPostView / — · 36|
|布局|chat_contact_list_agent_entry_item|[1163](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1163)|命中|— / — · 1|
|布局|chat_contact_list_agent_soul_entry_item|[1164](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1164)|命中|— / — · 1|
|布局|chat_contact_list_claw_item|[1165](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1165)|命中|tagTv / — · 3|
|布局|chat_contact_list_fragment|[1166](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1166)|命中|banner、syncGuideLyt、chatSyncLyt / — · 11|
|布局|chat_contact_list_item_v2|[1167](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1167)|命中|statusTv、maskView / — · 5|
|布局|chat_contact_list_system_header_item|[1168](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1168)|命中|— / — · 2|
|布局|chat_contact_list_system_item|[1169](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1169)|命中|— / — · 4|
|布局|chat_contact_long_press_guide|[1170](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1170)|命中|— / — · 0|
|布局|chat_contact_popup_activity|[1171](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1171)|命中|— / — · 2|
|布局|chat_contact_popup_item|[1172](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1172)|命中|— / — · 2|
|布局|chat_contact_search_detail_header_item|[1173](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1173)|命中|— / — · 0|
|布局|chat_contact_search_detail_message_item|[1174](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1174)|命中|— / — · 1|
|布局|chat_contact_search_result_item|[1175](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1175)|命中|maskView / — · 3|
|布局|chat_contact_sub_tab_layout|[1176](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1176)|命中|badge / — · 0|
|布局|chat_conversation_benefit_level_info_item|[1177](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1177)|命中|benefit_locked_icon / — · 1|
|布局|chat_conversation_generated_media_message_item|[1178](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1178)|命中|failureView、loadingView、loadingIndicator、successView、playIcon、aiMarkTv / — · 10|
|布局|chat_crush_moment_tag_view|[1179](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1179)|命中|— / — · 35|
|布局|chat_detail_info_ai_card_create|[1180](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1180)|命中|— / — · 0|
|布局|chat_detail_info_ai_card_item|[1181](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1181)|命中|— / — · 6|
|布局|chat_detail_info_ai_card_more_item|[1182](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1182)|命中|— / — · 0|
|布局|chat_detail_narration_prologue_view|[1183](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1183)|命中|— / — · 0|
|布局|chat_detail_npc_prologue_view|[1184](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1184)|命中|— / — · 24|
|布局|chat_detail_user_prologue_view|[1185](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1185)|命中|emojiIv / — · 6|
|布局|chat_drop_card_message_item_v2|[1186](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1186)|命中|— / — · 0|
|布局|chat_easter_egg_fragment|[1187](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1187)|命中|— / — · 1|
|布局|chat_entrance_dialog_item_layout|[1188](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1188)|命中|— / — · 0|
|布局|chat_entrance_dialog_layout|[1189](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1189)|命中|— / — · 0|
|布局|chat_feedback_simple_npc_view|[1190](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1190)|命中|— / — · 0|
|布局|chat_follow_guide|[1191](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1191)|命中|— / — · 0|
|布局|chat_follow_list_empty|[1192](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1192)|命中|— / — · 0|
|布局|chat_following_list_fragment|[1193](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1193)|命中|— / — · 0|
|布局|chat_full_screen_leading_layout|[1194](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1194)|命中|— / — · 0|
|布局|chat_full_settings_dynamic_setting_item|[1195](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1195)|命中|settingDesc、pricingIcon、pricingDesc / — · 22|
|布局|chat_full_settings_fragment|[1196](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1196)|命中|personaAddIcon、rowStreamOutput、streamOutputDescTv、sectionInteractionTitleTv、interactionSettingsContainer / — · 22|
|布局|chat_function_list_item|[1197](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1197)|命中|unread_count_badge / — · 12|
|布局|chat_function_page_item|[1198](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1198)|命中|— / — · 0|
|布局|chat_gate_strategy_dialog|[1199](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1199)|命中|free_icon / — · 4|
|布局|chat_gate_strategy_new_dialog|[1200](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1200)|命中|morePrivilegesBtn、free_icon、diamondPrivilegeBtn、tipsTv / — · 11|
|布局|chat_gen_article_action_layout|[1201](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1201)|命中|— / — · 1|
|布局|chat_group_chat_speaker_list_item|[1202](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1202)|命中|— / — · 0|
|布局|chat_group_chat_top_view|[1203](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1203)|命中|comment_top_view、anonymousTextHintView / — · 16|
|布局|chat_group_detail_fragment|[1204](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1204)|命中|group_tag / — · 2|
|布局|chat_group_detail_member_list_item|[1205](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1205)|命中|— / — · 2|
|布局|chat_group_detail_relation_view|[1206](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1206)|命中|— / — · 0|
|布局|chat_group_member_narration_prologue_view|[1207](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1207)|命中|— / — · 0|
|布局|chat_group_member_prologue_view|[1208](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1208)|命中|emojiIv / — · 41|
|布局|chat_group_member_user_prologue_view|[1209](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1209)|命中|— / — · 0|
|布局|chat_group_npc_container_fragment|[1210](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1210)|命中|limit_title_tv / — · 1|
|布局|chat_group_npc_list_fragment|[1211](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1211)|命中|— / — · 3|
|布局|chat_group_npc_list_item_layout|[1212](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1212)|命中|levelView、statusTv、guideView / — · 2|
|布局|chat_group_page_v2|[1213](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1213)|命中|toNewMsgBtn / — · 1|
|布局|chat_group_view_bottom_bar_layout|[1214](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1214)|命中|syncAsideLyt、recommendPanel、debugPageTagTV、chat_shadow_bg、userTalkIc、expandTextBtn、red_dot / functionPanel · 69|
|布局|chat_in_app_notice_bar|[1215](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1215)|命中|— / — · 0|
|布局|chat_introduction_aside_message_item_v2|[1216](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1216)|命中|intro_video_thumbnail / — · 16|
|布局|chat_layout_player|[1217](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1217)|命中|video_player / — · 0|
|布局|chat_layout_player_v2|[1218](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1218)|命中|— / — · 3|
|布局|chat_level_dialog|[1219](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1219)|命中|— / — · 0|
|布局|chat_link_input_view|[1220](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1220)|命中|— / — · 0|
|布局|chat_load_more_message_item|[1221](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1221)|命中|— / — · 0|
|布局|chat_long_input_dialog|[1222](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1222)|命中|— / — · 0|
|布局|chat_long_input_view|[1223](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1223)|命中|— / — · 0|
|布局|chat_magic_message_item|[1224](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1224)|命中|selectView、magicOperationBar、magicContinueLoading、magicFallback / — · 23|
|布局|chat_magic_native_message|[1225](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1225)|命中|— / — · 29|
|布局|chat_markdown_activity|[1226](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1226)|命中|— / — · 0|
|布局|chat_memory_detail_container_fragment|[1227](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1227)|命中|— / — · 2|
|布局|chat_memory_feed_fragment|[1228](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1228)|命中|— / — · 0|
|布局|chat_memory_info_layout|[1229](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1229)|命中|— / — · 10|
|布局|chat_memory_top_npc_info_view|[1230](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1230)|命中|— / — · 10|
|布局|chat_message_unrecognizable|[1231](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1231)|命中|— / — · 0|
|布局|chat_model_charge_limit_free_price_view|[1232](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1232)|命中|— / — · 4|
|布局|chat_model_charge_price_view|[1233](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1233)|命中|— / — · 4|
|布局|chat_model_select_view|[1234](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1234)|命中|— / — · 2|
|布局|chat_model_switch_dialog_fragment|[1235](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1235)|命中|tips_bubble / — · 4|
|布局|chat_model_switch_guide|[1236](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1236)|命中|— / — · 3|
|布局|chat_model_switch_item|[1237](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1237)|命中|— / — · 0|
|布局|chat_model_switch_v2_card|[1238](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1238)|命中|limitCounterView、iconIv、newDotIv、titleTagsContainer、tagsContainer / — · 23|
|布局|chat_model_switch_v2_dialog_fragment|[1239](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1239)|命中|introIv、divider、globalSwitch / — · 23|
|布局|chat_model_thinking|[1240](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1240)|命中|blingView / — · 8|
|布局|chat_model_unavailable_dialog|[1241](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1241)|命中|topButton、dontAskAgainRow / — · 5|
|布局|chat_more_apps_grid_item|[1242](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1242)|命中|redDot、badgeText / — · 8|
|布局|chat_more_apps_layout|[1243](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1243)|命中|— / — · 0|
|布局|chat_multi_image_view|[1244](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1244)|命中|— / — · 2|
|布局|chat_multi_memory_input_dialog|[1245](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1245)|命中|— / — · 3|
|布局|chat_multi_select_bottom_memory_view|[1246](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1246)|命中|— / — · 1|
|布局|chat_multi_select_bottom_notebook_view|[1247](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1247)|命中|— / — · 1|
|布局|chat_multi_select_bottom_share_view|[1248](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1248)|命中|— / — · 5|
|布局|chat_multi_select_bottom_video_view|[1249](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1249)|命中|— / — · 5|
|布局|chat_multi_select_v2|[1250](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1250)|命中|debugTitle、emptyPlaceholderBubble、batchSelectLayout / — · 3|
|布局|chat_narration_message_item_v2|[1251](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1251)|命中|— / — · 1|
|布局|chat_novel_detail_page|[1252](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1252)|命中|— / — · 0|
|布局|chat_npc_follow_fragment|[1253](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1253)|命中|— / — · 0|
|布局|chat_npc_follow_item|[1254](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1254)|命中|— / — · 3|
|布局|chat_npc_follow_list_fragment|[1255](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1255)|命中|— / — · 0|
|布局|chat_npc_follow_tab_layout|[1256](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1256)|命中|— / — · 0|
|布局|chat_npc_followed_by_user_list_fragment|[1257](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1257)|命中|— / — · 0|
|布局|chat_npc_moment_view|[1258](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1258)|命中|bottomButtonContainer、skipMomentBtn、skipVideoBgBtn、shareBtn、downloadBtn、settingContainer、prologueContentBg / prologueContentTv · 26|
|布局|chat_npc_skill_tips_dialog_fragment_layout|[1259](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1259)|命中|— / — · 0|
|布局|chat_npc_star_chain_card_view|[1260](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1260)|命中|— / — · 4|
|布局|chat_npc_star_chain_dialog|[1261](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1261)|命中|— / — · 0|
|布局|chat_npc_star_chain_entrance_view|[1262](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1262)|命中|hint_text / — · 0|
|布局|chat_npc_star_chain_preview_view|[1263](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1263)|命中|— / — · 0|
|布局|chat_npc_star_chain_reward_item|[1264](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1264)|命中|— / — · 0|
|布局|chat_npc_star_chain_rule_dialog|[1265](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1265)|命中|— / — · 0|
|布局|chat_npc_video_creation_guide|[1266](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1266)|命中|— / — · 0|
|布局|chat_npc_video_guide_artwork|[1267](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1267)|命中|— / — · 0|
|布局|chat_options_layout|[1268](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1268)|命中|options_container / — · 0|
|布局|chat_pag_dialog_fragment_layout|[1269](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1269)|命中|— / — · 0|
|布局|chat_page_background_view_v2|[1270](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1270)|命中|— / — · 3|
|布局|chat_page_container|[1271](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1271)|命中|— / — · 0|
|布局|chat_page_with_bg_v2|[1272](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1272)|命中|toNewMsgBtn、phaseUpgradeAnimView、npcStatusEntryBtn、npcStatusEntryEmoji、bgControllerView、videoPrTagView / — · 14|
|布局|chat_pattern_item|[1273](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1273)|命中|selected_group / — · 3|
|布局|chat_pattern_list_fragment|[1274](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1274)|命中|confirm_loadingBtn、cancel_loadingBtn、vip_icon / — · 12|
|布局|chat_phase_failure_dialog_fragment|[1275](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1275)|命中|— / — · 0|
|布局|chat_phase_info_view|[1276](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1276)|命中|ConstraintLayout、phaseNameCollapseTv、phaseScoreCollapseView、expandBtn、phaseProgressView、phaseNameExpandTv、phaseScoreExpandView、collapseBtn、phaseRoundTv、scoreDeltaView / — · 35|
|布局|chat_phase_success_dialog_fragment|[1277](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1277)|命中|— / reLoadTv、nextTv · 14|
|布局|chat_placeholder_message_item|[1278](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1278)|命中|— / — · 0|
|布局|chat_pr_tag_view|[1279](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1279)|命中|— / — · 0|
|布局|chat_preference_dialog_item|[1280](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1280)|命中|— / — · 4|
|布局|chat_preference_dialog_selection|[1281](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1281)|命中|— / — · 0|
|布局|chat_preview_dialog_mode_switch|[1282](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1282)|命中|— / — · 3|
|布局|chat_preview_item_mode_switch|[1283](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1283)|命中|— / — · 3|
|布局|chat_preview_page|[1284](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1284)|命中|toNewMsgBtn / — · 1|
|布局|chat_preview_view_title|[1285](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1285)|命中|— / — · 1|
|布局|chat_prompt_fragment_layout|[1286](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1286)|命中|— / — · 6|
|布局|chat_quick_action_item_view|[1287](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1287)|命中|quickActionLoading / — · 2|
|布局|chat_rating_dialog|[1288](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1288)|命中|— / — · 2|
|布局|chat_recommend_list_item|[1289](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1289)|命中|— / — · 2|
|布局|chat_recommend_list_loading_item|[1290](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1290)|命中|— / — · 1|
|布局|chat_recommend_list_narration_item|[1291](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1291)|命中|— / — · 2|
|布局|chat_recommend_list_new_item|[1292](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1292)|命中|— / — · 0|
|布局|chat_recommend_page_item|[1293](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1293)|命中|— / — · 0|
|布局|chat_recommend_pager_lyt|[1294](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1294)|命中|retry / — · 6|
|布局|chat_recommend_placeholder_list_item|[1295](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1295)|命中|— / — · 1|
|布局|chat_recommend_talkie_plus_list_item|[1296](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1296)|命中|— / — · 4|
|布局|chat_rephrase_dialog_fragment|[1297](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1297)|命中|cardEntry / — · 11|
|布局|chat_rephrase_input_fragment|[1298](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1298)|命中|left_count / — · 5|
|布局|chat_rephrase_list_item|[1299](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1299)|命中|choseMarkIv / — · 1|
|布局|chat_rephrase_list_loading_item|[1300](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1300)|命中|— / — · 1|
|布局|chat_rephrase_list_sensitive_item|[1301](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1301)|命中|— / — · 0|
|布局|chat_rephrase_page_item|[1302](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1302)|命中|— / — · 0|
|布局|chat_restart_divider_item_v2|[1303](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1303)|命中|— / — · 0|
|布局|chat_satisfaction_dialog|[1304](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1304)|命中|— / — · 0|
|布局|chat_search_result_view|[1305](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1305)|命中|resultContainer / — · 2|
|布局|chat_settings_row_status_entry|[1306](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1306)|命中|— / — · 0|
|布局|chat_settings_row_toggle|[1307](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1307)|命中|— / — · 0|
|布局|chat_settings_row_volume|[1308](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1308)|命中|— / — · 0|
|布局|chat_share_layout|[1309](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1309)|命中|conversationShareEmptyTv / — · 30|
|布局|chat_side_bar_go_on_reply_guide_layout|[1310](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1310)|命中|tvTip / — · 1|
|布局|chat_slot_create_activity|[1311](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1311)|命中|— / — · 5|
|布局|chat_slot_detail_activity|[1312](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1312)|命中|— / — · 2|
|布局|chat_slot_function_entry_layout|[1313](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1313)|命中|— / — · 0|
|布局|chat_slot_guide_dialog|[1314](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1314)|命中|— / — · 0|
|布局|chat_slot_info_view|[1315](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1315)|命中|— / — · 4|
|布局|chat_slot_list_activity|[1316](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1316)|命中|— / — · 2|
|布局|chat_slot_list_locked_item|[1317](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1317)|命中|— / — · 0|
|布局|chat_slot_list_unlocked_item|[1318](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1318)|命中|— / — · 0|
|布局|chat_slot_mark_item_v2|[1319](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1319)|命中|— / — · 1|
|布局|chat_special_aside_message_item_v2|[1320](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1320)|命中|asideTitle、buttonLayout / — · 6|
|布局|chat_storage_fragment|[1321](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1321)|命中|— / — · 1|
|布局|chat_storage_hint_item|[1322](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1322)|命中|— / — · 0|
|布局|chat_storage_level_item|[1323](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1323)|命中|— / — · 2|
|布局|chat_story_achieve_list_fragment|[1324](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1324)|命中|— / — · 0|
|布局|chat_story_achievement_anim_view|[1325](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1325)|命中|— / — · 7|
|布局|chat_story_achievement_card_view|[1326](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1326)|命中|— / — · 6|
|布局|chat_story_detail_fragment|[1327](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1327)|命中|— / — · 4|
|布局|chat_story_entry_item_v2|[1328](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1328)|命中|— / — · 0|
|布局|chat_story_info_fragment|[1329](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1329)|命中|storyNovelEntryTv、noPrologueTv、creator_info_card / — · 6|
|布局|chat_story_page_layout|[1330](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1330)|命中|toNewMsgBtn / — · 0|
|布局|chat_story_target_fragment|[1331](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1331)|命中|— / — · 0|
|布局|chat_subscribe_list_item_layout|[1332](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1332)|命中|— / — · 7|
|布局|chat_sug_item_layout|[1333](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1333)|命中|icon / — · 2|
|布局|chat_test_item|[1334](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1334)|命中|— / — · 0|
|布局|chat_thinking_view|[1335](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1335)|命中|— / — · 4|
|布局|chat_thinking_voice_view|[1336](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1336)|命中|playingLottieBtn / — · 10|
|布局|chat_timeline_item_v2|[1337](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1337)|命中|— / — · 1|
|布局|chat_top_ad_tag_viewholder|[1338](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1338)|命中|— / — · 0|
|布局|chat_top_collapse_tag_viewholder|[1339](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1339)|命中|— / — · 0|
|布局|chat_top_expand_tag_viewholder|[1340](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1340)|命中|— / — · 0|
|布局|chat_top_func_tag_viewholder|[1341](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1341)|命中|freeChangeUsageHintBadge / — · 8|
|布局|chat_top_operation_tag_viewholder|[1342](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1342)|命中|— / — · 3|
|布局|chat_top_tag_author_item_layout|[1343](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1343)|命中|anchor_subscribe_btn、subscribe_tv、subscribe_btn_anim / — · 19|
|布局|chat_tx_world_city_fragment|[1344](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1344)|命中|txWorldInboxSpacer、txWorldMomentsBadge、txWorldGroupsBadge、txWorldAnchorTabs、txWorldCityBadge / — · 9|
|布局|chat_tx_world_directory_fragment|[1345](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1345)|命中|txWorldDirectoryIllustration、txWorldDirectoryError、txWorldDirectoryRetry / — · 27|
|布局|chat_tx_world_directory_header|[1346](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1346)|命中|txWorldDirectoryManage / — · 38|
|布局|chat_tx_world_directory_item|[1347](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1347)|命中|txWorldItemBadge / — · 0|
|布局|chat_tx_world_group_chat_fragment|[1348](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1348)|命中|txWorldGroupError、txWorldGroupBillingStatus、txWorldGroupSuggestionPanel、txWorldSuggestionLoading、txWorldSuggestionError、txWorldSuggestionRetry / — · 25|
|布局|chat_tx_world_group_directory_item|[1349](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1349)|命中|— / — · 11|
|布局|chat_tx_world_group_member_item|[1350](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1350)|命中|— / — · 3|
|布局|chat_tx_world_group_members_fragment|[1351](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1351)|命中|progress、error、retry、dissolve / — · 6|
|布局|chat_tx_world_group_message_item|[1352](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1352)|命中|txWorldSystemMessageText / — · 7|
|布局|chat_tx_world_introduction_dialog|[1353](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1353)|命中|— / — · 0|
|布局|chat_tx_world_member_item|[1354](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1354)|命中|— / — · 14|
|布局|chat_tx_world_member_sheet|[1355](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1355)|命中|input、categories、empty、confirm / — · 14|
|布局|chat_tx_world_message_npc_bubble|[1356](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1356)|命中|— / — · 7|
|布局|chat_tx_world_message_user_bubble|[1357](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1357)|命中|— / — · 7|
|布局|chat_tx_world_resident_detail_fragment|[1358](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1358)|命中|txWorldResidentActivityTitle / — · 3|
|布局|chat_tx_world_resident_directory_item|[1359](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1359)|命中|— / — · 11|
|布局|chat_tx_world_root_fragment|[1360](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1360)|命中|— / — · 0|
|布局|chat_tx_world_state_fragment|[1361](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1361)|命中|— / — · 0|
|布局|chat_tx_world_suggestion_placeholder|[1362](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1362)|命中|— / — · 0|
|布局|chat_user_backup_message_item_v2|[1363](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1363)|命中|— / — · 0|
|布局|chat_user_follow_item|[1364](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1364)|命中|— / — · 0|
|布局|chat_user_matser_change_dialog|[1365](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1365)|命中|— / — · 0|
|布局|chat_user_message_item_v2|[1366](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1366)|命中|senderAvatar、senderNameTv、selectView、emojiIv、image_mask、image_progress_bar / — · 38|
|布局|chat_user_message_loading_item_v2|[1367](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1367)|命中|— / — · 0|
|布局|chat_user_risk_rest_dialog|[1368](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1368)|命中|— / — · 0|
|布局|chat_view_bottom_bar_layout|[1369](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1369)|命中|syncAsideLyt、chatBottomActionsView、recommendPanel、emojiPanel、emojiPanelInnerView、attachmentContainer、memorySettingsEntry、red_dot_voice_call、expandTextBtn、emojiEntry、agent · 128|
|布局|chat_view_bottom_recommend_layout|[1370](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1370)|命中|cardEntry / — · 15|
|布局|chat_view_draw_guide|[1371](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1371)|命中|— / — · 0|
|布局|chat_view_floating_top_layout|[1372](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1372)|命中|— / — · 0|
|布局|chat_view_promo_badge|[1373](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1373)|命中|— / — · 0|
|布局|chat_view_top_npc_info|[1374](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1374)|命中|iv_back、topQuickEntry2、topQuickEntry2Name、topQuickEntry2RedDot、topQuickEntry1、topQuickEntry1Name、topQuickEntry1RedDot、tagListRv、npcStatusEntryView、npcStatusEntryPenetrati · 39|
|布局|chat_view_top_xing_ruo|[1375](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1375)|命中|anonymousTextHintView、dividerIv / — · 6|
|布局|chat_voice_call_free_time_pop|[1376](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1376)|命中|— / — · 0|
|布局|chat_voice_call_mode_item|[1377](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1377)|命中|current_mode_tag / — · 1|
|布局|chat_voice_call_mode_page_item|[1378](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1378)|命中|— / — · 0|
|布局|chat_voice_call_sleep_mode_charge_dialog|[1379](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1379)|命中|remain_time_desc / — · 0|
|布局|chat_voice_call_sleep_time_item|[1380](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1380)|命中|— / — · 1|
|布局|chat_voice_dialog_charge|[1381](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1381)|命中|— / — · 4|
|布局|chat_voice_input_dialog|[1382](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1382)|命中|— / — · 1|
|布局|chat_voice_mode_change_dialog|[1383](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1383)|命中|indicator / — · 0|
|布局|chat_voice_mode_select_activity|[1384](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1384)|命中|— / — · 0|
|布局|chat_voice_mode_select_item|[1385](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1385)|命中|— / — · 0|
|布局|chat_voice_mode_select_popup_view|[1386](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1386)|命中|— / — · 0|
|布局|chat_voice_phone_call_activity|[1387](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1387)|命中|mini_call_on_loading、mini_hangup_loading、npcAvatarIv、pre_call_on_loading、pre_call_ui、office_call_ui、need_clean_ui、need_clean_in_text_input、need_clean_in_voice_input、keybo · 62|
|布局|chat_voice_sleep_mode_time_choose|[1388](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1388)|命中|— / — · 0|
|布局|chat_xing_ruo_intro_message_item|[1389](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1389)|命中|title / — · 6|
|布局|claim_success_dialog_fragment|[1395](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1395)|命中|— / — · 0|
|布局|classic_card_store_fragment|[1401](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1401)|命中|— / — · 3|
|布局|common_about_me_layout|[1407](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1407)|命中|— / — · 0|
|布局|common_ai_upload_consent|[1408](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1408)|命中|— / — · 1|
|布局|common_anonymous_bar_view|[1409](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1409)|命中|— / — · 0|
|布局|common_auto_optimize_button|[1410](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1410)|命中|— / — · 0|
|布局|common_bad_feedback_fragment|[1411](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1411)|命中|— / — · 0|
|布局|common_block_activity|[1412](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1412)|命中|— / — · 0|
|布局|common_bottom_selection_dialog|[1413](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1413)|命中|— / — · 0|
|布局|common_branch_dialog_placeholder|[1414](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1414)|命中|— / — · 0|
|布局|common_branch_dialog_selection|[1415](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1415)|命中|skip / — · 4|
|布局|common_card_dynamic_player_view|[1416](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1416)|命中|— / — · 34|
|布局|common_card_entry_view|[1417](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1417)|命中|— / — · 0|
|布局|common_card_view|[1418](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1418)|命中|rarity_mask、card_theme_name / — · 34|
|布局|common_card_view_backend|[1419](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1419)|命中|backend / — · 34|
|布局|common_chat_msg_exp_pop|[1420](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1420)|命中|— / — · 0|
|布局|common_chat_voice_bubble|[1421](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1421)|命中|— / — · 17|
|布局|common_circular_process_bar|[1422](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1422)|命中|— / — · 0|
|布局|common_confirm_bottom_sheet_dialog_fragment|[1423](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1423)|命中|— / — · 0|
|布局|common_confirm_dialog|[1424](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1424)|命中|— / — · 2|
|布局|common_container_activity_lyt|[1425](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1425)|命中|— / — · 0|
|布局|common_count_down_view|[1426](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1426)|命中|— / — · 2|
|布局|common_creator_info_card|[1427](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1427)|命中|— / — · 9|
|布局|common_dialog_desc|[1428](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1428)|命中|— / — · 0|
|布局|common_dialog_empty|[1429](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1429)|命中|— / — · 0|
|布局|common_dialog_prologues_guide|[1430](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1430)|命中|— / — · 2|
|布局|common_edit_column_item|[1431](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1431)|命中|— / — · 0|
|布局|common_emoji_chat_item_layout|[1432](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1432)|命中|— / — · 5|
|布局|common_emoji_chat_pan_layout|[1433](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1433)|命中|packTabBarContainer / — · 8|
|布局|common_emoji_suggest_view_layout|[1434](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1434)|命中|— / — · 2|
|布局|common_emoji_zoom_in_pop_layout|[1435](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1435)|命中|— / — · 0|
|布局|common_error_layout|[1436](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1436)|命中|— / — · 0|
|布局|common_expandable_flex_box_expand_view|[1437](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1437)|命中|— / — · 0|
|布局|common_feedback_input_list_item|[1438](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1438)|命中|— / — · 0|
|布局|common_feedback_list_item|[1439](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1439)|命中|— / — · 0|
|布局|common_feedback_list_npc_item|[1440](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1440)|命中|— / — · 1|
|布局|common_feedback_normal_item|[1441](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1441)|命中|lottieView / — · 5|
|布局|common_feedback_normal_item_horizontal|[1442](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1442)|命中|lottieView / — · 5|
|布局|common_feedback_simple_npc_view|[1443](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1443)|命中|— / — · 5|
|布局|common_feedback_title_list_item|[1444](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1444)|命中|— / — · 0|
|布局|common_float_notification_layout|[1445](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1445)|命中|— / — · 0|
|布局|common_fragment_coroutine|[1446](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1446)|命中|— / — · 0|
|布局|common_fragment_empty|[1447](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1447)|命中|— / — · 0|
|布局|common_fragment_lazy|[1448](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1448)|命中|— / — · 0|
|布局|common_gender_preference_select_dialog|[1449](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1449)|命中|— / — · 3|
|布局|common_gender_preference_select_item|[1450](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1450)|命中|— / — · 3|
|布局|common_gender_select_confirm_dialog|[1451](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1451)|命中|showGenderContainer / — · 7|
|布局|common_gender_select_dialog|[1452](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1452)|命中|— / — · 1|
|布局|common_guide_popup_window|[1453](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1453)|命中|— / — · 0|
|布局|common_iap_product_item_view|[1454](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1454)|命中|product_name_tv、origin_price_tv、promo_hint_tv / — · 19|
|布局|common_image_pager_view|[1455](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1455)|命中|tvImageCount、indicator / — · 9|
|布局|common_image_preview_foreground|[1456](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1456)|命中|— / — · 2|
|布局|common_indicator_item|[1457](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1457)|命中|— / — · 0|
|布局|common_infinite_loop_viewpager|[1458](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1458)|命中|— / — · 0|
|布局|common_info_bottom_dialog|[1459](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1459)|命中|— / — · 3|
|布局|common_info_double_button_dialog|[1460](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1460)|命中|closeIc、no_more_cb、link_tv / — · 10|
|布局|common_info_single_button_dialog|[1461](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1461)|命中|— / — · 1|
|布局|common_info_single_button_scroll_dialog|[1462](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1462)|命中|— / — · 1|
|布局|common_info_triple_button_dialog|[1463](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1463)|命中|— / — · 0|
|布局|common_input_dialog|[1464](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1464)|命中|confirm / — · 2|
|布局|common_input_fragment|[1465](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1465)|命中|— / — · 0|
|布局|common_layout_refresh_footer|[1466](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1466)|命中|— / — · 3|
|布局|common_level_tag_view|[1467](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1467)|命中|— / — · 0|
|布局|common_list_empty_item|[1468](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1468)|命中|commonListExtraTv / — · 20|
|布局|common_list_empty_item_top|[1469](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1469)|命中|— / — · 16|
|布局|common_list_item_layout|[1470](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1470)|命中|levelView、topTag、statusTv / — · 0|
|布局|common_list_loading_layout|[1471](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1471)|命中|— / — · 20|
|布局|common_list_multi_option_dialog|[1472](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1472)|命中|— / — · 0|
|布局|common_list_no_more_items_layout|[1473](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1473)|命中|— / — · 0|
|布局|common_list_no_network_item|[1474](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1474)|命中|— / — · 0|
|布局|common_list_simpleitems_layout|[1475](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1475)|命中|— / — · 0|
|布局|common_list_status_layout|[1476](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1476)|命中|— / — · 3|
|布局|common_load_list_layout|[1477](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1477)|命中|— / — · 0|
|布局|common_loading_dialog|[1478](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1478)|命中|commonSubtitleTv / — · 5|
|布局|common_login_hint_bar|[1479](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1479)|命中|— / — · 0|
|布局|common_menu_item_layout|[1480](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1480)|命中|divider、container_right、icon_right、lottieView / — · 18|
|布局|common_modify_msg|[1481](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1481)|命中|— / — · 0|
|布局|common_multi_selections_item_viewholder|[1482](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1482)|命中|redDot / — · 4|
|布局|common_multi_selections_panel_fragment|[1483](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1483)|命中|— / — · 4|
|布局|common_no_data_status_action_layout|[1484](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1484)|命中|— / — · 0|
|布局|common_not_interrupt_loading_view|[1485](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1485)|命中|— / — · 20|
|布局|common_notice_dialog_time_interval|[1486](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1486)|命中|— / — · 1|
|布局|common_npc_relationship_basic_info|[1487](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1487)|命中|— / — · 0|
|布局|common_npc_relationship_item|[1488](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1488)|命中|— / — · 2|
|布局|common_npc_selection_empty_vh|[1489](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1489)|命中|— / — · 0|
|布局|common_npc_selection_vh|[1490](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1490)|命中|— / — · 17|
|布局|common_npc_tag_view|[1491](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1491)|命中|— / — · 9|
|布局|common_num_badge_imageview|[1492](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1492)|命中|— / — · 4|
|布局|common_operation_view|[1493](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1493)|命中|— / — · 6|
|布局|common_option_input_item|[1494](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1494)|命中|— / — · 0|
|布局|common_option_list_item|[1495](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1495)|命中|— / — · 0|
|布局|common_permission_info_dialog|[1496](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1496)|命中|— / — · 0|
|布局|common_placeholder_item|[1497](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1497)|命中|holder_view / — · 0|
|布局|common_player_using_texture|[1498](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1498)|命中|— / — · 11|
|布局|common_plot_card_item|[1499](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1499)|命中|from_story、fromNovel / — · 20|
|布局|common_plot_story_tag_view|[1500](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1500)|命中|— / — · 6|
|布局|common_plot_story_tag_view_stub|[1501](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1501)|命中|— / — · 10|
|布局|common_popup_menu_layout|[1502](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1502)|命中|— / — · 18|
|布局|common_preview_video_fragment|[1503](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1503)|命中|blockContainer / — · 1|
|布局|common_privacy_hint_activity_layout|[1504](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1504)|命中|request_permission_view / — · 1|
|布局|common_product_count_change_dialog|[1505](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1505)|命中|— / — · 2|
|布局|common_progress_dialog|[1506](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1506)|命中|— / — · 1|
|布局|common_push_leading_dialog|[1507](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1507)|命中|— / — · 0|
|布局|common_retry_view|[1508](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1508)|命中|— / — · 36|
|布局|common_rewards_entrance_card|[1509](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1509)|命中|— / — · 0|
|布局|common_rewards_entrance_card_single|[1510](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1510)|命中|common_card_stroke / — · 0|
|布局|common_save_image_guide_layout|[1511](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1511)|命中|— / — · 0|
|布局|common_save_image_layout|[1512](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1512)|命中|— / — · 1|
|布局|common_screenshot_placeholder_fragment|[1513](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1513)|命中|— / — · 0|
|布局|common_search_similar_layout|[1514](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1514)|命中|fl_expand_content / — · 8|
|布局|common_select_menu_expand_options|[1515](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1515)|命中|— / — · 0|
|布局|common_select_menu_spinner_item|[1516](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1516)|命中|— / — · 5|
|布局|common_select_tag_item|[1517](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1517)|命中|— / — · 0|
|布局|common_selection_dialog|[1518](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1518)|命中|— / — · 1|
|布局|common_selection_item_simple|[1519](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1519)|命中|— / — · 2|
|布局|common_server_error_view|[1520](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1520)|命中|— / — · 0|
|布局|common_sexy_scrollable_indicator|[1521](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1521)|命中|— / — · 0|
|布局|common_share_preview_image_bitmap|[1522](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1522)|命中|— / — · 2|
|布局|common_sketch_activity_layout|[1523](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1523)|命中|— / — · 6|
|布局|common_slide_bar_entrance_view|[1524](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1524)|命中|redDotIv / — · 2|
|布局|common_state_image_view_layout|[1525](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1525)|命中|state_icon_layout、state_progress_bar、state_icon、state_text / — · 25|
|布局|common_statefull_image_view|[1526](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1526)|命中|progress_overlay、progress、retry / — · 10|
|布局|common_status_view_layout|[1527](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1527)|命中|— / — · 15|
|布局|common_tab_bar_page_layout|[1528](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1528)|命中|— / — · 5|
|布局|common_teen_line_view|[1529](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1529)|命中|— / — · 2|
|布局|common_title_layout|[1530](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1530)|命中|title_icon_pag、titleSubNameLyt / — · 10|
|布局|common_toast_layout|[1531](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1531)|命中|— / — · 0|
|布局|common_verify_dialog|[1532](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1532)|命中|— / — · 0|
|布局|common_verify_link_item|[1533](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1533)|命中|— / — · 0|
|布局|common_view_player_surface|[1534](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1534)|命中|player_view / — · 5|
|布局|common_view_player_texture|[1535](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1535)|命中|player_view / — · 5|
|布局|common_view_sound_play_lite|[1536](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1536)|命中|errorIc、loadingIc、voicePlayingLottieBtn、loadingTv / — · 12|
|布局|common_voice_bubble_layout|[1537](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1537)|命中|— / — · 9|
|布局|common_voyage_iap_item|[1538](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1538)|命中|top_tip、select_corner / — · 7|
|布局|common_widgets_like_button|[1539](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1539)|命中|— / — · 1|
|布局|common_ws_debug_item|[1540](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1540)|命中|— / — · 3|
|布局|common_ws_debug_pannel|[1541](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1541)|命中|— / — · 3|
|布局|contact_search_activity|[1547](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1547)|命中|deleteIv / — · 1|
|布局|contact_search_detail_activity|[1548](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1548)|命中|deleteIv / — · 8|
|布局|contact_search_detail_list_fragment|[1549](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1549)|命中|— / — · 0|
|布局|contact_search_empty_vh|[1550](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1550)|命中|— / — · 0|
|布局|contact_search_result_fragment|[1551](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1551)|命中|— / — · 0|
|布局|contact_search_sqaure_fragment|[1552](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1552)|命中|— / — · 3|
|布局|contact_search_sug_item|[1553](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1553)|命中|icon / — · 0|
|布局|conversation_benefit_ad_fragment|[1559](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1559)|命中|— / — · 2|
|布局|conversation_benefit_card_diamond_item|[1560](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1560)|命中|— / — · 5|
|布局|conversation_benefit_card_simple_item|[1561](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1561)|命中|— / — · 3|
|布局|conversation_benefit_card_vip_item|[1562](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1562)|命中|promoTag / — · 6|
|布局|conversation_benefit_custom_layout|[1563](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1563)|命中|— / — · 0|
|布局|conversation_benefit_dialog_fragment|[1564](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1564)|命中|vipProBg、levelBg、diamondBg、iapBg、adVideoBg、voyageBg、rewardsContainer、offerwallBannerLyt、benefitInviteEntrance、tabLayout、singleTabTitleTv、tabLayoutScrollTipIc / — · 69|
|布局|conversation_benefit_dialog_fragment_diamond_ad|[1565](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1565)|命中|vipProBg、levelBg、diamondBg、iapBg、adVideoBg、voyageBg、rewardsContainer、offerwallBannerLyt、benefitInviteEntrance、tabLayout、singleTabTitleTv、tabLayoutScrollTipIc / — · 69|
|布局|conversation_benefit_diamond_ad_fragment|[1566](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1566)|命中|— / — · 0|
|布局|conversation_benefit_diamond_pay_info_fragment|[1567](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1567)|命中|— / — · 3|
|布局|conversation_benefit_iap_diamond_fragment|[1568](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1568)|命中|— / — · 2|
|布局|conversation_benefit_level_info_fragment|[1569](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1569)|命中|retry、honor_level / — · 13|
|布局|conversation_benefit_vip_pro_info_fragment|[1570](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1570)|命中|payTypeChoose、alipay_badge_container / — · 12|
|布局|conversation_benefit_voyage_benefit_info_item|[1571](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1571)|命中|— / — · 2|
|布局|conversation_benefit_voyage_info_fragment|[1572](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1572)|命中|— / — · 2|
|布局|crystal_fragment|[1578](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1578)|命中|wallet_main_container、crystal_empty_container / — · 2|
|布局|crystal_record_item|[1579](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1579)|命中|transaction_record_item_first_info_desc、transaction_record_item_amount_desc、transaction_record_item_amount_tv_refund / — · 25|
|布局|custom_dialog|[1585](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1585)|命中|— / — · 0|
|布局|data_manager_option_item|[1591](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1591)|命中|— / — · 0|
|布局|data_manager_text_item|[1592](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1592)|命中|action_text / — · 0|
|布局|debug_clickable_text_item|[1598](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1598)|命中|— / — · 0|
|布局|default_target_cover_layout|[1604](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1604)|命中|— / — · 5|
|布局|design_bottom_navigation_item|[1610](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1610)|命中|— / navigation_bar_item_large_label_view · 0|
|布局|design_bottom_sheet_dialog|[1611](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1611)|命中|— / — · 0|
|布局|design_layout_snackbar|[1612](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1612)|命中|— / — · 0|
|布局|design_layout_snackbar_include|[1613](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1613)|命中|snackbar_action / — · 0|
|布局|design_layout_tab_icon|[1614](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1614)|命中|— / — · 0|
|布局|design_layout_tab_text|[1615](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1615)|命中|— / — · 0|
|布局|design_menu_item_action_area|[1616](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1616)|命中|— / — · 0|
|布局|design_navigation_item|[1617](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1617)|命中|— / — · 0|
|布局|design_navigation_item_header|[1618](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1618)|命中|— / — · 0|
|布局|design_navigation_item_separator|[1619](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1619)|命中|— / — · 0|
|布局|design_navigation_item_subheader|[1620](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1620)|命中|— / — · 0|
|布局|design_navigation_menu|[1621](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1621)|命中|— / — · 0|
|布局|design_navigation_menu_item|[1622](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1622)|命中|— / — · 0|
|布局|design_text_input_end_icon|[1623](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1623)|命中|— / — · 0|
|布局|design_text_input_start_icon|[1624](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1624)|命中|— / — · 0|
|布局|dev_loading_view|[1630](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1630)|命中|— / — · 0|
|布局|dialog_gem_info_bottom_sheet|[1636](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1636)|命中|— / — · 0|
|布局|dialog_web_bottom_sheet|[1637](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1637)|命中|— / — · 0|
|布局|dt_dialog_time_picker|[1643](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1643)|命中|tv_title / — · 4|
|布局|dt_dialog_week_picker|[1644](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1644)|命中|tv_title / — · 2|
|布局|dt_layout_date_picker|[1645](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1645)|命中|— / — · 0|
|布局|dt_layout_date_picker_globalization|[1646](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1646)|命中|— / — · 0|
|布局|dt_number_picker_material|[1647](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1647)|命中|— / np__numberpicker_input · 0|
|布局|ef_activity_image_picker|[1653](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1653)|命中|— / — · 0|
|布局|ef_fragment_image_picker|[1654](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1654)|命中|tv_empty_images、progress_bar / — · 6|
|布局|ef_imagepicker_item_folder|[1655](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1655)|命中|— / — · 0|
|布局|ef_imagepicker_item_image|[1656](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1656)|命中|ef_item_file_type_indicator / — · 2|
|布局|ef_imagepicker_toolbar|[1657](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1657)|命中|— / — · 0|
|布局|ef_imagepikcer_snackbar|[1658](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1658)|命中|— / — · 0|
|布局|em_simple_notification|[1664](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1664)|命中|em_bigview_imageView、em_bigview_TextView / — · 0|
|布局|exo_legacy_player_control_view|[1670](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1670)|命中|exo_live_container / — · 0|
|布局|exo_list_divider|[1671](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1671)|命中|— / — · 0|
|布局|exo_player_control_ffwd_button|[1672](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1672)|命中|— / — · 0|
|布局|exo_player_control_rewind_button|[1673](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1673)|命中|— / — · 0|
|布局|exo_player_control_view|[1674](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1674)|命中|— / exo_extra_controls_scroll_view · 0|
|布局|exo_player_view|[1675](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1675)|命中|— / — · 0|
|布局|exo_styled_player_control_ffwd_button|[1676](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1676)|命中|— / — · 0|
|布局|exo_styled_player_control_rewind_button|[1677](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1677)|命中|— / — · 0|
|布局|exo_styled_player_control_view|[1678](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1678)|命中|— / exo_extra_controls_scroll_view · 0|
|布局|exo_styled_player_view|[1679](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1679)|命中|— / — · 0|
|布局|exo_styled_settings_list|[1680](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1680)|命中|— / — · 0|
|布局|exo_styled_settings_list_item|[1681](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1681)|命中|— / — · 0|
|布局|exo_styled_sub_settings_list_item|[1682](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1682)|命中|— / exo_check · 0|
|布局|exo_track_selection_dialog|[1683](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1683)|命中|— / — · 0|
|布局|exp_up_pop_view|[1689](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1689)|命中|— / — · 0|
|布局|expand_button|[1695](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1695)|命中|— / — · 0|
|布局|feed_age_setting_dialog_fragment|[1701](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1701)|命中|— / — · 0|
|布局|feed_chat_following_list_item|[1702](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1702)|命中|— / — · 0|
|布局|feed_chat_fragment|[1703](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1703)|命中|guideRecommendMessage、right_swipe_guide、right_swipe_guide_v3、right_swipe_guide_v4、homeSearchEntrance、feedFlipper、talkie_teen_entrance / — · 7|
|布局|feed_container|[1704](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1704)|命中|homeSearchEntrance、talkie_teen_entrance / — · 7|
|布局|feed_fragment_v2|[1705](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1705)|命中|— / — · 4|
|布局|feed_guide_create_npc_layout|[1706](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1706)|命中|— / — · 18|
|布局|feed_highlight_activity|[1707](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1707)|命中|— / — · 1|
|布局|feed_highlight_cast_member|[1708](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1708)|命中|— / — · 59|
|布局|feed_highlight_comment_sheet|[1709](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1709)|命中|— / — · 2|
|布局|feed_highlight_creator|[1710](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1710)|命中|creatorMore、creatorAiMark、creatorBar、creatorRemake、creatorStatus、creatorConfigure、creatorConfigureReward、creatorPublish、creatorPublishReward、creatorCommentBar / — · 26|
|布局|feed_highlight_creator_editor|[1711](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1711)|命中|editorShowPromptRow、editorTime / — · 26|
|布局|feed_highlight_detail|[1712](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1712)|命中|— / — · 22|
|布局|feed_highlight_fragment|[1713](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1713)|命中|recommendations、pagination、guide、referenceWish / — · 22|
|布局|feed_highlight_item|[1714](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1714)|命中|imageBackdrop、buffering、generating、play、heart、mediaRetry、cast、generalBadge、creatorTemplate、feedbackSlot、wishPanel、reference、unlock / — · 91|
|布局|feed_highlight_rail|[1715](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1715)|命中|unlockAll、loading、message、loadMore / — · 22|
|布局|feed_highlight_rail_item|[1716](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1716)|命中|badge、locked、generalBadge、wishMeta、wishMaking、wishTip / — · 23|
|布局|feed_highlight_report_sheet|[1717](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1717)|命中|retry / — · 24|
|布局|feed_highlight_sheet_container|[1718](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1718)|命中|— / — · 0|
|布局|feed_personal_interest_collection_layout|[1719](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1719)|命中|loadingView / — · 1|
|布局|feed_recommend_msg_guide|[1720](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1720)|命中|— / — · 1|
|布局|feed_right_swipe_drag_guide|[1721](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1721)|命中|— / — · 16|
|布局|feed_right_swipe_drag_guide_final|[1722](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1722)|命中|— / — · 0|
|布局|feed_right_swipe_guide|[1723](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1723)|命中|— / — · 16|
|布局|feed_right_swipe_page_rotation_guide|[1724](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1724)|命中|— / — · 16|
|布局|feed_sub_tab_layout|[1725](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1725)|命中|badge / — · 0|
|布局|feed_tab_comprehensive_fragment|[1726](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1726)|命中|water_fall_sub_tab_layout、gender_container / — · 5|
|布局|feed_tab_gender_select_item|[1727](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1727)|命中|— / — · 0|
|布局|feed_tab_gender_select_view|[1728](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1728)|命中|— / — · 5|
|布局|feed_tab_list_fragment|[1729](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1729)|命中|createPostView、talkie_teen_entrance / — · 9|
|布局|feed_tab_xingruo_fragment|[1730](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1730)|命中|— / — · 0|
|布局|feed_vibe_app_layout|[1731](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1731)|命中|— / — · 0|
|布局|feed_view_flipper|[1732](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1732)|命中|— / — · 2|
|布局|feed_view_item_flipper|[1733](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1733)|命中|— / — · 2|
|布局|feed_water_fall_group_item|[1734](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1734)|命中|— / — · 0|
|布局|feed_water_fall_item_mask|[1735](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1735)|命中|— / — · 0|
|布局|feed_water_fall_list_fragment|[1736](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1736)|命中|loadingLyt、retryLyt、emptyLyt / — · 18|
|布局|feed_water_fall_long_click_pop|[1737](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1737)|命中|— / — · 18|
|布局|feed_water_fall_memory_content|[1738](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1738)|命中|— / — · 0|
|布局|feed_water_fall_memory_item|[1739](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1739)|命中|— / — · 0|
|布局|feed_water_fall_npc_item|[1740](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1740)|命中|type_icon / — · 9|
|布局|feed_water_fall_promotion_card_item|[1741](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1741)|命中|close_btn / — · 2|
|布局|feed_water_fall_sub_tab_custom_layout|[1742](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1742)|命中|tab_arrow_to_expand、tab_arrow_to_fold / — · 0|
|布局|feed_water_fall_tool_item|[1743](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1743)|命中|— / — · 3|
|布局|feed_water_post_article|[1744](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1744)|命中|— / — · 4|
|布局|feed_water_post_memory_item_binder|[1745](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1745)|命中|— / — · 8|
|布局|feed_water_post_pic_item|[1746](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1746)|命中|type_icon / — · 8|
|布局|feed_water_post_text_item|[1747](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1747)|命中|— / — · 1|
|布局|fps_view|[1753](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1753)|命中|— / — · 0|
|布局|fragment_image|[1759](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1759)|命中|loadingLayout、imageCoverLayout / — · 6|
|布局|fragment_side_drawer|[1760](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1760)|命中|error_message_layout、why_this_ad_layout / — · 0|
|布局|fragment_user_creator|[1761](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1761)|命中|— / — · 2|
|布局|fragment_user_master_avatar_manage|[1762](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1762)|命中|— / — · 3|
|布局|fragment_user_role_setting|[1763](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1763)|命中|TvEditAddon、LayoutGlobalPersona、LayoutNpcPersona / — · 17|
|布局|gem_invalid_record_fragment|[1769](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1769)|命中|— / — · 0|
|布局|hwpush_trans_activity|[1775](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1775)|命中|— / — · 0|
|布局|hybrid_chat_page|[1781](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1781)|命中|— / — · 0|
|布局|iap_fragment|[1787](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1787)|命中|rewards_container、rewards_entrance、iap_invite_entrance、gift_pack_container、gift_pack_indicator、subscription_view、alipay_badge_container、info_iv / — · 18|
|布局|image_crop_fragment|[1793](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1793)|命中|— / — · 15|
|布局|image_frame|[1794](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1794)|命中|— / — · 0|
|布局|ime_base_split_test_activity|[1800](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1800)|命中|— / — · 0|
|布局|ime_secondary_split_test_activity|[1801](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1801)|命中|— / — · 0|
|布局|index_view|[1807](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1807)|命中|— / — · 0|
|布局|item_chat_gate_privilege|[1813](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1813)|命中|— / — · 11|
|布局|item_cost_issue|[1814](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1814)|命中|— / — · 0|
|布局|item_side_bar_chat_persona|[1815](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1815)|命中|iv_add_icon / — · 0|
|布局|item_user_master_avatar|[1816](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1816)|命中|— / — · 0|
|布局|ksad_activity_ad_land_page|[1822](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1822)|命中|ksad_video_container、ksad_ad_land_page_native、ksad_right_close / — · 0|
|布局|ksad_activity_ad_video_webview|[1823](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1823)|命中|— / — · 0|
|布局|ksad_activity_ad_webview|[1824](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1824)|命中|ksad_reward_land_page_open_tip、ksad_video_webview_h5auth、ksad_web_reward_task_layout、ksad_js_tk_back_dialog / — · 0|
|布局|ksad_activity_apk_info_landscape|[1825](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1825)|命中|— / — · 0|
|布局|ksad_activity_feed_download|[1826](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1826)|命中|— / — · 0|
|布局|ksad_activity_fullscreen_native|[1827](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1827)|命中|ksad_blur_video_cover、ksad_ad_label_play_bar、ksad_video_play_bar_h5、ksad_play_web_card_webView、ksad_reward_order_card、ksad_play_detail_top_toolbar、ksad_web_card_container · 0|
|布局|ksad_activity_fullscreen_tk|[1828](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1828)|命中|ksad_playable_webview / — · 0|
|布局|ksad_activity_fullscreen_video_legacy|[1829](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1829)|命中|ksad_blur_video_cover、ksad_ad_label_play_bar、ksad_video_play_bar_h5、ksad_play_web_card_webView、ksad_reward_order_card、ksad_play_detail_top_toolbar、ksad_web_card_container · 0|
|布局|ksad_activity_land_page_horizontal|[1830](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1830)|命中|ksad_video_container、ksad_ad_land_page_native、ksad_right_close / — · 0|
|布局|ksad_activity_landpage|[1831](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1831)|命中|— / — · 0|
|布局|ksad_activity_merchant|[1832](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1832)|命中|— / — · 0|
|布局|ksad_activity_playable|[1833](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1833)|命中|— / — · 0|
|布局|ksad_activity_preview_topbar|[1834](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1834)|命中|— / — · 0|
|布局|ksad_activity_reward_neo|[1835](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1835)|命中|ksad_js_reward_card、ksad_playable_webview / — · 0|
|布局|ksad_activity_reward_neo_native|[1836](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1836)|命中|ksad_blur_video_cover、ksad_ad_label_play_bar、ksad_video_play_bar_h5、ksad_play_web_card_webView、ksad_reward_order_card、ksad_play_detail_top_toolbar、ksad_blur_end_cover、ksa · 0|
|布局|ksad_activity_reward_preview|[1837](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1837)|命中|ksad_reward_preview_hand_slide_container / — · 0|
|布局|ksad_activity_reward_test|[1838](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1838)|命中|— / — · 0|
|布局|ksad_activity_reward_video_legacy|[1839](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1839)|命中|ksad_blur_video_cover、ksad_ad_label_play_bar、ksad_video_play_bar_h5、ksad_play_web_card_webView、ksad_reward_order_card、ksad_play_detail_top_toolbar、ksad_blur_end_cover、ksa · 0|
|布局|ksad_activity_simple_ad_webview|[1840](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1840)|命中|— / — · 0|
|布局|ksad_activity_single_fragment|[1841](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1841)|命中|— / — · 0|
|布局|ksad_activity_title_bar|[1842](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1842)|命中|— / — · 0|
|布局|ksad_ad_land_page_native|[1843](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1843)|命中|ksad_land_page_logo、ksad_compliance_view / — · 0|
|布局|ksad_ad_landingpage_layout|[1844](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1844)|命中|— / — · 0|
|布局|ksad_ad_web_card_layout|[1845](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1845)|命中|— / — · 0|
|布局|ksad_app_score|[1846](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1846)|命中|— / — · 0|
|布局|ksad_author_icon|[1847](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1847)|命中|ksad_fans_hot_icon / — · 0|
|布局|ksad_auto_close|[1848](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1848)|命中|ksad_auto_close_text / — · 0|
|布局|ksad_banner_base|[1849](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1849)|命中|— / — · 0|
|布局|ksad_banner_item|[1850](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1850)|命中|— / — · 0|
|布局|ksad_banner_item_land|[1851](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1851)|命中|— / — · 0|
|布局|ksad_card_tips|[1852](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1852)|命中|— / — · 0|
|布局|ksad_common_app_card|[1853](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1853)|命中|ksad_common_app_card_root、ksad_common_app_desc2 / — · 0|
|布局|ksad_common_app_card_land|[1854](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1854)|命中|ksad_common_app_card_root、ksad_common_app_desc / — · 0|
|布局|ksad_content_alliance_toast|[1855](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1855)|命中|— / — · 0|
|布局|ksad_content_alliance_toast_2|[1856](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1856)|命中|— / — · 0|
|布局|ksad_content_alliance_toast_light|[1857](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1857)|命中|— / — · 0|
|布局|ksad_custom_custom_view|[1858](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1858)|命中|— / — · 0|
|布局|ksad_datail_webview_container|[1859](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1859)|命中|ksad_web_tip_bar / — · 0|
|布局|ksad_detail_webview|[1860](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1860)|命中|— / — · 0|
|布局|ksad_download_dialog_layout|[1861](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1861)|命中|— / — · 0|
|布局|ksad_download_progress_bar|[1862](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1862)|命中|— / — · 0|
|布局|ksad_download_progress_biserial_layout|[1863](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1863)|命中|ksad_progress_bar / — · 0|
|布局|ksad_download_progress_layout|[1864](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1864)|命中|ksad_progress_bar / — · 0|
|布局|ksad_download_progress_novel_layout|[1865](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1865)|命中|ksad_progress_bar / — · 0|
|布局|ksad_draw_actionbar_live_base|[1866](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1866)|命中|ksad_draw_origin_live_base1、ksad_draw_live_kwai_logo / — · 0|
|布局|ksad_draw_actionbar_live_shop|[1867](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1867)|命中|— / — · 0|
|布局|ksad_draw_ad_live_layout|[1868](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1868)|命中|ksad_draw_live_frame_bg、ksad_draw_live_end、ksad_compliance_view / — · 0|
|布局|ksad_draw_author_end_icon|[1869](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1869)|命中|— / — · 0|
|布局|ksad_draw_author_icon|[1870](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1870)|命中|— / — · 0|
|布局|ksad_draw_card_app|[1871](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1871)|命中|ksad_card_app_score_container、ksad_card_app_score、ksad_card_app_download_count / — · 0|
|布局|ksad_draw_card_h5|[1872](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1872)|命中|— / — · 0|
|布局|ksad_draw_download_bar|[1873](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1873)|命中|— / — · 0|
|布局|ksad_draw_layout|[1874](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1874)|命中|ksad_video_fail_tip、ksad_video_control_button、ksad_ad_normal_title、ksad_ad_normal_convert_btn、ksad_ad_light_convert_btn、ksad_card_app_container、ksad_card_h5_container、ksa · 0|
|布局|ksad_draw_live_end_card|[1875](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1875)|命中|— / — · 0|
|布局|ksad_draw_tk_layout|[1876](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1876)|命中|ksad_draw_tk_container / — · 0|
|布局|ksad_draw_video_tailframe|[1877](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1877)|命中|ksad_app_container、ksad_app_score、ksad_h5_container / — · 0|
|布局|ksad_endcard_close_view|[1878](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1878)|命中|ksad_ad_endcard_second、ksad_ad_endcard_line / — · 0|
|布局|ksad_feed_app_download|[1879](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1879)|命中|— / — · 0|
|布局|ksad_feed_app_download_novel|[1880](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1880)|命中|— / — · 0|
|布局|ksad_feed_biserial_image|[1881](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1881)|命中|ksad_app_desc、ksad_compliance_view / — · 0|
|布局|ksad_feed_biserial_video|[1882](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1882)|命中|ksad_live_end_bg_mantle、ksad_live_end_text、ksad_app_desc、ksad_compliance_view / — · 0|
|布局|ksad_feed_label_dislike|[1883](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1883)|命中|— / — · 0|
|布局|ksad_feed_novel_regular_image|[1884](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1884)|命中|ksad_ad_desc、ksad_h5_desc / — · 0|
|布局|ksad_feed_novel_regular_video|[1885](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1885)|命中|ksad_live_end_bg_mantle、ksad_live_end_text、ksad_ad_desc、ksad_h5_desc / — · 0|
|布局|ksad_feed_open_biserial_h5|[1886](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1886)|命中|ksad_h5_desc / — · 0|
|布局|ksad_feed_open_h5|[1887](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1887)|命中|— / — · 0|
|布局|ksad_feed_shake|[1888](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1888)|命中|— / ksad_feed_shake_bg、ksad_feed_shake_icon · 0|
|布局|ksad_feed_text_above_group_image|[1889](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1889)|命中|— / — · 0|
|布局|ksad_feed_text_above_image|[1890](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1890)|命中|ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view / — · 0|
|布局|ksad_feed_text_above_video|[1891](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1891)|命中|ksad_live_end_bg_mantle、ksad_live_end_text、ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view / — · 0|
|布局|ksad_feed_text_below_image|[1892](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1892)|命中|ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view / — · 0|
|布局|ksad_feed_text_below_video|[1893](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1893)|命中|ksad_live_end_bg_mantle、ksad_live_end_text、ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view / — · 0|
|布局|ksad_feed_text_immerse_image|[1894](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1894)|命中|ksad_compliance_view / — · 0|
|布局|ksad_feed_text_left_image|[1895](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1895)|命中|ksad_compliance_view / — · 0|
|布局|ksad_feed_text_right_image|[1896](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1896)|命中|ksad_compliance_view / — · 0|
|布局|ksad_feed_tkview|[1897](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1897)|命中|— / — · 0|
|布局|ksad_feed_video|[1898](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1898)|命中|ksad_video_text_below_action_icon_layout / ksad_video_control_fullscreen_container · 0|
|布局|ksad_feed_video_palyer_controller|[1899](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1899)|命中|ksad_video_network_unavailable、ksad_video_complete_app_container、ksad_video_complete_h5_container、ksad_video_error_container / — · 0|
|布局|ksad_feed_webview|[1900](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1900)|命中|ksad_live_end_bg_mantle、ksad_video_immerse_text_container、ksad_video_immerse_text、ksad_web_bottom_card_webView / ksad_feed_ad_video_container · 0|
|布局|ksad_fullscreen_detail_top_toolbar|[1901](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1901)|命中|ksad_detail_call_btn、ksad_top_toolbar_close_tip、ksad_skip_icon / — · 0|
|布局|ksad_fullscreen_end_top_toolbar|[1902](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1902)|命中|ksad_end_left_call_btn、ksad_end_right_call_btn、ksad_end_close_btn / — · 0|
|布局|ksad_half_bottom_dialog_fragment|[1903](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1903)|命中|— / — · 0|
|布局|ksad_half_container_dialog_fragment|[1904](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1904)|命中|— / — · 0|
|布局|ksad_hand_slide|[1905](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1905)|命中|— / — · 0|
|布局|ksad_image_player_sweep|[1906](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1906)|命中|— / — · 0|
|布局|ksad_install_dialog|[1907](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1907)|命中|— / — · 0|
|布局|ksad_install_tips|[1908](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1908)|命中|— / — · 0|
|布局|ksad_install_tips_bottom|[1909](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1909)|命中|— / — · 0|
|布局|ksad_interstitial|[1910](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1910)|命中|ksad_interstitial_video_blur、ksad_interstitial_native、ksad_compliance_view、ksad_tk_view / — · 0|
|布局|ksad_interstitial_aggregate_manual_tips|[1911](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1911)|命中|— / — · 0|
|布局|ksad_interstitial_download|[1912](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1912)|命中|ksad_product_price / — · 0|
|布局|ksad_interstitial_exit_intercept_dialog|[1913](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1913)|命中|— / — · 0|
|布局|ksad_interstitial_left_slide_to_next|[1914](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1914)|命中|— / — · 0|
|布局|ksad_interstitial_multi_ad|[1915](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1915)|命中|ksad_manual_tips_view、ksad_multi_ad_indicator / — · 0|
|布局|ksad_interstitial_native|[1916](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1916)|命中|— / — · 0|
|布局|ksad_interstitial_native_above|[1917](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1917)|命中|— / — · 0|
|布局|ksad_interstitial_native_element|[1918](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1918)|命中|ksad_interstitial_count_down、ksad_interstitial_tail_frame、ksad_interstitial_playable_timer、ksad_interstitial_play_end、ksad_interstitial_close_outer / — · 0|
|布局|ksad_interstitial_right_slide_to_return|[1919](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1919)|命中|— / — · 0|
|布局|ksad_interstitial_toast_layout|[1920](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1920)|命中|— / — · 0|
|布局|ksad_layout_splash_slideview|[1921](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1921)|命中|— / — · 0|
|布局|ksad_live_comment_edit_layout|[1922](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1922)|命中|comment_edit_root、ksad_comment_edit_count / — · 0|
|布局|ksad_live_comments_layout|[1923](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1923)|命中|ksad_live_history_comment_tip_container_view / — · 0|
|布局|ksad_live_origin_dialog|[1924](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1924)|命中|ksad_live_subscribe_dialog_btn_close / — · 0|
|布局|ksad_live_play_fragment_layout|[1925](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1925)|命中|ksad_live_ad_container / — · 0|
|布局|ksad_live_simple_list_item|[1926](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1926)|命中|— / — · 0|
|布局|ksad_live_subscribe_card|[1927](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1927)|命中|ksad_reward_live_subscribe_root / — · 0|
|布局|ksad_live_subscribe_dialog|[1928](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1928)|命中|ksad_live_subscribe_dialog_content_txt / — · 0|
|布局|ksad_live_subscribe_end_dialog|[1929](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1929)|命中|— / — · 0|
|布局|ksad_live_system_notice_item|[1930](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1930)|命中|— / — · 0|
|布局|ksad_logo_layout|[1931](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1931)|命中|— / — · 0|
|布局|ksad_merchant_landing_view|[1932](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1932)|命中|ksad_kwad_web_title_bar / — · 0|
|布局|ksad_native_live_layout|[1933](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1933)|命中|— / — · 0|
|布局|ksad_native_rotate_layout|[1934](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1934)|命中|— / — · 0|
|布局|ksad_native_tk_card_layout|[1935](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1935)|命中|— / ksad_native_tk_container · 0|
|布局|ksad_native_video_layout|[1936](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1936)|命中|ksad_video_network_unavailable、ksad_data_flow_container、ksad_video_error_container、ksad_video_complete_app_container、ksad_video_complete_h5_container / — · 0|
|布局|ksad_no_title_common_dialog_content_layout|[1937](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1937)|命中|— / — · 0|
|布局|ksad_notification_download_completed|[1938](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1938)|命中|— / — · 0|
|布局|ksad_notification_download_progress_with_control|[1939](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1939)|命中|— / — · 0|
|布局|ksad_notification_download_progress_without_control|[1940](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1940)|命中|— / — · 0|
|布局|ksad_only_view|[1941](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1941)|命中|— / — · 0|
|布局|ksad_play_card_default_info|[1942](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1942)|命中|— / — · 0|
|布局|ksad_playable_end_info|[1943](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1943)|命中|ksad_playabale_end_card、ksad_playabale_end_blur_img / — · 0|
|布局|ksad_playable_pre_tips|[1944](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1944)|命中|ksad_playable_pre_tips_root / — · 0|
|布局|ksad_promote_ad_click|[1945](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1945)|命中|— / ksad_outside_circle、ksad_inside_circle · 0|
|布局|ksad_push_ad_container|[1946](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1946)|命中|— / — · 0|
|布局|ksad_reward_actionbar_live_shop|[1947](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1947)|命中|— / — · 0|
|布局|ksad_reward_actionbar_origin_live_base|[1948](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1948)|命中|ksad_reward_origin_live_base1、ksad_reward_live_kwai_logo / — · 0|
|布局|ksad_reward_apk_info_card|[1949](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1949)|命中|ksad_reward_apk_info_card_native_container、ksad_reward_apk_info_card_h5 / — · 0|
|布局|ksad_reward_apk_info_card_native|[1950](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1950)|命中|ksad_reward_apk_info_desc_2 / — · 0|
|布局|ksad_reward_apk_info_card_tag_item|[1951](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1951)|命中|— / — · 0|
|布局|ksad_reward_apk_info_card_tag_white_item|[1952](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1952)|命中|— / — · 0|
|布局|ksad_reward_coupon_dialog|[1953](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1953)|命中|— / — · 0|
|布局|ksad_reward_demo|[1954](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1954)|命中|— / — · 0|
|布局|ksad_reward_detail_top_toolbar|[1955](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1955)|命中|ksad_detail_reward_icon、ksad_detail_call_btn、ksad_top_toolbar_close_tip、ksad_detail_close_btn / — · 0|
|布局|ksad_reward_end_top_toolbar|[1956](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1956)|命中|ksad_end_reward_icon_layout、ksad_end_reward_icon、ksad_end_left_call_btn、ksad_end_right_call_btn、ksad_end_close_btn / — · 0|
|布局|ksad_reward_jinniu_dialog|[1957](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1957)|命中|— / — · 0|
|布局|ksad_reward_jinniu_end|[1958](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1958)|命中|ksad_reward_jinniu_end_card_root / — · 0|
|布局|ksad_reward_live_end_page|[1959](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1959)|命中|— / — · 0|
|布局|ksad_reward_live_end_page_landscape|[1960](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1960)|命中|— / — · 0|
|布局|ksad_reward_order_card|[1961](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1961)|命中|ksad_reward_order_root / — · 0|
|布局|ksad_reward_order_card_coupon|[1962](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1962)|命中|— / — · 0|
|布局|ksad_reward_order_dialog|[1963](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1963)|命中|— / — · 0|
|布局|ksad_reward_order_end_dialog|[1964](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1964)|命中|— / — · 0|
|布局|ksad_reward_order_jinniu|[1965](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1965)|命中|ksad_reward_jinniu_root / — · 0|
|布局|ksad_reward_playend_native|[1966](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1966)|命中|ksad_video_tail_frame / — · 0|
|布局|ksad_reward_task_dialog_dash|[1967](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1967)|命中|— / — · 0|
|布局|ksad_reward_task_launch_app_dialog|[1968](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1968)|命中|— / — · 0|
|布局|ksad_reward_task_step_item_checked|[1969](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1969)|命中|— / — · 0|
|布局|ksad_reward_task_step_item_unchecked|[1970](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1970)|命中|— / — · 0|
|布局|ksad_reward_time_close_dialog|[1971](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1971)|命中|— / — · 0|
|布局|ksad_reward_video_area|[1972](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1972)|命中|ksad_right_area_webview / — · 0|
|布局|ksad_seconed_confirm_dialog_layout|[1973](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1973)|命中|— / — · 0|
|布局|ksad_shake_center|[1974](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1974)|命中|— / — · 0|
|布局|ksad_shake_tips_title|[1975](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1975)|命中|— / — · 0|
|布局|ksad_skip_view|[1976](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1976)|命中|— / — · 0|
|布局|ksad_slide_backup_layout|[1977](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1977)|命中|— / — · 0|
|布局|ksad_slide_detail_top_layout|[1978](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1978)|命中|— / — · 0|
|布局|ksad_splash_action_native|[1979](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1979)|命中|— / — · 0|
|布局|ksad_splash_bottom_view|[1980](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1980)|命中|— / — · 0|
|布局|ksad_splash_end_card_area|[1981](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1981)|命中|ksad_ad_btn_sub_title / — · 0|
|布局|ksad_splash_end_card_area_land|[1982](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1982)|命中|ksad_ad_btn_sub_title / — · 0|
|布局|ksad_splash_end_card_native|[1983](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1983)|命中|ksad_splash_end_card_native_root、ksad_ad_developer_text、ksad_compliance_splash_endcard / — · 0|
|布局|ksad_splash_rotate_combo_layout|[1984](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1984)|命中|ksad_rotate_combo_root / — · 0|
|布局|ksad_splash_rotate_layout|[1985](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1985)|命中|ksad_rotate_root / — · 0|
|布局|ksad_splash_screen_layout|[1986](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1986)|命中|splash_play_card_view、ksad_splash_background、ksad_splash_default_image_view_container、ksad_splash_actionbar_full_screen、ksad_splash_actionbar_native_stub、ksad_splash_webv · 0|
|布局|ksad_splash_shake_combo_layout|[1987](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1987)|命中|ksad_shake_combo_root / — · 0|
|布局|ksad_splash_shake_layout|[1988](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1988)|命中|ksad_shake_root / — · 0|
|布局|ksad_splash_slide_combo_layout|[1989](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1989)|命中|ksad_slide_combo_root / — · 0|
|布局|ksad_splash_slidelayout|[1990](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1990)|命中|— / — · 0|
|布局|ksad_split_land_page|[1991](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1991)|命中|— / — · 0|
|布局|ksad_split_mini_video|[1992](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1992)|命中|— / — · 0|
|布局|ksad_tk_page|[1993](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1993)|命中|— / — · 0|
|布局|ksad_toast_corner|[1994](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1994)|命中|— / — · 0|
|布局|ksad_toast_success|[1995](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1995)|命中|— / — · 0|
|布局|ksad_video_action_bar_landscape_layout|[1996](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1996)|命中|— / — · 0|
|布局|ksad_video_action_bar_portrait_layout|[1997](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1997)|命中|— / — · 0|
|布局|ksad_video_actionbar_app_landscape|[1998](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1998)|命中|ksad_app_score、ksad_app_download_count、ksad_app_desc / — · 0|
|布局|ksad_video_actionbar_app_portrait|[1999](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L1999)|命中|ksad_app_desc、ksad_app_score、ksad_app_download_count / — · 0|
|布局|ksad_video_actionbar_h5|[2000](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2000)|命中|— / — · 0|
|布局|ksad_video_close_dialog|[2001](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2001)|命中|— / — · 0|
|布局|ksad_video_close_extend_dialog|[2002](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2002)|命中|— / — · 0|
|布局|ksad_video_play_bar_app_portrait_for_live|[2003](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2003)|命中|— / — · 0|
|布局|ksad_video_tf_bar_app_landscape|[2004](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2004)|命中|ksad_app_score、ksad_reward_apk_info_tags、ksad_app_download_count、ksad_reward_apk_info_install_container / — · 0|
|布局|ksad_video_tf_bar_app_portrait_horizontal|[2005](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2005)|命中|ksad_app_score、ksad_reward_apk_info_tags、ksad_app_download_count、ksad_reward_apk_info_install_container / — · 0|
|布局|ksad_video_tf_bar_app_portrait_vertical|[2006](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2006)|命中|ksad_app_score、ksad_reward_apk_info_tags、ksad_app_download_count、ksad_reward_apk_info_install_container / — · 0|
|布局|ksad_video_tf_bar_h5_landscape|[2007](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2007)|命中|— / — · 0|
|布局|ksad_video_tf_bar_h5_portrait_horizontal|[2008](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2008)|命中|— / — · 0|
|布局|ksad_video_tf_bar_h5_portrait_vertical|[2009](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2009)|命中|— / — · 0|
|布局|ksad_video_tf_view_landscape_horizontal|[2010](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2010)|命中|ksad_video_app_tail_frame、ksad_video_h5_tail_frame / — · 0|
|布局|ksad_video_tf_view_landscape_vertical|[2011](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2011)|命中|ksad_video_app_tail_frame、ksad_video_h5_tail_frame / — · 0|
|布局|ksad_video_tf_view_portrait_horizontal|[2012](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2012)|命中|ksad_video_app_tail_frame、ksad_video_h5_tail_frame / — · 0|
|布局|ksad_video_tf_view_portrait_vertical|[2013](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2013)|命中|ksad_video_app_tail_frame、ksad_video_h5_tail_frame / — · 0|
|布局|ksad_video_tk_dialog_layout|[2014](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2014)|命中|— / — · 0|
|布局|ksad_web_exit_intercept_content_layout|[2015](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2015)|命中|— / — · 0|
|布局|ksad_yoda_web_container|[2016](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2016)|命中|— / — · 0|
|布局|layout_bd_oauth_sdk_loading_timeout|[2022](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2022)|命中|— / — · 0|
|布局|layout_bd_oauth_sdk_network_unavailable|[2023](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2023)|命中|— / — · 0|
|布局|layout_bd_oauth_sdk_title_bar|[2024](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2024)|命中|— / — · 0|
|布局|layout_bd_oauth_sdk_webview_with_title|[2025](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2025)|命中|— / — · 0|
|布局|layout_content|[2026](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2026)|命中|— / — · 0|
|布局|layout_persona_edit_form|[2027](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2027)|命中|— / — · 17|
|布局|layout_prompt_loading_container|[2028](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2028)|命中|— / — · 0|
|布局|layout_sidebar_global_persona|[2029](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2029)|命中|TvAddPersona、TvManagePersona / — · 17|
|布局|layout_sidebar_npc_persona|[2030](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2030)|命中|TvAddPersona、TvManagePersona / — · 17|
|布局|layout_user_role_setting_header|[2031](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2031)|命中|IvInfo / — · 0|
|布局|level_detail_activity|[2037](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2037)|命中|root_view、guideView / — · 6|
|布局|level_detail_dialog_pag|[2038](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2038)|命中|— / — · 0|
|布局|level_detail_fragment|[2039](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2039)|命中|— / — · 0|
|布局|level_detail_fragment_benefits_list|[2040](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2040)|命中|— / — · 2|
|布局|level_detail_fragment_honor_up|[2041](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2041)|命中|line、close_tips / — · 4|
|布局|level_detail_fragment_level_up|[2042](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2042)|命中|line、close_tips / — · 4|
|布局|level_detail_item_benefit|[2043](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2043)|命中|benefit_locked_icon、benefit_flag_new / — · 2|
|布局|level_detail_item_benefit_claimed|[2044](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2044)|命中|— / — · 2|
|布局|level_detail_item_benefit_empty|[2045](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2045)|命中|— / — · 0|
|布局|level_detail_item_benefit_summary|[2046](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2046)|命中|— / — · 0|
|布局|level_detail_item_level_summary|[2047](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2047)|命中|— / — · 0|
|布局|level_detail_item_milestone_summary|[2048](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2048)|命中|— / — · 8|
|布局|level_detail_item_packages_purcharse|[2049](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2049)|命中|packages_locked_icon / — · 3|
|布局|level_detail_item_task|[2050](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2050)|命中|— / — · 4|
|布局|level_detail_item_task_summary|[2051](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2051)|命中|— / — · 0|
|布局|level_detail_widget_bottom_indicator|[2052](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2052)|命中|honorReachedIcon、redDot / — · 9|
|布局|level_detail_widget_honor_info|[2053](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2053)|命中|— / — · 0|
|布局|level_detail_widget_honor_npc_image|[2054](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2054)|命中|— / — · 5|
|布局|level_detail_widget_honor_status|[2055](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2055)|命中|tips_level_locked、exp_reached_group / — · 22|
|布局|level_detail_widget_honor_tab_level|[2056](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2056)|命中|— / — · 7|
|布局|level_detail_widget_item_level|[2057](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2057)|命中|— / — · 7|
|布局|level_gift_pack_charge_dialog|[2058](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2058)|命中|— / — · 0|
|布局|live_init_progress_dialog|[2064](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2064)|命中|— / — · 0|
|布局|login_no_phone_num_facade|[2070](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2070)|命中|— / — · 1|
|布局|login_one_key_dialog_layout|[2071](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2071)|命中|scrollBarView / — · 0|
|布局|login_one_key_layout|[2072](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2072)|命中|— / — · 1|
|布局|login_telephone_fragment|[2073](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2073)|命中|— / — · 0|
|布局|m3_alert_dialog|[2079](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2079)|命中|scrollIndicatorUp、textSpacerNoTitle、textSpacerNoButtons、scrollIndicatorDown / — · 0|
|布局|m3_alert_dialog_actions|[2080](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2080)|命中|— / — · 0|
|布局|m3_alert_dialog_title|[2081](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2081)|命中|titleDividerNoCustom / — · 0|
|布局|main|[2087](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2087)|命中|— / — · 0|
|布局|main_bottom_btn_layout|[2088](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2088)|命中|image、lottie_red_dot、lottie_img_badge、image_text_container、image_text_red_dot、image_text_badge、main_image、main_img_badge、main_image_red_dot、main_text、text_red_dot、text_ba · 85|
|布局|main_bottom_btn_template_layout|[2089](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2089)|命中|— / — · 0|
|布局|main_bottom_navigation_bar_layout|[2090](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2090)|命中|— / — · 7|
|布局|main_fragment|[2091](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2091)|命中|— / — · 5|
|布局|main_guide_activity|[2092](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2092)|命中|— / — · 5|
|布局|main_guide_fragment_image|[2093](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2093)|命中|— / — · 3|
|布局|main_guide_fragment_preference_select|[2094](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2094)|命中|retryLyt / — · 7|
|布局|main_guide_item_graphic_preference|[2095](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2095)|命中|— / — · 2|
|布局|main_guide_item_tag_flow_preference|[2096](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2096)|命中|— / — · 0|
|布局|main_guide_title_preference|[2097](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2097)|命中|— / — · 0|
|布局|main_onboarding_dialog_year_picker|[2098](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2098)|命中|— / — · 1|
|布局|main_onboarding_fragment|[2099](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2099)|命中|minor_notice、gender_preference_select_subtitle、gender_preference_lyt、age_all_sub_title、reset_age / — · 11|
|布局|main_onboarding_fragment_container|[2100](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2100)|命中|— / — · 4|
|布局|main_onboarding_fragment_v2|[2101](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2101)|命中|age_all_sub_title / — · 3|
|布局|main_onboarding_gender_select|[2102](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2102)|命中|— / — · 5|
|布局|main_onboarding_item_age|[2103](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2103)|命中|— / — · 4|
|布局|main_onboarding_item_gender_preference|[2104](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2104)|命中|— / — · 3|
|布局|main_onboarding_item_year|[2105](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2105)|命中|— / — · 0|
|布局|main_splash_activity|[2106](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2106)|命中|— / — · 4|
|布局|market_center_fragment|[2112](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2112)|命中|sorter_bg_container / — · 3|
|布局|market_detail_fragment|[2113](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2113)|命中|— / — · 0|
|布局|market_feed_card_item|[2114](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2114)|命中|play_icon / — · 1|
|布局|market_feed_end_item|[2115](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2115)|命中|— / — · 0|
|布局|market_filter_select_view|[2116](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2116)|命中|— / — · 3|
|布局|market_sorted_item|[2117](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2117)|命中|— / — · 0|
|布局|market_tab_layout|[2118](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2118)|命中|— / — · 0|
|布局|material_chip_input_combo|[2124](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2124)|命中|— / — · 0|
|布局|material_clock_display|[2125](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2125)|命中|— / — · 0|
|布局|material_clock_display_divider|[2126](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2126)|命中|— / — · 0|
|布局|material_clock_period_toggle|[2127](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2127)|命中|material_clock_period_toggle / — · 0|
|布局|material_clockface_textview|[2128](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2128)|命中|TextView / — · 0|
|布局|material_clockface_view|[2129](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2129)|命中|— / — · 0|
|布局|material_radial_view_group|[2130](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2130)|命中|— / — · 0|
|布局|material_textinput_timepicker|[2131](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2131)|命中|— / — · 0|
|布局|material_time_chip|[2132](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2132)|命中|— / — · 0|
|布局|material_time_input|[2133](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2133)|命中|— / — · 0|
|布局|material_timepicker|[2134](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2134)|命中|— / — · 0|
|布局|material_timepicker_dialog|[2135](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2135)|命中|material_timepicker_view / — · 0|
|布局|material_timepicker_textinput_display|[2136](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2136)|命中|— / — · 0|
|布局|media3_notification_media_action|[2142](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2142)|命中|— / — · 0|
|布局|media3_notification_template_big_media|[2143](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2143)|命中|— / — · 0|
|布局|media3_notification_template_big_media_custom|[2144](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2144)|命中|time、chronometer / — · 0|
|布局|media3_notification_template_big_media_narrow|[2145](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2145)|命中|— / — · 0|
|布局|media3_notification_template_big_media_narrow_custom|[2146](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2146)|命中|time、chronometer / — · 0|
|布局|media3_notification_template_lines_media|[2147](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2147)|命中|time、chronometer、text2 / — · 0|
|布局|media3_notification_template_media|[2148](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2148)|命中|— / — · 0|
|布局|media3_notification_template_media_custom|[2149](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2149)|命中|time、chronometer / — · 0|
|布局|mobads_cutom_notification_layout|[2155](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2155)|命中|— / — · 0|
|布局|mpbase_debug_clickable_text_item|[2161](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2161)|命中|— / — · 0|
|布局|mpbase_layout_debug_dialog|[2162](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2162)|命中|— / — · 0|
|布局|mtrl_alert_dialog|[2168](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2168)|命中|scrollIndicatorUp、textSpacerNoTitle、textSpacerNoButtons、scrollIndicatorDown / — · 0|
|布局|mtrl_alert_dialog_actions|[2169](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2169)|命中|— / — · 0|
|布局|mtrl_alert_dialog_title|[2170](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2170)|命中|titleDividerNoCustom / — · 0|
|布局|mtrl_alert_select_dialog_item|[2171](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2171)|命中|— / — · 0|
|布局|mtrl_alert_select_dialog_multichoice|[2172](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2172)|命中|— / — · 0|
|布局|mtrl_alert_select_dialog_singlechoice|[2173](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2173)|命中|— / — · 0|
|布局|mtrl_calendar_day|[2174](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2174)|命中|— / — · 0|
|布局|mtrl_calendar_day_of_week|[2175](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2175)|命中|— / — · 0|
|布局|mtrl_calendar_days_of_week|[2176](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2176)|命中|— / — · 0|
|布局|mtrl_calendar_horizontal|[2177](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2177)|命中|— / — · 0|
|布局|mtrl_calendar_month|[2178](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2178)|命中|— / — · 0|
|布局|mtrl_calendar_month_labeled|[2179](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2179)|命中|— / — · 0|
|布局|mtrl_calendar_month_navigation|[2180](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2180)|命中|— / — · 0|
|布局|mtrl_calendar_months|[2181](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2181)|命中|— / — · 0|
|布局|mtrl_calendar_vertical|[2182](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2182)|命中|— / — · 0|
|布局|mtrl_calendar_year|[2183](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2183)|命中|— / — · 0|
|布局|mtrl_layout_snackbar|[2184](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2184)|命中|— / — · 0|
|布局|mtrl_layout_snackbar_include|[2185](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2185)|命中|snackbar_action / — · 0|
|布局|mtrl_navigation_rail_item|[2186](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2186)|命中|— / navigation_bar_item_large_label_view · 0|
|布局|mtrl_picker_actions|[2187](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2187)|命中|— / — · 0|
|布局|mtrl_picker_dialog|[2188](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2188)|命中|— / — · 0|
|布局|mtrl_picker_fullscreen|[2189](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2189)|命中|— / — · 0|
|布局|mtrl_picker_header_dialog|[2190](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2190)|命中|— / — · 0|
|布局|mtrl_picker_header_fullscreen|[2191](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2191)|命中|— / — · 0|
|布局|mtrl_picker_header_selection_text|[2192](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2192)|命中|— / — · 0|
|布局|mtrl_picker_header_title_text|[2193](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2193)|命中|— / — · 0|
|布局|mtrl_picker_header_toggle|[2194](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2194)|命中|— / — · 0|
|布局|mtrl_picker_text_input_date|[2195](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2195)|命中|— / — · 0|
|布局|mtrl_picker_text_input_date_range|[2196](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2196)|命中|— / — · 0|
|布局|native_ugc_bgm_fragment|[2202](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2202)|命中|— / — · 1|
|布局|native_ugc_bgm_tab_view|[2203](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2203)|命中|— / — · 1|
|布局|note_book_avatars_view|[2209](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2209)|命中|— / — · 0|
|布局|note_book_item|[2210](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2210)|命中|— / — · 1|
|布局|notebook_copyright_bottom_fragment|[2216](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2216)|命中|— / — · 0|
|布局|notebook_price_bottom_fragment|[2217](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2217)|命中|— / — · 0|
|布局|notice_card_takeout_item|[2223](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2223)|命中|— / — · 3|
|布局|notice_card_takeout_item_old|[2224](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2224)|命中|— / — · 0|
|布局|notice_card_text_item|[2225](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2225)|命中|— / — · 0|
|布局|notice_card_trade_item|[2226](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2226)|命中|— / — · 0|
|布局|notice_comment_fragment|[2227](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2227)|命中|— / — · 0|
|布局|notice_comment_item|[2228](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2228)|命中|— / — · 0|
|布局|notice_common_list_item|[2229](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2229)|命中|— / — · 3|
|布局|notice_follow_fragment|[2230](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2230)|命中|— / — · 0|
|布局|notice_fragment|[2231](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2231)|命中|— / — · 0|
|布局|notice_interaction_item|[2232](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2232)|命中|nameTag / — · 1|
|布局|notice_like_fragment|[2233](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2233)|命中|— / — · 0|
|布局|notice_like_item|[2234](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2234)|命中|— / — · 0|
|布局|notice_link_and_follow_fragment|[2235](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2235)|命中|— / — · 0|
|布局|notice_link_and_follow_item|[2236](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2236)|命中|— / — · 3|
|布局|notice_list_empty|[2237](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2237)|命中|— / — · 0|
|布局|notice_official_item|[2238](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2238)|命中|— / — · 2|
|布局|notice_plot_item_vh|[2239](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2239)|命中|— / — · 0|
|布局|notice_subscribe_fragment|[2240](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2240)|命中|— / — · 0|
|布局|notice_subscribe_item|[2241](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2241)|命中|— / — · 0|
|布局|notice_take_dialog|[2242](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2242)|命中|— / — · 0|
|布局|notice_text_item|[2243](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2243)|命中|— / — · 0|
|布局|notice_transaction_fragment|[2244](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2244)|命中|— / — · 0|
|布局|notification_action|[2250](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2250)|命中|— / — · 0|
|布局|notification_action_tombstone|[2251](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2251)|命中|— / — · 0|
|布局|notification_media_action|[2252](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2252)|命中|— / — · 0|
|布局|notification_media_cancel_action|[2253](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2253)|命中|cancel_action / — · 0|
|布局|notification_template_big_media|[2254](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2254)|命中|— / — · 0|
|布局|notification_template_big_media_custom|[2255](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2255)|命中|time、chronometer / — · 0|
|布局|notification_template_big_media_narrow|[2256](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2256)|命中|— / — · 0|
|布局|notification_template_big_media_narrow_custom|[2257](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2257)|命中|time、chronometer / — · 0|
|布局|notification_template_custom_big|[2258](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2258)|命中|time、chronometer、action_divider、actions / — · 0|
|布局|notification_template_icon_group|[2259](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2259)|命中|right_icon / — · 0|
|布局|notification_template_lines_media|[2260](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2260)|命中|time、chronometer、text2 / — · 0|
|布局|notification_template_media|[2261](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2261)|命中|— / — · 0|
|布局|notification_template_media_custom|[2262](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2262)|命中|time、chronometer / — · 0|
|布局|notification_template_part_chronometer|[2263](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2263)|命中|— / — · 0|
|布局|notification_template_part_time|[2264](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2264)|命中|— / — · 0|
|布局|npc_bond_activity_card_select|[2270](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2270)|命中|top_layout / — · 1|
|布局|npc_bond_dialog_selections|[2271](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2271)|命中|— / — · 5|
|布局|npc_bond_item_add|[2272](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2272)|命中|— / — · 0|
|布局|npc_bond_item_selected|[2273](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2273)|命中|— / — · 0|
|布局|npc_bond_item_selection_active|[2274](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2274)|命中|— / — · 2|
|布局|npc_bond_item_selection_disable|[2275](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2275)|命中|— / — · 0|
|布局|npc_book_select_list_empty_item|[2276](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2276)|命中|— / — · 0|
|布局|npc_comment_activity|[2277](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2277)|命中|comment_carousel_banner、layout_closed_comment / — · 0|
|布局|npc_comment_carousel_banner|[2278](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2278)|命中|— / — · 2|
|布局|npc_comment_carousel_item|[2279](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2279)|命中|— / — · 0|
|布局|npc_comment_config_entrance_dialog_layout|[2280](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2280)|命中|— / — · 4|
|布局|npc_comment_emoji_detail|[2281](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2281)|命中|actions / — · 1|
|布局|npc_comment_emoji_system|[2282](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2282)|命中|— / — · 5|
|布局|npc_comment_end_item|[2283](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2283)|命中|— / — · 0|
|布局|npc_comment_highlight_empty|[2284](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2284)|命中|highlightEmpty / — · 0|
|布局|npc_comment_highlight_spend_badge|[2285](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2285)|命中|— / — · 3|
|布局|npc_comment_input_active_layout|[2286](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2286)|命中|image_container / — · 1|
|布局|npc_comment_input_area|[2287](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2287)|命中|— / — · 0|
|布局|npc_comment_input_area_placeholder|[2288](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2288)|命中|— / — · 1|
|布局|npc_comment_item_level1|[2289](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2289)|命中|official_tag、vip_tag、spend_level_tag、tag_stick、comment_img、comment_img_overlay、comment_img_multi、multi_img_1_overlay、multi_img_2_overlay、multi_img_3、multi_img_3_overlay、m · 50|
|布局|npc_comment_item_level_2|[2290](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2290)|命中|official_tag、vip_tag、spend_level_tag、level_tag、comment_img_overlay / — · 22|
|布局|npc_comment_link_item|[2291](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2291)|命中|— / — · 0|
|布局|npc_comment_list_fragment|[2292](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2292)|命中|— / — · 0|
|布局|npc_comment_load_more_item|[2293](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2293)|命中|comment_unfold / — · 6|
|布局|npc_comment_memories_attach_item|[2294](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2294)|命中|— / — · 0|
|布局|npc_comment_memories_attach_view|[2295](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2295)|命中|— / — · 0|
|布局|npc_comment_memories_content|[2296](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2296)|命中|— / — · 0|
|布局|npc_comment_memories_item|[2297](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2297)|命中|— / — · 0|
|布局|npc_comment_memories_publish_button|[2298](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2298)|命中|— / — · 1|
|布局|npc_comment_mention_chip|[2299](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2299)|命中|— / — · 12|
|布局|npc_comment_mention_quota_row|[2300](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2300)|命中|LinearLayout、npcMentionQuotaVip / — · 20|
|布局|npc_comment_mention_select_dialog|[2301](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2301)|命中|npcMentionSelectEmpty / — · 4|
|布局|npc_comment_setting_dialog|[2302](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2302)|命中|— / — · 2|
|布局|npc_comment_write_dialog|[2303](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2303)|命中|commentMentionBar、commentMentionChipScroll、commentImgLyt、commentMentionBtn / — · 12|
|布局|npc_comment_xingyuan_enable_dialog_layout|[2304](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2304)|命中|— / — · 3|
|布局|npc_comment_zone_close|[2305](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2305)|命中|— / — · 1|
|布局|npc_create_info_card_layout|[2306](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2306)|命中|— / — · 0|
|布局|npc_crush_moment_fragment_layout|[2307](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2307)|命中|— / — · 0|
|布局|npc_crush_moment_player_fragment_layout|[2308](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2308)|命中|play_pause_btn / — · 3|
|布局|npc_data_view|[2309](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2309)|命中|topNpcProcessBar、coverDivider、coverCommentEntry、coverCommentCount、story_top_view / — · 40|
|布局|npc_detail_avatar_select_fragment|[2310](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2310)|命中|— / — · 8|
|布局|npc_detail_bubble_tab_view|[2311](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2311)|命中|— / — · 42|
|布局|npc_detail_entrance|[2312](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2312)|命中|level_icon、badge、titleRightIcon / — · 42|
|布局|npc_detail_fm_common_item|[2313](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2313)|命中|— / — · 0|
|布局|npc_detail_fm_tab_fragment|[2314](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2314)|命中|— / — · 0|
|布局|npc_detail_h5_intro_web|[2315](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2315)|命中|— / — · 0|
|布局|npc_detail_info_ai_card_create|[2316](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2316)|命中|— / — · 0|
|布局|npc_detail_info_ai_card_item|[2317](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2317)|命中|— / — · 6|
|布局|npc_detail_info_ai_card_more_item|[2318](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2318)|命中|— / — · 0|
|布局|npc_detail_info_fragment|[2319](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2319)|命中|npc_h5_intro_voyage_card、to_chat_tv、npc_h5_intro_section、npc_h5_intro_image_container、npc_h5_intro_image_loading、npc_h5_intro_web、npc_h5_intro_voyage_text、intro_video_thu · 49|
|布局|npc_detail_moment_info_fragment|[2320](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2320)|命中|edit_btn / — · 4|
|布局|npc_detail_page_activity|[2321](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2321)|命中|npc_chat_count_debug、npc_figure_status、red_dot、avatar_change_hint、reset_background_hint、fm_create_iv、highlight_create_iv、bottomFmTv、plot_create_tv / — · 51|
|布局|npc_detail_reset_background_fragment|[2322](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2322)|命中|— / — · 1|
|布局|npc_detail_star_level_entrance|[2323](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2323)|命中|— / — · 0|
|布局|npc_detail_tab_fm_list_fragment|[2324](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2324)|命中|— / — · 4|
|布局|npc_dialog_voyage_active|[2325](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2325)|命中|— / — · 5|
|布局|npc_dialog_voyage_not_complaint|[2326](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2326)|命中|— / — · 8|
|布局|npc_event_item|[2327](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2327)|命中|— / — · 2|
|布局|npc_event_item_child|[2328](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2328)|命中|— / — · 0|
|布局|npc_fm_comment_dialog|[2329](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2329)|命中|— / — · 1|
|布局|npc_fm_controller_view|[2330](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2330)|命中|— / — · 0|
|布局|npc_fm_fav_item|[2331](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2331)|命中|— / — · 0|
|布局|npc_fm_first_guide_dialog|[2332](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2332)|命中|— / — · 0|
|布局|npc_fm_guide1_layout|[2333](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2333)|命中|— / — · 0|
|布局|npc_fm_guide2_layout|[2334](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2334)|命中|— / — · 0|
|布局|npc_fm_hot_comment|[2335](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2335)|命中|— / — · 0|
|布局|npc_fm_info_view|[2336](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2336)|命中|— / — · 0|
|布局|npc_fm_item_detail|[2337](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2337)|命中|hotCommentTitle / — · 0|
|布局|npc_fm_npc_tab_fragment|[2338](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2338)|命中|— / — · 0|
|布局|npc_fm_palyer_fragment|[2339](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2339)|命中|loadingContainer、retryContainer、textModeView / — · 13|
|布局|npc_fm_play_list_dialog|[2340](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2340)|命中|— / — · 0|
|布局|npc_fm_play_list_fragment|[2341](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2341)|命中|— / — · 0|
|布局|npc_fm_play_list_item|[2342](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2342)|命中|playingIcon / — · 0|
|布局|npc_fm_player_bottom|[2343](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2343)|命中|— / — · 0|
|布局|npc_fm_player_list_tab_layout|[2344](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2344)|命中|— / — · 0|
|布局|npc_fm_switch_type_popup|[2345](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2345)|命中|— / — · 2|
|布局|npc_fm_text_mode_view|[2346](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2346)|命中|— / — · 0|
|布局|npc_follow_item|[2347](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2347)|命中|— / — · 3|
|布局|npc_follow_list_empty|[2348](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2348)|命中|— / — · 0|
|布局|npc_followed_by_user_list_fragment|[2349](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2349)|命中|— / — · 0|
|布局|npc_fragment_voyage_active|[2350](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2350)|命中|— / — · 2|
|布局|npc_group_privacy_dialog|[2351](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2351)|命中|— / — · 6|
|布局|npc_highlight_video_fragment|[2352](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2352)|命中|highlight_list、empty_container、empty_create、initial_error、footer_loading、footer_error / — · 5|
|布局|npc_highlight_video_item|[2353](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2353)|命中|— / — · 0|
|布局|npc_info_all_voyage_personality_view|[2354](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2354)|命中|— / — · 0|
|布局|npc_info_personality_list_empty_view|[2355](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2355)|命中|— / — · 0|
|布局|npc_info_personality_list_item|[2356](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2356)|命中|displayIdTv / — · 24|
|布局|npc_info_phase_section_view|[2357](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2357)|命中|ai_phase_info_container / — · 3|
|布局|npc_info_voyage_level_view|[2358](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2358)|命中|voyageLockIv / — · 6|
|布局|npc_item_voyage_limitation|[2359](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2359)|命中|— / — · 8|
|布局|npc_level_layout_progress|[2360](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2360)|命中|— / — · 4|
|布局|npc_level_quest_item|[2361](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2361)|命中|— / — · 0|
|布局|npc_memories_activity_event_list|[2362](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2362)|命中|— / — · 0|
|布局|npc_memories_container_activity|[2363](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2363)|命中|— / — · 0|
|布局|npc_memories_fragment|[2364](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2364)|命中|retryLyt / — · 6|
|布局|npc_memories_fragment_event_bond_list|[2365](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2365)|命中|content、retryLyt / — · 6|
|布局|npc_memories_fragment_event_book_list|[2366](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2366)|命中|smartRefreshLyt、retryLyt / — · 6|
|布局|npc_memories_fragment_header|[2367](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2367)|命中|— / — · 6|
|布局|npc_memories_item_event|[2368](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2368)|命中|— / — · 0|
|布局|npc_memories_item_event_bond|[2369](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2369)|命中|— / — · 1|
|布局|npc_memories_item_event_book|[2370](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2370)|命中|— / — · 1|
|布局|npc_memories_item_event_empty|[2371](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2371)|命中|— / — · 4|
|布局|npc_memories_item_loading|[2372](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2372)|命中|— / — · 0|
|布局|npc_memories_style_fragment|[2373](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2373)|命中|tag_view / — · 4|
|布局|npc_memories_style_item_author|[2374](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2374)|命中|— / — · 10|
|布局|npc_memories_style_item_container|[2375](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2375)|命中|— / — · 0|
|布局|npc_memories_style_item_custom|[2376](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2376)|命中|— / — · 10|
|布局|npc_memories_style_item_empty|[2377](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2377)|命中|— / — · 10|
|布局|npc_memories_style_item_view|[2378](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2378)|命中|— / — · 3|
|布局|npc_memories_style_modify_activity|[2379](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2379)|命中|— / — · 1|
|布局|npc_memories_view_about_me|[2380](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2380)|命中|— / — · 4|
|布局|npc_memory_chat_bond_item_binder|[2381](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2381)|命中|memoryEdit / — · 1|
|布局|npc_memory_chat_prompt_item_layout|[2382](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2382)|命中|memorySummary、memory_section_layout、memoryPersonaSection / — · 11|
|布局|npc_memory_chat_style_item_layout|[2383](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2383)|命中|— / — · 4|
|布局|npc_memory_tab_fragment_layout|[2384](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2384)|命中|— / — · 0|
|布局|npc_moment_scene_preview_item|[2385](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2385)|命中|iv_play / — · 12|
|布局|npc_more_dialog|[2386](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2386)|命中|— / — · 0|
|布局|npc_open_origin_npc_card_dialog|[2387](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2387)|命中|— / — · 2|
|布局|npc_permanent_private_dialog|[2388](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2388)|命中|— / — · 0|
|布局|npc_personality_consumer_activity|[2389](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2389)|命中|— / — · 0|
|布局|npc_personality_consumer_copy_list_fragment|[2390](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2390)|命中|— / — · 1|
|布局|npc_personality_consumer_copy_slot_list_fragment|[2391](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2391)|命中|— / — · 2|
|布局|npc_personality_consumer_detail_bottom_fragment|[2392](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2392)|命中|— / — · 3|
|布局|npc_personality_consumer_list_fragment|[2393](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2393)|命中|privateEmptyView / — · 0|
|布局|npc_personality_engraving_type_dialog|[2394](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2394)|命中|loading / — · 11|
|布局|npc_personality_entrance_item|[2395](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2395)|命中|— / — · 0|
|布局|npc_personality_manage_create_item|[2396](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2396)|命中|— / — · 0|
|布局|npc_personality_manage_info_item|[2397](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2397)|命中|— / — · 0|
|布局|npc_personality_manage_list_fragment|[2398](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2398)|命中|— / — · 3|
|布局|npc_personality_manage_menu_item|[2399](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2399)|命中|— / — · 0|
|布局|npc_personality_management_fragment_lyt|[2400](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2400)|命中|— / — · 6|
|布局|npc_personality_management_tab_item|[2401](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2401)|命中|— / — · 0|
|布局|npc_personality_pick_list_empty_item|[2402](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2402)|命中|— / — · 0|
|布局|npc_personality_pick_list_item|[2403](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2403)|命中|personalityUnlockTv、personalityMoreIv、personalityCheckIv / — · 11|
|布局|npc_personality_pick_list_level_item|[2404](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2404)|命中|— / — · 1|
|布局|npc_personality_pick_list_title_item|[2405](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2405)|命中|— / — · 0|
|布局|npc_personality_privatization_guide_fragment|[2406](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2406)|命中|— / — · 0|
|布局|npc_personality_voyage_slot_item|[2407](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2407)|命中|— / — · 7|
|布局|npc_plot_chat_group_item|[2408](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2408)|命中|levelView、statusTv / — · 2|
|布局|npc_plot_fragment|[2409](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2409)|命中|plot_disable_iv、plot_disable_tv、plot_disable_group / — · 4|
|布局|npc_plot_fragment_list|[2410](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2410)|命中|smartRefreshLyt / — · 7|
|布局|npc_plot_group_chat_list|[2411](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2411)|命中|— / — · 0|
|布局|npc_plot_group_layout_empty|[2412](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2412)|命中|— / — · 3|
|布局|npc_plot_publish_setting_dialog|[2413](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2413)|命中|— / — · 9|
|布局|npc_post_article_view|[2414](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2414)|命中|— / — · 0|
|布局|npc_post_bottom_bar|[2415](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2415)|命中|— / — · 3|
|布局|npc_post_create_fragment|[2416](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2416)|命中|articleView、selectedNpcAvatarsLyt / — · 0|
|布局|npc_post_create_media_add_item|[2417](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2417)|命中|— / — · 0|
|布局|npc_post_create_media_image_item|[2418](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2418)|命中|userVideoPlayerBtn、progress_overlay、progress、retry / — · 25|
|布局|npc_post_create_media_material_item|[2419](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2419)|命中|— / — · 0|
|布局|npc_post_create_media_video_item|[2420](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2420)|命中|— / — · 0|
|布局|npc_post_detail_fragment|[2421](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2421)|命中|— / — · 4|
|布局|npc_post_detail_npc_item|[2422](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2422)|命中|— / — · 4|
|布局|npc_post_figure_material_layout|[2423](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2423)|命中|— / — · 0|
|布局|npc_post_info|[2424](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2424)|命中|postImg、videoView、article_view、refSourceCard、commentLyt、memory_container、figureMaterialLayout、npcLyt / — · 8|
|布局|npc_post_item|[2425](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2425)|命中|vip_tag、spend_level_tag、tagStick、refSourceCard、memory_container、article_view、tagLyt / — · 24|
|布局|npc_post_list_empty_item|[2426](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2426)|命中|— / — · 8|
|布局|npc_post_list_fragment|[2427](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2427)|命中|feedRefreshTopMask、feedRefreshBottomMask / — · 8|
|布局|npc_post_list_no_more_items_layout|[2428](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2428)|命中|— / — · 8|
|布局|npc_post_npc_item|[2429](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2429)|命中|— / — · 24|
|布局|npc_post_relate_npc_fragment|[2430](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2430)|命中|— / — · 0|
|布局|npc_post_relate_npc_item|[2431](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2431)|命中|— / — · 6|
|布局|npc_post_relate_npc_list_empty_item|[2432](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2432)|命中|— / — · 2|
|布局|npc_post_relate_npc_list_fragment|[2433](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2433)|命中|— / — · 2|
|布局|npc_post_relate_tab_custom_layout|[2434](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2434)|命中|— / — · 0|
|布局|npc_post_title_bar|[2435](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2435)|命中|title_vip_tag、spend_level_tag / titleSubscribeLyt · 7|
|布局|npc_post_video_player|[2436](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2436)|命中|— / — · 0|
|布局|npc_privacy_settings_dialog|[2437](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2437)|命中|plot_privacy_layout、video_create_red_dot / — · 8|
|布局|npc_scene_preview_loop_view|[2438](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2438)|命中|— / — · 12|
|布局|npc_search_card_tag_item|[2439](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2439)|命中|— / — · 0|
|布局|npc_search_empty_item|[2440](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2440)|命中|— / — · 0|
|布局|npc_search_empty_placeholder_item|[2441](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2441)|命中|— / — · 0|
|布局|npc_search_guess_item|[2442](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2442)|命中|searchIv、similarSearchTv、icon / — · 0|
|布局|npc_search_item_qaa|[2443](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2443)|命中|— / — · 2|
|布局|npc_search_item_qaa_child|[2444](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2444)|命中|new_flag / — · 2|
|布局|npc_search_item_tag|[2445](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2445)|命中|— / — · 2|
|布局|npc_search_item_title|[2446](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2446)|命中|— / — · 0|
|布局|npc_search_layout_event|[2447](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2447)|命中|qaaRv、ranking_entrance_view / — · 7|
|布局|npc_search_list_landing|[2448](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2448)|命中|shimmerLoadingView / — · 0|
|布局|npc_search_react_explore_fragment|[2449](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2449)|命中|— / — · 0|
|布局|npc_search_recommend_fragment|[2450](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2450)|命中|tvCleanHistory、tvDone / — · 8|
|布局|npc_search_result_fragment|[2451](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2451)|命中|— / — · 4|
|布局|npc_search_result_item_npc|[2452](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2452)|命中|— / — · 0|
|布局|npc_search_result_item_npc_v3|[2453](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2453)|命中|type_icon / — · 6|
|布局|npc_search_result_item_tag|[2454](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2454)|命中|— / — · 0|
|布局|npc_search_result_item_tag_npc|[2455](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2455)|命中|— / — · 0|
|布局|npc_search_result_type_fragment|[2456](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2456)|命中|— / — · 0|
|布局|npc_search_square_fragment|[2457](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2457)|命中|cancel_btn / — · 15|
|布局|npc_search_suggest_fragment|[2458](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2458)|命中|— / — · 2|
|布局|npc_search_suggest_item|[2459](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2459)|命中|tagTv / — · 0|
|布局|npc_search_tag_item_group|[2460](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2460)|命中|— / — · 6|
|布局|npc_search_tag_item_group_2|[2461](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2461)|命中|— / — · 6|
|布局|npc_search_tag_item_group_3|[2462](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2462)|命中|— / — · 6|
|布局|npc_search_tag_item_group_4_or_more|[2463](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2463)|命中|— / — · 6|
|布局|npc_search_tag_item_npc|[2464](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2464)|命中|— / — · 2|
|布局|npc_search_tag_item_npc_large|[2465](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2465)|命中|— / — · 0|
|布局|npc_search_tag_item_npc_small|[2466](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2466)|命中|— / — · 0|
|布局|npc_search_tag_item_npc_talkie|[2467](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2467)|命中|— / — · 0|
|布局|npc_search_tag_item_story|[2468](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2468)|命中|— / — · 0|
|布局|npc_search_tag_list|[2469](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2469)|命中|shimmerLoadingView / — · 0|
|布局|npc_search_tag_talkie_list|[2470](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2470)|命中|shimmerLoadingView / — · 0|
|布局|npc_select_tab_custom_layout|[2471](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2471)|命中|— / — · 0|
|布局|npc_serial_fragment_list|[2472](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2472)|命中|smartRefreshLyt、series_create / — · 6|
|布局|npc_serial_item_card|[2473](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2473)|命中|card_new / — · 7|
|布局|npc_serial_item_card_empty|[2474](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2474)|命中|— / — · 0|
|布局|npc_serial_item_draft|[2475](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2475)|命中|tv_serial_error、rv_serial_cards / — · 7|
|布局|npc_serial_item_published|[2476](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2476)|命中|tv_serial_error、tv_serial_author_notes、v_serial_progress_bg / — · 16|
|布局|npc_serial_layout_empty|[2477](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2477)|命中|plot_guide_empty / — · 10|
|布局|npc_share_simple_fm_img|[2478](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2478)|命中|— / — · 4|
|布局|npc_star_chain_card_view|[2479](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2479)|命中|— / — · 4|
|布局|npc_star_chain_dialog|[2480](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2480)|命中|— / — · 5|
|布局|npc_star_chain_entrance_view|[2481](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2481)|命中|hint_text / — · 10|
|布局|npc_star_chain_preview_view|[2482](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2482)|命中|— / — · 2|
|布局|npc_star_chain_reward_fragment|[2483](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2483)|命中|— / — · 2|
|布局|npc_star_chain_reward_item|[2484](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2484)|命中|— / — · 2|
|布局|npc_star_chain_rule_dialog|[2485](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2485)|命中|— / — · 0|
|布局|npc_style_template_create_fragment|[2486](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2486)|命中|— / — · 4|
|布局|npc_style_template_detail_fragment|[2487](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2487)|命中|— / — · 0|
|布局|npc_tab_fm_customer_item|[2488](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2488)|命中|— / — · 0|
|布局|npc_title_count_text_view|[2489](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2489)|命中|— / — · 42|
|布局|npc_user_fav_fm_fragment|[2490](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2490)|命中|— / — · 0|
|布局|npc_user_follow_item|[2491](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2491)|命中|— / — · 0|
|布局|npc_user_search_empty_item|[2492](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2492)|命中|— / — · 1|
|布局|npc_user_search_result_fragment|[2493](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2493)|命中|— / — · 1|
|布局|npc_user_search_result_item_user|[2494](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2494)|命中|— / — · 0|
|布局|npc_video_create_privacy_dialog|[2495](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2495)|命中|— / — · 6|
|布局|npc_video_view|[2496](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2496)|命中|videoBackground、postCover / — · 16|
|布局|npc_view_search_top_banner|[2497](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2497)|命中|— / — · 2|
|布局|npc_voyage_active_dialog_selection|[2498](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2498)|命中|— / — · 4|
|布局|npc_voyage_detail_activity|[2499](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2499)|命中|over_lay、anniversary_ic / — · 10|
|布局|npc_voyage_detail_fragment_item_benefit|[2500](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2500)|命中|— / — · 9|
|布局|npc_voyage_detail_fragment_stage|[2501](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2501)|命中|— / — · 9|
|布局|npc_voyage_detail_item_benefit_large|[2502](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2502)|命中|benefit_locked_icon / — · 1|
|布局|npc_voyage_detail_item_benefit_simple|[2503](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2503)|命中|benefit_locked_icon / — · 1|
|布局|npc_voyage_detail_item_tab_settings|[2504](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2504)|命中|— / — · 2|
|布局|npc_voyage_detail_tab_item|[2505](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2505)|命中|— / — · 10|
|布局|npc_voyage_detail_widget_head|[2506](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2506)|命中|userAvatar、activeStatusDescIcon / — · 16|
|布局|npc_voyage_personality_widget_settings|[2507](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2507)|命中|voyageMoreOperation、voyageSettingsTitleTag、voyageSettingsUsageTag、voyageSettingsPermanentTag、voyageAvatarNew / — · 40|
|布局|npc_voyage_personality_widget_settings_challenge|[2508](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2508)|命中|— / — · 40|
|布局|npc_voyage_personality_widget_settings_extra_info|[2509](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2509)|命中|— / — · 40|
|布局|npc_voyage_personality_widget_settings_intro|[2510](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2510)|命中|voyageIntroDraftContent / — · 40|
|布局|npc_voyage_personality_widget_settings_prologue|[2511](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2511)|命中|— / — · 40|
|布局|npc_voyage_personality_widget_settings_skill|[2512](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2512)|命中|— / — · 40|
|布局|npc_voyage_personality_widget_settings_writer_guide|[2513](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2513)|命中|— / — · 40|
|布局|npc_voyage_widget_settings_tag|[2514](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2514)|命中|— / — · 40|
|布局|paused_in_debugger_view|[2520](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2520)|命中|— / — · 0|
|布局|payment_choose_without_purchase_fragment|[2526](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2526)|命中|alipay_discount_hint、wxpay_discount_hint / — · 9|
|布局|payment_chooser_fragment|[2527](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2527)|命中|recharge_price_tv、alipay_discount_hint、wxpay_discount_hint / — · 12|
|布局|post_create_tag_guide_activity_lyt|[2533](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2533)|命中|— / — · 0|
|布局|post_create_tag_guide_list_fragment|[2534](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2534)|命中|— / — · 2|
|布局|post_create_tag_item|[2535](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2535)|命中|— / — · 2|
|布局|post_detail_tag_item|[2536](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2536)|命中|— / — · 0|
|布局|post_image_item|[2537](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2537)|命中|imageOverlay、overlayContainer / — · 4|
|布局|post_ref_source_tag_item|[2538](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2538)|命中|— / — · 0|
|布局|post_tag_guide_item|[2539](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2539)|命中|tagDescTv、WeaverTextView / — · 2|
|布局|preference|[2545](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2545)|命中|— / — · 0|
|布局|preference_category|[2546](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2546)|命中|— / — · 0|
|布局|preference_category_material|[2547](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2547)|命中|— / — · 0|
|布局|preference_dialog_edittext|[2548](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2548)|命中|— / — · 0|
|布局|preference_dropdown|[2549](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2549)|命中|— / spinner · 0|
|布局|preference_dropdown_material|[2550](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2550)|命中|— / spinner · 0|
|布局|preference_information|[2551](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2551)|命中|— / — · 0|
|布局|preference_information_material|[2552](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2552)|命中|— / — · 0|
|布局|preference_list_fragment|[2553](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2553)|命中|empty / — · 0|
|布局|preference_material|[2554](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2554)|命中|— / — · 0|
|布局|preference_recyclerview|[2555](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2555)|命中|— / — · 0|
|布局|preference_widget_checkbox|[2556](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2556)|命中|— / — · 0|
|布局|preference_widget_seekbar|[2557](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2557)|命中|— / — · 0|
|布局|preference_widget_seekbar_material|[2558](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2558)|命中|— / — · 0|
|布局|preference_widget_switch|[2559](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2559)|命中|— / — · 0|
|布局|preference_widget_switch_compat|[2560](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2560)|命中|— / — · 0|
|布局|push_leading_banner|[2566](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2566)|命中|— / — · 3|
|布局|rank_entrance_view|[2572](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2572)|命中|— / — · 0|
|布局|ranking_fragment_layout|[2578](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2578)|命中|— / — · 0|
|布局|ranking_item_layout|[2579](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2579)|命中|— / — · 16|
|布局|ranking_more_item_layout|[2580](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2580)|命中|— / — · 0|
|布局|record_container_fragement|[2586](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2586)|命中|— / — · 0|
|布局|redbox_item_frame|[2592](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2592)|命中|— / — · 0|
|布局|redbox_item_title|[2593](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2593)|命中|— / — · 0|
|布局|redbox_view|[2594](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2594)|命中|rn_redbox_line_separator、rn_redbox_loading_indicator、rn_redbox_report_label、rn_redbox_report_button / — · 0|
|布局|refer_item_layout|[2600](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2600)|命中|— / — · 2|
|布局|reset_password_fragment|[2606](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2606)|命中|— / — · 0|
|布局|rn_layout_edit_dev_server|[2612](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2612)|命中|— / — · 0|
|布局|rn_layout_react_fragment|[2613](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2613)|命中|— / — · 0|
|布局|sdm_base_myoffer_media_ad_view|[2619](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2619)|命中|— / — · 0|
|布局|sdm_confirm|[2620](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2620)|命中|sdm_confirm_dialog_center_line2、sdm_confirm_dialog_desc / — · 0|
|布局|sdm_myoffer_banner_ad_layout_300x250|[2621](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2621)|命中|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / — · 0|
|布局|sdm_myoffer_banner_ad_layout_320x50|[2622](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2622)|命中|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / — · 0|
|布局|sdm_myoffer_banner_ad_layout_320x90|[2623](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2623)|命中|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / — · 0|
|布局|sdm_myoffer_banner_ad_layout_728x90|[2624](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2624)|命中|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / — · 0|
|布局|sdm_myoffer_banner_ad_layout_no_main_res_320x90|[2625](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2625)|命中|sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / — · 0|
|布局|sdm_myoffer_banner_ad_layout_pure_picture|[2626](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2626)|命中|— / — · 0|
|布局|sdm_myoffer_banner_ad_layout_template|[2627](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2627)|命中|— / — · 0|
|布局|sdm_myoffer_banner_native_ad_layout_300x250|[2628](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2628)|命中|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_ad_from、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / — · 0|
|布局|sdm_myoffer_banner_native_ad_layout_320x50|[2629](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2629)|命中|sdm_myoffer_ad_logo、sdm_myoffer_version_name、sdm_myoffer_privacy_agreement、sdm_myoffer_banner_center_line、sdm_myoffer_permission_manage、sdm_myoffer_banner_center_line2、sd · 0|
|布局|sdm_myoffer_banner_native_ad_layout_320x90|[2630](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2630)|命中|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_ad_from / — · 0|
|布局|sdm_myoffer_banner_native_ad_layout_728x90|[2631](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2631)|命中|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_ad_from / — · 0|
|布局|sdm_myoffer_banner_native_ad_layout_no_main_res_320x90|[2632](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2632)|命中|sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / — · 0|
|布局|sdm_myoffer_close_cta_button_layout|[2633](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2633)|命中|sdm_myoffer_cta_button_minor / — · 0|
|布局|sdm_myoffer_close_header_view|[2634](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2634)|命中|— / — · 0|
|布局|sdm_myoffer_confirm_dialog|[2635](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2635)|命中|— / — · 0|
|布局|sdm_myoffer_cta_button_layout|[2636](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2636)|命中|sdm_myoffer_cta_button_minor / — · 0|
|布局|sdm_myoffer_endcard_improve_red_packet|[2637](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2637)|命中|sdm_myoffer_red_packet_anim_open_icon、sdm_myoffer_red_packet_receive_page / — · 0|
|布局|sdm_myoffer_endcard_improve_rp_second_endcard|[2638](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2638)|命中|— / — · 0|
|布局|sdm_myoffer_endcard_improve_second_endcard|[2639](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2639)|命中|— / — · 0|
|布局|sdm_myoffer_feedback|[2640](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2640)|命中|— / — · 0|
|布局|sdm_myoffer_feedback_button|[2641](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2641)|命中|— / — · 0|
|布局|sdm_myoffer_feedback_land|[2642](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2642)|命中|— / — · 0|
|布局|sdm_myoffer_full_screen|[2643](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2643)|命中|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_header_panel_view_id、sdm_myoffer_include_invalid_button_full_screen、sdm_myoffer_tv_reward_tips_ll_id、sdm_myoffer_btn_c · 0|
|布局|sdm_myoffer_full_screen_top_panel|[2644](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2644)|命中|sdm_myoffer_full_screen_top_banner_title、sdm_myoffer_full_screen_top_banner_desc / — · 0|
|布局|sdm_myoffer_g2c_inner_count_down_view|[2645](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2645)|命中|— / — · 0|
|布局|sdm_myoffer_g2c_v2_chop_once|[2646](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2646)|命中|— / — · 0|
|布局|sdm_myoffer_g2c_v2_finger_slide_up|[2647](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2647)|命中|— / — · 0|
|布局|sdm_myoffer_g2c_v2_finger_slide_up_s|[2648](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2648)|命中|— / — · 0|
|布局|sdm_myoffer_g2c_v2_full_orientation|[2649](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2649)|命中|— / — · 0|
|布局|sdm_myoffer_g2c_v2_gesture|[2650](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2650)|命中|— / sdm_myoffer_g2c_white_line · 0|
|布局|sdm_myoffer_g2c_v2_gesture_v2|[2651](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2651)|命中|— / — · 0|
|布局|sdm_myoffer_g2c_v2_hint_text|[2652](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2652)|命中|— / — · 0|
|布局|sdm_myoffer_g2c_v2_jump_confirm|[2653](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2653)|命中|— / — · 0|
|布局|sdm_myoffer_g2c_v2_lucky_bag|[2654](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2654)|命中|— / — · 0|
|布局|sdm_myoffer_g2c_v2_pic_vertify|[2655](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2655)|命中|sdm_myoffer_g2c_picvertify_seekbar / — · 0|
|布局|sdm_myoffer_g2c_v2_puzzle_v2|[2656](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2656)|命中|— / — · 0|
|布局|sdm_myoffer_g2c_v2_question_dialog|[2657](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2657)|命中|— / — · 0|
|布局|sdm_myoffer_guide_to_click|[2658](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2658)|命中|— / — · 0|
|布局|sdm_myoffer_guide_to_click_v2|[2659](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2659)|命中|— / — · 0|
|布局|sdm_myoffer_h5_template_half_screen|[2660](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2660)|命中|sdm_myoffer_btn_close_id / sdm_myoffer_player_view_id · 0|
|布局|sdm_myoffer_h5_template_splash|[2661](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2661)|命中|sdm_myoffer_player_view_id、sdm_myoffer_btn_close_id / — · 0|
|布局|sdm_myoffer_half_screen_empty_info|[2662](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2662)|命中|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_include_invalid_button / — · 0|
|布局|sdm_myoffer_half_screen_horizontal|[2663](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2663)|命中|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_include_invalid_button / — · 0|
|布局|sdm_myoffer_half_screen_letter_vertical|[2664](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2664)|命中|— / — · 0|
|布局|sdm_myoffer_half_screen_vertical|[2665](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2665)|命中|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_include_invalid_button / — · 0|
|布局|sdm_myoffer_include_4_element|[2666](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2666)|命中|sdm_myoffer_four_element_container、sdm_myoffer_center_line1、sdm_myoffer_center_line2、sdm_myoffer_ad_logo / — · 0|
|布局|sdm_myoffer_include_4_element_banner|[2667](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2667)|命中|sdm_myoffer_publisher_name、sdm_myoffer_version_name、sdm_myoffer_privacy_agreement、sdm_myoffer_banner_center_line、sdm_myoffer_permission_manage、sdm_myoffer_banner_center_l · 0|
|布局|sdm_myoffer_include_4_element_with_disclaimer|[2668](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2668)|命中|sdm_myoffer_four_element_container、sdm_myoffer_center_line3、sdm_myoffer_center_line1、sdm_myoffer_center_line2、sdm_myoffer_ad_logo / — · 0|
|布局|sdm_myoffer_include_4_element_with_feedback|[2669](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2669)|命中|sdm_myoffer_four_element_container、sdm_myoffer_center_line1、sdm_myoffer_center_line2、sdm_myoffer_banner_self_ad_logo_label、sdm_myoffer_ad_logo / — · 0|
|布局|sdm_myoffer_include_4_element_withbg|[2670](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2670)|命中|— / — · 0|
|布局|sdm_myoffer_include_banner_video_play_fail|[2671](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2671)|命中|— / — · 0|
|布局|sdm_myoffer_include_guide2click_container|[2672](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2672)|命中|— / — · 0|
|布局|sdm_myoffer_include_guide2click_mask|[2673](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2673)|命中|sdm_myoffer_guide2click_mask / — · 0|
|布局|sdm_myoffer_include_invalid_button|[2674](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2674)|命中|— / — · 0|
|布局|sdm_myoffer_include_splash_ad_layout_ad_label|[2675](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2675)|命中|sdm_myoffer_splash_ad_lable_area / — · 0|
|布局|sdm_myoffer_include_splash_ad_layout_skip_area|[2676](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2676)|命中|— / — · 0|
|布局|sdm_myoffer_include_video_play_fail|[2677](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2677)|命中|— / — · 0|
|布局|sdm_myoffer_inctask_count_down_skip|[2678](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2678)|命中|sdm_myoffer_inctask_desc / — · 0|
|布局|sdm_myoffer_inctask_count_down_skip_double|[2679](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2679)|命中|sdm_myoffer_inctask_desc、sdm_myoffer_inctask_double_second_reward_text / — · 0|
|布局|sdm_myoffer_inctask_qa|[2680](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2680)|命中|sdm_myoffer_inctask_right_hint / — · 0|
|布局|sdm_myoffer_large_cta_button_layout|[2681](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2681)|命中|— / — · 0|
|布局|sdm_myoffer_letter_full_screen|[2682](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2682)|命中|sdm_myoffer_banner_view_id、sdm_myoffer_player_view_id、sdm_myoffer_banner_view_for_anim_player_id、sdm_myoffer_feedback_button、sdm_myoffer_btn_countdown_close_id、sdm_myoffe · 0|
|布局|sdm_myoffer_letter_top_layout|[2683](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2683)|命中|sdm_myoffer_letter_icon / — · 0|
|布局|sdm_myoffer_media_ad_view|[2684](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2684)|命中|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_media_ad_icon、sdm_myoffer_ad_lable / — · 0|
|布局|sdm_myoffer_native_player_view|[2685](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2685)|命中|— / — · 0|
|布局|sdm_myoffer_panel_view_bottom_banner|[2686](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2686)|命中|sdm_myoffer_include_invalid_button / — · 0|
|布局|sdm_myoffer_panel_view_bottom_banner_without_icon|[2687](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2687)|命中|sdm_myoffer_iv_banner_icon、sdm_myoffer_include_invalid_button / — · 0|
|布局|sdm_myoffer_panel_view_empty_info|[2688](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2688)|命中|— / — · 0|
|布局|sdm_myoffer_panel_view_endcard_horizontal_portrait|[2689](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2689)|命中|sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button / — · 0|
|布局|sdm_myoffer_panel_view_endcard_landscape|[2690](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2690)|命中|sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button / — · 0|
|布局|sdm_myoffer_panel_view_endcard_landscape_without_icon|[2691](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2691)|命中|sdm_myoffer_iv_banner_icon、sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button / — · 0|
|布局|sdm_myoffer_panel_view_endcard_portrait_without_icon|[2692](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2692)|命中|sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button、sdm_myoffer_iv_banner_icon / — · 0|
|布局|sdm_myoffer_panel_view_endcard_vertical_portrait|[2693](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2693)|命中|sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button / — · 0|
|布局|sdm_myoffer_panel_view_full_screen_empty_info|[2694](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2694)|命中|sdm_myoffer_include_invalid_button / sdm_myoffer_shake_hint_text · 0|
|布局|sdm_myoffer_panel_view_horizontal|[2695](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2695)|命中|sdm_myoffer_shake_hint_text / — · 0|
|布局|sdm_myoffer_panel_view_horizontal_without_icon|[2696](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2696)|命中|sdm_myoffer_iv_banner_icon、sdm_myoffer_shake_hint_text / — · 0|
|布局|sdm_myoffer_panel_view_letter|[2697](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2697)|命中|— / — · 0|
|布局|sdm_myoffer_panel_view_vertical|[2698](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2698)|命中|sdm_myoffer_shake_hint_text / — · 0|
|布局|sdm_myoffer_panel_view_vertical_without_icon|[2699](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2699)|命中|sdm_myoffer_iv_banner_icon、sdm_myoffer_shake_hint_text / — · 0|
|布局|sdm_myoffer_rv_double_task_retention_dialog|[2700](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2700)|命中|— / — · 0|
|布局|sdm_myoffer_scale_first|[2701](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2701)|命中|— / view_main · 0|
|布局|sdm_myoffer_scale_second|[2702](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2702)|命中|— / view_main · 0|
|布局|sdm_myoffer_scale_third|[2703](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2703)|命中|— / view_main · 0|
|布局|sdm_myoffer_shake_border_thumb|[2704](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2704)|命中|— / — · 0|
|布局|sdm_myoffer_shake_native_border_thumb|[2705](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2705)|命中|— / — · 0|
|布局|sdm_myoffer_shake_text_hint|[2706](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2706)|命中|— / — · 0|
|布局|sdm_myoffer_shake_text_hint_splash|[2707](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2707)|命中|— / — · 0|
|布局|sdm_myoffer_shake_text_hint_splash_bottom|[2708](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2708)|命中|— / — · 0|
|布局|sdm_myoffer_shake_text_hint_white|[2709](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2709)|命中|— / — · 0|
|布局|sdm_myoffer_simple_guide_to_click|[2710](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2710)|命中|— / — · 0|
|布局|sdm_myoffer_simple_guide_to_click_cta|[2711](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2711)|命中|— / — · 0|
|布局|sdm_myoffer_simple_guide_to_click_s|[2712](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2712)|命中|— / — · 0|
|布局|sdm_myoffer_simple_media_ad_view|[2713](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2713)|命中|sdm_myoffer_simple_background、sdm_myoffer_simple_main_image / — · 0|
|布局|sdm_myoffer_simple_player_banner_media_ad_view|[2714](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2714)|命中|sdm_myoffer_player_view_resume_img_id、sdm_myoffer_include_banner_video_play_fail / — · 0|
|布局|sdm_myoffer_simple_player_media_ad_view|[2715](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2715)|命中|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_player_view_resume_img_id、sdm_myoffer_include_video_play_fail、sdm_myoffer_player_view_replay_img_id / — · 0|
|布局|sdm_myoffer_simple_player_no_g2c_media_ad_view|[2716](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2716)|命中|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_player_view_resume_img_id、sdm_myoffer_include_video_play_fail、sdm_myoffer_player_view_replay_img_id / — · 0|
|布局|sdm_myoffer_special_note|[2717](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2717)|命中|— / — · 0|
|布局|sdm_myoffer_special_note_simple|[2718](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2718)|命中|— / — · 0|
|布局|sdm_myoffer_splash_ad_layout_asseblem_card_horizontal|[2719](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2719)|命中|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_ · 0|
|布局|sdm_myoffer_splash_ad_layout_asseblem_card_vertical|[2720](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2720)|命中|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_ · 0|
|布局|sdm_myoffer_splash_ad_layout_asseblem_vertical_land|[2721](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2721)|命中|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_ · 0|
|布局|sdm_myoffer_splash_ad_layout_asseblem_vertical_land_left_skip|[2722](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2722)|命中|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_ · 0|
|布局|sdm_myoffer_splash_ad_layout_asseblem_vertical_port|[2723](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2723)|命中|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_ · 0|
|布局|sdm_myoffer_splash_ad_layout_asseblem_vertical_port_left_skip|[2724](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2724)|命中|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_ · 0|
|布局|sdm_myoffer_splash_ad_layout_single_bottom_slide|[2725](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2725)|命中|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_ · 0|
|布局|sdm_myoffer_splash_ad_layout_single_land|[2726](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2726)|命中|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_ · 0|
|布局|sdm_myoffer_splash_ad_layout_single_land_left_skip|[2727](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2727)|命中|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_ · 0|
|布局|sdm_myoffer_splash_ad_layout_single_port|[2728](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2728)|命中|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_ · 0|
|布局|sdm_myoffer_splash_ad_layout_single_port_left_skip|[2729](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2729)|命中|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_ · 0|
|布局|sdm_myoffer_splash_endcard|[2730](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2730)|命中|sdm_myoffer_splash_endcard_title、sdm_myoffer_splash_endcard_desc、sdm_myoffer_splash_endcard_shake_hint_text / — · 0|
|布局|sdm_myoffer_splash_shake_button|[2731](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2731)|命中|— / — · 0|
|布局|sdm_myoffer_splash_shake_hint_text|[2732](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2732)|命中|— / — · 0|
|布局|sdm_myoffer_template_left_image|[2733](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2733)|命中|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_ad_lable / — · 0|
|布局|sdm_myoffer_template_left_text|[2734](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2734)|命中|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_ad_lable / — · 0|
|布局|sdm_myoffer_template_text_float|[2735](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2735)|命中|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_ad_lable / — · 0|
|布局|sdm_myoffer_template_top_image|[2736](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2736)|命中|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_ad_lable / — · 0|
|布局|sdm_myoffer_template_top_text|[2737](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2737)|命中|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_ad_lable / — · 0|
|布局|sdm_myoffer_thirdparty_full_screen|[2738](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2738)|命中|— / — · 0|
|布局|sdm_swipe_g2c_v2_guide|[2739](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2739)|命中|sdm_swipe_stack_horizontal、sdm_swipe_stack_vertical / — · 0|
|布局|sdm_twist_g2c_v2_guide|[2740](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2740)|命中|— / — · 0|
|布局|sdm_web_load_fail_refresh|[2741](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2741)|命中|— / — · 0|
|布局|select_dialog_item_material|[2747](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2747)|命中|— / — · 0|
|布局|select_dialog_multichoice_material|[2748](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2748)|命中|— / — · 0|
|布局|select_dialog_singlechoice_material|[2749](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2749)|命中|— / — · 0|
|布局|send_input_dialog|[2755](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2755)|命中|— / — · 3|
|布局|sensors_analytics_debug_mode_dialog_content|[2761](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2761)|命中|— / — · 0|
|布局|sensors_analytics_dialog_loading|[2762](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2762)|命中|— / — · 0|
|布局|sensors_analytics_verification_code|[2763](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2763)|命中|— / — · 0|
|布局|setting_age_confirm_dialog|[2769](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2769)|命中|— / — · 0|
|布局|setting_cocreate_setting_dialog|[2770](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2770)|命中|— / — · 0|
|布局|setting_fragment|[2771](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2771)|命中|debug / — · 17|
|布局|setting_fragment_user_permanent_personality|[2772](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2772)|命中|— / — · 2|
|布局|setting_guardian_control_fragment|[2773](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2773)|命中|contentContainer、emailError、errorContainer、loading / — · 13|
|布局|setting_item_layout|[2774](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2774)|命中|redDotIv / — · 17|
|布局|setting_logout_dialog|[2775](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2775)|命中|— / — · 0|
|布局|setting_persona_verification_fragment|[2776](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2776)|命中|errorContainer / — · 3|
|布局|setting_system_permission_fragment|[2777](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2777)|命中|— / — · 0|
|布局|setting_system_permission_item|[2778](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2778)|命中|— / — · 0|
|布局|setting_teen_exchange_dialog|[2779](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2779)|命中|— / — · 0|
|布局|setting_teenager_close_password_fragment|[2780](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2780)|命中|— / — · 0|
|布局|setting_teenager_find_password_fragment|[2781](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2781)|命中|— / — · 0|
|布局|setting_teenager_guide_dialog|[2782](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2782)|命中|— / — · 1|
|布局|setting_teenager_guide_dialog_halfscreen|[2783](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2783)|命中|— / — · 0|
|布局|setting_teenager_open_fragment|[2784](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2784)|命中|— / — · 0|
|布局|setting_teenager_open_password_check_fragment|[2785](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2785)|命中|— / — · 0|
|布局|setting_teenager_open_password_fragment|[2786](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2786)|命中|— / — · 0|
|布局|setting_teenager_open_welcome_fragment|[2787](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2787)|命中|— / — · 0|
|布局|setting_vid_alert_dialog_lyt|[2788](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2788)|命中|— / — · 2|
|布局|share_card_image_template_layout|[2794](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2794)|命中|— / — · 14|
|布局|share_clone_npc_image_bitmap|[2795](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2795)|命中|— / — · 14|
|布局|share_end_dialog_fragment|[2796](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2796)|命中|top_title_tv、crown_iv / — · 6|
|布局|share_image_template_layout|[2797](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2797)|命中|aiMark / — · 14|
|布局|share_item|[2798](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2798)|命中|— / — · 2|
|布局|share_item_multi_line|[2799](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2799)|命中|— / — · 0|
|布局|share_layout_actions_v2|[2800](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2800)|命中|debug_mark / — · 3|
|布局|share_npc_fm_image|[2801](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2801)|命中|— / — · 4|
|布局|share_npc_image_layout|[2802](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2802)|命中|— / — · 14|
|布局|share_preview_fragment|[2803](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2803)|命中|video_player、screenshotHintView / — · 2|
|布局|side_bar_background_music_row|[2809](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2809)|命中|bgmRedDotIv、bgmLockIv / — · 7|
|布局|side_bar_content_item|[2810](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2810)|命中|badgeText、redDot / — · 6|
|布局|side_bar_core_feature_item|[2811](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2811)|命中|badgeText、redDot / — · 52|
|布局|side_bar_dynamic_setting_item|[2812](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2812)|命中|settingDesc、pricingIcon、pricingDesc / — · 46|
|布局|side_bar_fragment|[2813](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2813)|命中|chatPromptLoadingContainer / — · 14|
|布局|side_bar_fragment_v2|[2814](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2814)|命中|bgmRedDotIv、bgmLockIv、voiceRedDotIv、modelRedDotIv、modelBadgeContainer、modelBadgeIconIv、modelNewTv、modelNameTv、bgRedDotIv、settingsGroup3 / — · 46|
|布局|side_bar_setting_item|[2815](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2815)|命中|— / — · 2|
|布局|slide_bar_edit_column_item|[2821](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2821)|命中|— / — · 0|
|布局|slide_bar_item_right_red_dot_layout|[2822](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2822)|命中|— / — · 1|
|布局|slide_bar_layout|[2823](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2823)|命中|chatPromptInfo / — · 0|
|布局|slide_bar_setting_action_item|[2824](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2824)|命中|subContentTv、rightContentTv / — · 5|
|布局|slide_bar_setting_item|[2825](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2825)|命中|— / — · 0|
|布局|slidebar_background_music_item|[2831](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2831)|命中|— / — · 20|
|布局|slidebar_background_music_select_dialog|[2832](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2832)|命中|errorContainer、emptyContainer、listContainer、pagingFooter、pagingRetryTv、submitProgress / — · 20|
|布局|slidebar_item_user_master|[2833](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2833)|命中|ivGender / — · 8|
|布局|slidebar_item_user_master_empty|[2834](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2834)|命中|— / — · 8|
|布局|spend_level_benefit_card_item|[2840](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2840)|命中|ivLockedBadge / — · 6|
|布局|spend_level_benefit_section|[2841](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2841)|命中|pageIndicator / — · 2|
|布局|spend_level_card_view|[2842](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2842)|命中|ivCardBorder / — · 3|
|布局|spend_level_diamond_balance_view|[2843](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2843)|命中|ivBottomDecoration、layoutExpiring / — · 5|
|布局|spend_level_gift_card_item|[2844](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2844)|命中|tvLevelUnlocked、layoutLevelTag / — · 36|
|布局|spend_level_gift_icon_view|[2845](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2845)|命中|pagGiftIcon / — · 10|
|布局|spend_level_iap_dialog_fragment|[2846](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2846)|命中|rvEntrance、layoutVipHint、layoutGiftTab / — · 7|
|布局|spend_level_pointer_tab_item|[2847](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2847)|命中|— / — · 0|
|布局|spend_level_sub_tab_item|[2848](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2848)|命中|— / indicator · 2|
|布局|spend_level_subscription_bar|[2849](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2849)|命中|— / — · 0|
|布局|spend_level_up_dialog_fragment|[2850](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2850)|命中|— / — · 2|
|布局|spend_level_wallet_fragment|[2851](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2851)|命中|purchasePager、tvGiftSectionTitle、tvDiamondSectionTitle、subscriptionBar、rvDiamondList、tvEntranceTitle、rvEntrance、purchaseBottomSafeArea、stickySubTabView / — · 28|
|布局|splash_ad_layout|[2857](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2857)|命中|splash_player_view、ad_title / — · 10|
|布局|starship_wallet_confirm_dialog|[2863](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2863)|命中|— / — · 0|
|布局|subscribe_dialog_guide|[2869](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2869)|命中|alipay_badge_container / — · 3|
|布局|subscription_bar_lyt|[2875](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2875)|命中|— / — · 0|
|布局|subscription_dialog|[2876](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2876)|命中|— / — · 0|
|布局|support_simple_spinner_dropdown_item|[2882](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2882)|命中|— / — · 0|
|布局|test_action_chip|[2888](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2888)|命中|— / — · 0|
|布局|test_chip_zero_corner_radius|[2889](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2889)|命中|— / — · 0|
|布局|test_design_checkbox|[2890](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2890)|命中|— / — · 0|
|布局|test_design_radiobutton|[2891](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2891)|命中|— / — · 0|
|布局|test_navigation_bar_item_layout|[2892](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2892)|命中|— / navigation_bar_item_large_label_view · 0|
|布局|test_reflow_chipgroup|[2893](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2893)|命中|— / — · 0|
|布局|test_toolbar|[2894](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2894)|命中|— / — · 0|
|布局|test_toolbar_custom_background|[2895](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2895)|命中|— / — · 0|
|布局|test_toolbar_elevation|[2896](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2896)|命中|— / — · 0|
|布局|test_toolbar_surface|[2897](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2897)|命中|— / — · 0|
|布局|text_view_with_line_height_from_appearance|[2903](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2903)|命中|— / — · 0|
|布局|text_view_with_line_height_from_layout|[2904](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2904)|命中|— / — · 0|
|布局|text_view_with_line_height_from_style|[2905](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2905)|命中|— / — · 0|
|布局|text_view_with_theme_line_height|[2906](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2906)|命中|— / — · 0|
|布局|text_view_without_line_height|[2907](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2907)|命中|— / — · 0|
|布局|transaction_record_filter|[2913](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2913)|命中|— / — · 0|
|布局|transaction_record_fragment|[2914](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2914)|命中|— / — · 1|
|布局|transaction_record_item|[2915](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2915)|命中|— / — · 0|
|布局|transaction_record_list_empty|[2916](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2916)|命中|— / — · 0|
|布局|tt_adl_notification_layout|[2922](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2922)|命中|tt_appdownloader_download_success、tt_appdownloader_download_progress、tt_appdownloader_download_progress_new / — · 0|
|布局|tt_install_notification_layout|[2923](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2923)|命中|— / — · 0|
|布局|typed_owner_card_item|[2929](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2929)|命中|add_card_icon、duplicateLyt / — · 30|
|布局|ucrop_activity_photobox|[2935](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2935)|命中|controls_wrapper / — · 0|
|布局|ucrop_aspect_ratio|[2936](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2936)|命中|— / — · 0|
|布局|ucrop_controls|[2937](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2937)|命中|— / — · 0|
|布局|ucrop_fragment_photobox|[2938](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2938)|命中|controls_wrapper / — · 0|
|布局|ucrop_layout_rotate_wheel|[2939](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2939)|命中|RelativeLayout / — · 0|
|布局|ucrop_layout_scale_wheel|[2940](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2940)|命中|— / — · 0|
|布局|ucrop_view|[2941](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2941)|命中|— / — · 0|
|布局|ugc_activity_material_share_back|[2947](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2947)|命中|— / — · 0|
|布局|ugc_activity_native_compose|[2948](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2948)|命中|btn_create_loading / — · 18|
|布局|ugc_activity_share_preview|[2949](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2949)|命中|— / — · 0|
|布局|ugc_authentication_dialog|[2950](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2950)|命中|cardProtocolContainer / — · 3|
|布局|ugc_author_card_crop_fragment|[2951](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2951)|命中|— / — · 0|
|布局|ugc_author_card_figure_container_fragment|[2952](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2952)|命中|main_mask、bottom_shadow / — · 4|
|布局|ugc_author_card_figure_create_fragment|[2953](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2953)|命中|npcDescEt / — · 10|
|布局|ugc_author_card_figure_edit_fragment|[2954](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2954)|命中|buttonSection、editCiteSection / — · 11|
|布局|ugc_author_card_help_dialog_fragment|[2955](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2955)|命中|— / — · 0|
|布局|ugc_author_card_option_dialog|[2956](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2956)|命中|— / — · 0|
|布局|ugc_author_card_preview_dialog_fragment|[2957](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2957)|命中|reportIv / — · 3|
|布局|ugc_author_card_story_guide_item|[2958](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2958)|命中|— / — · 0|
|布局|ugc_author_card_upload_container_fragment|[2959](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2959)|命中|— / — · 0|
|布局|ugc_author_card_upload_edit_fragment|[2960](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2960)|命中|— / — · 0|
|布局|ugc_author_plot_edit_fragment|[2961](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2961)|命中|buttonSection、rewriteButtonSection、plotButtonSection、editCiteSection / — · 25|
|布局|ugc_avatar_preview_cover|[2962](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2962)|命中|ugcAvatarPreviewReportIv / — · 3|
|布局|ugc_avatar_style_item|[2963](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2963)|命中|— / — · 1|
|布局|ugc_avatar_with_delete|[2964](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2964)|命中|— / — · 4|
|布局|ugc_bgm_item_loadmore|[2965](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2965)|命中|— / — · 0|
|布局|ugc_bgm_item_selection|[2966](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2966)|命中|— / — · 0|
|布局|ugc_bottom_item|[2967](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2967)|命中|tabRedDot / tab_indicator · 4|
|布局|ugc_bottom_slide_menu_layout|[2968](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2968)|命中|— / tv_attached_view、tv_unattached_view、fl_delete · 5|
|布局|ugc_center_create_item|[2969](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2969)|命中|itemRedDot / — · 3|
|布局|ugc_center_create_subitem|[2970](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2970)|命中|subItemRedDot / — · 3|
|布局|ugc_center_draft|[2971](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2971)|命中|UGCDraftCount / — · 2|
|布局|ugc_center_more_item_layout|[2972](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2972)|命中|— / — · 0|
|布局|ugc_challenge_guide_dialog|[2973](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2973)|命中|— / — · 0|
|布局|ugc_chat_ability_dialog|[2974](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2974)|命中|— / — · 6|
|布局|ugc_chat_template_fragment|[2975](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2975)|命中|— / — · 4|
|布局|ugc_chat_template_fragment_v2|[2976](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2976)|命中|— / — · 4|
|布局|ugc_common_create_view|[2977](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2977)|命中|— / — · 0|
|布局|ugc_common_editview_with_title|[2978](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2978)|命中|— / — · 0|
|布局|ugc_content_text_input_view|[2979](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2979)|命中|subAlterTag、tag、small_title / — · 9|
|布局|ugc_create_card_plot_fragment|[2980](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2980)|命中|npc_selection、editCiteSection / — · 6|
|布局|ugc_create_figure_fragment_v4|[2981](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2981)|命中|tipsLyt / — · 3|
|布局|ugc_create_figure_lora_section|[2982](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2982)|命中|loraModeSection / — · 0|
|布局|ugc_create_figure_paint_style_section_v2|[2983](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2983)|命中|— / — · 0|
|布局|ugc_create_figure_prompt_section|[2984](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2984)|命中|— / — · 0|
|布局|ugc_create_figure_reference_section|[2985](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2985)|命中|addFigureHintTv / — · 0|
|布局|ugc_create_item_figure_preview|[2986](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2986)|命中|sensitive_lyt / — · 4|
|布局|ugc_create_item_image_indicator|[2987](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2987)|命中|— / — · 0|
|布局|ugc_create_paint_style_item_layout|[2988](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2988)|命中|selectedGroup / — · 6|
|布局|ugc_create_video_background_fragment|[2989](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2989)|命中|templatePlaceholder、bottom / — · 6|
|布局|ugc_create_view_figure_preview|[2990](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2990)|命中|— / — · 2|
|布局|ugc_create_view_figure_preview_state|[2991](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2991)|命中|— / — · 8|
|布局|ugc_create_view_image_create|[2992](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2992)|命中|— / — · 3|
|布局|ugc_create_view_image_generate|[2993](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2993)|命中|createMarkGroup、baseImageFaceSection、img_alert_tag、avatar_modify / — · 23|
|布局|ugc_create_view_image_select|[2994](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2994)|命中|small / — · 5|
|布局|ugc_create_view_profile|[2995](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2995)|命中|personality_info_title、npc_voice_badge、npc_personality_lyt_title、npc_personality_lyt、gender_show_container、npc_name_not_available_zone、gender_editor_container、expand_more · 73|
|布局|ugc_creation_center_dialog|[2996](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2996)|命中|other_arrow、indicator / — · 0|
|布局|ugc_creation_center_entrance_figure|[2997](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2997)|命中|— / — · 14|
|布局|ugc_creation_center_entrance_voice|[2998](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2998)|命中|createVoiceTipTv / — · 13|
|布局|ugc_creation_center_fragment|[2999](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L2999)|命中|indicator、guide_video_create_btn_container / pick_tag · 6|
|布局|ugc_creation_center_fragment_v2|[3000](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3000)|命中|title、ugcDraft / — · 13|
|布局|ugc_creation_create_other_dialog|[3001](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3001)|命中|— / — · 5|
|布局|ugc_creation_create_other_dialog_fallback|[3002](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3002)|命中|— / — · 0|
|布局|ugc_creation_entrance_item|[3003](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3003)|命中|badge、avatars、arrow / — · 3|
|布局|ugc_creation_npc_my_created_fragment|[3004](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3004)|命中|— / — · 0|
|布局|ugc_creation_npc_select_activity|[3005](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3005)|命中|— / — · 3|
|布局|ugc_creation_tab_fragment|[3006](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3006)|命中|indicator、npcAgentCreateBtn / — · 11|
|布局|ugc_draft_box_fragment|[3007](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3007)|命中|— / — · 5|
|布局|ugc_draft_intro_viewholder|[3008](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3008)|命中|— / — · 0|
|布局|ugc_draft_viewholder|[3009](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3009)|命中|— / — · 1|
|布局|ugc_edit_avatar_fragment|[3010](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3010)|命中|— / — · 4|
|布局|ugc_edit_bottom_dialog_layout|[3011](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3011)|命中|— / editPlotAlertTag · 2|
|布局|ugc_edit_npc_dialog|[3012](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3012)|命中|— / — · 0|
|布局|ugc_example_dialogue_item|[3013](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3013)|命中|— / — · 0|
|布局|ugc_example_dialogue_item_with_voice|[3014](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3014)|命中|— / — · 0|
|布局|ugc_figure_avatar_style_dialog|[3015](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3015)|命中|— / — · 6|
|布局|ugc_figure_avatar_style_item|[3016](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3016)|命中|— / — · 6|
|布局|ugc_figure_confirm_fragment_v4|[3017](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3017)|命中|figureReportIv、figureAiMarkTv、avatar_invalid_icon、only_regenerate_btn / — · 17|
|布局|ugc_figure_container_fragment|[3018](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3018)|命中|guideIv / — · 2|
|布局|ugc_figure_mode_select_dialog_fragment_v2|[3019](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3019)|命中|— / — · 1|
|布局|ugc_figure_preview_dialog|[3020](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3020)|命中|— / — · 5|
|布局|ugc_figure_preview_indicator_state_vh|[3021](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3021)|命中|priceTagTv / — · 10|
|布局|ugc_figure_preview_item|[3022](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3022)|命中|— / — · 3|
|布局|ugc_figure_preview_item_vh|[3023](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3023)|命中|sensitive_lyt / — · 8|
|布局|ugc_figure_preview_loading_item|[3024](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3024)|命中|— / — · 0|
|布局|ugc_figure_preview_loading_page_item|[3025](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3025)|命中|— / — · 5|
|布局|ugc_figure_preview_page_item|[3026](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3026)|命中|— / — · 0|
|布局|ugc_figure_preview_realistic_placeholder_item|[3027](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3027)|命中|— / — · 0|
|布局|ugc_figure_preview_state_vh|[3028](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3028)|命中|— / — · 8|
|布局|ugc_figure_realistic_page_placeholder_item|[3029](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3029)|命中|— / — · 0|
|布局|ugc_fragment|[3030](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3030)|命中|— / — · 2|
|布局|ugc_fragment_preview_share_image_item|[3031](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3031)|命中|— / — · 1|
|布局|ugc_fragment_share_preview_container|[3032](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3032)|命中|iv_material_single_avatar、ai_mark_avatar_tv、multi_image_preview_recyclerview / — · 9|
|布局|ugc_gender_select_view|[3033](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3033)|命中|— / — · 3|
|布局|ugc_generated_sound_selected_dialog_fragment|[3034](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3034)|命中|first_voice_container、second_voice_container、third_voice_container / — · 15|
|布局|ugc_group_add_member_list_empty|[3035](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3035)|命中|— / — · 0|
|布局|ugc_group_add_member_list_loading_layout|[3036](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3036)|命中|— / — · 0|
|布局|ugc_group_chat_add_member_item|[3037](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3037)|命中|— / — · 4|
|布局|ugc_group_chat_add_members_dialog|[3038](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3038)|命中|— / — · 1|
|布局|ugc_group_chat_add_members_list_fragment|[3039](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3039)|命中|— / — · 0|
|布局|ugc_group_chat_add_privacy_choose_item|[3040](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3040)|命中|— / — · 6|
|布局|ugc_group_chat_add_prologue_tip_item|[3041](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3041)|命中|— / — · 0|
|布局|ugc_group_chat_add_relationship_btn_item|[3042](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3042)|命中|— / — · 0|
|布局|ugc_group_chat_alert_item|[3043](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3043)|命中|— / — · 0|
|布局|ugc_group_chat_bottom_dialog|[3044](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3044)|命中|— / — · 1|
|布局|ugc_group_chat_create_page|[3045](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3045)|命中|— / — · 1|
|布局|ugc_group_chat_member_item|[3046](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3046)|命中|— / — · 2|
|布局|ugc_group_chat_prologue_add_item|[3047](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3047)|命中|— / — · 6|
|布局|ugc_group_chat_prologue_item|[3048](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3048)|命中|— / — · 6|
|布局|ugc_group_chat_relationship_item|[3049](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3049)|命中|relationAlertTv / — · 7|
|布局|ugc_group_chat_tag_item_binder|[3050](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3050)|命中|tagAlertTv、tagLayout / — · 4|
|布局|ugc_group_chat_title_item|[3051](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3051)|命中|— / — · 5|
|布局|ugc_inspiration_header_item|[3052](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3052)|命中|— / — · 2|
|布局|ugc_inspiration_tab_fragment|[3053](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3053)|命中|loadingView、network_view / — · 9|
|布局|ugc_lora_add_image_item|[3054](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3054)|命中|— / — · 0|
|布局|ugc_lora_create_fragment_v2|[3055](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3055)|命中|— / — · 0|
|布局|ugc_lora_create_loading_fragment|[3056](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3056)|命中|— / — · 0|
|布局|ugc_lora_create_prompt_fragment|[3057](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3057)|命中|— / — · 2|
|布局|ugc_lora_empty_item|[3058](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3058)|命中|— / — · 0|
|布局|ugc_lora_example_item|[3059](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3059)|命中|— / — · 0|
|布局|ugc_lora_figure_add_item|[3060](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3060)|命中|— / — · 0|
|布局|ugc_lora_figure_item|[3061](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3061)|命中|— / — · 0|
|布局|ugc_lora_generate_fragment_v2|[3062](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3062)|命中|— / — · 2|
|布局|ugc_lora_guide_dialog_fragment|[3063](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3063)|命中|— / — · 0|
|布局|ugc_lora_image_item|[3064](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3064)|命中|— / — · 0|
|布局|ugc_lora_learning_fragment_v2|[3065](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3065)|命中|— / — · 0|
|布局|ugc_lora_payment_dialog|[3066](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3066)|命中|description / — · 0|
|布局|ugc_material_image_share|[3067](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3067)|命中|— / — · 0|
|布局|ugc_material_image_share_item|[3068](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3068)|命中|— / — · 0|
|布局|ugc_material_post_result_layout|[3069](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3069)|命中|— / — · 0|
|布局|ugc_material_share_back_fragment|[3070](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3070)|命中|— / — · 0|
|布局|ugc_material_share_figure|[3071](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3071)|命中|— / — · 0|
|布局|ugc_material_share_voice|[3072](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3072)|命中|— / — · 0|
|布局|ugc_material_voice_share|[3073](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3073)|命中|— / — · 0|
|布局|ugc_moment_bottom_view|[3074](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3074)|命中|— / tv_bottom_menu · 6|
|布局|ugc_moment_card_item|[3075](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3075)|命中|— / — · 1|
|布局|ugc_moment_create_item|[3076](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3076)|命中|— / — · 0|
|布局|ugc_moment_loadmore_item_layout|[3077](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3077)|命中|— / — · 0|
|布局|ugc_moment_preview_item|[3078](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3078)|命中|v_attach_mask、ai_mark、tv_new / — · 22|
|布局|ugc_moment_scenes_view|[3079](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3079)|命中|— / — · 0|
|布局|ugc_moment_video_item_layout|[3080](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3080)|命中|v_preview_mask、v_status_mask、ai_mark_tv、iv_error、iv_select / — · 83|
|布局|ugc_native_moment_confirm_create_button|[3081](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3081)|命中|remainTimesTv / — · 3|
|布局|ugc_native_moment_create_introduction_dialog_fragment|[3082](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3082)|命中|— / — · 0|
|布局|ugc_native_moment_fragment|[3083](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3083)|命中|guide_layout / — · 3|
|布局|ugc_native_moment_image_create_fragment|[3084](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3084)|命中|npcDescEt / — · 12|
|布局|ugc_native_moment_image_create_preview_dialog_fragment|[3085](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3085)|命中|reportIv、model_btn、model_name、model_expand / — · 16|
|布局|ugc_native_moment_image_create_preview_fragment|[3086](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3086)|命中|— / — · 0|
|布局|ugc_native_moment_scene_introduction_dialog_fragment|[3087](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3087)|命中|useCardBtn / — · 3|
|布局|ugc_new_voice_synthesis_fragment|[3088](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3088)|命中|— / — · 6|
|布局|ugc_npc_template_item_layout|[3089](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3089)|命中|templateGradient、templateTagIcon、templateUseCount / — · 3|
|布局|ugc_npc_video_history_card|[3090](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3090)|命中|status_mask / — · 9|
|布局|ugc_pick_consort_activity|[3091](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3091)|命中|— / — · 2|
|布局|ugc_pick_consort_binder_vh|[3092](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3092)|命中|— / — · 0|
|布局|ugc_pick_consort_confirm_dialog|[3093](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3093)|命中|— / — · 0|
|布局|ugc_pick_consort_panel|[3094](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3094)|命中|— / — · 7|
|布局|ugc_pick_consort_panel_tag|[3095](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3095)|命中|— / — · 7|
|布局|ugc_pick_consort_state_binder_vh|[3096](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3096)|命中|— / — · 3|
|布局|ugc_plot_img_create_fragment|[3097](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3097)|命中|refer_npc_desc_group、plotButtonSection / — · 21|
|布局|ugc_plot_preview_fragment|[3098](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3098)|命中|— / — · 11|
|布局|ugc_plot_select_npc_dialog|[3099](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3099)|命中|— / — · 0|
|布局|ugc_plot_select_npc_list_fragment|[3100](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3100)|命中|— / — · 0|
|布局|ugc_realistic_auth_add_image_item|[3101](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3101)|命中|— / — · 0|
|布局|ugc_realistic_auth_image_item|[3102](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3102)|命中|— / — · 0|
|布局|ugc_recommend_tag_item|[3103](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3103)|命中|— / — · 0|
|布局|ugc_recommend_tag_list|[3104](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3104)|命中|shimmerLoadingView / — · 0|
|布局|ugc_recording_dialog_fragment|[3105](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3105)|命中|— / — · 50|
|布局|ugc_recording_progress_layout|[3106](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3106)|命中|— / — · 0|
|布局|ugc_refer_view_layout|[3107](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3107)|命中|— / — · 0|
|布局|ugc_search_tag_list|[3108](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3108)|命中|— / — · 0|
|布局|ugc_select_npc_card_dialog|[3109](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3109)|命中|model_btn、model_name、model_expand / — · 14|
|布局|ugc_select_npc_card_list|[3110](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3110)|命中|— / — · 0|
|布局|ugc_series_create_card_item|[3111](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3111)|命中|card_verify_error / — · 16|
|布局|ugc_series_create_page|[3112](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3112)|命中|— / — · 16|
|布局|ugc_series_get_way_select_item|[3113](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3113)|命中|— / — · 0|
|布局|ugc_series_gotcha_rule_dialog|[3114](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3114)|命中|— / — · 0|
|布局|ugc_series_level_select_item|[3115](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3115)|命中|— / — · 0|
|布局|ugc_series_rare_select_item|[3116](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3116)|命中|— / — · 2|
|布局|ugc_series_tier_select_item|[3117](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3117)|命中|— / — · 2|
|布局|ugc_share_material_via_image|[3118](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3118)|命中|share_voice_bitmap / — · 0|
|布局|ugc_share_preview_avatar_bitmap|[3119](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3119)|命中|— / — · 4|
|布局|ugc_share_preview_multi_images_item|[3120](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3120)|命中|— / — · 0|
|布局|ugc_share_preview_template_bitmap|[3121](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3121)|命中|— / — · 4|
|布局|ugc_share_preview_voice_bitmap|[3122](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3122)|命中|— / — · 0|
|布局|ugc_share_voice_material_dialog|[3123](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3123)|命中|— / — · 1|
|布局|ugc_shimmer_card_item|[3124](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3124)|命中|— / — · 0|
|布局|ugc_shimmer_list_header|[3125](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3125)|命中|— / — · 0|
|布局|ugc_shimmer_list_item|[3126](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3126)|命中|— / — · 0|
|布局|ugc_tag_imput_fragment_v2|[3127](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3127)|命中|— / — · 6|
|布局|ugc_tag_input_fragment|[3128](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3128)|命中|— / — · 6|
|布局|ugc_tag_pick_activity_lyt|[3129](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3129)|命中|clean_btn、search_result_fragment_container / — · 5|
|布局|ugc_tag_pick_item|[3130](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3130)|命中|tagTag / — · 14|
|布局|ugc_template_center_fragment|[3131](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3131)|命中|— / — · 2|
|布局|ugc_template_center_item|[3132](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3132)|命中|play_lottie、popular_tag / loading_icon · 0|
|布局|ugc_template_detail_layout|[3133](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3133)|命中|— / — · 2|
|布局|ugc_template_entrance_view_inspire_layout|[3134](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3134)|命中|— / — · 0|
|布局|ugc_template_entrance_view_layout|[3135](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3135)|命中|— / — · 5|
|布局|ugc_template_example_dialogue|[3136](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3136)|命中|— / — · 0|
|布局|ugc_template_example_dialogue_container|[3137](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3137)|命中|— / — · 0|
|布局|ugc_template_figure_attach_view|[3138](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3138)|命中|— / — · 0|
|布局|ugc_template_gen_float_view|[3139](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3139)|命中|— / — · 0|
|布局|ugc_template_generate_fragmrnt|[3140](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3140)|命中|— / — · 3|
|布局|ugc_template_one_word_create_dialog|[3141](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3141)|命中|— / — · 0|
|布局|ugc_template_result_item|[3142](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3142)|命中|— / — · 0|
|布局|ugc_template_result_state_item|[3143](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3143)|命中|— / — · 2|
|布局|ugc_template_state_item|[3144](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3144)|命中|— / — · 2|
|布局|ugc_template_tag_item_layout|[3145](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3145)|命中|— / — · 0|
|布局|ugc_template_tag_view|[3146](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3146)|命中|— / — · 4|
|布局|ugc_text_generate_sound_dialog_fragment|[3147](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3147)|命中|— / — · 22|
|布局|ugc_text_generated_voice_item_layout|[3148](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3148)|命中|— / — · 0|
|布局|ugc_topic_item|[3149](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3149)|命中|— / — · 0|
|布局|ugc_translate_mode_edit_fragment_layout|[3150](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3150)|命中|— / — · 5|
|布局|ugc_translate_mode_edit_item|[3151](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3151)|命中|selectedIv / — · 1|
|布局|ugc_translate_mode_introduction_dialog_fragment|[3152](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3152)|命中|— / — · 0|
|布局|ugc_translate_mode_select_type_dialog_fragment|[3153](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3153)|命中|language_selected_tv、translation_selected_tv / — · 7|
|布局|ugc_user_manage_npc_dialog|[3154](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3154)|命中|— / — · 0|
|布局|ugc_video_create_history_fragment|[3155](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3155)|命中|— / — · 8|
|布局|ugc_video_create_type_dialog|[3156](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3156)|命中|— / — · 13|
|布局|ugc_video_guide_layout|[3157](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3157)|命中|— / — · 1|
|布局|ugc_video_history_item_layout|[3158](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3158)|命中|video_list_status_view / — · 19|
|布局|ugc_video_history_list_fragment_layout|[3159](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3159)|命中|tv_bottom_menu / — · 0|
|布局|ugc_video_item_layout|[3160](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3160)|命中|v_preview_mask、v_status_mask、iv_error、iv_select / — · 0|
|布局|ugc_video_load_more_view|[3161](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3161)|命中|— / — · 0|
|布局|ugc_video_model_select_dialog|[3162](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3162)|命中|— / — · 0|
|布局|ugc_video_model_select_item|[3163](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3163)|命中|— / — · 2|
|布局|ugc_video_npc_tab_layout|[3164](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3164)|命中|— / — · 0|
|布局|ugc_video_place_holder_layout|[3165](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3165)|命中|— / — · 0|
|布局|ugc_video_template_detail_dialog|[3166](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3166)|命中|— / — · 0|
|布局|ugc_video_template_item_layout|[3167](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3167)|命中|gifIcon / — · 4|
|布局|ugc_voice_clone_dialog_fragment|[3168](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3168)|命中|— / — · 0|
|布局|ugc_voice_clone_dialog_item|[3169](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3169)|命中|— / — · 3|
|布局|ugc_voice_generate_text_dialog|[3170](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3170)|命中|loadingBgView、loading_view / — · 11|
|布局|ugc_voice_item_compress|[3171](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3171)|命中|— / — · 0|
|布局|ugc_voice_item_custom_footer|[3172](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3172)|命中|— / — · 9|
|布局|ugc_voice_item_selection|[3173](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3173)|命中|— / — · 9|
|布局|ugc_voice_item_selection_new|[3174](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3174)|命中|— / — · 6|
|布局|ugc_voice_material_container|[3175](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3175)|命中|guideIv / — · 0|
|布局|ugc_voice_material_offical_fragment|[3176](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3176)|命中|— / — · 0|
|布局|ugc_voice_material_personal_fragment|[3177](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3177)|命中|voice_clone_new_tip / — · 2|
|布局|ugc_voice_synthesis_fragment|[3178](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3178)|命中|— / — · 0|
|布局|ugc_voice_upload_dialog|[3179](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3179)|命中|loadingBgView / — · 19|
|布局|ugc_voice_user_custom_container_view|[3180](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3180)|命中|— / — · 0|
|布局|ugc_voice_view_compress|[3181](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3181)|命中|compress_attends_container、compress_options_container、compress_content / compress_mask · 13|
|布局|ugc_voice_view_mine|[3182](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3182)|命中|— / — · 0|
|布局|ugc_voice_view_selections|[3183](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3183)|命中|— / — · 0|
|布局|ugc_voice_view_unset|[3184](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3184)|命中|— / — · 0|
|布局|umeng_p_fi_layout|[3190](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3190)|命中|— / — · 0|
|布局|umeng_p_interstitial_btm_layout|[3191](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3191)|命中|um_interstitial_iv_logo、um_interstitial_tv_title、um_interstitial_tv_content / — · 0|
|布局|umeng_p_interstitial_layout|[3192](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3192)|命中|— / — · 0|
|布局|unregister_confirm_fragment|[3198](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3198)|命中|— / — · 0|
|布局|unregister_give_up_dialog_fragment|[3199](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3199)|命中|— / — · 0|
|布局|update_app_dialog|[3205](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3205)|命中|settingUpdatePb / — · 8|
|布局|upush_notification_banner_layout|[3211](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3211)|命中|— / — · 0|
|布局|upush_notification_shade_layout|[3212](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3212)|命中|— / — · 0|
|布局|user_assets_fragment|[3218](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3218)|命中|— / — · 2|
|布局|user_assets_list_fragment|[3219](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3219)|命中|emptyScrollView / — · 0|
|布局|user_blacklist_activity|[3220](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3220)|命中|— / — · 0|
|布局|user_blacklist_fragment|[3221](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3221)|命中|— / — · 0|
|布局|user_blacklist_item_layout|[3222](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3222)|命中|— / — · 2|
|布局|user_creation_fragment|[3223](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3223)|命中|— / — · 2|
|布局|user_custom_time_picker|[3224](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3224)|命中|— / — · 1|
|布局|user_device_banned_layout|[3225](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3225)|命中|— / — · 0|
|布局|user_edit_common_title_bar|[3226](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3226)|命中|— / — · 0|
|布局|user_edit_profile_fragment|[3227](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3227)|命中|setting_group / — · 5|
|布局|user_emergency_contact_edit_fragment|[3228](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3228)|命中|— / — · 0|
|布局|user_fragment_h5_personal_center|[3229](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3229)|命中|— / — · 1|
|布局|user_goods_list_card_grid_layout|[3230](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3230)|命中|— / — · 0|
|布局|user_goods_list_fragment|[3231](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3231)|命中|emptyScrollView / — · 1|
|布局|user_highlight_fragment|[3232](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3232)|命中|emptyScrollView / — · 0|
|布局|user_highlight_item|[3233](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3233)|命中|video_badge / — · 2|
|布局|user_introduction_edit_layout|[3234](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3234)|命中|— / — · 1|
|布局|user_invite_new_dialog_fragment|[3235](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3235)|命中|— / — · 1|
|布局|user_limit_dialog_fragment|[3236](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3236)|命中|— / — · 1|
|布局|user_market_fragment|[3237](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3237)|命中|— / — · 0|
|布局|user_market_tab_view|[3238](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3238)|命中|— / — · 0|
|布局|user_master_detail_dialog_fragment|[3239](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3239)|命中|loadingButton / — · 9|
|布局|user_my_personal_activity|[3240](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3240)|命中|— / — · 0|
|布局|user_note_book_center_page|[3241](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3241)|命中|— / — · 1|
|布局|user_notebook_create_page|[3242](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3242)|命中|unauthorizedLayout、errorLayout / — · 11|
|布局|user_notebook_material_entry_view|[3243](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3243)|命中|iconAddIv / — · 4|
|布局|user_npc_long_click_guide_view|[3244](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3244)|命中|— / — · 0|
|布局|user_npc_moment_item_layout|[3245](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3245)|命中|moment_list_status_view / — · 8|
|布局|user_npc_moment_item_view|[3246](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3246)|命中|shadow、view_more_tv / — · 4|
|布局|user_personal_assets_fragment|[3247](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3247)|命中|— / — · 4|
|布局|user_personal_layout|[3248](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3248)|命中|profile_bg_color、profile_bg、profile_bg_pag、profile_bg_dim、profile_bg_bottom_gradient、profile_blur_bg、profile_top_mask、avatar_camera_overlay、vip_icon_layout、spend_level_ta · 46|
|布局|user_personal_npc_item_layout|[3249](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3249)|命中|topTag / — · 6|
|布局|user_profile_analyze_info_section|[3250](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3250)|命中|— / — · 0|
|布局|user_profile_banner_image_item|[3251](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3251)|命中|— / — · 0|
|布局|user_profile_banner_vip_item|[3252](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3252)|命中|— / — · 0|
|布局|user_profile_edit_column_item|[3253](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3253)|命中|— / — · 1|
|布局|user_profile_fragment|[3254](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3254)|命中|profile_bg_color、profile_bg、profile_bg_pag、profile_bg_dim、profile_bg_bottom_gradient、profile_blur_bg、profile_top_mask、invite_btn、inviteBtnBadge、inviteBtnCount、discord_btn · 87|
|布局|user_profile_function_cell_layout|[3255](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3255)|命中|badge / — · 1|
|布局|user_profile_gems_view|[3256](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3256)|命中|— / — · 0|
|布局|user_profile_list_create_btn_layout|[3257](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3257)|命中|— / — · 0|
|布局|user_profile_list_create_item|[3258](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3258)|命中|beta_tag / — · 0|
|布局|user_profile_list_draft_grid_layout|[3259](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3259)|命中|— / — · 3|
|布局|user_profile_list_group_layout|[3260](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3260)|命中|topTag、privateTag、moreIv / — · 5|
|布局|user_profile_list_header_banner_item|[3261](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3261)|命中|— / — · 0|
|布局|user_profile_list_header_layout|[3262](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3262)|命中|banner / — · 0|
|布局|user_profile_list_npc_create_count|[3263](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3263)|命中|— / — · 0|
|布局|user_profile_list_npc_grid_layout|[3264](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3264)|命中|reviewTag / — · 5|
|布局|user_profile_list_npc_layout|[3265](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3265)|命中|topTag、privateTag、moreIv / — · 12|
|布局|user_profile_list_status_layout|[3266](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3266)|命中|— / — · 0|
|布局|user_profile_memory_item|[3267](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3267)|命中|topTag / — · 12|
|布局|user_profile_modify_fragment|[3268](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3268)|命中|emergency_contact、gender_preference、background_card、background_thumbnail_pag / — · 12|
|布局|user_profile_modify_item_activity|[3269](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3269)|命中|— / — · 2|
|布局|user_profile_modify_name_fragment|[3270](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3270)|命中|— / — · 1|
|布局|user_profile_operaion|[3271](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3271)|命中|operation_badge / — · 87|
|布局|user_profile_page_banner|[3272](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3272)|命中|— / — · 6|
|布局|user_profile_plot_card_item|[3273](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3273)|命中|from_story、fromNovel / — · 5|
|布局|user_profile_top_icon_item_layout|[3274](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3274)|命中|— / — · 0|
|布局|user_school_edit_fragment|[3275](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3275)|命中|— / — · 2|
|布局|user_school_info_item|[3276](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3276)|命中|— / — · 0|
|布局|user_school_year_dialog_fragment|[3277](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3277)|命中|— / — · 0|
|布局|user_self_setting_fragment|[3278](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3278)|命中|— / — · 0|
|布局|user_shool_search_layout|[3279](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3279)|命中|cancelBtn / — · 3|
|布局|user_subscribe_list_fragment|[3280](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3280)|命中|— / — · 1|
|布局|user_subscribe_list_item_layout|[3281](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3281)|命中|— / — · 7|
|布局|user_tag_flow_layout|[3282](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3282)|命中|schoolTagTv、titleTagTv / — · 133|
|布局|user_title_count_text_view|[3283](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3283)|命中|— / — · 0|
|布局|user_title_more_image_view|[3284](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3284)|命中|— / — · 87|
|布局|user_title_none_text_view|[3285](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3285)|命中|— / — · 0|
|布局|user_voyage_guide_dialog_fragment|[3286](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3286)|命中|videoContainer / — · 4|
|布局|verify_telephone_fragment|[3292](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3292)|命中|— / — · 2|
|布局|view_alipay_activity_badge|[3298](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3298)|命中|— / — · 0|
|布局|view_alipay_promo_badge|[3299](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3299)|命中|— / — · 0|
|布局|vip_ad_free_gate_dialog|[3305](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3305)|命中|— / — · 3|
|布局|vip_detail_explanation_item|[3306](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3306)|命中|— / — · 0|
|布局|vip_detail_fragment_v3|[3307](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3307)|命中|not_vip_header_layout_0、sub_list、vip_header_layout_0、vip_identity_ic、alipay_badge_container、vip_detail_subScribe_success_bg / — · 62|
|布局|vip_detail_item_claim_layout|[3308](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3308)|命中|— / — · 0|
|布局|vip_detail_item_feature_layout|[3309](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3309)|命中|— / — · 0|
|布局|vip_detail_item_feature_title_with_deco|[3310](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3310)|命中|— / — · 0|
|布局|vip_detail_privilege_category_item|[3311](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3311)|命中|— / — · 14|
|布局|vip_detail_privilege_detail_item|[3312](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3312)|命中|— / — · 0|
|布局|vip_detail_privilege_foot_item|[3313](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3313)|命中|— / — · 0|
|布局|vip_detail_privilege_item|[3314](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3314)|命中|— / — · 13|
|布局|vip_detail_privilege_page|[3315](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3315)|命中|indicator / — · 2|
|布局|vip_detail_privilege_title_item|[3316](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3316)|命中|— / — · 0|
|布局|vip_detail_sub_item|[3317](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3317)|命中|top_tip、promo_container / — · 19|
|布局|vip_detail_tab_layout|[3318](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3318)|命中|badge / — · 0|
|布局|vip_dialog_about_expired|[3319](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3319)|命中|— / — · 3|
|布局|vip_discount_dialog|[3320](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3320)|命中|— / — · 4|
|布局|vip_gift_pack_widget|[3321](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3321)|命中|gift_pack_widget_root、gift_pack_widget_indicator / — · 0|
|布局|vip_home_claim_notify_view|[3322](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3322)|命中|— / — · 2|
|布局|vip_home_claimbtn_notify_view|[3323](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3323)|命中|— / — · 1|
|布局|vip_introduction_header_binder|[3324](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3324)|命中|— / — · 0|
|布局|vip_introduction_new_binder|[3325](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3325)|命中|— / — · 0|
|布局|vip_introduction_pro_binder|[3326](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3326)|命中|— / — · 1|
|布局|vip_subscribe_success|[3327](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3327)|命中|— / — · 0|
|布局|vip_subscription_item|[3328](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3328)|命中|— / — · 0|
|布局|vip_subscription_view|[3329](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3329)|命中|expiredText、cancel_tips、subscribeGroup / — · 0|
|布局|vip_view_rewards_action|[3330](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3330)|命中|— / — · 4|
|布局|vip_view_subscription_state|[3331](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3331)|命中|subscription_action_red_dot、subscription_action_deduction / — · 3|
|布局|vip_wallet_tab|[3332](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3332)|命中|— / — · 0|
|布局|vip_watch_ad_item_layout|[3333](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3333)|命中|— / — · 0|
|布局|vip_xingye_upgrade_dialog|[3334](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3334)|命中|— / — · 6|
|布局|voyage_agree_link_dialog|[3340](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3340)|命中|— / — · 1|
|布局|voyage_detail_payment_view|[3341](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3341)|命中|processing、loadingButton / — · 19|
|布局|voyage_npc_personality_empty_item|[3342](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3342)|命中|— / — · 0|
|布局|voyage_npc_personality_item|[3343](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3343)|命中|unlockBtn / — · 6|
|布局|voyage_npc_personality_private_entry_item|[3344](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3344)|命中|new_badge / — · 5|
|布局|voyage_payment_simple_view|[3345](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3345)|命中|— / — · 6|
|布局|voyage_switch_chat_dialog|[3346](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3346)|命中|— / — · 0|
|布局|voyage_with_draw_channel_view|[3347](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3347)|命中|has_bind_ly、un_bind_ly / — · 8|
|布局|voyage_with_draw_fragment|[3348](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3348)|命中|tv_remove_all、btn_withdraw_default、signContainer / — · 14|
|布局|wallet_container_fragment|[3354](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3354)|命中|— / — · 0|
|布局|wallet_fragment|[3355](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3355)|命中|gift_pack_container、gift_pack_indicator、alipay_badge_container、activity_banner_iv、season_discount_subtitle、entrance_rv / — · 20|
|布局|weaver_alertable_edit_text_view|[3361](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3361)|命中|fixedScrollEditText、editText、additionalBtn、autoOptimize / — · 6|
|布局|web_fragment|[3367](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3367)|命中|errorCloseBtn / — · 2|
|布局|web_tencent_login_verify_fragment|[3368](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3368)|命中|debugHintTv / — · 0|
|布局|widget_pns_action_bar|[3374](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3374)|命中|— / — · 0|
|布局|widget_pns_optional_viewgroup|[3375](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3375)|命中|— / — · 0|
|布局|widget_pns_protocol|[3376](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3376)|命中|— / — · 0|
|布局|xing_ruo_chat_page_layout|[3382](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3382)|命中|toNewMsgBtn / — · 1|
|布局|xing_ruo_message_item|[3383](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3383)|命中|selectView、search_view、multiImageView、emojiIv、rephraseLayout / — · 39|
|变体|layout-land/anythink_myoffer_half_screen_empty_info|[3389](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3389)|命中|RelativeLayout  → anythink_myoffer_rl_root、anythink_myoffer_include_invalid_button · anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_btn_close_shade_id、anythink_myoffer_ad_lable、anythink|
|变体|layout-land/anythink_myoffer_half_screen_horizontal|[3390](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3390)|命中|RelativeLayout  → anythink_myoffer_rl_root、anythink_myoffer_include_invalid_button · anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_btn_close_shade_id、anythink_myoffer_ad_lable、anythink|
|变体|layout-land/anythink_myoffer_half_screen_vertical|[3391](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3391)|命中|RelativeLayout  → anythink_myoffer_rl_root、anythink_myoffer_include_invalid_button · anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_ad_lable、anythink_myoffer_btn_close_shade_id、anythink|
|变体|layout-land/anythink_myoffer_panel_view_bottom_banner|[3392](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3392)|命中|RelativeLayout  → anythink_myoffer_ll_title_desc_container、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_invalid_button · anythink_myoffer_include_invalid_button / — · 0|
|变体|layout-land/anythink_myoffer_panel_view_bottom_banner_without_icon|[3393](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3393)|命中|RelativeLayout  → LinearLayout、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_invalid_button · anythink_myoffer_include_invalid_button / — · 0|
|变体|layout-land/anythink_myoffer_panel_view_empty_info|[3394](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3394)|命中|RelativeLayout  → anythink_myoffer_panel_cta_layout、anythink_myoffer_include_4_element · — / — · 0|
|变体|layout-land/anythink_myoffer_panel_view_full_screen_empty_info|[3395](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3395)|命中|RelativeLayout  → anythink_myoffer_ll_title_desc_container、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_invalid_button · anythink_myoffer_include_invalid_button / — · 0|
|变体|layout-land/anythink_privace_policy_layout|[3396](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3396)|命中|RelativeLayout  → anythink_policy_loading_view、anythink_policy_content_view · — / — · 0|
|变体|layout-land/material_clock_period_toggle_land|[3397](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3397)|命中|MaterialButtonToggleGroup  → material_clock_period_am_button、material_clock_period_pm_button · material_clock_period_toggle / — · 0|
|变体|layout-land/material_timepicker|[3398](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3398)|命中|merge  → guideline、material_clock_display、material_clock_period_toggle、material_clock_face · — / — · 0|
|变体|layout-land/mtrl_picker_header_dialog|[3399](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3399)|命中|merge  → mtrl_picker_header、View · — / — · 0|
|变体|layout-land/sdm_myoffer_endcard_improve_second_endcard|[3400](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3400)|命中|RelativeLayout  → sdm_myoffer_second_ec_container · — / — · 0|
|变体|layout-land/sdm_myoffer_feedback|[3401](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3401)|命中|RelativeLayout  → sdm_myoffer_feedback_container、sdm_myoffer_feedback_iv_close · — / — · 0|
|变体|layout-land/sdm_myoffer_full_screen|[3402](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3402)|命中|RelativeLayout  → sdm_myoffer_banner_view_id、sdm_myoffer_player_view_id、sdm_myoffer_include_guide2click_mask、sdm_myoffer_banner_view_for_anim_player_id、sdm_myoffer_player_view_progress_bar · sdm_myoff|
|变体|layout-land/sdm_myoffer_half_screen_empty_info|[3403](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3403)|命中|RelativeLayout  → sdm_myoffer_rl_root、sdm_myoffer_include_invalid_button · sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_shake_border_view、sdm_myoffer_include_invalid_button|
|变体|layout-land/sdm_myoffer_half_screen_horizontal|[3404](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3404)|命中|RelativeLayout  → sdm_myoffer_rl_root、sdm_myoffer_include_invalid_button · sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_include_invalid_button / — · 0|
|变体|layout-land/sdm_myoffer_half_screen_vertical|[3405](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3405)|命中|RelativeLayout  → sdm_myoffer_rl_root、sdm_myoffer_include_invalid_button · sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_include_invalid_button / — · 0|
|变体|layout-land/sdm_myoffer_inctask_count_down_skip|[3406](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3406)|命中|RelativeLayout  → sdm_myoffer_inctask_container、sdm_myoffer_inctask_close_view · sdm_myoffer_inctask_desc / — · 0|
|变体|layout-land/sdm_myoffer_inctask_count_down_skip_double|[3407](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3407)|命中|RelativeLayout  → sdm_myoffer_inctask_container、sdm_myoffer_inctask_close_view · sdm_myoffer_inctask_desc、sdm_myoffer_inctask_double_second_reward_text / — · 0|
|变体|layout-land/sdm_myoffer_inctask_qa|[3408](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3408)|命中|RelativeLayout  → sdm_myoffer_inctask_container、sdm_myoffer_inctask_close_view · sdm_myoffer_inctask_right_hint / — · 0|
|变体|layout-land/sdm_myoffer_panel_view_bottom_banner|[3409](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3409)|命中|RelativeLayout  → sdm_myoffer_ll_title_desc_container、sdm_myoffer_panel_cta_layout、sdm_myoffer_include_invalid_button · sdm_myoffer_include_invalid_button / — · 0|
|变体|layout-land/sdm_myoffer_panel_view_bottom_banner_without_icon|[3410](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3410)|命中|RelativeLayout  → LinearLayout、sdm_myoffer_panel_cta_layout、sdm_myoffer_include_invalid_button · sdm_myoffer_include_invalid_button / — · 0|
|变体|layout-land/sdm_myoffer_panel_view_empty_info|[3411](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3411)|命中|RelativeLayout  → sdm_myoffer_panel_cta_layout、sdm_myoffer_include_4_element · — / — · 0|
|变体|layout-land/sdm_myoffer_panel_view_full_screen_empty_info|[3412](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3412)|命中|RelativeLayout  → sdm_myoffer_ll_title_desc_container、sdm_myoffer_panel_cta_layout、sdm_myoffer_include_invalid_button · sdm_myoffer_include_invalid_button / — · 0|
|变体|layout-land/sdm_myoffer_scale_first|[3413](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3413)|命中|RelativeLayout  → view_main、sdm_iv_left_top、sdm_iv_left_bottom、sdm_iv_right_top、sdm_iv_right_bottom · — / view_main · 0|
|变体|layout-land/sdm_myoffer_scale_second|[3414](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3414)|命中|RelativeLayout  → view_main、sdm_iv_left、sdm_iv_right_top、sdm_iv_right_bottom · — / view_main · 0|
|变体|layout-land/sdm_myoffer_scale_third|[3415](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3415)|命中|RelativeLayout  → view_main、sdm_iv_left_01、sdm_iv_left_02、sdm_iv_left_03、sdm_iv_left_04、sdm_iv_right_01 · — / view_main · 0|
|变体|layout-ldrtl/material_textinput_timepicker|[3416](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3416)|命中|LinearLayout  → material_clock_period_toggle、material_timepicker_textinput_display · — / — · 0|
|变体|layout-sw600dp/design_layout_snackbar|[3417](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3417)|命中|view  · — / — · 0|
|变体|layout-sw600dp/mtrl_layout_snackbar|[3418](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3418)|命中|view  · — / — · 0|
|变体|layout-watch/abc_alert_dialog_button_bar_material|[3419](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3419)|命中|ButtonBarLayout  → button3、button2、button1 · — / — · 0|
|变体|layout-watch/abc_alert_dialog_title_material|[3420](../../references/xingye-2.65.213/02-xingye-ui-spec.md#L3420)|命中|LinearLayout  → title_template、titleDividerNoCustom · titleDividerNoCustom / — · 0|

## 星野逐图核验

图号链接到还原 PNG。每组先查来源，再列具体状态。原文行只指专题，不是逐图说明。拆分标记为人工挑出的最低复查范围，未标记的仍需实机核验。

### 01-login-telephone 手机登录页 

login_telephone_fragment.xml：包内；login_one_key_dialog_layout.xml：包内；verify_telephone_fragment.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s01-01](../../references/xingye-2.65.213/ui-renders/screens/s01-01-phone-input.png)|手机号输入未满态|冷启动未登录或切换账号进入手机登录页，输入未满 11 位且未勾选协议|顶部仅显示关闭与「密码登录」切换入口；号码区含 +86 区号与输入框，密码/验证码区隐藏；底部主按钮置灰禁用|[3.2](03-xingye-features-spec.md#L95)|缺|—|
|[s01-02](../../references/xingye-2.65.213/ui-renders/screens/s01-02-sms-countdown.png)|验证码输入与倒计时态|输入有效 11 位手机号并勾选协议后点击获取验证码|验证码分组展开；原「获取验证码」控件切换为独立倒计时控件「56s 后重发」；底部主按钮点亮金色|[3.2](03-xingye-features-spec.md#L95)|缺|—|
|[s01-03](../../references/xingye-2.65.213/ui-renders/screens/s01-03-password-mode.png)|密码登录切换态|点击右上角「密码登录」切换登录方式|验证码分组隐藏，密码输入组显出（含密文切换与找回密码入口）；顶部切换文案变为「验证码登录」|[3.2](03-xingye-features-spec.md#L95)|缺|—|
|[s01-04](../../references/xingye-2.65.213/ui-renders/screens/s01-04-error-loading.png)|校验报错与提交加载态|提交验证时网络请求进行中，或密码/验证码校验失败|提交按钮内文字隐藏、独立等待图标显出；输入框边框切换珊瑚红 #F55762 并展示红字报错与风控提示|[3.2](03-xingye-features-spec.md#L95)|缺|拆|

### 02-main-onboarding 首次兴趣偏好冷启动 

main_onboarding_fragment_v2.xml：包内；assets/onboarding/config.json：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s02-01](../../references/xingye-2.65.213/ui-renders/screens/s02-01-gender-age-init.png)|初始空选与跳过态|新账号首次登录进入冷启动引导页|招呼标题+性别三选项+年龄分段未选；全年龄副标题 age_all_sub_title 为 gone；右上保留「跳过」入口，底部「进入星野」弱化|[3.3](03-xingye-features-spec.md#L111)|缺|—|
|[s02-02](../../references/xingye-2.65.213/ui-renders/screens/s02-02-interest-tags.png)|性别与题材偏好选中态|用户选择偏好性别（最多3项）与偏好题材（最多5项）|选中标签显示金色边框 #FFD980 与 14% 金色填充，右上角显示已选计数「3/5」，底部按钮高亮可提交|[3.3](03-xingye-features-spec.md#L111)|缺|—|
|[s02-03](../../references/xingye-2.65.213/ui-renders/screens/s02-03-style-group.png)|视觉画风偏好选择态|进入风格偏好配置组（精选/动漫/写实/国风/可爱/创意）|2 列视觉预览卡网格替代纯文字标签，选中卡片带金色角标勾与外光晕|[3.3](03-xingye-features-spec.md#L111)|缺|—|
|[s02-04](../../references/xingye-2.65.213/ui-renders/screens/s02-04-minor-all-age.png)|全年龄入口与未成年提示态|用户点选「18 岁以下」或触发全年龄保护确认|age_all_sub_title 由 gone 变为 visible，展开青少年保护说明与内容分级限制，底部入口切换为「以全年龄模式进入」|[3.3](03-xingye-features-spec.md#L111)|缺|—|

### 03-main-feed-discover 首页主框架与发现推荐流 

main_fragment.xml：包内；feed_fragment_v2.xml：包内；feed_water_fall_npc_item.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s03-01](../../references/xingye-2.65.213/ui-renders/screens/s03-01-immersive-feed.png)|全屏沉浸角色推荐流|进入发现默认「推荐」频道，全屏竖向翻页浏览智能体|全屏立绘底图 + 顶部频道切换/搜索/侧栏按钮 + 右侧悬浮互动栏（关注/赞/星念/分享）+ 左下角色简介与开场白 + 底部 5 Tab 导航|[3.4](03-xingye-features-spec.md#L121)|缺|—|
|[s03-02](../../references/xingye-2.65.213/ui-renders/screens/s03-02-waterfall-square.png)|双列瀑布流发现广场|切换至「广场」频道浏览角色卡、剧情卡、记忆卡混排瀑布流|2 列不等高瀑布流卡片；角标显示类型图标（动态/群聊/回忆），底部叠加头像、角色名、作者与连接数|[3.4](03-xingye-features-spec.md#L121)|缺|—|
|[s03-03](../../references/xingye-2.65.213/ui-renders/screens/s03-03-dislike-feedback.png)|负反馈与减少推荐弹层|长按推荐流卡片或点击更多触发负反馈|全屏压暗覆盖底部面板；提供「不感兴趣」「减少此类题材」「屏蔽该作者」与「举报」独立操作，结果回传推荐流|[3.4](03-xingye-features-spec.md#L121)|缺|—|
|[s03-04](../../references/xingye-2.65.213/ui-renders/screens/s03-04-swipe-guide-skeleton.png)|首访右滑引导与空态降级|首次访问推荐流触发手势引导，或弱网时展示通用状态视图|叠加半透明手势提示浮层（对应 Lottie feed_right_swipe_drag_guide）与下方骨架加载占位卡，不破坏导航栏|[3.4](03-xingye-features-spec.md#L121)|缺|拆|

### 04-npc-search 搜索广场与分类结果页 

npc_search_square_fragment.xml：包内；npc_search_result_fragment.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s04-01](../../references/xingye-2.65.213/ui-renders/screens/s04-01-search-square.png)|搜索广场默认态|点击发现页右上角搜索图标进入搜索入口|顶部搜索框含搜索图标，清除与「取消」按钮初始为 gone；下方单容器载入搜索历史、猜你想搜（换一换）与热门榜|[3.5](03-xingye-features-spec.md#L137)|缺|—|
|[s04-02](../../references/xingye-2.65.213/ui-renders/screens/s04-02-search-suggest.png)|输入关键词实时联想态|在搜索框输入「谢清」触发即时联想|清除图标与右侧「取消」按钮从 gone 转为 visible；单容器切为联想词列表并高亮命中字|[3.5](03-xingye-features-spec.md#L137)|缺|—|
|[s04-03](../../references/xingye-2.65.213/ui-renders/screens/s04-03-search-results.png)|多标签分类搜索结果态|提交搜索词「谢清晏」加载分类结果列表|顶部展开 6 类结果 Tab（综合/智能体/剧情/群聊/动态/用户），下方为下拉刷新列表与直达聊天气泡入口|[3.5](03-xingye-features-spec.md#L137)|缺|—|
|[s04-04](../../references/xingye-2.65.213/ui-renders/screens/s04-04-search-error-retry.png)|结果断网异常与重试态|搜索结果请求失败或超时|顶部搜索栏与分类 Tab 保留在重试容器外，仅列表区域切换为独立错误图 +「抱歉，网络错误」+ 金色「再试试」按钮|[3.5](03-xingye-features-spec.md#L137)|缺|—|

### 05-chat-single-main 单聊主屏全场景与背景层 

chat_page_with_bg_v2.xml：包内；chat_page_background_view_v2.xml：包内；chat_page_container.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s05-01](../../references/xingye-2.65.213/ui-renders/screens/s05-01-normal-chat.png)|常规沉浸对话态|进入智能体单聊会话，加载立绘底图、顶部信息栏、消息流与底部输入栏|ChatPageBackgroundViewV2 铺底，topMask 133dp 顶部压暗渐变；npcStatusEntryBtn/toNewMsgBtn/alertContainer 为 gone；消息夹在 topBarrier 与 bottomView 之间|[5.2](03-xingye-features-spec.md#L207)|缺|—|
|[s05-02](../../references/xingye-2.65.213/ui-renders/screens/s05-02-video-bg-immersive.png)|动态视频背景双击沉浸态|启用动态视频背景并双击聊天空白区域进入纯净观赏|消息列表与输入栏渐隐退场；bgControllerView 与 videoPrTagView 显示「动态背景」角标、静音与退出全屏浮控|[5.2](03-xingye-features-spec.md#L207)|缺|—|
|[s05-03](../../references/xingye-2.65.213/ui-renders/screens/s05-03-alert-overlay.png)|阻断提醒加暗覆层态|命中有效聊天提醒（ig3:5840-5863：版本变更/内容分级/合规提醒）|alertContainer 全屏覆于消息与顶栏之上；blurIv 模糊压暗，居中 280dp 圆角窗 (#282A2E)，16sp 标题 + 14sp 副标题 + 0.5dp 分隔线 + 48dp #FFD980 确认键|[5.2](03-xingye-features-spec.md#L207)|缺|—|
|[s05-04](../../references/xingye-2.65.213/ui-renders/screens/s05-04-status-pill-newmsg.png)|角色状态胶囊与回底浮标态|用户上翻历史时收到新回复，且角色触发状态更新与星缘升级横幅|顶栏下方展开 32dp 半透黑胶囊 npcStatusEntryBtn（#FFD980「查看TA的状态」+ emoji）；右下角 44dp toNewMsgBtn 浮出未读回底|[5.2](03-xingye-features-spec.md#L207)|缺|—|

### 06-chat-ai-message AI 消息气泡与思考/多选态 

chat_ai_message_item_v2.xml：包内；chat_ai_message_loading_item_v2.xml：包内；chat_thinking_view.xml：包内；chat_bad_feedback_fragment.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s06-01](../../references/xingye-2.65.213/ui-renders/screens/s06-01-loading-first-chunk.png)|等待首段内容独立占位行|用户发出消息后，等待 AI 返回首段 token（chat_reply_loading_time_ms=60000）|插入独立占位行 chat_ai_message_loading_item_v2（与已有气泡解耦），带 120fps 三点动画；底部输入栏右侧切换为「停止生成」方块|[5.3](03-xingye-features-spec.md#L223)|缺|—|
|[s06-02](../../references/xingye-2.65.213/ui-renders/screens/s06-02-thinking-streaming.png)|深度思考「内心OS」与流式输出|开启思考模型后收到思维链与正文流式输出|气泡内顶部嵌入 chat_thinking_view：「内心OS」#59FFFFFF + 12dp 展开箭头 + 浅灰思考独白 + 0.5dp #19FFFFFF 分隔线；下方实时打字机输出正文与斜体括号旁白|[5.3](03-xingye-features-spec.md#L223)|缺|—|
|[s06-03](../../references/xingye-2.65.213/ui-renders/screens/s06-03-inline-continue-loading.png)|原位续写加载态（不另起行）|点击已有 AI 气泡底部操作条的「继续回复」按钮（adapter.f:1181-1189）|保留原气泡完整正文与阅读位置，仅把 rephraseLayout 中的 goOnIc 图标原位切换为旋转 goon_loading，绝不插入新占位行|[5.4](03-xingye-features-spec.md#L247)|缺|—|
|[s06-04](../../references/xingye-2.65.213/ui-renders/screens/s06-04-longpress-multiselect.png)|长按菜单与多选制作记忆态|长按 AI 消息呼出消息级菜单，或进入多选模式勾选片段|气泡外 selectView 多选圆框与 32dp senderAvatar 显示；悬浮菜单提供重说/改写/回溯/复制/多选/质量反馈；底部输入栏替换为多选工具栏|[5.4](03-xingye-features-spec.md#L247)|缺|—|

### 07-chat-bottom-panels 单聊输入底栏与扩展面板 

chat_view_bottom_bar_layout.xml：包内；chat_recommend_pager_lyt.xml：包内；chat_voice_input_dialog.xml：包内；product-config.json：待查

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s07-01](../../references/xingye-2.65.213/ui-renders/screens/s07-01-default-input.png)|默认输入与历史同步提示|单聊默认键盘收起态，存在可同步历史聊天提示条|syncAsideLyt 半透条提示「同步和TA的历史聊天记录」；主输入栏含语音键、500 字输入框、灵感星标与带红点「+」扩展入口|[5.3](03-xingye-features-spec.md#L223)|缺|—|
|[s07-02](../../references/xingye-2.65.213/ui-renders/screens/s07-02-voice-recording.png)|按住说话语音录制态|切换至语音输入并长按「按住说话」（最长 60s，静默检测 1.5s）|弹出声波波形与实时转写浮层，底部按住区高亮金色脉冲，上滑呈现红色取消热区与 60s 计时|[9.1](03-xingye-features-spec.md#L535)|缺|—|
|[s07-03](../../references/xingye-2.65.213/ui-renders/screens/s07-03-recommend-inspiration.png)|回复灵感推荐面板态|点击输入框内灵感星标按钮（SingleChatBottomView:1733）|动画展开 recommendPanel 同时隐藏输入框内推荐图标；展示 3 条带括号动作的候选回复卡片 + 换一批 + 关联星念槽位入口|[5.3](03-xingye-features-spec.md#L223)|缺|—|
|[s07-04](../../references/xingye-2.65.213/ui-renders/screens/s07-04-lab-function-grid.png)|聊天实验室「+」功能面板态|点击底栏「+」展开 functionPanel（按 product-config.json chat_function_order 排序）|functionPanel 从 invisible 切为 visible，4 列图标宫格展示 TA 的手机、秘密空间、穿搭、时刻、朋友圈(NEW)、星光手账、亿梦异闻、平行存档、重置等|[5.4](03-xingye-features-spec.md#L247)|缺|—|

### 08-chat-rephrase-backtrack 重说、手动改写与回溯撤回 

chat_rephrase_dialog_fragment.xml：包内；chat_rephrase_input_fragment.xml：包内；product-config.json：待查

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s08-01](../../references/xingye-2.65.213/ui-renders/screens/s08-01-rephrase-candidates.png)|重说候选翻页选择态|点击 AI 气泡重说图标，弹出候选回复翻页面板|标题「重说」+ 副标题「选择以下重说内容 或者 输入改写智能体消息」；中间 ViewPager 配前后按钮与页码「2 / 3」；底部展示免费/VIP 额度与星念管理入口|[5.4](03-xingye-features-spec.md#L247)|缺|—|
|[s08-02](../../references/xingye-2.65.213/ui-renders/screens/s08-02-rephrase-offline.png)|重说断网异常重试态|拉取重说候选时网络中断或超时|翻页内容隐藏，切换为独立断网图文区（「抱歉，网络错误」+「再试试」），底部「手动改写」仍可本地使用不受阻塞|[5.4](03-xingye-features-spec.md#L247)|缺|—|
|[s08-03](../../references/xingye-2.65.213/ui-renders/screens/s08-03-manual-rewrite.png)|手动改写编辑态（500字限）|点击「手动改写」进入文本替换表单（chat_rephrase_input_fragment）|展开多行编辑框保留原 AI 文本并展示实时字数「78 / 500」，支持快捷插入括号动作，确认后原位替换且不改变上下文分支点|[5.4](03-xingye-features-spec.md#L247)|缺|—|
|[s08-04](../../references/xingye-2.65.213/ui-renders/screens/s08-04-backtrack-vs-recall.png)|回溯与撤回边界确认态|对历史角色消息点「回溯」（保留该条）或对历史用户消息点「撤回」（从该条起清除）|明确对比删除边界预览与剩余回溯窗口（30天/500条参数与额度消耗），避免误删重要剧情节点|[5.5](03-xingye-features-spec.md#L274)|缺|—|

### 09-chat-model-settings-bg 模型切换、聊天设置与背景 

chat_model_switch_v2_dialog_fragment.xml：包内；chat_model_switch_v2_card.xml：包内；chat_full_settings_fragment.xml：包内；chat_background_setting_dialog_fragment_layout.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s09-01](../../references/xingye-2.65.213/ui-renders/screens/s09-01-model-switch.png)|模型选择卡片弹层态|点击聊天设置或顶部模型入口打开模型切换面板|滚动列表承载 chat_model_switch_v2_card：独立分区呈现名称、NEW/权益标签、星钻价格、限额计数与勾选状态，底部含可选全局开关|[5.6](03-xingye-features-spec.md#L286)|缺|—|
|[s09-02](../../references/xingye-2.65.213/ui-renders/screens/s09-02-chat-full-settings.png)|聊天全量设置页态|点击聊天页右上角「···」进入完整会话设置|顶部独立「我的对话设定」身份卡（头像/标签/专属覆盖说明）；下方分组排布模型、气泡样式、聊天背景、自动朗读、续说、主动消息与流式开关|[5.6](03-xingye-features-spec.md#L286)|缺|—|
|[s09-03](../../references/xingye-2.65.213/ui-renders/screens/s09-03-background-picker.png)|聊天背景分栏设置态|点击聊天设置中的「聊天背景」打开背景面板|明确分为「普通背景」与「星念卡片背景」两大段落，各自带创建/获取入口；顶部预览与底部单列「设为聊天背景」确认键解耦|[14.2](03-xingye-features-spec.md#L940)|缺|—|
|[s09-04](../../references/xingye-2.65.213/ui-renders/screens/s09-04-model-quota-fallback.png)|模型额度耗尽与不兼容降级态|思考模型当日额度用尽，或当前模式与双语模式冲突|弹出 chat_model_unavailable_dialog：说明不可用原因并提供「回退基础模型」「看广告领 3 次」「升级星辰卡」三条出口|[5.6](03-xingye-features-spec.md#L286)|缺|拆|

### 10-chat-parallel-slots 平行存档列表与读档校验 

chat_slot_list_activity.xml：包内；chat_slot_list_unlocked_item.xml：包内；chat_slot_list_locked_item.xml：包内；chat_slot_detail_activity.xml：包内；chat_slot_create_activity.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s10-01](../../references/xingye-2.65.213/ui-renders/screens/s10-01-slot-list.png)|平行存档列表常态（已解锁/锁定）|从单聊实验室入口进入平行存档管理页|PAG 星海动态底图上并列关闭/帮助；渐变标题「存档 · 3/5」与数量分离；已解锁存档显示对话条数、时间与当前使用中徽标；锁定槽位显示星钻/会员解锁按钮|[6.2](03-xingye-features-spec.md#L339)|缺|—|
|[s10-02](../../references/xingye-2.65.213/ui-renders/screens/s10-02-slot-detail.png)|存档详情与读取确认态|点击某个历史存档进入详情预览（chat_slot_detail_activity）|底层角色立绘叠主色渐变遮罩；中段呈现存档标题、最后对话摘要、绑定设定版本与人设快照；底部应用按钮独立成栏|[6.2](03-xingye-features-spec.md#L339)|缺|—|
|[s10-03](../../references/xingye-2.65.213/ui-renders/screens/s10-03-slot-mismatch-warning.png)|设定版本不匹配警告态|所读存档的历史设定版本与当前智能体激活设定不一致|强阻断确认弹窗提示可能造成记忆混乱，给出「仍用当前设定继续」「切回原星之印设定」或「新建匹配存档」三条明确分支|[6.2](03-xingye-features-spec.md#L339)|缺|—|
|[s10-04](../../references/xingye-2.65.213/ui-renders/screens/s10-04-slot-create-clear.png)|新建存档与清空二次确认态|点击新建平行存档（提示人设重置）或清空已有存档（显示将被清除条数）|上半区展示新建存档命名与「我的对话设定将被重置」须知；下半区重叠展示清空存档不可恢复警示（标明精确对话条数 186 条）|[6.2](03-xingye-features-spec.md#L339)|缺|拆|

### 11-memory-v2 长期记忆 V2（画像锁定与生成状态） 

MemoryV2Page-GMBhrbtC.js：包内；MemoryV2Page-CqduM0oN.css：包内；chat_memory_feed_fragment.xml：包内；npc_memories_fragment.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s11-01](../../references/xingye-2.65.213/ui-renders/screens/s11-01-memory-profile-events.png)|记忆主页：画像锁定与固定事件|打开角色长期记忆 V2 页面查看用户画像、动态状态与关键事件档案|顶部角色卡片 + 3 分区：用户画像（带「已锁定」锁图标防自动覆盖）、动态状态字段、共同事件档案（带「已固定」图钉标识优先注入上下文）|[7.1](03-xingye-features-spec.md#L373)|缺|—|
|[s11-02](../../references/xingye-2.65.213/ui-renders/screens/s11-02-memory-gen-states.png)|自动记忆生成 5 态流转对比|触发记忆生成任务（MemoryV2Page 轮询 running / succeeded / no_updates / failed / 查询异常）|清晰拆解 5 种异步状态卡片：避免把「状态查询超时」误判为「生成失败」，保留旧记忆且阻止重复发起任务|[7.2](03-xingye-features-spec.md#L385)|缺|拆|
|[s11-03](../../references/xingye-2.65.213/ui-renders/screens/s11-03-profile-lock-edit.png)|画像编辑锁定与事件固定弹层|点击任一画像字段或事件卡片进行编辑、锁定/解锁或固定操作|底部弹层清晰区分「锁定此画像（防止自动改写）」与「固定为优先参考事件（取消固定不等于删除）」两种开关|[7.3](03-xingye-features-spec.md#L418)|缺|—|
|[s11-04](../../references/xingye-2.65.213/ui-renders/screens/s11-04-memory-feed-reader.png)|记忆簿沉浸阅读态|打开已发布或收藏的精选记忆簿（chat_memory_feed_fragment）|底图全屏铺底，顶部 100dp 渐变遮罩独立显示角色信息条，中部呈现精选对话节选，底部 256dp 遮罩承载点赞、导入模板与评论入口|[7.4](03-xingye-features-spec.md#L430)|缺|—|

### 12-story-challenge-novel 剧情详情、挑战阶段与小说阅读 

chat_story_detail_fragment.xml：包内；chat_story_target_fragment.xml：包内；chat_phase_success_dialog_fragment.xml：包内；chat_novel_detail_page.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s12-01](../../references/xingye-2.65.213/ui-renders/screens/s12-01-story-detail.png)|剧情详情底部面板态|在角色主页或推荐流点击剧情卡进入剧情详情|底部圆角面板顶部配关闭/举报；上方展示剧情名、编号、作者与 4 项统计（订阅/连接/聊天/成就），下方 Tab 切换简介、成就与榜单|[8.2](03-xingye-features-spec.md#L474)|缺|—|
|[s12-02](../../references/xingye-2.65.213/ui-renders/screens/s12-02-story-target-progress.png)|剧情目标与挑战计分进度态|剧情或挑战模式对话中点击查看当前章节目标与阶段进度|独立浮层展示 0–100 阶段分进度条、加减分规则与具体达成条件勾选项，清晰提示当前剩余回合约束|[8.3](03-xingye-features-spec.md#L491)|缺|—|
|[s12-03](../../references/xingye-2.65.213/ui-renders/screens/s12-03-phase-unlock-modal.png)|阶段突破解锁 / 失败结算态|挑战分达 100 分触发阶段成功弹窗（chat_phase_success_dialog_fragment）|全屏星光压暗覆层展示解锁后的第二阶段新立绘预览卡片，提供「进入第二阶段对话」与「转为自由普通聊天（解除回合限制）」双出口|[8.3](03-xingye-features-spec.md#L491)|缺|拆|
|[s12-04](../../references/xingye-2.65.213/ui-renders/screens/s12-04-novel-reader.png)|对话衍生小说纯净阅读态|打开由多选聊天生成的长篇小说/文章页（chat_novel_detail_page）|20sp 标题与返回键置于滚动容器外，正文区为纯净长文排版、底边渐隐遮罩（无聊天输入栏），底角显示「点击继续」Lottie 动效提示与章节进度|[8.2](03-xingye-features-spec.md#L474)|缺|—|

### 13-voice-phone-call AI 实时语音通话全状态 

chat_voice_phone_call_activity.xml：包内；chat_voice_call_mode_page_item.xml：包内；chat_voice_call_sleep_mode_charge_dialog.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s13-01](../../references/xingye-2.65.213/ui-renders/screens/s13-01-call-ringing-precall.png)|来电 / 接通前 pre_call_ui 态|发起实时语音或角色主动来电，尚未建立音频通道|全屏角色模糊遮罩背景；居中显示头像、角色名与「邀请你语音通话 / 连接中」；底部 pre_call_ui 并列挂断与接听按钮（各带独立 loading 位）|[9.2](03-xingye-features-spec.md#L550)|缺|—|
|[s13-02](../../references/xingye-2.65.213/ui-renders/screens/s13-02-call-active-voice.png)|主通话进行态（声波+时长）|通话建立成功，处于实时语音对话中（duration_limit_seconds=600）|切换至 office_call_ui：顶部最小化按钮 + 免费时长剩余胶囊；中部实时字幕与声波；底部 4 键（静音、免提、切文字 keyboard_btn、挂断）|[9.2](03-xingye-features-spec.md#L550)|缺|—|
|[s13-03](../../references/xingye-2.65.213/ui-renders/screens/s13-03-call-text-input.png)|通话中切换文字输入态|通话中点击 keyboard_btn 切换文字输入（VoicePhoneCallActivity.T9:1822-1857）|need_clean_in_text_input 与 keyboard_btn 隐藏；bottomInputLyt 展开并请求焦点，右侧保留「切回语音」与发送按钮，通话音频不中断|[9.2](03-xingye-features-spec.md#L550)|缺|—|
|[s13-04](../../references/xingye-2.65.213/ui-renders/screens/s13-04-call-mini-billing.png)|悬浮小窗与哄睡/计费结算态|最小化后台通话（mini 控件组）或触发哄睡模式时长不足计费弹层|聊天页右上角悬浮可拖动迷你通话胶囊（头像+动态声波+计时）；底部弹出哄睡定时与星钻结算弹窗，区分免费/会员/星钻余量|[9.2](03-xingye-features-spec.md#L550)|缺|拆|

### 14-group-chat-contacts 多智能体群聊与会话列表 

chat_group_page_v2.xml：包内；chat_group_detail_fragment.xml：包内；chat_contact_list_fragment.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s14-01](../../references/xingye-2.65.213/ui-renders/screens/s14-01-group-chat-main.png)|多智能体群聊主界面|进入多智能体群聊会话（chat_group_page_v2）|顶栏展示群名与成员头像栈；消息流每条气泡外显示不同角色头像与 11sp 角色名；底部保留「指定发言人」选择栏与旁白插入|[8.1](03-xingye-features-spec.md#L442)|缺|—|
|[s14-02](../../references/xingye-2.65.213/ui-renders/screens/s14-02-group-detail-relations.png)|群聊成员关系与异常管理态|点击右上角成员图标打开群聊详情（chat_group_detail_fragment）|展示可拖拽发言排序、成员间 20 字关系描述标签、异常下架成员提示横幅与底部「重启群聊」入口|[8.1](03-xingye-features-spec.md#L442)|缺|—|
|[s14-03](../../references/xingye-2.65.213/ui-renders/screens/s14-03-contact-list-normal.png)|消息会话列表常态|点击底部「消息」Tab 查看全部联系会话与通知入口|顶栏含标题与搜索/通知红点；快捷入口条（互动通知/星野市朋友圈）；会话列表区分置顶底色、群聊徽标、草稿红字与未读数|[5.1](03-xingye-features-spec.md#L191)|缺|—|
|[s14-04](../../references/xingye-2.65.213/ui-renders/screens/s14-04-contact-sync-empty.png)|历史漫游同步与空态/重试容器|换机登录触发消息漫游同步（syncGuideLyt / chatSyncLyt）或无会话空态|清晰呈现 chat_contact_list_fragment 内 3 套互不混淆的容器：同步引导卡（「开始同步」）、同步进行中动画条、以及独立空态「你还没有和智能体聊过天哦」|[6.3](03-xingye-features-spec.md#L359)|缺|拆|

### 15-moments-social 专属朋友圈与角色/用户多状态互动 

index-BD8IYk49.js：包内；index-Zj2uNs2I.css：包内；index-DeJGeITu.js：包内；useTxWorldMomentsRealtime-D4Ze-yoH.js：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s15-01](../../references/xingye-2.65.213/ui-renders/screens/s15-01-moments-user-browse.png)|用户查看朋友圈常规态|用户进入专属朋友圈 / 星野市朋友圈浏览已入住角色的生活图文动态|严格还原 index-Zj2uNs2I.css：#07101F 深夜底色 + 28px #F4EEE4 金色底纹标题「朋友圈」+ 3fr「订阅 TA 的日常」/7fr「请 TA 发一条」+ #263040「2 条新消息」未读胶囊 + 图文与角色互评区|[10.5](03-xingye-features-spec.md#L674)|缺|—|
|[s15-02](../../references/xingye-2.65.213/ui-renders/screens/s15-02-moments-npc-generating.png)|角色正在发朋友圈与生成中态|用户点击「请 TA 发一条」或角色触发主动发帖（generating / 实时推送刷新）|顶部弹出「有新动态，点击刷新」浮条；列表首位插入专属「正在准备一条新动态」脉冲骨架卡片，同时底部呈现「动态同步暂时中断 / 暂时无法确认生成进度」实时异常兜底状态条|[10.5](03-xingye-features-spec.md#L674)|缺|—|
|[s15-03](../../references/xingye-2.65.213/ui-renders/screens/s15-03-moments-user-publish-reply.png)|用户发朋友圈与角色回复反应态|用户点击「我也发一条」发布动态，触发多位居民实时生成点赞与评论|用户帖子右上显示「已发布」+ 实时回复额度「免费回复余 2 次，超出后 10 钻」；评论区逐条展示「苏晚正在输入评论…」与已完成的角色互评，并体现部分居民失败保留已发评论|[10.5](03-xingye-features-spec.md#L674)|缺|拆|
|[s15-04](../../references/xingye-2.65.213/ui-renders/screens/s15-04-moments-quota-empty-invite.png)|无额度沉默态与邀请入驻引导|免费回复用尽且钻石不足（silent/no_quota），或尚未邀请角色入驻朋友圈|明确区分「本帖共享免费回复次数已用完且钻石不足，本次居民未回复」沉默态与「入驻周卡（入驻当天 TA 必发 1 条）」邀请引导卡|[10.5](03-xingye-features-spec.md#L674)|缺|拆|

### 15b-moments-extended-states 朋友圈扩展状态（首次空态/发帖编辑/看大图联动私聊/操作菜单与失败降级） 

index-BD8IYk49.js：包内；index-BDGtBQoB.js：包内；index-Zj2uNs2I.css：包内；postPublish-CXdJrymC.js：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s15b-01](../../references/xingye-2.65.213/ui-renders/screens/s15b-01-moments-first-empty-skeleton.png)|首次进入空列表与加载骨架态|首次打开朋友圈尚未有动态（empty）或下拉刷新加载中（loading）|保留顶部 #07101F 金色下划线标题与操作栏；上方演示加载中骨架卡片占位，下方呈现「还没有新动态 · 邀请一位熟悉的 TA 吧」空状态引导|[10.5](03-xingye-features-spec.md#L674)|缺|拆|
|[s15b-02](../../references/xingye-2.65.213/ui-renders/screens/s15b-02-moments-user-compose.png)|用户撰写发布朋友圈编辑态|点击朋友圈右上角「我也发一条」进入图文撰写页|顶部取消与金色「发布」按钮；正文输入+最多 9 图/位置选择+可见居民头像勾选+底部展示「本帖共享免费回复次数」提示|[10.5](03-xingye-features-spec.md#L674)|缺|—|
|[s15b-03](../../references/xingye-2.65.213/ui-renders/screens/s15b-03-moments-photo-to-chat.png)|查看大图预览与跳转私聊联动态|点击朋友圈动态配图全屏预览，并触发「带上下文去私聊」入口|纯黑 #000000 全屏看图背景 + 顶部页码「1 / 2」与保存按钮；底部半透文案摘要配「带着这条动态去私聊」直达按钮，将动态上下文带入单聊|[10.5](03-xingye-features-spec.md#L674)|缺|拆|
|[s15b-04](../../references/xingye-2.65.213/ui-renders/screens/s15b-04-moments-menu-error.png)|操作菜单与加载失败/关闭降级态|点击动态更多操作菜单，或遇到网络加载失败 / 世界功能已关闭|上半区呈现动态操作菜单（删除/暂停 TA 发朋友圈/举报）；下半区还原真实异常降级文案「动态暂时没加载出来，请稍后重试」与「世界功能已关闭，请返回消息列表」|[10.5](03-xingye-features-spec.md#L674)|缺|拆|

### 16-community-post-comments 社区动态发布与评论区治理 

npc_post_create_fragment.xml：包内；npc_post_detail_fragment.xml：包内；npc_comment_list_fragment.xml：包内；npc_comment_setting_dialog.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s16-01](../../references/xingye-2.65.213/ui-renders/screens/s16-01-post-create.png)|发动态图文与关联角色编辑态|点击社区发动态入口编辑图文/长文并关联智能体（npc_post_create_fragment）|顶部关闭与发布双入口；滚动区含话题标签条、15sp 正文编辑区、媒体 3 列网格、48dp 关联智能体行（selectedNpcAvatarsLyt 显出头像组）及底部 44dp #FFD980 发布键|[15.1](03-xingye-features-spec.md#L964)|缺|—|
|[s16-02](../../references/xingye-2.65.213/ui-renders/screens/s16-02-post-detail-comments.png)|动态详情与 @智能体 评论态|打开社区动态详情浏览图文与嵌套评论区|图文正文下方附可跳转的关联智能体卡片；评论区展示作者置顶徽标、关系等级徽标与嵌套二级回复；底部支持 @提及智能体评论|[15.2](03-xingye-features-spec.md#L970)|缺|—|
|[s16-03](../../references/xingye-2.65.213/ui-renders/screens/s16-03-comment-moderation.png)|作者评论区治理与关闭态|创作者长按评论或打开评论设置弹窗（npc_comment_setting_dialog）|提供置顶评论、删评、禁言单个用户、隐藏关系等级与「关闭整个评论区」5 项独立治理开关|[15.2](03-xingye-features-spec.md#L970)|缺|—|
|[s16-04](../../references/xingye-2.65.213/ui-renders/screens/s16-04-post-audit-takedown.png)|动态审核中 / 仅自己可见 / 违规申诉态|发布后进入机审/复审、转私密或因素材违规被下架|顶部状态横幅清晰区分三种治理结果（审核中、仅自己可见、违规下架可申诉），并明示删除动态不会误删原始素材库图片|[15.1](03-xingye-features-spec.md#L964)|缺|拆|

### 17-npc-phone TA 的手机（角色生活模拟桌面与子应用） 

index-Br8e1h8T.js：包内；index-B9sAurlF.css：包内；product-config.json：待查

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s17-01](../../references/xingye-2.65.213/ui-renders/screens/s17-01-phone-desktop.png)|模拟手机桌面总览态|从聊天实验室点击「TA 的手机」进入角色模拟桌面|全屏角色专属色调动态壁纸 + 模拟时间小组件 + 心率/倒数日组件 + 4 列应用图标网格（日记/相册/短信/联系人/语音留言/浏览记录/隐藏档案/花园/绘画/鱼缸），带红点更新角标|[10.1](03-xingye-features-spec.md#L594)|缺|—|
|[s17-02](../../references/xingye-2.65.213/ui-renders/screens/s17-02-phone-diary-album.png)|角色日记与剧情相册查看态|打开 TA 的手机内「日记」与「相册」子应用|信纸质感卡片展示基于近期聊天衍生的第一人称私密日记；下方衔接剧情照片九宫格缩略图，可一键回跳原对话|[10.1](03-xingye-features-spec.md#L594)|缺|—|
|[s17-03](../../references/xingye-2.65.213/ui-renders/screens/s17-03-phone-sms-browser.png)|模拟短信、浏览记录与隐藏档案|翻看角色手机里的模拟短信、搜索记录与关系备注|切换多标签内容视图：模拟与其他 NPC 的短信往来 + 偷偷搜过的搞笑关键词（「送医馆姑娘什么礼物」）+ 解锁的隐藏档案条目|[10.1](03-xingye-features-spec.md#L594)|缺|—|
|[s17-04](../../references/xingye-2.65.213/ui-renders/screens/s17-04-phone-locked-rounds.png)|轮次未达标与手动生成等待态|对话轮次不足以触发花园/绘画/鱼缸更新，或点击手动更新正在生成|清晰展示各子模块轮次进度条（绘画/鱼缸 14/20 轮、花园 38/50 轮），并提供立即消耗体验卡手动生成的加载反馈|[10.1](03-xingye-features-spec.md#L594)|缺|拆|

### 18-secret-dressup-moment 秘密空间、穿搭与角色时刻 

index-DYkj4NGX.js：包内；ugc_native_moment_fragment.xml：包内；useRemakeMomentNavigation-CUU_TxRr.js：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s18-01](../../references/xingye-2.65.213/ui-renders/screens/s18-01-secret-space.png)|秘密空间指令模板与自定义态|从聊天实验室进入秘密空间（/instruction）|顶部展示当前智能体与自动生成开关；中部提供官方心动指令模板卡 + 自定义指令输入区；底部显示次卡余量、广告解锁与执行历史|[10.2](03-xingye-features-spec.md#L630)|缺|—|
|[s18-02](../../references/xingye-2.65.213/ui-renders/screens/s18-02-dressup-studio.png)|穿搭部件组合与拆解态|进入聊天实验室「穿搭」（/dressup/outfit）换装与部件管理|上半屏大画幅人物预览 + 耐久度标与「设为聊天背景」；下半屏为服装部件托盘（上衣/外袍/配饰/拆解部件）+ 提交生成与任务历史|[10.3](03-xingye-features-spec.md#L647)|缺|—|
|[s18-03](../../references/xingye-2.65.213/ui-renders/screens/s18-03-moment-video-gen.png)|时刻视频生成与同款制作态|进入「时刻」（/user_moment）选择场景模板或点击「拍同款」|顶部展示已选角色与同款来源标签；中部呈现模板预览、计费明细与排队进度条；明确提示「审核不通过自动返还次数/星钻」|[10.4](03-xingye-features-spec.md#L664)|缺|—|
|[s18-04](../../references/xingye-2.65.213/ui-renders/screens/s18-04-native-moment-rotate.png)|原生场景时刻与旋转手势引导态|打开原生场景创作/预览页（ugc_native_moment_fragment）并首次触发旋转手势说明|全屏场景预览压置顶栏关闭与角色名；默认 gone 的旋转手势引导层变为 visible，底部保留独立设为当前时刻与删除操作栏|[10.4](03-xingye-features-spec.md#L664)|缺|—|

### 19-txworld-city 星野市主城、今日动态与居民群聊 

chat_tx_world_root_fragment.xml：包内；chat_tx_world_city_fragment.xml：包内；chat_tx_world_directory_fragment.xml：包内；chat_tx_world_group_chat_fragment.xml：包内；index-CRMaRs-E.js：包内；index-Cgu8PziM.css：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s19-01](../../references/xingye-2.65.213/ui-renders/screens/s19-01-txworld-intro-today.png)|新用户城市引导与今日首页|新用户默认进入星野市 today 标签（new_user_default_entry="today"），弹出城市介绍引导|严格还原 chat_tx_world_* 午夜深蓝 #07101F 与右上暖金星光渐变；展示「星野市 · 今天」「今天的小热闹」与「邀请一位熟悉的 TA 吧」引导卡|[11.1](03-xingye-features-spec.md#L707)|缺|—|
|[s19-02](../../references/xingye-2.65.213/ui-renders/screens/s19-02-txworld-directory.png)|城里居民名册与群聊目录态|切换至星野市「名册」查看已入住居民与城市群聊列表（chat_tx_world_directory_fragment）|按「居民名册」与「城市群聊」分节；每行 #111C2B 卡片带 #223247 描边，展示入住角色、朋友圈订阅标与快捷私聊/拉群入口|[11.1](03-xingye-features-spec.md#L707)|缺|—|
|[s19-03](../../references/xingye-2.65.213/ui-renders/screens/s19-03-txworld-group-chat.png)|星野市居民群聊与灵感面板态|进入城市群聊并展开灵感回复（chat_tx_world_group_chat_fragment）|56dp 暖金渐变顶栏 + 头像栈；消息使用专属居民色气泡；中部展开权益提示条 txWorldGroupBillingStatus；底部含 @ 与 260dp 深蓝灵感面板|[11.2](03-xingye-features-spec.md#L722)|缺|—|
|[s19-04](../../references/xingye-2.65.213/ui-renders/screens/s19-04-txworld-resident-rules.png)|居民档案与关系解耦规则态|打开居民档案或移出群聊/城市操作确认（chat_tx_world_resident_detail_fragment）|清晰区分城市居民身份、群聊成员与朋友圈关系三层独立边界（移出群聊不影响居民身份，移出城市将影响朋友圈，订阅期满前受保护）|[11.1](03-xingye-features-spec.md#L707)|缺|—|

### 20-xclaw-agent-space Xclaw 独立智能体空间 

clawActions-sIKObFrJ.js：包内；useClawNewUser-BCAV5H-c.js：包内；ClawContext-DauL_zyn.js：包内；product-config.json：待查

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s20-01](../../references/xingye-2.65.213/ui-renders/screens/s20-01-xclaw-init-wizard.png)|初始化与记忆导入向导态|从 Xclaw 入口创建独立智能体空间（/claw-create）|3 步向导清晰标明「选择角色 → 导入历史记忆与专属设定 → 独立空间隔离说明（后续对话不污染原角色）」|[11.3](03-xingye-features-spec.md#L739)|缺|—|
|[s20-02](../../references/xingye-2.65.213/ui-renders/screens/s20-02-xclaw-running-skills.png)|运行态对话、技能与渠道面板|Xclaw 空间处于 running 状态，正执行定时任务/技能并展示 QQ/微信渠道接入|顶栏「运行中」绿点徽标；消息内嵌技能执行卡片与流式片段；上方常驻心跳频率与 QQBot / 微信接入快捷入口|[11.3](03-xingye-features-spec.md#L739)|缺|—|
|[s20-03](../../references/xingye-2.65.213/ui-renders/screens/s20-03-xclaw-paused-frozen.png)|空间冻结 / 暂停运行态|用户手动暂停或额度不足触发空间冻结（lifecycle=paused）|顶栏徽标切为琥珀「已冻结」；上方固定全宽暂停提示条说明定时任务与主动消息已全部停止，底部输入区替换为「一键恢复运行」主按钮|[11.3](03-xingye-features-spec.md#L739)|缺|拆|
|[s20-04](../../references/xingye-2.65.213/ui-renders/screens/s20-04-xclaw-delete-error.png)|删除空间警示与生成错误态|执行技能中断报错（replyState=error）或点击彻底删除独立空间|上方呈现可重试的流式错误气泡；下方强警示删除弹窗明确说明「删除空间会彻底清除对话记录、已安装技能与主动策略，并非仅从列表隐藏」|[11.3](03-xingye-features-spec.md#L739)|缺|拆|

### 21-npc-profile-versions 智能体主页与多版本设定（星之印） 

npc_detail_page_activity.xml：包内；npc_detail_info_fragment.xml：包内；npc_personality_consumer_copy_slot_list_fragment.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s21-01](../../references/xingye-2.65.213/ui-renders/screens/s21-01-npc-profile-browse.png)|智能体主页常规浏览态|点击角色头像或发现流详情进入智能体主页|全屏立绘 + 渐变模糊层 + 顶部关闭/分享/更多；信息区含角色名、编号、作者、连接数/对话数；下方 Tab 切换剧情、星念、FM、动态，底栏常驻「开始聊天」|[4.1](03-xingye-features-spec.md#L147)|缺|—|
|[s21-02](../../references/xingye-2.65.213/ui-renders/screens/s21-02-npc-persona-versions.png)|多版本设定与「星之印」刻印态|点击「设定版本」查看角色多套人设版本与星之印持有权|底部面板并列作者默认主线设定与多套「星之印」版本，清晰标注已刻印永久使用权、切换是否要求新开存档|[4.3](03-xingye-features-spec.md#L173)|缺|—|
|[s21-03](../../references/xingye-2.65.213/ui-renders/screens/s21-03-npc-author-controls.png)|作者编辑视角（换头像/调显示位置）|创作者本人打开自建智能体主页|默认 gone 的 avatar_change_hint（「点击可调整显示位置」）、reset_background_hint（「点击可设置聊天背景」）与创作快捷入口（新建剧情/FM/动态）全部展开|[4.1](03-xingye-features-spec.md#L147)|缺|—|
|[s21-04](../../references/xingye-2.65.213/ui-renders/screens/s21-04-npc-violation-teenager.png)|形象违规下架与青少年限制态|角色形象触发审核违规（「形象违规 请重新生成」）或处于未成年模式访问受限角色|立绘区叠放暗色违规警示与 npc_figure_status 标牌；底部替换为申诉/重新生成或青少年模式不可访问提示分组|[4.1](03-xingye-features-spec.md#L147)|缺|拆|

### 22-star-card-gacha-detail 星念抽卡开卡与详情交易三态 

card_open_fragment.xml：包内；card_detail_activity.xml：包内；market_center_fragment.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s22-01](../../references/xingye-2.65.213/ui-renders/screens/s22-01-gacha-pool-target.png)|星念许愿池与定向抽取态|进入角色星念卡池选择定向卡与免费/星钻/广告抽取方式|顶部星钻余额与抽取记录；主卡面轮播预览 + 定向心愿卡徽标（可更换）；底部并列「免费抽取 1 次」「60 钻抽一次」「看广告领机会」|[12.2](03-xingye-features-spec.md#L788)|缺|—|
|[s22-02](../../references/xingye-2.65.213/ui-renders/screens/s22-02-card-open-reveal.png)|开卡动效分层与翻面揭晓态|点击抽取进入 card_open_fragment 揭晓（store.open.chat.b:445-471）|跳过按钮与卡区分离；cardLyt 由 invisible 显现，静态/动画图、星芒遮罩、翻面结果与底部「详情 / 星念动态化 / 确认」分层排布|[12.2](03-xingye-features-spec.md#L788)|缺|—|
|[s22-03](../../references/xingye-2.65.213/ui-renders/screens/s22-03-card-detail-owned.png)|星念详情：持有态操作栏|查看自己持有的未上架星念（card_detail_activity）|卡面支持翻面看背面故事与编号；仅激活「持有态操作栏」（设为聊天背景 / 装入重说槽位 / 定价上架出售），其余两版操作栏保持 gone|[12.5](03-xingye-features-spec.md#L818)|缺|—|
|[s22-04](../../references/xingye-2.65.213/ui-renders/screens/s22-04-card-market-listed.png)|星念交易市场与出售中限制态|卡片已上架出售，或在交易橱窗浏览他人标价星念（market_center_fragment）|切换至市场/出售态操作栏：明确警示「出售中的星念暂不可设为聊天背景或用于部分重写，需停止出售后恢复」；他人卡展示价格与「立即购买」|[12.5](03-xingye-features-spec.md#L818)|缺|—|

### 23-ugc-create-figure UGC 创作中心、形象生成与确认 

ugc_creation_center_fragment_v2.xml：包内；ugc_create_figure_fragment_v4.xml：包内；ugc_figure_confirm_fragment_v4.xml：包内；ugc_lora_create_loading_fragment.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s23-01](../../references/xingye-2.65.213/ui-renders/screens/s23-01-ugc-center-sheet.png)|创作中心底部聚合入口面板|点击底部导航中央金色「+」呼出创作中心（ugc_creation_center_fragment_v2）|底部圆角面板顶部显出草稿箱入口（ugcDraft）与关闭键；聚合智能体、多人群聊、剧情、作者星念、声音复刻、智能体视频与动态背景 7 大入口|[13.1](03-xingye-features-spec.md#L836)|缺|—|
|[s23-02](../../references/xingye-2.65.213/ui-renders/screens/s23-02-ugc-persona-form.png)|角色表单：简介与设定分离 + AI覆盖提示|填写智能体表单并点击「AI 辅助填充设定」|清晰区分「公开简介（对外展示，上限2000）」与「内部核心设定（决定回复，上限4000）」；调用 AI 填充已填字段时弹出覆盖确认提示|[13.2](03-xingye-features-spec.md#L858)|缺|—|
|[s23-03](../../references/xingye-2.65.213/ui-renders/screens/s23-03-ugc-figure-gen-loading.png)|形象生成配置与 LoRA 训练等待态|选择 6 大画风配置形象描述，或提交多图训练个人形象模型（ugc_lora_create_loading_fragment）|顶部 6 画风标签（精选/动漫/可爱/写实/创意/国风）；中部提示词与参考图；底部叠加 LoRA 专属等待卡（排队进度 + 不可撤销提示）|[13.3](03-xingye-features-spec.md#L864)|缺|拆|
|[s23-04](../../references/xingye-2.65.213/ui-renders/screens/s23-04-ugc-figure-confirm.png)|形象确认页：面部裁剪与违规分支|形象生成完成进入确认页（ugc_figure_confirm_fragment_v4）|主图含 AI 生成标记与水印；右侧独立「智能体面部」裁剪卡片（「精确的脸部裁剪可以提高星念的生成质量」）；常态显示重生成+确认双键，违规时仅显示单独重生成键|[13.3](03-xingye-features-spec.md#L864)|缺|—|

### 24-ugc-voice-video-materials 声音复刻、视频生成与草稿素材库 

ugc_new_voice_synthesis_fragment.xml：包内；ugc_recording_dialog_fragment.xml：包内；ugc/UG_GEN_VIDEO_PAGE：索引；ugc/MATERIALS：索引；ugc_draft_box_fragment.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s24-01](../../references/xingye-2.65.213/ui-renders/screens/s24-01-voice-synthesis.png)|声音合成与多音色混音态|进入音色创作页按比例混合基础音色并调节情绪语调（ugc_new_voice_synthesis_fragment）|上方为音色描述与混音比例滑块（最多选 2–3 基础音色），下方为标签声音库与试听波形条，底栏确认按钮独立于滚动容器|[9.3](03-xingye-features-spec.md#L566)|缺|—|
|[s24-02](../../references/xingye-2.65.213/ui-renders/screens/s24-02-voice-record-auth.png)|声音复刻录音授权弹窗态|点击声音复刻打开录制引导弹窗（ugc_recording_dialog_fragment）|遮罩面板依次展示朗读示范稿、10–60s 进度条、按住麦克风/松手完成按钮，以及独立「声纹使用授权勾选区」|[9.3](03-xingye-features-spec.md#L566)|缺|—|
|[s24-03](../../references/xingye-2.65.213/ui-renders/screens/s24-03-video-gen-audit.png)|视频生成成功 vs 审核状态分离态|在 RN 页 UG_GEN_VIDEO_PAGE / UG_VIDEO_PREVIEW_PAGE 查看生成与审核独立状态|全屏预览叠放绝对定位顶底控件；明确拆分「生成状态（已完成）」与「审核状态（审核中 / 驳回返还星钻）」，未配置前不自动覆盖角色主页展示|[14.1](03-xingye-features-spec.md#L923)|缺|拆|
|[s24-04](../../references/xingye-2.65.213/ui-renders/screens/s24-04-materials-drafts.png)|素材库可编辑 vs 只读与草稿箱|打开 RN 素材库（ugc/MATERIALS 可多选删除 vs MATERIALS_UNEDITABLE 只读）与草稿箱（ugc_draft_box_fragment）|#121214 深底 + 16dp 左右边距；上方呈现草稿数量与会员扩容提示；下方 3 列素材网格显示选中勾与「删除原素材将同步删除关联动态」强提醒|[13.4](03-xingye-features-spec.md#L874)|缺|拆|

### 25-level-daily-checkin 关系等级任务与每日签到面板 

level_detail_item_task.xml：包内；index-xo5Af77T.js：包内；index-CS8Wu5z9.css：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s25-01](../../references/xingye-2.65.213/ui-renders/screens/s25-01-level-tasks.png)|关系等级成长与任务三态|点击聊天页星缘等级胶囊进入关系成长详情（level_detail_item_task）|顶部 PAG 升级星光头图 + 当前等级进度条；任务列表右侧动作区由 Barrier 对齐，区分「去完成」「可领取（金亮）」「已领取（灰态）」三类条目|[16.1](03-xingye-features-spec.md#L1013)|缺|—|
|[s25-02](../../references/xingye-2.65.213/ui-renders/screens/s25-02-daily-checkin-normal.png)|每日签到面板常规态|打开 H5 每日签到面板（/daily-checkin）|严格还原 index-CS8Wu5z9.css：#161823 面板底色 + 7 日连续签到格 + 64px 任务行（#3E372B 邀请 / #36394F 看视频）+ 青绿渐变 Gilroy 数字高光|[16.5](03-xingye-features-spec.md#L1062)|缺|—|
|[s25-03](../../references/xingye-2.65.213/ui-renders/screens/s25-03-checkin-double-popup.png)|签到双倍激励弹窗态|签到成功后调起独立路由 /daily-checkin/double-popup|独立居中弹窗庆祝已领 +10 钻，提供「看视频立即翻倍至 +20 钻」金色主按钮与下方弱化「直接收下」出口|[16.5](03-xingye-features-spec.md#L1062)|缺|—|
|[s25-04](../../references/xingye-2.65.213/ui-renders/screens/s25-04-checkin-skeleton-error.png)|签到骨架占位与加载异常态|进入面板骨架加载中，或接口异常失败|清晰区分：上半部骨架加载保留标题与按钮槽高度防止抖动；下半部异常态切错误图标、说明与「重新加载」按钮|[16.5](03-xingye-features-spec.md#L1062)|缺|拆|

### 26-vip-wallet-payment 会员中心、星钻钱包与支付选择 

vip_detail_fragment_v3.xml：包内；wallet_fragment.xml：包内；payment_chooser_fragment.xml：包内

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s26-01](../../references/xingye-2.65.213/ui-renders/screens/s26-01-vip-non-member.png)|非会员开通态（星月/星辰卡）|未开通会员用户进入 vip_detail_fragment_v3|#08010F 深紫黑底色；顶栏胶囊 Tab 切换「星月卡 / 星辰卡」；激活 not_vip_header_layout_0（26sp 渐变主标题 + 套餐档位 + 权益矩阵 + 自动续费协议）|[16.2](03-xingye-features-spec.md#L1028)|缺|—|
|[s26-02](../../references/xingye-2.65.213/ui-renders/screens/s26-02-vip-active-member.png)|已开通会员管理与权益余量态|已是星辰卡会员访问会员中心|切换至 vip_header_layout_0（49dp 头像 + 20sp 用户名 + 到期日 + 会员身份徽标）；权益正文复用但新增当月已领/剩余额度进度条与续费管理|[16.2](03-xingye-features-spec.md#L1028)|缺|—|
|[s26-03](../../references/xingye-2.65.213/ui-renders/screens/s26-03-wallet-diamonds.png)|星钻钱包与充值档位态|打开个人钱包查看星钻余额、即将过期提示与充值档位（wallet_fragment）|顶部星钻余额大字与过期提醒条；中部 2 列充值档位（含首充加赠/招财喵双倍标签）；右上保留交易明细入口|[16.3](03-xingye-features-spec.md#L1046)|缺|—|
|[s26-04](../../references/xingye-2.65.213/ui-renders/screens/s26-04-payment-chooser.png)|支付渠道选择与安全确认态|拉起支付选择弹层（payment_chooser_fragment）|底部确认面板呈现订单商品明细、实付金额、微信/支付宝渠道单选（含支付宝立减徽标）与未成年人消费限制说明|[16.3](03-xingye-features-spec.md#L1046)|缺|—|

### 27-user-profile-backpack 个人主页、资料编辑与背包装扮 

user_profile_fragment.xml：包内；user_edit_profile_fragment.xml：包内；user_assets_fragment.xml：包内；/user/backpack：索引

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s27-01](../../references/xingye-2.65.213/ui-renders/screens/s27-01-profile-expanded.png)|本人主页展开态（多背景层+背包）|点击底部「我的」Tab 进入本人个人主页|可折叠头图支持纯色/静图/PAG动态背景+底渐变；顶部独立受控邀请、背包、设置按钮；中部数据统计与智能体/动态/星念/橱窗/收藏多 Tab|[15.3](03-xingye-features-spec.md#L985)|缺|—|
|[s27-02](../../references/xingye-2.65.213/ui-renders/screens/s27-02-profile-collapsed-visitor.png)|主页折叠顶栏与访客/拉黑态|页面上滑折叠出迷你头像昵称顶栏，或访问他人主页 / 被拉黑不可见|顶部平滑切换为紧凑迷你栏（小头像+昵称+关注按钮）；下方对照呈现访客「订阅作者」入口与被拉黑后作品/资料全部隐藏的兜底空态|[15.3](03-xingye-features-spec.md#L985)|缺|拆|
|[s27-03](../../references/xingye-2.65.213/ui-renders/screens/s27-03-edit-profile-sheet.png)|个人资料与全局对话人设编辑|点击编辑资料打开底部面板（user_edit_profile_fragment）|底部面板编辑头像、昵称（上限18）、性别与全局「关于我」（上限2000）；明确提示「同步到所有对话不会覆盖已单独编辑的角色专属设定」|[15.3](03-xingye-features-spec.md#L985)|缺|—|
|[s27-04](../../references/xingye-2.65.213/ui-renders/screens/s27-04-backpack-cosmetics.png)|背包装扮预览与穿戴/锁定态|点击个人主页背包入口进入 H5 背包装扮（/user/backpack）|顶部实时资料预览卡呈现佩戴效果；下方分类（头像框/主页背景/聊天气泡/称号）清晰区分「穿戴中」「已拥有」「未解锁锁定卡」|[15.3](03-xingye-features-spec.md#L985)|缺|拆|

### 28-notice-setting-governance 通知中心、青少年密码与举报申诉 

notice_fragment.xml：包内；notice/SUBSCRIBE_NOTICE：索引；setting_fragment.xml：包内；setting_teenager_open_password_fragment.xml：包内；/report：索引；/appeal：索引

|图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查|
|---|---|---|---|---|---|---|
|[s28-01](../../references/xingye-2.65.213/ui-renders/screens/s28-01-notice-center.png)|通知中心分类与订阅通知态|从消息页打开通知中心（notice_fragment + notice/SUBSCRIBE_NOTICE）|顶部 4 分类（评论/点赞/交易/审核生成）；下方 #1C1D20 订阅通知列表支持展开/收起全部与取消订阅二次确认，直达对应生成结果|[15.4](03-xingye-features-spec.md#L991)|缺|—|
|[s28-02](../../references/xingye-2.65.213/ui-renders/screens/s28-02-teenager-password.png)|未成年模式密码设置态|在通用设置中开启未成年保护模式（setting_teenager_open_password_fragment）|顶部返回与「未成年模式」标题；中部「设置密码」与副标题「此密码为关闭未成年模式的密码」；4 位独立密码输入框与底部监护人绑定入口|[17.2](03-xingye-features-spec.md#L1078)|缺|—|
|[s28-03](../../references/xingye-2.65.213/ui-renders/screens/s28-03-report-form.png)|内容举报原因与图片证据态|点击智能体/评论/群聊/星念的举报入口进入 H5 /report|按被举报对象动态拉取原因列表（支持勾选）；下方图片证据模块支持添加、删除与张数计数（2/4），区分提交中、成功与失败回执|[17.3](03-xingye-features-spec.md#L1084)|缺|—|
|[s28-04](../../references/xingye-2.65.213/ui-renders/screens/s28-04-creator-appeal-status.png)|创作者申诉与进度查询态|创作者查看作品受限原因并提交申诉或查询进度（/appeal）|清晰展示违规判定依据、申诉原因单选（带图标与说明）、复用图片证据区，以及底部独立「申诉进度跟踪（受理中 → 人工复核 → 恢复展示）」时间轴|[17.3](03-xingye-features-spec.md#L1084)|缺|—|

## 星野长尾补录


|原文|功能组|内容|状态核验|
|---|---|---|---|
|[1117](03-xingye-features-spec.md#L1117)| 新用户 | 新人礼包、兴趣引导、推荐专题 |待拆，不并入编号专题|
|[1118](03-xingye-features-spec.md#L1118)| 回流 | 回归礼、欢迎信、历史互动回顾 |待拆，不并入编号专题|
|[1119](03-xingye-features-spec.md#L1119)| 日常激励 | 每日签到、连续签到、广告翻倍 |待拆，不并入编号专题|
|[1120](03-xingye-features-spec.md#L1120)| 创作者活动 | 创作季、邀请码、阶段奖励 |待拆，不并入编号专题|
|[1121](03-xingye-features-spec.md#L1121)| 节日活动 | 春季穿搭、端午、七夕、国庆、新年 |待拆，不并入编号专题|
|[1122](03-xingye-features-spec.md#L1122)| 周年内容 | 三周年活动、周年报告 |待拆，不并入编号专题|
|[1123](03-xingye-features-spec.md#L1123)| 数据回顾 | 周报、成长记录、成就与排行 |待拆，不并入编号专题|
|[1124](03-xingye-features-spec.md#L1124)| 互动剧场 | 短剧空间、剧本创作、互动视频 |待拆，不并入编号专题|
|[1125](03-xingye-features-spec.md#L1125)| 收藏活动 | 主题星念、许愿池、抽取活动 |待拆，不并入编号专题|
|[1126](03-xingye-features-spec.md#L1126)| 衍生内容 | 智能体视频、专属照片、同款创作 |待拆，不并入编号专题|
|[1127](03-xingye-features-spec.md#L1127)| 账号支持 | 反馈帮助、身份认证、申诉、设备验证 |待拆，不并入编号专题|
|[1128](03-xingye-features-spec.md#L1128)| 社交推广 | 邀请、链接提交、海报、分享奖励 |待拆，不并入编号专题|

## 复算代码

仓库根目录执行，需 Python 3.10+ 与 ImageMagick。按本次清单顺序固定映射。

~~~python
from pathlib import Path as P
import collections,re,os,json,zipfile,hashlib,struct,subprocess
D=P("design/roleplay-comparison")
M,X=sorted(P("references").iterdir())
A=P("design/maoxiang-ui-239")
F=[next(D.glob('03-'+n+'*spec.md')) for n in ('maoxiang','xingye')]
U=[next(p.glob('02-*spec.md')) for p in (A,X)]

C=collections.Counter
out=[]
def w(*a):out.append(' '.join(map(str,a)))
def table(s):
 w('\n|'+s+'|');w('|'+'---|'*(1+s.count('|')))
def row(*a):w('|'+'|'.join(str(t).replace('|','／').replace('\n',' ') for t in a)+'|')
def link(p,n=0,label=None):
 return '['+str(label or (p.name if not n else n))+']('+os.path.relpath(p,D)+('#L'+str(n) if n else '')+')'
def chunks(b,i,end):
 while i+8<=end:
  t,h,s=struct.unpack_from('<HHI',b,i)
  if not s:break
  yield t,i,h,s
  i+=s
def layouts(b):
 u=lambda k:struct.unpack_from('<I',b,k)[0]
 def pool(i):
  h=u(i)>>16
  for j in range(u(i+8)):
   p=i+u(i+20)+u(i+h+j*4)
   if u(i+16)&256:
    p+=1+(b[p]>>7);p+=1+(b[p]>>7)
    yield b[p:b.index(b'\0',p)].decode(errors='replace')
   else:
    yield b[p+2:p+2+2*(u(p)&65535)].decode('utf16',errors='replace')
 for t,i,h,s in chunks(b,12,len(b)):
  if t!=512:continue
  types=list(pool(i+u(i+268)));keys=list(pool(i+u(i+276)))
  for v,k,l,m in chunks(b,i+h,i+s):
   if v!=513 or types[b[k+8]-1]!='layout':continue
   for j in range(u(k+12)):
    off=u(k+l+4*j)
    if off!=4294967295:
     p=k+u(k+16)+off
     yield keys[u(p+4)],not any(b[k+24:k+20+u(k+20)])
R=X/'ui-renders'
J=json.loads((R/'manifest.json').read_text())['screens']
maps="""3.2
3.3
3.4
3.5
5.2
5.3 5.3 5.4 5.4
5.3 9.1 5.3 5.4
5.4 5.4 5.4 5.5
5.6 5.6 14.2 5.6
6.2
7.1 7.2 7.3 7.4
8.2 8.3 8.3 8.2
9.2
8.1 8.1 5.1 6.3
10.5
10.5
15.1 15.2 15.2 15.1
10.1
10.2 10.3 10.4 10.4
11.1 11.1 11.2 11.1
11.3
4.1 4.3 4.1 4.1
12.2 12.2 12.5 12.5
13.1 13.2 13.3 13.3
9.3 9.3 14.1 13.4
16.1 16.5 16.5 16.5
16.2 16.2 16.3 16.3
15.3 15.3 15.3 15.3
15.4 17.2 17.3 17.3""".splitlines()
def sid(t):return P(t['file']).stem.split('-',2)[0]+'-'+P(t['file']).stem.split('-',2)[1]
by=collections.defaultdict(list)
for r,ids in zip(J,maps,strict=True):
 for t,i in zip(r['states'],(ids.split()*4)[:4],strict=True):
  by[i].append(sid(t))
stats=[]
for idx,d in enumerate((M,X)):
 name=['猫箱','星野'][idx]
 apk=next((d/'apks').glob('*.apk'))
 z=zipfile.ZipFile(apk)
 a=list(layouts(z.read('resources.arsc')))
 L={k for k,v in a if v}
 files={P(k).name for k in z.namelist()}
 dex={k:z.read(k) for k in z.namelist() if re.fullmatch(r'classes\d*\.dex',k)}
 txt=F[idx].read_text().splitlines()
 ui=U[idx].read_text().splitlines()
 w('##',name+'功能\n')
 w(link(apk),hashlib.sha256(apk.read_bytes()).hexdigest(),'\n')
 w('专题按原编号。链路摘取首条箭头行，无箭头取首句；证据仅列本节反引号内可在包中找到的标识，最多三个。无命中不代表没有实现。图号按主要用途归类，不代表整个专题已覆盖。')
 table('编号|专题与原文|链路或说明|包内线索|关联图号')
 fs={};branches=[]
 manual=dict(zip('11 35 9 16 25 28 58 14 6 10 44 43 37 2 19 54 23'.split(),re.findall(r'\| \d+ \| `([^`]+)`',F[0].read_text().split('关键代码定位')[-1])))
 for i,l in enumerate(txt):
  if not l.startswith('### '):continue
  num,title=l[4:].split(' ',1);num=num.rstrip('.')
  fs[num]=i+1
  body=[]
  for t in txt[i+1:]:
   if t.startswith('#'):break
   if t:body.append(t)
  for off,t in enumerate(txt[i+1:],i+2):
   if t.startswith('#'):break
   if t.startswith('- ') or '→' in t or re.search('失败|未解锁|不可用|超时|禁用|审核中|加载中|重试|撤回|余额不足|权限|到期|已满|异常|空态|锁定',t):
    branches.append((num,off,t.removeprefix('- ')))
  if not idx and num in manual:body.append('`'+manual[num]+'`')
  refs=[]
  for key in dict.fromkeys(re.findall(r'`([^\x60]{5,90})`',' '.join(body))):
   if key in files or key in z.namelist():refs.append(key)
   elif key.isascii():
    found=next((k for k,b in dex.items() if key.encode() in b),None)
    if found:refs.append(key+'@'+found)
   if len(refs)==3:break
  row(num,link(F[idx],i+1,title),next((t for t in body if '→' in t),body[0]),'、'.join(refs) or '待定位',' '.join(by.get(num,[])) if idx and num in by else '缺')
 w('\n##',name+'状态和操作候选\n')
 table('专题|文档行|原文候选|图证')
 for num,off,t in branches:
  row(num,link(F[idx],off),t,'待逐态匹配' if idx and num in by else '缺')
 print(name,len(branches))
 w('\n##',name+'页面与场景\n')
 table('场景与原文|APK 默认布局命中|布局或页面线索|状态判读')
 scenes=0
 for i,l in enumerate(ui[:251 if idx else 280]):
  if not l.startswith('### '):continue
  scenes+=1
  body=' '.join(ui[i+1:i+(4 if idx else 6)])
  labels=re.findall(r'\[([^]]+)\]\(',body)
  row(link(U[idx],i+1,l[4:]),str(len(set(labels)&L))+'/'+str(len(set(labels))), '、'.join(x if x in L else x+'待查' for x in labels),re.sub(r'\[[^]]+\]\([^)]+\)','',body).strip(' ·'))
 w('\n##',name+'入口和布局索引\n')
 table('类型|条目|原文行|包内复核|初始状态或关联')
 manifest=z.read('AndroidManifest.xml')
 counts=C()
 for i,l in enumerate(ui,1):
  if i<(252 if idx else 281):continue
  m=re.match(r'(?:### |\| ?)\[([^]]+)\]\(',l)
  if not m:continue
  k=m[1]
  typ=('脚本' if i<280 else '网页' if i<494 else '入口' if i<825 else '布局') if idx else ('入口' if i<372 else '布局')
  ok=k in L if typ=='布局' else (k.encode('utf-16-le') in manifest if typ=='入口' else None)
  if typ=='布局' and k.startswith('layout-'):
   typ='变体';ok=any(not v and n==k.split('/')[-1] for n,v in a)
  if typ=='布局' and not idx:info=ui[i+3]
  else:info=' · '.join(l.strip('|').split('|')[2 if typ=='布局' else 1:])
  counts[typ]+=1;counts[typ+'命中']+=int(bool(ok))
  row(typ,k,link(U[idx],i),'命中' if ok else '待核',re.sub(r'\[([^]]+)\]\([^)]+\)',r'\1',info)[:200])
 print(name,counts,len(fs),scenes,len(L),len(a)-len(L))
 stats.append((name,len(fs),scenes,len(L),len(a)-len(L),counts))
 if not idx:
  print([k for k in ('BotMomentsViewModel','getMomentsDetail','MomentsGuideDialog','MomentsEntranceBadgeBridge','queryMomentsEntranceStatus') if k.encode() in dex['classes24.dex']])
 del dex
w('\n## 星野逐图核验\n')
w('图号链接到还原 PNG。每组先查来源，再列具体状态。原文行只指专题，不是逐图说明。拆分标记为人工挑出的最低复查范围，未标记的仍需实机核验。')
split=set('01-04 03-04 09-04 10-04 11-02 12-03 13-04 14-04 15-03 15-04 15b-01 15b-03 15b-04 16-04 17-04 20-03 20-04 21-04 23-03 24-03 24-04 25-04 27-02 27-04'.split())
hits=C();lost=set();seen=C();pix=C();names=C();sizes=C()
docs=[*D.glob('03-*.md'),*X.glob('02-*.md')]
texts={p:p.read_text() for p in docs}
for r in J:
 w('\n###',r['id'],r['title'],'\n')
 refs=[]
 for ref in r['sources']:
  k=ref.split(' ')[0]
  ok=k[:-4] in L if k.endswith('.xml') else k in files or k in z.namelist()
  if not ok and (k.startswith('/') or k.startswith(('ugc/','notice/'))):
   status='索引' if any('['+k+']' in l for l in ui) else '待查'
  else:status='包内' if ok else '待查'
  hits[status]+=1
  if status=='待查':lost.add(k)
  refs.append(k+'：'+status)
 w('；'.join(refs))
 table('图号|状态|触发|画面变化|功能原文|逐图文档|拆分复查')
 for t in r['states']:
  p=X/t['file'];key=sid(t)
  seen[p]+=1;names[key]+=1
  sig=subprocess.check_output(['magick',str(p),'-format','%wx%h %Q %#','info:'],text=True).split()
  sizes[sig[0]]+=1;pix[sig[-1]]+=1
  num=next(i for i,ids in by.items() if key in ids)
  matches=[link(p2) for p2,s in texts.items() if key in s or p.name in s]
  hits['逐图']+=bool(matches)
  row(link(p,0,key),t['label'],t['trigger'],t['layoutDelta'],link(F[1],fs[num],num),' '.join(matches) or '缺','拆' if key[1:] in split else '—')
print(hits,lost,sizes,len(names),len(pix),len(seen),len(split),set((R/'screens').glob('*.png'))-set(seen))
print([txt[n-1] for i,n in fs.items() if i not in by])
w('\n## 星野长尾补录\n')
table('原文|功能组|内容|状态核验')
for n,l in enumerate(txt,1):
 if 1117<=n<=1128:row(link(F[1],n),*l.strip('|').split('|'),'待拆，不并入编号专题')

~~~
