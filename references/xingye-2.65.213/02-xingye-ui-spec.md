# 星野界面拆解

[简版](02-星野界面导读.md) · [可交互图册](02-xingye-ui-atlas.html) · [原始资源索引](INDEX.md)

## 覆盖范围

星野 Android 2.65.213。原有报告按资产类别抽样；此处以布局、注册入口和状态修改为单位。以下每条原生布局均有独立图册页，包含父子层级、约束、文案、尺寸、分组和可回查的代码候选。先读重点页，后查全表。图册是结构示意，不是截图。

|来源|计数|口径|
|---|---:|---|
|AndroidManifest|326|含第三方和中转 Activity，按 com.weaver / com.xingye 前缀命中 167 个，非独立屏数|
|原生默认布局|1996|含宿主、面板、列表行、SDK 和公共控件|
|设备变体|32|横屏、宽屏、布局方向或手表资源，见图册设备变体|
|布局节点|15717|显式 gone 1741 个，invisible 51 个；不递归展开 include|
|关联代码|1420|有布局引用或 ViewBinding 关联的默认布局；其中 817 份的关联类出现所选状态写入|
|React Native|23|5 个 bundle 的 Screen 注册，跨包同名保留|
|内置网页|209|含父路径、别名、活动与通配符；195 条找到邻近动态导入，188 条关联样式文件|

## 证据读法

- **XML** 是创建控件时的声明。gone 不占布局空间，invisible 保留几何位置；Group 会改写成员，父控件隐藏也会盖过子控件声明。0dp 在约束布局可表示拉伸，不能直接当作不可见。FrameLayout 看叠放顺序，LinearLayout 看方向，ConstraintLayout 看起止锚点和屏障。图册的“仅看初始结构”只过滤显式标记，不运行 Android。
- **代码** 按布局常量和绑定类反查引用者。图册行号对应本次 JADX 输出。Visibility 0、4、8 分别是显示、隐形占位、移除；Alpha 只改透明度。候选名来自相邻空值检查或绑定构造参数的字段匹配，跨布局类、局部变量和混淆可能误配。下表的写入是关联类中的调用次数，不是独立状态数；没有命中不代表无交互。
- **脚本** 导航注册与实际展现分开。RN 记录入口和组件模块号，网页记录路由及相邻导入。文案、样式、状态词为有上限的局部抽样，可能来自公共依赖或埋点；相对路径按对象嵌套合并，父节点可能指向默认子页。脚本中声明的功能不代表当前账号已开通。
- **未验证** 没有实机逐屏截图。远端页面、热更新、登录权限、付费和实验分流、键盘遮挡、动画时序、手势与最终像素均不能据静态分析定论。JADX 报 594 个错误，错误数不是缺页数。原生动态生成、绑定表达式、自定义绘制和多行调用可能漏掉。以下不将枚举穷尽等同于线上全覆盖。

## 重点界面

### 单聊主屏

[chat_page_with_bg_v2](02-xingye-ui-atlas.html#chat_page_with_bg_v2) · 背景在底，消息滚动区由顶栏边界和底部输入区夹住。新消息按钮、阶段升级、角色状态、背景控制器和视频标记初始移除。代码 ig3:5840–5863 在提醒数据缺失、校验失败或标志为零时隐藏 alertContainer 并继续；有效时覆盖背景、加暗并填标题副标题。不是默认每次进场都弹。

### 单聊输入区

[chat_view_bottom_bar_layout](02-xingye-ui-atlas.html#chat_view_bottom_bar_layout) · 附件、记忆、表情、相机、模型与红点各自开关。功能面板 invisible 保留测量空间；推荐和表情面板 gone 不占空间。SingleChatBottomView:1733–1752 动画显示时隐藏推荐图标，动画隐藏后根据 getEnableRecommendReal 恢复。

### AI

[chat_ai_message_item_v2](02-xingye-ui-atlas.html#chat_ai_message_item_v2) · 回复 消息容器上下各 12dp；可选 32dp 头像、名称和多选框在气泡外。正文与附加操作分层。adapter.f:1181–1189 续写图标换成旋转加载控件；673–676 可见反向替换。该等待只占操作位。

### 等待首条内容

[chat_ai_message_loading_item_v2](02-xingye-ui-atlas.html#chat_ai_message_loading_item_v2) · 独立的消息占位行，带左箭头和 loading 容器。头像、名称、提示文字初始移除。与现有气泡内续写等待不同。

### 思考区

[chat_thinking_view](02-xingye-ui-atlas.html#chat_thinking_view) · 标题旁有箭头，正文和分隔线独立；可容纳折叠呈现，是否默认展开不能只凭箭头判断。

### 换回复

[chat_rephrase_dialog_fragment](02-xingye-ui-atlas.html#chat_rephrase_dialog_fragment) · 标题、关闭与提示下方是翻页容器，页码配前后按钮。断网图文与重试按钮另成一组。下方改写、免费和订阅提示与内容翻页分离，卡片入口默认移除。

### 模型选择

[chat_model_switch_v2_dialog_fragment](02-xingye-ui-atlas.html#chat_model_switch_v2_dialog_fragment) · 标题、帮助与副标题下是带状态容器的滚动列表；介绍图、分隔和全局开关初始不占位。不能由弹层推断每次选择都会全局生效。

### 模型卡

[chat_model_switch_v2_card](02-xingye-ui-atlas.html#chat_model_switch_v2_card) · 名称、价格、勾选、描述和权益分区。限额计数、图标、新标记及标签组可独立出现，价格和勾选是不同元素。

### 语音通话

[chat_voice_phone_call_activity](02-xingye-ui-atlas.html#chat_voice_phone_call_activity) · 背景遮罩上有迷你、主通话、接通前控件组。接听与挂断各有加载位。VoicePhoneCallActivity.T9:1822–1857 切文字时收键盘入口、展开输入栏、请求焦点并交换两组可见性；返回语音清焦点、收输入栏，入口还受模式限制。

### 群聊

[chat_group_page_v2](02-xingye-ui-atlas.html#chat_group_page_v2) · 群聊单独声明背景图和阴影，消息列表沿用顶部边界与底栏，新消息按钮初始移除。不要把单聊提醒层自动套过来。

### 会话列表

[chat_contact_list_fragment](02-xingye-ui-atlas.html#chat_contact_list_fragment) · 骨架、刷新列表、空提示、重试各有容器。同步引导含开始和关闭；同步中是动画加两行说明。两组初始都移除，不等于列表为空。

### 聊天设置

[chat_full_settings_fragment](02-xingye-ui-atlas.html#chat_full_settings_fragment) · 返回与标题下方滚动。身份卡含头像、标签、描述；偏好分模型、气泡、背景、续说、主动消息、全屏等行。流式开关和解释、互动分组初始隐藏。

### 聊天背景

[chat_background_setting_dialog_fragment_layout](02-xingye-ui-atlas.html#chat_background_setting_dialog_fragment_layout) · 遮罩、拖动指示与标题包住滚动内容。普通背景与卡片背景分两栏段，各有创建或获取入口，确认键单列，预览与确认可分开。

### 存档列表

[chat_slot_list_activity](02-xingye-ui-atlas.html#chat_slot_list_activity) · 动态背景上并列关闭和帮助，渐变标题配数量，下方状态容器和列表。数量与内容分离。

### 存档详情

[chat_slot_detail_activity](02-xingye-ui-atlas.html#chat_slot_detail_activity) · 状态容器之外，背景图叠主色层，信息区与应用按钮分离；关闭与更多是不同出口。

### 小说阅读

[chat_novel_detail_page](02-xingye-ui-atlas.html#chat_novel_detail_page) · 退出和标题在滚动容器外，长文置于底边渐隐滚动区；该结构没有聊天输入栏。

### 剧情详情

[chat_story_detail_fragment](02-xingye-ui-atlas.html#chat_story_detail_fragment) · 底部面板上有关闭和举报，剧情名、编号、作者、订阅与连接量、聊天量、成就统计先于标签和分页内容。

### 记忆阅读

[chat_memory_feed_fragment](02-xingye-ui-atlas.html#chat_memory_feed_fragment) · 底图上覆盖消息列表，上下遮罩分隔信息与正文，顶部单独显示角色。与创建记忆的选中数工具栏分属不同布局。

### 主框架

[main_fragment](02-xingye-ui-atlas.html#main_fragment) · 内容容器与底部导航为两个子层，导航项由独立模板承载；不能由图标文件数推出线上标签数量。

### 首次偏好

[main_onboarding_fragment_v2](02-xingye-ui-atlas.html#main_onboarding_fragment_v2) · 滚动区中依次是招呼图、性别说明与三种选项、年龄标签列表、跳过和全年龄入口。全年龄副标题初始不占位。

### 手机登录

[login_telephone_fragment](02-xingye-ui-atlas.html#login_telephone_fragment) · 顶部退出与切换模式；号码、密码、验证码、邀请码分组。获取与倒计时为两个控件，提交文字和等待图标分离。XML 同时声明不表示各种输入同时出现。

### 首页推荐

[feed_fragment_v2](02-xingye-ui-atlas.html#feed_fragment_v2) · 翻页区、空占位、入口容器和侧栏按钮共享一层；外侧有通用状态视图。与瀑布流卡片分开。

### 发现角色卡

[feed_water_fall_npc_item](02-xingye-ui-atlas.html#feed_water_fall_npc_item) · 大图上覆遮罩和角标，下方角色头像、名字、描述、关系、作者及连接数分层；类型图标初始移除。

### 搜索入口

[npc_search_square_fragment](02-xingye-ui-atlas.html#npc_search_square_fragment) · 搜索框含搜索和清除图标，取消初始移除。下方单一片段容器可换入推荐、联想或结果。

### 搜索结果

[npc_search_result_fragment](02-xingye-ui-atlas.html#npc_search_result_fragment) · 顶部标签之外另有刷新列表、加载提示和含错误图、文案、重试键的区域。标签不在重试容器内。

### 角色主页

[npc_detail_page_activity](02-xingye-ui-atlas.html#npc_detail_page_activity) · 立绘、模糊层、顶遮罩与关闭更多按钮叠放；滚动信息含名称、编号、作者与数据。换头像和重置背景提示默认移除，另有青少年模式分组。

### 发动态

[npc_post_create_fragment](02-xingye-ui-atlas.html#npc_post_create_fragment) · 关闭和顶部发布位，下方滚动区含标签、正文、引用、媒体和关联角色。长文与已选头像组初始移除；底部另设发布位。

### 回忆列表

[npc_memories_fragment](02-xingye-ui-atlas.html#npc_memories_fragment) · 刷新列表、加载提示、图文重试区分开，重试区初始移除。

### 创作中心

[ugc_creation_center_fragment_v2](02-xingye-ui-atlas.html#ugc_creation_center_fragment_v2) · 底部面板承载分页和标签，工具条有关闭，标题与草稿入口初始隐藏。

### 生成形象

[ugc_create_figure_fragment_v4](02-xingye-ui-atlas.html#ugc_create_figure_fragment_v4) · 可滚动的配置段和底部确认区分开，按钮上方附加提示默认移除。具体输入由动态配置段决定。

### 形象确认

[ugc_figure_confirm_fragment_v4](02-xingye-ui-atlas.html#ugc_figure_confirm_fragment_v4) · 主图带水印、无效说明、可选举报和 AI 标记；头像另有编辑和无效图标。原图与提示词独立。默认操作组为重生成和确认，单独重生成键初始隐藏。

### 声音合成

[ugc_new_voice_synthesis_fragment](02-xingye-ui-atlas.html#ugc_new_voice_synthesis_fragment) · 确认按钮独立于协调滚动容器；压缩头部、自定义声音列表和分页区共同承载选声。

### 录音授权

[ugc_recording_dialog_fragment](02-xingye-ui-atlas.html#ugc_recording_dialog_fragment) · 遮罩上的面板依次给出朗读稿、时长提示、麦克风区与松手提示。时长、结束、进度和同意区独立；控件存在不代表已授权。

### 训练等待

[ugc_lora_create_loading_fragment](02-xingye-ui-atlas.html#ugc_lora_create_loading_fragment) · 动画按钮、进度文本、说明和分隔线构成专用等待态。进度值不由布局决定。

### 场景创作

[ugc_native_moment_fragment](02-xingye-ui-atlas.html#ugc_native_moment_fragment) · 关闭、角色名和引导压在场景区之上，底部操作独立。旋转手势说明层默认移除。

### 视频历史

[ugc_video_history_list_fragment_layout](02-xingye-ui-atlas.html#ugc_video_history_list_fragment_layout) · 通用状态页包刷新和列表，底部菜单初始不占位。

### 草稿箱

[ugc_draft_box_fragment](02-xingye-ui-atlas.html#ugc_draft_box_fragment) · 关闭和标题下先呈现草稿数量、两段说明和会员链接，列表在其后。说明区不属于任一草稿行。

### 开卡

[card_open_fragment](02-xingye-ui-atlas.html#card_open_fragment) · 跳过按钮与卡区分离。卡区初始隐形占位，静态图、动画图、遮罩、翻面、翻页和结果列表分层。store.open.chat.b:445–471 对遮罩、翻页和背景分开改透明度，部分层取一半值。

### 卡片详情

[card_detail_activity](02-xingye-ui-atlas.html#card_detail_activity) · 底图与滚动详情叠放，翻面、作者追加、商品信息、举报、分享和引导分区。三版操作栏初始都隐藏，不能把各版按钮拼成一排。

### 等级任务

[level_detail_item_task](02-xingye-ui-atlas.html#level_detail_item_task) · 图标、标题、说明、动作文案与图形各自布局，屏障协调右侧占宽。领取后和空权益另有独立条目。

### 会员详情

[vip_detail_fragment_v3](02-xingye-ui-atlas.html#vip_detail_fragment_v3) · 头部返回、标签、帮助之下，非会员区放标题、商品和说明，会员区放头像、名称、到期日及身份。两套头部初始隐藏，权益正文复用。

### 资产

[user_assets_fragment](02-xingye-ui-atlas.html#user_assets_fragment) · 标签条与分页器纵向排列；切分类与单类列表是两层布局。

### 个人主页

[user_profile_fragment](02-xingye-ui-atlas.html#user_profile_fragment) · 纯色、图、动态背景、压暗、渐变和模糊均为候选层。刷新区有可折叠头部和迷你头像昵称；邀请、背包、更多、角标分别受控。

### 个人资料

[user_edit_profile_fragment](02-xingye-ui-atlas.html#user_edit_profile_fragment) · 底部面板内可滚动编辑头像、名称、性别和设定。设定分组初始移除，聊天默认选项与提交分离。

### 通知

[notice_fragment](02-xingye-ui-atlas.html#notice_fragment) · 顶栏返回与标题，正文为列表。评论、关注、交易和订阅还各有独立布局或脚本入口，不能用一张列表概括。

### 设置

[setting_fragment](02-xingye-ui-atlas.html#setting_fragment) · 关闭和标题下是动态设置列表；调试入口初始移除。具体设置行需结合适配器，非固定菜单。

### 青少年密码

[setting_teenager_open_password_fragment](02-xingye-ui-atlas.html#setting_teenager_open_password_fragment) · 顶栏、密码标题、副标题与专用输入控件；二次确认、关闭和找回有各自的布局资源。

### 素材管理

[ugc/MATERIALS](02-xingye-ui-atlas.html#ugc/MATERIALS) · 深底 #121214，内容内边距上下 12、左右 16。状态上下文之外有空草稿、错误、选中与删除成功提示。与不可编辑路由共用模块 1036。

### 素材只读入口

[ugc/MATERIALS_UNEDITABLE](02-xingye-ui-atlas.html#ugc/MATERIALS_UNEDITABLE) · 与管理入口共用组件；模块里的删除提示不能证明此入口允许删除。

### 视频生成

[ugc/UG_GEN_VIDEO_PAGE](02-xingye-ui-atlas.html#ugc/UG_GEN_VIDEO_PAGE) · 全屏容器叠绝对定位控件，横向对齐操作。生成状态和审核状态分列；出现生成成功反馈不保证审核通过。

### 视频预览

[ugc/UG_VIDEO_PREVIEW_PAGE](02-xingye-ui-atlas.html#ugc/UG_VIDEO_PREVIEW_PAGE) · 预览模块单独注册；同样读取生成和审核状态，并有成功、失败提示。不是另一个生成进度值。

### 订阅通知

[notice/SUBSCRIBE_NOTICE](02-xingye-ui-atlas.html#notice/SUBSCRIBE_NOTICE) · 深底 #1C1D20，横向两端对齐，纵向内边距 12。模块含结果状态和错误提示。

### 签到面板

[/daily-checkin](02-xingye-ui-atlas.html#/daily-checkin) · sheetWrap 包背景和操作位。加载时有骨架字和按钮槽，异常有图标与说明。签到按钮另有禁用、视频进度与返回样式，双倍弹层独立注册。

### 背包装扮

[/user/backpack](02-xingye-ui-atlas.html#/user/backpack) · 顶部返回与资料预览卡，下方装扮分类。锁定卡片、徽标、操作键各有样式，空内容和等待分别处理。

### 举报

[/report](02-xingye-ui-atlas.html#/report) · 原因列表提供勾选态，图片区分添加、删除和计数；脚本含进度、失败和成功标识。

### 申诉

[/appeal](02-xingye-ui-atlas.html#/appeal) · 原因项含图标、选中标记与说明。图片证据模块与举报共用样式，提交成功和查询状态另有标识。

## 脚本导航

|入口|模块|状态线索|
|---|---|---|
|[explore/EXPLORE_MAIN](02-xingye-ui-atlas.html#explore/EXPLORE_MAIN)|[562, 779]|见子模块|
|[feed/INTERESTS](02-xingye-ui-atlas.html#feed/INTERESTS)|[562, 779]|selected、showToast、showsVerticalScrollIndicator、showsHorizontalScrollIndicator|
|[feed/HOT_RANK](02-xingye-ui-atlas.html#feed/HOT_RANK)|[562, 787]|statusbar_height|
|[notice/TRADE_NOTICE](02-xingye-ui-atlas.html#notice/TRADE_NOTICE)|[562, 579]|EResultStatus、showsVerticalScrollIndicator、status|
|[notice/SUBSCRIBE_NOTICE](02-xingye-ui-atlas.html#notice/SUBSCRIBE_NOTICE)|[562, 744]|Error、error、showToast、status_msg、status、EResultStatus|
|[ugc/PROGRESS_EDITOR](02-xingye-ui-atlas.html#ugc/PROGRESS_EDITOR)|[562, 1194]|showToast、status、status_msg、fail、status_message、error、challenge_setting_status、statusbar_height、setLoading|
|[ugc/MATERIALS](02-xingye-ui-atlas.html#ugc/MATERIALS)|[562, 1036]|UgcPageStatusContext、visible、status、EResultStatus、ugc_create_center_draft_box_empty、error_here、isSelected、selected、setSelected|
|[ugc/MATERIALS_UNEDITABLE](02-xingye-ui-atlas.html#ugc/MATERIALS_UNEDITABLE)|[562, 1036]|UgcPageStatusContext、visible、status、EResultStatus、ugc_create_center_draft_box_empty、error_here、isSelected、selected、setSelected|
|[ugc/PREVIEW_IMAGE_PAGE](02-xingye-ui-atlas.html#ugc/PREVIEW_IMAGE_PAGE)|[562, 1191]|loading、success、error、imageLoading、loadingText、UgcPageStatusContext、visible、subscribe_status、statusbar_height|
|[ugc/UG_VIDEO_PROMPT_PAGE](02-xingye-ui-atlas.html#ugc/UG_VIDEO_PROMPT_PAGE)|[562, 1212]|selectedText、selected、error、status_code、status_msg、showToast、ugc_upload_image_failed、fail、statusbar_height|
|[ugc/UG_VIDEO_LIBRARY](02-xingye-ui-atlas.html#ugc/UG_VIDEO_LIBRARY)|[562, 1218]|statusWrapper、statusText、status_code、status_msg、showToast、fail、generation_status、status、EVideoStatus|
|[ugc/UG_GEN_VIDEO_PAGE](02-xingye-ui-atlas.html#ugc/UG_GEN_VIDEO_PAGE)|[562, 1223]|generation_status、status、EVideoStatus、moderation_status、EUGVideoModerationStatus、status_code、showToast、status_message、fail|
|[ugc/UG_VIDEO_PREVIEW_PAGE](02-xingye-ui-atlas.html#ugc/UG_VIDEO_PREVIEW_PAGE)|[562, 1232]|generation_status、status、EVideoStatus、moderation_status、EUGVideoModerationStatus、showToast、ai_video_h5_success_toast、ai_video_h5_fail_toast、status_message|
|[ugc/MOMENT_GEN_VIDEO_PAGE](02-xingye-ui-atlas.html#ugc/MOMENT_GEN_VIDEO_PAGE)|[562, 1199]|errorContainer、status_code、showToast、status_msg、status、Error、moderation_status、VisibleNone、error_here|
|[ugc/DYNAMICBG_GEN_VIDEO_PAGE](02-xingye-ui-atlas.html#ugc/DYNAMICBG_GEN_VIDEO_PAGE)|[562, 1233]|generateFailTitle、npc_dynamic_creat_8_failed、generateFailSubTitle、npc_dynamic_creat_8_failed_1、reviewFailTitle、reviewFailSubTitle、npc_dynamic_creat_16_failed、emptyTip|
|[ugc/VIDEO_CARD_GEN_VIDEO_PAGE](02-xingye-ui-atlas.html#ugc/VIDEO_CARD_GEN_VIDEO_PAGE)|[562, 796]|generateFailTitle、generateFailSubTitle、npc_gacha_create_4_failed_2、reviewFailTitle、reviewFailSubTitle、emptyTip、status_code、status_msg、status|
|[ugc/DYNAMICBG_VIDEO_DETAIL_PAGE](02-xingye-ui-atlas.html#ugc/DYNAMICBG_VIDEO_DETAIL_PAGE)|[562, 1234]|generateFailTitle、npc_dynamic_creat_8_failed、generateFailSubTitle、npc_dynamic_creat_8_failed_1、emptyTip|
|[ugc/VIDEO_CARD_ATTACHMENT_GEN_VIDEO_PAGE](02-xingye-ui-atlas.html#ugc/VIDEO_CARD_ATTACHMENT_GEN_VIDEO_PAGE)|[562, 834]|generateFailTitle、generateFailSubTitle、npc_gacha_create_4_failed_2、reviewFailTitle、reviewFailSubTitle、emptyTip、status_code、status_msg|
|[index/Home](02-xingye-ui-atlas.html#index/Home)|[619, 620]|见子模块|
|[index/LikeNotice](02-xingye-ui-atlas.html#index/LikeNotice)|[619, 622]|Error、showToast、status_msg、status、EResultStatus|
|[index/MATERIALS](02-xingye-ui-atlas.html#index/MATERIALS)|[619, 878]|status、EResultStatus、ugc_create_center_draft_box_empty、status_code、selected、setSelected、imageStatus、EImageStatus、status_msg|
|[index/MATERIALS_UNEDITABLE](02-xingye-ui-atlas.html#index/MATERIALS_UNEDITABLE)|[619, 1040]|status、EResultStatus、status_code、ugc_create_center_draft_box_empty、selected、setSelected、imageStatus、EImageStatus、status_msg|
|[index/PREVIEW_IMAGE_PAGE](02-xingye-ui-atlas.html#index/PREVIEW_IMAGE_PAGE)|[619, 662]|loading、success、error、imageLoading、loadingText、showsVerticalScrollIndicator、showsHorizontalScrollIndicator、onError、status|

## 网页路径

|声明|脚本|状态线索|
|---|---|---|
|[/appeal](02-xingye-ui-atlas.html#/appeal)|index-CUP7OXvg.js|get_appeal_status、_checked_xa2bb_47、checked、frontend_appeal_page_submitted_successfully、status_msg、showProcess|
|[/ban_appeal](02-xingye-ui-atlas.html#/ban_appeal)|index-DdvauLNv.js|_checked_rzmia_74、checked、frontend_banappeal_page_submitted_successfully、status_msg、showProcess、success_btn、success_toast|
|[/report](02-xingye-ui-atlas.html#/report)|index-CWJflxNN.js|_status_1plqu_11、_checked_1plqu_62、status、checked、_checked_46hft_36、success、Error|
|[/safe_rewriter](02-xingye-ui-atlas.html#/safe_rewriter)|index-DPTMsxud.js|visible、_statusWrapper_9y5o3_99、_emptyIcon_9y5o3_106、_statusText1_9y5o3_114、_statusText2_9y5o3_119、statusWrapper、emptyIcon|
|[/identity_verify](02-xingye-ui-atlas.html#/identity_verify)|index-RIAx0lBV.js|disabled、_disabled_1mvsu_77、status、real_name_auth_status、status_msg、loading|
|[/guardian_verify](02-xingye-ui-atlas.html#/guardian_verify)|index-epkyjFEW.js|SmsCodeLocked、_disabled_1ui50_245、disabled、status_msg、fail_reason、checked、onLoginFail|
|[/login_verify_code](02-xingye-ui-atlas.html#/login_verify_code)|index-6D9ptGzR.js|_npcCardSelected_etqia_142、_successBlock_etqia_194、_errorBlock_etqia_224、_errorIcon_etqia_237、_errorText_etqia_250、npcCardSelected、successBlock|
|[/bind_card](02-xingye-ui-atlas.html#/bind_card)|index-DwQONpzC.js|_disabled_xt0w6_26、disabled、status、status_msg、Error、checked|
|[/app/delete](02-xingye-ui-atlas.html#/app/delete)|index-CFmJBEtv.js|待核|
|[/app/delete/new](02-xingye-ui-atlas.html#/app/delete/new)|index-mrwiy_UI.js|待核|
|[/risk_control](02-xingye-ui-atlas.html#/risk_control)|index-FsQ1M6OS.js|_loadingIcon_9k213_31、_disabled_9k213_87、loadingIcon、disabled、statusbar_height、status_msg、status_code|
|[/activity/select-npc-entrance](02-xingye-ui-atlas.html#/activity/select-npc-entrance)|index-DYkj4NGX.js|Error、success、failed、error_code、h5_entrance_retry_click、loading、retry|
|[/activity/dimensional_weave](02-xingye-ui-atlas.html#/activity/dimensional_weave)|index-unY9jXwA.js|empty_error、useStatusBarHeight、actionBlocked、dimensional_weave_action_blocked、mediaError、dimensional_weave_media_error、Error|
|[/video_gacha_campaign](02-xingye-ui-atlas.html#/video_gacha_campaign)|index-BdLj6PZU.js|loading、showcase、Error、LotteryError、status_code、status_msg、pageshow|
|[/xingye-h5-next/video_gacha_campaign](02-xingye-ui-atlas.html#/xingye-h5-next/video_gacha_campaign)|index-BdLj6PZU.js|loading、showcase、Error、LotteryError、status_code、status_msg、pageshow|
|[/departure_together](02-xingye-ui-atlas.html#/departure_together)|RouteEntry-BhtSX7a4.js|待核|
|[/claim_prize](02-xingye-ui-atlas.html#/claim_prize)|index-CTPA1x8d.js|empty_error、NetworkError、network_error、_empty_nx55t_1、empty、loading、error|
|[/new-user-gift-pack](02-xingye-ui-atlas.html#/new-user-gift-pack)|index-BVV3oiav.js|promotion_popup_pay_success、promotion_popup_pay_fail、Error、error_message、native_error、error_、loading|
|[/anniv3](02-xingye-ui-atlas.html#/anniv3)|index-Cn7odEpG.js|usePageVisible、usePurchaseBlocked、_lowerContentNativeEmpty_1vope_214、_lowerLoading_1vope_230、_taskItemLocked_1vope_596、_clueCodeLocked_1vope_862、_loadingDot_1vope_1081|
|[/anniv3/instructions](02-xingye-ui-atlas.html#/anniv3/instructions)|index-Btl3EqbH.js|visible|
|[/anniv3/report](02-xingye-ui-atlas.html#/anniv3/report)|index-DI56kVkg.js|_loadingStar_fcbqj_1190、loadingStar、loading、onError、showLabels、savePending、disabled|
|[/invite](02-xingye-ui-atlas.html#/invite)|index-6ak85d2o.js|visible、Error、error、failed、loading、showCelebration、showFloat|
|[/xclaw-invite](02-xingye-ui-atlas.html#/xclaw-invite)|index-Zc6xJQE5.js|Success、SystemError、_fillCodeBtnDisabled_1kf8h_245、fillCodeBtnDisabled、disabled、_inputDisabled_10nlm_74、_confirmBtnDisabled_10nlm_96|
|[/back_gift](02-xingye-ui-atlas.html#/back_gift)|index-D9Bjjf4O.js|empty、_empty_13374_76、status_msg、onLoginSuccess、onLoginFail、showRight|
|[/back_gift_v2](02-xingye-ui-atlas.html#/back_gift_v2)|index-C30jHX0G.js|locked、empty、_empty_n572v_82、status_msg、onLoginSuccess、onLoginFail、error|
|[/welcome_back_letter](02-xingye-ui-atlas.html#/welcome_back_letter)|index-DBQ8PmuE.js|error、showRight|
|[/ny_letter](02-xingye-ui-atlas.html#/ny_letter)|index-CoIFYh63.js|statusbar_height、error、showLeft、showMusic、showShare、visible、keyboardVisible|
|[/creator_season](02-xingye-ui-atlas.html#/creator_season)|index-DLLZcMKN.js|empty、_empty_1mghw_38、status_msg、success、Error、btn_status、showRight|
|[/dragon_boat_festival](02-xingye-ui-atlas.html#/dragon_boat_festival)|index-Dm5-ygy9.js|Error、success、_zongziCardSelected_mv5tl_275、_zongziCardLocked_mv5tl_282、_actionPending_mv5tl_539、zongziCardSelected、zongziCardLocked|
|[/activity/national_day_festival](02-xingye-ui-atlas.html#/activity/national_day_festival)|index-3-IHHm5d.js|_diamondChipEmpty_j5p9a_83、_actionPending_j5p9a_177、diamondChipEmpty、actionPending、pendingAction、disabled、loading|
|[/activity/double11_new_user_commercialization](02-xingye-ui-atlas.html#/activity/double11_new_user_commercialization)|index-BDqFL8e-.js|statusbar_height、showRuleEntry、loading、_grantStatus_1m07c_222、grantStatus、grant_status、disabled|
|[/qixi_topup](02-xingye-ui-atlas.html#/qixi_topup)|index-CDSWFq74.js|usePurchaseBlocked、visible、Error、success、failed、empty、fail|
|[/qixi_2026](02-xingye-ui-atlas.html#/qixi_2026)|index-BkVgumkD.js|_errorPage_1b6h3_1、errorPage、errorText|
|[/meow_summer_event](02-xingye-ui-atlas.html#/meow_summer_event)|index-DeJGeITu.js|empty、empty_ndg2e_1060、status_msg、call_native_fail_error、loading、selected_zongzi_id、selected_card_id|
|[/daily-checkin](02-xingye-ui-atlas.html#/daily-checkin)|index-Cq9lTLGT.js|_loadingSheet_k4454_31、_loadingSlots_k4454_82、_errorContent_k4454_236、_errorIcon_k4454_247、_errorMsg_k4454_251、loadingSheet、loadingSlots|
|[/daily-checkin/full](02-xingye-ui-atlas.html#/daily-checkin/full)|index-xo5Af77T.js|videoDisabled、disabled、visible、success、error、failed、showDoublePopup|
|[/daily-checkin/double-popup](02-xingye-ui-atlas.html#/daily-checkin/double-popup)|index-DEqsJ_XT.js|show、h5_daily_checkin_watch_video_fail、visible|
|[/interactive_video](02-xingye-ui-atlas.html#/interactive_video)|index-CnToUTty.js|useStatusBarHeight、Error、loading、error、retry、_loading_34ij0_119、_errorPanel_34ij0_193|
|[/interactive_video/detail](02-xingye-ui-atlas.html#/interactive_video/detail)|index-CqNalzLi.js|statusbar_height、error、showLeft、showMusic、showShare、visible、successShotId|
|[/social_link_submit](02-xingye-ui-atlas.html#/social_link_submit)|index-DfLRUDnw.js|disabled、_error_mpq5j_31、error、url_empty、Error、social_link_submit_target_resolve_error、npcStatus|
|[/social_link_submit/my](02-xingye-ui-atlas.html#/social_link_submit/my)|index-A7gmF3af.js|pending、social_link_submit_empty_pending、social_link_submit_empty_approved、social_link_submit_empty_rejected、status、social_link_submit_tab_pending、selected|
|[/](02-xingye-ui-atlas.html#/)|index-DmFJ7SXf.js|_selectedCard_nya8d_130、selectedCard、loading|
|[/download](02-xingye-ui-atlas.html#/download)|index-CeJLwwo_.js|visible|
|[/apk](02-xingye-ui-atlas.html#/apk)|index-Bz0e9Rd_.js|待核|
|[/apk/introduction](02-xingye-ui-atlas.html#/apk/introduction)|Introduction-ujbfhmf_.js|loading|
|[/apk/permission](02-xingye-ui-atlas.html#/apk/permission)|Permission-C4bON6Fr.js|loading|
|[/about_stories](02-xingye-ui-atlas.html#/about_stories)|index-DQuvlGVc.js|待核|
|[/creator_guide](02-xingye-ui-atlas.html#/creator_guide)|index-C3ZDU7jV.js|selected、checked、uploading、_h5StatusBar_55e4j_14、h5StatusBar|
|[/claw/:nameAndNpcId](02-xingye-ui-atlas.html#/claw/:nameAndNpcId)|index-CyvD7OIM.js|_pending_1h99e_168、_error_1h99e_172、_pendingDot_1h99e_208、_retryBtn_1h99e_227、pending、error、pendingDot|
|[/claw-guide](02-xingye-ui-atlas.html#/claw-guide)|index-F6HTJKsT.js|_statusIcon_vgpnx_86、statusIcon、error、failed、_modalMaskVisible_egb9z_28、_modalSheetVisible_egb9z_46、_modalRadioSelected_egb9z_227|
|[/claw-usage-guide](02-xingye-ui-atlas.html#/claw-usage-guide)|index-CQQ3HdSV.js|loading|
|[/claw-settings/heartbeat](02-xingye-ui-atlas.html#/claw-settings/heartbeat)|index-CsCcJ-O1.js|loading、status_msg、claw_settings_load_failed、claw_settings_save_success、claw_settings_save_failed、visibleHeight、claw_heartbeat_loading|
|[/claw-settings/profile](02-xingye-ui-atlas.html#/claw-settings/profile)|index-DzEkT5sQ.js|_loading_1wkeq_57、loading、visibleHeight、claw_settings_save_success、status_msg、claw_settings_save_failed、claw_heartbeat_loading|
|[/claw-settings/proactive-msg](02-xingye-ui-atlas.html#/claw-settings/proactive-msg)|index-CL465Mvm.js|Error、empty、throwExceptionOnParseError、anErrorOccuredWhenGeneratingTheExpressionD、error、errore、_loadingText_1076d_20|
|[/claw-create](02-xingye-ui-atlas.html#/claw-create)|index-B_UvThV4.js|openclaw_pending、loading、disabled|
|[/claw-create-loading](02-xingye-ui-atlas.html#/claw-create-loading)|index-BeF-AY9J.js|_pending_3w9n3_126、_pendingDot_3w9n3_158、pending、pendingDot、openclaw_pending、Error、claw_create_submit_error|
|[/claw-online-season](02-xingye-ui-atlas.html#/claw-online-season)|index-CneqDdCY.js|_myStatusMeta_8ab4t_672、myStatusMeta、status、failed、onLoginSuccess、onLoginFail、status_msg|
|[/playlet-studio/:playletId?](02-xingye-ui-atlas.html#/playlet-studio/:playletId?)|index-Djn-7USP.js|_useButtonSelected_1dgr0_273、useButtonSelected、selectedUrls、onerror、selected、disabled、Error|
|[/long_article](02-xingye-ui-atlas.html#/long_article)|index-Bz0e9Rd_.js|待核|
|[/long_article/generate](02-xingye-ui-atlas.html#/long_article/generate)|index-B3zYu6-K.js|generate_novel_fail_toast_view、_emptyText_1ehkq_16、_emptyBtn_1ehkq_24、_status_1ehkq_82、emptyText、emptyBtn、status|
|[/long_article/publish/:longArticleId](02-xingye-ui-atlas.html#/long_article/publish/:longArticleId)|index-BW2Ze6IP.js|long_article_show_tips_user、statusbar_height、publish_status、success、chat_content_detail_botton_post_success、fail、status_msg|
|[/long_article/list](02-xingye-ui-atlas.html#/long_article/list)|index-Ds-ssYQy.js|_emptyContainer_p0xwj_161、_emptyText_p0xwj_178、_emptyBtn_p0xwj_187、_loading_p0xwj_290、emptyContainer、emptyText、emptyBtn|
|[/long_article/detail/:detailId](02-xingye-ui-atlas.html#/long_article/detail/:detailId)|index-Cd2m6dZE.js|usePageVisible、onLoginSuccess、status_msg、visible、onOpenAppFail、pageVisible、moderation_status|
|[/long_article/list_all](02-xingye-ui-atlas.html#/long_article/list_all)|index-Ds-ssYQy.js|_emptyContainer_p0xwj_161、_emptyText_p0xwj_178、_emptyBtn_p0xwj_187、_loading_p0xwj_290、emptyContainer、emptyText、emptyBtn|
|[/playlet_space](02-xingye-ui-atlas.html#/playlet_space)|index-Cb14n5H6.js|loading、onError、list_unlocked、Error、Unlocked、unlocked、status_code|
|[/npc_video/feed_back_modal](02-xingye-ui-atlas.html#/npc_video/feed_back_modal)|index-X9vfADZi.js|uniShowToast、_selected_gxxdx_47、selected、selectedReasons、disabled、loading、show_feedback_prompt|
|[/npc_video/same_create_modal](02-xingye-ui-atlas.html#/npc_video/same_create_modal)|index-CiLqTLtS.js|useStatusBarHeight、useUserAppearanceStatus、errorMessage、failure_reason、failed、error_message、Error|
|[/npc_video/same_create_modal/instruction](02-xingye-ui-atlas.html#/npc_video/same_create_modal/instruction)|index-Bz0e9Rd_.js|待核|
|[/npc_video/same_create_modal/user_instruction](02-xingye-ui-atlas.html#/npc_video/same_create_modal/user_instruction)|index-Bz0e9Rd_.js|待核|
|[/npc_video/same_create_modal/user_instruction/detail](02-xingye-ui-atlas.html#/npc_video/same_create_modal/user_instruction/detail)|index-DBBSr5L1.js|loading、onError、_error_8hf2a_13、_retryBtn_8hf2a_22、error、retryBtn、historyLoading|
|[/npc_video/same_create_modal/instruction/history](02-xingye-ui-atlas.html#/npc_video/same_create_modal/instruction/history)|index-CNgut7mp.js|loading、loadingMore、success_counts、error、h5_instruction_message_fetch_history_failed、instruction_history_empty_view、status|
|[/npc_video/same_create_modal/user_instruction/history](02-xingye-ui-atlas.html#/npc_video/same_create_modal/user_instruction/history)|index-BcIbr2I3.js|_empty_wmbyf_16、empty、loading、loadingMore、success_counts、h5_instruction_user_instruction_history_loading、status|
|[/user_moment](02-xingye-ui-atlas.html#/user_moment)|index-Do3yNZgZ.js|useStatusBarHeight、useUserAppearanceStatus、loading、_loading_d5f07_47、statusBarHeight、status、showError|
|[/chat-memory-generate](02-xingye-ui-atlas.html#/chat-memory-generate)|index-ZJINIxQS.js|loading、onError、_optionCardDisabled_1fwk3_20、optionCardDisabled、Error、chat_memory_success_、chat_memory_fail_|
|[/npc_video_gallery](02-xingye-ui-atlas.html#/npc_video_gallery)|index-BB7FDCvn.js|useStatusBarHeight、loading、_loading_n2j67_220、statusBarHeight、errorMessage、h5_npc_video_error_network、error|
|[/npc_video_create](02-xingye-ui-atlas.html#/npc_video_create)|index-C43I1-MZ.js|useStatusBarHeight、useUserAppearanceStatus、selectedTemplate、selectedNpc、selectedTemplateId、loading、disabled|
|[/npc_video](02-xingye-ui-atlas.html#/npc_video)|index-BXqP9XX6.js|empty_error、useStatusBarHeight、_creatorSafeBottomLocked_u3wh6_24、_creatorTopOverlayPending_u3wh6_142、creatorSafeBottomLocked、creatorTopOverlayPending、creatorMoreVisible|
|[/npc_video_feed](02-xingye-ui-atlas.html#/npc_video_feed)|index-BXqP9XX6.js|empty_error、useStatusBarHeight、_creatorSafeBottomLocked_u3wh6_24、_creatorTopOverlayPending_u3wh6_142、creatorSafeBottomLocked、creatorTopOverlayPending、creatorMoreVisible|
|[/livestudio/gen](02-xingye-ui-atlas.html#/livestudio/gen)|index-Fv5sNCVi.js|status、image__error、failed、loading、onError、disabled、pending|
|[/livestudio/moments](02-xingye-ui-atlas.html#/livestudio/moments)|index-fCRdMHyA.js|visible、disabled、onVisibleChanged、showSwitch、showProgress、onerror、loading|
|[/rank](02-xingye-ui-atlas.html#/rank)|index-ti3KVTea.js|_visible_k4w8l_21、visible、defaultVisible、onVisibleChange|
|[/rank/supporters](02-xingye-ui-atlas.html#/rank/supporters)|Supporters-DxgC90Un.js|待核|
|[/tag/:tagID](02-xingye-ui-atlas.html#/tag/:tagID)|index-CbFeSeAT.js|empty、_emptyContainer_1iy5s_1、emptyContainer、statusbar_height、statusBarHeight、visible、_emptyCreateBtn_1l563_1|
|[/ugc_sign](02-xingye-ui-atlas.html#/ugc_sign)|index-Bp7g8oWP.js|disabled、loading、visible、showClose、_disabled_1pz4v_100、_selected_1pz4v_100、_empty_1pz4v_113|
|[/discovery/ref_detail](02-xingye-ui-atlas.html#/discovery/ref_detail)|index-KXeoLZSM.js|empty_error、empty、selectedNpc、subscribedFeedbackVisible、onError、disabled、error|
|[/jsb_test](02-xingye-ui-atlas.html#/jsb_test)|index-BDv-slA0.js|待核|
|[*](02-xingye-ui-atlas.html#*)|index-DfPWAShA.js|Error、RouteNotFoundError、http_status、addError|
|[/feed-suggest](02-xingye-ui-atlas.html#/feed-suggest)|index-Bz0e9Rd_.js|待核|
|[/feed-suggest/npc_video](02-xingye-ui-atlas.html#/feed-suggest/npc_video)|index-DEdhnvK8.js|useStatusBarHeight、useUserAppearanceStatus、Error、failed、error_code、success、loading|
|[/feed-suggest/npc_phone](02-xingye-ui-atlas.html#/feed-suggest/npc_phone)|index-Br8e1h8T.js|show_more、onError、status_code、Error、status_msg、btn_status、update_success|
|[/feed-suggest/playlet](02-xingye-ui-atlas.html#/feed-suggest/playlet)|index-Gp_O838C.js|Error、status_code、status_msg、failed、onError、h5_feed_playlet_open_failed|
|[/feed-suggest/my_corner](02-xingye-ui-atlas.html#/feed-suggest/my_corner)|index-tuJ3jrPD.js|statusBarHeight、isLoading、status、loading、onError、failed、statusbar_height|
|[/feed-suggest/social_moment](02-xingye-ui-atlas.html#/feed-suggest/social_moment)|index-DXJ2YSJX.js|locked_content、_npcBackdropLoading_180z2_29、_previewLoading_180z2_56、_pendingMomentCard_180z2_550、npcBackdropLoading、previewLoading、pendingMomentCard|
|[/feed-suggest/activity_page](02-xingye-ui-atlas.html#/feed-suggest/activity_page)|index-vufff9v2.js|_loading_belew_1、_loadingSpinner_belew_26、loading、loadingSpinner、status|
|[/feed-suggest/feed_card](02-xingye-ui-atlas.html#/feed-suggest/feed_card)|index-Gp_-EQN7.js|_loadingSpinner_vq4kh_220、loadingSpinner、isLoading、loading、onError、Error、status_code|
|[/goods](02-xingye-ui-atlas.html#/goods)|index-Bz0e9Rd_.js|待核|
|[/goods/exchange](02-xingye-ui-atlas.html#/goods/exchange)|index-BW993Ul8.js|disabled、status_msg、is_success、onLoginSuccess、visible|
|[/goods/list](02-xingye-ui-atlas.html#/goods/list)|index-DT8ebaF1.js|status_msg|
|[/goods/detail/:goozyID](02-xingye-ui-atlas.html#/goods/detail/:goozyID)|index-BtidmTng.js|_disabled_1r793_167、disabled、status、status_msg、is_success、error、Error|
|[/live](02-xingye-ui-atlas.html#/live)|index-CncGph86.js|待核|
|[/live/home](02-xingye-ui-atlas.html#/live/home)|index-lpiaaaIT.js|session_status、Error、listFailed、emptyLive、emptyLiveHint、loadingRooms、loading|
|[/live/play](02-xingye-ui-atlas.html#/live/play)|index-BfnOqB_B.js|Locked、Failed、status、Error、failure_reason、error_msg、status_msg|
|[/live/share](02-xingye-ui-atlas.html#/live/share)|index-Cl4RczIf.js|loading、onError、status、unlocked|
|[/magic/npc-send-images/purchase-confirm](02-xingye-ui-atlas.html#/magic/npc-send-images/purchase-confirm)|index-CMyxpSK_.js|statusCode、failed、success、fail、Error、showToast、_error_1g6fw_37|
|[/share](02-xingye-ui-atlas.html#/share)|index-Bz0e9Rd_.js|待核|
|[/share/chat](02-xingye-ui-atlas.html#/share/chat)|index-XFl-c3g-.js|_loading_1wtql_1、loading、_loading、focusedRef、query_npc_status、_error_74q4o_9、error|
|[/share/image](02-xingye-ui-atlas.html#/share/image)|index-ByvyC4px.js|visible|
|[/share/material](02-xingye-ui-atlas.html#/share/material)|index-nMxjeO-g.js|_emptyMaterial_qbumn_1、emptyMaterial、_loading_1bwp3_220、_disabled_1bwp3_226、loading、disabled、handleOpenWxAppFail|
|[/share/memory/:memoryID](02-xingye-ui-atlas.html#/share/memory/:memoryID)|index-BLWV-3mA.js|待核|
|[/share/chat_history/:memoryID](02-xingye-ui-atlas.html#/share/chat_history/:memoryID)|index-Bcs2ywq8.js|待核|
|[/share/template](02-xingye-ui-atlas.html#/share/template)|index-Bp5VmFjj.js|_loading_1kjoz_203、loading、_loading、handleOpenXingyeAppFail、wav_status、Loading、onerror|
|[/share/video](02-xingye-ui-atlas.html#/share/video)|index-CnqOH7n3.js|showWeiXinTag、onOpenWxLaunchModalFail、onOpenWxLaunchModalSuccess、visible、user_create_center_video_moment_scene_view_share_open_failed、renderErrorMsg|
|[/share/post](02-xingye-ui-atlas.html#/share/post)|index-D9BbHbdL.js|_loadingWrapper_b4ghw_49、_videoError_b4ghw_87、loadingWrapper、videoError、onError、visible、showRight|
|[/share/voyage_pass/npc](02-xingye-ui-atlas.html#/share/voyage_pass/npc)|index-Cf2flrkj.js|usePageVisible、onSuccess、loading、visible、error、status、fullscreenerror|
|[/share/fm](02-xingye-ui-atlas.html#/share/fm)|index-CC2n1mGD.js|usePageVisible、_disabled_1ktj8_9、disabled、loading、error、empty、onOpenAppFail|
|[/uni_video_share](02-xingye-ui-atlas.html#/uni_video_share)|index-CoWLhUBI.js|onOpenAppFail、showWeiXinTag、onOpenWxLaunchModalFail、onOpenWxLaunchModalSuccess、visible|
|[/social_moment/feed](02-xingye-ui-atlas.html#/social_moment/feed)|index-CeFqaJ_y.js|usePageVisible、empty_error、empty、_txWorldEmpty_1jecw_146、_txWorldEmptyArt_1jecw_156、_txWorldEmptyGlow_1jecw_174、_txWorldEmptyEyebrow_1jecw_186|
|[/social_moment/detail](02-xingye-ui-atlas.html#/social_moment/detail)|index-CcFTcBvf.js|empty_error、statusbar_height、social_moment_unread_summary_fail、status_msg、statusBarHeight、showComment、onLoginSuccess|
|[/my_moment](02-xingye-ui-atlas.html#/my_moment)|index-D8YFn2fa.js|empty_error、_loading_kfjsz_8、_empty_kfjsz_9、loading、empty、showComment、status_msg|
|[/exclusive_social_moment](02-xingye-ui-atlas.html#/exclusive_social_moment)|index-Bz0e9Rd_.js|待核|
|[/exclusive_social_moment/txworld-share-publish](02-xingye-ui-atlas.html#/exclusive_social_moment/txworld-share-publish)|index-DDaKes2d.js|empty_error、onLoginFail、onPublishSuccess、visible|
|[/exclusive_social_moment/feed](02-xingye-ui-atlas.html#/exclusive_social_moment/feed)|index-B_cWWFW6.js|empty_error、empty_placeholder、locked_content、usePageVisible、_error_1h70t_1、error、Error|
|[/exclusive_social_moment/detail](02-xingye-ui-atlas.html#/exclusive_social_moment/detail)|index-B3kLwuiL.js|empty_error、statusbar_height、onLoginSuccess、showRight|
|[/exclusive_social_moment/publish](02-xingye-ui-atlas.html#/exclusive_social_moment/publish)|index-CYGOZFHb.js|empty_placeholder、_loadingWrapper_1t5vt_181、_empty_1t5vt_195、_emptyIcon_1t5vt_203、_emptyTitle_1t5vt_210、_emptySubtitle_1t5vt_218、_confirmBtnDisabled_1t5vt_258|
|[/exclusive_social_moment/subscribed_feed](02-xingye-ui-atlas.html#/exclusive_social_moment/subscribed_feed)|index-BD8IYk49.js|empty_placeholder、usePageVisible、empty_error、Error、visible、visibleRef、loading|
|[/post](02-xingye-ui-atlas.html#/post)|index-Bx2UE1me.js|usePageVisible、empty_error、loading、onError、disabled、Agent_Comment_Section_Toast_Deletion_Successful、_errorPage_19m9m_40|
|[/post/publish](02-xingye-ui-atlas.html#/post/publish)|index-DFPtjCsk.js|_status_1wnrg_16、_retry_1wnrg_26、status、retry、failed、onRetry、h5_npcvideo_operation_failed|
|[/emoji](02-xingye-ui-atlas.html#/emoji)|index-DHkQHryJ.js|failedIds、selected_emoji_ids、failures、status_code、status、fail_reason、h5_emoji_history_generate_fail|
|[/emoji/create](02-xingye-ui-atlas.html#/emoji/create)|index-C6ksrE11.js|_loading_iy201_61、_retry_iy201_68、loading、retry、h5_emoji_global_load_failed、h5_emoji_global_retry、checked|
|[/emoji/chat-manage](02-xingye-ui-atlas.html#/emoji/chat-manage)|index-CJNxIG0X.js|待核|
|[/emoji/mine](02-xingye-ui-atlas.html#/emoji/mine)|index-CJNxIG0X.js|待核|
|[/emoji/history](02-xingye-ui-atlas.html#/emoji/history)|index-CjbBPsoR.js|_status_3dmc6_29、_taskStatus_3dmc6_63、_failed_3dmc6_68、status、taskStatus、failed、loading|
|[/emoji/select-npc](02-xingye-ui-atlas.html#/emoji/select-npc)|index-CJNxIG0X.js|待核|
|[/emoji/user-home](02-xingye-ui-atlas.html#/emoji/user-home)|index-xUbuiaXR.js|_status_1nwpc_115、status、onLoginSuccess、visible、loading、onError、selected|
|[/ai-generation-notice](02-xingye-ui-atlas.html#/ai-generation-notice)|index-BOjMcrVM.js|待核|
|[/static](02-xingye-ui-atlas.html#/static)|index-Bz0e9Rd_.js|待核|
|[/static/personal_info_collection](02-xingye-ui-atlas.html#/static/personal_info_collection)|index-7bGmOvVf.js|待核|
|[/static/tripartite_sharing_list](02-xingye-ui-atlas.html#/static/tripartite_sharing_list)|index-CHpf99IW.js|待核|
|[/static/ai_generation_notice](02-xingye-ui-atlas.html#/static/ai_generation_notice)|index-BOjMcrVM.js|待核|
|[/static/service](02-xingye-ui-atlas.html#/static/service)|index-3cmJlJRY.js|待核|
|[/static/privacy_adr](02-xingye-ui-atlas.html#/static/privacy_adr)|Android-DXUUv5M6.js|待核|
|[/static/privacy_ios](02-xingye-ui-atlas.html#/static/privacy_ios)|Ios-DMC9j0j6.js|待核|
|[/static/privacy](02-xingye-ui-atlas.html#/static/privacy)|index-LLusv4Lv.js|待核|
|[/static/card_service](02-xingye-ui-atlas.html#/static/card_service)|index-bkorI2iy.js|待核|
|[/static/value_added_service](02-xingye-ui-atlas.html#/static/value_added_service)|index-BF8h8jW0.js|待核|
|[/static/appeal](02-xingye-ui-atlas.html#/static/appeal)|index-BBqN9YAr.js|待核|
|[/static/image](02-xingye-ui-atlas.html#/static/image)|index-HNLYum-3.js|show_create_btn|
|[/static/faq](02-xingye-ui-atlas.html#/static/faq)|index-DYNOc03t.js|待核|
|[/static/story_guide](02-xingye-ui-atlas.html#/static/story_guide)|index-CBjHzDyb.js|待核|
|[/static/creator_guide](02-xingye-ui-atlas.html#/static/creator_guide)|index-C3ZDU7jV.js|selected、checked、uploading、_h5StatusBar_55e4j_14、h5StatusBar|
|[/static/moment_guide](02-xingye-ui-atlas.html#/static/moment_guide)|index-xDIrGpmW.js|loading|
|[/static/social_moment_guide](02-xingye-ui-atlas.html#/static/social_moment_guide)|index-D3R-nqcE.js|待核|
|[/static/about](02-xingye-ui-atlas.html#/static/about)|index-BlUrrpcc.js|Error、disabled、TypeError、ReferenceError、success、error、failed|
|[/static/registration](02-xingye-ui-atlas.html#/static/registration)|index-BS9srEI6.js|待核|
|[/static/vip_contract](02-xingye-ui-atlas.html#/static/vip_contract)|index-DzPrdFng.js|待核|
|[/static/originality_statement/:npcID](02-xingye-ui-atlas.html#/static/originality_statement/:npcID)|index-nx6XV9vf.js|_disabled_1cme5_53、_checked_1cme5_53、disabled、checked、loading、onSuccess、visible|
|[/static/minor_info_protection_rule](02-xingye-ui-atlas.html#/static/minor_info_protection_rule)|index-DaySWn3D.js|待核|
|[/term/community_covenant](02-xingye-ui-atlas.html#/term/community_covenant)|index-uJzUZX-A.js|待核|
|[/feedback_help](02-xingye-ui-atlas.html#/feedback_help)|index-DR812sux.js|loading|
|[/feedback_help/question/:questionID](02-xingye-ui-atlas.html#/feedback_help/question/:questionID)|Question-CWYS1EUW.js|loading|
|[/feedback_help/category/:categoryID](02-xingye-ui-atlas.html#/feedback_help/category/:categoryID)|Category-CtzUc16Y.js|loading|
|[/feedback](02-xingye-ui-atlas.html#/feedback)|index-DXcbLsn8.js|_checked_lc9fu_57、checked、status_msg、Error、showProcess|
|[/tx-agent/hybrid-memory/home](02-xingye-ui-atlas.html#/tx-agent/hybrid-memory/home)|TXAgentHybridMemoryHome-BOTQuAiP.js|loading、onError、selected、locked、status、memory_landing_locked、Locked|
|[/tx-agent/hybrid-memory/characters](02-xingye-ui-atlas.html#/tx-agent/hybrid-memory/characters)|TXAgentHybridMemoryCharacters-D5RaDR30.js|_empty_1b4eq_374、_retry_1b4eq_414、empty、retry、status、memory_picker_loading、Loading|
|[/tx-agent/hybrid-memory](02-xingye-ui-atlas.html#/tx-agent/hybrid-memory)|TXAgentHybridMemory-BX5KYl6E.js|待核|
|[/tx-agent/guide](02-xingye-ui-atlas.html#/tx-agent/guide)|index-DL1h59Ql.js|visibleHeight、error、failed、onLoginSuccess|
|[/tx-agent/profile-preview](02-xingye-ui-atlas.html#/tx-agent/profile-preview)|index-BWtXcQQw.js|_loading_1gog5_71、loading、Loading|
|[/tx-agent/explore](02-xingye-ui-atlas.html#/tx-agent/explore)|index-DHpcSxzF.js|待核|
|[/tx-agent/history](02-xingye-ui-atlas.html#/tx-agent/history)|index-Bj3W4nad.js|_emptyState_11h05_238、_emptyIcon_11h05_247、_emptyText_11h05_262、_emptyCta_11h05_269、_loadingMore_11h05_287、emptyState、emptyIcon|
|[/tx-agent/messages](02-xingye-ui-atlas.html#/tx-agent/messages)|index-CRedWAy7.js|usePageVisible、_emptySection_esf5m_16、emptySection、empty、error、failed、pageVisible|
|[/tx-agent/usage-guide](02-xingye-ui-atlas.html#/tx-agent/usage-guide)|index-COtKBqLt.js|待核|
|[/tx-agent/island-preview](02-xingye-ui-atlas.html#/tx-agent/island-preview)|index-NaN_BUw1.js|unlocked_at_ms|
|[/tx-agent/drama](02-xingye-ui-atlas.html#/tx-agent/drama)|DramaOptionsPreview-Ck6-8b1f.js|usePageVisible、keepEmpty、disabled、getFieldError、getFieldsError、error、empty|
|[/tx-agent/drama/create](02-xingye-ui-atlas.html#/tx-agent/drama/create)|DramaCreatePage-DwfNKyDQ.js|_errorTip_camee_652、errorTip、isInsufficientBalanceError、onError、error、success、status|
|[/tx-agent/search](02-xingye-ui-atlas.html#/tx-agent/search)|index-D3cYoyCp.js|_voiceWaveLoading_1y8e9_595、_emptyState_1y8e9_656、_emptyIcon_1y8e9_665、_emptyText_1y8e9_682、_loadingState_1y8e9_689、_loadingMore_1y8e9_696、voiceWaveLoading|
|[/tx-agent/feed](02-xingye-ui-atlas.html#/tx-agent/feed)|index-DC77bGok.js|usePageVisible|
|[/tx-agent](02-xingye-ui-atlas.html#/tx-agent)|index-aXN6G5NP.js|usePageVisible、Error、error、generatedError、loading、isLocked、onerror|
|[/txworld/summary](02-xingye-ui-atlas.html#/txworld/summary)|index-CRMaRs-E.js|failed、_failed_mrkrt_97、_empty_mrkrt_331、_retry_mrkrt_369、empty、retry、loading|
|[/txworld/introduction](02-xingye-ui-atlas.html#/txworld/introduction)|index-BzA5wOib.js|loading|
|[/record/card](02-xingye-ui-atlas.html#/record/card)|index-k6F7Kp99.js|empty_error、loading、error、onError、status_msg、empty|
|[/weekly_report](02-xingye-ui-atlas.html#/weekly_report)|index-DxUHc_Yq.js|status_msg、disabled、npc_show_chat_page_ucnt、loading、error、Error、onOpenAppFail|
|[/theme/preview](02-xingye-ui-atlas.html#/theme/preview)|index-B93g1-U3.js|white_loading、loading、status_msg、errorText、theme_preview_h5_page_error_title、theme_preview_h5_page_error_btn_text、visible|
|[/series/epilogue/:seriesId](02-xingye-ui-atlas.html#/series/epilogue/:seriesId)|index-y-mEYv6X.js|loading、error、Error、onError、status_msg、errorText、series_epilogue_h5_error_content|
|[/level](02-xingye-ui-atlas.html#/level)|index-Bz0e9Rd_.js|待核|
|[/level/doc/:docType](02-xingye-ui-atlas.html#/level/doc/:docType)|index-DM37NfVT.js|status_msg、visible|
|[/spend_level/rule](02-xingye-ui-atlas.html#/spend_level/rule)|index-TK15_8Zp.js|selected、showBenefits|
|[/star_rank](02-xingye-ui-atlas.html#/star_rank)|index-Cbe7Vqlf.js|_retryBtn_1qr3q_244、retryBtn、onLoginSuccess、series_epilogue_h5_error_btn_text、visible、showRight、h5_memory_loading|
|[/achievement](02-xingye-ui-atlas.html#/achievement)|index-Bz0e9Rd_.js|待核|
|[/achievement/npc](02-xingye-ui-atlas.html#/achievement/npc)|index-bmSC38MC.js|visible、h5_memory_loading、ranking_npc_pfp_unlocked|
|[/achievement/user](02-xingye-ui-atlas.html#/achievement/user)|index-i2KqvAVF.js|unlocked、retryBtn、series_epilogue_h5_error_btn_text、visible、h5_memory_loading、ranking_npc_pfp_unlocked、errorText|
|[/user](02-xingye-ui-atlas.html#/user)|index-Bz0e9Rd_.js|待核|
|[/user/vip_benefit](02-xingye-ui-atlas.html#/user/vip_benefit)|index-XGJ4cFx-.js|usePageVisible、_unclockedTitle_1vc6x_52、_disabled_1vc6x_480、unclockedTitle、disabled、btn_status、mbr_page_claim_successful_check_wallet|
|[/user/change_phone](02-xingye-ui-atlas.html#/user/change_phone)|index-D29S7Brr.js|onerror、Error、errorcode、errorCode、errormsg、errorMessage、loading|
|[/user/find_phone](02-xingye-ui-atlas.html#/user/find_phone)|index-XFlfDdXU.js|待核|
|[/user/appeal_form](02-xingye-ui-atlas.html#/user/appeal_form)|index-CeE_h0Eu.js|_successIcon_14p8i_10、_successTitle_14p8i_15、_successDesc_14p8i_22、successIcon、successTitle、successDesc、appeal_form_submit_success|
|[/extract_card](02-xingye-ui-atlas.html#/extract_card)|index-DhwSd_lH.js|card_status、loading、_loadingWrap_1won2_106、_emptySection_1won2_111、loadingWrap、emptySection、visible|
|[/dressup](02-xingye-ui-atlas.html#/dressup)|index-Bz0e9Rd_.js|待核|
|[/dressup/outfit](02-xingye-ui-atlas.html#/dressup/outfit)|index-WqKqoqFG.js|empty_error、uniShowToast、usePageVisible、useStatusBarHeight、TypeError、error、Error|
|[/dressup/breakdown](02-xingye-ui-atlas.html#/dressup/breakdown)|index-C-r_Bv06.js|usePageVisible、visible、Success、_itemCardSelected_1n6s2_31、itemCardSelected、selected、status|
|[/user/backpack](02-xingye-ui-atlas.html#/user/backpack)|index-DH4-ceSd.js|useStatusBarHeight、subscribe_status、block_status、status_code、Error、status_msg、activity_status|
|[/voyage_pass](02-xingye-ui-atlas.html#/voyage_pass)|index-Bz0e9Rd_.js|待核|
|[/voyage_pass/author_manage](02-xingye-ui-atlas.html#/voyage_pass/author_manage)|index-DsktOrsk.js|usePageVisible、visible、planInfoLoading、authorManageInfoLoading、matchLaunchConditionNpcListLoading、launchPlanNpcListLoading、loading|
|[/voyage_pass/author_appeal](02-xingye-ui-atlas.html#/voyage_pass/author_appeal)|index-Cq6PrwXx.js|status_msg、npc_subscription_manage_page_error_revoke_detail_page_top_title、npc_subscription_manage_page_error_revoke_detail_page_title、npc_subscription_manage_page_error_|
|[/voyage_pass/benefit_setting](02-xingye-ui-atlas.html#/voyage_pass/benefit_setting)|index-D4CQZJWY.js|usePageVisible、_disabled_1bj0s_16、disabled、pageVisible、loading、visible、showRight|
|[/voyage_pass/benefit_setting/edit](02-xingye-ui-atlas.html#/voyage_pass/benefit_setting/edit)|index-CxRRtLRM.js|loading、onSuccess、npc_subscription_manage_default_setting_item_page_exit_popup_error_toast_save_success、status_code、npc_subscription_manage_default_setting_item_page_exit|
|[/voyage_pass/npc_manage](02-xingye-ui-atlas.html#/voyage_pass/npc_manage)|index-C5yz5TXN.js|usePageVisible、statusbar_height、pageVisible、loading|
|[/voyage_pass/benefit_desc](02-xingye-ui-atlas.html#/voyage_pass/benefit_desc)|index-BNcZ9Z7A.js|visible|
|[/voyage_pass/plan](02-xingye-ui-atlas.html#/voyage_pass/plan)|index-ftCCBTur.js|leave_retention_has_shown、error、is_success、npc_subscription_manage_page_tab_unconfirmed_card_unopened_success_toast、visible、loading|
|[/voyage_pass/rank](02-xingye-ui-atlas.html#/voyage_pass/rank)|index-Cv8Q8f2B.js|_retryBtn_2fh2r_270、retryBtn、voyage_pass_status、onLoginSuccess、series_epilogue_h5_error_btn_text、visible、showRight|

## 原生入口

|声明|关联布局|
|---|---|
|[com.weaver.app.business.router.impl.RouterTransferActivity](02-xingye-ui-atlas.html#com.weaver.app.business.router.impl.RouterTransferActivity)|未直连，查容器或子页|
|[com.alipay.sdk.app.AlipayResultActivity](02-xingye-ui-atlas.html#com.alipay.sdk.app.AlipayResultActivity)|未直连，查容器或子页|
|[com.weaver.app.ui.LaunchActivity](02-xingye-ui-atlas.html#com.weaver.app.ui.LaunchActivity)|未直连，查容器或子页|
|[com.weaver.app.MainSplashActivity](02-xingye-ui-atlas.html#com.weaver.app.MainSplashActivity)|main_splash_activity|
|[com.sensorsdata.analytics.android.sdk.dialog.SchemeActivity](02-xingye-ui-atlas.html#com.sensorsdata.analytics.android.sdk.dialog.SchemeActivity)|未直连，查容器或子页|
|[com.xingye.service_xingye.push.PushMfrMessageActivity](02-xingye-ui-atlas.html#com.xingye.service_xingye.push.PushMfrMessageActivity)|未直连，查容器或子页|
|[com.tencent.tauth.AuthActivity](02-xingye-ui-atlas.html#com.tencent.tauth.AuthActivity)|未直连，查容器或子页|
|[com.tencent.connect.common.AssistActivity](02-xingye-ui-atlas.html#com.tencent.connect.common.AssistActivity)|未直连，查容器或子页|
|[com.xingye.app.wxapi.WXEntryActivity](02-xingye-ui-atlas.html#com.xingye.app.wxapi.WXEntryActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.txworld.TxWorldGroupMembersActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.txworld.TxWorldGroupMembersActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.txworld.TxWorldGroupChatActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.txworld.TxWorldGroupChatActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.txworld.TxWorldResidentDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.txworld.TxWorldResidentDetailActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.MarkdownActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.MarkdownActivity)|chat_markdown_activity|
|[com.weaver.app.business.chat.impl.ui.chat_v2.settings.FullChatSettingsActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.chat_v2.settings.FullChatSettingsActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.model_switch.guide.ChatModelSwitchGuideActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.model_switch.guide.ChatModelSwitchGuideActivity)|chat_model_switch_guide|
|[com.weaver.app.business.chat.impl.benefit.ChatBenefitDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.benefit.ChatBenefitDetailActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.search.square.ContactSearchActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.search.square.ContactSearchActivity)|contact_search_activity|
|[com.weaver.app.business.chat.impl.ui.search.detail.ContactSearchDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.search.detail.ContactSearchDetailActivity)|contact_search_detail_activity|
|[com.weaver.app.business.chat.impl.chatslot.create.ChatSlotCreateActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.chatslot.create.ChatSlotCreateActivity)|chat_slot_create_activity|
|[com.weaver.app.business.chat.impl.chatslot.detail.ChatSlotDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.chatslot.detail.ChatSlotDetailActivity)|chat_slot_detail_activity|
|[com.weaver.app.business.chat.impl.chatslot.list.ChatSlotListActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.chatslot.list.ChatSlotListActivity)|chat_slot_list_activity|
|[com.weaver.app.business.chat.impl.ui.story.page.novel.ChatNovelDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.story.page.novel.ChatNovelDetailActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.groupchat.page.ChatGroupNpcListActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.groupchat.page.ChatGroupNpcListActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.ChatActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.ChatActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.story.page.ChatStoryActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.story.page.ChatStoryActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.groupchat.page.ChatGroupActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.groupchat.page.ChatGroupActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.detail.follow.NpcFollowActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.detail.follow.NpcFollowActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.multi_select.pick.ChatMultiSelectActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.multi_select.pick.ChatMultiSelectActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.detail.follow.NpcFollowedByUserActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.detail.follow.NpcFollowedByUserActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.story.page.StoryAchievedListActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.story.page.StoryAchievedListActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.voicecall.ui.VoicePhoneCallActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.voicecall.ui.VoicePhoneCallActivity)|chat_voice_phone_call_activity|
|[com.weaver.app.business.chat.impl.ui.contacts.list.ui.ChatContactPopupActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.contacts.list.ui.ChatContactPopupActivity)|chat_contact_popup_activity、chat_contact_popup_item|
|[com.weaver.app.business.chat.impl.ui.groupchat.page.detail.ChatGroupDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.groupchat.page.detail.ChatGroupDetailActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.story.page.detail.ChatStoryDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.story.page.detail.ChatStoryDetailActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.memory.detail.ChatMemoryDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.memory.detail.ChatMemoryDetailActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.pattern.PatternListActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.pattern.PatternListActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.chat_preview.ui.ChatPreviewContainerActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.chat_preview.ui.ChatPreviewContainerActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.background.ChatBackgroundSettingPreviewActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.background.ChatBackgroundSettingPreviewActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.ui.background.ChatBackGroundSettingActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.ui.background.ChatBackGroundSettingActivity)|未直连，查容器或子页|
|[com.weaver.app.business.chat.impl.user_master.UserMasterAvatarManageActivity](02-xingye-ui-atlas.html#com.weaver.app.business.chat.impl.user_master.UserMasterAvatarManageActivity)|未直连，查容器或子页|
|[com.weaver.app.business.web.impl.ui.WebActivity](02-xingye-ui-atlas.html#com.weaver.app.business.web.impl.ui.WebActivity)|未直连，查容器或子页|
|[com.weaver.app.business.web.impl.ui.TencentVerifyActivity](02-xingye-ui-atlas.html#com.weaver.app.business.web.impl.ui.TencentVerifyActivity)|未直连，查容器或子页|
|[com.weaver.app.business.feed.impl.highlight.HighlightFeedActivity](02-xingye-ui-atlas.html#com.weaver.app.business.feed.impl.highlight.HighlightFeedActivity)|feed_highlight_activity|
|[com.weaver.app.business.feed.impl.ui.InnerFeedActivity](02-xingye-ui-atlas.html#com.weaver.app.business.feed.impl.ui.InnerFeedActivity)|未直连，查容器或子页|
|[com.weaver.app.business.feed.impl.ui.InnerFeedV2Activity](02-xingye-ui-atlas.html#com.weaver.app.business.feed.impl.ui.InnerFeedV2Activity)|未直连，查容器或子页|
|[com.facebook.react.devsupport.DevSettingsActivity](02-xingye-ui-atlas.html#com.facebook.react.devsupport.DevSettingsActivity)|未直连，查容器或子页|
|[com.weaver.app.react_weaver.impl.ui.MegaReactActivity](02-xingye-ui-atlas.html#com.weaver.app.react_weaver.impl.ui.MegaReactActivity)|未直连，查容器或子页|
|[com.weaver.app.business.user.impl.ui.blocklist.UserBlocklistActivity](02-xingye-ui-atlas.html#com.weaver.app.business.user.impl.ui.blocklist.UserBlocklistActivity)|未直连，查容器或子页|
|[com.weaver.app.business.user.impl.ui.personal.UserPersonalActivity](02-xingye-ui-atlas.html#com.weaver.app.business.user.impl.ui.personal.UserPersonalActivity)|user_personal_layout、user_tag_flow_layout|
|[com.weaver.app.business.user.impl.ui.personal.UserMyPersonalActivity](02-xingye-ui-atlas.html#com.weaver.app.business.user.impl.ui.personal.UserMyPersonalActivity)|未直连，查容器或子页|
|[com.weaver.app.business.user.impl.ui.notebook.UserNoteBookCenterActivity](02-xingye-ui-atlas.html#com.weaver.app.business.user.impl.ui.notebook.UserNoteBookCenterActivity)|未直连，查容器或子页|
|[com.weaver.app.business.user.impl.ui.notebook.create.UserNoteBookCreateActivity](02-xingye-ui-atlas.html#com.weaver.app.business.user.impl.ui.notebook.create.UserNoteBookCreateActivity)|user_notebook_create_page|
|[com.weaver.app.business.user.impl.ui.subscribe.UserSubscribeListActivity](02-xingye-ui-atlas.html#com.weaver.app.business.user.impl.ui.subscribe.UserSubscribeListActivity)|未直连，查容器或子页|
|[com.weaver.app.business.user.impl.ui.profile.edit.UserProfileModifyActivity](02-xingye-ui-atlas.html#com.weaver.app.business.user.impl.ui.profile.edit.UserProfileModifyActivity)|未直连，查容器或子页|
|[com.weaver.app.business.user.impl.ui.profile.edit.childitem.UserProfileModifyItemActivity](02-xingye-ui-atlas.html#com.weaver.app.business.user.impl.ui.profile.edit.childitem.UserProfileModifyItemActivity)|user_profile_modify_item_activity|
|[com.weaver.app.business.user.impl.ui.profile.edit.school.activity.UserSchoolSearchActivity](02-xingye-ui-atlas.html#com.weaver.app.business.user.impl.ui.profile.edit.school.activity.UserSchoolSearchActivity)|未直连，查容器或子页|
|[com.weaver.app.business.user.impl.ui.BannedActivity](02-xingye-ui-atlas.html#com.weaver.app.business.user.impl.ui.BannedActivity)|user_device_banned_layout|
|[com.weaver.app.business.user.impl.ui.npc.NpcSelectActivity](02-xingye-ui-atlas.html#com.weaver.app.business.user.impl.ui.npc.NpcSelectActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.video.page.VideoCreateHistoryActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.video.page.VideoCreateHistoryActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.moment.NativeMomentActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.moment.NativeMomentActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.moment.NativeMomentImageCreateActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.moment.NativeMomentImageCreateActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.figure.edit.UgcImageCropActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.figure.edit.UgcImageCropActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.template.UgcChatTemplateActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.template.UgcChatTemplateActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.figure.edit.UgcEditAvatarActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.figure.edit.UgcEditAvatarActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.tag.UgcTagPickActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.tag.UgcTagPickActivity)|ugc_tag_pick_activity_lyt|
|[com.weaver.app.business.ugc.impl.ui.authorcard.upload.AuthorCardUploadActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.authorcard.upload.AuthorCardUploadActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.authorcard.figure.AuthorCardFigureActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.authorcard.figure.AuthorCardFigureActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.characters.tag.UgcTagInputActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.characters.tag.UgcTagInputActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.lora.create.prompt.UgcLoraCreatePromptActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.lora.create.prompt.UgcLoraCreatePromptActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.series.UgcSeriesCreateActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.series.UgcSeriesCreateActivity)|ugc_series_create_card_item、ugc_series_create_page|
|[com.weaver.app.business.ugc.impl.ui.groupchat.page.UgcGroupChatCreateActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.groupchat.page.UgcGroupChatCreateActivity)|ugc_group_chat_create_page|
|[com.weaver.app.business.ugc.impl.ui.groupchat.page.UgcAddRelationshipActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.groupchat.page.UgcAddRelationshipActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.draft.UgcDraftBoxActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.draft.UgcDraftBoxActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.translate.UgcTranslateModeEditActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.translate.UgcTranslateModeEditActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.create.entrance.other.UgcCreationNpcSelectActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.create.entrance.other.UgcCreationNpcSelectActivity)|ugc_creation_npc_select_activity|
|[com.weaver.app.business.ugc.impl.ui.pick.UgcPickConsortActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.pick.UgcPickConsortActivity)|ugc_pick_consort_activity|
|[com.weaver.app.business.ugc.impl.ui.voice_synthesis.ui.voice_material.UgcVoiceSynthesisActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.voice_synthesis.ui.voice_material.UgcVoiceSynthesisActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ugcV2.page.UgcFigureContainerActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ugcV2.page.UgcFigureContainerActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ugcV2.page.UgcChatTemplateActivityV2](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ugcV2.page.UgcChatTemplateActivityV2)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ugcV2.page.UgcTagInputActivityV2](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ugcV2.page.UgcTagInputActivityV2)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.share.preview.SharePreviewActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.share.preview.SharePreviewActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.share.preview.PreviewSharePosterActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.share.preview.PreviewSharePosterActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ugc_v3.ui.NativeUgcComposeActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ugc_v3.ui.NativeUgcComposeActivity)|ugc_activity_native_compose|
|[com.weaver.app.business.ugc.impl.ugc_template.ui.TemplateCenterActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ugc_template.ui.TemplateCenterActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ugc_template.ui.TemplateGenerateActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ugc_template.ui.TemplateGenerateActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ugc_template.ui.TemplateDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ugc_template.ui.TemplateDetailActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ugc_v3.ui.bgm.NativeUgcBgmActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ugc_v3.ui.bgm.NativeUgcBgmActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.video.page.UgcCreateVideoActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.video.page.UgcCreateVideoActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.dynamic_card.UgcAuthorCardPlotActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.dynamic_card.UgcAuthorCardPlotActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ugc.impl.ui.video.page.CardLiveVideoHistoryActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ugc.impl.ui.video.page.CardLiveVideoHistoryActivity)|未直连，查容器或子页|
|[com.weaver.app.business.card.impl.ui.gather.CardGatherActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.ui.gather.CardGatherActivity)|card_neo_pool_tab_item|
|[com.weaver.app.business.card.impl.ui.gather.CardCollectionStandaloneActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.ui.gather.CardCollectionStandaloneActivity)|card_collection_standalone_activity|
|[com.weaver.app.business.card.impl.card_theme.ui.CardThemeActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.card_theme.ui.CardThemeActivity)|card_activity_theme|
|[com.weaver.app.business.card.impl.ui.store.CardStoreActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.ui.store.CardStoreActivity)|未直连，查容器或子页|
|[com.weaver.app.business.card.impl.ui.store.open.chat.CardOpenActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.ui.store.open.chat.CardOpenActivity)|card_open_activity|
|[com.weaver.app.business.card.impl.ui.store.open.direct.ui.CardDrawActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.ui.store.open.direct.ui.CardDrawActivity)|未直连，查容器或子页|
|[com.weaver.app.business.card.impl.ui.store.owner.CardOwnerListActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.ui.store.owner.CardOwnerListActivity)|未直连，查容器或子页|
|[com.weaver.app.business.card.impl.ui.notebook.BookSourceSelectActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.ui.notebook.BookSourceSelectActivity)|未直连，查容器或子页|
|[com.weaver.app.business.card.impl.card_detail.ui.CardDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.card_detail.ui.CardDetailActivity)|card_detail_activity|
|[com.weaver.app.business.card.impl.card_detail.ui.CardInfoModifyActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.card_detail.ui.CardInfoModifyActivity)|card_detail_activity_info_modify|
|[com.weaver.app.business.card.impl.card_manage.ui.CardManageActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.card_manage.ui.CardManageActivity)|card_manage_activity|
|[com.weaver.app.business.card.impl.ui.gather.fragment.CardDrawGuideFragment](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.ui.gather.fragment.CardDrawGuideFragment)|card_draw_guide_fragment|
|[com.weaver.app.business.card.impl.card_theme.ui.CardThemeCustomActivity](02-xingye-ui-atlas.html#com.weaver.app.business.card.impl.card_theme.ui.CardThemeCustomActivity)|card_theme_activity_custom|
|[com.weaver.app.business.vip.impl.ui.detail.vip.VipDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.vip.impl.ui.detail.vip.VipDetailActivity)|未直连，查容器或子页|
|[com.weaver.app.business.vip.impl.ui.detail.vip.VipDebugActivity](02-xingye-ui-atlas.html#com.weaver.app.business.vip.impl.ui.detail.vip.VipDebugActivity)|未直连，查容器或子页|
|[com.weaver.app.business.vip.impl.billing.WalletActivity](02-xingye-ui-atlas.html#com.weaver.app.business.vip.impl.billing.WalletActivity)|未直连，查容器或子页|
|[com.weaver.app.business.vip.impl.billing.WithDrawActivity](02-xingye-ui-atlas.html#com.weaver.app.business.vip.impl.billing.WithDrawActivity)|未直连，查容器或子页|
|[com.weaver.app.business.vip.impl.billing.TransactionRecordActivity](02-xingye-ui-atlas.html#com.weaver.app.business.vip.impl.billing.TransactionRecordActivity)|未直连，查容器或子页|
|[com.weaver.app.business.vip.impl.billing.GemInvalidRecordActivity](02-xingye-ui-atlas.html#com.weaver.app.business.vip.impl.billing.GemInvalidRecordActivity)|未直连，查容器或子页|
|[com.weaver.app.business.vip.impl.ui.detail.vip3.VipDetailPrivilegeActivity](02-xingye-ui-atlas.html#com.weaver.app.business.vip.impl.ui.detail.vip3.VipDetailPrivilegeActivity)|未直连，查容器或子页|
|[com.weaver.app.business.vip.impl.ui.detail.vip3.VipDetailActivityV3](02-xingye-ui-atlas.html#com.weaver.app.business.vip.impl.ui.detail.vip3.VipDetailActivityV3)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.post.tag.PostCreateTagGuideActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.post.tag.PostCreateTagGuideActivity)|post_create_tag_guide_activity_lyt|
|[com.weaver.app.business.npc.impl.personality.NpcPersonalityManagementActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.personality.NpcPersonalityManagementActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.personality.consumer.NpcPersonalityConsumerActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.personality.consumer.NpcPersonalityConsumerActivity)|npc_personality_consumer_activity|
|[com.weaver.app.business.npc.impl.moment.NpcDetailMomentPlayerActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.moment.NpcDetailMomentPlayerActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.moment.NpcDetailMomentInfoActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.moment.NpcDetailMomentInfoActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.search.ui.SearchActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.search.ui.SearchActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.comment.ui.NpcCommentActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.comment.ui.NpcCommentActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.post.create.PostCreateActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.post.create.PostCreateActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.post.create.npc.PostRelateNpcActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.post.create.npc.PostRelateNpcActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.post.detail.PostDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.post.detail.PostDetailActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.memories.ui.NpcMemoriesEventBookActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.memories.ui.NpcMemoriesEventBookActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.memories.ui.NpcMemoriesEventBondsActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.memories.ui.NpcMemoriesEventBondsActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.memories.style.detail.StyleTemplateDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.memories.style.detail.StyleTemplateDetailActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.memories.style.create.StyleTemplateCreateActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.memories.style.create.StyleTemplateCreateActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.memories.style.modify.NpcMemoStyleModActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.memories.style.modify.NpcMemoStyleModActivity)|common_operation_view、npc_memories_style_modify_activity|
|[com.weaver.app.business.npc.impl.memories.style.template.NpcMemoStyleTemplateActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.memories.style.template.NpcMemoStyleTemplateActivity)|common_operation_view、common_tab_bar_page_layout|
|[com.weaver.app.business.npc.impl.bond.ui.NpcBondCardSelectActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.bond.ui.NpcBondCardSelectActivity)|npc_bond_activity_card_select|
|[com.weaver.app.business.npc.impl.detail.NpcDetailPageActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.detail.NpcDetailPageActivity)|npc_detail_bubble_tab_view、npc_detail_entrance、npc_detail_page_activity、npc_title_count_text_view|
|[com.weaver.app.business.npc.impl.detail.secondpage.NpcDetailAvatarSelectFragment](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.detail.secondpage.NpcDetailAvatarSelectFragment)|npc_detail_avatar_select_fragment|
|[com.weaver.app.business.npc.impl.memories.ui.NpcMemoriesContainerActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.memories.ui.NpcMemoriesContainerActivity)|npc_memories_container_activity|
|[com.weaver.app.business.npc.impl.follow.NpcFollowedByUserActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.follow.NpcFollowedByUserActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.post.publish.UserPostActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.post.publish.UserPostActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.fm.ui.player.FMPlayerActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.fm.ui.player.FMPlayerActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.fm.ui.fav.UserFavFMActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.fm.ui.fav.UserFavFMActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.fm.ui.feed.FMFeedActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.fm.ui.feed.FMFeedActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.voyage.producer_active.ui.VoyageActiveActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.voyage.producer_active.ui.VoyageActiveActivity)|未直连，查容器或子页|
|[com.weaver.app.business.npc.impl.voyage.detail.ui.VoyageDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.npc.impl.voyage.detail.ui.VoyageDetailActivity)|npc_voyage_detail_activity、npc_voyage_detail_tab_item|
|[com.weaver.app.business.setting.impl.ui.teenager.persona.PersonaVerificationActivity](02-xingye-ui-atlas.html#com.weaver.app.business.setting.impl.ui.teenager.persona.PersonaVerificationActivity)|未直连，查容器或子页|
|[com.weaver.app.business.setting.impl.ui.SettingActivity](02-xingye-ui-atlas.html#com.weaver.app.business.setting.impl.ui.SettingActivity)|未直连，查容器或子页|
|[com.weaver.app.business.setting.impl.ui.permission.SystemPermissionActivity](02-xingye-ui-atlas.html#com.weaver.app.business.setting.impl.ui.permission.SystemPermissionActivity)|未直连，查容器或子页|
|[com.weaver.app.business.setting.impl.ui.guardian.GuardianControlActivity](02-xingye-ui-atlas.html#com.weaver.app.business.setting.impl.ui.guardian.GuardianControlActivity)|未直连，查容器或子页|
|[com.weaver.app.business.setting.impl.ui.teenager.open.TeenagerOpenActivity](02-xingye-ui-atlas.html#com.weaver.app.business.setting.impl.ui.teenager.open.TeenagerOpenActivity)|未直连，查容器或子页|
|[com.weaver.app.business.setting.impl.ui.teenager.close.TeenagerCloseActivity](02-xingye-ui-atlas.html#com.weaver.app.business.setting.impl.ui.teenager.close.TeenagerCloseActivity)|未直连，查容器或子页|
|[com.weaver.app.business.setting.impl.ui.teenager.pwd.TeenagerFindPwdActivity](02-xingye-ui-atlas.html#com.weaver.app.business.setting.impl.ui.teenager.pwd.TeenagerFindPwdActivity)|未直连，查容器或子页|
|[com.weaver.app.business.setting.impl.ui.teenager.RealNameAuthenticationActivity](02-xingye-ui-atlas.html#com.weaver.app.business.setting.impl.ui.teenager.RealNameAuthenticationActivity)|未直连，查容器或子页|
|[com.weaver.app.business.setting.impl.ui.creator.UserCreatorActivity](02-xingye-ui-atlas.html#com.weaver.app.business.setting.impl.ui.creator.UserCreatorActivity)|未直连，查容器或子页|
|[com.weaver.app.business.setting.impl.ui.personality.UserCreatorPersonalityActivity](02-xingye-ui-atlas.html#com.weaver.app.business.setting.impl.ui.personality.UserCreatorPersonalityActivity)|未直连，查容器或子页|
|[com.weaver.app.business.ad.impl.debug.AdDebugPanelActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ad.impl.debug.AdDebugPanelActivity)|ad_activity_debug_panel|
|[com.weaver.app.business.ad.impl.debug.AdDebugComposeActivity](02-xingye-ui-atlas.html#com.weaver.app.business.ad.impl.debug.AdDebugComposeActivity)|ad_debug_compose、ad_debug_compose_item|
|[com.weaver.app.business.level.impl.detail.ui.LevelDetailActivity](02-xingye-ui-atlas.html#com.weaver.app.business.level.impl.detail.ui.LevelDetailActivity)|level_detail_activity|
|[com.weaver.app.business.market.impl.page.MarketCenterActivity](02-xingye-ui-atlas.html#com.weaver.app.business.market.impl.page.MarketCenterActivity)|未直连，查容器或子页|
|[com.xingye.app.wxapi.WXPayEntryActivity](02-xingye-ui-atlas.html#com.xingye.app.wxapi.WXPayEntryActivity)|未直连，查容器或子页|
|[com.weaver.app.business.login.impl.ui.TelephoneLoginActivity](02-xingye-ui-atlas.html#com.weaver.app.business.login.impl.ui.TelephoneLoginActivity)|未直连，查容器或子页|
|[com.weaver.app.business.login.impl.ui.NoPhoneNumFacadeActivity](02-xingye-ui-atlas.html#com.weaver.app.business.login.impl.ui.NoPhoneNumFacadeActivity)|login_no_phone_num_facade|
|[com.weaver.app.business.login.impl.ui.UnregisterConfirmActivity](02-xingye-ui-atlas.html#com.weaver.app.business.login.impl.ui.UnregisterConfirmActivity)|未直连，查容器或子页|
|[com.weaver.app.business.login.impl.ui.UnregisterGiveUpActivity](02-xingye-ui-atlas.html#com.weaver.app.business.login.impl.ui.UnregisterGiveUpActivity)|未直连，查容器或子页|
|[com.weaver.app.business.slidebar.impl.slidebar.ui.ChatPromptContainerActivity](02-xingye-ui-atlas.html#com.weaver.app.business.slidebar.impl.slidebar.ui.ChatPromptContainerActivity)|未直连，查容器或子页|
|[com.weaver.app.business.slidebar.impl.slidebar.ui.ChatPromptComposeActivity](02-xingye-ui-atlas.html#com.weaver.app.business.slidebar.impl.slidebar.ui.ChatPromptComposeActivity)|未直连，查容器或子页|
|[com.weaver.app.business.slidebar.impl.master.ui.UserRoleSettingActivity](02-xingye-ui-atlas.html#com.weaver.app.business.slidebar.impl.master.ui.UserRoleSettingActivity)|未直连，查容器或子页|
|[com.weaver.app.business.notice.impl.ui.comment.NoticeCommentActivity](02-xingye-ui-atlas.html#com.weaver.app.business.notice.impl.ui.comment.NoticeCommentActivity)|未直连，查容器或子页|
|[com.weaver.app.business.notice.impl.ui.creator.NoticeLinkAndFollowNoticeActivity](02-xingye-ui-atlas.html#com.weaver.app.business.notice.impl.ui.creator.NoticeLinkAndFollowNoticeActivity)|未直连，查容器或子页|
|[com.weaver.app.business.notice.impl.ui.NoticeActivity](02-xingye-ui-atlas.html#com.weaver.app.business.notice.impl.ui.NoticeActivity)|未直连，查容器或子页|
|[com.weaver.app.business.notice.impl.ui.follow.NoticeFollowActivity](02-xingye-ui-atlas.html#com.weaver.app.business.notice.impl.ui.follow.NoticeFollowActivity)|未直连，查容器或子页|
|[com.weaver.app.business.notice.impl.ui.like.NoticeLikeActivity](02-xingye-ui-atlas.html#com.weaver.app.business.notice.impl.ui.like.NoticeLikeActivity)|未直连，查容器或子页|
|[com.weaver.app.business.notice.impl.ui.transaction.NoticeTransactionActivity](02-xingye-ui-atlas.html#com.weaver.app.business.notice.impl.ui.transaction.NoticeTransactionActivity)|未直连，查容器或子页|
|[com.weaver.app.business.notice.impl.ui.subscribe.NoticeSubScribeActivity](02-xingye-ui-atlas.html#com.weaver.app.business.notice.impl.ui.subscribe.NoticeSubScribeActivity)|未直连，查容器或子页|
|[com.weaver.app.util.ui.input.CommonInputActivity](02-xingye-ui-atlas.html#com.weaver.app.util.ui.input.CommonInputActivity)|未直连，查容器或子页|
|[com.esafirm.imagepicker.features.ImagePickerActivity](02-xingye-ui-atlas.html#com.esafirm.imagepicker.features.ImagePickerActivity)|未直连，查容器或子页|
|[com.weaver.app.util.block.RegionBlockActivity](02-xingye-ui-atlas.html#com.weaver.app.util.block.RegionBlockActivity)|common_block_activity|
|[com.weaver.app.util.download.ui.InstallApkActivity](02-xingye-ui-atlas.html#com.weaver.app.util.download.ui.InstallApkActivity)|未直连，查容器或子页|
|[com.weaver.app.util.ui.preview.PreviewVideoActivity](02-xingye-ui-atlas.html#com.weaver.app.util.ui.preview.PreviewVideoActivity)|未直连，查容器或子页|
|[com.weaver.app.util.privacy.PrivacySettingHintActivity](02-xingye-ui-atlas.html#com.weaver.app.util.privacy.PrivacySettingHintActivity)|common_privacy_hint_activity_layout|
|[com.minimax.mmsocial.core.share.ui.ShareProxyActivity](02-xingye-ui-atlas.html#com.minimax.mmsocial.core.share.ui.ShareProxyActivity)|未直连，查容器或子页|
|[net.mikaelzero.mojito.ui.ImageMojitoActivity](02-xingye-ui-atlas.html#net.mikaelzero.mojito.ui.ImageMojitoActivity)|未直连，查容器或子页|
|[com.google.android.tv.ads.controls.FallbackImageActivity](02-xingye-ui-atlas.html#com.google.android.tv.ads.controls.FallbackImageActivity)|未直连，查容器或子页|
|[com.google.android.gms.common.api.GoogleApiActivity](02-xingye-ui-atlas.html#com.google.android.gms.common.api.GoogleApiActivity)|未直连，查容器或子页|
|[com.sina.weibo.sdk.web.WebActivity](02-xingye-ui-atlas.html#com.sina.weibo.sdk.web.WebActivity)|未直连，查容器或子页|
|[com.sina.weibo.sdk.share.ShareTransActivity](02-xingye-ui-atlas.html#com.sina.weibo.sdk.share.ShareTransActivity)|未直连，查容器或子页|
|[com.anythink.core.activity.AnyThinkGdprAuthActivity](02-xingye-ui-atlas.html#com.anythink.core.activity.AnyThinkGdprAuthActivity)|未直连，查容器或子页|
|[com.anythink.core.common.inner.ui.ATLandscapeActivity](02-xingye-ui-atlas.html#com.anythink.core.common.inner.ui.ATLandscapeActivity)|未直连，查容器或子页|
|[com.anythink.core.common.inner.ui.ATPortraitActivity](02-xingye-ui-atlas.html#com.anythink.core.common.inner.ui.ATPortraitActivity)|未直连，查容器或子页|
|[com.anythink.core.common.inner.ui.ATLandscapeTranslucentActivity](02-xingye-ui-atlas.html#com.anythink.core.common.inner.ui.ATLandscapeTranslucentActivity)|未直连，查容器或子页|
|[com.anythink.core.common.inner.ui.ATPortraitTranslucentActivity](02-xingye-ui-atlas.html#com.anythink.core.common.inner.ui.ATPortraitTranslucentActivity)|未直连，查容器或子页|
|[com.anythink.core.common.inner.ui.activity.ATMixSplashActivity](02-xingye-ui-atlas.html#com.anythink.core.common.inner.ui.activity.ATMixSplashActivity)|未直连，查容器或子页|
|[com.anythink.core.basead.ui.web.WebLandPageActivity](02-xingye-ui-atlas.html#com.anythink.core.basead.ui.web.WebLandPageActivity)|未直连，查容器或子页|
|[com.ss.android.downloadlib.activity.TTDelegateActivity](02-xingye-ui-atlas.html#com.ss.android.downloadlib.activity.TTDelegateActivity)|未直连，查容器或子页|
|[com.byazt.ox.JumpKllkActivity](02-xingye-ui-atlas.html#com.byazt.ox.JumpKllkActivity)|未直连，查容器或子页|
|[com.ss.android.socialbase.appdownloader.view.DownloadHandleNotificationActivity](02-xingye-ui-atlas.html#com.ss.android.socialbase.appdownloader.view.DownloadHandleNotificationActivity)|未直连，查容器或子页|
|[com.ss.android.socialbase.appdownloader.view.DownloadTaskDeleteActivity](02-xingye-ui-atlas.html#com.ss.android.socialbase.appdownloader.view.DownloadTaskDeleteActivity)|未直连，查容器或子页|
|[com.byazt.v.JumpUnknownSourceActivity](02-xingye-ui-atlas.html#com.byazt.v.JumpUnknownSourceActivity)|未直连，查容器或子页|
|[com.bytedance.sdk.openadsdk.core.activity.base.TTNativePageActivity](02-xingye-ui-atlas.html#com.bytedance.sdk.openadsdk.core.activity.base.TTNativePageActivity)|未直连，查容器或子页|
|[com.bytedance.sdk.openadsdk.core.activity.base.TTWebPageActivity](02-xingye-ui-atlas.html#com.bytedance.sdk.openadsdk.core.activity.base.TTWebPageActivity)|未直连，查容器或子页|
|[com.bytedance.sdk.openadsdk.core.activity.base.TTSevenScreenWebPageActivity](02-xingye-ui-atlas.html#com.bytedance.sdk.openadsdk.core.activity.base.TTSevenScreenWebPageActivity)|未直连，查容器或子页|
|[com.bytedance.sdk.openadsdk.core.activity.base.TTVideoWebPageActivity](02-xingye-ui-atlas.html#com.bytedance.sdk.openadsdk.core.activity.base.TTVideoWebPageActivity)|未直连，查容器或子页|
|[com.bytedance.sdk.openadsdk.core.activity.base.TTVideoScrollWebPageActivity](02-xingye-ui-atlas.html#com.bytedance.sdk.openadsdk.core.activity.base.TTVideoScrollWebPageActivity)|未直连，查容器或子页|
|[com.bytedance.sdk.openadsdk.core.activity.base.TTDelegateActivity](02-xingye-ui-atlas.html#com.bytedance.sdk.openadsdk.core.activity.base.TTDelegateActivity)|未直连，查容器或子页|
|[com.bytedance.sdk.openadsdk.core.component.reward.activity.TTRewardVideoActivity](02-xingye-ui-atlas.html#com.bytedance.sdk.openadsdk.core.component.reward.activity.TTRewardVideoActivity)|未直连，查容器或子页|
|[com.bytedance.sdk.openadsdk.core.component.reward.activity.TTFullScreenVideoActivity](02-xingye-ui-atlas.html#com.bytedance.sdk.openadsdk.core.component.reward.activity.TTFullScreenVideoActivity)|未直连，查容器或子页|
|[com.bytedance.sdk.openadsdk.core.component.reward.activity.TTRewardVideoLandscapeActivity](02-xingye-ui-atlas.html#com.bytedance.sdk.openadsdk.core.component.reward.activity.TTRewardVideoLandscapeActivity)|未直连，查容器或子页|
|[com.bytedance.sdk.openadsdk.core.component.reward.activity.TTFullScreenVideoLandscapeActivity](02-xingye-ui-atlas.html#com.bytedance.sdk.openadsdk.core.component.reward.activity.TTFullScreenVideoLandscapeActivity)|未直连，查容器或子页|
|[com.byazt.rp.Stub_Standard_Activity](02-xingye-ui-atlas.html#com.byazt.rp.Stub_Standard_Activity)|未直连，查容器或子页|
|[com.byazt.rp.Stub_Standard_Portrait_Activity](02-xingye-ui-atlas.html#com.byazt.rp.Stub_Standard_Portrait_Activity)|未直连，查容器或子页|
|[com.byazt.rp.Stub_Standard_Activity_T](02-xingye-ui-atlas.html#com.byazt.rp.Stub_Standard_Activity_T)|未直连，查容器或子页|
|[com.byazt.rp.Stub_Standard_Landscape_Activity](02-xingye-ui-atlas.html#com.byazt.rp.Stub_Standard_Landscape_Activity)|未直连，查容器或子页|
|[com.byazt.rp.Stub_Activity](02-xingye-ui-atlas.html#com.byazt.rp.Stub_Activity)|未直连，查容器或子页|
|[com.byazt.rp.Stub_SingleTask_Activity_T](02-xingye-ui-atlas.html#com.byazt.rp.Stub_SingleTask_Activity_T)|未直连，查容器或子页|
|[com.byazt.rp.Stub_SingleTask_Activity](02-xingye-ui-atlas.html#com.byazt.rp.Stub_SingleTask_Activity)|未直连，查容器或子页|
|[com.byazt.cw.ApiDownloadHandleNotificationActivity](02-xingye-ui-atlas.html#com.byazt.cw.ApiDownloadHandleNotificationActivity)|未直连，查容器或子页|
|[com.bytedance.android.openliveplugin.stub.activity.DouyinAuthorizeActivityProxy](02-xingye-ui-atlas.html#com.bytedance.android.openliveplugin.stub.activity.DouyinAuthorizeActivityProxy)|未直连，查容器或子页|
|[com.bytedance.android.openliveplugin.stub.activity.DouyinAuthorizeActivityLiveProcessProxy](02-xingye-ui-atlas.html#com.bytedance.android.openliveplugin.stub.activity.DouyinAuthorizeActivityLiveProcessProxy)|未直连，查容器或子页|
|[com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait](02-xingye-ui-atlas.html#com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait)|未直连，查容器或子页|
|[com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait2](02-xingye-ui-atlas.html#com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait2)|未直连，查容器或子页|
|[com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait3](02-xingye-ui-atlas.html#com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait3)|未直连，查容器或子页|
|[com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait4](02-xingye-ui-atlas.html#com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait4)|未直连，查容器或子页|
|[com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait5](02-xingye-ui-atlas.html#com.bytedance.android.openliveplugin.stub.activity.StubActivity$Activity_Portrait5)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_singleTask4](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_singleTask4)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_singleTop3](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_singleTop3)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_singleTop2](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_singleTop2)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_singleTop5](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_singleTop5)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_singleTop4](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_singleTop4)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_standard](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_standard)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_singleTop1](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_singleTop1)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_singleTask1](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_singleTask1)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_singleTop6](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_singleTop6)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_singleTask2](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_singleTask2)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_singleTask3](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_singleTask3)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_singleTask1](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_singleTask1)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_singleTask2](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_singleTask2)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_singleTask3](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_singleTask3)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_singleTask4](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_singleTask4)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_standard](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_standard)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_singleTop1](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_singleTop1)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_singleTop2](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_singleTop2)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_singleInstance1](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_singleInstance1)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_singleTop5](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_singleTop5)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_singleTop6](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_singleTop6)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_singleTop3](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_singleTop3)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_main_singleTop4](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_main_singleTop4)|未直连，查容器或子页|
|[com.byted.live.lite.Activity_bytelive_singleInstance1](02-xingye-ui-atlas.html#com.byted.live.lite.Activity_bytelive_singleInstance1)|未直连，查容器或子页|
|[com.bytedance.msdk.api.activity.TTDelegateActivity](02-xingye-ui-atlas.html#com.bytedance.msdk.api.activity.TTDelegateActivity)|未直连，查容器或子页|
|[com.bytedance.msdk.api.activity.TTTransparentActivity](02-xingye-ui-atlas.html#com.bytedance.msdk.api.activity.TTTransparentActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.AdWebViewActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.AdWebViewActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.KsFullScreenVideoActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.KsFullScreenVideoActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.KsFullScreenLandScapeVideoActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.KsFullScreenLandScapeVideoActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.KsRewardVideoActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.KsRewardVideoActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.KSRewardLandScapeVideoActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.KSRewardLandScapeVideoActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.FeedDownloadActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.FeedDownloadActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$KsTrendsActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$KsTrendsActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$ProfileHomeActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$ProfileHomeActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$ProfileVideoDetailActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$ProfileVideoDetailActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$TubeProfileActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$TubeProfileActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$ChannelDetailActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$ChannelDetailActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$TubeDetailActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$TubeDetailActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$EpisodeDetailActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$EpisodeDetailActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$RequestInstallPermissionActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$RequestInstallPermissionActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity1](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity1)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$GoodsPlayBackActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$GoodsPlayBackActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity2](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity2)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity3](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity3)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity4](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity4)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity5](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity5)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity6](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity6)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity7](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity7)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity8](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity8)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity9](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity9)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity10](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity10)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity11](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity11)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity12](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity12)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity13](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity13)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity14](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity14)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity15](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity15)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity16](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity16)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity17](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity17)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity18](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivity18)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleTop1](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleTop1)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleTop2](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleTop2)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleTop3](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleTop3)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleInstance1](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleInstance1)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleInstance2](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleInstance2)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleInstance3](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$FragmentActivitySingleInstance3)|未直连，查容器或子页|
|[com.kwad.auth.login.KwadRouteHandlerActivity](02-xingye-ui-atlas.html#com.kwad.auth.login.KwadRouteHandlerActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$DeveloperConfigActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$DeveloperConfigActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTop1](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTop1)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTop2](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTop2)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTask1](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTask1)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTask2](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleTask2)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleInstance1](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleInstance1)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleInstance2](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.BaseFragmentActivity$LandscapeFragmentActivitySingleInstance2)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.WebPageActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.WebPageActivity)|未直连，查容器或子页|
|[com.kwad.sdk.api.proxy.app.PayResultActivity](02-xingye-ui-atlas.html#com.kwad.sdk.api.proxy.app.PayResultActivity)|未直连，查容器或子页|
|[com.smartdigimkt.china.activity.TransparentActivity](02-xingye-ui-atlas.html#com.smartdigimkt.china.activity.TransparentActivity)|未直连，查容器或子页|
|[com.smartdigimkt.dlopt.activity.ApkConfirmDialogActivity](02-xingye-ui-atlas.html#com.smartdigimkt.dlopt.activity.ApkConfirmDialogActivity)|未直连，查容器或子页|
|[com.smartdigimkt.sdk.basead.ui.ATLandscapeActivity](02-xingye-ui-atlas.html#com.smartdigimkt.sdk.basead.ui.ATLandscapeActivity)|未直连，查容器或子页|
|[com.smartdigimkt.sdk.basead.ui.ATPortraitActivity](02-xingye-ui-atlas.html#com.smartdigimkt.sdk.basead.ui.ATPortraitActivity)|未直连，查容器或子页|
|[com.smartdigimkt.sdk.basead.ui.ATLandscapeTranslucentActivity](02-xingye-ui-atlas.html#com.smartdigimkt.sdk.basead.ui.ATLandscapeTranslucentActivity)|未直连，查容器或子页|
|[com.smartdigimkt.sdk.basead.ui.ATPortraitTranslucentActivity](02-xingye-ui-atlas.html#com.smartdigimkt.sdk.basead.ui.ATPortraitTranslucentActivity)|未直连，查容器或子页|
|[com.smartdigimkt.sdk.basead.ui.web.WebLandPageActivity](02-xingye-ui-atlas.html#com.smartdigimkt.sdk.basead.ui.web.WebLandPageActivity)|未直连，查容器或子页|
|[com.smartdigimkt.sdk.basead.ui.RewardExitConfirmDialogActivity](02-xingye-ui-atlas.html#com.smartdigimkt.sdk.basead.ui.RewardExitConfirmDialogActivity)|未直连，查容器或子页|
|[com.baidu.mobads.sdk.api.AppActivity](02-xingye-ui-atlas.html#com.baidu.mobads.sdk.api.AppActivity)|未直连，查容器或子页|
|[com.baidu.oauth.sdkbqt.view.WebViewActivity](02-xingye-ui-atlas.html#com.baidu.oauth.sdkbqt.view.WebViewActivity)|未直连，查容器或子页|
|[com.baidu.mobads.sdk.api.MobRewardVideoActivity](02-xingye-ui-atlas.html#com.baidu.mobads.sdk.api.MobRewardVideoActivity)|未直连，查容器或子页|
|[com.baidu.mobads.sdk.api.BdShellActivity](02-xingye-ui-atlas.html#com.baidu.mobads.sdk.api.BdShellActivity)|未直连，查容器或子页|
|[com.qq.e.ads.ADActivity](02-xingye-ui-atlas.html#com.qq.e.ads.ADActivity)|未直连，查容器或子页|
|[com.qq.e.ads.PortraitADActivity](02-xingye-ui-atlas.html#com.qq.e.ads.PortraitADActivity)|未直连，查容器或子页|
|[com.qq.e.ads.LandscapeADActivity](02-xingye-ui-atlas.html#com.qq.e.ads.LandscapeADActivity)|未直连，查容器或子页|
|[com.qq.e.ads.RewardvideoPortraitADActivity](02-xingye-ui-atlas.html#com.qq.e.ads.RewardvideoPortraitADActivity)|未直连，查容器或子页|
|[com.qq.e.ads.RewardvideoLandscapeADActivity](02-xingye-ui-atlas.html#com.qq.e.ads.RewardvideoLandscapeADActivity)|未直连，查容器或子页|
|[com.qq.e.ads.DialogActivity](02-xingye-ui-atlas.html#com.qq.e.ads.DialogActivity)|未直连，查容器或子页|
|[com.umeng.message.component.UmengNotificationClickActivity](02-xingye-ui-atlas.html#com.umeng.message.component.UmengNotificationClickActivity)|未直连，查容器或子页|
|[com.xiaomi.mipush.sdk.NotificationClickedActivity](02-xingye-ui-atlas.html#com.xiaomi.mipush.sdk.NotificationClickedActivity)|未直连，查容器或子页|
|[com.huawei.hms.support.api.push.TransActivity](02-xingye-ui-atlas.html#com.huawei.hms.support.api.push.TransActivity)|未直连，查容器或子页|
|[com.igexin.sdk.GetuiActivity](02-xingye-ui-atlas.html#com.igexin.sdk.GetuiActivity)|未直连，查容器或子页|
|[com.igexin.sdk.PopupActivity](02-xingye-ui-atlas.html#com.igexin.sdk.PopupActivity)|未直连，查容器或子页|
|[com.alipay.sdk.app.H5PayActivity](02-xingye-ui-atlas.html#com.alipay.sdk.app.H5PayActivity)|未直连，查容器或子页|
|[com.alipay.sdk.app.H5AuthActivity](02-xingye-ui-atlas.html#com.alipay.sdk.app.H5AuthActivity)|未直连，查容器或子页|
|[com.alipay.sdk.app.PayResultActivity](02-xingye-ui-atlas.html#com.alipay.sdk.app.PayResultActivity)|未直连，查容器或子页|
|[com.alipay.sdk.app.H5OpenAuthActivity](02-xingye-ui-atlas.html#com.alipay.sdk.app.H5OpenAuthActivity)|未直连，查容器或子页|
|[com.alipay.sdk.app.APayEntranceActivity](02-xingye-ui-atlas.html#com.alipay.sdk.app.APayEntranceActivity)|未直连，查容器或子页|
|[com.mobile.auth.gatewayauth.LoginAuthActivity](02-xingye-ui-atlas.html#com.mobile.auth.gatewayauth.LoginAuthActivity)|未直连，查容器或子页|
|[com.mobile.auth.gatewayauth.PrivacyDialogActivity](02-xingye-ui-atlas.html#com.mobile.auth.gatewayauth.PrivacyDialogActivity)|未直连，查容器或子页|
|[com.mobile.auth.gatewayauth.activity.AuthWebVeiwActivity](02-xingye-ui-atlas.html#com.mobile.auth.gatewayauth.activity.AuthWebVeiwActivity)|未直连，查容器或子页|
|[com.xingin.xhssharesdk.core.XhsShareActivity](02-xingye-ui-atlas.html#com.xingin.xhssharesdk.core.XhsShareActivity)|未直连，查容器或子页|
|[com.huawei.hms.activity.BridgeActivity](02-xingye-ui-atlas.html#com.huawei.hms.activity.BridgeActivity)|未直连，查容器或子页|
|[com.huawei.hms.activity.EnableServiceActivity](02-xingye-ui-atlas.html#com.huawei.hms.activity.EnableServiceActivity)|未直连，查容器或子页|

## 原生布局

逐行点名称可进入对应结构。首层按声明序列列出前六项；隐藏列只列显式设置的节点。完整层级与条件表达式在图册内。

### abc

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[abc_action_bar_title_item](02-xingye-ui-atlas.html#abc_action_bar_title_item)|LinearLayout  → action_bar_title、action_bar_subtitle|action_bar_subtitle / —|0|
|[abc_action_bar_up_container](02-xingye-ui-atlas.html#abc_action_bar_up_container)|LinearLayout |— / —|0|
|[abc_action_menu_item_layout](02-xingye-ui-atlas.html#abc_action_menu_item_layout)|ActionMenuItemView |— / —|0|
|[abc_action_menu_layout](02-xingye-ui-atlas.html#abc_action_menu_layout)|ActionMenuView |— / —|0|
|[abc_action_mode_bar](02-xingye-ui-atlas.html#abc_action_mode_bar)|ActionBarContextView |ActionBarContextView / —|0|
|[abc_action_mode_close_item_material](02-xingye-ui-atlas.html#abc_action_mode_close_item_material)|ImageView |— / —|0|
|[abc_activity_chooser_view](02-xingye-ui-atlas.html#abc_activity_chooser_view)|view  → expand_activities_button、default_activity_button|— / —|0|
|[abc_activity_chooser_view_list_item](02-xingye-ui-atlas.html#abc_activity_chooser_view_list_item)|LinearLayout  → LinearLayout|— / —|0|
|[abc_alert_dialog_button_bar_material](02-xingye-ui-atlas.html#abc_alert_dialog_button_bar_material)|ScrollView  → ButtonBarLayout|— / spacer|0|
|[abc_alert_dialog_material](02-xingye-ui-atlas.html#abc_alert_dialog_material)|AlertDialogLayout  → abc_alert_dialog_title_material、contentPanel、customPanel、abc_alert_dialog_button_bar_material|scrollIndicatorUp、textSpacerNoTitle、textSpacerNoButtons、scrollIndicatorDown / —|0|
|[abc_alert_dialog_title_material](02-xingye-ui-atlas.html#abc_alert_dialog_title_material)|LinearLayout  → title_template、titleDividerNoCustom|titleDividerNoCustom / —|0|
|[abc_cascading_menu_item_layout](02-xingye-ui-atlas.html#abc_cascading_menu_item_layout)|ListMenuItemView  → group_divider、content|submenuarrow / —|0|
|[abc_dialog_title_material](02-xingye-ui-atlas.html#abc_dialog_title_material)|FitWindowsLinearLayout  → title、abc_screen_content_include|— / —|0|
|[abc_expanded_menu_layout](02-xingye-ui-atlas.html#abc_expanded_menu_layout)|ExpandedMenuView |— / —|0|
|[abc_list_menu_item_checkbox](02-xingye-ui-atlas.html#abc_list_menu_item_checkbox)|CheckBox |— / —|0|
|[abc_list_menu_item_icon](02-xingye-ui-atlas.html#abc_list_menu_item_icon)|ImageView |— / —|0|
|[abc_list_menu_item_layout](02-xingye-ui-atlas.html#abc_list_menu_item_layout)|ListMenuItemView  → RelativeLayout|— / —|0|
|[abc_list_menu_item_radio](02-xingye-ui-atlas.html#abc_list_menu_item_radio)|RadioButton |— / —|0|
|[abc_popup_menu_header_item_layout](02-xingye-ui-atlas.html#abc_popup_menu_header_item_layout)|FrameLayout  → title|— / —|0|
|[abc_popup_menu_item_layout](02-xingye-ui-atlas.html#abc_popup_menu_item_layout)|ListMenuItemView  → group_divider、content|submenuarrow / —|0|
|[abc_screen_content_include](02-xingye-ui-atlas.html#abc_screen_content_include)|merge  → action_bar_activity_content|— / —|0|
|[abc_screen_simple](02-xingye-ui-atlas.html#abc_screen_simple)|FitWindowsLinearLayout  → action_mode_bar_stub、abc_screen_content_include|— / —|0|
|[abc_screen_simple_overlay_action_mode](02-xingye-ui-atlas.html#abc_screen_simple_overlay_action_mode)|FitWindowsFrameLayout  → abc_screen_content_include、action_mode_bar_stub|— / —|0|
|[abc_screen_toolbar](02-xingye-ui-atlas.html#abc_screen_toolbar)|ActionBarOverlayLayout  → abc_screen_content_include、action_bar_container|action_context_bar / —|0|
|[abc_search_dropdown_item_icons_2line](02-xingye-ui-atlas.html#abc_search_dropdown_item_icons_2line)|RelativeLayout  → icon1、edit_query、icon2、text2、text1|edit_query、icon2、text2 / icon1|0|
|[abc_search_view](02-xingye-ui-atlas.html#abc_search_view)|LinearLayout  → search_badge、search_button、search_edit_frame|search_badge、search_mag_icon、search_go_btn、search_voice_btn / —|0|
|[abc_select_dialog_material](02-xingye-ui-atlas.html#abc_select_dialog_material)|view |— / —|0|
|[abc_tooltip](02-xingye-ui-atlas.html#abc_tooltip)|LinearLayout  → message|— / —|0|

### activity

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[activity_endisable_service](02-xingye-ui-atlas.html#activity_endisable_service)|RelativeLayout  → enable_service_text|— / —|0|
|[activity_image](02-xingye-ui-atlas.html#activity_image)|FrameLayout  → viewPager、indicatorLayout、userCustomLayout|— / —|0|
|[activity_notice_comment](02-xingye-ui-atlas.html#activity_notice_comment)|ConstraintLayout |— / —|0|
|[activity_temp](02-xingye-ui-atlas.html#activity_temp)|LinearLayout |— / —|0|
|[activity_xhs_share](02-xingye-ui-atlas.html#activity_xhs_share)|FrameLayout |— / —|0|

### ad

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[ad_activity_debug_panel](02-xingye-ui-atlas.html#ad_activity_debug_panel)|LinearLayout  → ConstraintLayout|— / —|0|
|[ad_anchor_layout](02-xingye-ui-atlas.html#ad_anchor_layout)|LinearLayout  → tagIconIv、adTv、adTagTv|— / —|2|
|[ad_app_download_info_layout](02-xingye-ui-atlas.html#ad_app_download_info_layout)|ConstraintLayout  → iconIv、closeIv、title、subTitle、versionCode、appSize|— / —|2|
|[ad_at_search_app_large](02-xingye-ui-atlas.html#ad_at_search_app_large)|ATNativeAdView  → real_container|— / —|14|
|[ad_at_search_app_small](02-xingye-ui-atlas.html#ad_at_search_app_small)|ATNativeAdView  → real_container|— / —|14|
|[ad_atnative_app_large_16_9_view](02-xingye-ui-atlas.html#ad_atnative_app_large_16_9_view)|ATNativeAdView  → real_container|— / —|12|
|[ad_atnative_app_small_view](02-xingye-ui-atlas.html#ad_atnative_app_small_view)|FrameLayout  → ad_container、adCloseIv|— / —|12|
|[ad_debug_compose](02-xingye-ui-atlas.html#ad_debug_compose)|ConstraintLayout  → ad_debug_compose_close、recyclerView|— / —|0|
|[ad_debug_compose_item](02-xingye-ui-atlas.html#ad_debug_compose_item)|WeaverTextView |— / —|0|
|[ad_debug_panel_table_item](02-xingye-ui-atlas.html#ad_debug_panel_table_item)|LinearLayout  → textViewLeft、textViewRight|— / —|0|
|[ad_gromore_native_view](02-xingye-ui-atlas.html#ad_gromore_native_view)|LinearLayout  → LinearLayout、ad_gromore_media、ad_gromore_group、ad_gromore_description、ad_gromore_cta、ad_gromore_app_info|ad_gromore_group、ad_gromore_app_info、ad_gromore_links / —|10|
|[ad_image_item](02-xingye-ui-atlas.html#ad_image_item)|ConstraintLayout  → imageIv|— / —|0|
|[ad_native_app_large_16_9_view](02-xingye-ui-atlas.html#ad_native_app_large_16_9_view)|ConstraintLayout  → adIconView、adCloseIv、topSectionTopGuideline、topSectionBottomGuideline、adTitleTv、adTagTv|— / —|9|
|[ad_native_app_large_9_16_view](02-xingye-ui-atlas.html#ad_native_app_large_9_16_view)|ConstraintLayout  → adIconView、topSectionTopGuideline、topSectionBottomGuideline、adCloseIv、adTitleTv、adTagTv|— / —|9|
|[ad_native_app_large_without_image_view](02-xingye-ui-atlas.html#ad_native_app_large_without_image_view)|ConstraintLayout  → adIconView、adCloseIv、adTitleTv、adTagTv、adSubTitleTv、adContentTv|— / —|9|
|[ad_native_app_small_view](02-xingye-ui-atlas.html#ad_native_app_small_view)|ConstraintLayout  → bgView、adIconView、adCloseIv、adTitleTv、adTagTv、adSubTitleTv|— / —|9|
|[ad_reward_result_dialog](02-xingye-ui-atlas.html#ad_reward_result_dialog)|FrameLayout  → FrameLayout|— / —|0|

### age

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[age_pop_btn](02-xingye-ui-atlas.html#age_pop_btn)|merge  → btn|— / —|0|

### agentsoul

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[agentsoul_fragment_main](02-xingye-ui-atlas.html#agentsoul_fragment_main)|FrameLayout  → agentsoul_web_view|— / —|0|
|[agentsoul_fragment_npc_selector](02-xingye-ui-atlas.html#agentsoul_fragment_npc_selector)|LinearLayout  → View、agentsoul_npc_title、LinearLayout、FrameLayout、agentsoul_npc_confirm|agentsoul_npc_empty / —|7|
|[agentsoul_item_npc](02-xingye-ui-atlas.html#agentsoul_item_npc)|ConstraintLayout  → agentsoul_npc_avatar、agentsoul_npc_name、agentsoul_npc_check|— / —|2|

### ai

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[ai_writer_suggest_button_layout](02-xingye-ui-atlas.html#ai_writer_suggest_button_layout)|ConstraintLayout  → ai_writer_icon、ai_writer_disable_icon、ai_writer_loading_icon、ai_writer_text|— / —|9|

### alert

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[alert_title_layout](02-xingye-ui-atlas.html#alert_title_layout)|LinearLayout  → alert_title|— / —|0|

### anythink

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[anythink_base_myoffer_media_ad_view](02-xingye-ui-atlas.html#anythink_base_myoffer_media_ad_view)|RelativeLayout  → anythink_base_media_view_content、FrameLayout|— / —|0|
|[anythink_interstitial_loading_layout](02-xingye-ui-atlas.html#anythink_interstitial_loading_layout)|FrameLayout  → anythink_interstitial_iv_loading、anythink_interstitial_tv_loading|— / —|0|
|[anythink_myoffer_banner_ad_layout_template](02-xingye-ui-atlas.html#anythink_myoffer_banner_ad_layout_template)|RelativeLayout  → anythink_myoffer_banner_template_view、anythink_myoffer_banner_close|— / —|0|
|[anythink_myoffer_banner_native_ad_layout_300x250](02-xingye-ui-atlas.html#anythink_myoffer_banner_native_ad_layout_300x250)|RelativeLayout  → anythink_myoffer_main_resouce_container、anythink_myoffer_ad_lable、anythink_myoffer_banner_ad_from、anythink_myoffer_banner_icon_container、anythink_ll_title_desc、anythink_m|anythink_myoffer_main_resouce_container、anythink_myoffer_banner_ad_from、anythink_myoffer_banner_ad_title、anythink_myoffer_banner_desc / —|0|
|[anythink_myoffer_banner_native_ad_layout_320x50](02-xingye-ui-atlas.html#anythink_myoffer_banner_native_ad_layout_320x50)|RelativeLayout  → anythink_myoffer_main_resouce_container、anythink_myoffer_banner_icon_container、anythink_myoffer_banner_close、anythink_myoffer_ad_logo_container、anythink_myoffer_ad_local_|anythink_myoffer_ad_logo、anythink_myoffer_version_name、anythink_myoffer_privacy_agreement、anythink_myoffer_banner_center_line、anythink_myoffer_permission_manage、anythink_|0|
|[anythink_myoffer_banner_native_ad_layout_320x90](02-xingye-ui-atlas.html#anythink_myoffer_banner_native_ad_layout_320x90)|RelativeLayout  → anythink_myoffer_main_resouce_container、anythink_myoffer_ad_lable、anythink_myoffer_banner_ad_from、anythink_myoffer_banner_icon_container、anythink_ll_title_desc、anythink_m|anythink_myoffer_main_resouce_container、anythink_myoffer_banner_ad_from / —|0|
|[anythink_myoffer_banner_native_ad_layout_728x90](02-xingye-ui-atlas.html#anythink_myoffer_banner_native_ad_layout_728x90)|RelativeLayout  → anythink_myoffer_main_resouce_container、anythink_myoffer_ad_lable、anythink_myoffer_banner_ad_from、anythink_myoffer_banner_icon_container、anythink_ll_title_desc、anythink_m|anythink_myoffer_main_resouce_container、anythink_myoffer_banner_ad_from / —|0|
|[anythink_myoffer_banner_native_ad_layout_no_main_res_320x90](02-xingye-ui-atlas.html#anythink_myoffer_banner_native_ad_layout_no_main_res_320x90)|RelativeLayout  → anythink_myoffer_banner_icon_container、anythink_myoffer_ad_lable、anythink_ll_title_desc、anythink_myoffer_banner_ad_install_btn、anythink_myoffer_include_4_element_banner|anythink_myoffer_banner_ad_title、anythink_myoffer_banner_desc / —|0|
|[anythink_myoffer_feedback_button](02-xingye-ui-atlas.html#anythink_myoffer_feedback_button)|LinearLayout  → ImageView|— / —|0|
|[anythink_myoffer_half_screen_empty_info](02-xingye-ui-atlas.html#anythink_myoffer_half_screen_empty_info)|RelativeLayout  → anythink_myoffer_rl_root、anythink_myoffer_include_invalid_button|anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_btn_close_shade_id、anythink_myoffer_ad_lable、anythink_myoffer_include_invalid_button / —|0|
|[anythink_myoffer_half_screen_horizontal](02-xingye-ui-atlas.html#anythink_myoffer_half_screen_horizontal)|RelativeLayout  → anythink_myoffer_rl_root、anythink_myoffer_include_invalid_button|anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_btn_close_shade_id、anythink_myoffer_ad_lable、anythink_myoffer_include_invalid_button / —|0|
|[anythink_myoffer_half_screen_vertical](02-xingye-ui-atlas.html#anythink_myoffer_half_screen_vertical)|RelativeLayout  → anythink_myoffer_rl_root、anythink_myoffer_include_invalid_button|anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_btn_close_shade_id、anythink_myoffer_ad_lable、anythink_myoffer_include_invalid_button / —|0|
|[anythink_myoffer_include_4_element](02-xingye-ui-atlas.html#anythink_myoffer_include_4_element)|LinearLayout  → anythink_myoffer_four_element_container、anythink_myoffer_ad_logo_container|anythink_myoffer_four_element_container、anythink_myoffer_center_line1、anythink_myoffer_center_line2、anythink_myoffer_ad_logo / —|0|
|[anythink_myoffer_include_4_element_banner](02-xingye-ui-atlas.html#anythink_myoffer_include_4_element_banner)|RelativeLayout  → anythink_myoffer_banner_close、anythink_myoffer_publisher_name、LinearLayout|anythink_myoffer_publisher_name、anythink_myoffer_version_name、anythink_myoffer_privacy_agreement、anythink_myoffer_banner_center_line、anythink_myoffer_permission_manage、an|0|
|[anythink_myoffer_include_4_element_with_feedback](02-xingye-ui-atlas.html#anythink_myoffer_include_4_element_with_feedback)|LinearLayout  → anythink_myoffer_four_element_container、anythink_myoffer_ad_logo_container|anythink_myoffer_four_element_container、anythink_myoffer_center_line1、anythink_myoffer_center_line2、anythink_myoffer_banner_self_ad_logo_label、anythink_myoffer_ad_logo / |0|
|[anythink_myoffer_include_guide2click_container](02-xingye-ui-atlas.html#anythink_myoffer_include_guide2click_container)|RelativeLayout |— / —|0|
|[anythink_myoffer_include_guide2click_mask](02-xingye-ui-atlas.html#anythink_myoffer_include_guide2click_mask)|ImageView |anythink_myoffer_guide2click_mask / —|0|
|[anythink_myoffer_include_invalid_button](02-xingye-ui-atlas.html#anythink_myoffer_include_invalid_button)|FrameLayout  → anythink_myoffer_invalid_btn|— / —|0|
|[anythink_myoffer_include_splash_ad_layout_ad_label](02-xingye-ui-atlas.html#anythink_myoffer_include_splash_ad_layout_ad_label)|FrameLayout  → anythink_myoffer_splash_ad_lable|anythink_myoffer_splash_ad_lable_area / —|0|
|[anythink_myoffer_include_splash_ad_layout_skip_area](02-xingye-ui-atlas.html#anythink_myoffer_include_splash_ad_layout_skip_area)|FrameLayout  → anythink_myoffer_splash_skip_area、anythink_myoffer_splash_skip_shade_area|anythink_myoffer_splash_skip_shade_area / —|0|
|[anythink_myoffer_media_ad_view](02-xingye-ui-atlas.html#anythink_myoffer_media_ad_view)|RelativeLayout  → anythink_myoffer_media_ad_main_image_container、anythink_myoffer_media_ad_icon、anythink_myoffer_media_ad_cta_container、LinearLayout、anythink_myoffer_include_4_element_with|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_media_ad_icon、anythink_myoffer_ad_lable / —|0|
|[anythink_myoffer_panel_view_bottom_banner](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_bottom_banner)|RelativeLayout  → anythink_myoffer_ll_top_content、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_invalid_button|anythink_myoffer_include_invalid_button / —|0|
|[anythink_myoffer_panel_view_bottom_banner_without_icon](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_bottom_banner_without_icon)|RelativeLayout  → anythink_myoffer_ll_top_content、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_invalid_button|anythink_myoffer_iv_banner_icon、anythink_myoffer_include_invalid_button / —|0|
|[anythink_myoffer_panel_view_empty_info](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_empty_info)|RelativeLayout  → anythink_myoffer_panel_cta_layout、anythink_myoffer_include_4_element|— / —|0|
|[anythink_myoffer_panel_view_endcard_horizontal_portrait](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_endcard_horizontal_portrait)|RelativeLayout  → anythink_myoffer_panel_view_blank、anythink_myoffer_iv_banner_icon|anythink_myoffer_include_invalid_button / —|0|
|[anythink_myoffer_panel_view_endcard_landscape](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_endcard_landscape)|RelativeLayout  → anythink_myoffer_ll_top_content、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_invalid_button、anythink_myoffer_include_4_element|anythink_myoffer_include_invalid_button / —|0|
|[anythink_myoffer_panel_view_endcard_landscape_without_icon](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_endcard_landscape_without_icon)|RelativeLayout  → LinearLayout、anythink_myoffer_include_4_element|anythink_myoffer_iv_banner_icon、anythink_myoffer_include_invalid_button / —|0|
|[anythink_myoffer_panel_view_endcard_portrait_without_icon](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_endcard_portrait_without_icon)|RelativeLayout  → anythink_myoffer_panel_view_blank、anythink_myoffer_iv_banner_icon|anythink_myoffer_include_invalid_button、anythink_myoffer_iv_banner_icon / —|0|
|[anythink_myoffer_panel_view_endcard_vertical_portrait](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_endcard_vertical_portrait)|RelativeLayout  → LinearLayout、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_invalid_button|anythink_myoffer_include_invalid_button / —|0|
|[anythink_myoffer_panel_view_full_screen_empty_info](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_full_screen_empty_info)|RelativeLayout  → anythink_myoffer_panel_cta_layout、anythink_myoffer_include_invalid_button|anythink_myoffer_include_invalid_button / —|0|
|[anythink_myoffer_panel_view_horizontal](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_horizontal)|RelativeLayout  → anythink_myoffer_panel_view_blank、anythink_myoffer_iv_banner_icon、RelativeLayout、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_4_element|— / —|0|
|[anythink_myoffer_panel_view_horizontal_without_icon](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_horizontal_without_icon)|RelativeLayout  → anythink_myoffer_panel_view_blank、anythink_myoffer_iv_banner_icon、RelativeLayout、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_4_element|anythink_myoffer_iv_banner_icon / —|0|
|[anythink_myoffer_panel_view_letter](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_letter)|RelativeLayout  → LinearLayout|— / —|0|
|[anythink_myoffer_panel_view_vertical](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_vertical)|RelativeLayout  → LinearLayout、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_4_element|— / —|0|
|[anythink_myoffer_panel_view_vertical_without_icon](02-xingye-ui-atlas.html#anythink_myoffer_panel_view_vertical_without_icon)|RelativeLayout  → LinearLayout、anythink_myoffer_include_4_element|anythink_myoffer_iv_banner_icon / —|0|
|[anythink_myoffer_simple_guide_to_click_cta](02-xingye-ui-atlas.html#anythink_myoffer_simple_guide_to_click_cta)|RelativeLayout  → anythink_myoffer_wave_anim_image、anythink_myoffer_wave_anim_image2、anythink_myoffer_guide_to_click_finger|— / —|0|
|[anythink_myoffer_splash_ad_layout_asseblem_vertical_land](02-xingye-ui-atlas.html#anythink_myoffer_splash_ad_layout_asseblem_vertical_land)|merge  → RelativeLayout、anythink_myoffer_include_splash_ad_layout_ad_label、anythink_myoffer_include_guide2click_mask、anythink_myoffer_splash_ad_bottom_container、anythink_myoffer_i|anythink_myoffer_splash_bg、anythink_myoffer_splash_ad_content_image_area、anythink_myoffer_player_view_id、anythink_myoffer_btn_mute_id、anythink_myoffer_player_view_cover_i|0|
|[anythink_myoffer_splash_ad_layout_asseblem_vertical_port](02-xingye-ui-atlas.html#anythink_myoffer_splash_ad_layout_asseblem_vertical_port)|merge  → RelativeLayout、anythink_myoffer_include_splash_ad_layout_ad_label、anythink_myoffer_include_guide2click_mask、anythink_myoffer_splash_ad_bottom_container、anythink_myoffer_i|anythink_myoffer_splash_bg、anythink_myoffer_splash_ad_content_image_area、anythink_myoffer_player_view_id、anythink_myoffer_btn_mute_id、anythink_myoffer_player_view_cover_i|0|
|[anythink_myoffer_template_left_image](02-xingye-ui-atlas.html#anythink_myoffer_template_left_image)|RelativeLayout  → anythink_myoffer_rl、anythink_myoffer_include_4_element_with_feedback、anythink_myoffer_media_ad_main_image_container、anythink_myoffer_ad_lable、anythink_myoffer_include_gui|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_ad_lable / —|0|
|[anythink_myoffer_template_left_text](02-xingye-ui-atlas.html#anythink_myoffer_template_left_text)|RelativeLayout  → anythink_myoffer_rl、anythink_myoffer_include_4_element_with_feedback、anythink_myoffer_media_ad_main_image_container、anythink_myoffer_ad_lable、anythink_myoffer_include_gui|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_ad_lable / —|0|
|[anythink_myoffer_template_text_float](02-xingye-ui-atlas.html#anythink_myoffer_template_text_float)|RelativeLayout  → anythink_myoffer_media_ad_icon、anythink_myoffer_media_ad_cta_container、anythink_myoffer_title_desc、anythink_myoffer_include_4_element_with_feedback、anythink_myoffer_media|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_ad_lable / —|0|
|[anythink_myoffer_template_top_image](02-xingye-ui-atlas.html#anythink_myoffer_template_top_image)|RelativeLayout  → anythink_myoffer_media_ad_icon、anythink_myoffer_media_ad_cta_container、anythink_myoffer_title_desc、anythink_myoffer_include_4_element_with_feedback、anythink_myoffer_media|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_ad_lable / —|0|
|[anythink_myoffer_template_top_text](02-xingye-ui-atlas.html#anythink_myoffer_template_top_text)|RelativeLayout  → anythink_myoffer_media_ad_icon、anythink_myoffer_media_ad_cta_container、anythink_myoffer_title_desc、anythink_myoffer_include_4_element、anythink_myoffer_media_ad_main_image|anythink_myoffer_media_ad_bg_blur、anythink_myoffer_media_ad_main_image、anythink_myoffer_ad_lable / —|0|
|[anythink_myoffer_thirdparty_full_screen](02-xingye-ui-atlas.html#anythink_myoffer_thirdparty_full_screen)|RelativeLayout  → anythink_myoffer_btn_mute_id、anythink_myoffer_banner_view_id、anythink_myoffer_include_4_element、LinearLayout、anythink_myoffer_ad_lable|anythink_myoffer_tv_reward_tip、anythink_myoffer_btn_close_shade_id / —|0|
|[anythink_privace_policy_layout](02-xingye-ui-atlas.html#anythink_privace_policy_layout)|RelativeLayout  → anythink_policy_loading_view、anythink_policy_content_view|anythink_policy_content_view / —|0|
|[anythink_web_load_fail_refresh](02-xingye-ui-atlas.html#anythink_web_load_fail_refresh)|merge  → ImageView、TextView、anythink_web_load_fail_refresh|— / —|0|

### authsdk

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[authsdk_dialog_layout](02-xingye-ui-atlas.html#authsdk_dialog_layout)|LinearLayout  → authsdk_title_rl、authsdk_progressBar、authsdk_webview|authsdk_progressBar / —|0|
|[authsdk_loading_dialog_layout](02-xingye-ui-atlas.html#authsdk_loading_dialog_layout)|LinearLayout  → authsdk_iv_loading|— / —|0|

### autofill

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[autofill_inline_suggestion](02-xingye-ui-atlas.html#autofill_inline_suggestion)|LinearLayout  → autofill_inline_suggestion_start_icon、autofill_inline_suggestion_title、autofill_inline_suggestion_subtitle、autofill_inline_suggestion_end_icon|autofill_inline_suggestion_start_icon、autofill_inline_suggestion_title、autofill_inline_suggestion_subtitle、autofill_inline_suggestion_end_icon / —|0|

### baidu

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[baidu_mobads_notification_layout](02-xingye-ui-atlas.html#baidu_mobads_notification_layout)|RelativeLayout  → icon、button1、button2、title、desc、progress|— / —|0|

### book

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[book_card_select_item](02-xingye-ui-atlas.html#book_card_select_item)|SimpleCardView  → add_card_icon、checkbox|add_card_icon / —|4|
|[book_material_select_item](02-xingye-ui-atlas.html#book_material_select_item)|ConstraintLayout  → card、checkbox、cardTitle|— / —|3|
|[book_npc_select_fragment](02-xingye-ui-atlas.html#book_npc_select_fragment)|ConstraintLayout  → closeIv、WeaverTextView、npcTab、vp、confirmBtn|— / —|1|
|[book_npc_select_item](02-xingye-ui-atlas.html#book_npc_select_item)|ConstraintLayout  → avatar、name、desc、checked|— / —|5|
|[book_npc_select_list_fragment](02-xingye-ui-atlas.html#book_npc_select_list_fragment)|ConstraintLayout  → hintTv、smartRefreshLyt|— / —|5|

### browser

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[browser_actions_context_menu_page](02-xingye-ui-atlas.html#browser_actions_context_menu_page)|BrowserActionsFallbackMenuView  → browser_actions_header_text、View、browser_actions_menu_items|— / —|0|
|[browser_actions_context_menu_row](02-xingye-ui-atlas.html#browser_actions_context_menu_row)|LinearLayout  → browser_actions_menu_item_text、browser_actions_menu_item_icon|— / —|0|

### card

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[card_activity_theme](02-xingye-ui-atlas.html#card_activity_theme)|LinearLayout  → FrameLayout、ConstraintLayout、FrameLayout|add、new_tag、tv_tips / —|6|
|[card_available_list_fragment](02-xingye-ui-atlas.html#card_available_list_fragment)|LinearLayout  → View、destroy_entrance、smartRefreshLyt|destroy_entrance / —|3|
|[card_available_list_item](02-xingye-ui-atlas.html#card_available_list_item)|ConstraintLayout  → card_view、cardDetail、targetReachedTv、topLayout、seriesName、topicContentTv|— / —|0|
|[card_available_list_item_holder](02-xingye-ui-atlas.html#card_available_list_item_holder)|ConstraintLayout  → cardImg、border、topLayout、content1、content2、targetTv|— / —|0|
|[card_blank_fragment](02-xingye-ui-atlas.html#card_blank_fragment)|ConstraintLayout  → LinearLayout|— / —|0|
|[card_book_source_fragment](02-xingye-ui-atlas.html#card_book_source_fragment)|ConstraintLayout  → topView、container、ConfirmLyt|tabLayout / —|1|
|[card_book_source_list_fragment](02-xingye-ui-atlas.html#card_book_source_list_fragment)|FrameLayout  → stateViewContainer|— / —|1|
|[card_branch_layout](02-xingye-ui-atlas.html#card_branch_layout)|ConstraintLayout  → card_background、image_mask、card_bottom_bg、card_detail_container、card_info_placeholder、card_retry_view|— / —|0|
|[card_branch_select_desc_placeholder](02-xingye-ui-atlas.html#card_branch_select_desc_placeholder)|LinearLayoutCompat  → View、View、View、View、View|— / —|0|
|[card_collection_standalone_activity](02-xingye-ui-atlas.html#card_collection_standalone_activity)|FrameLayout  → fragmentContainer、topBar|— / —|0|
|[card_detail_activity](02-xingye-ui-atlas.html#card_detail_activity)|ConstraintLayout  → fragment_container、card_background、View、NestedScrollView、close、WeaverTextView|authorCardAddLyt、cardOperationV3、reportBtn、share、guideView、card_operation、cardOperationV2 / —|13|
|[card_detail_activity_info_modify](02-xingye-ui-atlas.html#card_detail_activity_info_modify)|ConstraintLayout  → close、WeaverTextView、scroll_content、operation_save、operation_publish|— / —|10|
|[card_detail_dialog_buy](02-xingye-ui-atlas.html#card_detail_dialog_buy)|FrameLayout  → LinearLayout|— / —|8|
|[card_detail_dialog_content_confirm](02-xingye-ui-atlas.html#card_detail_dialog_content_confirm)|FrameLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[card_detail_dialog_more](02-xingye-ui-atlas.html#card_detail_dialog_more)|ConstraintLayout  → title、close、save、background|— / —|2|
|[card_detail_goods_info](02-xingye-ui-atlas.html#card_detail_goods_info)|merge  → holder_avatar、holder_name、holder_name_decoration、holder_mask、info_decoration、ai_avatar|card_price_editable、viewCountTv、card_status / —|17|
|[card_detail_operation_view](02-xingye-ui-atlas.html#card_detail_operation_view)|merge  → operation_start、operation_end|— / —|36|
|[card_detail_operation_view_v2](02-xingye-ui-atlas.html#card_detail_operation_view_v2)|merge  → operationBgBtn、operationLiveBtn、operationPublishBtn、operationOtherBtn、topBarrier、bottomBarrier|operationBgBtn、operationLiveBtn、operationPublishBtn / —|54|
|[card_detail_operation_view_v3](02-xingye-ui-atlas.html#card_detail_operation_view_v3)|merge  → setBackgroundBtn、extractClothesBtn|— / —|2|
|[card_detail_price_input](02-xingye-ui-atlas.html#card_detail_price_input)|ConstraintLayout  → content、masked|— / —|2|
|[card_detail_purchase_item_price](02-xingye-ui-atlas.html#card_detail_purchase_item_price)|LinearLayout  → icon、price|— / —|0|
|[card_detail_view_detail](02-xingye-ui-atlas.html#card_detail_view_detail)|merge  → status_container|sound、card_status_blur / —|8|
|[card_detail_view_goods_series](02-xingye-ui-atlas.html#card_detail_view_goods_series)|merge  → author_avatar、author_name、author_name_decoration、holder_mask、info_decoration、num_gotcha_num|— / —|17|
|[card_detail_view_upturn](02-xingye-ui-atlas.html#card_detail_view_upturn)|merge  → upturnBgView、cardLiveStatusView、upturnContentNew、upturn_content|— / —|10|
|[card_draw_bottom_item](02-xingye-ui-atlas.html#card_draw_bottom_item)|ConstraintLayout  → borderBlur、stroke、card、foreground|— / —|3|
|[card_draw_discount_dialog](02-xingye-ui-atlas.html#card_draw_discount_dialog)|FrameLayout  → ConstraintLayout|— / —|12|
|[card_draw_fragment](02-xingye-ui-atlas.html#card_draw_fragment)|FrameLayout  → sV、skip、cardLyt|reportIv、level_rewards_chance、exitTv、card_draw_video / cardLyt|45|
|[card_draw_fragment_image](02-xingye-ui-atlas.html#card_draw_fragment_image)|ImageView |— / —|0|
|[card_draw_fragment_player](02-xingye-ui-atlas.html#card_draw_fragment_player)|WeaverPlayerView |— / —|0|
|[card_draw_guide_fragment](02-xingye-ui-atlas.html#card_draw_guide_fragment)|CommonStatusView  → background、cover、View、content、cardNeoOverlay|bottom_action_container、card_draw_video、card_price_level_rewards_layout、card_discount_countdown_tips、membership_unlock、star_level_view、displayBg、displayMask、displayDesc、c|50|
|[card_draw_item](02-xingye-ui-atlas.html#card_draw_item)|ConstraintLayout  → container|cardLiveBtn / —|19|
|[card_draw_item_preview](02-xingye-ui-atlas.html#card_draw_item_preview)|ConstraintLayout  → cardView、mark|— / —|1|
|[card_draw_level_rewards_confirm_dialog](02-xingye-ui-atlas.html#card_draw_level_rewards_confirm_dialog)|FrameLayout  → main_container|— / —|0|
|[card_duplicate_intro_dialog_fragment](02-xingye-ui-atlas.html#card_duplicate_intro_dialog_fragment)|ConstraintLayout  → commonDialogDim、commonDialogContainer|— / —|0|
|[card_gather_activity](02-xingye-ui-atlas.html#card_gather_activity)|FrameLayout  → viewPager、topBar、loadingLyt、retryLyt|pageTablyt、reportCardsEntrance、retryLyt / —|0|
|[card_gradient_rolling_view](02-xingye-ui-atlas.html#card_gradient_rolling_view)|FrameLayout  → cur_text、next_text|— / —|0|
|[card_hold_item](02-xingye-ui-atlas.html#card_hold_item)|ConstraintLayout  → container|— / —|2|
|[card_hold_list_fragment](02-xingye-ui-atlas.html#card_hold_list_fragment)|ConstraintLayout  → destroy_ic、expand_all_ic、searchBarLyt、recyclerView、destroy_manager|searchBarLyt、destroy_manager / —|11|
|[card_insufficient_dialog](02-xingye-ui-atlas.html#card_insufficient_dialog)|ConstraintLayout  → titleTv、closeIv、contentTv、leftBtn、rightBtn|— / —|0|
|[card_layout_fade_loading](02-xingye-ui-atlas.html#card_layout_fade_loading)|ConstraintLayout  → loading_text、content|— / —|33|
|[card_list_empty](02-xingye-ui-atlas.html#card_list_empty)|ConstraintLayout  → LinearLayout|— / —|1|
|[card_live_history_activity](02-xingye-ui-atlas.html#card_live_history_activity)|ConstraintLayout  → backBtn、titleTv、manageTv、statusView、bottomSectionBtn|— / —|0|
|[card_live_history_fragment](02-xingye-ui-atlas.html#card_live_history_fragment)|ConstraintLayout  → backBtn、titleTv、manageTv、statusView、bottomSectionBtn|— / —|16|
|[card_live_status_swtich_view](02-xingye-ui-atlas.html#card_live_status_swtich_view)|merge  → staticBtn、liveBtn|— / —|2|
|[card_manage_activity](02-xingye-ui-atlas.html#card_manage_activity)|ConstraintLayout  → top_background、finish、page_title、slot_manage、scrolling、comfort|displayGroup、error / —|4|
|[card_manage_fragment_list](02-xingye-ui-atlas.html#card_manage_fragment_list)|FrameLayout  → smartRefreshLyt、loadingLyt|smartRefreshLyt / —|2|
|[card_manage_item_selection](02-xingye-ui-atlas.html#card_manage_item_selection)|ConstraintLayout  → card_img、blur、card_status、border、card_rarity|— / —|9|
|[card_manage_view_slot](02-xingye-ui-atlas.html#card_manage_view_slot)|merge  → card_content、member_mask、border、rarity_mask、card_remove|— / —|24|
|[card_more_chance_dialog_fragment](02-xingye-ui-atlas.html#card_more_chance_dialog_fragment)|CoordinatorLayout  → bottom_sheet|— / —|0|
|[card_neo_pool_tab_item](02-xingye-ui-atlas.html#card_neo_pool_tab_item)|LinearLayout  → text1、cardNeoToggleIv|cardNeoToggleIv / —|12|
|[card_open_activity](02-xingye-ui-atlas.html#card_open_activity)|FrameLayout  → fragment_container|— / —|0|
|[card_open_bottom_item](02-xingye-ui-atlas.html#card_open_bottom_item)|ConstraintLayout  → BorderBlurView、View、card、View|— / —|0|
|[card_open_dialog_discount](02-xingye-ui-atlas.html#card_open_dialog_discount)|ConstraintLayout  → normal_drop_group、chat_drop_group、close、card、card_background、npc_avatar|price_origin、member_group / —|6|
|[card_open_drop_single_fragment](02-xingye-ui-atlas.html#card_open_drop_single_fragment)|ConstraintLayout  → NestedScrollView|— / —|0|
|[card_open_fragment](02-xingye-ui-atlas.html#card_open_fragment)|FrameLayout  → sV、skip、cardLyt|reportIv、cardLiveBtn、exitTv / cardLyt|26|
|[card_open_item](02-xingye-ui-atlas.html#card_open_item)|ConstraintLayout  → card_view、feedback|— / —|2|
|[card_owner_detail_list_fragment](02-xingye-ui-atlas.html#card_owner_detail_list_fragment)|ConstraintLayout  → topView、container、View、duplicateAuthorCardButtonLyt、duplicateAuthorCardConfirmLyt|exitDuplicateModeBtn、duplicateAuthorCardButtonLyt、duplicateAuthorCardConfirmLyt / —|6|
|[card_owner_detail_list_tab_layout](02-xingye-ui-atlas.html#card_owner_detail_list_tab_layout)|FrameLayout  → text1|— / —|0|
|[card_owner_item](02-xingye-ui-atlas.html#card_owner_item)|SimpleCardView  → status|— / —|3|
|[card_owner_list_fragment](02-xingye-ui-atlas.html#card_owner_list_fragment)|FrameLayout  → stateViewContainer|— / —|1|
|[card_rewards_dialog_daily](02-xingye-ui-atlas.html#card_rewards_dialog_daily)|ConstraintLayout  → title、ImageView、ImageView、subtitle、content、flipTv|— / —|8|
|[card_rewards_item_card](02-xingye-ui-atlas.html#card_rewards_item_card)|ConstraintLayout  → card、blur|— / —|0|
|[card_rewards_item_indicator](02-xingye-ui-atlas.html#card_rewards_item_indicator)|ConstraintLayout  → blur、border、card、foreground|— / —|3|
|[card_sale_list_fragment](02-xingye-ui-atlas.html#card_sale_list_fragment)|LinearLayout  → View、shelf_tv、smartRefreshLyt|shelf_tv / —|2|
|[card_sale_list_item](02-xingye-ui-atlas.html#card_sale_list_item)|SimpleCardView  → ConstraintLayout|— / —|3|
|[card_sale_list_item_holder](02-xingye-ui-atlas.html#card_sale_list_item_holder)|ConstraintLayout  → cardImg、border|— / —|0|
|[card_section_divider_item_binder](02-xingye-ui-atlas.html#card_section_divider_item_binder)|ConstraintLayout  → bottom_divider|— / —|0|
|[card_section_item_binder](02-xingye-ui-atlas.html#card_section_item_binder)|ConstraintLayout  → section_info|— / —|4|
|[card_star_level_view_layout](02-xingye-ui-atlas.html#card_star_level_view_layout)|ConstraintLayout  → starLevelIv、starLevelTv、starLevelNumberTv、ImageView|— / —|0|
|[card_store_fragment](02-xingye-ui-atlas.html#card_store_fragment)|ConstraintLayout  → cardStoreTopBarLyt、cardStoreVp|cardStoreTitleTv / —|3|
|[card_story_tag_item](02-xingye-ui-atlas.html#card_story_tag_item)|FrameLayout  → name|— / —|0|
|[card_tab_custom_layout](02-xingye-ui-atlas.html#card_tab_custom_layout)|FrameLayout  → text1、badge|badge / —|0|
|[card_theme_activity_custom](02-xingye-ui-atlas.html#card_theme_activity_custom)|ConstraintLayout  → WeaverTextView、close、theme_name、theme_name_input、theme_desc、theme_desc_input|— / —|1|
|[card_theme_dialog_custom_selection](02-xingye-ui-atlas.html#card_theme_dialog_custom_selection)|ConstraintLayout  → title、reportIv、content、indicator、confirm|reportIv / —|4|
|[card_theme_fragment_custom_preview](02-xingye-ui-atlas.html#card_theme_fragment_custom_preview)|RecyclerView |— / —|0|
|[card_theme_item_custom](02-xingye-ui-atlas.html#card_theme_item_custom)|ConstraintLayout  → View、iv_add、tv_add|— / —|0|
|[card_theme_item_custom_preview](02-xingye-ui-atlas.html#card_theme_item_custom_preview)|ConstraintLayout  → preview_img、checked、border|— / —|0|
|[card_theme_item_delete](02-xingye-ui-atlas.html#card_theme_item_delete)|ConstraintLayout  → iv_theme、iv_check、ai_mark、tv_theme|— / —|2|
|[card_theme_item_display](02-xingye-ui-atlas.html#card_theme_item_display)|ConstraintLayout  → iv_theme、ai_mark、tv_theme|— / —|2|
|[card_theme_item_empty](02-xingye-ui-atlas.html#card_theme_item_empty)|FrameLayout  → empty_desc|— / —|0|
|[card_theme_item_header](02-xingye-ui-atlas.html#card_theme_item_header)|ConstraintLayout  → title、add、new_tag|add、new_tag / —|2|
|[card_theme_item_select](02-xingye-ui-atlas.html#card_theme_item_select)|ConstraintLayout  → background、tv_theme、iv_theme、iv_check、ai_mark|— / —|2|
|[card_theme_item_theme_filter](02-xingye-ui-atlas.html#card_theme_item_theme_filter)|WeaverTextView |— / —|2|
|[card_theme_layout_add](02-xingye-ui-atlas.html#card_theme_layout_add)|FrameLayout  → CoordinatorLayout|— / —|1|
|[card_theme_manager_entry_view_layout](02-xingye-ui-atlas.html#card_theme_manager_entry_view_layout)|ConstraintLayout  → theme_tv、tag_tv、entry_arrow|tag_tv / —|2|
|[card_unopened_fragment](02-xingye-ui-atlas.html#card_unopened_fragment)|ConstraintLayout  → main_view_container|openTv / —|3|
|[card_unopened_item](02-xingye-ui-atlas.html#card_unopened_item)|ConstraintLayout  → ImageView、cardLyt|— / —|0|
|[card_upopen_drop_single_item](02-xingye-ui-atlas.html#card_upopen_drop_single_item)|ConstraintLayout  → ImageView、cardLyt|— / —|0|
|[card_video_pool_intro_dialog_fragment](02-xingye-ui-atlas.html#card_video_pool_intro_dialog_fragment)|ConstraintLayout  → commonDialogDim、ConstraintLayout|— / —|0|

### chat

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[chat_achievement_message_item_v2](02-xingye-ui-atlas.html#chat_achievement_message_item_v2)|ImpressionFrameLayout  → achievementCardView|— / —|0|
|[chat_ad_view_warning](02-xingye-ui-atlas.html#chat_ad_view_warning)|SwipeHandleConstraintLayout  → iv_warning_img、tv_warning_title、tv_warning_desc、btn_subscribe、btn_close|— / —|0|
|[chat_addiction_remind_dialog](02-xingye-ui-atlas.html#chat_addiction_remind_dialog)|FrameLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[chat_ai_image_message_item](02-xingye-ui-atlas.html#chat_ai_image_message_item)|ConstraintLayout  → image_list|— / —|4|
|[chat_ai_message_images_item](02-xingye-ui-atlas.html#chat_ai_message_images_item)|ConstraintLayout  → image_list|— / —|0|
|[chat_ai_message_item_ad](02-xingye-ui-atlas.html#chat_ai_message_item_ad)|ImpressionFrameLayout  → nativeAdView|— / —|2|
|[chat_ai_message_item_part_image](02-xingye-ui-atlas.html#chat_ai_message_item_part_image)|FrameLayout  → multiImageView、emojiIv|multiImageView、emojiIv / —|71|
|[chat_ai_message_item_part_moment](02-xingye-ui-atlas.html#chat_ai_message_item_part_moment)|LinearLayout  → momentInfoIc、momentInfoTv|momentInfoLayout / —|71|
|[chat_ai_message_item_part_prologue_video](02-xingye-ui-atlas.html#chat_ai_message_item_part_prologue_video)|LinearLayout  → video_label、video_thumbnail|LinearLayout / —|71|
|[chat_ai_message_item_part_recommend](02-xingye-ui-atlas.html#chat_ai_message_item_part_recommend)|LinearLayout  → title、optionsLayout|recommendLayout / —|71|
|[chat_ai_message_item_part_score](02-xingye-ui-atlas.html#chat_ai_message_item_part_score)|FrameLayout  → phaseScoreDivider、phaseScoreTv|— / —|71|
|[chat_ai_message_item_v2](02-xingye-ui-atlas.html#chat_ai_message_item_v2)|FrameLayout  → container|senderAvatar、senderNameTv、selectView、rephraseLayout、goon_loading、quickActionDynamicArea / —|71|
|[chat_ai_message_item_video_card_draw](02-xingye-ui-atlas.html#chat_ai_message_item_video_card_draw)|ImpressionFrameLayout  → ConstraintLayout|— / —|0|
|[chat_ai_message_loading_item_v2](02-xingye-ui-atlas.html#chat_ai_message_loading_item_v2)|ConstraintLayout  → topGuideline、senderAvatar、senderNameTv、messageLoadingLyt|senderAvatar、senderNameTv、loading_text / —|5|
|[chat_ai_message_rating_item](02-xingye-ui-atlas.html#chat_ai_message_rating_item)|ImpressionFrameLayout  → ConstraintLayout|— / —|10|
|[chat_ai_message_recommend_item_v2](02-xingye-ui-atlas.html#chat_ai_message_recommend_item_v2)|ImpressionFrameLayout  → ConstraintLayout|— / —|0|
|[chat_ai_npc_comment_area_entrance_view](02-xingye-ui-atlas.html#chat_ai_npc_comment_area_entrance_view)|LinearLayout  → entrance_title、entrance_content|— / —|0|
|[chat_album_ai_card_item](02-xingye-ui-atlas.html#chat_album_ai_card_item)|ConstraintLayout  → aiCardTv、aiCardTv1、chatCreateCardTv、RecyclerView|— / —|0|
|[chat_anonymous_text_hint_view](02-xingye-ui-atlas.html#chat_anonymous_text_hint_view)|LinearLayoutCompat  → dot、hintTv|— / —|0|
|[chat_aside_message_item_v2](02-xingye-ui-atlas.html#chat_aside_message_item_v2)|ImpressionConstraintLayout  → divider1、divider2、bubble、highlightView|divider1、divider2、highlightView / —|5|
|[chat_attachment_image_view](02-xingye-ui-atlas.html#chat_attachment_image_view)|merge  → attachmentIv2|— / —|0|
|[chat_attachment_link_view](02-xingye-ui-atlas.html#chat_attachment_link_view)|ConstraintLayout  → attachmentIv、attachmentLoading1、attachmentLoading2、attachmentDeleteTv、attachmentTv、attachmentDeleteHotZone|— / —|10|
|[chat_auto_voice_notice_bar](02-xingye-ui-atlas.html#chat_auto_voice_notice_bar)|merge  → autoSwitch、LinearLayout|— / —|1|
|[chat_background_card_empty_item_layout](02-xingye-ui-atlas.html#chat_background_card_empty_item_layout)|ConstraintLayout  → LinearLayout|— / —|0|
|[chat_background_card_item](02-xingye-ui-atlas.html#chat_background_card_item)|ConstraintLayout  → outline、currentBgTv、ImageView、expandBtn、aiMarkTv|currentBgTv / —|3|
|[chat_background_normal_item](02-xingye-ui-atlas.html#chat_background_normal_item)|ConstraintLayout  → outline、defaultTagTv、currentBgTv、expandImage、expandBtn、aiMarkTv|currentBgTv、aiMarkTv / —|3|
|[chat_background_setting_dialog_fragment_layout](02-xingye-ui-atlas.html#chat_background_setting_dialog_fragment_layout)|ConstraintLayout  → FrameLayout|— / —|8|
|[chat_background_setting_preview_fragment_layout](02-xingye-ui-atlas.html#chat_background_setting_preview_fragment_layout)|ConstraintLayout  → video_container、image_container、toolbar、aiMarkTv、bottom_container|video_container、play_pause_btn、image_container、aiMarkTv、share_btn、download_btn / —|12|
|[chat_background_video_double_tap_intro_view](02-xingye-ui-atlas.html#chat_background_video_double_tap_intro_view)|ConstraintLayout  → mask、pag_view、WeaverTextView|— / —|0|
|[chat_bad_feedback_fragment](02-xingye-ui-atlas.html#chat_bad_feedback_fragment)|FrameLayout  → CoordinatorLayout、confirmTv|— / —|0|
|[chat_benefit_ability_item_view](02-xingye-ui-atlas.html#chat_benefit_ability_item_view)|FrameLayout  → leftTv、rightTv|— / —|0|
|[chat_benefit_chat_count_progress_bar](02-xingye-ui-atlas.html#chat_benefit_chat_count_progress_bar)|merge  → WeaverTextView、hintTv、vipIv|— / —|0|
|[chat_benefit_entry_bubble](02-xingye-ui-atlas.html#chat_benefit_entry_bubble)|FrameLayout  → LinearLayout、arrowView|— / —|129|
|[chat_benefit_guide_bubble](02-xingye-ui-atlas.html#chat_benefit_guide_bubble)|FrameLayout  → textView、arrowView|— / —|0|
|[chat_benefit_memory_progress_bar](02-xingye-ui-atlas.html#chat_benefit_memory_progress_bar)|merge |— / —|0|
|[chat_benefit_status_ability_item](02-xingye-ui-atlas.html#chat_benefit_status_ability_item)|ImpressionLinearLayout  → titleSection、abilityContainer|— / —|0|
|[chat_benefit_status_chat_count_item](02-xingye-ui-atlas.html#chat_benefit_status_chat_count_item)|ImpressionLinearLayout  → titleSection、progressBar|— / —|0|
|[chat_benefit_status_fragment](02-xingye-ui-atlas.html#chat_benefit_status_fragment)|ConstraintLayout  → gradientView、colorView、backBtn、titleTv、statusView|— / —|0|
|[chat_benefit_status_header_item](02-xingye-ui-atlas.html#chat_benefit_status_header_item)|ImpressionConstraintLayout  → figureIv、startGuideline、npcNameTv、levelTag、npcIdTv|— / —|0|
|[chat_benefit_status_memory_item](02-xingye-ui-atlas.html#chat_benefit_status_memory_item)|ImpressionConstraintLayout  → titleSection、progressBar、greenDot、promptTv、yellowDot、chatTv|— / —|0|
|[chat_benefit_status_model_item](02-xingye-ui-atlas.html#chat_benefit_status_model_item)|ImpressionLinearLayout |— / —|0|
|[chat_benefit_status_model_more](02-xingye-ui-atlas.html#chat_benefit_status_model_more)|FrameLayout  → titleTv|— / —|0|
|[chat_benefit_voyage_info_view](02-xingye-ui-atlas.html#chat_benefit_voyage_info_view)|FrameLayout  → rootView|— / —|1|
|[chat_bottom_action_item](02-xingye-ui-atlas.html#chat_bottom_action_item)|LinearLayoutCompat  → icon、content|— / —|4|
|[chat_bottom_actions_layout](02-xingye-ui-atlas.html#chat_bottom_actions_layout)|RecyclerView |— / —|4|
|[chat_bubble_expansion_layout](02-xingye-ui-atlas.html#chat_bubble_expansion_layout)|ConstraintLayout  → text_view_title、h5_intro_tab_bar、h5_intro_container、scroll_view_content、skill_divider、skill_title|h5_intro_tab_bar、h5_intro_container、h5_intro_image_list、h5_intro_web_container、h5_intro_image_loading、intro_video_thumbnail / —|19|
|[chat_card_guide_fragment](02-xingye-ui-atlas.html#chat_card_guide_fragment)|ConstraintLayout  → guideImg、getItBtn|— / —|0|
|[chat_card_series_item](02-xingye-ui-atlas.html#chat_card_series_item)|ConstraintLayout  → cardImg、title_top_muti_padding、title、series_from_left、series_from_right、des_top_single_padding|— / —|0|
|[chat_card_series_item_v2](02-xingye-ui-atlas.html#chat_card_series_item_v2)|ConstraintLayout  → cardImg、title_top_muti_padding、title、series_from_left、series_from_right、des_top_single_padding|— / —|13|
|[chat_card_series_message](02-xingye-ui-atlas.html#chat_card_series_message)|ImpressionFrameLayout  → bubble|gotcha_group、card_series_gotcha_title、cardRecyclerView、view_more、blackShade、unlock_group、card_series_unlock_title、card_series_unlock_item / —|13|
|[chat_card_series_unlock_item](02-xingye-ui-atlas.html#chat_card_series_unlock_item)|ConstraintLayout  → cardImg、decor_2、decor_1、content、receive_card|— / —|13|
|[chat_card_series_unlock_title](02-xingye-ui-atlas.html#chat_card_series_unlock_title)|LinearLayout  → series_icon、title|— / —|0|
|[chat_challenge_guide_dialog](02-xingye-ui-atlas.html#chat_challenge_guide_dialog)|LinearLayout  → View、title、desc、image、confirmBtn|— / —|0|
|[chat_comment_top_view](02-xingye-ui-atlas.html#chat_comment_top_view)|FrameLayout  → iconIv、comment_top_view_count_tv|— / —|0|
|[chat_contact_box_list_fragment](02-xingye-ui-atlas.html#chat_contact_box_list_fragment)|ConstraintLayout  → WeaverTextView、clostBtn、smartRefreshLyt、skeletonView、emptyLyt|— / —|0|
|[chat_contact_delete_item](02-xingye-ui-atlas.html#chat_contact_delete_item)|FrameLayout  → decorationIc、deleteTv|— / —|0|
|[chat_contact_double_menu_item](02-xingye-ui-atlas.html#chat_contact_double_menu_item)|FrameLayout  → decorationIc、container|— / —|2|
|[chat_contact_fragment](02-xingye-ui-atlas.html#chat_contact_fragment)|FrameLayout  → view_pager、messageTopBar、socialMomentPublishBubble、createPostView、boxContainer|chatSearchBtnIv、socialMomentSearchContainer、socialMomentBadge、socialMomentBadgeCount、socialMomentPublishBubble、socialMomentPublishBubbleAvatarGroup、createPostView / —|36|
|[chat_contact_list_agent_entry_item](02-xingye-ui-atlas.html#chat_contact_list_agent_entry_item)|FragmentContainerView |— / —|1|
|[chat_contact_list_agent_soul_entry_item](02-xingye-ui-atlas.html#chat_contact_list_agent_soul_entry_item)|FragmentContainerView |— / —|1|
|[chat_contact_list_claw_item](02-xingye-ui-atlas.html#chat_contact_list_claw_item)|ConstraintLayout  → avatarView、topContentLeftLayout、timestampTv、contentTv、badgeView|tagTv / —|3|
|[chat_contact_list_fragment](02-xingye-ui-atlas.html#chat_contact_list_fragment)|ConstraintLayout  → skeletonView、smartRefreshLyt、banner、emptyLyt、retryLyt、syncGuideLyt|banner、syncGuideLyt、chatSyncLyt / —|11|
|[chat_contact_list_item_v2](02-xingye-ui-atlas.html#chat_contact_list_item_v2)|ConstraintLayout  → groupStoryAvatarView、stackingAvatarView、guideline、topContentLeftLayout、timestampTv、contentTv|statusTv、maskView / —|5|
|[chat_contact_list_system_header_item](02-xingye-ui-atlas.html#chat_contact_list_system_header_item)|LinearLayoutCompat  → linkFollowBtn、likeBtn、subscribeBtn、commentBtn|— / —|2|
|[chat_contact_list_system_item](02-xingye-ui-atlas.html#chat_contact_list_system_item)|ConstraintLayout  → avatarView、nameTv、timestampTv、contentTv、badgeStartBarrier、badgeView|— / —|4|
|[chat_contact_long_press_guide](02-xingye-ui-atlas.html#chat_contact_long_press_guide)|merge  → guideIv、guideTv|— / —|0|
|[chat_contact_popup_activity](02-xingye-ui-atlas.html#chat_contact_popup_activity)|FrameLayout  → popup|— / —|2|
|[chat_contact_popup_item](02-xingye-ui-atlas.html#chat_contact_popup_item)|ConstraintLayout  → avatar、name、total_count、divider、time|— / —|2|
|[chat_contact_search_detail_header_item](02-xingye-ui-atlas.html#chat_contact_search_detail_header_item)|WeaverTextView |— / —|0|
|[chat_contact_search_detail_message_item](02-xingye-ui-atlas.html#chat_contact_search_detail_message_item)|ConstraintLayout  → divider、nameTv、timestampTv、contentTv|— / —|1|
|[chat_contact_search_result_item](02-xingye-ui-atlas.html#chat_contact_search_result_item)|ConstraintLayout  → groupStoryAvatarView、stackingAvatarView、guideline、topContentLeftLayout、slotTagTv、contentTv|maskView / —|3|
|[chat_contact_sub_tab_layout](02-xingye-ui-atlas.html#chat_contact_sub_tab_layout)|FrameLayout  → text1、badge|badge / —|0|
|[chat_conversation_benefit_level_info_item](02-xingye-ui-atlas.html#chat_conversation_benefit_level_info_item)|ConstraintLayout  → level_title、divider、benefit_title、benefit_locked_icon|benefit_locked_icon / —|1|
|[chat_conversation_generated_media_message_item](02-xingye-ui-atlas.html#chat_conversation_generated_media_message_item)|ConstraintLayout  → mediaBubble|failureView、loadingView、loadingIndicator、successView、playIcon、aiMarkTv / —|10|
|[chat_crush_moment_tag_view](02-xingye-ui-atlas.html#chat_crush_moment_tag_view)|ConstraintLayout  → View、crushTagTv、crushArrowIv|— / —|35|
|[chat_detail_info_ai_card_create](02-xingye-ui-atlas.html#chat_detail_info_ai_card_create)|FrameLayout  → LinearLayout、ImageView|— / —|0|
|[chat_detail_info_ai_card_item](02-xingye-ui-atlas.html#chat_detail_info_ai_card_item)|SimpleCardView  → title、status|— / —|6|
|[chat_detail_info_ai_card_more_item](02-xingye-ui-atlas.html#chat_detail_info_ai_card_more_item)|FrameLayout  → ImageView|— / —|0|
|[chat_detail_narration_prologue_view](02-xingye-ui-atlas.html#chat_detail_narration_prologue_view)|ConstraintLayout  → avatarView、msgTv|— / —|0|
|[chat_detail_npc_prologue_view](02-xingye-ui-atlas.html#chat_detail_npc_prologue_view)|ConstraintLayout  → avatarView、msgTv、voiceTopBar|— / —|24|
|[chat_detail_user_prologue_view](02-xingye-ui-atlas.html#chat_detail_user_prologue_view)|ConstraintLayout  → avatarView、emojiIv、messageBubble|emojiIv / —|6|
|[chat_drop_card_message_item_v2](02-xingye-ui-atlas.html#chat_drop_card_message_item_v2)|ImpressionFrameLayout  → cardImg|— / —|0|
|[chat_easter_egg_fragment](02-xingye-ui-atlas.html#chat_easter_egg_fragment)|LinearLayout  → main_iv、action_btn、close_btn|— / —|1|
|[chat_entrance_dialog_item_layout](02-xingye-ui-atlas.html#chat_entrance_dialog_item_layout)|ConstraintLayout  → more、title、subTitle|— / —|0|
|[chat_entrance_dialog_layout](02-xingye-ui-atlas.html#chat_entrance_dialog_layout)|LinearLayout  → drag_icon、title、option_list|— / —|0|
|[chat_feedback_simple_npc_view](02-xingye-ui-atlas.html#chat_feedback_simple_npc_view)|ConstraintLayout  → avatar、avatar_selected、username|— / —|0|
|[chat_follow_guide](02-xingye-ui-atlas.html#chat_follow_guide)|ConstraintLayout  → guideFollowEntryIcon、guideFollowEntryTv|— / —|0|
|[chat_follow_list_empty](02-xingye-ui-atlas.html#chat_follow_list_empty)|ConstraintLayout  → emptyLyt|— / —|0|
|[chat_following_list_fragment](02-xingye-ui-atlas.html#chat_following_list_fragment)|ConstraintLayout  → recyclerView、skeletonView、retryLyt|— / —|0|
|[chat_full_screen_leading_layout](02-xingye-ui-atlas.html#chat_full_screen_leading_layout)|ConstraintLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[chat_full_settings_dynamic_setting_item](02-xingye-ui-atlas.html#chat_full_settings_dynamic_setting_item)|ConstraintLayout  → settingTitle、settingDesc、pricingIcon、pricingDesc、toggle|settingDesc、pricingIcon、pricingDesc / —|22|
|[chat_full_settings_fragment](02-xingye-ui-atlas.html#chat_full_settings_fragment)|ConstraintLayout  → fullSettingsBackBtn、fullSettingsTitleTv、topDivider、NestedScrollView|personaAddIcon、rowStreamOutput、streamOutputDescTv、sectionInteractionTitleTv、interactionSettingsContainer / —|22|
|[chat_function_list_item](02-xingye-ui-atlas.html#chat_function_list_item)|ConstraintLayout  → bgView、icon、red_dot、unread_count_badge、tag、text|unread_count_badge / —|12|
|[chat_function_page_item](02-xingye-ui-atlas.html#chat_function_page_item)|RecyclerView |— / —|0|
|[chat_gate_strategy_dialog](02-xingye-ui-atlas.html#chat_gate_strategy_dialog)|LinearLayout  → ConstraintLayout、closeTv|free_icon / —|4|
|[chat_gate_strategy_new_dialog](02-xingye-ui-atlas.html#chat_gate_strategy_new_dialog)|LinearLayout  → closeTv、scrollContent、FrameLayout、watchVideoBtn、diamondPrivilegeBtn、tipsTv|morePrivilegesBtn、free_icon、diamondPrivilegeBtn、tipsTv / —|11|
|[chat_gen_article_action_layout](02-xingye-ui-atlas.html#chat_gen_article_action_layout)|ConstraintLayout  → recentCheckIv、recentTv、checkClick、minTv、dV、selectTv|— / —|1|
|[chat_group_chat_speaker_list_item](02-xingye-ui-atlas.html#chat_group_chat_speaker_list_item)|FrameLayout  → avatarIv|— / —|0|
|[chat_group_chat_top_view](02-xingye-ui-atlas.html#chat_group_chat_top_view)|merge  → topMask、topBarDetailInfo、prTagView|comment_top_view、anonymousTextHintView / —|16|
|[chat_group_detail_fragment](02-xingye-ui-atlas.html#chat_group_detail_fragment)|ConstraintLayout  → status_bar_bias、close_ic、status_view|group_tag / —|2|
|[chat_group_detail_member_list_item](02-xingye-ui-atlas.html#chat_group_detail_member_list_item)|ConstraintLayout  → avatarView、ImageView、ImageView、mainHostTv、nameTv|— / —|2|
|[chat_group_detail_relation_view](02-xingye-ui-atlas.html#chat_group_detail_relation_view)|ConstraintLayout  → relationView|— / —|0|
|[chat_group_member_narration_prologue_view](02-xingye-ui-atlas.html#chat_group_member_narration_prologue_view)|ConstraintLayout  → avatarView、msgTv|— / —|0|
|[chat_group_member_prologue_view](02-xingye-ui-atlas.html#chat_group_member_prologue_view)|ConstraintLayout  → avatarView、emojiIv、bubble、voiceTopBar、voiceBarCorner|emojiIv / —|41|
|[chat_group_member_user_prologue_view](02-xingye-ui-atlas.html#chat_group_member_user_prologue_view)|ConstraintLayout  → avatarView、msgTv|— / —|0|
|[chat_group_npc_container_fragment](02-xingye-ui-atlas.html#chat_group_npc_container_fragment)|ConstraintLayout  → tabLayout、limit_title_tv、backBtn、viewPager、loadingLyt|limit_title_tv / —|1|
|[chat_group_npc_list_fragment](02-xingye-ui-atlas.html#chat_group_npc_list_fragment)|ConstraintLayout  → smartRefreshLyt、buttonView、createBtn、createCountTv|— / —|3|
|[chat_group_npc_list_item_layout](02-xingye-ui-atlas.html#chat_group_npc_list_item_layout)|ConstraintLayout  → stackingAvatarView、topContentLeftLayout、timestampTv、contentTv、guideView|levelView、statusTv、guideView / —|2|
|[chat_group_page_v2](02-xingye-ui-atlas.html#chat_group_page_v2)|ChatBlockTouchConstraintLayout  → chatBgIv、scrollContainer、topView|toNewMsgBtn / —|1|
|[chat_group_view_bottom_bar_layout](02-xingye-ui-atlas.html#chat_group_view_bottom_bar_layout)|merge  → syncAsideLyt、recommendPanel、functionPanel、placeholder、bottomBarrier、inputContainer|syncAsideLyt、recommendPanel、debugPageTagTV、chat_shadow_bg、userTalkIc、expandTextBtn、red_dot / functionPanel|69|
|[chat_in_app_notice_bar](02-xingye-ui-atlas.html#chat_in_app_notice_bar)|merge  → avatarIv、npcNameTv、msgTv、timestampTv|— / —|0|
|[chat_introduction_aside_message_item_v2](02-xingye-ui-atlas.html#chat_introduction_aside_message_item_v2)|ImpressionFrameLayout  → bubble|intro_video_thumbnail / —|16|
|[chat_layout_player](02-xingye-ui-atlas.html#chat_layout_player)|ReleasePlayerView |video_player / —|0|
|[chat_layout_player_v2](02-xingye-ui-atlas.html#chat_layout_player_v2)|WeaverPlayerView |— / —|3|
|[chat_level_dialog](02-xingye-ui-atlas.html#chat_level_dialog)|ConstraintLayout  → title、close、content|— / —|0|
|[chat_link_input_view](02-xingye-ui-atlas.html#chat_link_input_view)|FrameLayout  → ConstraintLayout|— / —|0|
|[chat_load_more_message_item](02-xingye-ui-atlas.html#chat_load_more_message_item)|FrameLayout |— / —|0|
|[chat_long_input_dialog](02-xingye-ui-atlas.html#chat_long_input_dialog)|FrameLayout  → panelView|— / —|0|
|[chat_long_input_view](02-xingye-ui-atlas.html#chat_long_input_view)|ConstraintLayout  → longInputIv、longInputEdt、longInputSendTv|— / —|0|
|[chat_magic_message_item](02-xingye-ui-atlas.html#chat_magic_message_item)|ConstraintLayout  → selectView、magicContent|selectView、magicOperationBar、magicContinueLoading、magicFallback / —|23|
|[chat_magic_native_message](02-xingye-ui-atlas.html#chat_magic_native_message)|FrameLayout  → magicNativeBubble、magicNativeVoice|— / —|29|
|[chat_markdown_activity](02-xingye-ui-atlas.html#chat_markdown_activity)|LinearLayout  → emojiSwitch、bracketSwitch、editText、button、textView|— / —|0|
|[chat_memory_detail_container_fragment](02-xingye-ui-atlas.html#chat_memory_detail_container_fragment)|ConstraintLayout  → memoryDetailVp、memoryDetailTopBarLyt|— / —|2|
|[chat_memory_feed_fragment](02-xingye-ui-atlas.html#chat_memory_feed_fragment)|ConstraintLayout  → memoryBgIv、memoryBottomCover、memoryMsgLyt、memoryBottomMsgCover、memoryTopBarCover、memoryTopBarLyt|— / —|0|
|[chat_memory_info_layout](02-xingye-ui-atlas.html#chat_memory_info_layout)|ConstraintLayout  → memoryInfoBg、LinearLayout|— / —|10|
|[chat_memory_top_npc_info_view](02-xingye-ui-atlas.html#chat_memory_top_npc_info_view)|ConstraintLayout  → ConstraintLayout|— / —|10|
|[chat_message_unrecognizable](02-xingye-ui-atlas.html#chat_message_unrecognizable)|ImpressionConstraintLayout  → messageTv|— / —|0|
|[chat_model_charge_limit_free_price_view](02-xingye-ui-atlas.html#chat_model_charge_limit_free_price_view)|LinearLayout  → WeaverTextView、ImageView、priceTv|— / —|4|
|[chat_model_charge_price_view](02-xingye-ui-atlas.html#chat_model_charge_price_view)|LinearLayout  → iconIv、priceTv|— / —|4|
|[chat_model_select_view](02-xingye-ui-atlas.html#chat_model_select_view)|merge  → titleTv、descTv、selectIv、chargeBoxLayout|— / —|2|
|[chat_model_switch_dialog_fragment](02-xingye-ui-atlas.html#chat_model_switch_dialog_fragment)|ConstraintLayout  → tips_bubble、ad_img、container|tips_bubble / —|4|
|[chat_model_switch_guide](02-xingye-ui-atlas.html#chat_model_switch_guide)|FrameLayout  → bgImage、mask、thinkingGuideView、entryBubbleView|— / —|3|
|[chat_model_switch_item](02-xingye-ui-atlas.html#chat_model_switch_item)|ImpressionConstraintLayout  → modelView|— / —|0|
|[chat_model_switch_v2_card](02-xingye-ui-atlas.html#chat_model_switch_v2_card)|ConstraintLayout  → limitCounterView、iconIv、nameTv、newDotIv、titleTagsContainer、priceIv|limitCounterView、iconIv、newDotIv、titleTagsContainer、tagsContainer / —|23|
|[chat_model_switch_v2_dialog_fragment](02-xingye-ui-atlas.html#chat_model_switch_v2_dialog_fragment)|ConstraintLayout  → View、titleTv、introIv、helpIv、subtitleTv、statusView|introIv、divider、globalSwitch / —|23|
|[chat_model_thinking](02-xingye-ui-atlas.html#chat_model_thinking)|ConstraintLayout  → animView、thinkingContentView、blingView、loadingLottieView、bottomHintTv|blingView / —|8|
|[chat_model_unavailable_dialog](02-xingye-ui-atlas.html#chat_model_unavailable_dialog)|FrameLayout  → mainContainer|topButton、dontAskAgainRow / —|5|
|[chat_more_apps_grid_item](02-xingye-ui-atlas.html#chat_more_apps_grid_item)|ConstraintLayout  → icon、redDot、badgeText、name|redDot、badgeText / —|8|
|[chat_more_apps_layout](02-xingye-ui-atlas.html#chat_more_apps_layout)|ConstraintLayout  → text_view_title、tabLayout、viewPager、buttonClose|— / —|0|
|[chat_multi_image_view](02-xingye-ui-atlas.html#chat_multi_image_view)|FrameLayout  → imageRecyclerView|— / —|2|
|[chat_multi_memory_input_dialog](02-xingye-ui-atlas.html#chat_multi_memory_input_dialog)|ConstraintLayout  → title、close_button、input、post_to_comment_layout、submit|— / —|3|
|[chat_multi_select_bottom_memory_view](02-xingye-ui-atlas.html#chat_multi_select_bottom_memory_view)|ConstraintLayout  → selectCountTv、createBtn|— / —|1|
|[chat_multi_select_bottom_notebook_view](02-xingye-ui-atlas.html#chat_multi_select_bottom_notebook_view)|ConstraintLayout  → View、pickedTv、divider、minTv、confirmBtn|— / —|1|
|[chat_multi_select_bottom_share_view](02-xingye-ui-atlas.html#chat_multi_select_bottom_share_view)|ConstraintLayout  → share_btn、generate_img_btn、share_to_comment|— / —|5|
|[chat_multi_select_bottom_video_view](02-xingye-ui-atlas.html#chat_multi_select_bottom_video_view)|ConstraintLayout  → addUserMessageLyt、divider、selectCountTv、createBtn|— / —|5|
|[chat_multi_select_v2](02-xingye-ui-atlas.html#chat_multi_select_v2)|FrameLayout  → chatBgIv、View、ConstraintLayout|debugTitle、emptyPlaceholderBubble、batchSelectLayout / —|3|
|[chat_narration_message_item_v2](02-xingye-ui-atlas.html#chat_narration_message_item_v2)|ImpressionFrameLayout  → bubble|— / —|1|
|[chat_novel_detail_page](02-xingye-ui-atlas.html#chat_novel_detail_page)|ConstraintLayout  → exitBtn、titleTv、FixedFadingBottomEdgeNestedScrollView|— / —|0|
|[chat_npc_follow_fragment](02-xingye-ui-atlas.html#chat_npc_follow_fragment)|ConstraintLayout  → followTopBarLyt、followTabLyt、followVp|— / —|0|
|[chat_npc_follow_item](02-xingye-ui-atlas.html#chat_npc_follow_item)|ConstraintLayout  → avatarIv、nameTv、chattedIv、descTv、followBtn|— / —|3|
|[chat_npc_follow_list_fragment](02-xingye-ui-atlas.html#chat_npc_follow_list_fragment)|FrameLayout  → smartRefreshLyt|— / —|0|
|[chat_npc_follow_tab_layout](02-xingye-ui-atlas.html#chat_npc_follow_tab_layout)|FrameLayout  → text1|— / —|0|
|[chat_npc_followed_by_user_list_fragment](02-xingye-ui-atlas.html#chat_npc_followed_by_user_list_fragment)|LinearLayoutCompat  → title_bar、smartRefreshLyt|— / —|0|
|[chat_npc_moment_view](02-xingye-ui-atlas.html#chat_npc_moment_view)|merge  → bottomButtonContainer、settingContainer、prologueContentBg、prologueContentTv、placeHolder、contentTopGuideline|bottomButtonContainer、skipMomentBtn、skipVideoBgBtn、shareBtn、downloadBtn、settingContainer、prologueContentBg / prologueContentTv|26|
|[chat_npc_skill_tips_dialog_fragment_layout](02-xingye-ui-atlas.html#chat_npc_skill_tips_dialog_fragment_layout)|ConstraintLayout  → commonDialogDim、ConstraintLayout|— / —|0|
|[chat_npc_star_chain_card_view](02-xingye-ui-atlas.html#chat_npc_star_chain_card_view)|merge  → card_base、to_set_card|— / —|4|
|[chat_npc_star_chain_dialog](02-xingye-ui-atlas.html#chat_npc_star_chain_dialog)|FrameLayout  → popup|— / —|0|
|[chat_npc_star_chain_entrance_view](02-xingye-ui-atlas.html#chat_npc_star_chain_entrance_view)|merge  → icon、entrance_text、entrance_icon、hint_text、star_chain_value、progress|hint_text / —|0|
|[chat_npc_star_chain_preview_view](02-xingye-ui-atlas.html#chat_npc_star_chain_preview_view)|ConstraintLayout  → icon、star_chain_value、progress、desc_text、desc_icon、desc_info_click_area|— / —|0|
|[chat_npc_star_chain_reward_item](02-xingye-ui-atlas.html#chat_npc_star_chain_reward_item)|FrameLayout  → View、reward_text、divider|— / —|0|
|[chat_npc_star_chain_rule_dialog](02-xingye-ui-atlas.html#chat_npc_star_chain_rule_dialog)|ConstraintLayout  → title、closeBtn、info_title1、info_desc1_1、info_desc1_2、info_desc1_3|— / —|0|
|[chat_npc_video_creation_guide](02-xingye-ui-atlas.html#chat_npc_video_creation_guide)|LinearLayout  → View、guideArtwork、WeaverTextView、WeaverTextView、tryButton|— / —|0|
|[chat_npc_video_guide_artwork](02-xingye-ui-atlas.html#chat_npc_video_guide_artwork)|ConstraintLayout  → ImageView、npcImageContainer、ImageView|— / —|0|
|[chat_options_layout](02-xingye-ui-atlas.html#chat_options_layout)|LinearLayoutCompat |options_container / —|0|
|[chat_pag_dialog_fragment_layout](02-xingye-ui-atlas.html#chat_pag_dialog_fragment_layout)|FrameLayout |— / —|0|
|[chat_page_background_view_v2](02-xingye-ui-atlas.html#chat_page_background_view_v2)|ConstraintLayout  → videoContainer、chatBgIv、shadowView、ai_mark|— / —|3|
|[chat_page_container](02-xingye-ui-atlas.html#chat_page_container)|CommonStatusView  → fragmentContainer|— / —|0|
|[chat_page_with_bg_v2](02-xingye-ui-atlas.html#chat_page_with_bg_v2)|ChatBlockTouchConstraintLayout  → background、scrollContainer、phaseUpgradeAnimView、main_sub_tab_barriar、topMask、topView|toNewMsgBtn、phaseUpgradeAnimView、npcStatusEntryBtn、npcStatusEntryEmoji、bgControllerView、videoPrTagView / —|14|
|[chat_pattern_item](02-xingye-ui-atlas.html#chat_pattern_item)|ConstraintLayout  → bubble_show_container、vipProIcon、patten_name、click_view|selected_group / —|3|
|[chat_pattern_list_fragment](02-xingye-ui-atlas.html#chat_pattern_list_fragment)|ConstraintLayout  → background_img、header_resource、topMask、header_container、voiceDivider、aiDivider|confirm_loadingBtn、cancel_loadingBtn、vip_icon / —|12|
|[chat_phase_failure_dialog_fragment](02-xingye-ui-atlas.html#chat_phase_failure_dialog_fragment)|LinearLayout  → LinearLayout|— / —|0|
|[chat_phase_info_view](02-xingye-ui-atlas.html#chat_phase_info_view)|ConstraintLayout  → progressSection、scoreDeltaView|ConstraintLayout、phaseNameCollapseTv、phaseScoreCollapseView、expandBtn、phaseProgressView、phaseNameExpandTv、phaseScoreExpandView、collapseBtn、phaseRoundTv、scoreDeltaView / —|35|
|[chat_phase_success_dialog_fragment](02-xingye-ui-atlas.html#chat_phase_success_dialog_fragment)|ConstraintLayout  → ImageView、titleTv、introScrollView、loadFailedTv、loadingLottieView、reLoadTv|— / reLoadTv、nextTv|14|
|[chat_placeholder_message_item](02-xingye-ui-atlas.html#chat_placeholder_message_item)|View |— / —|0|
|[chat_pr_tag_view](02-xingye-ui-atlas.html#chat_pr_tag_view)|merge  → WeaverTextView|— / —|0|
|[chat_preference_dialog_item](02-xingye-ui-atlas.html#chat_preference_dialog_item)|ConstraintLayout  → selection、title、subTitle|— / —|4|
|[chat_preference_dialog_selection](02-xingye-ui-atlas.html#chat_preference_dialog_selection)|ConstraintLayout  → title、close、content|— / —|0|
|[chat_preview_dialog_mode_switch](02-xingye-ui-atlas.html#chat_preview_dialog_mode_switch)|ConstraintLayout  → title、cancel、confirm、status_view|— / —|3|
|[chat_preview_item_mode_switch](02-xingye-ui-atlas.html#chat_preview_item_mode_switch)|ConstraintLayout  → checkbox、mode_title、recommend_flag、mode_desc|— / —|3|
|[chat_preview_page](02-xingye-ui-atlas.html#chat_preview_page)|ChatBlockTouchConstraintLayout  → chatBgIv、scrollContainer、topMask、topView|toNewMsgBtn / —|1|
|[chat_preview_view_title](02-xingye-ui-atlas.html#chat_preview_view_title)|ConstraintLayout  → closeIv、restartIv、preferenceDescTv|— / —|1|
|[chat_prompt_fragment_layout](02-xingye-ui-atlas.html#chat_prompt_fragment_layout)|ConstraintLayout  → titleBar、scrollCt|— / —|6|
|[chat_quick_action_item_view](02-xingye-ui-atlas.html#chat_quick_action_item_view)|merge  → quickActionIcon、quickActionLoading|quickActionLoading / —|2|
|[chat_rating_dialog](02-xingye-ui-atlas.html#chat_rating_dialog)|LinearLayout  → ImageView、WeaverTextView、sub_title、rating、View、LinearLayout|— / —|2|
|[chat_recommend_list_item](02-xingye-ui-atlas.html#chat_recommend_list_item)|FrameLayout  → rootLyt|— / —|2|
|[chat_recommend_list_loading_item](02-xingye-ui-atlas.html#chat_recommend_list_loading_item)|FrameLayout  → rootLyt|— / —|1|
|[chat_recommend_list_narration_item](02-xingye-ui-atlas.html#chat_recommend_list_narration_item)|FrameLayout  → rootLyt|— / —|2|
|[chat_recommend_list_new_item](02-xingye-ui-atlas.html#chat_recommend_list_new_item)|FrameLayout  → rootLyt|— / —|0|
|[chat_recommend_page_item](02-xingye-ui-atlas.html#chat_recommend_page_item)|ConstraintLayout  → recommendPagerView|— / —|0|
|[chat_recommend_pager_lyt](02-xingye-ui-atlas.html#chat_recommend_pager_lyt)|merge  → recyclerView、retry|retry / —|6|
|[chat_recommend_placeholder_list_item](02-xingye-ui-atlas.html#chat_recommend_placeholder_list_item)|FrameLayout  → rootLyt|— / —|1|
|[chat_recommend_talkie_plus_list_item](02-xingye-ui-atlas.html#chat_recommend_talkie_plus_list_item)|ConstraintLayout  → rootLyt、free、vipDiscountContainer|— / —|4|
|[chat_rephrase_dialog_fragment](02-xingye-ui-atlas.html#chat_rephrase_dialog_fragment)|FrameLayout  → content_container|cardEntry / —|11|
|[chat_rephrase_input_fragment](02-xingye-ui-atlas.html#chat_rephrase_input_fragment)|FrameLayout  → feedbackLyt|left_count / —|5|
|[chat_rephrase_list_item](02-xingye-ui-atlas.html#chat_rephrase_list_item)|FrameLayout  → rootLyt|choseMarkIv / —|1|
|[chat_rephrase_list_loading_item](02-xingye-ui-atlas.html#chat_rephrase_list_loading_item)|FrameLayout  → rootLyt|— / —|1|
|[chat_rephrase_list_sensitive_item](02-xingye-ui-atlas.html#chat_rephrase_list_sensitive_item)|FrameLayout  → rootLyt|— / —|0|
|[chat_rephrase_page_item](02-xingye-ui-atlas.html#chat_rephrase_page_item)|ConstraintLayout  → recyclerView|— / —|0|
|[chat_restart_divider_item_v2](02-xingye-ui-atlas.html#chat_restart_divider_item_v2)|ConstraintLayout  → divider_line_left、divider_line_right、bubble|— / —|0|
|[chat_satisfaction_dialog](02-xingye-ui-atlas.html#chat_satisfaction_dialog)|FrameLayout  → CoordinatorLayout|— / —|0|
|[chat_search_result_view](02-xingye-ui-atlas.html#chat_search_result_view)|LinearLayout  → search_title、resultContainer|resultContainer / —|2|
|[chat_settings_row_status_entry](02-xingye-ui-atlas.html#chat_settings_row_status_entry)|ConstraintLayout  → rowLabelTv、rowSubTv、rowArrow|— / —|0|
|[chat_settings_row_toggle](02-xingye-ui-atlas.html#chat_settings_row_toggle)|ConstraintLayout  → rowLabelTv、rowSwitch|— / —|0|
|[chat_settings_row_volume](02-xingye-ui-atlas.html#chat_settings_row_volume)|ConstraintLayout  → rowLabelTv、rowSeekBar|— / —|0|
|[chat_share_layout](02-xingye-ui-atlas.html#chat_share_layout)|ConstraintLayout  → conversationShareBgIv、conversationShareHeaderLyt、conversationShareRv、conversationShareEmptyTv、conversationShareEmptyTv1、watermarkView|conversationShareEmptyTv / —|30|
|[chat_side_bar_go_on_reply_guide_layout](02-xingye-ui-atlas.html#chat_side_bar_go_on_reply_guide_layout)|FrameLayout  → tvTip|tvTip / —|1|
|[chat_slot_create_activity](02-xingye-ui-atlas.html#chat_slot_create_activity)|ConstraintLayout  → bgIv、mainColorView、View、closeBtn、titleTv、bottomSection|— / —|5|
|[chat_slot_detail_activity](02-xingye-ui-atlas.html#chat_slot_detail_activity)|FrameLayout  → statusView、closeBtn、titleTv|— / —|2|
|[chat_slot_function_entry_layout](02-xingye-ui-atlas.html#chat_slot_function_entry_layout)|merge  → textView、View、ImageView|— / —|0|
|[chat_slot_guide_dialog](02-xingye-ui-atlas.html#chat_slot_guide_dialog)|ConstraintLayout  → View、image、desc、confirmBtn|— / —|0|
|[chat_slot_info_view](02-xingye-ui-atlas.html#chat_slot_info_view)|merge  → headerSectionView、infoSectionView|— / —|4|
|[chat_slot_list_activity](02-xingye-ui-atlas.html#chat_slot_list_activity)|ConstraintLayout  → pagBgView、closeBtn、helpBtn、gradientTitle、countTv、statusView|— / —|2|
|[chat_slot_list_locked_item](02-xingye-ui-atlas.html#chat_slot_list_locked_item)|ImpressionFrameLayout  → RoundedConstraintLayout|— / —|0|
|[chat_slot_list_unlocked_item](02-xingye-ui-atlas.html#chat_slot_list_unlocked_item)|ImpressionFrameLayout  → RoundedConstraintLayout|— / —|0|
|[chat_slot_mark_item_v2](02-xingye-ui-atlas.html#chat_slot_mark_item_v2)|FrameLayout  → markTv|— / —|1|
|[chat_special_aside_message_item_v2](02-xingye-ui-atlas.html#chat_special_aside_message_item_v2)|ImpressionFrameLayout  → bubble|asideTitle、buttonLayout / —|6|
|[chat_storage_fragment](02-xingye-ui-atlas.html#chat_storage_fragment)|ConstraintLayout  → closeIv、titleTv、infoIv、statusView|— / —|1|
|[chat_storage_hint_item](02-xingye-ui-atlas.html#chat_storage_hint_item)|WeaverTextView |— / —|0|
|[chat_storage_level_item](02-xingye-ui-atlas.html#chat_storage_level_item)|RoundCornerConstraintLayout  → bgIv、levelNameTv、WeaverTextView、levelDaysTv、WeaverTextView、activeTv|— / —|2|
|[chat_story_achieve_list_fragment](02-xingye-ui-atlas.html#chat_story_achieve_list_fragment)|ConstraintLayout  → topBarLyt、smartRefreshLyt|— / —|0|
|[chat_story_achievement_anim_view](02-xingye-ui-atlas.html#chat_story_achievement_anim_view)|FrameLayout  → dimBgView、ovalIv、animIv、textView|— / —|7|
|[chat_story_achievement_card_view](02-xingye-ui-atlas.html#chat_story_achievement_card_view)|ConstraintLayout  → titleTv、timestampTv、View、FrameLayout|— / —|6|
|[chat_story_detail_fragment](02-xingye-ui-atlas.html#chat_story_detail_fragment)|ConstraintLayout  → status_bar_bias、chat_bg_view、close_btn、report_btn、status_view|— / —|4|
|[chat_story_entry_item_v2](02-xingye-ui-atlas.html#chat_story_entry_item_v2)|ImpressionFrameLayout  → bubble|— / —|0|
|[chat_story_info_fragment](02-xingye-ui-atlas.html#chat_story_info_fragment)|NestedScrollView  → LinearLayout|storyNovelEntryTv、noPrologueTv、creator_info_card / —|6|
|[chat_story_page_layout](02-xingye-ui-atlas.html#chat_story_page_layout)|ChatBlockTouchConstraintLayout  → bg_color_view、background、topMask、scrollContainer、topView|toNewMsgBtn / —|0|
|[chat_story_target_fragment](02-xingye-ui-atlas.html#chat_story_target_fragment)|NestedScrollView  → bottomSheet|— / —|0|
|[chat_subscribe_list_item_layout](02-xingye-ui-atlas.html#chat_subscribe_list_item_layout)|ConstraintLayout  → avatar、name、subscriber_num_tv、subscribe_btn|— / —|7|
|[chat_sug_item_layout](02-xingye-ui-atlas.html#chat_sug_item_layout)|ConstraintLayout  → icon、text|icon / —|2|
|[chat_test_item](02-xingye-ui-atlas.html#chat_test_item)|ConstraintLayout  → WeaverTextView|— / —|0|
|[chat_thinking_view](02-xingye-ui-atlas.html#chat_thinking_view)|ConstraintLayout  → titleTv、arrowIv、thinkingTv、divider|— / —|4|
|[chat_thinking_voice_view](02-xingye-ui-atlas.html#chat_thinking_voice_view)|merge  → voiceBubbleLottie、playBtn、playingLottieBtn、loadingBtn|playingLottieBtn / —|10|
|[chat_timeline_item_v2](02-xingye-ui-atlas.html#chat_timeline_item_v2)|FrameLayout  → timeTv|— / —|1|
|[chat_top_ad_tag_viewholder](02-xingye-ui-atlas.html#chat_top_ad_tag_viewholder)|NativeAdView |— / —|0|
|[chat_top_collapse_tag_viewholder](02-xingye-ui-atlas.html#chat_top_collapse_tag_viewholder)|FrameLayout  → iconIv|— / —|0|
|[chat_top_expand_tag_viewholder](02-xingye-ui-atlas.html#chat_top_expand_tag_viewholder)|FrameLayout  → iconIv|— / —|0|
|[chat_top_func_tag_viewholder](02-xingye-ui-atlas.html#chat_top_func_tag_viewholder)|LinearLayout  → iconIv、topCardEntryTv、freeChangeUsageHintBadge|freeChangeUsageHintBadge / —|8|
|[chat_top_operation_tag_viewholder](02-xingye-ui-atlas.html#chat_top_operation_tag_viewholder)|LinearLayout  → tagIconIv、operationTagAdTv、operationTagDivider、operationTagContentTv|— / —|3|
|[chat_top_tag_author_item_layout](02-xingye-ui-atlas.html#chat_top_tag_author_item_layout)|ConstraintLayout  → contentTv、operation_area|anchor_subscribe_btn、subscribe_tv、subscribe_btn_anim / —|19|
|[chat_tx_world_city_fragment](02-xingye-ui-atlas.html#chat_tx_world_city_fragment)|LinearLayout  → txWorldNavigation、txWorldPager|txWorldInboxSpacer、txWorldMomentsBadge、txWorldGroupsBadge、txWorldAnchorTabs、txWorldCityBadge / —|9|
|[chat_tx_world_directory_fragment](02-xingye-ui-atlas.html#chat_tx_world_directory_fragment)|FrameLayout  → txWorldDirectoryList、txWorldDirectoryProgress、LinearLayout|txWorldDirectoryIllustration、txWorldDirectoryError、txWorldDirectoryRetry / —|27|
|[chat_tx_world_directory_header](02-xingye-ui-atlas.html#chat_tx_world_directory_header)|LinearLayout  → LinearLayout、FrameLayout|txWorldDirectoryManage / —|38|
|[chat_tx_world_directory_item](02-xingye-ui-atlas.html#chat_tx_world_directory_item)|LinearLayout  → txWorldItemAvatar、LinearLayout、txWorldItemBadge、WeaverTextView|txWorldItemBadge / —|0|
|[chat_tx_world_group_chat_fragment](02-xingye-ui-atlas.html#chat_tx_world_group_chat_fragment)|LinearLayout  → LinearLayout、FrameLayout、txWorldGroupBillingStatus、FrameLayout、txWorldGroupSuggestionPanel|txWorldGroupError、txWorldGroupBillingStatus、txWorldGroupSuggestionPanel、txWorldSuggestionLoading、txWorldSuggestionError、txWorldSuggestionRetry / —|25|
|[chat_tx_world_group_directory_item](02-xingye-ui-atlas.html#chat_tx_world_group_directory_item)|FrameLayout  → LinearLayout|— / —|11|
|[chat_tx_world_group_member_item](02-xingye-ui-atlas.html#chat_tx_world_group_member_item)|FrameLayout  → LinearLayout、View|— / —|3|
|[chat_tx_world_group_members_fragment](02-xingye-ui-atlas.html#chat_tx_world_group_members_fragment)|LinearLayout  → FrameLayout、overview、search、progress、error、retry|progress、error、retry、dissolve / —|6|
|[chat_tx_world_group_message_item](02-xingye-ui-atlas.html#chat_tx_world_group_message_item)|LinearLayout  → txWorldMessageDay、txWorldMessageRow|txWorldSystemMessageText / —|7|
|[chat_tx_world_introduction_dialog](02-xingye-ui-atlas.html#chat_tx_world_introduction_dialog)|FrameLayout  → txWorldIntroductionContent、txWorldIntroductionClose|— / —|0|
|[chat_tx_world_member_item](02-xingye-ui-atlas.html#chat_tx_world_member_item)|LinearLayout  → avatar、name、action|— / —|14|
|[chat_tx_world_member_sheet](02-xingye-ui-atlas.html#chat_tx_world_member_sheet)|LinearLayout  → View、title、description、input、categories、empty|input、categories、empty、confirm / —|14|
|[chat_tx_world_message_npc_bubble](02-xingye-ui-atlas.html#chat_tx_world_message_npc_bubble)|MessageBubbleLayout  → txWorldMessageText|— / —|7|
|[chat_tx_world_message_user_bubble](02-xingye-ui-atlas.html#chat_tx_world_message_user_bubble)|MessageBubbleLayout  → txWorldMessageText|— / —|7|
|[chat_tx_world_resident_detail_fragment](02-xingye-ui-atlas.html#chat_tx_world_resident_detail_fragment)|LinearLayout  → LinearLayout、ScrollView、txWorldResidentChat|txWorldResidentActivityTitle / —|3|
|[chat_tx_world_resident_directory_item](02-xingye-ui-atlas.html#chat_tx_world_resident_directory_item)|ConstraintLayout  → avatar、presence、detail、time、titleRow、stayRow|— / —|11|
|[chat_tx_world_root_fragment](02-xingye-ui-atlas.html#chat_tx_world_root_fragment)|FrameLayout |— / —|0|
|[chat_tx_world_state_fragment](02-xingye-ui-atlas.html#chat_tx_world_state_fragment)|LinearLayout  → ImageView、txWorldStateText|— / —|0|
|[chat_tx_world_suggestion_placeholder](02-xingye-ui-atlas.html#chat_tx_world_suggestion_placeholder)|ShimmerMultiLineLoadingView |— / —|0|
|[chat_user_backup_message_item_v2](02-xingye-ui-atlas.html#chat_user_backup_message_item_v2)|ImpressionFrameLayout  → messageLyt|— / —|0|
|[chat_user_follow_item](02-xingye-ui-atlas.html#chat_user_follow_item)|ConstraintLayout  → avatar_iv、name_tv、time_tv|— / —|0|
|[chat_user_matser_change_dialog](02-xingye-ui-atlas.html#chat_user_matser_change_dialog)|LinearLayout  → drag_line、ConstraintLayout|— / —|0|
|[chat_user_message_item_v2](02-xingye-ui-atlas.html#chat_user_message_item_v2)|ImpressionConstraintLayout  → senderAvatar、senderNameTv、selectView、messageLyt|senderAvatar、senderNameTv、selectView、emojiIv、image_mask、image_progress_bar / —|38|
|[chat_user_message_loading_item_v2](02-xingye-ui-atlas.html#chat_user_message_loading_item_v2)|FrameLayout  → messageLoadingLyt|— / —|0|
|[chat_user_risk_rest_dialog](02-xingye-ui-atlas.html#chat_user_risk_rest_dialog)|FrameLayout  → content|— / —|0|
|[chat_view_bottom_bar_layout](02-xingye-ui-atlas.html#chat_view_bottom_bar_layout)|merge  → syncAsideLyt、chatBottomActionsView、recommendPanel、functionPanel、emojiPanel、placeholder|syncAsideLyt、chatBottomActionsView、recommendPanel、emojiPanel、emojiPanelInnerView、attachmentContainer、memorySettingsEntry、red_dot_voice_call、expandTextBtn、emojiEntry、agent|128|
|[chat_view_bottom_recommend_layout](02-xingye-ui-atlas.html#chat_view_bottom_recommend_layout)|merge  → titleTv、benefitEntryIv、benefitEntryTv、benefitEntryHotZone、viewPager、guideline|cardEntry / —|15|
|[chat_view_draw_guide](02-xingye-ui-atlas.html#chat_view_draw_guide)|merge  → mask、ImageView、arrow、confirm、desc、decoration|— / —|0|
|[chat_view_floating_top_layout](02-xingye-ui-atlas.html#chat_view_floating_top_layout)|merge |— / —|0|
|[chat_view_promo_badge](02-xingye-ui-atlas.html#chat_view_promo_badge)|WeaverTextView |— / —|0|
|[chat_view_top_npc_info](02-xingye-ui-atlas.html#chat_view_top_npc_info)|merge  → topGuideline、topSection、tagListRv、npcStatusEntryView、phaseInfoView、bottom_section|iv_back、topQuickEntry2、topQuickEntry2Name、topQuickEntry2RedDot、topQuickEntry1、topQuickEntry1Name、topQuickEntry1RedDot、tagListRv、npcStatusEntryView、npcStatusEntryPenetrati|39|
|[chat_view_top_xing_ruo](02-xingye-ui-atlas.html#chat_view_top_xing_ruo)|merge  → topGuideline、topSection、anonymousTextHintView、dividerIv、prTagView|anonymousTextHintView、dividerIv / —|6|
|[chat_voice_call_free_time_pop](02-xingye-ui-atlas.html#chat_voice_call_free_time_pop)|merge  → img、title、content|— / —|0|
|[chat_voice_call_mode_item](02-xingye-ui-atlas.html#chat_voice_call_mode_item)|ConstraintLayout  → mode_img、title、subtitle、current_mode_tag|current_mode_tag / —|1|
|[chat_voice_call_mode_page_item](02-xingye-ui-atlas.html#chat_voice_call_mode_page_item)|FrameLayout  → recyclerView|— / —|0|
|[chat_voice_call_sleep_mode_charge_dialog](02-xingye-ui-atlas.html#chat_voice_call_sleep_mode_charge_dialog)|ConstraintLayout  → title、close_ic、remain_time_title、remain_time_content、remain_time_desc、per_price_title|remain_time_desc / —|0|
|[chat_voice_call_sleep_time_item](02-xingye-ui-atlas.html#chat_voice_call_sleep_time_item)|ConstraintLayout  → LinearLayout|— / —|1|
|[chat_voice_dialog_charge](02-xingye-ui-atlas.html#chat_voice_dialog_charge)|ConstraintLayout  → title、subtitle、balance、charge、auto_deduction_view、auto_deduction_switch|— / —|4|
|[chat_voice_input_dialog](02-xingye-ui-atlas.html#chat_voice_input_dialog)|ConstraintLayout  → maskView、voiceWaveView、bottomPressSection|— / —|1|
|[chat_voice_mode_change_dialog](02-xingye-ui-atlas.html#chat_voice_mode_change_dialog)|ConstraintLayout  → title、close_ic、mode_vp、indicator|indicator / —|0|
|[chat_voice_mode_select_activity](02-xingye-ui-atlas.html#chat_voice_mode_select_activity)|ConstraintLayout  → top_bar、mode_list_view|— / —|0|
|[chat_voice_mode_select_item](02-xingye-ui-atlas.html#chat_voice_mode_select_item)|ConstraintLayout  → voice_mode_select_bg_left_ic、voice_mode_select_bg_right_ic、mode_img、mode_name、mode_desc|— / —|0|
|[chat_voice_mode_select_popup_view](02-xingye-ui-atlas.html#chat_voice_mode_select_popup_view)|ConstraintLayout  → duration_avatar、duration_text、call_duration|— / —|0|
|[chat_voice_phone_call_activity](02-xingye-ui-atlas.html#chat_voice_phone_call_activity)|FrameLayout  → background、mask、mini_container、main_status_view、main_container、bottomInputLyt|mini_call_on_loading、mini_hangup_loading、npcAvatarIv、pre_call_on_loading、pre_call_ui、office_call_ui、need_clean_ui、need_clean_in_text_input、need_clean_in_voice_input、keybo|62|
|[chat_voice_sleep_mode_time_choose](02-xingye-ui-atlas.html#chat_voice_sleep_mode_time_choose)|ConstraintLayout  → title、close_ic、subtitle、time_choose_rv、confirm|— / —|0|
|[chat_xing_ruo_intro_message_item](02-xingye-ui-atlas.html#chat_xing_ruo_intro_message_item)|ConstraintLayout  → title、sub_title、divider、sug_title、sug_icon、sug_list|title / —|6|

### claim

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[claim_success_dialog_fragment](02-xingye-ui-atlas.html#claim_success_dialog_fragment)|LinearLayout  → LinearLayout、closeBtn|— / —|0|

### classic

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[classic_card_store_fragment](02-xingye-ui-atlas.html#classic_card_store_fragment)|ConstraintLayout  → filterBar、classicVp|— / —|3|

### common

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[common_about_me_layout](02-xingye-ui-atlas.html#common_about_me_layout)|merge  → nickNameItem、genderItem、whoamiItem|— / —|0|
|[common_ai_upload_consent](02-xingye-ui-atlas.html#common_ai_upload_consent)|LinearLayout  → consentCheck、consentText|— / —|1|
|[common_anonymous_bar_view](02-xingye-ui-atlas.html#common_anonymous_bar_view)|FrameLayout  → ConstraintLayout|— / —|0|
|[common_auto_optimize_button](02-xingye-ui-atlas.html#common_auto_optimize_button)|ConstraintLayout  → switchBtn、WeaverTextView|— / —|0|
|[common_bad_feedback_fragment](02-xingye-ui-atlas.html#common_bad_feedback_fragment)|ConstraintLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[common_block_activity](02-xingye-ui-atlas.html#common_block_activity)|ConstraintLayout  → iconIv、WeaverTextView|— / —|0|
|[common_bottom_selection_dialog](02-xingye-ui-atlas.html#common_bottom_selection_dialog)|ConstraintLayout |— / —|0|
|[common_branch_dialog_placeholder](02-xingye-ui-atlas.html#common_branch_dialog_placeholder)|LinearLayoutCompat  → View、View、View、View、View|— / —|0|
|[common_branch_dialog_selection](02-xingye-ui-atlas.html#common_branch_dialog_selection)|ConstraintLayout  → title、close、placeholder、retry_view、main_content_group、subtitle|skip / —|4|
|[common_card_dynamic_player_view](02-xingye-ui-atlas.html#common_card_dynamic_player_view)|FrameLayout  → dynamic_player|— / —|34|
|[common_card_entry_view](02-xingye-ui-atlas.html#common_card_entry_view)|merge  → memory_ground_btn、search_btn|— / —|0|
|[common_card_view](02-xingye-ui-atlas.html#common_card_view)|merge  → rarity_mask、content_container、decoration、card_rarity_mask、card_theme_name|rarity_mask、card_theme_name / —|34|
|[common_card_view_backend](02-xingye-ui-atlas.html#common_card_view_backend)|FrameLayout  → cardBlurView、View、NestedScrollView|backend / —|34|
|[common_chat_msg_exp_pop](02-xingye-ui-atlas.html#common_chat_msg_exp_pop)|FrameLayout  → View、tv_exp|— / —|0|
|[common_chat_voice_bubble](02-xingye-ui-atlas.html#common_chat_voice_bubble)|merge  → voiceTopBar、voiceBarCorner|— / —|17|
|[common_circular_process_bar](02-xingye-ui-atlas.html#common_circular_process_bar)|FrameLayout  → progress_bar、progress_text|— / —|0|
|[common_confirm_bottom_sheet_dialog_fragment](02-xingye-ui-atlas.html#common_confirm_bottom_sheet_dialog_fragment)|ConstraintLayout  → dragTitle、title、desc、confirm|— / —|0|
|[common_confirm_dialog](02-xingye-ui-atlas.html#common_confirm_dialog)|ConstraintLayout  → commonDialogDim、commonDialogContentLyt|— / —|2|
|[common_container_activity_lyt](02-xingye-ui-atlas.html#common_container_activity_lyt)|FrameLayout |— / —|0|
|[common_count_down_view](02-xingye-ui-atlas.html#common_count_down_view)|LinearLayout  → hh_view、mm_view、ss_view|— / —|2|
|[common_creator_info_card](02-xingye-ui-atlas.html#common_creator_info_card)|merge  → creator_info_title、creator_arrow、creator_avatar、creator_name、creator_npc_num、creator_npc_title|— / —|9|
|[common_dialog_desc](02-xingye-ui-atlas.html#common_dialog_desc)|ConstraintLayout  → title、close、content|— / —|0|
|[common_dialog_empty](02-xingye-ui-atlas.html#common_dialog_empty)|FrameLayout  → View、ConstraintLayout|— / —|0|
|[common_dialog_prologues_guide](02-xingye-ui-atlas.html#common_dialog_prologues_guide)|ConstraintLayout  → messageLyt、View、guideTv、guideConfirmTv|— / —|2|
|[common_edit_column_item](02-xingye-ui-atlas.html#common_edit_column_item)|merge  → arrow_icon、title、sub_title|— / —|0|
|[common_emoji_chat_item_layout](02-xingye-ui-atlas.html#common_emoji_chat_item_layout)|ConstraintLayout  → emojiImageView、badgeText|— / —|5|
|[common_emoji_chat_pan_layout](02-xingye-ui-atlas.html#common_emoji_chat_pan_layout)|merge  → emojiPanRoot、LinearLayout|packTabBarContainer / —|8|
|[common_emoji_suggest_view_layout](02-xingye-ui-atlas.html#common_emoji_suggest_view_layout)|merge  → emojiSuggestList|— / —|2|
|[common_emoji_zoom_in_pop_layout](02-xingye-ui-atlas.html#common_emoji_zoom_in_pop_layout)|ConstraintLayout  → contentLayout、bottomGuideArrow|— / —|0|
|[common_error_layout](02-xingye-ui-atlas.html#common_error_layout)|merge  → ImageView、WeaverTextView、errorRetryTv|— / —|0|
|[common_expandable_flex_box_expand_view](02-xingye-ui-atlas.html#common_expandable_flex_box_expand_view)|FrameLayout  → icon|— / —|0|
|[common_feedback_input_list_item](02-xingye-ui-atlas.html#common_feedback_input_list_item)|LinearLayout  → titleTv、scrollView|— / —|0|
|[common_feedback_list_item](02-xingye-ui-atlas.html#common_feedback_list_item)|WeaverTextView |— / —|0|
|[common_feedback_list_npc_item](02-xingye-ui-atlas.html#common_feedback_list_npc_item)|LinearLayoutCompat  → WeaverTextView、npc_list、scrollView|— / —|1|
|[common_feedback_normal_item](02-xingye-ui-atlas.html#common_feedback_normal_item)|FrameLayout  → icon、lottieView、text|lottieView / —|5|
|[common_feedback_normal_item_horizontal](02-xingye-ui-atlas.html#common_feedback_normal_item_horizontal)|FrameLayout  → icon、lottieView、text|lottieView / —|5|
|[common_feedback_simple_npc_view](02-xingye-ui-atlas.html#common_feedback_simple_npc_view)|ConstraintLayout  → avatar、avatar_selected、username|— / —|5|
|[common_feedback_title_list_item](02-xingye-ui-atlas.html#common_feedback_title_list_item)|LinearLayout  → WeaverTextView|— / —|0|
|[common_float_notification_layout](02-xingye-ui-atlas.html#common_float_notification_layout)|ConstraintLayout  → IconIv、LinearLayout|— / —|0|
|[common_fragment_coroutine](02-xingye-ui-atlas.html#common_fragment_coroutine)|FrameLayout |— / —|0|
|[common_fragment_empty](02-xingye-ui-atlas.html#common_fragment_empty)|View |— / —|0|
|[common_fragment_lazy](02-xingye-ui-atlas.html#common_fragment_lazy)|FrameLayout |— / —|0|
|[common_gender_preference_select_dialog](02-xingye-ui-atlas.html#common_gender_preference_select_dialog)|ConstraintLayout  → title、close、title_barrier、gender_container、bottom_container|— / —|3|
|[common_gender_preference_select_item](02-xingye-ui-atlas.html#common_gender_preference_select_item)|ConstraintLayout  → name|— / —|3|
|[common_gender_select_confirm_dialog](02-xingye-ui-atlas.html#common_gender_select_confirm_dialog)|ConstraintLayout  → title、close、title_barrier、gender_container、showGenderContainer、bottom_container|showGenderContainer / —|7|
|[common_gender_select_dialog](02-xingye-ui-atlas.html#common_gender_select_dialog)|ConstraintLayout  → title、subTitleTv、close、gender_container|— / —|1|
|[common_guide_popup_window](02-xingye-ui-atlas.html#common_guide_popup_window)|FrameLayout  → LinearLayout|— / —|0|
|[common_iap_product_item_view](02-xingye-ui-atlas.html#common_iap_product_item_view)|FrameLayout  → promo_container|product_name_tv、origin_price_tv、promo_hint_tv / —|19|
|[common_image_pager_view](02-xingye-ui-atlas.html#common_image_pager_view)|ConstraintLayout  → viewPager、tvImageCount、indicator|tvImageCount、indicator / —|9|
|[common_image_preview_foreground](02-xingye-ui-atlas.html#common_image_preview_foreground)|ConstraintLayout  → watermarkView、topMask、exit、View|— / —|2|
|[common_indicator_item](02-xingye-ui-atlas.html#common_indicator_item)|FrameLayout  → View|— / —|0|
|[common_infinite_loop_viewpager](02-xingye-ui-atlas.html#common_infinite_loop_viewpager)|merge  → viewPager、v_left、v_right|— / —|0|
|[common_info_bottom_dialog](02-xingye-ui-atlas.html#common_info_bottom_dialog)|DayNightConstraintLayout  → commonDialogDim、commonDialogContentLyt|— / —|3|
|[common_info_double_button_dialog](02-xingye-ui-atlas.html#common_info_double_button_dialog)|FrameLayout  → main_container|closeIc、no_more_cb、link_tv / —|10|
|[common_info_single_button_dialog](02-xingye-ui-atlas.html#common_info_single_button_dialog)|DayNightConstraintLayout  → close_btn、commonConfirmTitleTv、commonConfirmSubTitleTv、commonConfirmDiv、cancel_button|— / —|1|
|[common_info_single_button_scroll_dialog](02-xingye-ui-atlas.html#common_info_single_button_scroll_dialog)|DayNightMaxHeightConstraintLayout  → close_btn、commonConfirmTitleTv、commonConfirmSubTitleContainer、commonConfirmDiv、cancel_button|— / —|1|
|[common_info_triple_button_dialog](02-xingye-ui-atlas.html#common_info_triple_button_dialog)|DayNightConstraintLayout  → commonConfirmTitleTv、commonConfirmDiv、commonConfirmTopTv、commonConfirmDiv1、commonConfirmMidTv、commonConfirmDiv2|— / —|0|
|[common_input_dialog](02-xingye-ui-atlas.html#common_input_dialog)|FrameLayout  → input_container|confirm / —|2|
|[common_input_fragment](02-xingye-ui-atlas.html#common_input_fragment)|FrameLayout  → feedbackLyt|— / —|0|
|[common_layout_refresh_footer](02-xingye-ui-atlas.html#common_layout_refresh_footer)|merge  → loading、state|— / —|3|
|[common_level_tag_view](02-xingye-ui-atlas.html#common_level_tag_view)|merge  → level_icon、level_text|— / —|0|
|[common_list_empty_item](02-xingye-ui-atlas.html#common_list_empty_item)|LinearLayout  → common_empty_icon、commonListEmptyTv、extra_content_container、commonListExtraTv|commonListExtraTv / —|20|
|[common_list_empty_item_top](02-xingye-ui-atlas.html#common_list_empty_item_top)|LinearLayout  → ImageView、commonListEmptyTv|— / —|16|
|[common_list_item_layout](02-xingye-ui-atlas.html#common_list_item_layout)|ConstraintLayout  → groupStoryAvatarView、stackingAvatarView、topContentLeftLayout、timestampTv、contentTv|levelView、topTag、statusTv / —|0|
|[common_list_loading_layout](02-xingye-ui-atlas.html#common_list_loading_layout)|LinearLayout  → commonLoadingIv、commonLoadingTv|— / —|20|
|[common_list_multi_option_dialog](02-xingye-ui-atlas.html#common_list_multi_option_dialog)|ConstraintLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[common_list_no_more_items_layout](02-xingye-ui-atlas.html#common_list_no_more_items_layout)|LinearLayout  → WeaverTextView|— / —|0|
|[common_list_no_network_item](02-xingye-ui-atlas.html#common_list_no_network_item)|LinearLayout  → ImageView、commonListEmptyTv、commonRetryTv|— / —|0|
|[common_list_simpleitems_layout](02-xingye-ui-atlas.html#common_list_simpleitems_layout)|LinearLayout  → text|— / —|0|
|[common_list_status_layout](02-xingye-ui-atlas.html#common_list_status_layout)|FrameLayout  → loadingIcon、loadingText|— / —|3|
|[common_load_list_layout](02-xingye-ui-atlas.html#common_load_list_layout)|CommonStatusView  → smartRefreshLyt|— / —|0|
|[common_loading_dialog](02-xingye-ui-atlas.html#common_loading_dialog)|ConstraintLayout  → commonLoadingStub、commonLoadingIc、commonLoadingTv、commonSubtitleTv|commonSubtitleTv / —|5|
|[common_login_hint_bar](02-xingye-ui-atlas.html#common_login_hint_bar)|merge  → hintTv、loginBtn|— / —|0|
|[common_menu_item_layout](02-xingye-ui-atlas.html#common_menu_item_layout)|ConstraintLayout  → divider、container|divider、container_right、icon_right、lottieView / —|18|
|[common_modify_msg](02-xingye-ui-atlas.html#common_modify_msg)|ConstraintLayout  → text|— / —|0|
|[common_multi_selections_item_viewholder](02-xingye-ui-atlas.html#common_multi_selections_item_viewholder)|ConstraintLayout  → content、redDot|redDot / —|4|
|[common_multi_selections_panel_fragment](02-xingye-ui-atlas.html#common_multi_selections_panel_fragment)|ConstraintLayout  → commonDialogDim、commonDialogContentLyt|— / —|4|
|[common_no_data_status_action_layout](02-xingye-ui-atlas.html#common_no_data_status_action_layout)|LinearLayout  → action_btn|— / —|0|
|[common_not_interrupt_loading_view](02-xingye-ui-atlas.html#common_not_interrupt_loading_view)|LinearLayout  → loadingIcon、loading_text|— / —|20|
|[common_notice_dialog_time_interval](02-xingye-ui-atlas.html#common_notice_dialog_time_interval)|ConstraintLayout  → content、checked、divider、later、divider_vertical、confirm|— / —|1|
|[common_npc_relationship_basic_info](02-xingye-ui-atlas.html#common_npc_relationship_basic_info)|LinearLayout  → avatar、name|— / —|0|
|[common_npc_relationship_item](02-xingye-ui-atlas.html#common_npc_relationship_item)|ConstraintLayout  → relation_from、relation_and、relation_to、relation_is、relation_delete、relation_desc|— / —|2|
|[common_npc_selection_empty_vh](02-xingye-ui-atlas.html#common_npc_selection_empty_vh)|ConstraintLayout  → emptyLyt|— / —|0|
|[common_npc_selection_vh](02-xingye-ui-atlas.html#common_npc_selection_vh)|ConstraintLayout  → avatar、nameInfoLyt、small_title_tv、check|— / —|17|
|[common_npc_tag_view](02-xingye-ui-atlas.html#common_npc_tag_view)|NpcTagContainerView  → tagIconIv、tagTv、dividerIv、deleteIv|— / —|9|
|[common_num_badge_imageview](02-xingye-ui-atlas.html#common_num_badge_imageview)|ConstraintLayout  → image、textBadge|— / —|4|
|[common_operation_view](02-xingye-ui-atlas.html#common_operation_view)|ConstraintLayout  → operation_start、operation_end|— / —|6|
|[common_option_input_item](02-xingye-ui-atlas.html#common_option_input_item)|LinearLayout  → titleTv、scrollView|— / —|0|
|[common_option_list_item](02-xingye-ui-atlas.html#common_option_list_item)|WeaverTextView |— / —|0|
|[common_permission_info_dialog](02-xingye-ui-atlas.html#common_permission_info_dialog)|ConstraintLayout  → commonPermissionTitleTv、commonPermissionDescTv|— / —|0|
|[common_placeholder_item](02-xingye-ui-atlas.html#common_placeholder_item)|View |holder_view / —|0|
|[common_player_using_texture](02-xingye-ui-atlas.html#common_player_using_texture)|WeaverPlayerView |— / —|11|
|[common_plot_card_item](02-xingye-ui-atlas.html#common_plot_card_item)|ConstraintLayout  → card_cover、ConstraintLayout、prohibit_ic、plot_tag_view_stub|from_story、fromNovel / —|20|
|[common_plot_story_tag_view](02-xingye-ui-atlas.html#common_plot_story_tag_view)|LinearLayout  → story_lock_icon、story_divider、story_tag_tv、story_arrow|— / —|6|
|[common_plot_story_tag_view_stub](02-xingye-ui-atlas.html#common_plot_story_tag_view_stub)|FrameLayout  → story_tag_view|— / —|10|
|[common_popup_menu_layout](02-xingye-ui-atlas.html#common_popup_menu_layout)|LinearLayout |— / —|18|
|[common_preview_video_fragment](02-xingye-ui-atlas.html#common_preview_video_fragment)|FrameLayout  → ConstraintLayout|blockContainer / —|1|
|[common_privacy_hint_activity_layout](02-xingye-ui-atlas.html#common_privacy_hint_activity_layout)|ConstraintLayout  → request_permission_view|request_permission_view / —|1|
|[common_product_count_change_dialog](02-xingye-ui-atlas.html#common_product_count_change_dialog)|ConstraintLayout  → title_tv、product_count_change_container、commonConfirmDiv、commonConfirmMidDiv、cancel_button、confirm_button|— / —|2|
|[common_progress_dialog](02-xingye-ui-atlas.html#common_progress_dialog)|ConstraintLayout  → title、progress_bg、progress_text、divider、cancel_button|— / —|1|
|[common_push_leading_dialog](02-xingye-ui-atlas.html#common_push_leading_dialog)|ConstraintLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[common_retry_view](02-xingye-ui-atlas.html#common_retry_view)|LinearLayoutCompat  → retryImage、retryText、retryBtn|— / —|36|
|[common_rewards_entrance_card](02-xingye-ui-atlas.html#common_rewards_entrance_card)|merge  → common_card_decoration、common_card_title、common_card_action|— / —|0|
|[common_rewards_entrance_card_single](02-xingye-ui-atlas.html#common_rewards_entrance_card_single)|merge  → common_card_decoration、common_card_decoration_right、common_card_stroke、common_card_title、common_card_tag、common_card_action|common_card_stroke / —|0|
|[common_save_image_guide_layout](02-xingye-ui-atlas.html#common_save_image_guide_layout)|ConstraintLayout  → leftArrow、LinearLayout|— / —|0|
|[common_save_image_layout](02-xingye-ui-atlas.html#common_save_image_layout)|ConstraintLayout  → commentImage、waterMarkContainer|— / —|1|
|[common_screenshot_placeholder_fragment](02-xingye-ui-atlas.html#common_screenshot_placeholder_fragment)|FrameLayout |— / —|0|
|[common_search_similar_layout](02-xingye-ui-atlas.html#common_search_similar_layout)|FrameLayout  → fl_expand|fl_expand_content / —|8|
|[common_select_menu_expand_options](02-xingye-ui-atlas.html#common_select_menu_expand_options)|FrameLayout  → spinner|— / —|0|
|[common_select_menu_spinner_item](02-xingye-ui-atlas.html#common_select_menu_spinner_item)|FrameLayout  → avatar、text、arrow|— / —|5|
|[common_select_tag_item](02-xingye-ui-atlas.html#common_select_tag_item)|FrameLayout  → tagText|— / —|0|
|[common_selection_dialog](02-xingye-ui-atlas.html#common_selection_dialog)|ConstraintLayout  → title、subtitle、content|— / —|1|
|[common_selection_item_simple](02-xingye-ui-atlas.html#common_selection_item_simple)|CheckedTextView |— / —|2|
|[common_server_error_view](02-xingye-ui-atlas.html#common_server_error_view)|LinearLayoutCompat  → retryImage、retryText、retryBtn|— / —|0|
|[common_sexy_scrollable_indicator](02-xingye-ui-atlas.html#common_sexy_scrollable_indicator)|ScrollView  → container|— / —|0|
|[common_share_preview_image_bitmap](02-xingye-ui-atlas.html#common_share_preview_image_bitmap)|ConstraintLayout  → image、WeaverTextView、logo、text|— / —|2|
|[common_sketch_activity_layout](02-xingye-ui-atlas.html#common_sketch_activity_layout)|ConstraintLayout  → View、container、closeIv、countTv|— / —|6|
|[common_slide_bar_entrance_view](02-xingye-ui-atlas.html#common_slide_bar_entrance_view)|merge  → slideBarIv、redDotIv|redDotIv / —|2|
|[common_state_image_view_layout](02-xingye-ui-atlas.html#common_state_image_view_layout)|ConstraintLayout  → image_content、state_layout|state_icon_layout、state_progress_bar、state_icon、state_text / —|25|
|[common_statefull_image_view](02-xingye-ui-atlas.html#common_statefull_image_view)|merge  → image、progress_overlay、progress、retry、delete|progress_overlay、progress、retry / —|10|
|[common_status_view_layout](02-xingye-ui-atlas.html#common_status_view_layout)|merge  → empty_view、loading_view、retry_view|— / —|15|
|[common_tab_bar_page_layout](02-xingye-ui-atlas.html#common_tab_bar_page_layout)|ConstraintLayout  → top_bar、tab、viewPager、bottom_container|— / —|5|
|[common_teen_line_view](02-xingye-ui-atlas.html#common_teen_line_view)|ConstraintLayout  → autoTeenContentTv、desc|— / —|2|
|[common_title_layout](02-xingye-ui-atlas.html#common_title_layout)|ConstraintLayout  → title_bg、icon_lyt、title_name、titleSubNameLyt|title_icon_pag、titleSubNameLyt / —|10|
|[common_toast_layout](02-xingye-ui-atlas.html#common_toast_layout)|FrameLayout  → commonToastTv|— / —|0|
|[common_verify_dialog](02-xingye-ui-atlas.html#common_verify_dialog)|ConstraintLayout  → titleTv、closeIv、nameTv、contentTv、linkRv|— / —|0|
|[common_verify_link_item](02-xingye-ui-atlas.html#common_verify_link_item)|LinearLayout  → linkNameTv、View、ImageView|— / —|0|
|[common_view_player_surface](02-xingye-ui-atlas.html#common_view_player_surface)|merge  → player_view、cover|player_view / —|5|
|[common_view_player_texture](02-xingye-ui-atlas.html#common_view_player_texture)|merge  → player_view、cover|player_view / —|5|
|[common_view_sound_play_lite](02-xingye-ui-atlas.html#common_view_sound_play_lite)|merge  → playIc、errorIc、loadingIc、voicePlayingLottieBtn、textBarrier、loadingTv|errorIc、loadingIc、voicePlayingLottieBtn、loadingTv / —|12|
|[common_voice_bubble_layout](02-xingye-ui-atlas.html#common_voice_bubble_layout)|ConstraintLayout  → playIc、errorIc、loadingIc、voicePlayingLottieBtn、textBarrier、loadingTv|— / —|9|
|[common_voyage_iap_item](02-xingye-ui-atlas.html#common_voyage_iap_item)|FrameLayout  → content_container|top_tip、select_corner / —|7|
|[common_widgets_like_button](02-xingye-ui-atlas.html#common_widgets_like_button)|merge  → likeButton、likeCountTv|— / —|1|
|[common_ws_debug_item](02-xingye-ui-atlas.html#common_ws_debug_item)|ConstraintLayout  → title、message|— / —|3|
|[common_ws_debug_pannel](02-xingye-ui-atlas.html#common_ws_debug_pannel)|merge  → rv|— / —|3|

### contact

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[contact_search_activity](02-xingye-ui-atlas.html#contact_search_activity)|ConstraintLayout  → topBar、fragmentContainer|deleteIv / —|1|
|[contact_search_detail_activity](02-xingye-ui-atlas.html#contact_search_detail_activity)|ConstraintLayout  → backIv、topBarBgView、searchIv、searchEt、deleteIv、cancelBtn|deleteIv / —|8|
|[contact_search_detail_list_fragment](02-xingye-ui-atlas.html#contact_search_detail_list_fragment)|CommonStatusView  → recyclerView|— / —|0|
|[contact_search_empty_vh](02-xingye-ui-atlas.html#contact_search_empty_vh)|ConstraintLayout  → iconIv、commonListEmptyTv|— / —|0|
|[contact_search_result_fragment](02-xingye-ui-atlas.html#contact_search_result_fragment)|ConstraintLayout  → titleTv、subtitleTv、statusView|— / —|0|
|[contact_search_sqaure_fragment](02-xingye-ui-atlas.html#contact_search_sqaure_fragment)|ConstraintLayout  → titleTv、ImageView、cleanBtn、clearAllTv、clearDoneTv、searchHistoryContainer|— / —|3|
|[contact_search_sug_item](02-xingye-ui-atlas.html#contact_search_sug_item)|ConstraintLayout  → content、icon、icon_hot_view|icon / —|0|

### conversation

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[conversation_benefit_ad_fragment](02-xingye-ui-atlas.html#conversation_benefit_ad_fragment)|ConstraintLayout  → rootLyt|— / —|2|
|[conversation_benefit_card_diamond_item](02-xingye-ui-atlas.html#conversation_benefit_card_diamond_item)|LinearLayout  → LinearLayout、View、LinearLayout|— / —|5|
|[conversation_benefit_card_simple_item](02-xingye-ui-atlas.html#conversation_benefit_card_simple_item)|LinearLayout  → LinearLayout、View、LinearLayout|— / —|3|
|[conversation_benefit_card_vip_item](02-xingye-ui-atlas.html#conversation_benefit_card_vip_item)|FrameLayout  → cardRootLyt、promoTag|promoTag / —|6|
|[conversation_benefit_custom_layout](02-xingye-ui-atlas.html#conversation_benefit_custom_layout)|FrameLayout  → text1|— / —|0|
|[conversation_benefit_dialog_fragment](02-xingye-ui-atlas.html#conversation_benefit_dialog_fragment)|ConstraintLayout  → commonDialogDim、commonDialogContainer|vipProBg、levelBg、diamondBg、iapBg、adVideoBg、voyageBg、rewardsContainer、offerwallBannerLyt、benefitInviteEntrance、tabLayout、singleTabTitleTv、tabLayoutScrollTipIc / —|69|
|[conversation_benefit_dialog_fragment_diamond_ad](02-xingye-ui-atlas.html#conversation_benefit_dialog_fragment_diamond_ad)|ConstraintLayout  → commonDialogDim、commonDialogContainer|vipProBg、levelBg、diamondBg、iapBg、adVideoBg、voyageBg、rewardsContainer、offerwallBannerLyt、benefitInviteEntrance、tabLayout、singleTabTitleTv、tabLayoutScrollTipIc / —|69|
|[conversation_benefit_diamond_ad_fragment](02-xingye-ui-atlas.html#conversation_benefit_diamond_ad_fragment)|ConstraintLayout  → benefitCardRv|— / —|0|
|[conversation_benefit_diamond_pay_info_fragment](02-xingye-ui-atlas.html#conversation_benefit_diamond_pay_info_fragment)|ConstraintLayout  → rootLyt|— / —|3|
|[conversation_benefit_iap_diamond_fragment](02-xingye-ui-atlas.html#conversation_benefit_iap_diamond_fragment)|NestedScrollView  → rootLyt|— / —|2|
|[conversation_benefit_level_info_fragment](02-xingye-ui-atlas.html#conversation_benefit_level_info_fragment)|ConstraintLayout  → retry、infoLyt|retry、honor_level / —|13|
|[conversation_benefit_vip_pro_info_fragment](02-xingye-ui-atlas.html#conversation_benefit_vip_pro_info_fragment)|ConstraintLayout  → rootLyt|payTypeChoose、alipay_badge_container / —|12|
|[conversation_benefit_voyage_benefit_info_item](02-xingye-ui-atlas.html#conversation_benefit_voyage_benefit_info_item)|ConstraintLayout  → title|— / —|2|
|[conversation_benefit_voyage_info_fragment](02-xingye-ui-atlas.html#conversation_benefit_voyage_info_fragment)|FrameLayout  → statusView|— / —|2|

### crystal

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[crystal_fragment](02-xingye-ui-atlas.html#crystal_fragment)|ConstraintLayout  → info_iv、wallet_main_container、crystal_empty_container|wallet_main_container、crystal_empty_container / —|2|
|[crystal_record_item](02-xingye-ui-atlas.html#crystal_record_item)|ConstraintLayout  → transaction_record_item_title_tv、status、guide_line_top、guide_line_bottom、transaction_record_item_first_info、transaction_record_item_second_info|transaction_record_item_first_info_desc、transaction_record_item_amount_desc、transaction_record_item_amount_tv_refund / —|25|

### custom

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[custom_dialog](02-xingye-ui-atlas.html#custom_dialog)|RelativeLayout  → dialog_button|— / —|0|

### data

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[data_manager_option_item](02-xingye-ui-atlas.html#data_manager_option_item)|ConstraintLayout  → textTv、switchBtn|— / —|0|
|[data_manager_text_item](02-xingye-ui-atlas.html#data_manager_text_item)|ConstraintLayout  → textTv、action_text|action_text / —|0|

### debug

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[debug_clickable_text_item](02-xingye-ui-atlas.html#debug_clickable_text_item)|ConstraintLayout  → debugTextItemTitleTv|— / —|0|

### default

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[default_target_cover_layout](02-xingye-ui-atlas.html#default_target_cover_layout)|FrameLayout  → seeTargetImageTv|— / —|5|

### design

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[design_bottom_navigation_item](02-xingye-ui-atlas.html#design_bottom_navigation_item)|merge  → navigation_bar_item_icon_container、navigation_bar_item_labels_group|— / navigation_bar_item_large_label_view|0|
|[design_bottom_sheet_dialog](02-xingye-ui-atlas.html#design_bottom_sheet_dialog)|FrameLayout  → coordinator|— / —|0|
|[design_layout_snackbar](02-xingye-ui-atlas.html#design_layout_snackbar)|view |— / —|0|
|[design_layout_snackbar_include](02-xingye-ui-atlas.html#design_layout_snackbar_include)|view  → snackbar_text、snackbar_action|snackbar_action / —|0|
|[design_layout_tab_icon](02-xingye-ui-atlas.html#design_layout_tab_icon)|ImageView |— / —|0|
|[design_layout_tab_text](02-xingye-ui-atlas.html#design_layout_tab_text)|TextView |— / —|0|
|[design_menu_item_action_area](02-xingye-ui-atlas.html#design_menu_item_action_area)|FrameLayout |— / —|0|
|[design_navigation_item](02-xingye-ui-atlas.html#design_navigation_item)|NavigationMenuItemView |— / —|0|
|[design_navigation_item_header](02-xingye-ui-atlas.html#design_navigation_item_header)|LinearLayout |— / —|0|
|[design_navigation_item_separator](02-xingye-ui-atlas.html#design_navigation_item_separator)|FrameLayout  → View|— / —|0|
|[design_navigation_item_subheader](02-xingye-ui-atlas.html#design_navigation_item_subheader)|TextView |— / —|0|
|[design_navigation_menu](02-xingye-ui-atlas.html#design_navigation_menu)|NavigationMenuView |— / —|0|
|[design_navigation_menu_item](02-xingye-ui-atlas.html#design_navigation_menu_item)|merge  → design_menu_item_text、design_menu_item_action_area_stub|— / —|0|
|[design_text_input_end_icon](02-xingye-ui-atlas.html#design_text_input_end_icon)|CheckableImageButton |— / —|0|
|[design_text_input_start_icon](02-xingye-ui-atlas.html#design_text_input_start_icon)|CheckableImageButton |— / —|0|

### dev

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[dev_loading_view](02-xingye-ui-atlas.html#dev_loading_view)|TextView |— / —|0|

### dialog

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[dialog_gem_info_bottom_sheet](02-xingye-ui-atlas.html#dialog_gem_info_bottom_sheet)|ConstraintLayout  → flWebContainer、View、closeBtn|— / —|0|
|[dialog_web_bottom_sheet](02-xingye-ui-atlas.html#dialog_web_bottom_sheet)|ConstraintLayout  → flWebContainer|— / —|0|

### dt

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[dt_dialog_time_picker](02-xingye-ui-atlas.html#dt_dialog_time_picker)|LinearLayout  → linear_bg|tv_title / —|4|
|[dt_dialog_week_picker](02-xingye-ui-atlas.html#dt_dialog_week_picker)|LinearLayout  → linear_bg|tv_title / —|2|
|[dt_layout_date_picker](02-xingye-ui-atlas.html#dt_layout_date_picker)|LinearLayout  → np_datetime_year、np_datetime_month、np_datetime_day、np_datetime_hour、np_datetime_minute、np_datetime_second|— / —|0|
|[dt_layout_date_picker_globalization](02-xingye-ui-atlas.html#dt_layout_date_picker_globalization)|LinearLayout  → np_datetime_day、np_datetime_month、np_datetime_year、np_datetime_hour、np_datetime_minute、np_datetime_second|— / —|0|
|[dt_number_picker_material](02-xingye-ui-atlas.html#dt_number_picker_material)|view |— / np__numberpicker_input|0|

### ef

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[ef_activity_image_picker](02-xingye-ui-atlas.html#ef_activity_image_picker)|RelativeLayout  → toolbar、ef_imagepicker_fragment_placeholder|— / —|0|
|[ef_fragment_image_picker](02-xingye-ui-atlas.html#ef_fragment_image_picker)|RelativeLayout  → tv_empty_images、progress_bar、recyclerView、ef_snackbar|tv_empty_images、progress_bar / —|6|
|[ef_imagepicker_item_folder](02-xingye-ui-atlas.html#ef_imagepicker_item_folder)|SquareFrameLayout  → image、LinearLayout|— / —|0|
|[ef_imagepicker_item_image](02-xingye-ui-atlas.html#ef_imagepicker_item_image)|SquareFrameLayout  → image_view、view_alpha、ef_item_file_type_indicator|ef_item_file_type_indicator / —|2|
|[ef_imagepicker_toolbar](02-xingye-ui-atlas.html#ef_imagepicker_toolbar)|Toolbar |— / —|0|
|[ef_imagepikcer_snackbar](02-xingye-ui-atlas.html#ef_imagepikcer_snackbar)|merge  → ef_snackbar_txt_bottom_caption、ef_snackbar_btn_action|— / —|0|

### em

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[em_simple_notification](02-xingye-ui-atlas.html#em_simple_notification)|RelativeLayout  → em_notification_icon、em_notification_date、em_notification_style|em_bigview_imageView、em_bigview_TextView / —|0|

### exo

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[exo_legacy_player_control_view](02-xingye-ui-atlas.html#exo_legacy_player_control_view)|LinearLayout  → exo_live_container、View、LinearLayout、LinearLayout|exo_live_container / —|0|
|[exo_list_divider](02-xingye-ui-atlas.html#exo_list_divider)|View |— / —|0|
|[exo_player_control_ffwd_button](02-xingye-ui-atlas.html#exo_player_control_ffwd_button)|merge  → exo_ffwd_with_amount|— / —|0|
|[exo_player_control_rewind_button](02-xingye-ui-atlas.html#exo_player_control_rewind_button)|merge  → exo_rew_with_amount|— / —|0|
|[exo_player_control_view](02-xingye-ui-atlas.html#exo_player_control_view)|merge  → exo_controls_background、exo_bottom_bar、exo_progress_placeholder、exo_minimal_controls、exo_center_controls|— / exo_extra_controls_scroll_view|0|
|[exo_player_view](02-xingye-ui-atlas.html#exo_player_view)|merge  → exo_content_frame、exo_ad_overlay、exo_overlay、exo_controller_placeholder|— / —|0|
|[exo_styled_player_control_ffwd_button](02-xingye-ui-atlas.html#exo_styled_player_control_ffwd_button)|merge  → exo_ffwd_with_amount|— / —|0|
|[exo_styled_player_control_rewind_button](02-xingye-ui-atlas.html#exo_styled_player_control_rewind_button)|merge  → exo_rew_with_amount|— / —|0|
|[exo_styled_player_control_view](02-xingye-ui-atlas.html#exo_styled_player_control_view)|merge  → exo_controls_background、exo_bottom_bar、exo_progress_placeholder、exo_minimal_controls、exo_center_controls|— / exo_extra_controls_scroll_view|0|
|[exo_styled_player_view](02-xingye-ui-atlas.html#exo_styled_player_view)|merge  → exo_content_frame、exo_ad_overlay、exo_overlay、exo_controller_placeholder|— / —|0|
|[exo_styled_settings_list](02-xingye-ui-atlas.html#exo_styled_settings_list)|RecyclerView |— / —|0|
|[exo_styled_settings_list_item](02-xingye-ui-atlas.html#exo_styled_settings_list_item)|LinearLayout  → exo_icon、LinearLayout|— / —|0|
|[exo_styled_sub_settings_list_item](02-xingye-ui-atlas.html#exo_styled_sub_settings_list_item)|LinearLayout  → exo_check、exo_text|— / exo_check|0|
|[exo_track_selection_dialog](02-xingye-ui-atlas.html#exo_track_selection_dialog)|ScrollView  → exo_track_selection_view|— / —|0|

### exp

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[exp_up_pop_view](02-xingye-ui-atlas.html#exp_up_pop_view)|merge  → avatar_iv、title、desc|— / —|0|

### expand

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[expand_button](02-xingye-ui-atlas.html#expand_button)|LinearLayout  → image_frame、RelativeLayout|— / —|0|

### feed

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[feed_age_setting_dialog_fragment](02-xingye-ui-atlas.html#feed_age_setting_dialog_fragment)|ConstraintLayout  → closeIv、titleTv、descriptionTv、age_session_all、age_session_limited、age_session_no|— / —|0|
|[feed_chat_following_list_item](02-xingye-ui-atlas.html#feed_chat_following_list_item)|ConstraintLayout  → avatar、badge、name|— / —|0|
|[feed_chat_fragment](02-xingye-ui-atlas.html#feed_chat_fragment)|FrameLayout  → ImageView、home_main_container、top_bar、talkie_teen_entrance|guideRecommendMessage、right_swipe_guide、right_swipe_guide_v3、right_swipe_guide_v4、homeSearchEntrance、feedFlipper、talkie_teen_entrance / —|7|
|[feed_container](02-xingye-ui-atlas.html#feed_container)|FrameLayout  → container、action_container|homeSearchEntrance、talkie_teen_entrance / —|7|
|[feed_fragment_v2](02-xingye-ui-atlas.html#feed_fragment_v2)|TouchDelegateFrameLayout  → ImageView、commonStatusView、entranceContainer|— / —|4|
|[feed_guide_create_npc_layout](02-xingye-ui-atlas.html#feed_guide_create_npc_layout)|ConstraintLayout  → bg、chara、left_flower、right_flower、create_button、skip_guide|— / —|18|
|[feed_highlight_activity](02-xingye-ui-atlas.html#feed_highlight_activity)|FrameLayout  → content、back|— / —|1|
|[feed_highlight_cast_member](02-xingye-ui-atlas.html#feed_highlight_cast_member)|LinearLayout  → FrameLayout、name|— / —|59|
|[feed_highlight_comment_sheet](02-xingye-ui-atlas.html#feed_highlight_comment_sheet)|LinearLayout  → FrameLayout、header、comments、View、footer|— / —|2|
|[feed_highlight_creator](02-xingye-ui-atlas.html#feed_highlight_creator)|FrameLayout  → creatorTopRight、creatorBar、creatorCommentBar|creatorMore、creatorAiMark、creatorBar、creatorRemake、creatorStatus、creatorConfigure、creatorConfigureReward、creatorPublish、creatorPublishReward、creatorCommentBar / —|26|
|[feed_highlight_creator_editor](02-xingye-ui-atlas.html#feed_highlight_creator_editor)|LinearLayout  → View、NestedScrollView、editorSubmit|editorShowPromptRow、editorTime / —|26|
|[feed_highlight_detail](02-xingye-ui-atlas.html#feed_highlight_detail)|FrameLayout  → ScrollView、close|— / —|22|
|[feed_highlight_fragment](02-xingye-ui-atlas.html#feed_highlight_fragment)|FrameLayout  → pager、pageState、pagination、guide、referenceWish、moment|recommendations、pagination、guide、referenceWish / —|22|
|[feed_highlight_item](02-xingye-ui-atlas.html#feed_highlight_item)|FrameLayout  → playerView、imageBackdrop、cover、canvas、shading、buffering|imageBackdrop、buffering、generating、play、heart、mediaRetry、cast、generalBadge、creatorTemplate、feedbackSlot、wishPanel、reference、unlock / —|91|
|[feed_highlight_rail](02-xingye-ui-atlas.html#feed_highlight_rail)|LinearLayout  → View、LinearLayout、unlockAll、loading、message、list|unlockAll、loading、message、loadMore / —|22|
|[feed_highlight_rail_item](02-xingye-ui-atlas.html#feed_highlight_rail_item)|LinearLayout  → FrameLayout、castTag、title、generalBadge、formalFooter、wishMeta|badge、locked、generalBadge、wishMeta、wishMaking、wishTip / —|23|
|[feed_highlight_report_sheet](02-xingye-ui-atlas.html#feed_highlight_report_sheet)|LinearLayout  → LinearLayout、ScrollView、submit|retry / —|24|
|[feed_highlight_sheet_container](02-xingye-ui-atlas.html#feed_highlight_sheet_container)|FrameLayout |— / —|0|
|[feed_personal_interest_collection_layout](02-xingye-ui-atlas.html#feed_personal_interest_collection_layout)|ConstraintLayout  → loadingView、vp_container|loadingView / —|1|
|[feed_recommend_msg_guide](02-xingye-ui-atlas.html#feed_recommend_msg_guide)|merge  → messageLytRecommend、guideNpcSwitchIv、guideTv|— / —|1|
|[feed_right_swipe_drag_guide](02-xingye-ui-atlas.html#feed_right_swipe_drag_guide)|ConstraintLayout  → page_drag_guide|— / —|16|
|[feed_right_swipe_drag_guide_final](02-xingye-ui-atlas.html#feed_right_swipe_drag_guide_final)|LottieAnimationView |— / —|0|
|[feed_right_swipe_guide](02-xingye-ui-atlas.html#feed_right_swipe_guide)|ConstraintLayout  → guide_bg、LinearLayout|— / —|16|
|[feed_right_swipe_page_rotation_guide](02-xingye-ui-atlas.html#feed_right_swipe_page_rotation_guide)|ConstraintLayout  → page_rotation_guide、guide_toast|— / —|16|
|[feed_sub_tab_layout](02-xingye-ui-atlas.html#feed_sub_tab_layout)|FrameLayout  → text1、badge|badge / —|0|
|[feed_tab_comprehensive_fragment](02-xingye-ui-atlas.html#feed_tab_comprehensive_fragment)|ConstraintLayout  → sub_comprehensive_vp、water_fall_container|water_fall_sub_tab_layout、gender_container / —|5|
|[feed_tab_gender_select_item](02-xingye-ui-atlas.html#feed_tab_gender_select_item)|LinearLayout  → gender_text、select|— / —|0|
|[feed_tab_gender_select_view](02-xingye-ui-atlas.html#feed_tab_gender_select_view)|ConstraintLayout  → line0、selectContainer、commonConfirmDiv、commonConfirmMidDiv、cancel_button、confirm_button|— / —|5|
|[feed_tab_list_fragment](02-xingye-ui-atlas.html#feed_tab_list_fragment)|ConstraintLayout  → subFeedVp、createPostView、main_feed_sub_tab_container|createPostView、talkie_teen_entrance / —|9|
|[feed_tab_xingruo_fragment](02-xingye-ui-atlas.html#feed_tab_xingruo_fragment)|CommonStatusView  → fragmentContainer|— / —|0|
|[feed_vibe_app_layout](02-xingye-ui-atlas.html#feed_vibe_app_layout)|FrameLayout |— / —|0|
|[feed_view_flipper](02-xingye-ui-atlas.html#feed_view_flipper)|merge  → feed_view_flipper、flipper_close|— / —|2|
|[feed_view_item_flipper](02-xingye-ui-atlas.html#feed_view_item_flipper)|LinearLayout  → icon、title|— / —|2|
|[feed_water_fall_group_item](02-xingye-ui-atlas.html#feed_water_fall_group_item)|ConstraintLayout  → group_avatar_container、group_mem_1、group_mem_0、group_title、group_desc、author_tv|— / —|0|
|[feed_water_fall_item_mask](02-xingye-ui-atlas.html#feed_water_fall_item_mask)|ConstraintLayout |— / —|0|
|[feed_water_fall_list_fragment](02-xingye-ui-atlas.html#feed_water_fall_list_fragment)|FrameLayout  → home_main_container|loadingLyt、retryLyt、emptyLyt / —|18|
|[feed_water_fall_long_click_pop](02-xingye-ui-atlas.html#feed_water_fall_long_click_pop)|ConstraintLayout  → mask_bg、mask_icon、top_arrow、content|— / —|18|
|[feed_water_fall_memory_content](02-xingye-ui-atlas.html#feed_water_fall_memory_content)|FrameLayout  → memories_enable_root|— / —|0|
|[feed_water_fall_memory_item](02-xingye-ui-atlas.html#feed_water_fall_memory_item)|LinearLayout  → memories_npc_avatar、memoryText|— / —|0|
|[feed_water_fall_npc_item](02-xingye-ui-atlas.html#feed_water_fall_npc_item)|ConstraintLayout  → npc_figure、trans_flag、debug_flag、type_icon、left、right|type_icon / —|9|
|[feed_water_fall_promotion_card_item](02-xingye-ui-atlas.html#feed_water_fall_promotion_card_item)|ConstraintLayout  → media_container、corner_left、corner_right、close_btn、title_tv、subtitle_tv|close_btn / —|2|
|[feed_water_fall_sub_tab_custom_layout](02-xingye-ui-atlas.html#feed_water_fall_sub_tab_custom_layout)|LinearLayout  → text1、tab_arrow_to_expand、tab_arrow_to_fold|tab_arrow_to_expand、tab_arrow_to_fold / —|0|
|[feed_water_fall_tool_item](02-xingye-ui-atlas.html#feed_water_fall_tool_item)|ConstraintLayout  → npc_figure、ImageView、npc_container、desc、relationship_container、author_tv|— / —|3|
|[feed_water_post_article](02-xingye-ui-atlas.html#feed_water_post_article)|ConstraintLayout  → post_container、post_desc、author_tv、likeIconIv、likeCountTv|— / —|4|
|[feed_water_post_memory_item_binder](02-xingye-ui-atlas.html#feed_water_post_memory_item_binder)|ConstraintLayout  → post_memory_content、post_desc、post_author、like_button、like_count_tv|— / —|8|
|[feed_water_post_pic_item](02-xingye-ui-atlas.html#feed_water_post_pic_item)|ConstraintLayout  → post_figure、template_use_info、type_icon、post_desc、author_tv、likeButton|type_icon / —|8|
|[feed_water_post_text_item](02-xingye-ui-atlas.html#feed_water_post_text_item)|ConstraintLayout  → quotation_0、quotation_1、post_desc、author_tv、likeButton、likeCountTv|— / —|1|

### fps

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[fps_view](02-xingye-ui-atlas.html#fps_view)|merge  → fps_text|— / —|0|

### fragment

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[fragment_image](02-xingye-ui-atlas.html#fragment_image)|FrameLayout  → mojitoView、loadingLayout、imageCoverLayout|loadingLayout、imageCoverLayout / —|6|
|[fragment_side_drawer](02-xingye-ui-atlas.html#fragment_side_drawer)|ConstraintLayout  → side_drawer_vertical_guideline、side_drawer_frame_layout|error_message_layout、why_this_ad_layout / —|0|
|[fragment_user_creator](02-xingye-ui-atlas.html#fragment_user_creator)|ConstraintLayout  → closeIv、WeaverTextView、cardSwitch、desc|— / —|2|
|[fragment_user_master_avatar_manage](02-xingye-ui-atlas.html#fragment_user_master_avatar_manage)|ConstraintLayout  → btn_back、tv_title、card_current、layout_my_title、rv_avatars|— / —|3|
|[fragment_user_role_setting](02-xingye-ui-atlas.html#fragment_user_role_setting)|ConstraintLayout  → LayoutHeader、BtnSave、ScrollContent|TvEditAddon、LayoutGlobalPersona、LayoutNpcPersona / —|17|

### gem

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[gem_invalid_record_fragment](02-xingye-ui-atlas.html#gem_invalid_record_fragment)|ConstraintLayout  → exit、title、recyclerView|— / —|0|

### hwpush

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[hwpush_trans_activity](02-xingye-ui-atlas.html#hwpush_trans_activity)|RelativeLayout |— / —|0|

### hybrid

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[hybrid_chat_page](02-xingye-ui-atlas.html#hybrid_chat_page)|FrameLayout  → webContainer、shadowView、bottomView|— / —|0|

### iap

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[iap_fragment](02-xingye-ui-atlas.html#iap_fragment)|ConstraintLayout  → rewards_container、commonDialogContentLyt|rewards_container、rewards_entrance、iap_invite_entrance、gift_pack_container、gift_pack_indicator、subscription_view、alipay_badge_container、info_iv / —|18|

### image

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[image_crop_fragment](02-xingye-ui-atlas.html#image_crop_fragment)|ConstraintLayout  → img_edit_container、top_tips、zoom_tips、request_permission_view、operation_bottom_layout|— / —|15|
|[image_frame](02-xingye-ui-atlas.html#image_frame)|LinearLayout  → icon|— / —|0|

### ime

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[ime_base_split_test_activity](02-xingye-ui-atlas.html#ime_base_split_test_activity)|LinearLayout |— / —|0|
|[ime_secondary_split_test_activity](02-xingye-ui-atlas.html#ime_secondary_split_test_activity)|LinearLayout  → edit_text_id、hide_ime_id|— / —|0|

### index

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[index_view](02-xingye-ui-atlas.html#index_view)|ConstraintLayout |— / —|0|

### item

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[item_chat_gate_privilege](02-xingye-ui-atlas.html#item_chat_gate_privilege)|LinearLayout  → privilege_icon、privilege_name|— / —|11|
|[item_cost_issue](02-xingye-ui-atlas.html#item_cost_issue)|ConstraintLayout  → text_time、text_issue_type、text_method_name、text_first_line|— / —|0|
|[item_side_bar_chat_persona](02-xingye-ui-atlas.html#item_side_bar_chat_persona)|ConstraintLayout  → avatar_container、barrier_content_start、tv_name、iv_gender、tv_tag、tv_desc|iv_add_icon / —|0|
|[item_user_master_avatar](02-xingye-ui-atlas.html#item_user_master_avatar)|FrameLayout  → card|— / —|0|

### ksad

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[ksad_activity_ad_land_page](02-xingye-ui-atlas.html#ksad_activity_ad_land_page)|KSRelativeLayout  → ksad_video_blur_bg、ksad_video_container、ImageView、ksad_web_card_container、ksad_back_icon、ksad_right_close|ksad_video_container、ksad_ad_land_page_native、ksad_right_close / —|0|
|[ksad_activity_ad_video_webview](02-xingye-ui-atlas.html#ksad_activity_ad_video_webview)|RelativeLayout  → ksad_kwad_web_title_bar、ksad_recycler_container、ksad_web_download_container|— / —|0|
|[ksad_activity_ad_webview](02-xingye-ui-atlas.html#ksad_activity_ad_webview)|RelativeLayout  → ksad_kwad_titlebar、ksad_video_webview、ksad_video_webview_h5auth、ksad_web_tip_bar、ksad_web_reward_task_layout、ksad_js_tk_back_dialog|ksad_reward_land_page_open_tip、ksad_video_webview_h5auth、ksad_web_reward_task_layout、ksad_js_tk_back_dialog / —|0|
|[ksad_activity_apk_info_landscape](02-xingye-ui-atlas.html#ksad_activity_apk_info_landscape)|LinearLayout  → ksad_reward_apk_info_icon、ksad_reward_apk_info_name、ksad_reward_apk_info_score、ksad_reward_apk_info_tags、ksad_reward_apk_info_desc、ksad_reward_apk_info_install_container|— / —|0|
|[ksad_activity_feed_download](02-xingye-ui-atlas.html#ksad_activity_feed_download)|KsAdContainer  → ksad_download_container|— / —|0|
|[ksad_activity_fullscreen_native](02-xingye-ui-atlas.html#ksad_activity_fullscreen_native)|AdBaseFrameLayout  → ksad_blur_video_cover、ksad_reward_video_area、ksad_reward_origin_live_end_page_stub、ksad_reward_origin_live_end_page_stub_landscape、ksad_ad_label_play_bar、view_stub_action|ksad_blur_video_cover、ksad_ad_label_play_bar、ksad_video_play_bar_h5、ksad_play_web_card_webView、ksad_reward_order_card、ksad_play_detail_top_toolbar、ksad_web_card_container|0|
|[ksad_activity_fullscreen_tk](02-xingye-ui-atlas.html#ksad_activity_fullscreen_tk)|AdBaseFrameLayout  → ksad_js_full_card、ksad_native_container_stub、ksad_playable_webview|ksad_playable_webview / —|0|
|[ksad_activity_fullscreen_video_legacy](02-xingye-ui-atlas.html#ksad_activity_fullscreen_video_legacy)|AdBaseFrameLayout  → ksad_blur_video_cover、ksad_reward_video_area、ksad_reward_origin_live_end_page_stub、ksad_reward_origin_live_end_page_stub_landscape、ksad_ad_label_play_bar、view_stub_action|ksad_blur_video_cover、ksad_ad_label_play_bar、ksad_video_play_bar_h5、ksad_play_web_card_webView、ksad_reward_order_card、ksad_play_detail_top_toolbar、ksad_web_card_container|0|
|[ksad_activity_land_page_horizontal](02-xingye-ui-atlas.html#ksad_activity_land_page_horizontal)|KSRelativeLayout  → ksad_video_blur_bg、ksad_video_container、ksad_web_card_container、ksad_back_icon、ksad_right_close|ksad_video_container、ksad_ad_land_page_native、ksad_right_close / —|0|
|[ksad_activity_landpage](02-xingye-ui-atlas.html#ksad_activity_landpage)|AdBasePvFrameLayout |— / —|0|
|[ksad_activity_merchant](02-xingye-ui-atlas.html#ksad_activity_merchant)|AdBasePvFrameLayout |— / —|0|
|[ksad_activity_playable](02-xingye-ui-atlas.html#ksad_activity_playable)|AdBaseFrameLayout  → ksad_kwad_web_title_bar、ksad_playable_webview|— / —|0|
|[ksad_activity_preview_topbar](02-xingye-ui-atlas.html#ksad_activity_preview_topbar)|FrameLayout  → ksad_preview_topbar_progress、LinearLayout、ksad_preview_topbar_close|— / —|0|
|[ksad_activity_reward_neo](02-xingye-ui-atlas.html#ksad_activity_reward_neo)|AdBaseFrameLayout  → ksad_js_reward_card、ksad_native_container_stub、ksad_playable_webview|ksad_js_reward_card、ksad_playable_webview / —|0|
|[ksad_activity_reward_neo_native](02-xingye-ui-atlas.html#ksad_activity_reward_neo_native)|AdBaseFrameLayout  → ksad_blur_video_cover、ksad_reward_video_area、ksad_reward_origin_live_end_page_stub、ksad_reward_origin_live_end_page_stub_landscape、ksad_ad_label_play_bar、view_stub_action|ksad_blur_video_cover、ksad_ad_label_play_bar、ksad_video_play_bar_h5、ksad_play_web_card_webView、ksad_reward_order_card、ksad_play_detail_top_toolbar、ksad_blur_end_cover、ksa|0|
|[ksad_activity_reward_preview](02-xingye-ui-atlas.html#ksad_activity_reward_preview)|AdBaseFrameLayout  → ksad_preview_webview_container、ksad_reward_preview_logo、ksad_reward_preview_topbar、ksad_reward_preview_hand_slide_container|ksad_reward_preview_hand_slide_container / —|0|
|[ksad_activity_reward_test](02-xingye-ui-atlas.html#ksad_activity_reward_test)|AdBaseFrameLayout  → ksad_test|— / —|0|
|[ksad_activity_reward_video_legacy](02-xingye-ui-atlas.html#ksad_activity_reward_video_legacy)|AdBaseFrameLayout  → ksad_blur_video_cover、ksad_reward_video_area、ksad_reward_origin_live_end_page_stub、ksad_reward_origin_live_end_page_stub_landscape、ksad_ad_label_play_bar、view_stub_action|ksad_blur_video_cover、ksad_ad_label_play_bar、ksad_video_play_bar_h5、ksad_play_web_card_webView、ksad_reward_order_card、ksad_play_detail_top_toolbar、ksad_blur_end_cover、ksa|0|
|[ksad_activity_simple_ad_webview](02-xingye-ui-atlas.html#ksad_activity_simple_ad_webview)|LinearLayout  → ksad_kwad_web_title_bar、ksad_video_webview|— / —|0|
|[ksad_activity_single_fragment](02-xingye-ui-atlas.html#ksad_activity_single_fragment)|FrameLayout |— / —|0|
|[ksad_activity_title_bar](02-xingye-ui-atlas.html#ksad_activity_title_bar)|RelativeLayout  → ksad_kwad_web_navi_back、ksad_kwad_web_navi_close、ksad_kwad_titlebar_title|— / —|0|
|[ksad_ad_land_page_native](02-xingye-ui-atlas.html#ksad_ad_land_page_native)|KSFrameLayout  → ksad_info_container、ksad_land_page_logo、ksad_compliance_view|ksad_land_page_logo、ksad_compliance_view / —|0|
|[ksad_ad_landingpage_layout](02-xingye-ui-atlas.html#ksad_ad_landingpage_layout)|AdBaseFrameLayout  → ksad_web_card_webView、ksad_end_close_btn|— / —|0|
|[ksad_ad_web_card_layout](02-xingye-ui-atlas.html#ksad_ad_web_card_layout)|FrameLayout  → ksad_web_card_webView|— / —|0|
|[ksad_app_score](02-xingye-ui-atlas.html#ksad_app_score)|merge  → ImageView、ImageView、ImageView、ksad_score_fourth、ksad_score_fifth|— / —|0|
|[ksad_author_icon](02-xingye-ui-atlas.html#ksad_author_icon)|LinearLayout  → ksad_top_flag_layout、ksad_author_icon_layout、ksad_origin_live_bottom_layout|ksad_fans_hot_icon / —|0|
|[ksad_auto_close](02-xingye-ui-atlas.html#ksad_auto_close)|KSLinearLayout  → ksad_auto_close_text、ksad_auto_close_btn|ksad_auto_close_text / —|0|
|[ksad_banner_base](02-xingye-ui-atlas.html#ksad_banner_base)|FrameLayout  → banner_full_tk_card_view|— / —|0|
|[ksad_banner_item](02-xingye-ui-atlas.html#ksad_banner_item)|LinearLayout  → ksad_banner_item_content、ksad_banner_item_info、ksad_banner_button_base|— / —|0|
|[ksad_banner_item_land](02-xingye-ui-atlas.html#ksad_banner_item_land)|LinearLayout  → ksad_banner_item_content、ksad_banner_item_info、ksad_banner_button_base|— / —|0|
|[ksad_card_tips](02-xingye-ui-atlas.html#ksad_card_tips)|LinearLayout  → TextView、ksad_card_tips_title、ImageView、TextView|— / —|0|
|[ksad_common_app_card](02-xingye-ui-atlas.html#ksad_common_app_card)|KSLinearLayout  → ksad_common_app_logo、LinearLayout|ksad_common_app_card_root、ksad_common_app_desc2 / —|0|
|[ksad_common_app_card_land](02-xingye-ui-atlas.html#ksad_common_app_card_land)|RelativeLayout  → LinearLayout、ksad_common_app_action|ksad_common_app_card_root、ksad_common_app_desc / —|0|
|[ksad_content_alliance_toast](02-xingye-ui-atlas.html#ksad_content_alliance_toast)|FrameLayout  → ksad_message_toast_txt|— / —|0|
|[ksad_content_alliance_toast_2](02-xingye-ui-atlas.html#ksad_content_alliance_toast_2)|FrameLayout  → ksad_message_toast_txt|— / —|0|
|[ksad_content_alliance_toast_light](02-xingye-ui-atlas.html#ksad_content_alliance_toast_light)|LinearLayout  → ksad_message_toast_txt|— / —|0|
|[ksad_custom_custom_view](02-xingye-ui-atlas.html#ksad_custom_custom_view)|CustomEmptyView |— / —|0|
|[ksad_datail_webview_container](02-xingye-ui-atlas.html#ksad_datail_webview_container)|RelativeLayout  → ksad_video_webView、ksad_web_tip_bar|ksad_web_tip_bar / —|0|
|[ksad_detail_webview](02-xingye-ui-atlas.html#ksad_detail_webview)|DetailWebRecycleView |— / —|0|
|[ksad_download_dialog_layout](02-xingye-ui-atlas.html#ksad_download_dialog_layout)|AdBaseFrameLayout  → ksad_download_tips_web_card_webView|— / —|0|
|[ksad_download_progress_bar](02-xingye-ui-atlas.html#ksad_download_progress_bar)|FrameLayout  → ksad_progress_bg、ksad_status_tv、ksad_click_mask|— / —|0|
|[ksad_download_progress_biserial_layout](02-xingye-ui-atlas.html#ksad_download_progress_biserial_layout)|FrameLayout  → ksad_progress_bar、ksad_normal_text、ksad_foreground_cover|ksad_progress_bar / —|0|
|[ksad_download_progress_layout](02-xingye-ui-atlas.html#ksad_download_progress_layout)|FrameLayout  → ksad_progress_bar、ksad_normal_text、ksad_foreground_cover|ksad_progress_bar / —|0|
|[ksad_download_progress_novel_layout](02-xingye-ui-atlas.html#ksad_download_progress_novel_layout)|FrameLayout  → ksad_progress_bar、ksad_normal_text、ksad_foreground_cover|ksad_progress_bar / —|0|
|[ksad_draw_actionbar_live_base](02-xingye-ui-atlas.html#ksad_draw_actionbar_live_base)|LinearLayout  → ksad_draw_origin_live_base1、LinearLayout|ksad_draw_origin_live_base1、ksad_draw_live_kwai_logo / —|0|
|[ksad_draw_actionbar_live_shop](02-xingye-ui-atlas.html#ksad_draw_actionbar_live_shop)|RelativeLayout  → ksad_draw_live_kwai_logo、ksad_live_actionbar_btn、LinearLayout|— / —|0|
|[ksad_draw_ad_live_layout](02-xingye-ui-atlas.html#ksad_draw_ad_live_layout)|AdBaseFrameLayout  → ksad_video_first_frame、ksad_draw_live_frame_bg、ksad_draw_video_container、ksad_video_first_frame_container、ksad_draw_live_shop_stub、ksad_draw_live_base_stub|ksad_draw_live_frame_bg、ksad_draw_live_end、ksad_compliance_view / —|0|
|[ksad_draw_author_end_icon](02-xingye-ui-atlas.html#ksad_draw_author_end_icon)|LinearLayout  → ksad_author_icon_layout|— / —|0|
|[ksad_draw_author_icon](02-xingye-ui-atlas.html#ksad_draw_author_icon)|LinearLayout  → ksad_top_flag_layout、ksad_author_icon_layout、ksad_origin_live_bottom_layout|— / —|0|
|[ksad_draw_card_app](02-xingye-ui-atlas.html#ksad_draw_card_app)|LinearLayout  → RelativeLayout、ksad_card_app_download_btn|ksad_card_app_score_container、ksad_card_app_score、ksad_card_app_download_count / —|0|
|[ksad_draw_card_h5](02-xingye-ui-atlas.html#ksad_draw_card_h5)|LinearLayout  → RelativeLayout、ksad_card_ad_desc、ksad_card_h5_open_btn|— / —|0|
|[ksad_draw_download_bar](02-xingye-ui-atlas.html#ksad_draw_download_bar)|merge  → ksad_download_progress、ksad_download_progress_cover|— / —|0|
|[ksad_draw_layout](02-xingye-ui-atlas.html#ksad_draw_layout)|AdBasePvFrameLayout  → ksad_video_player、ksad_video_fail_tip、ksad_video_control_button、ksad_video_first_frame、KsView、ksad_ad_normal_container|ksad_video_fail_tip、ksad_video_control_button、ksad_ad_normal_title、ksad_ad_normal_convert_btn、ksad_ad_light_convert_btn、ksad_card_app_container、ksad_card_h5_container、ksa|0|
|[ksad_draw_live_end_card](02-xingye-ui-atlas.html#ksad_draw_live_end_card)|KSFrameLayout  → KSFrameLayout|— / —|0|
|[ksad_draw_tk_layout](02-xingye-ui-atlas.html#ksad_draw_tk_layout)|KSFrameLayout |ksad_draw_tk_container / —|0|
|[ksad_draw_video_tailframe](02-xingye-ui-atlas.html#ksad_draw_video_tailframe)|FrameLayout  → ksad_video_cover、ksad_app_container、ksad_h5_container、ksad_draw_tailframe_logo|ksad_app_container、ksad_app_score、ksad_h5_container / —|0|
|[ksad_endcard_close_view](02-xingye-ui-atlas.html#ksad_endcard_close_view)|merge  → ksad_ad_endcard_second、ksad_ad_endcard_line、ksad_splash_endcard_close_img|ksad_ad_endcard_second、ksad_ad_endcard_line / —|0|
|[ksad_feed_app_download](02-xingye-ui-atlas.html#ksad_feed_app_download)|LinearLayout  → ksad_app_icon、LinearLayout、ksad_app_download_btn|— / —|0|
|[ksad_feed_app_download_novel](02-xingye-ui-atlas.html#ksad_feed_app_download_novel)|LinearLayout  → ksad_app_icon、FrameLayout|— / —|0|
|[ksad_feed_biserial_image](02-xingye-ui-atlas.html#ksad_feed_biserial_image)|LinearLayout  → ksad_image_container|ksad_app_desc、ksad_compliance_view / —|0|
|[ksad_feed_biserial_video](02-xingye-ui-atlas.html#ksad_feed_biserial_video)|RelativeLayout  → ksad_feed_ad_video_container、ksad_feed_bottombar_container、ksad_ad_dislike_logo、ksad_ad_dislike、ksad_compliance_view|ksad_live_end_bg_mantle、ksad_live_end_text、ksad_app_desc、ksad_compliance_view / —|0|
|[ksad_feed_label_dislike](02-xingye-ui-atlas.html#ksad_feed_label_dislike)|RelativeLayout  → ksad_ad_dislike_logo、ksad_ad_dislike|— / —|0|
|[ksad_feed_novel_regular_image](02-xingye-ui-atlas.html#ksad_feed_novel_regular_image)|LinearLayout  → ksad_ad_desc、ksad_image_container|ksad_ad_desc、ksad_h5_desc / —|0|
|[ksad_feed_novel_regular_video](02-xingye-ui-atlas.html#ksad_feed_novel_regular_video)|RelativeLayout  → ksad_feed_ad_video_container、ksad_feed_bottombar_container、ksad_ad_dislike_logo、ksad_ad_dislike|ksad_live_end_bg_mantle、ksad_live_end_text、ksad_ad_desc、ksad_h5_desc / —|0|
|[ksad_feed_open_biserial_h5](02-xingye-ui-atlas.html#ksad_feed_open_biserial_h5)|LinearLayout  → ksad_h5_desc、FrameLayout|ksad_h5_desc / —|0|
|[ksad_feed_open_h5](02-xingye-ui-atlas.html#ksad_feed_open_h5)|LinearLayout  → ksad_h5_desc、FrameLayout|— / —|0|
|[ksad_feed_shake](02-xingye-ui-atlas.html#ksad_feed_shake)|FrameLayout  → ksad_feed_shake_bg、ksad_feed_shake_icon|— / ksad_feed_shake_bg、ksad_feed_shake_icon|0|
|[ksad_feed_text_above_group_image](02-xingye-ui-atlas.html#ksad_feed_text_above_group_image)|LinearLayout  → ksad_ad_desc、ksad_image_container、ksad_feed_label_dislike|— / —|0|
|[ksad_feed_text_above_image](02-xingye-ui-atlas.html#ksad_feed_text_above_image)|LinearLayout  → ksad_ad_desc、ksad_image_container、ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view、ksad_feed_label_dislike|ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view / —|0|
|[ksad_feed_text_above_video](02-xingye-ui-atlas.html#ksad_feed_text_above_video)|LinearLayout  → ksad_ad_desc、ksad_feed_ad_video_container、ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view、ksad_feed_label_dislike|ksad_live_end_bg_mantle、ksad_live_end_text、ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view / —|0|
|[ksad_feed_text_below_image](02-xingye-ui-atlas.html#ksad_feed_text_below_image)|LinearLayout  → ksad_image_container、ksad_ad_desc、ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view、ksad_feed_label_dislike|ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view / —|0|
|[ksad_feed_text_below_video](02-xingye-ui-atlas.html#ksad_feed_text_below_video)|LinearLayout  → ksad_feed_ad_video_container、ksad_ad_desc、ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view、ksad_feed_label_dislike|ksad_live_end_bg_mantle、ksad_live_end_text、ksad_ad_download_container、ksad_ad_h5_container、ksad_compliance_view / —|0|
|[ksad_feed_text_immerse_image](02-xingye-ui-atlas.html#ksad_feed_text_immerse_image)|LinearLayout  → ksad_container、ksad_compliance_view|ksad_compliance_view / —|0|
|[ksad_feed_text_left_image](02-xingye-ui-atlas.html#ksad_feed_text_left_image)|LinearLayout  → LinearLayout、ksad_compliance_view|ksad_compliance_view / —|0|
|[ksad_feed_text_right_image](02-xingye-ui-atlas.html#ksad_feed_text_right_image)|LinearLayout  → LinearLayout、ksad_compliance_view|ksad_compliance_view / —|0|
|[ksad_feed_tkview](02-xingye-ui-atlas.html#ksad_feed_tkview)|KSFrameLayout |— / —|0|
|[ksad_feed_video](02-xingye-ui-atlas.html#ksad_feed_video)|LinearLayout  → FrameLayout、FrameLayout|ksad_video_text_below_action_icon_layout / ksad_video_control_fullscreen_container|0|
|[ksad_feed_video_palyer_controller](02-xingye-ui-atlas.html#ksad_feed_video_palyer_controller)|KSRelativeLayout  → ksad_video_thumb_image、ksad_video_network_unavailable、ksad_data_flow_container、ksad_video_complete_app_container、ksad_video_complete_h5_container、ksad_video_error_contain|ksad_video_network_unavailable、ksad_video_complete_app_container、ksad_video_complete_h5_container、ksad_video_error_container / —|0|
|[ksad_feed_webview](02-xingye-ui-atlas.html#ksad_feed_webview)|RatioFrameLayout  → ksad_web_default_bottom_card_webView、ksad_feed_ad_video_container、ksad_web_bottom_card_webView|ksad_live_end_bg_mantle、ksad_video_immerse_text_container、ksad_video_immerse_text、ksad_web_bottom_card_webView / ksad_feed_ad_video_container|0|
|[ksad_fullscreen_detail_top_toolbar](02-xingye-ui-atlas.html#ksad_fullscreen_detail_top_toolbar)|RelativeLayout  → ksad_video_count_down、ksad_video_sound_switch、LinearLayout|ksad_detail_call_btn、ksad_top_toolbar_close_tip、ksad_skip_icon / —|0|
|[ksad_fullscreen_end_top_toolbar](02-xingye-ui-atlas.html#ksad_fullscreen_end_top_toolbar)|RelativeLayout  → ksad_end_left_call_btn、LinearLayout|ksad_end_left_call_btn、ksad_end_right_call_btn、ksad_end_close_btn / —|0|
|[ksad_half_bottom_dialog_fragment](02-xingye-ui-atlas.html#ksad_half_bottom_dialog_fragment)|FrameLayout  → ksad_container_coordinator_layout|— / —|0|
|[ksad_half_container_dialog_fragment](02-xingye-ui-atlas.html#ksad_half_container_dialog_fragment)|FrameLayout |— / —|0|
|[ksad_hand_slide](02-xingye-ui-atlas.html#ksad_hand_slide)|FrameLayout  → ksad_hand_slide_tail、ksad_hand_slide_hand|— / —|0|
|[ksad_image_player_sweep](02-xingye-ui-atlas.html#ksad_image_player_sweep)|ImageView |— / —|0|
|[ksad_install_dialog](02-xingye-ui-atlas.html#ksad_install_dialog)|FrameLayout  → LinearLayout|— / —|0|
|[ksad_install_tips](02-xingye-ui-atlas.html#ksad_install_tips)|RelativeLayout  → ksad_install_tips_close、ksad_install_tips_icon、ksad_install_tips_install、ksad_install_tips_content|— / —|0|
|[ksad_install_tips_bottom](02-xingye-ui-atlas.html#ksad_install_tips_bottom)|RelativeLayout  → RelativeLayout、ksad_install_tips_icon|— / —|0|
|[ksad_interstitial](02-xingye-ui-atlas.html#ksad_interstitial)|KSFrameLayout  → ksad_interstitial_video_blur、ksad_video_container、ksad_interstitial_native、ksad_compliance_view、ksad_tk_view|ksad_interstitial_video_blur、ksad_interstitial_native、ksad_compliance_view、ksad_tk_view / —|0|
|[ksad_interstitial_aggregate_manual_tips](02-xingye-ui-atlas.html#ksad_interstitial_aggregate_manual_tips)|merge  → ksad_interstitial_aggregate_cut、ksad_interstitial_aggregate_refresh、ksad_interstitial_aggregate_convert|— / —|0|
|[ksad_interstitial_download](02-xingye-ui-atlas.html#ksad_interstitial_download)|LinearLayout  → ksad_ad_desc_layout、ksad_space、ksad_interstitial_download_btn|ksad_product_price / —|0|
|[ksad_interstitial_exit_intercept_dialog](02-xingye-ui-atlas.html#ksad_interstitial_exit_intercept_dialog)|FrameLayout  → LinearLayout|— / —|0|
|[ksad_interstitial_left_slide_to_next](02-xingye-ui-atlas.html#ksad_interstitial_left_slide_to_next)|LinearLayout  → ImageView、TextView|— / —|0|
|[ksad_interstitial_multi_ad](02-xingye-ui-atlas.html#ksad_interstitial_multi_ad)|KSFrameLayout  → ksad_multi_ad_container、ksad_manual_tips_view、ksad_multi_ad_indicator|ksad_manual_tips_view、ksad_multi_ad_indicator / —|0|
|[ksad_interstitial_native](02-xingye-ui-atlas.html#ksad_interstitial_native)|KSFrameLayout  → ksad_interstitial_native_video_container、ksad_interstitial_native_element|— / —|0|
|[ksad_interstitial_native_above](02-xingye-ui-atlas.html#ksad_interstitial_native_above)|KSFrameLayout  → ksad_interstitial_full_bg、ksad_interstitial_native_element|— / —|0|
|[ksad_interstitial_native_element](02-xingye-ui-atlas.html#ksad_interstitial_native_element)|FrameLayout  → ksad_interstitial_playing、ksad_interstitial_tail_frame、LinearLayout、ksad_interstitial_play_end、ksad_interstitial_close_outer、ksad_ad_download_container|ksad_interstitial_count_down、ksad_interstitial_tail_frame、ksad_interstitial_playable_timer、ksad_interstitial_play_end、ksad_interstitial_close_outer / —|0|
|[ksad_interstitial_right_slide_to_return](02-xingye-ui-atlas.html#ksad_interstitial_right_slide_to_return)|LinearLayout  → TextView、ImageView|— / —|0|
|[ksad_interstitial_toast_layout](02-xingye-ui-atlas.html#ksad_interstitial_toast_layout)|LinearLayout  → LinearLayout、ksad_total_count_down_text|— / —|0|
|[ksad_layout_splash_slideview](02-xingye-ui-atlas.html#ksad_layout_splash_slideview)|KsSplashSlidePathView |— / —|0|
|[ksad_live_comment_edit_layout](02-xingye-ui-atlas.html#ksad_live_comment_edit_layout)|RelativeLayout  → ksad_comment_edit_layout|comment_edit_root、ksad_comment_edit_count / —|0|
|[ksad_live_comments_layout](02-xingye-ui-atlas.html#ksad_live_comments_layout)|FrameLayout  → ksad_live_comments_container|ksad_live_history_comment_tip_container_view / —|0|
|[ksad_live_origin_dialog](02-xingye-ui-atlas.html#ksad_live_origin_dialog)|FrameLayout  → FrameLayout|ksad_live_subscribe_dialog_btn_close / —|0|
|[ksad_live_play_fragment_layout](02-xingye-ui-atlas.html#ksad_live_play_fragment_layout)|KSFrameLayout  → ksad_live_horizontal_swipe_layout|ksad_live_ad_container / —|0|
|[ksad_live_simple_list_item](02-xingye-ui-atlas.html#ksad_live_simple_list_item)|LinearLayout  → ksad_content|— / —|0|
|[ksad_live_subscribe_card](02-xingye-ui-atlas.html#ksad_live_subscribe_card)|KSFrameLayout  → ksad_reward_live_subscribe_follower_area、KSRelativeLayout|ksad_reward_live_subscribe_root / —|0|
|[ksad_live_subscribe_dialog](02-xingye-ui-atlas.html#ksad_live_subscribe_dialog)|FrameLayout  → FrameLayout|ksad_live_subscribe_dialog_content_txt / —|0|
|[ksad_live_subscribe_end_dialog](02-xingye-ui-atlas.html#ksad_live_subscribe_end_dialog)|FrameLayout  → FrameLayout|— / —|0|
|[ksad_live_system_notice_item](02-xingye-ui-atlas.html#ksad_live_system_notice_item)|LinearLayout  → ksad_content|— / —|0|
|[ksad_logo_layout](02-xingye-ui-atlas.html#ksad_logo_layout)|LinearLayout  → ksad_logo_icon、ksad_logo_text|— / —|0|
|[ksad_merchant_landing_view](02-xingye-ui-atlas.html#ksad_merchant_landing_view)|LinearLayout  → ksad_kwad_web_title_bar、ksad_merchant_web_container|ksad_kwad_web_title_bar / —|0|
|[ksad_native_live_layout](02-xingye-ui-atlas.html#ksad_native_live_layout)|AdBasePvFrameLayout  → ksad_live_container、ksad_web_card_webView|— / —|0|
|[ksad_native_rotate_layout](02-xingye-ui-atlas.html#ksad_native_rotate_layout)|KSFrameLayout  → rotate_bg、rotate_line、rotate_phone、rotate_alpha_phone|— / —|0|
|[ksad_native_tk_card_layout](02-xingye-ui-atlas.html#ksad_native_tk_card_layout)|KSFrameLayout |— / ksad_native_tk_container|0|
|[ksad_native_video_layout](02-xingye-ui-atlas.html#ksad_native_video_layout)|AdBasePvFrameLayout  → ksad_video_player、ksad_video_progress、ksad_video_network_unavailable、ksad_video_first_frame、ksad_data_flow_container、ksad_video_error_container|ksad_video_network_unavailable、ksad_data_flow_container、ksad_video_error_container、ksad_video_complete_app_container、ksad_video_complete_h5_container / —|0|
|[ksad_no_title_common_dialog_content_layout](02-xingye-ui-atlas.html#ksad_no_title_common_dialog_content_layout)|FrameLayout  → ksad_no_title_common_content_layout|— / —|0|
|[ksad_notification_download_completed](02-xingye-ui-atlas.html#ksad_notification_download_completed)|LinearLayout  → ksad_download_icon、LinearLayout、ksad_download_install|— / —|0|
|[ksad_notification_download_progress_with_control](02-xingye-ui-atlas.html#ksad_notification_download_progress_with_control)|LinearLayout  → ksad_download_icon、RelativeLayout、ksad_download_control_view|— / —|0|
|[ksad_notification_download_progress_without_control](02-xingye-ui-atlas.html#ksad_notification_download_progress_without_control)|LinearLayout  → ksad_download_icon、RelativeLayout|— / —|0|
|[ksad_only_view](02-xingye-ui-atlas.html#ksad_only_view)|View |— / —|0|
|[ksad_play_card_default_info](02-xingye-ui-atlas.html#ksad_play_card_default_info)|LinearLayout  → ksad_splash_default_icon、ksad_splash_default_title、ksad_splash_default_img、ksad_splash_default_desc、ksad_splash_default_tips|— / —|0|
|[ksad_playable_end_info](02-xingye-ui-atlas.html#ksad_playable_end_info)|FrameLayout  → ksad_playabale_end_blur_img、ksad_playabale_end_content、ksad_playabale_logo|ksad_playabale_end_card、ksad_playabale_end_blur_img / —|0|
|[ksad_playable_pre_tips](02-xingye-ui-atlas.html#ksad_playable_pre_tips)|LinearLayout  → ksad_playabel_pre_tips_icon、ksad_playabel_pre_tips_text|ksad_playable_pre_tips_root / —|0|
|[ksad_promote_ad_click](02-xingye-ui-atlas.html#ksad_promote_ad_click)|RelativeLayout  → ksad_center、ksad_top_left、ksad_outside_circle、ksad_inside_circle、ksad_hand、TextView|— / ksad_outside_circle、ksad_inside_circle|0|
|[ksad_push_ad_container](02-xingye-ui-atlas.html#ksad_push_ad_container)|KSFrameLayout |— / —|0|
|[ksad_reward_actionbar_live_shop](02-xingye-ui-atlas.html#ksad_reward_actionbar_live_shop)|RelativeLayout  → ksad_reward_live_kwai_logo、ksad_live_actionbar_btn、LinearLayout|— / —|0|
|[ksad_reward_actionbar_origin_live_base](02-xingye-ui-atlas.html#ksad_reward_actionbar_origin_live_base)|LinearLayout  → ksad_reward_origin_live_base1、LinearLayout|ksad_reward_origin_live_base1、ksad_reward_live_kwai_logo / —|0|
|[ksad_reward_apk_info_card](02-xingye-ui-atlas.html#ksad_reward_apk_info_card)|KSFrameLayout  → ksad_reward_apk_info_card_native_container、ksad_reward_apk_info_card_h5|ksad_reward_apk_info_card_native_container、ksad_reward_apk_info_card_h5 / —|0|
|[ksad_reward_apk_info_card_native](02-xingye-ui-atlas.html#ksad_reward_apk_info_card_native)|RelativeLayout  → LinearLayout、ksad_reward_apk_info_install_container、ksad_reward_apk_info_desc|ksad_reward_apk_info_desc_2 / —|0|
|[ksad_reward_apk_info_card_tag_item](02-xingye-ui-atlas.html#ksad_reward_apk_info_card_tag_item)|TextView |— / —|0|
|[ksad_reward_apk_info_card_tag_white_item](02-xingye-ui-atlas.html#ksad_reward_apk_info_card_tag_white_item)|TextView |— / —|0|
|[ksad_reward_coupon_dialog](02-xingye-ui-atlas.html#ksad_reward_coupon_dialog)|FrameLayout  → ksad_coupon_dialog_bg、ksad_coupon_dialog_card|— / —|0|
|[ksad_reward_demo](02-xingye-ui-atlas.html#ksad_reward_demo)|FrameLayout  → ksad_demo_webview|— / —|0|
|[ksad_reward_detail_top_toolbar](02-xingye-ui-atlas.html#ksad_reward_detail_top_toolbar)|RelativeLayout  → ksad_video_count_down、LinearLayout、ksad_video_sound_switch、ksad_detail_reward_icon、LinearLayout|ksad_detail_reward_icon、ksad_detail_call_btn、ksad_top_toolbar_close_tip、ksad_detail_close_btn / —|0|
|[ksad_reward_end_top_toolbar](02-xingye-ui-atlas.html#ksad_reward_end_top_toolbar)|RelativeLayout  → ksad_end_reward_icon_layout、ksad_end_left_call_btn、LinearLayout|ksad_end_reward_icon_layout、ksad_end_reward_icon、ksad_end_left_call_btn、ksad_end_right_call_btn、ksad_end_close_btn / —|0|
|[ksad_reward_jinniu_dialog](02-xingye-ui-atlas.html#ksad_reward_jinniu_dialog)|FrameLayout  → LinearLayout|— / —|0|
|[ksad_reward_jinniu_end](02-xingye-ui-atlas.html#ksad_reward_jinniu_end)|RelativeLayout  → ksad_reward_jinniu_end_card|ksad_reward_jinniu_end_card_root / —|0|
|[ksad_reward_live_end_page](02-xingye-ui-atlas.html#ksad_reward_live_end_page)|KSRelativeLayout  → ksad_live_end_page_bg、KsView、ksad_live_end_page_author_icon、ksad_author_name_txt、ksad_live_end_txt、ksad_live_end_bottom_divider|— / —|0|
|[ksad_reward_live_end_page_landscape](02-xingye-ui-atlas.html#ksad_reward_live_end_page_landscape)|KSRelativeLayout  → ksad_live_end_page_bg_landscape、KsView、RelativeLayout、RelativeLayout|— / —|0|
|[ksad_reward_order_card](02-xingye-ui-atlas.html#ksad_reward_order_card)|KSFrameLayout  → ksad_reward_order_kwai_logo、LinearLayout|ksad_reward_order_root / —|0|
|[ksad_reward_order_card_coupon](02-xingye-ui-atlas.html#ksad_reward_order_card_coupon)|KSCouponLabelTextView |— / —|0|
|[ksad_reward_order_dialog](02-xingye-ui-atlas.html#ksad_reward_order_dialog)|FrameLayout  → KSFrameLayout|— / —|0|
|[ksad_reward_order_end_dialog](02-xingye-ui-atlas.html#ksad_reward_order_end_dialog)|RelativeLayout  → ksad_reward_order_end_card|— / —|0|
|[ksad_reward_order_jinniu](02-xingye-ui-atlas.html#ksad_reward_order_jinniu)|KSLinearLayout  → LinearLayout、FrameLayout|ksad_reward_jinniu_root / —|0|
|[ksad_reward_playend_native](02-xingye-ui-atlas.html#ksad_reward_playend_native)|merge  → ksad_video_tail_frame、ksad_playend_native_jinniu、ksad_playable_end_stub|ksad_video_tail_frame / —|0|
|[ksad_reward_task_dialog_dash](02-xingye-ui-atlas.html#ksad_reward_task_dialog_dash)|DividerView |— / —|0|
|[ksad_reward_task_launch_app_dialog](02-xingye-ui-atlas.html#ksad_reward_task_launch_app_dialog)|FrameLayout  → RelativeLayout|— / —|0|
|[ksad_reward_task_step_item_checked](02-xingye-ui-atlas.html#ksad_reward_task_step_item_checked)|LinearLayout  → ksad_reward_task_step_item_icon、ksad_reward_task_step_item_text|— / —|0|
|[ksad_reward_task_step_item_unchecked](02-xingye-ui-atlas.html#ksad_reward_task_step_item_unchecked)|LinearLayout  → ksad_reward_task_step_item_icon_text、ksad_reward_task_step_item_text|— / —|0|
|[ksad_reward_time_close_dialog](02-xingye-ui-atlas.html#ksad_reward_time_close_dialog)|FrameLayout  → LinearLayout|— / —|0|
|[ksad_reward_video_area](02-xingye-ui-atlas.html#ksad_reward_video_area)|LinearLayout  → ksad_reward_play_layout、ksad_play_right_area|ksad_right_area_webview / —|0|
|[ksad_seconed_confirm_dialog_layout](02-xingye-ui-atlas.html#ksad_seconed_confirm_dialog_layout)|LinearLayout  → LinearLayout|— / —|0|
|[ksad_shake_center](02-xingye-ui-atlas.html#ksad_shake_center)|LinearLayout  → ksad_shake_center_circle_area、ksad_shake_center_sub_title|— / —|0|
|[ksad_shake_tips_title](02-xingye-ui-atlas.html#ksad_shake_tips_title)|FrameLayout  → ImageView、ksad_shake_tips_label|— / —|0|
|[ksad_skip_view](02-xingye-ui-atlas.html#ksad_skip_view)|merge  → ksad_skip_view_skip、ksad_skip_view_divider、ksad_skip_view_timer|— / —|0|
|[ksad_slide_backup_layout](02-xingye-ui-atlas.html#ksad_slide_backup_layout)|FrameLayout  → ksad_slide_backup_hand、ksad_slide_backup_round_bg、LinearLayout|— / —|0|
|[ksad_slide_detail_top_layout](02-xingye-ui-atlas.html#ksad_slide_detail_top_layout)|FrameLayout |— / —|0|
|[ksad_splash_action_native](02-xingye-ui-atlas.html#ksad_splash_action_native)|FrameLayout  → ksad_splash_actionbar_native|— / —|0|
|[ksad_splash_bottom_view](02-xingye-ui-atlas.html#ksad_splash_bottom_view)|AdBaseFrameLayout  → ksad_shake_layout、ksad_rotate_layout、ksad_slide_layout、ksad_rotate_combo_layout、ksad_shake_combo_layout、ksad_slide_combo_layout|— / —|0|
|[ksad_splash_end_card_area](02-xingye-ui-atlas.html#ksad_splash_end_card_area)|LinearLayout  → ksad_ad_endcard_title_view、ksad_splash_end_card_giftbox_view、ksad_splash_endcard_actionbar、ksad_ad_endcard_close_root|ksad_ad_btn_sub_title / —|0|
|[ksad_splash_end_card_area_land](02-xingye-ui-atlas.html#ksad_splash_end_card_area_land)|LinearLayout  → ksad_ad_endcard_title_view、ksad_splash_end_card_giftbox_view、ksad_splash_endcard_actionbar、ksad_ad_endcard_close_root|ksad_ad_btn_sub_title / —|0|
|[ksad_splash_end_card_native](02-xingye-ui-atlas.html#ksad_splash_end_card_native)|KSFrameLayout  → ksad_splash_end_card_native_bg、ksad_splash_end_card_native_dialog_root、ksad_ad_developer_text、ksad_compliance_splash_endcard|ksad_splash_end_card_native_root、ksad_ad_developer_text、ksad_compliance_splash_endcard / —|0|
|[ksad_splash_rotate_combo_layout](02-xingye-ui-atlas.html#ksad_splash_rotate_combo_layout)|FrameLayout  → ksad_rotate_combo_slide_round_img、LinearLayout|ksad_rotate_combo_root / —|0|
|[ksad_splash_rotate_layout](02-xingye-ui-atlas.html#ksad_splash_rotate_layout)|LinearLayout  → ksad_rotate_view、ksad_rotate_text、ksad_rotate_action|ksad_rotate_root / —|0|
|[ksad_splash_screen_layout](02-xingye-ui-atlas.html#ksad_splash_screen_layout)|AdBaseFrameLayout  → splash_play_card_view、splash_full_tk_play_card_view、splash_end_card_view、ksad_splash_endcard_view_stub|splash_play_card_view、ksad_splash_background、ksad_splash_default_image_view_container、ksad_splash_actionbar_full_screen、ksad_splash_actionbar_native_stub、ksad_splash_webv|0|
|[ksad_splash_shake_combo_layout](02-xingye-ui-atlas.html#ksad_splash_shake_combo_layout)|FrameLayout  → ksad_shake_combo_button_spread、ksad_shake_combo_slide_popup_view|ksad_shake_combo_root / —|0|
|[ksad_splash_shake_layout](02-xingye-ui-atlas.html#ksad_splash_shake_layout)|LinearLayout  → ksad_shake_view、ksad_shake_text、ksad_shake_action|ksad_shake_root / —|0|
|[ksad_splash_slide_combo_layout](02-xingye-ui-atlas.html#ksad_splash_slide_combo_layout)|FrameLayout  → ksad_slide_combo_slide_hand、ksad_slide_combo_round_bg、LinearLayout|ksad_slide_combo_root / —|0|
|[ksad_splash_slidelayout](02-xingye-ui-atlas.html#ksad_splash_slidelayout)|LinearLayout  → ksad_splash_slideView、LinearLayout|— / —|0|
|[ksad_split_land_page](02-xingye-ui-atlas.html#ksad_split_land_page)|RelativeLayout  → ksad_split_land_ad_feed_video、ksad_video_webView、ksad_web_tip_bar|— / —|0|
|[ksad_split_mini_video](02-xingye-ui-atlas.html#ksad_split_mini_video)|FrameLayout  → ksad_split_texture、ksad_video_container、ksad_split_mini_close_btn|— / —|0|
|[ksad_tk_page](02-xingye-ui-atlas.html#ksad_tk_page)|AdBaseFrameLayout  → ksad_kwad_web_title_bar、ksad_js_container|— / —|0|
|[ksad_toast_corner](02-xingye-ui-atlas.html#ksad_toast_corner)|FrameLayout  → ksad_message_toast_txt|— / —|0|
|[ksad_toast_success](02-xingye-ui-atlas.html#ksad_toast_success)|FrameLayout  → LinearLayout|— / —|0|
|[ksad_video_action_bar_landscape_layout](02-xingye-ui-atlas.html#ksad_video_action_bar_landscape_layout)|ActionBarAppLandscape |— / —|0|
|[ksad_video_action_bar_portrait_layout](02-xingye-ui-atlas.html#ksad_video_action_bar_portrait_layout)|ActionBarAppPortrait |— / —|0|
|[ksad_video_actionbar_app_landscape](02-xingye-ui-atlas.html#ksad_video_actionbar_app_landscape)|LinearLayout  → ksad_app_icon、LinearLayout、FrameLayout|ksad_app_score、ksad_app_download_count、ksad_app_desc / —|0|
|[ksad_video_actionbar_app_portrait](02-xingye-ui-atlas.html#ksad_video_actionbar_app_portrait)|LinearLayout  → ksad_app_icon、LinearLayout、FrameLayout|ksad_app_desc、ksad_app_score、ksad_app_download_count / —|0|
|[ksad_video_actionbar_h5](02-xingye-ui-atlas.html#ksad_video_actionbar_h5)|LinearLayout  → ksad_h5_ad_desc、FrameLayout|— / —|0|
|[ksad_video_close_dialog](02-xingye-ui-atlas.html#ksad_video_close_dialog)|FrameLayout  → LinearLayout|— / —|0|
|[ksad_video_close_extend_dialog](02-xingye-ui-atlas.html#ksad_video_close_extend_dialog)|FrameLayout  → FrameLayout|— / —|0|
|[ksad_video_play_bar_app_portrait_for_live](02-xingye-ui-atlas.html#ksad_video_play_bar_app_portrait_for_live)|RelativeLayout  → ksad_reward_app_download_btn|— / —|0|
|[ksad_video_tf_bar_app_landscape](02-xingye-ui-atlas.html#ksad_video_tf_bar_app_landscape)|RelativeLayout  → ksad_app_icon、ksad_app_name、ksad_app_score、ksad_reward_apk_info_tags、ksad_app_download_count、ksad_app_introduce|ksad_app_score、ksad_reward_apk_info_tags、ksad_app_download_count、ksad_reward_apk_info_install_container / —|0|
|[ksad_video_tf_bar_app_portrait_horizontal](02-xingye-ui-atlas.html#ksad_video_tf_bar_app_portrait_horizontal)|LinearLayout  → ksad_app_icon、ksad_app_name、ksad_app_score、ksad_reward_apk_info_tags、ksad_app_download_count、ksad_app_introduce|ksad_app_score、ksad_reward_apk_info_tags、ksad_app_download_count、ksad_reward_apk_info_install_container / —|0|
|[ksad_video_tf_bar_app_portrait_vertical](02-xingye-ui-atlas.html#ksad_video_tf_bar_app_portrait_vertical)|LinearLayout  → ksad_app_icon、ksad_app_name、ksad_app_score、ksad_reward_apk_info_tags、ksad_app_download_count、ksad_app_introduce|ksad_app_score、ksad_reward_apk_info_tags、ksad_app_download_count、ksad_reward_apk_info_install_container / —|0|
|[ksad_video_tf_bar_h5_landscape](02-xingye-ui-atlas.html#ksad_video_tf_bar_h5_landscape)|LinearLayout  → ksad_tf_h5_ad_desc、ksad_tf_h5_open_btn|— / —|0|
|[ksad_video_tf_bar_h5_portrait_horizontal](02-xingye-ui-atlas.html#ksad_video_tf_bar_h5_portrait_horizontal)|LinearLayout  → ksad_tf_h5_ad_desc、ksad_tf_h5_open_btn|— / —|0|
|[ksad_video_tf_bar_h5_portrait_vertical](02-xingye-ui-atlas.html#ksad_video_tf_bar_h5_portrait_vertical)|LinearLayout  → ksad_tf_h5_ad_desc、ksad_tf_h5_open_btn|— / —|0|
|[ksad_video_tf_view_landscape_horizontal](02-xingye-ui-atlas.html#ksad_video_tf_view_landscape_horizontal)|RelativeLayout  → ksad_video_thumb_img、ksad_video_app_tail_frame、ksad_video_h5_tail_frame、ksad_video_tf_logo|ksad_video_app_tail_frame、ksad_video_h5_tail_frame / —|0|
|[ksad_video_tf_view_landscape_vertical](02-xingye-ui-atlas.html#ksad_video_tf_view_landscape_vertical)|RelativeLayout  → ksad_video_thumb_container、ksad_video_app_tail_frame、ksad_video_h5_tail_frame、ksad_video_tf_logo|ksad_video_app_tail_frame、ksad_video_h5_tail_frame / —|0|
|[ksad_video_tf_view_portrait_horizontal](02-xingye-ui-atlas.html#ksad_video_tf_view_portrait_horizontal)|LinearLayout  → video_cover、ksad_video_app_tail_frame、ksad_video_h5_tail_frame|ksad_video_app_tail_frame、ksad_video_h5_tail_frame / —|0|
|[ksad_video_tf_view_portrait_vertical](02-xingye-ui-atlas.html#ksad_video_tf_view_portrait_vertical)|RelativeLayout  → ksad_video_thumb_img、ksad_video_tail_frame_container、ksad_video_tf_logo|ksad_video_app_tail_frame、ksad_video_h5_tail_frame / —|0|
|[ksad_video_tk_dialog_layout](02-xingye-ui-atlas.html#ksad_video_tk_dialog_layout)|KSFrameLayout  → ksad_tk_dialog_container|— / —|0|
|[ksad_web_exit_intercept_content_layout](02-xingye-ui-atlas.html#ksad_web_exit_intercept_content_layout)|FrameLayout  → ksad_exit_intercept_content_layout|— / —|0|
|[ksad_yoda_web_container](02-xingye-ui-atlas.html#ksad_yoda_web_container)|KSFrameLayout  → ksad_yoda_dialog_container|— / —|0|

### layout

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[layout_bd_oauth_sdk_loading_timeout](02-xingye-ui-atlas.html#layout_bd_oauth_sdk_loading_timeout)|LinearLayout  → ImageView、TextView、btn_retry|— / —|0|
|[layout_bd_oauth_sdk_network_unavailable](02-xingye-ui-atlas.html#layout_bd_oauth_sdk_network_unavailable)|LinearLayout  → ImageView、TextView、btn_network_settings|— / —|0|
|[layout_bd_oauth_sdk_title_bar](02-xingye-ui-atlas.html#layout_bd_oauth_sdk_title_bar)|RelativeLayout  → oauth_title_back、oauth_title、View|— / —|0|
|[layout_bd_oauth_sdk_webview_with_title](02-xingye-ui-atlas.html#layout_bd_oauth_sdk_webview_with_title)|LinearLayout  → layout_bd_oauth_sdk_title_bar、oauth_webview_container|— / —|0|
|[layout_content](02-xingye-ui-atlas.html#layout_content)|FrameLayout  → backgroundView、contentLayout|— / —|0|
|[layout_persona_edit_form](02-xingye-ui-atlas.html#layout_persona_edit_form)|ConstraintLayout  → TvNicknameTitle、EtNickname、TvGenderTitle、LayoutGenderOptions、TvPersonaTitle、EtPersona|— / —|17|
|[layout_prompt_loading_container](02-xingye-ui-atlas.html#layout_prompt_loading_container)|ConstraintLayout  → avatarPlaceholder、namePlaceholder、descPlaceholder|— / —|0|
|[layout_sidebar_global_persona](02-xingye-ui-atlas.html#layout_sidebar_global_persona)|ConstraintLayout  → LayoutAvatarContainer、TvAddPersona、TvManagePersona|TvAddPersona、TvManagePersona / —|17|
|[layout_sidebar_npc_persona](02-xingye-ui-atlas.html#layout_sidebar_npc_persona)|ConstraintLayout  → ivDecoAvatar、viewAddCircle、ivAddIcon、TvAddPersona、TvManagePersona|TvAddPersona、TvManagePersona / —|17|
|[layout_user_role_setting_header](02-xingye-ui-atlas.html#layout_user_role_setting_header)|ConstraintLayout  → IvBack、TvTitle、IvInfo|IvInfo / —|0|

### level

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[level_detail_activity](02-xingye-ui-atlas.html#level_detail_activity)|FrameLayout  → root_view、guideView|root_view、guideView / —|6|
|[level_detail_dialog_pag](02-xingye-ui-atlas.html#level_detail_dialog_pag)|ConstraintLayout  → guidePagView|— / —|0|
|[level_detail_fragment](02-xingye-ui-atlas.html#level_detail_fragment)|FrameLayout  → level_detail|— / —|0|
|[level_detail_fragment_benefits_list](02-xingye-ui-atlas.html#level_detail_fragment_benefits_list)|LinearLayout  → ConstraintLayout、button_close|— / —|2|
|[level_detail_fragment_honor_up](02-xingye-ui-atlas.html#level_detail_fragment_honor_up)|ConstraintLayout  → background、mask、line、pag_background、pag_container、close_tips|line、close_tips / —|4|
|[level_detail_fragment_level_up](02-xingye-ui-atlas.html#level_detail_fragment_level_up)|ConstraintLayout  → background、mask、line、pag_background、pag_container、close_tips|line、close_tips / —|4|
|[level_detail_item_benefit](02-xingye-ui-atlas.html#level_detail_item_benefit)|ConstraintLayout  → benefit_icon、benefit_title、benefit_desc、benefit_locked_icon、benefit_flag_new|benefit_locked_icon、benefit_flag_new / —|2|
|[level_detail_item_benefit_claimed](02-xingye-ui-atlas.html#level_detail_item_benefit_claimed)|ConstraintLayout  → icon_group、title|— / —|2|
|[level_detail_item_benefit_empty](02-xingye-ui-atlas.html#level_detail_item_benefit_empty)|WeaverTextView |— / —|0|
|[level_detail_item_benefit_summary](02-xingye-ui-atlas.html#level_detail_item_benefit_summary)|ConstraintLayout  → claim、WeaverTextView|— / —|0|
|[level_detail_item_level_summary](02-xingye-ui-atlas.html#level_detail_item_level_summary)|ConstraintLayout  → summary_title、summary_info、summary_flow、ImageView|— / —|0|
|[level_detail_item_milestone_summary](02-xingye-ui-atlas.html#level_detail_item_milestone_summary)|ConstraintLayout  → claim、WeaverTextView|— / —|8|
|[level_detail_item_packages_purcharse](02-xingye-ui-atlas.html#level_detail_item_packages_purcharse)|merge  → packages_info、action、packages_locked_icon、packages_close_icon|packages_locked_icon / —|3|
|[level_detail_item_task](02-xingye-ui-atlas.html#level_detail_item_task)|ConstraintLayout  → descClickArea、task_icon、action_text、action_icon、barrier、task_title|— / —|4|
|[level_detail_item_task_summary](02-xingye-ui-atlas.html#level_detail_item_task_summary)|ConstraintLayout  → more、title|— / —|0|
|[level_detail_widget_bottom_indicator](02-xingye-ui-atlas.html#level_detail_widget_bottom_indicator)|ConstraintLayout  → honorIcon、honorReachedIcon、redDot、honorName|honorReachedIcon、redDot / —|9|
|[level_detail_widget_honor_info](02-xingye-ui-atlas.html#level_detail_widget_honor_info)|merge  → honor_desc_container、honor_angle_fill、honor_npc_img、honor_tab|— / —|0|
|[level_detail_widget_honor_npc_image](02-xingye-ui-atlas.html#level_detail_widget_honor_npc_image)|merge  → ConstraintLayout、dynamic_video|— / —|5|
|[level_detail_widget_honor_status](02-xingye-ui-atlas.html#level_detail_widget_honor_status)|merge  → honor_bg、honor_bg_extra、honor_container、honor_title_container、honor_level、divider|tips_level_locked、exp_reached_group / —|22|
|[level_detail_widget_honor_tab_level](02-xingye-ui-atlas.html#level_detail_widget_honor_tab_level)|merge  → background_display、tab_container|— / —|7|
|[level_detail_widget_item_level](02-xingye-ui-atlas.html#level_detail_widget_item_level)|ConstraintLayout  → level_selector、level_text、redDot|— / —|7|
|[level_gift_pack_charge_dialog](02-xingye-ui-atlas.html#level_gift_pack_charge_dialog)|FrameLayout  → CoordinatorLayout|— / —|0|

### live

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[live_init_progress_dialog](02-xingye-ui-atlas.html#live_init_progress_dialog)|RelativeLayout  → progress_bar、live_progress_cancel、TextView|— / —|0|

### login

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[login_no_phone_num_facade](02-xingye-ui-atlas.html#login_no_phone_num_facade)|ConstraintLayout  → exitBtn、debugTokenTv、logoIc、phoneLoginBtn、phoneIc、phoneTV|— / —|1|
|[login_one_key_dialog_layout](02-xingye-ui-atlas.html#login_one_key_dialog_layout)|FrameLayout  → exitBtn、helpBtn、scrollBarView、oneKeyLoginIcIv、oneKeyLoginTitleTv|scrollBarView / —|0|
|[login_one_key_layout](02-xingye-ui-atlas.html#login_one_key_layout)|FrameLayout  → exitBtn、helpBtn、oneKeyLoginIcIv|— / —|1|
|[login_telephone_fragment](02-xingye-ui-atlas.html#login_telephone_fragment)|FrameLayout  → ConstraintLayout|— / —|0|

### m3

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[m3_alert_dialog](02-xingye-ui-atlas.html#m3_alert_dialog)|AlertDialogLayout  → m3_alert_dialog_title、contentPanel、customPanel、m3_alert_dialog_actions|scrollIndicatorUp、textSpacerNoTitle、textSpacerNoButtons、scrollIndicatorDown / —|0|
|[m3_alert_dialog_actions](02-xingye-ui-atlas.html#m3_alert_dialog_actions)|ScrollView  → ButtonBarLayout|— / —|0|
|[m3_alert_dialog_title](02-xingye-ui-atlas.html#m3_alert_dialog_title)|LinearLayout  → title_template、titleDividerNoCustom|titleDividerNoCustom / —|0|

### main

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[main](02-xingye-ui-atlas.html#main)|LinearLayout  → TextView|— / —|0|
|[main_bottom_btn_layout](02-xingye-ui-atlas.html#main_bottom_btn_layout)|ConstraintLayout  → badgeBarrier、image、lottieImage、lottie_red_dot、lottie_img_badge、image_text_container|image、lottie_red_dot、lottie_img_badge、image_text_container、image_text_red_dot、image_text_badge、main_image、main_img_badge、main_image_red_dot、main_text、text_red_dot、text_ba|85|
|[main_bottom_btn_template_layout](02-xingye-ui-atlas.html#main_bottom_btn_template_layout)|FrameLayout  → templateIcon、ImageView|— / —|0|
|[main_bottom_navigation_bar_layout](02-xingye-ui-atlas.html#main_bottom_navigation_bar_layout)|ConstraintLayout  → divider、tab_container|— / —|7|
|[main_fragment](02-xingye-ui-atlas.html#main_fragment)|FrameLayout  → mainContainer、bottomNavigationBar|— / —|5|
|[main_guide_activity](02-xingye-ui-atlas.html#main_guide_activity)|ConstraintLayout  → vp_guide、bottom_gradient、next、indicator、skip|— / —|5|
|[main_guide_fragment_image](02-xingye-ui-atlas.html#main_guide_fragment_image)|ImageView |— / —|3|
|[main_guide_fragment_preference_select](02-xingye-ui-atlas.html#main_guide_fragment_preference_select)|LinearLayout  → FrameLayout、FrameLayout|retryLyt / —|7|
|[main_guide_item_graphic_preference](02-xingye-ui-atlas.html#main_guide_item_graphic_preference)|ConstraintLayout  → image、title|— / —|2|
|[main_guide_item_tag_flow_preference](02-xingye-ui-atlas.html#main_guide_item_tag_flow_preference)|TagFlowLayout |— / —|0|
|[main_guide_title_preference](02-xingye-ui-atlas.html#main_guide_title_preference)|FrameLayout  → preference_title|— / —|0|
|[main_onboarding_dialog_year_picker](02-xingye-ui-atlas.html#main_onboarding_dialog_year_picker)|FrameLayout  → ConstraintLayout|— / —|1|
|[main_onboarding_fragment](02-xingye-ui-atlas.html#main_onboarding_fragment)|ConstraintLayout  → scroll_container、action_container|minor_notice、gender_preference_select_subtitle、gender_preference_lyt、age_all_sub_title、reset_age / —|11|
|[main_onboarding_fragment_container](02-xingye-ui-atlas.html#main_onboarding_fragment_container)|ConstraintLayout  → bgIv、background_shadow、container_half|— / —|4|
|[main_onboarding_fragment_v2](02-xingye-ui-atlas.html#main_onboarding_fragment_v2)|ConstraintLayout  → scroll_container、age_session_all|age_all_sub_title / —|3|
|[main_onboarding_gender_select](02-xingye-ui-atlas.html#main_onboarding_gender_select)|FrameLayout  → halfModeGroup、btn_next|— / —|5|
|[main_onboarding_item_age](02-xingye-ui-atlas.html#main_onboarding_item_age)|WeaverTextView |— / —|4|
|[main_onboarding_item_gender_preference](02-xingye-ui-atlas.html#main_onboarding_item_gender_preference)|WeaverTextView |— / —|3|
|[main_onboarding_item_year](02-xingye-ui-atlas.html#main_onboarding_item_year)|ConstraintLayout |— / —|0|
|[main_splash_activity](02-xingye-ui-atlas.html#main_splash_activity)|FrameLayout  → logic_container、splash_bg、splash_icon|— / —|4|

### market

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[market_center_fragment](02-xingye-ui-atlas.html#market_center_fragment)|ConstraintLayout  → market_sub_VP、header_lyt、tab_container、sorter_bg_container、basic_btn|sorter_bg_container / —|3|
|[market_detail_fragment](02-xingye-ui-atlas.html#market_detail_fragment)|FrameLayout  → commonStatusView|— / —|0|
|[market_feed_card_item](02-xingye-ui-atlas.html#market_feed_card_item)|ConstraintLayout  → container、play_icon、info_container、npc_name_tv|play_icon / —|1|
|[market_feed_end_item](02-xingye-ui-atlas.html#market_feed_end_item)|FrameLayout  → no_more_tv|— / —|0|
|[market_filter_select_view](02-xingye-ui-atlas.html#market_filter_select_view)|ConstraintLayout  → selectContainer、commonConfirmDiv、commonConfirmMidDiv、cancel_button、confirm_button|— / —|3|
|[market_sorted_item](02-xingye-ui-atlas.html#market_sorted_item)|LinearLayout  → sorted_text、select|— / —|0|
|[market_tab_layout](02-xingye-ui-atlas.html#market_tab_layout)|FrameLayout  → text1|— / —|0|

### material

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[material_chip_input_combo](02-xingye-ui-atlas.html#material_chip_input_combo)|ChipTextInputComboView |— / —|0|
|[material_clock_display](02-xingye-ui-atlas.html#material_clock_display)|LinearLayout  → material_hour_tv、material_clock_display_divider、material_minute_tv|— / —|0|
|[material_clock_display_divider](02-xingye-ui-atlas.html#material_clock_display_divider)|TextView |— / —|0|
|[material_clock_period_toggle](02-xingye-ui-atlas.html#material_clock_period_toggle)|MaterialButtonToggleGroup  → material_clock_period_am_button、material_clock_period_pm_button|material_clock_period_toggle / —|0|
|[material_clockface_textview](02-xingye-ui-atlas.html#material_clockface_textview)|TextView |TextView / —|0|
|[material_clockface_view](02-xingye-ui-atlas.html#material_clockface_view)|merge  → material_clock_hand|— / —|0|
|[material_radial_view_group](02-xingye-ui-atlas.html#material_radial_view_group)|merge  → circle_center|— / —|0|
|[material_textinput_timepicker](02-xingye-ui-atlas.html#material_textinput_timepicker)|LinearLayout  → material_timepicker_textinput_display、material_clock_period_toggle|— / —|0|
|[material_time_chip](02-xingye-ui-atlas.html#material_time_chip)|Chip |— / —|0|
|[material_time_input](02-xingye-ui-atlas.html#material_time_input)|TextInputLayout  → material_timepicker_edit_text、material_label|— / —|0|
|[material_timepicker](02-xingye-ui-atlas.html#material_timepicker)|merge  → material_clock_display、material_clock_period_toggle、material_clock_face|— / —|0|
|[material_timepicker_dialog](02-xingye-ui-atlas.html#material_timepicker_dialog)|ConstraintLayout  → header_title、barrier、material_timepicker_view、material_textinput_timepicker、material_timepicker_mode_button、material_timepicker_cancel_button|material_timepicker_view / —|0|
|[material_timepicker_textinput_display](02-xingye-ui-atlas.html#material_timepicker_textinput_display)|LinearLayout  → material_hour_text_input、material_clock_display_divider、material_minute_text_input|— / —|0|

### media3

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[media3_notification_media_action](02-xingye-ui-atlas.html#media3_notification_media_action)|ImageButton |— / —|0|
|[media3_notification_template_big_media](02-xingye-ui-atlas.html#media3_notification_template_big_media)|RelativeLayout  → notification_template_icon_group、notification_template_lines_media、media_actions、action_divider|— / —|0|
|[media3_notification_template_big_media_custom](02-xingye-ui-atlas.html#media3_notification_template_big_media_custom)|RelativeLayout  → notification_template_icon_group、notification_main_column_container、media_actions、action_divider|time、chronometer / —|0|
|[media3_notification_template_big_media_narrow](02-xingye-ui-atlas.html#media3_notification_template_big_media_narrow)|RelativeLayout  → icon、notification_template_lines_media、media_actions、action_divider|— / —|0|
|[media3_notification_template_big_media_narrow_custom](02-xingye-ui-atlas.html#media3_notification_template_big_media_narrow_custom)|RelativeLayout  → icon、notification_main_column_container、media_actions、action_divider|time、chronometer / —|0|
|[media3_notification_template_lines_media](02-xingye-ui-atlas.html#media3_notification_template_lines_media)|LinearLayout  → line1、text2、line3|time、chronometer、text2 / —|0|
|[media3_notification_template_media](02-xingye-ui-atlas.html#media3_notification_template_media)|LinearLayout  → notification_template_icon_group、notification_template_lines_media、media_actions、end_padder|— / —|0|
|[media3_notification_template_media_custom](02-xingye-ui-atlas.html#media3_notification_template_media_custom)|LinearLayout  → notification_template_icon_group、notification_main_column_container、media_actions、end_padder|time、chronometer / —|0|

### mobads

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[mobads_cutom_notification_layout](02-xingye-ui-atlas.html#mobads_cutom_notification_layout)|LinearLayout  → left_icon、RelativeLayout、btn_action|— / —|0|

### mpbase

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[mpbase_debug_clickable_text_item](02-xingye-ui-atlas.html#mpbase_debug_clickable_text_item)|LinearLayout  → ConstraintLayout、View|— / —|0|
|[mpbase_layout_debug_dialog](02-xingye-ui-atlas.html#mpbase_layout_debug_dialog)|LinearLayout  → TextView、View、rv|— / —|0|

### mtrl

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[mtrl_alert_dialog](02-xingye-ui-atlas.html#mtrl_alert_dialog)|AlertDialogLayout  → mtrl_alert_dialog_title、contentPanel、customPanel、mtrl_alert_dialog_actions|scrollIndicatorUp、textSpacerNoTitle、textSpacerNoButtons、scrollIndicatorDown / —|0|
|[mtrl_alert_dialog_actions](02-xingye-ui-atlas.html#mtrl_alert_dialog_actions)|ScrollView  → ButtonBarLayout|— / —|0|
|[mtrl_alert_dialog_title](02-xingye-ui-atlas.html#mtrl_alert_dialog_title)|LinearLayout  → title_template、titleDividerNoCustom|titleDividerNoCustom / —|0|
|[mtrl_alert_select_dialog_item](02-xingye-ui-atlas.html#mtrl_alert_select_dialog_item)|TextView |— / —|0|
|[mtrl_alert_select_dialog_multichoice](02-xingye-ui-atlas.html#mtrl_alert_select_dialog_multichoice)|CheckedTextView |— / —|0|
|[mtrl_alert_select_dialog_singlechoice](02-xingye-ui-atlas.html#mtrl_alert_select_dialog_singlechoice)|CheckedTextView |— / —|0|
|[mtrl_calendar_day](02-xingye-ui-atlas.html#mtrl_calendar_day)|TextView |— / —|0|
|[mtrl_calendar_day_of_week](02-xingye-ui-atlas.html#mtrl_calendar_day_of_week)|TextView |— / —|0|
|[mtrl_calendar_days_of_week](02-xingye-ui-atlas.html#mtrl_calendar_days_of_week)|GridView |— / —|0|
|[mtrl_calendar_horizontal](02-xingye-ui-atlas.html#mtrl_calendar_horizontal)|LinearLayout  → mtrl_calendar_month_navigation、mtrl_calendar_selection_frame|— / —|0|
|[mtrl_calendar_month](02-xingye-ui-atlas.html#mtrl_calendar_month)|MaterialCalendarGridView |— / —|0|
|[mtrl_calendar_month_labeled](02-xingye-ui-atlas.html#mtrl_calendar_month_labeled)|LinearLayout  → month_title、mtrl_calendar_month|— / —|0|
|[mtrl_calendar_month_navigation](02-xingye-ui-atlas.html#mtrl_calendar_month_navigation)|LinearLayout  → FrameLayout、month_navigation_previous、month_navigation_next|— / —|0|
|[mtrl_calendar_months](02-xingye-ui-atlas.html#mtrl_calendar_months)|RecyclerView |— / —|0|
|[mtrl_calendar_vertical](02-xingye-ui-atlas.html#mtrl_calendar_vertical)|LinearLayout  → mtrl_calendar_days_of_week、View、mtrl_calendar_months|— / —|0|
|[mtrl_calendar_year](02-xingye-ui-atlas.html#mtrl_calendar_year)|TextView |— / —|0|
|[mtrl_layout_snackbar](02-xingye-ui-atlas.html#mtrl_layout_snackbar)|view |— / —|0|
|[mtrl_layout_snackbar_include](02-xingye-ui-atlas.html#mtrl_layout_snackbar_include)|view  → snackbar_text、snackbar_action|snackbar_action / —|0|
|[mtrl_navigation_rail_item](02-xingye-ui-atlas.html#mtrl_navigation_rail_item)|merge  → navigation_bar_item_icon_container、navigation_bar_item_labels_group|— / navigation_bar_item_large_label_view|0|
|[mtrl_picker_actions](02-xingye-ui-atlas.html#mtrl_picker_actions)|LinearLayout  → cancel_button、confirm_button|— / —|0|
|[mtrl_picker_dialog](02-xingye-ui-atlas.html#mtrl_picker_dialog)|LinearLayout  → mtrl_picker_header_dialog、mtrl_calendar_main_pane|— / —|0|
|[mtrl_picker_fullscreen](02-xingye-ui-atlas.html#mtrl_picker_fullscreen)|LinearLayout  → mtrl_picker_header_fullscreen、mtrl_calendar_frame|— / —|0|
|[mtrl_picker_header_dialog](02-xingye-ui-atlas.html#mtrl_picker_header_dialog)|merge  → mtrl_picker_header、View|— / —|0|
|[mtrl_picker_header_fullscreen](02-xingye-ui-atlas.html#mtrl_picker_header_fullscreen)|merge  → LinearLayout、View|— / —|0|
|[mtrl_picker_header_selection_text](02-xingye-ui-atlas.html#mtrl_picker_header_selection_text)|TextView |— / —|0|
|[mtrl_picker_header_title_text](02-xingye-ui-atlas.html#mtrl_picker_header_title_text)|TextView |— / —|0|
|[mtrl_picker_header_toggle](02-xingye-ui-atlas.html#mtrl_picker_header_toggle)|CheckableImageButton |— / —|0|
|[mtrl_picker_text_input_date](02-xingye-ui-atlas.html#mtrl_picker_text_input_date)|FrameLayout  → mtrl_picker_text_input_date|— / —|0|
|[mtrl_picker_text_input_date_range](02-xingye-ui-atlas.html#mtrl_picker_text_input_date_range)|LinearLayout  → mtrl_picker_text_input_range_start、Space、mtrl_picker_text_input_range_end|— / —|0|

### native

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[native_ugc_bgm_fragment](02-xingye-ui-atlas.html#native_ugc_bgm_fragment)|ConstraintLayout  → top_bar、common_status_view|— / —|1|
|[native_ugc_bgm_tab_view](02-xingye-ui-atlas.html#native_ugc_bgm_tab_view)|ConstraintLayout  → text|— / —|1|

### note

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[note_book_avatars_view](02-xingye-ui-atlas.html#note_book_avatars_view)|merge  → ImageView、npcFigureIv、ImageView、userAvatarIv、ImageView|— / —|0|
|[note_book_item](02-xingye-ui-atlas.html#note_book_item)|FrameLayout  → ImageView、RoundCornerConstraintLayout、ImageView、bookCoverIv、ImageView|— / —|1|

### notebook

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[notebook_copyright_bottom_fragment](02-xingye-ui-atlas.html#notebook_copyright_bottom_fragment)|ConstraintLayout  → drag_line、titleTv、descTv、confirmTv|— / —|0|
|[notebook_price_bottom_fragment](02-xingye-ui-atlas.html#notebook_price_bottom_fragment)|RoundCornerConstraintLayout  → ImageView、ImageView、drag_line、scrollView|— / —|0|

### notice

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[notice_card_takeout_item](02-xingye-ui-atlas.html#notice_card_takeout_item)|LinearLayout  → WeaverTextView、CardView|— / —|3|
|[notice_card_takeout_item_old](02-xingye-ui-atlas.html#notice_card_takeout_item_old)|LinearLayout  → WeaverTextView、CardView|— / —|0|
|[notice_card_text_item](02-xingye-ui-atlas.html#notice_card_text_item)|ConstraintLayout  → titleTv、card、contentTv、timeTv|— / —|0|
|[notice_card_trade_item](02-xingye-ui-atlas.html#notice_card_trade_item)|LinearLayout  → WeaverTextView、CardView|— / —|0|
|[notice_comment_fragment](02-xingye-ui-atlas.html#notice_comment_fragment)|ConstraintLayout  → topBarLyt、recyclerView|— / —|0|
|[notice_comment_item](02-xingye-ui-atlas.html#notice_comment_item)|ConstraintLayout  → avatarIv、nameTv、timeTv、replyTv、commentTv|— / —|0|
|[notice_common_list_item](02-xingye-ui-atlas.html#notice_common_list_item)|ConstraintLayout  → hot_zone_guideline、View、View、avatarIv、action_img、nameTv|— / —|3|
|[notice_follow_fragment](02-xingye-ui-atlas.html#notice_follow_fragment)|ConstraintLayout  → topBarLyt、recyclerView|— / —|0|
|[notice_fragment](02-xingye-ui-atlas.html#notice_fragment)|ConstraintLayout  → topBarLyt、recyclerView|— / —|0|
|[notice_interaction_item](02-xingye-ui-atlas.html#notice_interaction_item)|ConstraintLayout  → avatarIv、iconIv、nameTv、nameTag、timeTv、subTitleTv|nameTag / —|1|
|[notice_like_fragment](02-xingye-ui-atlas.html#notice_like_fragment)|ConstraintLayout  → topBarLyt、recyclerView|— / —|0|
|[notice_like_item](02-xingye-ui-atlas.html#notice_like_item)|ConstraintLayout  → avatarIv、nameTv、like_time、hint、cardLyt|— / —|0|
|[notice_link_and_follow_fragment](02-xingye-ui-atlas.html#notice_link_and_follow_fragment)|ConstraintLayout  → topBarLyt、recyclerView|— / —|0|
|[notice_link_and_follow_item](02-xingye-ui-atlas.html#notice_link_and_follow_item)|ConstraintLayout  → avatarIv、iconIv、nameTv、timeTv、subTitleTv、imageView|— / —|3|
|[notice_list_empty](02-xingye-ui-atlas.html#notice_list_empty)|ConstraintLayout  → LinearLayout|— / —|0|
|[notice_official_item](02-xingye-ui-atlas.html#notice_official_item)|LinearLayout  → WeaverTextView、CardView|— / —|2|
|[notice_plot_item_vh](02-xingye-ui-atlas.html#notice_plot_item_vh)|ConstraintLayout  → figure、title、time、avatar、npc_name、content|— / —|0|
|[notice_subscribe_fragment](02-xingye-ui-atlas.html#notice_subscribe_fragment)|ConstraintLayout  → topBarLyt、recyclerView|— / —|0|
|[notice_subscribe_item](02-xingye-ui-atlas.html#notice_subscribe_item)|ConstraintLayout  → avatar_iv、title_tv、content_tv|— / —|0|
|[notice_take_dialog](02-xingye-ui-atlas.html#notice_take_dialog)|LinearLayout  → LinearLayout、closeBtn|— / —|0|
|[notice_text_item](02-xingye-ui-atlas.html#notice_text_item)|ConstraintLayout  → npcAvatarIv、titleTv、contentTv、timeTv|— / —|0|
|[notice_transaction_fragment](02-xingye-ui-atlas.html#notice_transaction_fragment)|ConstraintLayout  → topBarLyt、recyclerView|— / —|0|

### notification

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[notification_action](02-xingye-ui-atlas.html#notification_action)|LinearLayout  → action_image、action_text|— / —|0|
|[notification_action_tombstone](02-xingye-ui-atlas.html#notification_action_tombstone)|LinearLayout  → action_image、action_text|— / —|0|
|[notification_media_action](02-xingye-ui-atlas.html#notification_media_action)|ImageButton |— / —|0|
|[notification_media_cancel_action](02-xingye-ui-atlas.html#notification_media_cancel_action)|ImageButton |cancel_action / —|0|
|[notification_template_big_media](02-xingye-ui-atlas.html#notification_template_big_media)|RelativeLayout  → notification_template_icon_group、notification_media_cancel_action、notification_template_lines_media、media_actions、action_divider|— / —|0|
|[notification_template_big_media_custom](02-xingye-ui-atlas.html#notification_template_big_media_custom)|RelativeLayout  → notification_template_icon_group、notification_media_cancel_action、notification_main_column_container、media_actions、action_divider|time、chronometer / —|0|
|[notification_template_big_media_narrow](02-xingye-ui-atlas.html#notification_template_big_media_narrow)|RelativeLayout  → icon、notification_media_cancel_action、notification_template_lines_media、media_actions、action_divider|— / —|0|
|[notification_template_big_media_narrow_custom](02-xingye-ui-atlas.html#notification_template_big_media_narrow_custom)|RelativeLayout  → icon、notification_media_cancel_action、notification_main_column_container、media_actions、action_divider|time、chronometer / —|0|
|[notification_template_custom_big](02-xingye-ui-atlas.html#notification_template_custom_big)|FrameLayout  → notification_template_icon_group、LinearLayout|time、chronometer、action_divider、actions / —|0|
|[notification_template_icon_group](02-xingye-ui-atlas.html#notification_template_icon_group)|FrameLayout  → icon、right_icon|right_icon / —|0|
|[notification_template_lines_media](02-xingye-ui-atlas.html#notification_template_lines_media)|LinearLayout  → line1、text2、line3|time、chronometer、text2 / —|0|
|[notification_template_media](02-xingye-ui-atlas.html#notification_template_media)|LinearLayout  → notification_template_icon_group、notification_template_lines_media、media_actions、notification_media_cancel_action、end_padder|— / —|0|
|[notification_template_media_custom](02-xingye-ui-atlas.html#notification_template_media_custom)|LinearLayout  → notification_template_icon_group、notification_main_column_container、media_actions、notification_media_cancel_action、end_padder|time、chronometer / —|0|
|[notification_template_part_chronometer](02-xingye-ui-atlas.html#notification_template_part_chronometer)|Chronometer |— / —|0|
|[notification_template_part_time](02-xingye-ui-atlas.html#notification_template_part_time)|DateTimeView |— / —|0|

### npc

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[npc_bond_activity_card_select](02-xingye-ui-atlas.html#npc_bond_activity_card_select)|CoordinatorLayout  → app_bar、statusView|top_layout / —|1|
|[npc_bond_dialog_selections](02-xingye-ui-atlas.html#npc_bond_dialog_selections)|FrameLayout  → container|— / —|5|
|[npc_bond_item_add](02-xingye-ui-atlas.html#npc_bond_item_add)|ConstraintLayout  → View、add_icon、add_text|— / —|0|
|[npc_bond_item_selected](02-xingye-ui-atlas.html#npc_bond_item_selected)|SimpleCardView  → View、LinearLayoutCompat|— / —|0|
|[npc_bond_item_selection_active](02-xingye-ui-atlas.html#npc_bond_item_selection_active)|SimpleCardView  → View、LinearLayoutCompat、iv_check|— / —|2|
|[npc_bond_item_selection_disable](02-xingye-ui-atlas.html#npc_bond_item_selection_disable)|SimpleCardView  → View、LinearLayoutCompat|— / —|0|
|[npc_book_select_list_empty_item](02-xingye-ui-atlas.html#npc_book_select_list_empty_item)|ConstraintLayout  → guideline、LinearLayout|— / —|0|
|[npc_comment_activity](02-xingye-ui-atlas.html#npc_comment_activity)|FrameLayout  → rootContentContainer、bottomBar|comment_carousel_banner、layout_closed_comment / —|0|
|[npc_comment_carousel_banner](02-xingye-ui-atlas.html#npc_comment_carousel_banner)|merge  → ViewPager2NestedScrollableHost、carousel_indicator|— / —|2|
|[npc_comment_carousel_item](02-xingye-ui-atlas.html#npc_comment_carousel_item)|ConstraintLayout  → npc_carousel_img|— / —|0|
|[npc_comment_config_entrance_dialog_layout](02-xingye-ui-atlas.html#npc_comment_config_entrance_dialog_layout)|FrameLayout  → CoordinatorLayout|— / —|4|
|[npc_comment_emoji_detail](02-xingye-ui-atlas.html#npc_comment_emoji_detail)|LinearLayout  → preview、title、actions|actions / —|1|
|[npc_comment_emoji_system](02-xingye-ui-atlas.html#npc_comment_emoji_system)|ChatEmojiPanView |— / —|5|
|[npc_comment_end_item](02-xingye-ui-atlas.html#npc_comment_end_item)|ConstraintLayout  → comment_end|— / —|0|
|[npc_comment_highlight_empty](02-xingye-ui-atlas.html#npc_comment_highlight_empty)|LinearLayout  → emptyImage、emptyText|highlightEmpty / —|0|
|[npc_comment_highlight_spend_badge](02-xingye-ui-atlas.html#npc_comment_highlight_spend_badge)|FrameLayout  → badgeImage、badgeText|— / —|3|
|[npc_comment_input_active_layout](02-xingye-ui-atlas.html#npc_comment_input_active_layout)|ConstraintLayout  → inputContainer、option_container、divider、emojiSuggestions|image_container / —|1|
|[npc_comment_input_area](02-xingye-ui-atlas.html#npc_comment_input_area)|LinearLayout  → MaterialDivider、inputLayoutRoot、bottomPanelContainer|— / —|0|
|[npc_comment_input_area_placeholder](02-xingye-ui-atlas.html#npc_comment_input_area_placeholder)|LinearLayout  → input_container|— / —|1|
|[npc_comment_item_level1](02-xingye-ui-atlas.html#npc_comment_item_level1)|ConstraintLayout  → avatar、username、tags_container、content、comment_img_container、memory_container|official_tag、vip_tag、spend_level_tag、tag_stick、comment_img、comment_img_overlay、comment_img_multi、multi_img_1_overlay、multi_img_2_overlay、multi_img_3、multi_img_3_overlay、m|50|
|[npc_comment_item_level_2](02-xingye-ui-atlas.html#npc_comment_item_level_2)|ConstraintLayout  → avatar、user_name_container、content、comment_img_container、time、location|official_tag、vip_tag、spend_level_tag、level_tag、comment_img_overlay / —|22|
|[npc_comment_link_item](02-xingye-ui-atlas.html#npc_comment_link_item)|ConstraintLayout  → touchContainer|— / —|0|
|[npc_comment_list_fragment](02-xingye-ui-atlas.html#npc_comment_list_fragment)|CommonStatusView  → commentListRv|— / —|0|
|[npc_comment_load_more_item](02-xingye-ui-atlas.html#npc_comment_load_more_item)|ConstraintLayout  → touchContainer|comment_unfold / —|6|
|[npc_comment_memories_attach_item](02-xingye-ui-atlas.html#npc_comment_memories_attach_item)|LinearLayout  → memories_npc_avatar、memoryText|— / —|0|
|[npc_comment_memories_attach_view](02-xingye-ui-atlas.html#npc_comment_memories_attach_view)|merge  → memories_npc_bg、ConstraintLayout、deleteBtn|— / —|0|
|[npc_comment_memories_content](02-xingye-ui-atlas.html#npc_comment_memories_content)|FrameLayout  → memories_enable_root|— / —|0|
|[npc_comment_memories_item](02-xingye-ui-atlas.html#npc_comment_memories_item)|LinearLayout  → memories_npc_avatar、memoryText|— / —|0|
|[npc_comment_memories_publish_button](02-xingye-ui-atlas.html#npc_comment_memories_publish_button)|merge  → memoryIcon、memoryBadge|— / —|1|
|[npc_comment_mention_chip](02-xingye-ui-atlas.html#npc_comment_mention_chip)|WeaverTextView |— / —|12|
|[npc_comment_mention_quota_row](02-xingye-ui-atlas.html#npc_comment_mention_quota_row)|LinearLayout  → npcMentionQuotaText、npcMentionQuotaVip|LinearLayout、npcMentionQuotaVip / —|20|
|[npc_comment_mention_select_dialog](02-xingye-ui-atlas.html#npc_comment_mention_select_dialog)|ConstraintLayout  → npcMentionSelectTitle、npcMentionSelectQuota、npcMentionSelectTab、npcMentionSelectList、npcMentionSelectEmpty、npcMentionSelectConfirm|npcMentionSelectEmpty / —|4|
|[npc_comment_setting_dialog](02-xingye-ui-atlas.html#npc_comment_setting_dialog)|ConstraintLayout  → npcCommentSettingTitleTv、comment_zone_status_container、comment_zone_tip_tv|— / —|2|
|[npc_comment_write_dialog](02-xingye-ui-atlas.html#npc_comment_write_dialog)|LinearLayout  → View、rootLyt|commentMentionBar、commentMentionChipScroll、commentImgLyt、commentMentionBtn / —|12|
|[npc_comment_xingyuan_enable_dialog_layout](02-xingye-ui-atlas.html#npc_comment_xingyuan_enable_dialog_layout)|FrameLayout  → CoordinatorLayout|— / —|3|
|[npc_comment_zone_close](02-xingye-ui-atlas.html#npc_comment_zone_close)|LinearLayout  → ImageView、closed_comment_zone_tv、closed_comment_zone_btn|— / —|1|
|[npc_create_info_card_layout](02-xingye-ui-atlas.html#npc_create_info_card_layout)|ConstraintLayout  → title、authorContainer、figureContainer、WeaverTextView|— / —|0|
|[npc_crush_moment_fragment_layout](02-xingye-ui-atlas.html#npc_crush_moment_fragment_layout)|ConstraintLayout  → test_to_create|— / —|0|
|[npc_crush_moment_player_fragment_layout](02-xingye-ui-atlas.html#npc_crush_moment_player_fragment_layout)|ConstraintLayout  → video_bg_iv、playerView、shadowView、View、toolbar、ai_mark|play_pause_btn / —|3|
|[npc_data_view](02-xingye-ui-atlas.html#npc_data_view)|ConstraintLayout  → content、story_top_view|topNpcProcessBar、coverDivider、coverCommentEntry、coverCommentCount、story_top_view / —|40|
|[npc_detail_avatar_select_fragment](02-xingye-ui-atlas.html#npc_detail_avatar_select_fragment)|ConstraintLayout  → npc_figure、top_shadow、bottom_shadow、select_border、guide_hint、guide_arrow_up|— / —|8|
|[npc_detail_bubble_tab_view](02-xingye-ui-atlas.html#npc_detail_bubble_tab_view)|ConstraintLayout  → tabTitle、tabBubble|— / —|42|
|[npc_detail_entrance](02-xingye-ui-atlas.html#npc_detail_entrance)|ConstraintLayout  → bg、level_icon、icon、title、badge、titleRightIcon|level_icon、badge、titleRightIcon / —|42|
|[npc_detail_fm_common_item](02-xingye-ui-atlas.html#npc_detail_fm_common_item)|ConstraintLayout  → contentContainer、prohibit_ic|— / —|0|
|[npc_detail_fm_tab_fragment](02-xingye-ui-atlas.html#npc_detail_fm_tab_fragment)|LinearLayout  → fmTab、fmVp|— / —|0|
|[npc_detail_h5_intro_web](02-xingye-ui-atlas.html#npc_detail_h5_intro_web)|NpcDetailH5IntroWebHost |— / —|0|
|[npc_detail_info_ai_card_create](02-xingye-ui-atlas.html#npc_detail_info_ai_card_create)|FrameLayout  → LinearLayout、ImageView|— / —|0|
|[npc_detail_info_ai_card_item](02-xingye-ui-atlas.html#npc_detail_info_ai_card_item)|SimpleCardView  → title、status|— / —|6|
|[npc_detail_info_ai_card_more_item](02-xingye-ui-atlas.html#npc_detail_info_ai_card_more_item)|FrameLayout  → ImageView|— / —|0|
|[npc_detail_info_fragment](02-xingye-ui-atlas.html#npc_detail_info_fragment)|NestedScrollView  → LinearLayoutCompat|npc_h5_intro_voyage_card、to_chat_tv、npc_h5_intro_section、npc_h5_intro_image_container、npc_h5_intro_image_loading、npc_h5_intro_web、npc_h5_intro_voyage_text、intro_video_thu|49|
|[npc_detail_moment_info_fragment](02-xingye-ui-atlas.html#npc_detail_moment_info_fragment)|FrameLayout  → ConstraintLayout|edit_btn / —|4|
|[npc_detail_page_activity](02-xingye-ui-atlas.html#npc_detail_page_activity)|ConstraintLayout  → npc_figure_bg、npc_chat_count_debug、npc_figure_status、npc_blur_bg、npc_detail_top_mask、status_bar_bias|npc_chat_count_debug、npc_figure_status、red_dot、avatar_change_hint、reset_background_hint、fm_create_iv、highlight_create_iv、bottomFmTv、plot_create_tv / —|51|
|[npc_detail_reset_background_fragment](02-xingye-ui-atlas.html#npc_detail_reset_background_fragment)|ConstraintLayout  → close_btn、npc_figure、water_mark、set_background_guest|— / —|1|
|[npc_detail_star_level_entrance](02-xingye-ui-atlas.html#npc_detail_star_level_entrance)|merge  → bg、avatar_iv、title、desc|— / —|0|
|[npc_detail_tab_fm_list_fragment](02-xingye-ui-atlas.html#npc_detail_tab_fm_list_fragment)|ConstraintLayout  → smartRefreshLyt、loading_view|— / —|4|
|[npc_dialog_voyage_active](02-xingye-ui-atlas.html#npc_dialog_voyage_active)|ConstraintLayout  → scrollContainer|— / —|5|
|[npc_dialog_voyage_not_complaint](02-xingye-ui-atlas.html#npc_dialog_voyage_not_complaint)|FrameLayout  → scrollContainer、View、saveBtn|— / —|8|
|[npc_event_item](02-xingye-ui-atlas.html#npc_event_item)|TouchContainer  → vp_event、indicator|— / —|2|
|[npc_event_item_child](02-xingye-ui-atlas.html#npc_event_item_child)|ConstraintLayout  → event_img|— / —|0|
|[npc_fm_comment_dialog](02-xingye-ui-atlas.html#npc_fm_comment_dialog)|MaxHeightLinearLayout  → titleBar、FrameLayout、bottomBarLyt|— / —|1|
|[npc_fm_controller_view](02-xingye-ui-atlas.html#npc_fm_controller_view)|ConstraintLayout  → progress、currentProgressTv、totalProgressTv、playBtn、illusoryBtn、prevBtn|— / —|0|
|[npc_fm_fav_item](02-xingye-ui-atlas.html#npc_fm_fav_item)|ConstraintLayout  → cd_icon、npcImage、content、favIcon、optContainer|— / —|0|
|[npc_fm_first_guide_dialog](02-xingye-ui-atlas.html#npc_fm_first_guide_dialog)|LinearLayout  → title_icon、vp、indicator、btnClose|— / —|0|
|[npc_fm_guide1_layout](02-xingye-ui-atlas.html#npc_fm_guide1_layout)|LinearLayout  → guideContainer、WeaverTextView、WeaverTextView|— / —|0|
|[npc_fm_guide2_layout](02-xingye-ui-atlas.html#npc_fm_guide2_layout)|LinearLayout  → guideContainer、WeaverTextView、WeaverTextView|— / —|0|
|[npc_fm_hot_comment](02-xingye-ui-atlas.html#npc_fm_hot_comment)|LinearLayout  → WeaverTextView、WeaverTextView|— / —|0|
|[npc_fm_info_view](02-xingye-ui-atlas.html#npc_fm_info_view)|LinearLayout  → fmInfoContainer、actionContainer|— / —|0|
|[npc_fm_item_detail](02-xingye-ui-atlas.html#npc_fm_item_detail)|ConstraintLayout  → TopCropImageView、maskContainer、hotCommentContainer|hotCommentTitle / —|0|
|[npc_fm_npc_tab_fragment](02-xingye-ui-atlas.html#npc_fm_npc_tab_fragment)|LinearLayout  → fmTab、fmVp|— / —|0|
|[npc_fm_palyer_fragment](02-xingye-ui-atlas.html#npc_fm_palyer_fragment)|ConstraintLayout  → viewPager、topMask、loadingContainer、retryContainer、toolbar、normalLayout|loadingContainer、retryContainer、textModeView / —|13|
|[npc_fm_play_list_dialog](02-xingye-ui-atlas.html#npc_fm_play_list_dialog)|LinearLayout  → title_icon、ConstraintLayout、listContainer|— / —|0|
|[npc_fm_play_list_fragment](02-xingye-ui-atlas.html#npc_fm_play_list_fragment)|ConstraintLayout  → recyclerView|— / —|0|
|[npc_fm_play_list_item](02-xingye-ui-atlas.html#npc_fm_play_list_item)|ConstraintLayout  → npcAvatar、cd_icon、title、duration、name、optContainer|playingIcon / —|0|
|[npc_fm_player_bottom](02-xingye-ui-atlas.html#npc_fm_player_bottom)|ConstraintLayout  → LinearLayout|— / —|0|
|[npc_fm_player_list_tab_layout](02-xingye-ui-atlas.html#npc_fm_player_list_tab_layout)|FrameLayout  → text1|— / —|0|
|[npc_fm_switch_type_popup](02-xingye-ui-atlas.html#npc_fm_switch_type_popup)|ConstraintLayout  → title、close、closeMask、LinearLayout|— / —|2|
|[npc_fm_text_mode_view](02-xingye-ui-atlas.html#npc_fm_text_mode_view)|ConstraintLayout  → npcAvatar、title、author、follow、fmFav、scroller|— / —|0|
|[npc_follow_item](02-xingye-ui-atlas.html#npc_follow_item)|ConstraintLayout  → avatarIv、nameTv、chattedIv、descTv、followBtn|— / —|3|
|[npc_follow_list_empty](02-xingye-ui-atlas.html#npc_follow_list_empty)|ConstraintLayout  → emptyLyt|— / —|0|
|[npc_followed_by_user_list_fragment](02-xingye-ui-atlas.html#npc_followed_by_user_list_fragment)|LinearLayoutCompat  → title_bar、smartRefreshLyt|— / —|0|
|[npc_fragment_voyage_active](02-xingye-ui-atlas.html#npc_fragment_voyage_active)|ConstraintLayout  → close_btn、WeaverTextView、activeNpcDesc、activeSelectionContainer、voyageActiveBySelection、voyageActiveAuto|— / —|2|
|[npc_group_privacy_dialog](02-xingye-ui-atlas.html#npc_group_privacy_dialog)|FrameLayout  → commonDialogDim、commonDialogContentLyt|— / —|6|
|[npc_highlight_video_fragment](02-xingye-ui-atlas.html#npc_highlight_video_fragment)|ConstraintLayout  → highlight_list、initial_loading、empty_container、initial_error、footer_loading、footer_error|highlight_list、empty_container、empty_create、initial_error、footer_loading、footer_error / —|5|
|[npc_highlight_video_item](02-xingye-ui-atlas.html#npc_highlight_video_item)|ConstraintLayout  → highlight_cover、highlight_cast_tag、highlight_title、highlight_author、highlight_like_count|— / —|0|
|[npc_info_all_voyage_personality_view](02-xingye-ui-atlas.html#npc_info_all_voyage_personality_view)|merge  → voyagePersonalityTab、voyagePersonalityPackageView|— / —|0|
|[npc_info_personality_list_empty_view](02-xingye-ui-atlas.html#npc_info_personality_list_empty_view)|merge  → imageView、WeaverTextView|— / —|0|
|[npc_info_personality_list_item](02-xingye-ui-atlas.html#npc_info_personality_list_item)|merge  → imageIv、prologueBtn、displayIdTv、titleTv、bottomSection|displayIdTv / —|24|
|[npc_info_phase_section_view](02-xingye-ui-atlas.html#npc_info_phase_section_view)|merge  → phaseTitleTv、phaseStatisticGroup、phaseScoreTv、phaseInfoDivider、phaseRoundTv、phaseTagTv|ai_phase_info_container / —|3|
|[npc_info_voyage_level_view](02-xingye-ui-atlas.html#npc_info_voyage_level_view)|merge  → voyageLevelIcon、voyageTitleTv、voyageLockIv|voyageLockIv / —|6|
|[npc_item_voyage_limitation](02-xingye-ui-atlas.html#npc_item_voyage_limitation)|ConstraintLayout  → limitationStatus、limitationIcon、barrier、operation、limitationTitle、limitationDesc|— / —|8|
|[npc_level_layout_progress](02-xingye-ui-atlas.html#npc_level_layout_progress)|merge  → level_start_img、level_end_img、level_line、level_start、level_end、mask|— / —|4|
|[npc_level_quest_item](02-xingye-ui-atlas.html#npc_level_quest_item)|ConstraintLayout  → quest_desc、divider、quest_btn、quest_status|— / —|0|
|[npc_memories_activity_event_list](02-xingye-ui-atlas.html#npc_memories_activity_event_list)|LinearLayout |— / —|0|
|[npc_memories_container_activity](02-xingye-ui-atlas.html#npc_memories_container_activity)|ConstraintLayout  → close_btn、title、container|— / —|0|
|[npc_memories_fragment](02-xingye-ui-atlas.html#npc_memories_fragment)|FrameLayout  → smartRefreshLyt、loadingLyt、retryLyt|retryLyt / —|6|
|[npc_memories_fragment_event_bond_list](02-xingye-ui-atlas.html#npc_memories_fragment_event_bond_list)|FrameLayout  → FrameLayout、content、loadingLyt、retryLyt|content、retryLyt / —|6|
|[npc_memories_fragment_event_book_list](02-xingye-ui-atlas.html#npc_memories_fragment_event_book_list)|FrameLayout  → close、WeaverTextView、smartRefreshLyt、loadingLyt、retryLyt|smartRefreshLyt、retryLyt / —|6|
|[npc_memories_fragment_header](02-xingye-ui-atlas.html#npc_memories_fragment_header)|LinearLayout  → ConstraintLayout、style_view、memories_section|— / —|6|
|[npc_memories_item_event](02-xingye-ui-atlas.html#npc_memories_item_event)|ConstraintLayout  → event_content、event_tags、more、event_time|— / —|0|
|[npc_memories_item_event_bond](02-xingye-ui-atlas.html#npc_memories_item_event_bond)|LinearLayout  → selection_icon、ConstraintLayout|— / —|1|
|[npc_memories_item_event_book](02-xingye-ui-atlas.html#npc_memories_item_event_book)|ConstraintLayout  → event_content、event_tags、event_time、new_flag|— / —|1|
|[npc_memories_item_event_empty](02-xingye-ui-atlas.html#npc_memories_item_event_empty)|LinearLayout  → icon、empty_desc、empty_actions|— / —|4|
|[npc_memories_item_loading](02-xingye-ui-atlas.html#npc_memories_item_loading)|LinearLayout  → loadingBtn、WeaverTextView|— / —|0|
|[npc_memories_style_fragment](02-xingye-ui-atlas.html#npc_memories_style_fragment)|CommonStatusView  → main_content|tag_view / —|4|
|[npc_memories_style_item_author](02-xingye-ui-atlas.html#npc_memories_style_item_author)|FrameLayout  → containerLyt|— / —|10|
|[npc_memories_style_item_container](02-xingye-ui-atlas.html#npc_memories_style_item_container)|ConstraintLayout  → title、replace、content|— / —|0|
|[npc_memories_style_item_custom](02-xingye-ui-atlas.html#npc_memories_style_item_custom)|FrameLayout  → card_view|— / —|10|
|[npc_memories_style_item_empty](02-xingye-ui-atlas.html#npc_memories_style_item_empty)|LinearLayoutCompat  → DayNightImageView、WeaverTextView、addButton|— / —|10|
|[npc_memories_style_item_view](02-xingye-ui-atlas.html#npc_memories_style_item_view)|ConstraintLayout  → title、private_tag、more、desc、use_btn、example_count|— / —|3|
|[npc_memories_style_modify_activity](02-xingye-ui-atlas.html#npc_memories_style_modify_activity)|LinearLayoutCompat  → toolbar、FixedContentNestedScrollView、operation|— / —|1|
|[npc_memories_view_about_me](02-xingye-ui-atlas.html#npc_memories_view_about_me)|merge  → FrameLayout、ll_name、ll_pronoun、ll_self_setting|— / —|4|
|[npc_memory_chat_bond_item_binder](02-xingye-ui-atlas.html#npc_memory_chat_bond_item_binder)|ConstraintLayout  → memory_title、memoryCount、memoryEdit、memory_list|memoryEdit / —|1|
|[npc_memory_chat_prompt_item_layout](02-xingye-ui-atlas.html#npc_memory_chat_prompt_item_layout)|LinearLayout  → chatSlotSectionLayout、memorySummary、memory_section_layout、memoryPersonaSection|memorySummary、memory_section_layout、memoryPersonaSection / —|11|
|[npc_memory_chat_style_item_layout](02-xingye-ui-atlas.html#npc_memory_chat_style_item_layout)|ConstraintLayout  → title、replace、content|— / —|4|
|[npc_memory_tab_fragment_layout](02-xingye-ui-atlas.html#npc_memory_tab_fragment_layout)|ConstraintLayout  → recyclerView|— / —|0|
|[npc_moment_scene_preview_item](02-xingye-ui-atlas.html#npc_moment_scene_preview_item)|ConstraintLayout  → player、iv_play、lock_mask、iv_lock、ai_mark、tv_scene_name|iv_play / —|12|
|[npc_more_dialog](02-xingye-ui-atlas.html#npc_more_dialog)|FrameLayout  → CoordinatorLayout|— / —|0|
|[npc_open_origin_npc_card_dialog](02-xingye-ui-atlas.html#npc_open_origin_npc_card_dialog)|ConstraintLayout  → dragBar、titleTv、descriptionTv、cardProtocolContainer、buttonContainer|— / —|2|
|[npc_permanent_private_dialog](02-xingye-ui-atlas.html#npc_permanent_private_dialog)|LinearLayout  → drag_line、LinearLayout|— / —|0|
|[npc_personality_consumer_activity](02-xingye-ui-atlas.html#npc_personality_consumer_activity)|ConstraintLayout  → backBtn、titleTv、tabLayout、statusView|— / —|0|
|[npc_personality_consumer_copy_list_fragment](02-xingye-ui-atlas.html#npc_personality_consumer_copy_list_fragment)|ConstraintLayout  → titleTv、exitBtn、recyclerView、bottomBgView、confirmBtn|— / —|1|
|[npc_personality_consumer_copy_slot_list_fragment](02-xingye-ui-atlas.html#npc_personality_consumer_copy_slot_list_fragment)|ConstraintLayout  → backBtn、titleTv、exitBtn、recyclerView、bottomBgView、confirmBtn|— / —|2|
|[npc_personality_consumer_detail_bottom_fragment](02-xingye-ui-atlas.html#npc_personality_consumer_detail_bottom_fragment)|ConstraintLayout  → indicator、NestedScrollView、bottomBarrier、leftBtn、rightBtn|— / —|3|
|[npc_personality_consumer_list_fragment](02-xingye-ui-atlas.html#npc_personality_consumer_list_fragment)|CommonStatusView  → recyclerView、privateEmptyView|privateEmptyView / —|0|
|[npc_personality_engraving_type_dialog](02-xingye-ui-atlas.html#npc_personality_engraving_type_dialog)|LinearLayout  → FrameLayout、ConstraintLayout|loading / —|11|
|[npc_personality_entrance_item](02-xingye-ui-atlas.html#npc_personality_entrance_item)|FrameLayout  → normal_add|— / —|0|
|[npc_personality_manage_create_item](02-xingye-ui-atlas.html#npc_personality_manage_create_item)|ConstraintLayout  → container|— / —|0|
|[npc_personality_manage_info_item](02-xingye-ui-atlas.html#npc_personality_manage_info_item)|ConstraintLayout  → container|— / —|0|
|[npc_personality_manage_list_fragment](02-xingye-ui-atlas.html#npc_personality_manage_list_fragment)|ConstraintLayout  → create_lyt、nestedScrollView|— / —|3|
|[npc_personality_manage_menu_item](02-xingye-ui-atlas.html#npc_personality_manage_menu_item)|FrameLayout  → container|— / —|0|
|[npc_personality_management_fragment_lyt](02-xingye-ui-atlas.html#npc_personality_management_fragment_lyt)|ConstraintLayout  → topView、statusView|— / —|6|
|[npc_personality_management_tab_item](02-xingye-ui-atlas.html#npc_personality_management_tab_item)|ConstraintLayout  → ConstraintLayout|— / —|0|
|[npc_personality_pick_list_empty_item](02-xingye-ui-atlas.html#npc_personality_pick_list_empty_item)|FrameLayout  → emptyView|— / —|0|
|[npc_personality_pick_list_item](02-xingye-ui-atlas.html#npc_personality_pick_list_item)|ConstraintLayout  → personalityView、endBarrier、personalityUnlockTv、personalityMoreIv、personalityCheckIv|personalityUnlockTv、personalityMoreIv、personalityCheckIv / —|11|
|[npc_personality_pick_list_level_item](02-xingye-ui-atlas.html#npc_personality_pick_list_level_item)|FrameLayout  → levelView|— / —|1|
|[npc_personality_pick_list_title_item](02-xingye-ui-atlas.html#npc_personality_pick_list_title_item)|WeaverTextView |— / —|0|
|[npc_personality_privatization_guide_fragment](02-xingye-ui-atlas.html#npc_personality_privatization_guide_fragment)|ConstraintLayout  → indicator、View、voyageTitleTv、View、voyagePrivatizationTitleTv、placeholder|— / —|0|
|[npc_personality_voyage_slot_item](02-xingye-ui-atlas.html#npc_personality_voyage_slot_item)|FrameLayout  → rootView|— / —|7|
|[npc_plot_chat_group_item](02-xingye-ui-atlas.html#npc_plot_chat_group_item)|ConstraintLayout  → stackingAvatarView、topContentLeftLayout、timestampTv、contentTv|levelView、statusTv / —|2|
|[npc_plot_fragment](02-xingye-ui-atlas.html#npc_plot_fragment)|ConstraintLayout  → plot_guide_icon、plot_setting_icon、fading_container、vp_container、plot_tab_group、plot_disable_iv|plot_disable_iv、plot_disable_tv、plot_disable_group / —|4|
|[npc_plot_fragment_list](02-xingye-ui-atlas.html#npc_plot_fragment_list)|CommonStatusView  → smartRefreshLyt|smartRefreshLyt / —|7|
|[npc_plot_group_chat_list](02-xingye-ui-atlas.html#npc_plot_group_chat_list)|SmartRefreshLayout  → recyclerView|— / —|0|
|[npc_plot_group_layout_empty](02-xingye-ui-atlas.html#npc_plot_group_layout_empty)|LinearLayout  → ImageView、tv_empty、tv_create|— / —|3|
|[npc_plot_publish_setting_dialog](02-xingye-ui-atlas.html#npc_plot_publish_setting_dialog)|FrameLayout  → title、close_ic、co_enable_layout、co_invite_layout、co_disable_layout|— / —|9|
|[npc_post_article_view](02-xingye-ui-atlas.html#npc_post_article_view)|merge  → articleLyt|— / —|0|
|[npc_post_bottom_bar](02-xingye-ui-atlas.html#npc_post_bottom_bar)|FrameLayout  → LinearLayout、View|— / —|3|
|[npc_post_create_fragment](02-xingye-ui-atlas.html#npc_post_create_fragment)|ConstraintLayout  → closeIv、WeaverTextView、createTopLyt、edtSv、createBottom|articleView、selectedNpcAvatarsLyt / —|0|
|[npc_post_create_media_add_item](02-xingye-ui-atlas.html#npc_post_create_media_add_item)|RoundCornerFrameLayout  → ImageView|— / —|0|
|[npc_post_create_media_image_item](02-xingye-ui-atlas.html#npc_post_create_media_image_item)|CardView  → image、userVideoPlayerBtn、progress_overlay、progress、retry、delete|userVideoPlayerBtn、progress_overlay、progress、retry / —|25|
|[npc_post_create_media_material_item](02-xingye-ui-atlas.html#npc_post_create_media_material_item)|CardView  → materialIv、materialDelete|— / —|0|
|[npc_post_create_media_video_item](02-xingye-ui-atlas.html#npc_post_create_media_video_item)|CardView  → videoIv、play_pause_btn|— / —|0|
|[npc_post_detail_fragment](02-xingye-ui-atlas.html#npc_post_detail_fragment)|LinearLayout  → titleBar、statusView、bottomBarLyt|— / —|4|
|[npc_post_detail_npc_item](02-xingye-ui-atlas.html#npc_post_detail_npc_item)|LinearLayout  → npcAvatar、npcName|— / —|4|
|[npc_post_figure_material_layout](02-xingye-ui-atlas.html#npc_post_figure_material_layout)|FrameLayout  → figureLayout、LinearLayout|— / —|0|
|[npc_post_info](02-xingye-ui-atlas.html#npc_post_info)|ConstraintLayout  → mediaContainer、mainContentLyt|postImg、videoView、article_view、refSourceCard、commentLyt、memory_container、figureMaterialLayout、npcLyt / —|8|
|[npc_post_item](02-xingye-ui-atlas.html#npc_post_item)|PostRootConstraintLayout  → divider、post_content_container、shareButton、likeButton、commentLyt|vip_tag、spend_level_tag、tagStick、refSourceCard、memory_container、article_view、tagLyt / —|24|
|[npc_post_list_empty_item](02-xingye-ui-atlas.html#npc_post_list_empty_item)|LinearLayout  → common_empty_icon、commonListEmptyTv、extra_content_container、commonListExtraTv|— / —|8|
|[npc_post_list_fragment](02-xingye-ui-atlas.html#npc_post_list_fragment)|FrameLayout  → smartRefreshLyt、feedRefreshTopMask、feedRefreshBottomMask|feedRefreshTopMask、feedRefreshBottomMask / —|8|
|[npc_post_list_no_more_items_layout](02-xingye-ui-atlas.html#npc_post_list_no_more_items_layout)|LinearLayout  → WeaverTextView|— / —|8|
|[npc_post_npc_item](02-xingye-ui-atlas.html#npc_post_npc_item)|LinearLayout  → divider、npcAvatar、npcName|— / —|24|
|[npc_post_relate_npc_fragment](02-xingye-ui-atlas.html#npc_post_relate_npc_fragment)|ConstraintLayout  → closeIv、WeaverTextView、hintTv、npcTab、vp、confirmBtn|— / —|0|
|[npc_post_relate_npc_item](02-xingye-ui-atlas.html#npc_post_relate_npc_item)|ConstraintLayout  → avatar、name、desc、checked|— / —|6|
|[npc_post_relate_npc_list_empty_item](02-xingye-ui-atlas.html#npc_post_relate_npc_list_empty_item)|ConstraintLayout  → guideline、LinearLayout|— / —|2|
|[npc_post_relate_npc_list_fragment](02-xingye-ui-atlas.html#npc_post_relate_npc_list_fragment)|FrameLayout  → smartRefreshLyt|— / —|2|
|[npc_post_relate_tab_custom_layout](02-xingye-ui-atlas.html#npc_post_relate_tab_custom_layout)|FrameLayout  → text1|— / —|0|
|[npc_post_title_bar](02-xingye-ui-atlas.html#npc_post_title_bar)|ConstraintLayout  → backIv、postTitleTv、shareIv、titleAvatar、titleName、title_vip_tag|title_vip_tag、spend_level_tag / titleSubscribeLyt|7|
|[npc_post_video_player](02-xingye-ui-atlas.html#npc_post_video_player)|WeaverPlayerView |— / —|0|
|[npc_privacy_settings_dialog](02-xingye-ui-atlas.html#npc_privacy_settings_dialog)|FrameLayout  → commonDialogDim、commonDialogContentLyt|plot_privacy_layout、video_create_red_dot / —|8|
|[npc_scene_preview_loop_view](02-xingye-ui-atlas.html#npc_scene_preview_loop_view)|merge  → vp_scenes|— / —|12|
|[npc_search_card_tag_item](02-xingye-ui-atlas.html#npc_search_card_tag_item)|WeaverTextView |— / —|0|
|[npc_search_empty_item](02-xingye-ui-atlas.html#npc_search_empty_item)|LinearLayout  → commonListEmptyImg、commonListEmptyTv|— / —|0|
|[npc_search_empty_placeholder_item](02-xingye-ui-atlas.html#npc_search_empty_placeholder_item)|View |— / —|0|
|[npc_search_guess_item](02-xingye-ui-atlas.html#npc_search_guess_item)|ConstraintLayout  → searchIv、content、similarSearchTv、icon、icon_hot_view|searchIv、similarSearchTv、icon / —|0|
|[npc_search_item_qaa](02-xingye-ui-atlas.html#npc_search_item_qaa)|RecyclerView |— / —|2|
|[npc_search_item_qaa_child](02-xingye-ui-atlas.html#npc_search_item_qaa_child)|ConstraintLayout  → background、title、desc、new_flag|new_flag / —|2|
|[npc_search_item_tag](02-xingye-ui-atlas.html#npc_search_item_tag)|ConstraintLayout  → tag_icon、arrow_more、tag_name、tag_container、desc、ViewPager2NestedScrollableHost|— / —|2|
|[npc_search_item_title](02-xingye-ui-atlas.html#npc_search_item_title)|WeaverTextView |— / —|0|
|[npc_search_layout_event](02-xingye-ui-atlas.html#npc_search_layout_event)|CommonStatusView  → scrollContainer|qaaRv、ranking_entrance_view / —|7|
|[npc_search_list_landing](02-xingye-ui-atlas.html#npc_search_list_landing)|CommonStatusView  → shimmerLoadingView、smartRefreshLyt|shimmerLoadingView / —|0|
|[npc_search_react_explore_fragment](02-xingye-ui-atlas.html#npc_search_react_explore_fragment)|FrameLayout  → reactContainer|— / —|0|
|[npc_search_recommend_fragment](02-xingye-ui-atlas.html#npc_search_recommend_fragment)|FixedContentNestedScrollView  → LinearLayout|tvCleanHistory、tvDone / —|8|
|[npc_search_result_fragment](02-xingye-ui-atlas.html#npc_search_result_fragment)|LinearLayout  → list_tags、stateViewContainer|— / —|4|
|[npc_search_result_item_npc](02-xingye-ui-atlas.html#npc_search_result_item_npc)|ConstraintLayout  → avatar、ConstraintLayout|— / —|0|
|[npc_search_result_item_npc_v3](02-xingye-ui-atlas.html#npc_search_result_item_npc_v3)|ConstraintLayout  → npc_figure、trans_flag、type_icon、left、right、mask|type_icon / —|6|
|[npc_search_result_item_tag](02-xingye-ui-atlas.html#npc_search_result_item_tag)|ConstraintLayout  → tag_icon、arrow_more、tag_name、desc、rv_content|— / —|0|
|[npc_search_result_item_tag_npc](02-xingye-ui-atlas.html#npc_search_result_item_tag_npc)|ConstraintLayout  → npc_img、View、npc_desc、npc_name|— / —|0|
|[npc_search_result_type_fragment](02-xingye-ui-atlas.html#npc_search_result_type_fragment)|ConstraintLayout  → fading_container、vp_container、plot_tab_group|— / —|0|
|[npc_search_square_fragment](02-xingye-ui-atlas.html#npc_search_square_fragment)|FrameLayout  → ConstraintLayout|cancel_btn / —|15|
|[npc_search_suggest_fragment](02-xingye-ui-atlas.html#npc_search_suggest_fragment)|ConstraintLayout  → recyclerView、emptyView|— / —|2|
|[npc_search_suggest_item](02-xingye-ui-atlas.html#npc_search_suggest_item)|ConstraintLayout  → iconIv、suggestTv、tagTv|tagTv / —|0|
|[npc_search_tag_item_group](02-xingye-ui-atlas.html#npc_search_tag_item_group)|ConstraintLayout  → npc_img、mask、tag、avatar_container、npc_name|— / —|6|
|[npc_search_tag_item_group_2](02-xingye-ui-atlas.html#npc_search_tag_item_group_2)|ConstraintLayout  → avatar_1_bottom_space、avatar_1、avatar_2|— / —|6|
|[npc_search_tag_item_group_3](02-xingye-ui-atlas.html#npc_search_tag_item_group_3)|ConstraintLayout  → avatar_1、avatar_2、avatar_3|— / —|6|
|[npc_search_tag_item_group_4_or_more](02-xingye-ui-atlas.html#npc_search_tag_item_group_4_or_more)|ConstraintLayout  → avatar_1_bottom_space、avatar_1_center、avatar_1、avatar_2_bottom_space、avatar_2、avatar_3|— / —|6|
|[npc_search_tag_item_npc](02-xingye-ui-atlas.html#npc_search_tag_item_npc)|ConstraintLayout  → npc_img、tag_tv、View、npc_desc、npc_name|— / —|2|
|[npc_search_tag_item_npc_large](02-xingye-ui-atlas.html#npc_search_tag_item_npc_large)|ConstraintLayout  → img、coloredGradientView、gradientView、name、desc|— / —|0|
|[npc_search_tag_item_npc_small](02-xingye-ui-atlas.html#npc_search_tag_item_npc_small)|ConstraintLayout  → backGroundImageIv、mask、avatarIv、name、desc|— / —|0|
|[npc_search_tag_item_npc_talkie](02-xingye-ui-atlas.html#npc_search_tag_item_npc_talkie)|ConstraintLayout  → avatarIv、name、connectInfoTv、divider1、followInfoTv、divider2|— / —|0|
|[npc_search_tag_item_story](02-xingye-ui-atlas.html#npc_search_tag_item_story)|ConstraintLayout  → img、space、gradient、name、desc|— / —|0|
|[npc_search_tag_list](02-xingye-ui-atlas.html#npc_search_tag_list)|CommonStatusView  → shimmerLoadingView、smartRefreshLyt|shimmerLoadingView / —|0|
|[npc_search_tag_talkie_list](02-xingye-ui-atlas.html#npc_search_tag_talkie_list)|CommonStatusView  → shimmerLoadingView、smartRefreshLyt|shimmerLoadingView / —|0|
|[npc_select_tab_custom_layout](02-xingye-ui-atlas.html#npc_select_tab_custom_layout)|FrameLayout  → text1|— / —|0|
|[npc_serial_fragment_list](02-xingye-ui-atlas.html#npc_serial_fragment_list)|CommonStatusView  → smartRefreshLyt|smartRefreshLyt、series_create / —|6|
|[npc_serial_item_card](02-xingye-ui-atlas.html#npc_serial_item_card)|ConstraintLayout  → card_view、card_new、card_status、card_name|card_new / —|7|
|[npc_serial_item_card_empty](02-xingye-ui-atlas.html#npc_serial_item_card_empty)|ConstraintLayout  → card_img、WeaverTextView|— / —|0|
|[npc_serial_item_draft](02-xingye-ui-atlas.html#npc_serial_item_draft)|ConstraintLayout  → tv_serial_title、tv_serial_error、tv_serial_info、v_serial_divider、v_serial_progress_bg、icon_serial_progress|tv_serial_error、rv_serial_cards / —|7|
|[npc_serial_item_published](02-xingye-ui-atlas.html#npc_serial_item_published)|ConstraintLayout  → tv_serial_title、tv_serial_error、tv_serial_info、iv_serial_collected、iv_serial_more、tv_serial_author_notes|tv_serial_error、tv_serial_author_notes、v_serial_progress_bg / —|16|
|[npc_serial_layout_empty](02-xingye-ui-atlas.html#npc_serial_layout_empty)|LinearLayout  → ImageView、tv_empty、plot_guide_empty、tv_create|plot_guide_empty / —|10|
|[npc_share_simple_fm_img](02-xingye-ui-atlas.html#npc_share_simple_fm_img)|ConstraintLayout  → avatar、ImageView|— / —|4|
|[npc_star_chain_card_view](02-xingye-ui-atlas.html#npc_star_chain_card_view)|merge  → card_base、to_set_card|— / —|4|
|[npc_star_chain_dialog](02-xingye-ui-atlas.html#npc_star_chain_dialog)|FrameLayout  → popup|— / —|5|
|[npc_star_chain_entrance_view](02-xingye-ui-atlas.html#npc_star_chain_entrance_view)|merge  → icon、entrance_text、entrance_icon、hint_text、star_chain_value、progress|hint_text / —|10|
|[npc_star_chain_preview_view](02-xingye-ui-atlas.html#npc_star_chain_preview_view)|ConstraintLayout  → icon、star_chain_value、progress、desc_text、desc_icon、desc_info_click_area|— / —|2|
|[npc_star_chain_reward_fragment](02-xingye-ui-atlas.html#npc_star_chain_reward_fragment)|NestedScrollView  → container|— / —|2|
|[npc_star_chain_reward_item](02-xingye-ui-atlas.html#npc_star_chain_reward_item)|FrameLayout  → View、reward_text、divider|— / —|2|
|[npc_star_chain_rule_dialog](02-xingye-ui-atlas.html#npc_star_chain_rule_dialog)|ConstraintLayout  → title、closeBtn、info_title1、info_desc1_1、info_desc1_2、info_desc1_3|— / —|0|
|[npc_style_template_create_fragment](02-xingye-ui-atlas.html#npc_style_template_create_fragment)|ConstraintLayout  → guideline、ImageView、WeaverTextView、scrollView、bottomView、okBtn|— / —|4|
|[npc_style_template_detail_fragment](02-xingye-ui-atlas.html#npc_style_template_detail_fragment)|ConstraintLayout  → guideline、ImageView、WeaverTextView、FixedContentNestedScrollView、bottomBgView、okBtn|— / —|0|
|[npc_tab_fm_customer_item](02-xingye-ui-atlas.html#npc_tab_fm_customer_item)|ConstraintLayout  → card_cover、contentContainer、prohibit_ic|— / —|0|
|[npc_title_count_text_view](02-xingye-ui-atlas.html#npc_title_count_text_view)|WeaverTextView |— / —|42|
|[npc_user_fav_fm_fragment](02-xingye-ui-atlas.html#npc_user_fav_fm_fragment)|ConstraintLayout  → toolbar、recyclerView|— / —|0|
|[npc_user_follow_item](02-xingye-ui-atlas.html#npc_user_follow_item)|ConstraintLayout  → rank_icon、name_tv、time_tv|— / —|0|
|[npc_user_search_empty_item](02-xingye-ui-atlas.html#npc_user_search_empty_item)|LinearLayout  → ImageView、commonListEmptyTv|— / —|1|
|[npc_user_search_result_fragment](02-xingye-ui-atlas.html#npc_user_search_result_fragment)|FrameLayout  → smartRefreshLyt、loadingView、retryLyt|— / —|1|
|[npc_user_search_result_item_user](02-xingye-ui-atlas.html#npc_user_search_result_item_user)|ConstraintLayout  → avatar、userNameTv、userData|— / —|0|
|[npc_video_create_privacy_dialog](02-xingye-ui-atlas.html#npc_video_create_privacy_dialog)|FrameLayout  → commonDialogDim、commonDialogContentLyt|— / —|6|
|[npc_video_view](02-xingye-ui-atlas.html#npc_video_view)|merge  → videoBackground、playerStub、postCover、videoCover、playIv|videoBackground、postCover / —|16|
|[npc_view_search_top_banner](02-xingye-ui-atlas.html#npc_view_search_top_banner)|merge  → vp_event、indicator|— / —|2|
|[npc_voyage_active_dialog_selection](02-xingye-ui-atlas.html#npc_voyage_active_dialog_selection)|MaxHeightConstraintLayout  → title、subtitle、close、confirm、content|— / —|4|
|[npc_voyage_detail_activity](02-xingye-ui-atlas.html#npc_voyage_detail_activity)|CommonStatusView  → rootContainer、fl_title|over_lay、anniversary_ic / —|10|
|[npc_voyage_detail_fragment_item_benefit](02-xingye-ui-atlas.html#npc_voyage_detail_fragment_item_benefit)|LinearLayout  → LinearLayout、benefitsContent|— / —|9|
|[npc_voyage_detail_fragment_stage](02-xingye-ui-atlas.html#npc_voyage_detail_fragment_stage)|LinearLayout  → benefitsGuide、nestedScrollView|— / —|9|
|[npc_voyage_detail_item_benefit_large](02-xingye-ui-atlas.html#npc_voyage_detail_item_benefit_large)|ConstraintLayout  → benefit_icon、benefit_title、benefit_desc、benefit_locked_icon、extraImg|benefit_locked_icon / —|1|
|[npc_voyage_detail_item_benefit_simple](02-xingye-ui-atlas.html#npc_voyage_detail_item_benefit_simple)|ConstraintLayout  → benefit_icon、benefit_title、benefit_desc、benefit_locked_icon|benefit_locked_icon / —|1|
|[npc_voyage_detail_item_tab_settings](02-xingye-ui-atlas.html#npc_voyage_detail_item_tab_settings)|LinearLayout  → settingsTitle、locked|— / —|2|
|[npc_voyage_detail_tab_item](02-xingye-ui-atlas.html#npc_voyage_detail_tab_item)|LinearLayout  → icon、content、lock|— / —|10|
|[npc_voyage_detail_widget_head](02-xingye-ui-atlas.html#npc_voyage_detail_widget_head)|merge  → avatarBg、avatarContainer、activeStatus、line、activeStatusDescContainer、voyagePassContainer|userAvatar、activeStatusDescIcon / —|16|
|[npc_voyage_personality_widget_settings](02-xingye-ui-atlas.html#npc_voyage_personality_widget_settings)|merge  → ConstraintLayout、LinearLayout|voyageMoreOperation、voyageSettingsTitleTag、voyageSettingsUsageTag、voyageSettingsPermanentTag、voyageAvatarNew / —|40|
|[npc_voyage_personality_widget_settings_challenge](02-xingye-ui-atlas.html#npc_voyage_personality_widget_settings_challenge)|ConstraintLayout  → voyagePhaseReset、voyagePhaseTitle、phaseScoreTv、phaseInfoDivider、phaseRoundTv、voyagePhaseContent|— / —|40|
|[npc_voyage_personality_widget_settings_extra_info](02-xingye-ui-atlas.html#npc_voyage_personality_widget_settings_extra_info)|LinearLayout  → voyageExtraTitle、voyageExtraContent|— / —|40|
|[npc_voyage_personality_widget_settings_intro](02-xingye-ui-atlas.html#npc_voyage_personality_widget_settings_intro)|LinearLayout  → voyageIntroTitle、voyageIntroDraftContent、voyageIntroContent|voyageIntroDraftContent / —|40|
|[npc_voyage_personality_widget_settings_prologue](02-xingye-ui-atlas.html#npc_voyage_personality_widget_settings_prologue)|ConstraintLayout  → voyageProloguePlayContainer、voyagePrologue、voyagePrologueTag、voyagePrologueDraftContent、voyagePrologueContent|— / —|40|
|[npc_voyage_personality_widget_settings_skill](02-xingye-ui-atlas.html#npc_voyage_personality_widget_settings_skill)|LinearLayout  → CenterVerticalDrawableTextView、HorizontalScrollView|— / —|40|
|[npc_voyage_personality_widget_settings_writer_guide](02-xingye-ui-atlas.html#npc_voyage_personality_widget_settings_writer_guide)|ConstraintLayout  → voyageWriterTitleGg、voyageWriterTitle、voyageWriterContent|— / —|40|
|[npc_voyage_widget_settings_tag](02-xingye-ui-atlas.html#npc_voyage_widget_settings_tag)|HorizontalScrollView  → npc_tag_container|— / —|40|

### paused

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[paused_in_debugger_view](02-xingye-ui-atlas.html#paused_in_debugger_view)|LinearLayout  → button_text、ImageView|— / —|0|

### payment

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[payment_choose_without_purchase_fragment](02-xingye-ui-atlas.html#payment_choose_without_purchase_fragment)|ConstraintLayout  → CoordinatorLayout|alipay_discount_hint、wxpay_discount_hint / —|9|
|[payment_chooser_fragment](02-xingye-ui-atlas.html#payment_chooser_fragment)|ConstraintLayout  → commonDialogContentLyt|recharge_price_tv、alipay_discount_hint、wxpay_discount_hint / —|12|

### post

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[post_create_tag_guide_activity_lyt](02-xingye-ui-atlas.html#post_create_tag_guide_activity_lyt)|ConstraintLayout  → closeIv、fragment_container|— / —|0|
|[post_create_tag_guide_list_fragment](02-xingye-ui-atlas.html#post_create_tag_guide_list_fragment)|ConstraintLayout  → scrolling|— / —|2|
|[post_create_tag_item](02-xingye-ui-atlas.html#post_create_tag_item)|ConstraintLayout  → name|— / —|2|
|[post_detail_tag_item](02-xingye-ui-atlas.html#post_detail_tag_item)|ConstraintLayout  → name|— / —|0|
|[post_image_item](02-xingye-ui-atlas.html#post_image_item)|FrameLayout  → imageView、imageOverlay、overlayContainer|imageOverlay、overlayContainer / —|4|
|[post_ref_source_tag_item](02-xingye-ui-atlas.html#post_ref_source_tag_item)|LinearLayout  → icon、text|— / —|0|
|[post_tag_guide_item](02-xingye-ui-atlas.html#post_tag_guide_item)|ConstraintLayout  → contentLyt|tagDescTv、WeaverTextView / —|2|

### preference

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[preference](02-xingye-ui-atlas.html#preference)|LinearLayout  → icon_frame、RelativeLayout、widget_frame|— / —|0|
|[preference_category](02-xingye-ui-atlas.html#preference_category)|TextView |— / —|0|
|[preference_category_material](02-xingye-ui-atlas.html#preference_category_material)|LinearLayout  → image_frame、RelativeLayout|— / —|0|
|[preference_dialog_edittext](02-xingye-ui-atlas.html#preference_dialog_edittext)|ScrollView  → LinearLayout|— / —|0|
|[preference_dropdown](02-xingye-ui-atlas.html#preference_dropdown)|LinearLayout  → spinner、icon_frame、RelativeLayout、widget_frame|— / spinner|0|
|[preference_dropdown_material](02-xingye-ui-atlas.html#preference_dropdown_material)|FrameLayout  → spinner、preference_material|— / spinner|0|
|[preference_information](02-xingye-ui-atlas.html#preference_information)|LinearLayout  → RelativeLayout、widget_frame|— / —|0|
|[preference_information_material](02-xingye-ui-atlas.html#preference_information_material)|LinearLayout  → icon_frame、RelativeLayout、widget_frame|— / —|0|
|[preference_list_fragment](02-xingye-ui-atlas.html#preference_list_fragment)|LinearLayout  → list_container、empty|empty / —|0|
|[preference_material](02-xingye-ui-atlas.html#preference_material)|LinearLayout  → image_frame、RelativeLayout、widget_frame|— / —|0|
|[preference_recyclerview](02-xingye-ui-atlas.html#preference_recyclerview)|RecyclerView |— / —|0|
|[preference_widget_checkbox](02-xingye-ui-atlas.html#preference_widget_checkbox)|CheckBox |— / —|0|
|[preference_widget_seekbar](02-xingye-ui-atlas.html#preference_widget_seekbar)|LinearLayout  → icon、RelativeLayout|— / —|0|
|[preference_widget_seekbar_material](02-xingye-ui-atlas.html#preference_widget_seekbar_material)|LinearLayout  → image_frame、LinearLayout|— / —|0|
|[preference_widget_switch](02-xingye-ui-atlas.html#preference_widget_switch)|Switch |— / —|0|
|[preference_widget_switch_compat](02-xingye-ui-atlas.html#preference_widget_switch_compat)|SwitchCompat |— / —|0|

### push

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[push_leading_banner](02-xingye-ui-atlas.html#push_leading_banner)|LinearLayoutCompat  → DayNightImageView、WeaverTextView、open_btn、push_leading_banner_close_btn|— / —|3|

### rank

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[rank_entrance_view](02-xingye-ui-atlas.html#rank_entrance_view)|ConstraintLayout  → iv_left_bottom_img、iv_mask、iv_left_top_img、iv_icon、tv_title、av_avatar_list|— / —|0|

### ranking

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[ranking_fragment_layout](02-xingye-ui-atlas.html#ranking_fragment_layout)|ConstraintLayout  → commonStatusView|— / —|0|
|[ranking_item_layout](02-xingye-ui-atlas.html#ranking_item_layout)|ConstraintLayout  → rank_number_container、rank_icon_container、rank_title、rank_sub_title、rank_tag_tv、rank_number|— / —|16|
|[ranking_more_item_layout](02-xingye-ui-atlas.html#ranking_more_item_layout)|ConstraintLayout  → ranking_more|— / —|0|

### record

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[record_container_fragement](02-xingye-ui-atlas.html#record_container_fragement)|ConstraintLayout  → vp、guideline、backIv、WeaverTextView、tabLayout|— / —|0|

### redbox

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[redbox_item_frame](02-xingye-ui-atlas.html#redbox_item_frame)|LinearLayout  → rn_frame_method、rn_frame_file|— / —|0|
|[redbox_item_title](02-xingye-ui-atlas.html#redbox_item_title)|TextView |— / —|0|
|[redbox_view](02-xingye-ui-atlas.html#redbox_view)|LinearLayout  → rn_redbox_stack、rn_redbox_line_separator、LinearLayout、LinearLayout|rn_redbox_line_separator、rn_redbox_loading_indicator、rn_redbox_report_label、rn_redbox_report_button / —|0|

### refer

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[refer_item_layout](02-xingye-ui-atlas.html#refer_item_layout)|ConstraintLayout  → npc_avatar、npc_name|— / —|2|

### reset

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[reset_password_fragment](02-xingye-ui-atlas.html#reset_password_fragment)|ConstraintLayout  → exitBtn、titleTv、subTitleTv、setPasswordInputSectionBg、setPasswordPrefixTv、setPasswordPrefixDivider|— / —|0|

### rn

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[rn_layout_edit_dev_server](02-xingye-ui-atlas.html#rn_layout_edit_dev_server)|ConstraintLayout  → debugNetworkTitle、tv_dev_server、edit_dev_server、debugEnvConfirmTv|— / —|0|
|[rn_layout_react_fragment](02-xingye-ui-atlas.html#rn_layout_react_fragment)|SafeReactRootContainer |— / —|0|

### sdm

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[sdm_base_myoffer_media_ad_view](02-xingye-ui-atlas.html#sdm_base_myoffer_media_ad_view)|RelativeLayout  → sdm_base_media_view_content、FrameLayout|— / —|0|
|[sdm_confirm](02-xingye-ui-atlas.html#sdm_confirm)|RoundRelativeLayout  → sdm_confirm_dialog_icon、sdm_confirm_dialog_title、sdm_confirm_dialog_version_name、sdm_confirm_dialog_publisher_name、sdm_confirm_dialog_give_up、sdm_confirm_dialog_download_|sdm_confirm_dialog_center_line2、sdm_confirm_dialog_desc / —|0|
|[sdm_myoffer_banner_ad_layout_300x250](02-xingye-ui-atlas.html#sdm_myoffer_banner_ad_layout_300x250)|RelativeLayout  → sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_install_btn_container、sdm_ll_title_desc、sdm_myoffer_banner_close、sdm_myoffer_include_4_el|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / —|0|
|[sdm_myoffer_banner_ad_layout_320x50](02-xingye-ui-atlas.html#sdm_myoffer_banner_ad_layout_320x50)|RelativeLayout  → sdm_myoffer_include_4_element_banner、sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_install_btn_container、sdm_ll_title_desc、sdm_myoffer_|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / —|0|
|[sdm_myoffer_banner_ad_layout_320x90](02-xingye-ui-atlas.html#sdm_myoffer_banner_ad_layout_320x90)|RelativeLayout  → sdm_myoffer_include_4_element_banner、sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、RelativeLayout、sdm_ll_title_desc、sdm_myoffer_include_guide2click_mask|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / —|0|
|[sdm_myoffer_banner_ad_layout_728x90](02-xingye-ui-atlas.html#sdm_myoffer_banner_ad_layout_728x90)|RelativeLayout  → sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_install_btn_container、sdm_ll_title_desc、sdm_myoffer_banner_close、sdm_myoffer_include_4_el|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / —|0|
|[sdm_myoffer_banner_ad_layout_no_main_res_320x90](02-xingye-ui-atlas.html#sdm_myoffer_banner_ad_layout_no_main_res_320x90)|RelativeLayout  → sdm_myoffer_include_4_element_banner、sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_install_btn、sdm_ll_title_desc、sdm_myoffer_include_guide2click_mask、sdm_myoffer_include_|sdm_myoffer_banner_icon、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / —|0|
|[sdm_myoffer_banner_ad_layout_pure_picture](02-xingye-ui-atlas.html#sdm_myoffer_banner_ad_layout_pure_picture)|RelativeLayout  → sdm_myoffer_include_4_element_banner、sdm_myoffer_include_guide2click_mask、sdm_myoffer_include_guide2click_container|— / —|0|
|[sdm_myoffer_banner_ad_layout_template](02-xingye-ui-atlas.html#sdm_myoffer_banner_ad_layout_template)|RelativeLayout  → sdm_myoffer_banner_template_view、sdm_myoffer_banner_close|— / —|0|
|[sdm_myoffer_banner_native_ad_layout_300x250](02-xingye-ui-atlas.html#sdm_myoffer_banner_native_ad_layout_300x250)|RelativeLayout  → sdm_myoffer_main_resouce_container、sdm_myoffer_ad_lable、sdm_myoffer_banner_ad_from、sdm_myoffer_banner_icon_container、sdm_ll_title_desc、sdm_myoffer_banner_close|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_ad_from、sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / —|0|
|[sdm_myoffer_banner_native_ad_layout_320x50](02-xingye-ui-atlas.html#sdm_myoffer_banner_native_ad_layout_320x50)|RelativeLayout  → sdm_myoffer_main_resouce_container、sdm_myoffer_banner_icon_container、sdm_myoffer_banner_close、sdm_myoffer_ad_logo_container、sdm_myoffer_ad_local_logo、sdm_ll_title_desc|sdm_myoffer_ad_logo、sdm_myoffer_version_name、sdm_myoffer_privacy_agreement、sdm_myoffer_banner_center_line、sdm_myoffer_permission_manage、sdm_myoffer_banner_center_line2、sd|0|
|[sdm_myoffer_banner_native_ad_layout_320x90](02-xingye-ui-atlas.html#sdm_myoffer_banner_native_ad_layout_320x90)|RelativeLayout  → sdm_myoffer_main_resouce_container、sdm_myoffer_ad_lable、sdm_myoffer_banner_ad_from、sdm_myoffer_banner_icon_container、sdm_ll_title_desc、sdm_myoffer_banner_close|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_ad_from / —|0|
|[sdm_myoffer_banner_native_ad_layout_728x90](02-xingye-ui-atlas.html#sdm_myoffer_banner_native_ad_layout_728x90)|RelativeLayout  → sdm_myoffer_main_resouce_container、sdm_myoffer_ad_lable、sdm_myoffer_banner_ad_from、sdm_myoffer_banner_icon_container、sdm_ll_title_desc、sdm_myoffer_banner_close|sdm_myoffer_main_resouce_container、sdm_myoffer_banner_ad_from / —|0|
|[sdm_myoffer_banner_native_ad_layout_no_main_res_320x90](02-xingye-ui-atlas.html#sdm_myoffer_banner_native_ad_layout_no_main_res_320x90)|RelativeLayout  → sdm_myoffer_banner_icon_container、sdm_myoffer_ad_lable、sdm_ll_title_desc、sdm_myoffer_banner_ad_install_btn、sdm_myoffer_include_4_element_banner|sdm_myoffer_banner_ad_title、sdm_myoffer_banner_desc / —|0|
|[sdm_myoffer_close_cta_button_layout](02-xingye-ui-atlas.html#sdm_myoffer_close_cta_button_layout)|merge  → sdm_myoffer_cta_button_minor、RelativeLayout|sdm_myoffer_cta_button_minor / —|0|
|[sdm_myoffer_close_header_view](02-xingye-ui-atlas.html#sdm_myoffer_close_header_view)|merge  → sdm_myoffer_feedback_ll_nobg_id、sdm_myoffer_tv_countdown_text、sdm_myoffer_btn_close_ch_id|— / —|0|
|[sdm_myoffer_confirm_dialog](02-xingye-ui-atlas.html#sdm_myoffer_confirm_dialog)|RelativeLayout  → sdm_myoffer_confirm_msg、sdm_myoffer_confirm_line_1、RelativeLayout|— / —|0|
|[sdm_myoffer_cta_button_layout](02-xingye-ui-atlas.html#sdm_myoffer_cta_button_layout)|merge  → sdm_myoffer_cta_button_minor、RelativeLayout|sdm_myoffer_cta_button_minor / —|0|
|[sdm_myoffer_endcard_improve_red_packet](02-xingye-ui-atlas.html#sdm_myoffer_endcard_improve_red_packet)|RelativeLayout  → sdm_myoffer_red_packet_cover、sdm_myoffer_red_packet_receive_page|sdm_myoffer_red_packet_anim_open_icon、sdm_myoffer_red_packet_receive_page / —|0|
|[sdm_myoffer_endcard_improve_rp_second_endcard](02-xingye-ui-atlas.html#sdm_myoffer_endcard_improve_rp_second_endcard)|RelativeLayout  → sdm_myoffer_second_ec_container|— / —|0|
|[sdm_myoffer_endcard_improve_second_endcard](02-xingye-ui-atlas.html#sdm_myoffer_endcard_improve_second_endcard)|RelativeLayout  → sdm_myoffer_second_ec_container|— / —|0|
|[sdm_myoffer_feedback](02-xingye-ui-atlas.html#sdm_myoffer_feedback)|RelativeLayout  → sdm_myoffer_feedback_container、sdm_myoffer_feedback_iv_close|— / —|0|
|[sdm_myoffer_feedback_button](02-xingye-ui-atlas.html#sdm_myoffer_feedback_button)|LinearLayout  → ImageView|— / —|0|
|[sdm_myoffer_feedback_land](02-xingye-ui-atlas.html#sdm_myoffer_feedback_land)|RelativeLayout  → sdm_myoffer_feedback_iv_close、sdm_myoffer_feedback_tv_abnormal、sdm_myoffer_feedback_ll_abnormal、sdm_myoffer_feedback_tv_report_ad、sdm_myoffer_feedback_ll_report_ad_1、sdm_|— / —|0|
|[sdm_myoffer_full_screen](02-xingye-ui-atlas.html#sdm_myoffer_full_screen)|RelativeLayout  → sdm_myoffer_banner_view_id、sdm_myoffer_player_view_id、sdm_myoffer_include_guide2click_mask、sdm_myoffer_banner_view_for_anim_player_id、sdm_myoffer_player_view_progress_bar|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_header_panel_view_id、sdm_myoffer_include_invalid_button_full_screen、sdm_myoffer_tv_reward_tips_ll_id、sdm_myoffer_btn_c|0|
|[sdm_myoffer_full_screen_top_panel](02-xingye-ui-atlas.html#sdm_myoffer_full_screen_top_panel)|LinearLayout  → sdm_myoffer_full_screen_top_banner_icon、LinearLayout、sdm_myoffer_full_screen_top_banner_cta|sdm_myoffer_full_screen_top_banner_title、sdm_myoffer_full_screen_top_banner_desc / —|0|
|[sdm_myoffer_g2c_inner_count_down_view](02-xingye-ui-atlas.html#sdm_myoffer_g2c_inner_count_down_view)|RelativeLayout  → sdm_myoffer_g2c_item_close_iv、LinearLayout、RelativeLayout|— / —|0|
|[sdm_myoffer_g2c_v2_chop_once](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_chop_once)|merge  → sdm_myoffer_g2c_item_close_iv、LinearLayout|— / —|0|
|[sdm_myoffer_g2c_v2_finger_slide_up](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_finger_slide_up)|merge  → sdm_myoffer_g2c_item_line、sdm_myoffer_g2c_item_point、sdm_myoffer_g2c_item_finger|— / —|0|
|[sdm_myoffer_g2c_v2_finger_slide_up_s](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_finger_slide_up_s)|merge  → sdm_myoffer_g2c_item_line、sdm_myoffer_g2c_item_point、sdm_myoffer_g2c_item_finger|— / —|0|
|[sdm_myoffer_g2c_v2_full_orientation](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_full_orientation)|merge  → sdm_myoffer_g2c_fullori_container|— / —|0|
|[sdm_myoffer_g2c_v2_gesture](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_gesture)|merge  → sdm_myoffer_g2c_item_container|— / sdm_myoffer_g2c_white_line|0|
|[sdm_myoffer_g2c_v2_gesture_v2](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_gesture_v2)|merge  → sdm_myoffer_g2c_item_container|— / —|0|
|[sdm_myoffer_g2c_v2_hint_text](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_hint_text)|merge  → sdm_myoffer_g2c_hint_text、sdm_myoffer_g2c_click_text|— / —|0|
|[sdm_myoffer_g2c_v2_jump_confirm](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_jump_confirm)|merge  → sdm_myoffer_g2c_jump_confirm_ignore、sdm_myoffer_ll_jump_confirm_container|— / —|0|
|[sdm_myoffer_g2c_v2_lucky_bag](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_lucky_bag)|merge  → sdm_myoffer_g2c_item_close_iv、LinearLayout|— / —|0|
|[sdm_myoffer_g2c_v2_pic_vertify](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_pic_vertify)|merge  → sdm_myoffer_g2c_picvertify、sdm_myoffer_g2c_picvertify_seekbar|sdm_myoffer_g2c_picvertify_seekbar / —|0|
|[sdm_myoffer_g2c_v2_puzzle_v2](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_puzzle_v2)|merge  → sdm_myoffer_g2c_item_close_iv、LinearLayout、sdm_myoffer_g2c_picvertify_seekbar|— / —|0|
|[sdm_myoffer_g2c_v2_question_dialog](02-xingye-ui-atlas.html#sdm_myoffer_g2c_v2_question_dialog)|merge  → LinearLayout|— / —|0|
|[sdm_myoffer_guide_to_click](02-xingye-ui-atlas.html#sdm_myoffer_guide_to_click)|merge  → sdm_myoffer_wave_anim_image、sdm_myoffer_wave_anim_image2、sdm_myoffer_guide_to_click_finger、sdm_myoffer_guide_to_click_hint|— / —|0|
|[sdm_myoffer_guide_to_click_v2](02-xingye-ui-atlas.html#sdm_myoffer_guide_to_click_v2)|merge  → sdm_myoffer_wave_anim_image、sdm_myoffer_wave_anim_image2、sdm_myoffer_guide_to_click_finger、sdm_myoffer_guide_to_click_hint|— / —|0|
|[sdm_myoffer_h5_template_half_screen](02-xingye-ui-atlas.html#sdm_myoffer_h5_template_half_screen)|RelativeLayout  → sdm_myoffer_player_view_container_id、sdm_myoffer_btn_close_id|sdm_myoffer_btn_close_id / sdm_myoffer_player_view_id|0|
|[sdm_myoffer_h5_template_splash](02-xingye-ui-atlas.html#sdm_myoffer_h5_template_splash)|merge  → sdm_myoffer_player_view_container_id、sdm_myoffer_include_splash_ad_layout_skip_area、sdm_myoffer_btn_close_id|sdm_myoffer_player_view_id、sdm_myoffer_btn_close_id / —|0|
|[sdm_myoffer_half_screen_empty_info](02-xingye-ui-atlas.html#sdm_myoffer_half_screen_empty_info)|RelativeLayout  → sdm_myoffer_rl_root、sdm_myoffer_include_invalid_button|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_include_invalid_button / —|0|
|[sdm_myoffer_half_screen_horizontal](02-xingye-ui-atlas.html#sdm_myoffer_half_screen_horizontal)|RelativeLayout  → sdm_myoffer_rl_root、sdm_myoffer_include_invalid_button|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_include_invalid_button / —|0|
|[sdm_myoffer_half_screen_letter_vertical](02-xingye-ui-atlas.html#sdm_myoffer_half_screen_letter_vertical)|RelativeLayout  → sdm_myoffer_rl_root|— / —|0|
|[sdm_myoffer_half_screen_vertical](02-xingye-ui-atlas.html#sdm_myoffer_half_screen_vertical)|RelativeLayout  → sdm_myoffer_rl_root、sdm_myoffer_include_invalid_button|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_include_invalid_button / —|0|
|[sdm_myoffer_include_4_element](02-xingye-ui-atlas.html#sdm_myoffer_include_4_element)|LinearLayout  → sdm_myoffer_four_element_container、sdm_myoffer_ad_logo_container|sdm_myoffer_four_element_container、sdm_myoffer_center_line1、sdm_myoffer_center_line2、sdm_myoffer_ad_logo / —|0|
|[sdm_myoffer_include_4_element_banner](02-xingye-ui-atlas.html#sdm_myoffer_include_4_element_banner)|RelativeLayout  → sdm_myoffer_banner_close、sdm_myoffer_publisher_name、LinearLayout|sdm_myoffer_publisher_name、sdm_myoffer_version_name、sdm_myoffer_privacy_agreement、sdm_myoffer_banner_center_line、sdm_myoffer_permission_manage、sdm_myoffer_banner_center_l|0|
|[sdm_myoffer_include_4_element_with_disclaimer](02-xingye-ui-atlas.html#sdm_myoffer_include_4_element_with_disclaimer)|LinearLayout  → sdm_myoffer_four_element_container、sdm_myoffer_ad_logo_container|sdm_myoffer_four_element_container、sdm_myoffer_center_line3、sdm_myoffer_center_line1、sdm_myoffer_center_line2、sdm_myoffer_ad_logo / —|0|
|[sdm_myoffer_include_4_element_with_feedback](02-xingye-ui-atlas.html#sdm_myoffer_include_4_element_with_feedback)|LinearLayout  → sdm_myoffer_four_element_container、sdm_myoffer_ad_logo_container|sdm_myoffer_four_element_container、sdm_myoffer_center_line1、sdm_myoffer_center_line2、sdm_myoffer_banner_self_ad_logo_label、sdm_myoffer_ad_logo / —|0|
|[sdm_myoffer_include_4_element_withbg](02-xingye-ui-atlas.html#sdm_myoffer_include_4_element_withbg)|RelativeLayout  → sdm_myoffer_include_4_element|— / —|0|
|[sdm_myoffer_include_banner_video_play_fail](02-xingye-ui-atlas.html#sdm_myoffer_include_banner_video_play_fail)|LinearLayout  → ImageView、TextView|— / —|0|
|[sdm_myoffer_include_guide2click_container](02-xingye-ui-atlas.html#sdm_myoffer_include_guide2click_container)|RelativeLayout |— / —|0|
|[sdm_myoffer_include_guide2click_mask](02-xingye-ui-atlas.html#sdm_myoffer_include_guide2click_mask)|ImageView |sdm_myoffer_guide2click_mask / —|0|
|[sdm_myoffer_include_invalid_button](02-xingye-ui-atlas.html#sdm_myoffer_include_invalid_button)|FrameLayout  → sdm_myoffer_invalid_btn|— / —|0|
|[sdm_myoffer_include_splash_ad_layout_ad_label](02-xingye-ui-atlas.html#sdm_myoffer_include_splash_ad_layout_ad_label)|FrameLayout  → sdm_myoffer_splash_ad_lable|sdm_myoffer_splash_ad_lable_area / —|0|
|[sdm_myoffer_include_splash_ad_layout_skip_area](02-xingye-ui-atlas.html#sdm_myoffer_include_splash_ad_layout_skip_area)|CloseFrameLayout  → sdm_myoffer_splash_skip|— / —|0|
|[sdm_myoffer_include_video_play_fail](02-xingye-ui-atlas.html#sdm_myoffer_include_video_play_fail)|LinearLayout  → ImageView、TextView|— / —|0|
|[sdm_myoffer_inctask_count_down_skip](02-xingye-ui-atlas.html#sdm_myoffer_inctask_count_down_skip)|RelativeLayout  → sdm_myoffer_inctask_close_view、LinearLayout|sdm_myoffer_inctask_desc / —|0|
|[sdm_myoffer_inctask_count_down_skip_double](02-xingye-ui-atlas.html#sdm_myoffer_inctask_count_down_skip_double)|RelativeLayout  → sdm_myoffer_inctask_close_view、LinearLayout|sdm_myoffer_inctask_desc、sdm_myoffer_inctask_double_second_reward_text / —|0|
|[sdm_myoffer_inctask_qa](02-xingye-ui-atlas.html#sdm_myoffer_inctask_qa)|RelativeLayout  → sdm_myoffer_inctask_close_view、LinearLayout|sdm_myoffer_inctask_right_hint / —|0|
|[sdm_myoffer_large_cta_button_layout](02-xingye-ui-atlas.html#sdm_myoffer_large_cta_button_layout)|merge  → sdm_myoffer_cta_button_major|— / —|0|
|[sdm_myoffer_letter_full_screen](02-xingye-ui-atlas.html#sdm_myoffer_letter_full_screen)|RoundCornerRelativeLayout  → sdm_myoffer_banner_view_id、sdm_myoffer_player_view_id、sdm_myoffer_banner_view_for_anim_player_id、sdm_myoffer_btn_mute_id、LinearLayout、sdm_myoffer_btn_close_header_view_id|sdm_myoffer_banner_view_id、sdm_myoffer_player_view_id、sdm_myoffer_banner_view_for_anim_player_id、sdm_myoffer_feedback_button、sdm_myoffer_btn_countdown_close_id、sdm_myoffe|0|
|[sdm_myoffer_letter_top_layout](02-xingye-ui-atlas.html#sdm_myoffer_letter_top_layout)|RelativeLayout  → sdm_myoffer_panel_cta_layout、sdm_myoffer_letter_icon、sdm_myoffer_include_4_element|sdm_myoffer_letter_icon / —|0|
|[sdm_myoffer_media_ad_view](02-xingye-ui-atlas.html#sdm_myoffer_media_ad_view)|RelativeLayout  → sdm_myoffer_media_ad_main_image_container、sdm_myoffer_media_ad_icon、sdm_myoffer_media_ad_cta_container、LinearLayout、sdm_myoffer_include_4_element_with_feedback、sdm_myoffe|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_media_ad_icon、sdm_myoffer_ad_lable / —|0|
|[sdm_myoffer_native_player_view](02-xingye-ui-atlas.html#sdm_myoffer_native_player_view)|merge  → sdm_myoffer_media_ad_video_player|— / —|0|
|[sdm_myoffer_panel_view_bottom_banner](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_bottom_banner)|RelativeLayout  → sdm_myoffer_ll_top_content、sdm_myoffer_panel_cta_layout、sdm_myoffer_include_invalid_button|sdm_myoffer_include_invalid_button / —|0|
|[sdm_myoffer_panel_view_bottom_banner_without_icon](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_bottom_banner_without_icon)|RelativeLayout  → sdm_myoffer_ll_top_content、sdm_myoffer_panel_cta_layout、sdm_myoffer_include_invalid_button|sdm_myoffer_iv_banner_icon、sdm_myoffer_include_invalid_button / —|0|
|[sdm_myoffer_panel_view_empty_info](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_empty_info)|RelativeLayout  → sdm_myoffer_panel_cta_layout、sdm_myoffer_include_4_element|— / —|0|
|[sdm_myoffer_panel_view_endcard_horizontal_portrait](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_endcard_horizontal_portrait)|RelativeLayout  → sdm_myoffer_panel_view_blank、sdm_myoffer_iv_banner_icon|sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button / —|0|
|[sdm_myoffer_panel_view_endcard_landscape](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_endcard_landscape)|RelativeLayout  → sdm_myoffer_ll_top_content、sdm_myoffer_panel_cta_layout、sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button、sdm_myoffer_include_4_element|sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button / —|0|
|[sdm_myoffer_panel_view_endcard_landscape_without_icon](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_endcard_landscape_without_icon)|RelativeLayout  → LinearLayout、sdm_myoffer_include_4_element|sdm_myoffer_iv_banner_icon、sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button / —|0|
|[sdm_myoffer_panel_view_endcard_portrait_without_icon](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_endcard_portrait_without_icon)|RelativeLayout  → sdm_myoffer_panel_view_blank、sdm_myoffer_iv_banner_icon|sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button、sdm_myoffer_iv_banner_icon / —|0|
|[sdm_myoffer_panel_view_endcard_vertical_portrait](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_endcard_vertical_portrait)|RelativeLayout  → LinearLayout、sdm_myoffer_panel_cta_layout、sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button|sdm_myoffer_shake_hint_text、sdm_myoffer_include_invalid_button / —|0|
|[sdm_myoffer_panel_view_full_screen_empty_info](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_full_screen_empty_info)|RelativeLayout  → sdm_myoffer_shake_hint_text、sdm_myoffer_panel_cta_layout、sdm_myoffer_include_invalid_button|sdm_myoffer_include_invalid_button / sdm_myoffer_shake_hint_text|0|
|[sdm_myoffer_panel_view_horizontal](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_horizontal)|RelativeLayout  → sdm_myoffer_panel_view_blank、sdm_myoffer_iv_banner_icon、RelativeLayout、sdm_myoffer_panel_cta_layout、sdm_myoffer_shake_hint_text、sdm_myoffer_include_4_element|sdm_myoffer_shake_hint_text / —|0|
|[sdm_myoffer_panel_view_horizontal_without_icon](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_horizontal_without_icon)|RelativeLayout  → sdm_myoffer_panel_view_blank、sdm_myoffer_iv_banner_icon、RelativeLayout、sdm_myoffer_panel_cta_layout、sdm_myoffer_shake_hint_text、sdm_myoffer_include_4_element|sdm_myoffer_iv_banner_icon、sdm_myoffer_shake_hint_text / —|0|
|[sdm_myoffer_panel_view_letter](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_letter)|RelativeLayout  → LinearLayout|— / —|0|
|[sdm_myoffer_panel_view_vertical](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_vertical)|RelativeLayout  → LinearLayout、sdm_myoffer_panel_cta_layout、sdm_myoffer_shake_hint_text、sdm_myoffer_include_4_element|sdm_myoffer_shake_hint_text / —|0|
|[sdm_myoffer_panel_view_vertical_without_icon](02-xingye-ui-atlas.html#sdm_myoffer_panel_view_vertical_without_icon)|RelativeLayout  → LinearLayout、sdm_myoffer_include_4_element|sdm_myoffer_iv_banner_icon、sdm_myoffer_shake_hint_text / —|0|
|[sdm_myoffer_rv_double_task_retention_dialog](02-xingye-ui-atlas.html#sdm_myoffer_rv_double_task_retention_dialog)|LinearLayout  → sdm_myoffer_rv_double_retention_tv_message、sdm_myoffer_rv_double_retention_btn_accept、sdm_myoffer_rv_double_retention_tv_reject|— / —|0|
|[sdm_myoffer_scale_first](02-xingye-ui-atlas.html#sdm_myoffer_scale_first)|RelativeLayout  → view_main、sdm_iv_left_top、sdm_iv_left_bottom、sdm_iv_right_top、sdm_iv_right_bottom|— / view_main|0|
|[sdm_myoffer_scale_second](02-xingye-ui-atlas.html#sdm_myoffer_scale_second)|RelativeLayout  → view_main、sdm_iv_left、sdm_iv_right_top、sdm_iv_right_bottom|— / view_main|0|
|[sdm_myoffer_scale_third](02-xingye-ui-atlas.html#sdm_myoffer_scale_third)|RelativeLayout  → view_main、sdm_iv_left_01、sdm_iv_left_02、sdm_iv_left_03、sdm_iv_left_04、sdm_iv_right_01|— / view_main|0|
|[sdm_myoffer_shake_border_thumb](02-xingye-ui-atlas.html#sdm_myoffer_shake_border_thumb)|merge  → sdm_myoffer_splash_shake_border_img、sdm_myoffer_splash_shake_hint_text|— / —|0|
|[sdm_myoffer_shake_native_border_thumb](02-xingye-ui-atlas.html#sdm_myoffer_shake_native_border_thumb)|merge  → sdm_myoffer_splash_shake_border_img、sdm_myoffer_splash_shake_hint_text|— / —|0|
|[sdm_myoffer_shake_text_hint](02-xingye-ui-atlas.html#sdm_myoffer_shake_text_hint)|merge  → sdm_myoffer_shake_text_hint_img、sdm_myoffer_shake_text_hint_title|— / —|0|
|[sdm_myoffer_shake_text_hint_splash](02-xingye-ui-atlas.html#sdm_myoffer_shake_text_hint_splash)|merge  → LinearLayout|— / —|0|
|[sdm_myoffer_shake_text_hint_splash_bottom](02-xingye-ui-atlas.html#sdm_myoffer_shake_text_hint_splash_bottom)|merge  → sdm_myoffer_shake_text_hint_img|— / —|0|
|[sdm_myoffer_shake_text_hint_white](02-xingye-ui-atlas.html#sdm_myoffer_shake_text_hint_white)|merge  → sdm_myoffer_shake_text_hint_img、sdm_myoffer_shake_text_hint_title|— / —|0|
|[sdm_myoffer_simple_guide_to_click](02-xingye-ui-atlas.html#sdm_myoffer_simple_guide_to_click)|merge  → sdm_myoffer_wave_anim_image、sdm_myoffer_wave_anim_image2、sdm_myoffer_guide_to_click_finger|— / —|0|
|[sdm_myoffer_simple_guide_to_click_cta](02-xingye-ui-atlas.html#sdm_myoffer_simple_guide_to_click_cta)|RelativeLayout  → sdm_myoffer_wave_anim_image、sdm_myoffer_wave_anim_image2、sdm_myoffer_guide_to_click_finger|— / —|0|
|[sdm_myoffer_simple_guide_to_click_s](02-xingye-ui-atlas.html#sdm_myoffer_simple_guide_to_click_s)|merge  → sdm_myoffer_wave_anim_image、sdm_myoffer_wave_anim_image2、sdm_myoffer_guide_to_click_finger|— / —|0|
|[sdm_myoffer_simple_media_ad_view](02-xingye-ui-atlas.html#sdm_myoffer_simple_media_ad_view)|merge  → sdm_myoffer_simple_background、sdm_myoffer_simple_main_image、sdm_myoffer_include_guide2click_mask、sdm_myoffer_include_guide2click_container|sdm_myoffer_simple_background、sdm_myoffer_simple_main_image / —|0|
|[sdm_myoffer_simple_player_banner_media_ad_view](02-xingye-ui-atlas.html#sdm_myoffer_simple_player_banner_media_ad_view)|merge  → sdm_myoffer_player_view_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_view_cover_icon_id、sdm_myoffer_player_view_resume_img_id、sdm_myoffer_include_banner_vid|sdm_myoffer_player_view_resume_img_id、sdm_myoffer_include_banner_video_play_fail / —|0|
|[sdm_myoffer_simple_player_media_ad_view](02-xingye-ui-atlas.html#sdm_myoffer_simple_player_media_ad_view)|merge  → sdm_myoffer_player_view_id、sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_view_cover_icon_id、sdm_myoffer_player_view_resu|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_player_view_resume_img_id、sdm_myoffer_include_video_play_fail、sdm_myoffer_player_view_replay_img_id / —|0|
|[sdm_myoffer_simple_player_no_g2c_media_ad_view](02-xingye-ui-atlas.html#sdm_myoffer_simple_player_no_g2c_media_ad_view)|merge  → sdm_myoffer_player_view_id、sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_view_cover_icon_id、sdm_myoffer_player_view_resu|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_player_view_resume_img_id、sdm_myoffer_include_video_play_fail、sdm_myoffer_player_view_replay_img_id / —|0|
|[sdm_myoffer_special_note](02-xingye-ui-atlas.html#sdm_myoffer_special_note)|merge  → sdm_myoffer_special_countdown_text、sdm_myoffer_special_cancel_text|— / —|0|
|[sdm_myoffer_special_note_simple](02-xingye-ui-atlas.html#sdm_myoffer_special_note_simple)|merge  → sdm_myoffer_special_countdown_text、sdm_myoffer_special_cancel_text|— / —|0|
|[sdm_myoffer_splash_ad_layout_asseblem_card_horizontal](02-xingye-ui-atlas.html#sdm_myoffer_splash_ad_layout_asseblem_card_horizontal)|merge  → sdm_myoffer_splash_ambience_bg、TextView、RoundCornerRelativeLayout、sdm_myoffer_include_splash_ad_layout_ad_label、sdm_myoffer_include_guide2click_mask、sdm_myoffer_splash_ic|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|0|
|[sdm_myoffer_splash_ad_layout_asseblem_card_vertical](02-xingye-ui-atlas.html#sdm_myoffer_splash_ad_layout_asseblem_card_vertical)|merge  → RelativeLayout、sdm_myoffer_include_splash_ad_layout_ad_label、sdm_myoffer_include_guide2click_mask、sdm_myoffer_splash_ad_cta_layout、sdm_myoffer_include_4_element、sdm_myoff|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|0|
|[sdm_myoffer_splash_ad_layout_asseblem_vertical_land](02-xingye-ui-atlas.html#sdm_myoffer_splash_ad_layout_asseblem_vertical_land)|merge  → RelativeLayout、sdm_myoffer_include_splash_ad_layout_ad_label、sdm_myoffer_include_guide2click_mask、sdm_myoffer_splash_ad_bottom_container、sdm_myoffer_include_4_element、sdm|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|0|
|[sdm_myoffer_splash_ad_layout_asseblem_vertical_land_left_skip](02-xingye-ui-atlas.html#sdm_myoffer_splash_ad_layout_asseblem_vertical_land_left_skip)|merge  → RelativeLayout、sdm_myoffer_include_splash_ad_layout_ad_label、sdm_myoffer_include_guide2click_mask、sdm_myoffer_splash_ad_cta_layout、sdm_myoffer_splash_enter_immediately_ar|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|0|
|[sdm_myoffer_splash_ad_layout_asseblem_vertical_port](02-xingye-ui-atlas.html#sdm_myoffer_splash_ad_layout_asseblem_vertical_port)|merge  → RelativeLayout、sdm_myoffer_include_splash_ad_layout_ad_label、sdm_myoffer_include_guide2click_mask、sdm_myoffer_splash_ad_bottom_container、sdm_myoffer_include_4_element、sdm|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|0|
|[sdm_myoffer_splash_ad_layout_asseblem_vertical_port_left_skip](02-xingye-ui-atlas.html#sdm_myoffer_splash_ad_layout_asseblem_vertical_port_left_skip)|merge  → RelativeLayout、sdm_myoffer_include_splash_ad_layout_ad_label、sdm_myoffer_include_guide2click_mask、sdm_myoffer_splash_ad_cta_layout、sdm_myoffer_splash_enter_immediately_ar|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|0|
|[sdm_myoffer_splash_ad_layout_single_bottom_slide](02-xingye-ui-atlas.html#sdm_myoffer_splash_ad_layout_single_bottom_slide)|merge  → sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|0|
|[sdm_myoffer_splash_ad_layout_single_land](02-xingye-ui-atlas.html#sdm_myoffer_splash_ad_layout_single_land)|RelativeLayout  → sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_feedback_button、sdm_myoffer_player_view_cove|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|0|
|[sdm_myoffer_splash_ad_layout_single_land_left_skip](02-xingye-ui-atlas.html#sdm_myoffer_splash_ad_layout_single_land_left_skip)|RelativeLayout  → sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_feedback_button、sdm_myoffer_player_view_cove|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|0|
|[sdm_myoffer_splash_ad_layout_single_port](02-xingye-ui-atlas.html#sdm_myoffer_splash_ad_layout_single_port)|merge  → sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_feedback_button、sdm_myoffer_player_view_cove|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|0|
|[sdm_myoffer_splash_ad_layout_single_port_left_skip](02-xingye-ui-atlas.html#sdm_myoffer_splash_ad_layout_single_port_left_skip)|merge  → sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_feedback_button、sdm_myoffer_player_view_cove|sdm_myoffer_splash_bg、sdm_myoffer_splash_ad_content_image_area、sdm_myoffer_player_view_id、sdm_myoffer_btn_mute_id、sdm_myoffer_player_view_cover_img_id、sdm_myoffer_player_|0|
|[sdm_myoffer_splash_endcard](02-xingye-ui-atlas.html#sdm_myoffer_splash_endcard)|RelativeLayout  → sdm_myoffer_splash_endcard_top_bg、ImageView、sdm_myoffer_splash_endcard_icon、LinearLayout、sdm_myoffer_splash_endcard_cta、sdm_myoffer_splash_endcard_shake_hint_text|sdm_myoffer_splash_endcard_title、sdm_myoffer_splash_endcard_desc、sdm_myoffer_splash_endcard_shake_hint_text / —|0|
|[sdm_myoffer_splash_shake_button](02-xingye-ui-atlas.html#sdm_myoffer_splash_shake_button)|LinearLayout  → sdm_tv_splash_shake_view_icon、sdm_tv_splash_shake_view_hint_text|— / —|0|
|[sdm_myoffer_splash_shake_hint_text](02-xingye-ui-atlas.html#sdm_myoffer_splash_shake_hint_text)|FrameLayout  → LinearLayout|— / —|0|
|[sdm_myoffer_template_left_image](02-xingye-ui-atlas.html#sdm_myoffer_template_left_image)|RelativeLayout  → sdm_myoffer_rl、sdm_myoffer_include_4_element_with_feedback、sdm_myoffer_media_ad_main_image_container、sdm_myoffer_ad_lable、sdm_myoffer_include_guide2click_mask、sdm_myoffer|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_ad_lable / —|0|
|[sdm_myoffer_template_left_text](02-xingye-ui-atlas.html#sdm_myoffer_template_left_text)|RelativeLayout  → sdm_myoffer_rl、sdm_myoffer_include_4_element_with_feedback、sdm_myoffer_media_ad_main_image_container、sdm_myoffer_ad_lable、sdm_myoffer_include_guide2click_mask、sdm_myoffer|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_ad_lable / —|0|
|[sdm_myoffer_template_text_float](02-xingye-ui-atlas.html#sdm_myoffer_template_text_float)|RelativeLayout  → sdm_myoffer_media_ad_icon、sdm_myoffer_media_ad_cta_container、sdm_myoffer_title_desc、sdm_myoffer_include_4_element_with_feedback、sdm_myoffer_media_ad_main_image_container、|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_ad_lable / —|0|
|[sdm_myoffer_template_top_image](02-xingye-ui-atlas.html#sdm_myoffer_template_top_image)|RelativeLayout  → sdm_myoffer_media_ad_icon、sdm_myoffer_media_ad_cta_container、sdm_myoffer_title_desc、sdm_myoffer_include_4_element_with_feedback、sdm_myoffer_media_ad_main_image_container、|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_ad_lable / —|0|
|[sdm_myoffer_template_top_text](02-xingye-ui-atlas.html#sdm_myoffer_template_top_text)|RelativeLayout  → sdm_myoffer_media_ad_icon、sdm_myoffer_media_ad_cta_container、sdm_myoffer_title_desc、sdm_myoffer_include_4_element、sdm_myoffer_media_ad_main_image_container、sdm_myoffer_ad|sdm_myoffer_media_ad_bg_blur、sdm_myoffer_media_ad_main_image、sdm_myoffer_media_ad_simple_player_view_no_g2c、sdm_myoffer_ad_lable / —|0|
|[sdm_myoffer_thirdparty_full_screen](02-xingye-ui-atlas.html#sdm_myoffer_thirdparty_full_screen)|RelativeLayout  → sdm_myoffer_banner_view_id、sdm_myoffer_include_4_element、LinearLayout、LinearLayout|— / —|0|
|[sdm_swipe_g2c_v2_guide](02-xingye-ui-atlas.html#sdm_swipe_g2c_v2_guide)|LinearLayout  → sdm_swipe_interaction_host、sdm_swipe_hint_text|sdm_swipe_stack_horizontal、sdm_swipe_stack_vertical / —|0|
|[sdm_twist_g2c_v2_guide](02-xingye-ui-atlas.html#sdm_twist_g2c_v2_guide)|RelativeLayout  → LinearLayout|— / —|0|
|[sdm_web_load_fail_refresh](02-xingye-ui-atlas.html#sdm_web_load_fail_refresh)|merge  → ImageView、TextView、sdm_web_load_fail_refresh|— / —|0|

### select

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[select_dialog_item_material](02-xingye-ui-atlas.html#select_dialog_item_material)|TextView |— / —|0|
|[select_dialog_multichoice_material](02-xingye-ui-atlas.html#select_dialog_multichoice_material)|CheckedTextView |— / —|0|
|[select_dialog_singlechoice_material](02-xingye-ui-atlas.html#select_dialog_singlechoice_material)|CheckedTextView |— / —|0|

### send

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[send_input_dialog](02-xingye-ui-atlas.html#send_input_dialog)|FrameLayout  → input_container|— / —|3|

### sensors

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[sensors_analytics_debug_mode_dialog_content](02-xingye-ui-atlas.html#sensors_analytics_debug_mode_dialog_content)|LinearLayout  → LinearLayout、View、sensors_analytics_debug_mode_track、View、sensors_analytics_debug_mode_only、View|— / —|0|
|[sensors_analytics_dialog_loading](02-xingye-ui-atlas.html#sensors_analytics_dialog_loading)|LinearLayout  → sensors_analytics_rotate_layout、TextView|— / —|0|
|[sensors_analytics_verification_code](02-xingye-ui-atlas.html#sensors_analytics_verification_code)|LinearLayout  → sensors_analytics_verification_code_title、TextView、sensors_analytics_pairing_code|— / —|0|

### setting

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[setting_age_confirm_dialog](02-xingye-ui-atlas.html#setting_age_confirm_dialog)|FrameLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[setting_cocreate_setting_dialog](02-xingye-ui-atlas.html#setting_cocreate_setting_dialog)|FrameLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[setting_fragment](02-xingye-ui-atlas.html#setting_fragment)|FrameLayout  → FrameLayout|debug / —|17|
|[setting_fragment_user_permanent_personality](02-xingye-ui-atlas.html#setting_fragment_user_permanent_personality)|ConstraintLayout  → closeIv、WeaverTextView、cardSwitch、desc|— / —|2|
|[setting_guardian_control_fragment](02-xingye-ui-atlas.html#setting_guardian_control_fragment)|FrameLayout  → LinearLayout、errorContainer、loading|contentContainer、emailError、errorContainer、loading / —|13|
|[setting_item_layout](02-xingye-ui-atlas.html#setting_item_layout)|ConstraintLayout  → settingTitleTv、redDotIv、end_barrier、settingSubTitleTv、settingArrow、settingCopy|redDotIv / —|17|
|[setting_logout_dialog](02-xingye-ui-atlas.html#setting_logout_dialog)|FrameLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[setting_persona_verification_fragment](02-xingye-ui-atlas.html#setting_persona_verification_fragment)|LinearLayout  → back、FrameLayout|errorContainer / —|3|
|[setting_system_permission_fragment](02-xingye-ui-atlas.html#setting_system_permission_fragment)|ConstraintLayout  → closeIv、WeaverTextView、permissionRv|— / —|0|
|[setting_system_permission_item](02-xingye-ui-atlas.html#setting_system_permission_item)|ConstraintLayout  → permissionTitleTv、end_barrier、permissionSubTitleTv、permissionArrow|— / —|0|
|[setting_teen_exchange_dialog](02-xingye-ui-atlas.html#setting_teen_exchange_dialog)|ConstraintLayout  → commonDialogDim、commonDialogContentLyt、teenagerLogoIv|— / —|0|
|[setting_teenager_close_password_fragment](02-xingye-ui-atlas.html#setting_teenager_close_password_fragment)|FrameLayout  → ConstraintLayout|— / —|0|
|[setting_teenager_find_password_fragment](02-xingye-ui-atlas.html#setting_teenager_find_password_fragment)|FrameLayout  → ConstraintLayout|— / —|0|
|[setting_teenager_guide_dialog](02-xingye-ui-atlas.html#setting_teenager_guide_dialog)|LinearLayoutCompat  → teenagerDialogLogoIv、LinearLayoutCompat|— / —|1|
|[setting_teenager_guide_dialog_halfscreen](02-xingye-ui-atlas.html#setting_teenager_guide_dialog_halfscreen)|FrameLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[setting_teenager_open_fragment](02-xingye-ui-atlas.html#setting_teenager_open_fragment)|FrameLayout |— / —|0|
|[setting_teenager_open_password_check_fragment](02-xingye-ui-atlas.html#setting_teenager_open_password_check_fragment)|FrameLayout  → ConstraintLayout|— / —|0|
|[setting_teenager_open_password_fragment](02-xingye-ui-atlas.html#setting_teenager_open_password_fragment)|FrameLayout  → ConstraintLayout|— / —|0|
|[setting_teenager_open_welcome_fragment](02-xingye-ui-atlas.html#setting_teenager_open_welcome_fragment)|FrameLayout  → ConstraintLayout|— / —|0|
|[setting_vid_alert_dialog_lyt](02-xingye-ui-atlas.html#setting_vid_alert_dialog_lyt)|FrameLayout  → main_container|— / —|2|

### share

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[share_card_image_template_layout](02-xingye-ui-atlas.html#share_card_image_template_layout)|ConstraintLayout  → shareImageTemplateIv、sharedImageTemplateBorderIv、shareImageIcon、shareImageTemplateFlagIv、ai_generate_tv、RealtimeBlurView|— / —|14|
|[share_clone_npc_image_bitmap](02-xingye-ui-atlas.html#share_clone_npc_image_bitmap)|ConstraintLayout  → ConstraintLayout、cl_person_info_layout|— / —|14|
|[share_end_dialog_fragment](02-xingye-ui-atlas.html#share_end_dialog_fragment)|ConstraintLayout  → letter、top_title_tv、crown_iv、title_iv、title_tv、subtitle_tv|top_title_tv、crown_iv / —|6|
|[share_image_template_layout](02-xingye-ui-atlas.html#share_image_template_layout)|ConstraintLayout  → shareImageIcon、shareImageTemplateIv、logoIv、aiMark、shareImageTemplateQrCodeIv、shareImageTemplateDescTv|aiMark / —|14|
|[share_item](02-xingye-ui-atlas.html#share_item)|ConstraintLayout  → shareItemIv、newFeatureIcon、shareItemTv|— / —|2|
|[share_item_multi_line](02-xingye-ui-atlas.html#share_item_multi_line)|ConstraintLayout  → shareItemIv、shareItemTv|— / —|0|
|[share_layout_actions_v2](02-xingye-ui-atlas.html#share_layout_actions_v2)|ConstraintLayout  → close_btn、share_title、debug_mark、share_channels_rv、share_actions_rv|debug_mark / —|3|
|[share_npc_fm_image](02-xingye-ui-atlas.html#share_npc_fm_image)|ConstraintLayout  → image、share_image、cd、fm_title、fm_npc_name、fm_fake_progress_left|— / —|4|
|[share_npc_image_layout](02-xingye-ui-atlas.html#share_npc_image_layout)|ConstraintLayout  → image、WeaverTextView、logo、text、sub_text|— / —|14|
|[share_preview_fragment](02-xingye-ui-atlas.html#share_preview_fragment)|ConstraintLayout  → commonDialogDim、backgroundImage、video_player、longImageIv、screenshotHintView、shareActions|video_player、screenshotHintView / —|2|

### side

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[side_bar_background_music_row](02-xingye-ui-atlas.html#side_bar_background_music_row)|ConstraintLayout  → bgmTextContainer、bgmRedDotIv、bgmTrailingContainer、bgmSelectionHotArea|bgmRedDotIv、bgmLockIv / —|7|
|[side_bar_content_item](02-xingye-ui-atlas.html#side_bar_content_item)|ConstraintLayout  → icon、name、badgeText、redDot|badgeText、redDot / —|6|
|[side_bar_core_feature_item](02-xingye-ui-atlas.html#side_bar_core_feature_item)|ConstraintLayout  → icon、name、badgeText、redDot|badgeText、redDot / —|52|
|[side_bar_dynamic_setting_item](02-xingye-ui-atlas.html#side_bar_dynamic_setting_item)|ConstraintLayout  → settingTitle、settingDesc、pricingIcon、pricingDesc、toggle|settingDesc、pricingIcon、pricingDesc / —|46|
|[side_bar_fragment](02-xingye-ui-atlas.html#side_bar_fragment)|DrawerLayout  → contentView、contentContainer|chatPromptLoadingContainer / —|14|
|[side_bar_fragment_v2](02-xingye-ui-atlas.html#side_bar_fragment_v2)|DrawerLayout  → contentView、contentContainer|bgmRedDotIv、bgmLockIv、voiceRedDotIv、modelRedDotIv、modelBadgeContainer、modelBadgeIconIv、modelNewTv、modelNameTv、bgRedDotIv、settingsGroup3 / —|46|
|[side_bar_setting_item](02-xingye-ui-atlas.html#side_bar_setting_item)|ConstraintLayout  → contentTv、subContentTv、redDotIv、settingSwitch|— / —|2|

### slide

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[slide_bar_edit_column_item](02-xingye-ui-atlas.html#slide_bar_edit_column_item)|merge  → arrow_icon、title、sub_title|— / —|0|
|[slide_bar_item_right_red_dot_layout](02-xingye-ui-atlas.html#slide_bar_item_right_red_dot_layout)|merge  → titleTv、redDotIv|— / —|1|
|[slide_bar_layout](02-xingye-ui-atlas.html#slide_bar_layout)|ConstraintLayout  → blurBg、scrollLayout|chatPromptInfo / —|0|
|[slide_bar_setting_action_item](02-xingye-ui-atlas.html#slide_bar_setting_action_item)|ConstraintLayout  → contentTv、subContentTv、redDotIv、rightContentTv、arrowIc|subContentTv、rightContentTv / —|5|
|[slide_bar_setting_item](02-xingye-ui-atlas.html#slide_bar_setting_item)|ConstraintLayout  → settingContent、settingSwitch|— / —|0|

### slidebar

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[slidebar_background_music_item](02-xingye-ui-atlas.html#slidebar_background_music_item)|ConstraintLayout  → stateIv、textContainer、playbackAnimation、hotAreaGuideline、selectionHotArea、playbackHotArea|— / —|20|
|[slidebar_background_music_select_dialog](02-xingye-ui-atlas.html#slidebar_background_music_select_dialog)|LinearLayout  → ConstraintLayout、FrameLayout|errorContainer、emptyContainer、listContainer、pagingFooter、pagingRetryTv、submitProgress / —|20|
|[slidebar_item_user_master](02-xingye-ui-atlas.html#slidebar_item_user_master)|ConstraintLayout  → avatar、tvTitle、ivGender、tvTag、tvStatus、tvDescription|ivGender / —|8|
|[slidebar_item_user_master_empty](02-xingye-ui-atlas.html#slidebar_item_user_master_empty)|ConstraintLayout  → avatar、tvTitle、tvDescription、btnCreate|— / —|8|

### spend

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[spend_level_benefit_card_item](02-xingye-ui-atlas.html#spend_level_benefit_card_item)|FrameLayout  → ConstraintLayout、ivDotsDecoration、ivLockedBadge|ivLockedBadge / —|6|
|[spend_level_benefit_section](02-xingye-ui-atlas.html#spend_level_benefit_section)|FrameLayout  → ivSectionBg、ivWatermark、LinearLayout|pageIndicator / —|2|
|[spend_level_card_view](02-xingye-ui-atlas.html#spend_level_card_view)|FrameLayout  → layoutBgContainer、ivWatermark、ConstraintLayout|ivCardBorder / —|3|
|[spend_level_diamond_balance_view](02-xingye-ui-atlas.html#spend_level_diamond_balance_view)|merge  → ivBottomDecoration、LinearLayout|ivBottomDecoration、layoutExpiring / —|5|
|[spend_level_gift_card_item](02-xingye-ui-atlas.html#spend_level_gift_card_item)|FrameLayout  → ConstraintLayout|tvLevelUnlocked、layoutLevelTag / —|36|
|[spend_level_gift_icon_view](02-xingye-ui-atlas.html#spend_level_gift_icon_view)|merge  → ivGiftIcon、pagGiftIcon、giftLabelBg、tvGiftLabel|pagGiftIcon / —|10|
|[spend_level_iap_dialog_fragment](02-xingye-ui-atlas.html#spend_level_iap_dialog_fragment)|LinearLayout  → rvEntrance、layoutRoot|rvEntrance、layoutVipHint、layoutGiftTab / —|7|
|[spend_level_pointer_tab_item](02-xingye-ui-atlas.html#spend_level_pointer_tab_item)|LinearLayout  → ivPointer、tvLabel|— / —|0|
|[spend_level_sub_tab_item](02-xingye-ui-atlas.html#spend_level_sub_tab_item)|LinearLayout  → tvTabLabel、indicator|— / indicator|2|
|[spend_level_subscription_bar](02-xingye-ui-atlas.html#spend_level_subscription_bar)|merge  → ivCrown、ivLogo、tvBenefit、tvGet、ivArrow|— / —|0|
|[spend_level_up_dialog_fragment](02-xingye-ui-atlas.html#spend_level_up_dialog_fragment)|ConstraintLayout  → cardContainer、closeBtn|— / —|2|
|[spend_level_wallet_fragment](02-xingye-ui-atlas.html#spend_level_wallet_fragment)|FrameLayout  → ivLevelBgUp、infoIv、ivLevelBgDown、layoutContent|purchasePager、tvGiftSectionTitle、tvDiamondSectionTitle、subscriptionBar、rvDiamondList、tvEntranceTitle、rvEntrance、purchaseBottomSafeArea、stickySubTabView / —|28|

### splash

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[splash_ad_layout](02-xingye-ui-atlas.html#splash_ad_layout)|ConstraintLayout  → main_container、title_icon、adSkipBtn、adTag、buttonLottieView、guideline|splash_player_view、ad_title / —|10|

### starship

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[starship_wallet_confirm_dialog](02-xingye-ui-atlas.html#starship_wallet_confirm_dialog)|LinearLayout  → drag_line、titleLabel、contentLabel、tipsLabel、confirmButton|— / —|0|

### subscribe

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[subscribe_dialog_guide](02-xingye-ui-atlas.html#subscribe_dialog_guide)|LinearLayout  → close、img、title、desc、more、FrameLayout|alipay_badge_container / —|3|

### subscription

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[subscription_bar_lyt](02-xingye-ui-atlas.html#subscription_bar_lyt)|merge  → talkiePlusCrownIV、talkiePlusTextIV、talkiePlusBenefitTV、talkiePlusGetTV、talkiePlusArrowIV、talkiePlusClaimTV|— / —|0|
|[subscription_dialog](02-xingye-ui-atlas.html#subscription_dialog)|ConstraintLayout  → subscribeTV|— / —|0|

### support

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[support_simple_spinner_dropdown_item](02-xingye-ui-atlas.html#support_simple_spinner_dropdown_item)|TextView |— / —|0|

### test

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[test_action_chip](02-xingye-ui-atlas.html#test_action_chip)|Chip |— / —|0|
|[test_chip_zero_corner_radius](02-xingye-ui-atlas.html#test_chip_zero_corner_radius)|Chip |— / —|0|
|[test_design_checkbox](02-xingye-ui-atlas.html#test_design_checkbox)|LinearLayout  → test_checkbox_android_button_tint、test_checkbox_app_button_tint|— / —|0|
|[test_design_radiobutton](02-xingye-ui-atlas.html#test_design_radiobutton)|LinearLayout  → test_radiobutton_android_button_tint、test_radiobutton_app_button_tint|— / —|0|
|[test_navigation_bar_item_layout](02-xingye-ui-atlas.html#test_navigation_bar_item_layout)|merge  → navigation_bar_item_icon_view、navigation_bar_item_labels_group|— / navigation_bar_item_large_label_view|0|
|[test_reflow_chipgroup](02-xingye-ui-atlas.html#test_reflow_chipgroup)|ChipGroup  → chip1、chip2、chip3|— / —|0|
|[test_toolbar](02-xingye-ui-atlas.html#test_toolbar)|MaterialToolbar |— / —|0|
|[test_toolbar_custom_background](02-xingye-ui-atlas.html#test_toolbar_custom_background)|MaterialToolbar |— / —|0|
|[test_toolbar_elevation](02-xingye-ui-atlas.html#test_toolbar_elevation)|MaterialToolbar |— / —|0|
|[test_toolbar_surface](02-xingye-ui-atlas.html#test_toolbar_surface)|MaterialToolbar |— / —|0|

### text

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[text_view_with_line_height_from_appearance](02-xingye-ui-atlas.html#text_view_with_line_height_from_appearance)|MaterialTextView |— / —|0|
|[text_view_with_line_height_from_layout](02-xingye-ui-atlas.html#text_view_with_line_height_from_layout)|MaterialTextView |— / —|0|
|[text_view_with_line_height_from_style](02-xingye-ui-atlas.html#text_view_with_line_height_from_style)|MaterialTextView |— / —|0|
|[text_view_with_theme_line_height](02-xingye-ui-atlas.html#text_view_with_theme_line_height)|MaterialTextView |— / —|0|
|[text_view_without_line_height](02-xingye-ui-atlas.html#text_view_without_line_height)|MaterialTextView |— / —|0|

### transaction

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[transaction_record_filter](02-xingye-ui-atlas.html#transaction_record_filter)|LinearLayoutCompat  → transaction_record_filter_all_tv、transaction_record_filter_income_tv、transaction_record_filter_expense_tv|— / —|0|
|[transaction_record_fragment](02-xingye-ui-atlas.html#transaction_record_fragment)|ConstraintLayout  → guideline、transaction_record_filter_ll、recyclerView|— / —|1|
|[transaction_record_item](02-xingye-ui-atlas.html#transaction_record_item)|ConstraintLayout  → transaction_record_item_title_tv、transaction_record_item_time_tv、transaction_record_item_icon_iv、transaction_record_item_amount_tv|— / —|0|
|[transaction_record_list_empty](02-xingye-ui-atlas.html#transaction_record_list_empty)|ConstraintLayout |— / —|0|

### tt

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[tt_adl_notification_layout](02-xingye-ui-atlas.html#tt_adl_notification_layout)|LinearLayout  → tt_appdownloader_icon、RelativeLayout、tt_appdownloader_action|tt_appdownloader_download_success、tt_appdownloader_download_progress、tt_appdownloader_download_progress_new / —|0|
|[tt_install_notification_layout](02-xingye-ui-atlas.html#tt_install_notification_layout)|LinearLayout  → tt_install_icon、LinearLayout、tt_install_button|— / —|0|

### typed

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[typed_owner_card_item](02-xingye-ui-atlas.html#typed_owner_card_item)|SimpleCardView  → add_card_icon、checkbox、duplicateLyt、status|add_card_icon、duplicateLyt / —|30|

### ucrop

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[ucrop_activity_photobox](02-xingye-ui-atlas.html#ucrop_activity_photobox)|RelativeLayout  → toolbar、ucrop_frame、controls_wrapper|controls_wrapper / —|0|
|[ucrop_aspect_ratio](02-xingye-ui-atlas.html#ucrop_aspect_ratio)|FrameLayout  → AspectRatioTextView|— / —|0|
|[ucrop_controls](02-xingye-ui-atlas.html#ucrop_controls)|RelativeLayout  → wrapper_controls、controls_shadow、wrapper_states|— / —|0|
|[ucrop_fragment_photobox](02-xingye-ui-atlas.html#ucrop_fragment_photobox)|RelativeLayout  → ucrop_frame、controls_wrapper|controls_wrapper / —|0|
|[ucrop_layout_rotate_wheel](02-xingye-ui-atlas.html#ucrop_layout_rotate_wheel)|RelativeLayout  → text_view_rotate、rotate_scroll_wheel、wrapper_reset_rotate、wrapper_rotate_by_angle|RelativeLayout / —|0|
|[ucrop_layout_scale_wheel](02-xingye-ui-atlas.html#ucrop_layout_scale_wheel)|RelativeLayout  → text_view_scale、scale_scroll_wheel|— / —|0|
|[ucrop_view](02-xingye-ui-atlas.html#ucrop_view)|merge  → image_view_crop、view_overlay|— / —|0|

### ugc

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[ugc_activity_material_share_back](02-xingye-ui-atlas.html#ugc_activity_material_share_back)|ConstraintLayout  → fragment|— / —|0|
|[ugc_activity_native_compose](02-xingye-ui-atlas.html#ugc_activity_native_compose)|ConstraintLayout  → bottom_operation、coordLayout、refer_layout|btn_create_loading / —|18|
|[ugc_activity_share_preview](02-xingye-ui-atlas.html#ugc_activity_share_preview)|ConstraintLayout |— / —|0|
|[ugc_authentication_dialog](02-xingye-ui-atlas.html#ugc_authentication_dialog)|ConstraintLayout  → dragBar、titleTv、descriptionTv、GradientBorderView、cardProtocolContainer、confirmBtn|cardProtocolContainer / —|3|
|[ugc_author_card_crop_fragment](02-xingye-ui-atlas.html#ugc_author_card_crop_fragment)|ConstraintLayout  → title、ugcEditContainer、ugcEditBottomBarLyt|— / —|0|
|[ugc_author_card_figure_container_fragment](02-xingye-ui-atlas.html#ugc_author_card_figure_container_fragment)|ConstraintLayout  → selectedFigure、main_mask、bottom_shadow、top_shadow、figureTopBar、fragmentContainer|main_mask、bottom_shadow / —|4|
|[ugc_author_card_figure_create_fragment](02-xingye-ui-atlas.html#ugc_author_card_figure_create_fragment)|ConstraintLayout  → NestedScrollView、buttonSection|npcDescEt / —|10|
|[ugc_author_card_figure_edit_fragment](02-xingye-ui-atlas.html#ugc_author_card_figure_edit_fragment)|ConstraintLayout  → View、bottom_bg、image_not_passed、storyNsView、buttonSection、editCiteSection|buttonSection、editCiteSection / —|11|
|[ugc_author_card_help_dialog_fragment](02-xingye-ui-atlas.html#ugc_author_card_help_dialog_fragment)|ConstraintLayout  → title、closeBtn、guideRv、confirmBtn|— / —|0|
|[ugc_author_card_option_dialog](02-xingye-ui-atlas.html#ugc_author_card_option_dialog)|FrameLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[ugc_author_card_preview_dialog_fragment](02-xingye-ui-atlas.html#ugc_author_card_preview_dialog_fragment)|ConstraintLayout  → title、reportIv、secureHintTv、figurePageVp、indicator、confirmBtn|reportIv / —|3|
|[ugc_author_card_story_guide_item](02-xingye-ui-atlas.html#ugc_author_card_story_guide_item)|ConstraintLayout  → title、content、link|— / —|0|
|[ugc_author_card_upload_container_fragment](02-xingye-ui-atlas.html#ugc_author_card_upload_container_fragment)|FrameLayout |— / —|0|
|[ugc_author_card_upload_edit_fragment](02-xingye-ui-atlas.html#ugc_author_card_upload_edit_fragment)|ConstraintLayout  → guideline、ImageView、containerTitleTv、NestedScrollView、buttonSection|— / —|0|
|[ugc_author_plot_edit_fragment](02-xingye-ui-atlas.html#ugc_author_plot_edit_fragment)|LinearLayout  → storyNsView、buttonSection、rewriteButtonSection、plotButtonSection、editCiteSection|buttonSection、rewriteButtonSection、plotButtonSection、editCiteSection / —|25|
|[ugc_avatar_preview_cover](02-xingye-ui-atlas.html#ugc_avatar_preview_cover)|ConstraintLayout  → View、View、ugcAvatarPreviewBackIv、ugcAvatarPreviewReportIv、ugcAvatarPreviewSelectLyt|ugcAvatarPreviewReportIv / —|3|
|[ugc_avatar_style_item](02-xingye-ui-atlas.html#ugc_avatar_style_item)|FrameLayout  → avatar_style_category|— / —|1|
|[ugc_avatar_with_delete](02-xingye-ui-atlas.html#ugc_avatar_with_delete)|ConstraintLayout  → member_avatar、delete_btn、member_name|— / —|4|
|[ugc_bgm_item_loadmore](02-xingye-ui-atlas.html#ugc_bgm_item_loadmore)|ConstraintLayout  → loadingIcon、loadingText|— / —|0|
|[ugc_bgm_item_selection](02-xingye-ui-atlas.html#ugc_bgm_item_selection)|ConstraintLayout  → idle_icon、playing_icon、bgm_title、default_tag、bgm_tags、check_mark|— / —|0|
|[ugc_bottom_item](02-xingye-ui-atlas.html#ugc_bottom_item)|merge  → tabText、tab_indicator、tabRedDot|tabRedDot / tab_indicator|4|
|[ugc_bottom_slide_menu_layout](02-xingye-ui-atlas.html#ugc_bottom_slide_menu_layout)|ConstraintLayout  → tv_attached_view、tv_unattached_view、fl_delete|— / tv_attached_view、tv_unattached_view、fl_delete|5|
|[ugc_center_create_item](02-xingye-ui-atlas.html#ugc_center_create_item)|merge  → itemIcon、itemTV、itemRedDot、tag|itemRedDot / —|3|
|[ugc_center_create_subitem](02-xingye-ui-atlas.html#ugc_center_create_subitem)|merge  → subItemIcon、subItemTV、subItemRedDot、tag|subItemRedDot / —|3|
|[ugc_center_draft](02-xingye-ui-atlas.html#ugc_center_draft)|ConstraintLayout  → UGCDraftIcon、UGCDraftTV、UGCDraftCount|UGCDraftCount / —|2|
|[ugc_center_more_item_layout](02-xingye-ui-atlas.html#ugc_center_more_item_layout)|FrameLayout  → DayNightImageView|— / —|0|
|[ugc_challenge_guide_dialog](02-xingye-ui-atlas.html#ugc_challenge_guide_dialog)|LinearLayout  → View、image、title、desc、confirmBtn|— / —|0|
|[ugc_chat_ability_dialog](02-xingye-ui-atlas.html#ugc_chat_ability_dialog)|FrameLayout  → commonDialogDim、commonDialogContentLyt|— / —|6|
|[ugc_chat_template_fragment](02-xingye-ui-atlas.html#ugc_chat_template_fragment)|ConstraintLayout  → guideline、ImageView、WeaverTextView、importBtn、FixedContentNestedScrollView、bottomBgView|— / —|4|
|[ugc_chat_template_fragment_v2](02-xingye-ui-atlas.html#ugc_chat_template_fragment_v2)|ConstraintLayout  → guideline、ImageView、WeaverTextView、importBtn、FixedContentNestedScrollView、bottomBgView|— / —|4|
|[ugc_common_create_view](02-xingye-ui-atlas.html#ugc_common_create_view)|ConstraintLayout |— / —|0|
|[ugc_common_editview_with_title](02-xingye-ui-atlas.html#ugc_common_editview_with_title)|LinearLayout  → title、subscribe、edit_content|— / —|0|
|[ugc_content_text_input_view](02-xingye-ui-atlas.html#ugc_content_text_input_view)|ConstraintLayout  → titleTv、subAlterTag、tag、small_title、inputTv、shimmer_view|subAlterTag、tag、small_title / —|9|
|[ugc_create_card_plot_fragment](02-xingye-ui-atlas.html#ugc_create_card_plot_fragment)|LinearLayout  → toolbar、storyNsView、createBtnContainer、editCiteSection|npc_selection、editCiteSection / —|6|
|[ugc_create_figure_fragment_v4](02-xingye-ui-atlas.html#ugc_create_figure_fragment_v4)|FrameLayout  → nestedScrollView、bottomBtnContainer|tipsLyt / —|3|
|[ugc_create_figure_lora_section](02-xingye-ui-atlas.html#ugc_create_figure_lora_section)|WeaverTextView |loraModeSection / —|0|
|[ugc_create_figure_paint_style_section_v2](02-xingye-ui-atlas.html#ugc_create_figure_paint_style_section_v2)|ConstraintLayout  → paintStyleTitleTv、style_all_entrance、paintStyleDescriptionTv、category_list、loadingStyle、paintStyleRv|— / —|0|
|[ugc_create_figure_prompt_section](02-xingye-ui-atlas.html#ugc_create_figure_prompt_section)|ConstraintLayout  → promptTitleTv、descriptionTv、shimmerDescriptionInput、aiWriterTv|— / —|0|
|[ugc_create_figure_reference_section](02-xingye-ui-atlas.html#ugc_create_figure_reference_section)|ConstraintLayout  → figureTitleTv、face_select_new、style_select_new、uploadBgView、addImageEntry、referenceImageContainer|addFigureHintTv / —|0|
|[ugc_create_item_figure_preview](02-xingye-ui-atlas.html#ugc_create_item_figure_preview)|FrameLayout  → sensitive_lyt、figure、ai_mark|sensitive_lyt / —|4|
|[ugc_create_item_image_indicator](02-xingye-ui-atlas.html#ugc_create_item_image_indicator)|ImageView |— / —|0|
|[ugc_create_paint_style_item_layout](02-xingye-ui-atlas.html#ugc_create_paint_style_item_layout)|ConstraintLayout  → paintStyleIv、tag、paintStyleBorder、paintStyleCheckedIv、selectedGroup、paintStyleNameTv|selectedGroup / —|6|
|[ugc_create_video_background_fragment](02-xingye-ui-atlas.html#ugc_create_video_background_fragment)|LinearLayout  → toolbar、scrollView|templatePlaceholder、bottom / —|6|
|[ugc_create_view_figure_preview](02-xingye-ui-atlas.html#ugc_create_view_figure_preview)|ConstraintLayout  → View、View、ugcAvatarPreviewBackIv|— / —|2|
|[ugc_create_view_figure_preview_state](02-xingye-ui-atlas.html#ugc_create_view_figure_preview_state)|ConstraintLayout  → loading_player、loading_progress、error_icon、error_info、error_retry、loading_group|— / —|8|
|[ugc_create_view_image_create](02-xingye-ui-atlas.html#ugc_create_view_image_create)|CollapsingToolbarLayout  → container、fl_title、FrameLayout|— / —|3|
|[ugc_create_view_image_generate](02-xingye-ui-atlas.html#ugc_create_view_image_generate)|merge  → preview_container、indicator_container、style_name、indicator_highlight、selection、regenerate_container|createMarkGroup、baseImageFaceSection、img_alert_tag、avatar_modify / —|23|
|[ugc_create_view_image_select](02-xingye-ui-atlas.html#ugc_create_view_image_select)|ConstraintLayout  → gradient、View、ic_add、desc、large、small|small / —|5|
|[ugc_create_view_profile](02-xingye-ui-atlas.html#ugc_create_view_profile)|merge  → personality_info_title、npc_voice_section_title、npc_voice、npc_personality_lyt_title、npc_personality_lyt、npc_profile_title|personality_info_title、npc_voice_badge、npc_personality_lyt_title、npc_personality_lyt、gender_show_container、npc_name_not_available_zone、gender_editor_container、expand_more|73|
|[ugc_creation_center_dialog](02-xingye-ui-atlas.html#ugc_creation_center_dialog)|FrameLayout  → CoordinatorLayout|other_arrow、indicator / —|0|
|[ugc_creation_center_entrance_figure](02-xingye-ui-atlas.html#ugc_creation_center_entrance_figure)|FrameLayout  → content_container、placeholder|— / —|14|
|[ugc_creation_center_entrance_voice](02-xingye-ui-atlas.html#ugc_creation_center_entrance_voice)|FrameLayout  → content_container、placeholder、createVoiceTipTv|createVoiceTipTv / —|13|
|[ugc_creation_center_fragment](02-xingye-ui-atlas.html#ugc_creation_center_fragment)|FrameLayout  → CoordinatorLayout|indicator、guide_video_create_btn_container / pick_tag|6|
|[ugc_creation_center_fragment_v2](02-xingye-ui-atlas.html#ugc_creation_center_fragment_v2)|ConstraintLayout  → bottomSheet、tabLayout|title、ugcDraft / —|13|
|[ugc_creation_create_other_dialog](02-xingye-ui-atlas.html#ugc_creation_create_other_dialog)|FrameLayout  → CoordinatorLayout|— / —|5|
|[ugc_creation_create_other_dialog_fallback](02-xingye-ui-atlas.html#ugc_creation_create_other_dialog_fallback)|FrameLayout  → CoordinatorLayout|— / —|0|
|[ugc_creation_entrance_item](02-xingye-ui-atlas.html#ugc_creation_entrance_item)|ConstraintLayout  → icon、title、badge、avatars、desc、arrow|badge、avatars、arrow / —|3|
|[ugc_creation_npc_my_created_fragment](02-xingye-ui-atlas.html#ugc_creation_npc_my_created_fragment)|ConstraintLayout  → desc、status_view|— / —|0|
|[ugc_creation_npc_select_activity](02-xingye-ui-atlas.html#ugc_creation_npc_select_activity)|ConstraintLayout  → status_bar_bias、close、title、confirm、container|— / —|3|
|[ugc_creation_tab_fragment](02-xingye-ui-atlas.html#ugc_creation_tab_fragment)|NestedScrollView  → ConstraintLayout|indicator、npcAgentCreateBtn / —|11|
|[ugc_draft_box_fragment](02-xingye-ui-atlas.html#ugc_draft_box_fragment)|ConstraintLayout  → close_btn、title、draft_count_desc、recyclerView|— / —|5|
|[ugc_draft_intro_viewholder](02-xingye-ui-atlas.html#ugc_draft_intro_viewholder)|FrameLayout  → draftIntro|— / —|0|
|[ugc_draft_viewholder](02-xingye-ui-atlas.html#ugc_draft_viewholder)|RoundedConstraintLayout  → draftImage、ai_mark、userNickName、editTime、draftIntro、deleteBtn|— / —|1|
|[ugc_edit_avatar_fragment](02-xingye-ui-atlas.html#ugc_edit_avatar_fragment)|ConstraintLayout  → title、ugcEditTitleLyt、ugcEditContainer、ugcEditBottomBarLyt|— / —|4|
|[ugc_edit_bottom_dialog_layout](02-xingye-ui-atlas.html#ugc_edit_bottom_dialog_layout)|ConstraintLayout  → edit_title、edit_close、edit_image、View、edit_plot|— / editPlotAlertTag|2|
|[ugc_edit_npc_dialog](02-xingye-ui-atlas.html#ugc_edit_npc_dialog)|ConstraintLayout  → commonConfirmTitleTv、commonConfirmSubTitleTv、commonConfirmDiv、confirmBtn|— / —|0|
|[ugc_example_dialogue_item](02-xingye-ui-atlas.html#ugc_example_dialogue_item)|ConstraintLayout  → WeaverTextView|— / —|0|
|[ugc_example_dialogue_item_with_voice](02-xingye-ui-atlas.html#ugc_example_dialogue_item_with_voice)|ConstraintLayout  → WeaverTextView、voice_play_icon、voiceBarCorner|— / —|0|
|[ugc_figure_avatar_style_dialog](02-xingye-ui-atlas.html#ugc_figure_avatar_style_dialog)|FrameLayout  → CoordinatorLayout、bottom_container|— / —|6|
|[ugc_figure_avatar_style_item](02-xingye-ui-atlas.html#ugc_figure_avatar_style_item)|ConstraintLayout  → image、select_group、border、icon、tag、style_name|— / —|6|
|[ugc_figure_confirm_fragment_v4](02-xingye-ui-atlas.html#ugc_figure_confirm_fragment_v4)|ConstraintLayout  → NestedScrollView、bottom_actions、only_regenerate_btn|figureReportIv、figureAiMarkTv、avatar_invalid_icon、only_regenerate_btn / —|17|
|[ugc_figure_container_fragment](02-xingye-ui-atlas.html#ugc_figure_container_fragment)|ConstraintLayout  → guideline、closeIv、containerTitleTv、guideIv、ugcFragmentContainer|guideIv / —|2|
|[ugc_figure_mode_select_dialog_fragment_v2](02-xingye-ui-atlas.html#ugc_figure_mode_select_dialog_fragment_v2)|CoordinatorLayout  → bottomSheet|— / —|1|
|[ugc_figure_preview_dialog](02-xingye-ui-atlas.html#ugc_figure_preview_dialog)|CoordinatorLayout  → container|— / —|5|
|[ugc_figure_preview_indicator_state_vh](02-xingye-ui-atlas.html#ugc_figure_preview_indicator_state_vh)|ConstraintLayout  → bg、process、priceTagTv、loading、error|priceTagTv / —|10|
|[ugc_figure_preview_item](02-xingye-ui-atlas.html#ugc_figure_preview_item)|ConstraintLayout  → loadingIv、loadingTv、image、watermarkTv、style_name、ai_generate_mark_top_tv|— / —|3|
|[ugc_figure_preview_item_vh](02-xingye-ui-atlas.html#ugc_figure_preview_item_vh)|FrameLayout  → sensitive_lyt、figure、feedback、ai_mark|sensitive_lyt / —|8|
|[ugc_figure_preview_loading_item](02-xingye-ui-atlas.html#ugc_figure_preview_loading_item)|ConstraintLayout  → View、loadingIv、loadingTv|— / —|0|
|[ugc_figure_preview_loading_page_item](02-xingye-ui-atlas.html#ugc_figure_preview_loading_page_item)|ConstraintLayout  → recyclerView、errorLyt|— / —|5|
|[ugc_figure_preview_page_item](02-xingye-ui-atlas.html#ugc_figure_preview_page_item)|RecyclerView |— / —|0|
|[ugc_figure_preview_realistic_placeholder_item](02-xingye-ui-atlas.html#ugc_figure_preview_realistic_placeholder_item)|ConstraintLayout  → placeholderImage|— / —|0|
|[ugc_figure_preview_state_vh](02-xingye-ui-atlas.html#ugc_figure_preview_state_vh)|ConstraintLayout  → loading_player、loading_progress、error_icon、error_info、error_retry、loading_group|— / —|8|
|[ugc_figure_realistic_page_placeholder_item](02-xingye-ui-atlas.html#ugc_figure_realistic_page_placeholder_item)|RecyclerView |— / —|0|
|[ugc_fragment](02-xingye-ui-atlas.html#ugc_fragment)|ConstraintLayout  → ugcBackIv、WeaverTextView、View、nameTv、nameEdt、descTv|— / —|2|
|[ugc_fragment_preview_share_image_item](02-xingye-ui-atlas.html#ugc_fragment_preview_share_image_item)|ConstraintLayout  → iv_avatar、iv_check_box、ai_mark_tv|— / —|1|
|[ugc_fragment_share_preview_container](02-xingye-ui-atlas.html#ugc_fragment_share_preview_container)|ConstraintLayout  → status_bar_bias、ImageView、containerTitleTv、RelativeLayout、shareActions|iv_material_single_avatar、ai_mark_avatar_tv、multi_image_preview_recyclerview / —|9|
|[ugc_gender_select_view](02-xingye-ui-atlas.html#ugc_gender_select_view)|LinearLayout  → male、female、other|— / —|3|
|[ugc_generated_sound_selected_dialog_fragment](02-xingye-ui-atlas.html#ugc_generated_sound_selected_dialog_fragment)|ConstraintLayout  → commonDialogDim、commonDialogContentLyt|first_voice_container、second_voice_container、third_voice_container / —|15|
|[ugc_group_add_member_list_empty](02-xingye-ui-atlas.html#ugc_group_add_member_list_empty)|ConstraintLayout  → emptyLyt|— / —|0|
|[ugc_group_add_member_list_loading_layout](02-xingye-ui-atlas.html#ugc_group_add_member_list_loading_layout)|LinearLayout  → commonLoadingIv、commonLoadingTv|— / —|0|
|[ugc_group_chat_add_member_item](02-xingye-ui-atlas.html#ugc_group_chat_add_member_item)|ConstraintLayout  → avatar、npc_name、invisible_tag、checkIv|— / —|4|
|[ugc_group_chat_add_members_dialog](02-xingye-ui-atlas.html#ugc_group_chat_add_members_dialog)|ConstraintLayout  → title、close_button、sub_desc、tabLayout、viewPager、bottom_bar|— / —|1|
|[ugc_group_chat_add_members_list_fragment](02-xingye-ui-atlas.html#ugc_group_chat_add_members_list_fragment)|FrameLayout  → smartRefreshLyt、loadingLyt|— / —|0|
|[ugc_group_chat_add_privacy_choose_item](02-xingye-ui-atlas.html#ugc_group_chat_add_privacy_choose_item)|ConstraintLayout  → title、publicBtn、privateBtn、invalidView|— / —|6|
|[ugc_group_chat_add_prologue_tip_item](02-xingye-ui-atlas.html#ugc_group_chat_add_prologue_tip_item)|FrameLayout  → ImageView、WeaverTextView|— / —|0|
|[ugc_group_chat_add_relationship_btn_item](02-xingye-ui-atlas.html#ugc_group_chat_add_relationship_btn_item)|FrameLayout  → add_relation_btn|— / —|0|
|[ugc_group_chat_alert_item](02-xingye-ui-atlas.html#ugc_group_chat_alert_item)|FrameLayout  → relationAlertTv|— / —|0|
|[ugc_group_chat_bottom_dialog](02-xingye-ui-atlas.html#ugc_group_chat_bottom_dialog)|ConstraintLayout  → content_layout、select_layout|— / —|1|
|[ugc_group_chat_create_page](02-xingye-ui-atlas.html#ugc_group_chat_create_page)|ConstraintLayout  → close_btn、title_tv、beta_icon、status_view、bottom_bar|— / —|1|
|[ugc_group_chat_member_item](02-xingye-ui-atlas.html#ugc_group_chat_member_item)|ConstraintLayout  → member、invalidView|— / —|2|
|[ugc_group_chat_prologue_add_item](02-xingye-ui-atlas.html#ugc_group_chat_prologue_add_item)|ConstraintLayout  → avatar、name、drag、content|— / —|6|
|[ugc_group_chat_prologue_item](02-xingye-ui-atlas.html#ugc_group_chat_prologue_item)|ConstraintLayout  → empty_view、prologue、invalidView|— / —|6|
|[ugc_group_chat_relationship_item](02-xingye-ui-atlas.html#ugc_group_chat_relationship_item)|ConstraintLayout  → empty_view、relationship、invalidView、relationAlertTv|relationAlertTv / —|7|
|[ugc_group_chat_tag_item_binder](02-xingye-ui-atlas.html#ugc_group_chat_tag_item_binder)|ConstraintLayout  → tagAlertTv、add_tag_container、tagLayout|tagAlertTv、tagLayout / —|4|
|[ugc_group_chat_title_item](02-xingye-ui-atlas.html#ugc_group_chat_title_item)|LinearLayout  → title、subscribe、edit_content|— / —|5|
|[ugc_inspiration_header_item](02-xingye-ui-atlas.html#ugc_inspiration_header_item)|ConstraintLayout  → templateEntrance、inspirationTitle|— / —|2|
|[ugc_inspiration_tab_fragment](02-xingye-ui-atlas.html#ugc_inspiration_tab_fragment)|ConstraintLayout  → recyclerView、loadingView、network_view|loadingView、network_view / —|9|
|[ugc_lora_add_image_item](02-xingye-ui-atlas.html#ugc_lora_add_image_item)|ConstraintLayout  → View、ImageView|— / —|0|
|[ugc_lora_create_fragment_v2](02-xingye-ui-atlas.html#ugc_lora_create_fragment_v2)|ConstraintLayout  → titleTv、normalModeTv、tipsTv、WeaverTextView、ImageView、uploadImageRV|— / —|0|
|[ugc_lora_create_loading_fragment](02-xingye-ui-atlas.html#ugc_lora_create_loading_fragment)|ConstraintLayout  → voicePlayingLottieBtn、progressTv、tipsTv、divider、WeaverTextView|— / —|0|
|[ugc_lora_create_prompt_fragment](02-xingye-ui-atlas.html#ugc_lora_create_prompt_fragment)|ConstraintLayout  → guideline、ImageView、containerTitleTv、titleTv、promptInput、modeTv|— / —|2|
|[ugc_lora_empty_item](02-xingye-ui-atlas.html#ugc_lora_empty_item)|ConstraintLayout  → loraModeIv、loraModeTips1、loraModeTips3|— / —|0|
|[ugc_lora_example_item](02-xingye-ui-atlas.html#ugc_lora_example_item)|RoundedImageView |— / —|0|
|[ugc_lora_figure_add_item](02-xingye-ui-atlas.html#ugc_lora_figure_add_item)|ConstraintLayout  → View、icon、WeaverTextView|— / —|0|
|[ugc_lora_figure_item](02-xingye-ui-atlas.html#ugc_lora_figure_item)|RoundedConstraintLayout  → uploadImageIv、officialTagTv、privateTagTv、View、WeaverTextView|— / —|0|
|[ugc_lora_generate_fragment_v2](02-xingye-ui-atlas.html#ugc_lora_generate_fragment_v2)|ConstraintLayout  → NestedScrollView、btnSection|— / —|2|
|[ugc_lora_guide_dialog_fragment](02-xingye-ui-atlas.html#ugc_lora_guide_dialog_fragment)|ConstraintLayout  → LinearLayout、loraGuideContentPanel|— / —|0|
|[ugc_lora_image_item](02-xingye-ui-atlas.html#ugc_lora_image_item)|ConstraintLayout  → uploadImageIv、deleteIv|— / —|0|
|[ugc_lora_learning_fragment_v2](02-xingye-ui-atlas.html#ugc_lora_learning_fragment_v2)|ConstraintLayout  → titleTv、normalModeTv、loraLearningIv、loraLearningTitleTv、loraLearningTipsTv、confirmBtn|— / —|0|
|[ugc_lora_payment_dialog](02-xingye-ui-atlas.html#ugc_lora_payment_dialog)|ConstraintLayout  → close、base_avatar_iv、blur、price、coin_iv、create_tv|description / —|0|
|[ugc_material_image_share](02-xingye-ui-atlas.html#ugc_material_image_share)|ConstraintLayout  → iv_material_single_avatar、multi_pic_view_pager|— / —|0|
|[ugc_material_image_share_item](02-xingye-ui-atlas.html#ugc_material_image_share_item)|ConstraintLayout  → image_bg、select_btn|— / —|0|
|[ugc_material_post_result_layout](02-xingye-ui-atlas.html#ugc_material_post_result_layout)|ConstraintLayout  → iv、tvTitle、tvRight、arrow|— / —|0|
|[ugc_material_share_back_fragment](02-xingye-ui-atlas.html#ugc_material_share_back_fragment)|ConstraintLayout  → avatar、user_name、tv_share_back_prompt、container、btn_back、btn_confirm|— / —|0|
|[ugc_material_share_figure](02-xingye-ui-atlas.html#ugc_material_share_figure)|ImageView |— / —|0|
|[ugc_material_share_voice](02-xingye-ui-atlas.html#ugc_material_share_voice)|ConstraintLayout  → ImageView、decoration_start、voice_name、decoration_end、sound_play_view、click_to_play|— / —|0|
|[ugc_material_voice_share](02-xingye-ui-atlas.html#ugc_material_voice_share)|ConstraintLayout  → tv_voice_name、ImageView、RelativeLayout|— / —|0|
|[ugc_moment_bottom_view](02-xingye-ui-atlas.html#ugc_moment_bottom_view)|ConstraintLayout  → v_bottom_bg、tv_bottom_title、tv_manager_btn、common_status_view、tv_bottom_menu|— / tv_bottom_menu|6|
|[ugc_moment_card_item](02-xingye-ui-atlas.html#ugc_moment_card_item)|ConstraintLayout  → outline、ImageView、expandBtn|— / —|1|
|[ugc_moment_create_item](02-xingye-ui-atlas.html#ugc_moment_create_item)|ConstraintLayout  → ivIcon、tvTitle|— / —|0|
|[ugc_moment_loadmore_item_layout](02-xingye-ui-atlas.html#ugc_moment_loadmore_item_layout)|ConstraintLayout |— / —|0|
|[ugc_moment_preview_item](02-xingye-ui-atlas.html#ugc_moment_preview_item)|ConstraintLayout  → v_attach_stroke、iv_scene_icon、v_attach_mask、player、ai_mark、iv_play|v_attach_mask、ai_mark、tv_new / —|22|
|[ugc_moment_scenes_view](02-xingye-ui-atlas.html#ugc_moment_scenes_view)|merge  → vp_scenes|— / —|0|
|[ugc_moment_video_item_layout](02-xingye-ui-atlas.html#ugc_moment_video_item_layout)|ConstraintLayout  → iv_moment_cover、v_preview_mask、v_status_mask、ai_mark_tv、iv_expand_btn、tv_attached_view|v_preview_mask、v_status_mask、ai_mark_tv、iv_error、iv_select / —|83|
|[ugc_native_moment_confirm_create_button](02-xingye-ui-atlas.html#ugc_native_moment_confirm_create_button)|ConstraintLayout  → confirmBtn、remainTimesTv|remainTimesTv / —|3|
|[ugc_native_moment_create_introduction_dialog_fragment](02-xingye-ui-atlas.html#ugc_native_moment_create_introduction_dialog_fragment)|ConstraintLayout  → commonDialogDim、ConstraintLayout|— / —|0|
|[ugc_native_moment_fragment](02-xingye-ui-atlas.html#ugc_native_moment_fragment)|FrameLayout  → View、View、ConstraintLayout、guide_layout|guide_layout / —|3|
|[ugc_native_moment_image_create_fragment](02-xingye-ui-atlas.html#ugc_native_moment_image_create_fragment)|ConstraintLayout  → topBar、NestedScrollView、buttonSection|npcDescEt / —|12|
|[ugc_native_moment_image_create_preview_dialog_fragment](02-xingye-ui-atlas.html#ugc_native_moment_image_create_preview_dialog_fragment)|ConstraintLayout  → title、reportIv、secureHintTv、figurePageVp、indicator、actionContainer|reportIv、model_btn、model_name、model_expand / —|16|
|[ugc_native_moment_image_create_preview_fragment](02-xingye-ui-atlas.html#ugc_native_moment_image_create_preview_fragment)|ConstraintLayout  → preview_pager、indicator、close_btn|— / —|0|
|[ugc_native_moment_scene_introduction_dialog_fragment](02-xingye-ui-atlas.html#ugc_native_moment_scene_introduction_dialog_fragment)|ConstraintLayout  → commonDialogDim、ConstraintLayout|useCardBtn / —|3|
|[ugc_new_voice_synthesis_fragment](02-xingye-ui-atlas.html#ugc_new_voice_synthesis_fragment)|ConstraintLayout  → btn_confirm、CoordinatorLayout|— / —|6|
|[ugc_npc_template_item_layout](02-xingye-ui-atlas.html#ugc_npc_template_item_layout)|ConstraintLayout  → CardView、templateGradient、templateOldTagCount、templateDesc、templateUseCount|templateGradient、templateTagIcon、templateUseCount / —|3|
|[ugc_npc_video_history_card](02-xingye-ui-atlas.html#ugc_npc_video_history_card)|ConstraintLayout  → cover、status_mask、usage、expand、status_icon、status_text|status_mask / —|9|
|[ugc_pick_consort_activity](02-xingye-ui-atlas.html#ugc_pick_consort_activity)|ConstraintLayout  → title_container、vp2、bottom_container|— / —|2|
|[ugc_pick_consort_binder_vh](02-xingye-ui-atlas.html#ugc_pick_consort_binder_vh)|NestedScrollView  → main_container|— / —|0|
|[ugc_pick_consort_confirm_dialog](02-xingye-ui-atlas.html#ugc_pick_consort_confirm_dialog)|FrameLayout  → popup|— / —|0|
|[ugc_pick_consort_panel](02-xingye-ui-atlas.html#ugc_pick_consort_panel)|FrameLayout  → main_container|— / —|7|
|[ugc_pick_consort_panel_tag](02-xingye-ui-atlas.html#ugc_pick_consort_panel_tag)|WeaverTextView |— / —|7|
|[ugc_pick_consort_state_binder_vh](02-xingye-ui-atlas.html#ugc_pick_consort_state_binder_vh)|ConstraintLayout  → retry_view_guideline、loading_view_guideline、no_more_view_guideline、loading_view、retry_view、no_more_view|— / —|3|
|[ugc_plot_img_create_fragment](02-xingye-ui-atlas.html#ugc_plot_img_create_fragment)|ConstraintLayout  → NestedScrollView、buttonSection、plotButtonSection|refer_npc_desc_group、plotButtonSection / —|21|
|[ugc_plot_preview_fragment](02-xingye-ui-atlas.html#ugc_plot_preview_fragment)|ConstraintLayout  → image_not_passed、ScrollView、bottomContainer|— / —|11|
|[ugc_plot_select_npc_dialog](02-xingye-ui-atlas.html#ugc_plot_select_npc_dialog)|ConstraintLayout  → title、close_button、sub_desc、tabLayout、viewPager、bottom_bar|— / —|0|
|[ugc_plot_select_npc_list_fragment](02-xingye-ui-atlas.html#ugc_plot_select_npc_list_fragment)|FrameLayout  → smartRefreshLyt、loadingLyt|— / —|0|
|[ugc_realistic_auth_add_image_item](02-xingye-ui-atlas.html#ugc_realistic_auth_add_image_item)|FrameLayout  → ImageView|— / —|0|
|[ugc_realistic_auth_image_item](02-xingye-ui-atlas.html#ugc_realistic_auth_image_item)|ConstraintLayout  → uploadImageIv、deleteIv|— / —|0|
|[ugc_recommend_tag_item](02-xingye-ui-atlas.html#ugc_recommend_tag_item)|ConstraintLayout  → npcTagView|— / —|0|
|[ugc_recommend_tag_list](02-xingye-ui-atlas.html#ugc_recommend_tag_list)|ConstraintLayout  → nestedScrollView|shimmerLoadingView / —|0|
|[ugc_recording_dialog_fragment](02-xingye-ui-atlas.html#ugc_recording_dialog_fragment)|ConstraintLayout  → commonDialogDim、commonDialogContentLyt|— / —|50|
|[ugc_recording_progress_layout](02-xingye-ui-atlas.html#ugc_recording_progress_layout)|merge  → recordProgress、minDurationTv、maxDurationTv、deleteBtn|— / —|0|
|[ugc_refer_view_layout](02-xingye-ui-atlas.html#ugc_refer_view_layout)|ConstraintLayout  → tv_refer、refer_user_name、refer_npc_name|— / —|0|
|[ugc_search_tag_list](02-xingye-ui-atlas.html#ugc_search_tag_list)|CommonStatusView  → smartRefreshLyt|— / —|0|
|[ugc_select_npc_card_dialog](02-xingye-ui-atlas.html#ugc_select_npc_card_dialog)|CoordinatorLayout  → bottomSheet|model_btn、model_name、model_expand / —|14|
|[ugc_select_npc_card_list](02-xingye-ui-atlas.html#ugc_select_npc_card_list)|MaxHeightFrameLayout  → smartRefreshLyt|— / —|0|
|[ugc_series_create_card_item](02-xingye-ui-atlas.html#ugc_series_create_card_item)|ConstraintLayout  → delete_btn、real_delete_btn、card_img、card_border、card_tag、card_tag_invalid|card_verify_error / —|16|
|[ugc_series_create_page](02-xingye-ui-atlas.html#ugc_series_create_page)|ConstraintLayout  → close_btn、title_tv、explain_btn、status_view、bottom_bar|— / —|16|
|[ugc_series_get_way_select_item](02-xingye-ui-atlas.html#ugc_series_get_way_select_item)|ConstraintLayout  → item_title、item_desc、item_icon|— / —|0|
|[ugc_series_gotcha_rule_dialog](02-xingye-ui-atlas.html#ugc_series_gotcha_rule_dialog)|ConstraintLayout  → title、close_button、NestedScrollView|— / —|0|
|[ugc_series_level_select_item](02-xingye-ui-atlas.html#ugc_series_level_select_item)|ConstraintLayout  → checked_text、level、level_desc|— / —|0|
|[ugc_series_rare_select_item](02-xingye-ui-atlas.html#ugc_series_rare_select_item)|ConstraintLayout  → checked_text、desc|— / —|2|
|[ugc_series_tier_select_item](02-xingye-ui-atlas.html#ugc_series_tier_select_item)|ConstraintLayout  → checked_text|— / —|2|
|[ugc_share_material_via_image](02-xingye-ui-atlas.html#ugc_share_material_via_image)|ConstraintLayout  → status_bar_bias、guideline、containerTitleTv、share_voice_bitmap、share_action_container|share_voice_bitmap / —|0|
|[ugc_share_preview_avatar_bitmap](02-xingye-ui-atlas.html#ugc_share_preview_avatar_bitmap)|ConstraintLayout  → ConstraintLayout、cl_person_info_layout|— / —|4|
|[ugc_share_preview_multi_images_item](02-xingye-ui-atlas.html#ugc_share_preview_multi_images_item)|ConstraintLayout  → ImageView|— / —|0|
|[ugc_share_preview_template_bitmap](02-xingye-ui-atlas.html#ugc_share_preview_template_bitmap)|ConstraintLayout  → ConstraintLayout、cl_person_info_layout|— / —|4|
|[ugc_share_preview_voice_bitmap](02-xingye-ui-atlas.html#ugc_share_preview_voice_bitmap)|ConstraintLayout  → RoundedImageView、iv_avatar、tv_nick_name、iv_quotation、tv_share_voice_prompt、voice|— / —|0|
|[ugc_share_voice_material_dialog](02-xingye-ui-atlas.html#ugc_share_voice_material_dialog)|FrameLayout  → main_container|— / —|1|
|[ugc_shimmer_card_item](02-xingye-ui-atlas.html#ugc_shimmer_card_item)|ShimmerLayout  → View|— / —|0|
|[ugc_shimmer_list_header](02-xingye-ui-atlas.html#ugc_shimmer_list_header)|ShimmerLayout  → View|— / —|0|
|[ugc_shimmer_list_item](02-xingye-ui-atlas.html#ugc_shimmer_list_item)|ConstraintLayout  → ivRightIcon、avatar_shimmer、shimmer_title、shimmer_desc、button_shimmer|— / —|0|
|[ugc_tag_imput_fragment_v2](02-xingye-ui-atlas.html#ugc_tag_imput_fragment_v2)|FrameLayout  → contentLayout|— / —|6|
|[ugc_tag_input_fragment](02-xingye-ui-atlas.html#ugc_tag_input_fragment)|FrameLayout  → contentLayout|— / —|6|
|[ugc_tag_pick_activity_lyt](02-xingye-ui-atlas.html#ugc_tag_pick_activity_lyt)|ConstraintLayout  → searchLyt、recommendLyt、search_result_fragment_container|clean_btn、search_result_fragment_container / —|5|
|[ugc_tag_pick_item](02-xingye-ui-atlas.html#ugc_tag_pick_item)|ConstraintLayout  → selectTv、tagTitle、tagTag、tagPostInfo、tagDivider、tagNpcInfo|tagTag / —|14|
|[ugc_template_center_fragment](02-xingye-ui-atlas.html#ugc_template_center_fragment)|ConstraintLayout  → img_bg、img_mask、title_container、vp2|— / —|2|
|[ugc_template_center_item](02-xingye-ui-atlas.html#ugc_template_center_item)|NestedScrollView  → main_container|play_lottie、popular_tag / loading_icon|0|
|[ugc_template_detail_layout](02-xingye-ui-atlas.html#ugc_template_detail_layout)|ConstraintLayout  → DayNightImageView、templateDetailTopMask、templateDetailBottomMask、templateDetailScrollMask、title_container、detailContainer|— / —|2|
|[ugc_template_entrance_view_inspire_layout](02-xingye-ui-atlas.html#ugc_template_entrance_view_inspire_layout)|LinearLayout  → ConstraintLayout、loadingContainer、LinearLayout|— / —|0|
|[ugc_template_entrance_view_layout](02-xingye-ui-atlas.html#ugc_template_entrance_view_layout)|LinearLayout  → ConstraintLayout、recyclerTemplate、errorContainer、loadingContainer|— / —|5|
|[ugc_template_example_dialogue](02-xingye-ui-atlas.html#ugc_template_example_dialogue)|FrameLayout  → CardView、RvContainer|— / —|0|
|[ugc_template_example_dialogue_container](02-xingye-ui-atlas.html#ugc_template_example_dialogue_container)|merge  → WeaverTextView|— / —|0|
|[ugc_template_figure_attach_view](02-xingye-ui-atlas.html#ugc_template_figure_attach_view)|ConstraintLayout  → confirmBtn、attachLayout、attachedLayout|— / —|0|
|[ugc_template_gen_float_view](02-xingye-ui-atlas.html#ugc_template_gen_float_view)|LinearLayout  → iconContainer、text、btnClose|— / —|0|
|[ugc_template_generate_fragmrnt](02-xingye-ui-atlas.html#ugc_template_generate_fragmrnt)|ConstraintLayout  → title_container、vp2、indicator、bottom_container|— / —|3|
|[ugc_template_one_word_create_dialog](02-xingye-ui-atlas.html#ugc_template_one_word_create_dialog)|ConstraintLayout  → title、closeIcon、inputContainer、bottomView、consentContainer|— / —|0|
|[ugc_template_result_item](02-xingye-ui-atlas.html#ugc_template_result_item)|ConstraintLayout  → main_scroller、WeaverTextView|— / —|0|
|[ugc_template_result_state_item](02-xingye-ui-atlas.html#ugc_template_result_state_item)|ConstraintLayout  → error_icon、error_info、error_retry、loading_player、loading_progress、btnMinimize|— / —|2|
|[ugc_template_state_item](02-xingye-ui-atlas.html#ugc_template_state_item)|ConstraintLayout  → retry_view_guideline、loading_view_guideline、loading_view、retry_view|— / —|2|
|[ugc_template_tag_item_layout](02-xingye-ui-atlas.html#ugc_template_tag_item_layout)|LinearLayout  → ivTagIcon、tvTagName|— / —|0|
|[ugc_template_tag_view](02-xingye-ui-atlas.html#ugc_template_tag_view)|LinearLayout  → left_anchor、text_tag、right_anchor|— / —|4|
|[ugc_text_generate_sound_dialog_fragment](02-xingye-ui-atlas.html#ugc_text_generate_sound_dialog_fragment)|ConstraintLayout  → commonDialogDim、commonDialogContentLyt|— / —|22|
|[ugc_text_generated_voice_item_layout](02-xingye-ui-atlas.html#ugc_text_generated_voice_item_layout)|ConstraintLayout  → tone_icon、generated_voice_name、checkBox|— / —|0|
|[ugc_topic_item](02-xingye-ui-atlas.html#ugc_topic_item)|ConstraintLayout  → ivRightIcon、ivAvatar、tvTopicTitle、tvStats、btnView|— / —|0|
|[ugc_translate_mode_edit_fragment_layout](02-xingye-ui-atlas.html#ugc_translate_mode_edit_fragment_layout)|ConstraintLayout  → backIv、titleTv、small_title_tv、bubble_show_container、NestedScrollView、goBackBtn|— / —|5|
|[ugc_translate_mode_edit_item](02-xingye-ui-atlas.html#ugc_translate_mode_edit_item)|ConstraintLayout  → titleTv、descTv、selectedIv|selectedIv / —|1|
|[ugc_translate_mode_introduction_dialog_fragment](02-xingye-ui-atlas.html#ugc_translate_mode_introduction_dialog_fragment)|ConstraintLayout  → commonDialogDim、commonDialogContainer|— / —|0|
|[ugc_translate_mode_select_type_dialog_fragment](02-xingye-ui-atlas.html#ugc_translate_mode_select_type_dialog_fragment)|ConstraintLayout  → commonDialogDim、ConstraintLayout|language_selected_tv、translation_selected_tv / —|7|
|[ugc_user_manage_npc_dialog](02-xingye-ui-atlas.html#ugc_user_manage_npc_dialog)|ConstraintLayout  → title_icon、unbindContainer、cancelBtn|— / —|0|
|[ugc_video_create_history_fragment](02-xingye-ui-atlas.html#ugc_video_create_history_fragment)|ConstraintLayout  → iv_back、tv_title、tv_manage、list_tags、view_pager|— / —|8|
|[ugc_video_create_type_dialog](02-xingye-ui-atlas.html#ugc_video_create_type_dialog)|LinearLayout  → drag_line、ConstraintLayout、highlightSection、backgroundSection、cardSection|— / —|13|
|[ugc_video_guide_layout](02-xingye-ui-atlas.html#ugc_video_guide_layout)|ConstraintLayout  → guide_video_create_btn、WeaverTextView、guide_arrow、guide_video_create_btn_text|— / —|1|
|[ugc_video_history_item_layout](02-xingye-ui-atlas.html#ugc_video_history_item_layout)|ConstraintLayout  → expand_iv、avatar_iv、LinearLayout、end_barrier、count_tv、horizontal_guideline|video_list_status_view / —|19|
|[ugc_video_history_list_fragment_layout](02-xingye-ui-atlas.html#ugc_video_history_list_fragment_layout)|ConstraintLayout  → commonStatusView、tv_bottom_menu|tv_bottom_menu / —|0|
|[ugc_video_item_layout](02-xingye-ui-atlas.html#ugc_video_item_layout)|ConstraintLayout  → iv_moment_cover、v_preview_mask、v_status_mask、iv_expand_btn、tv_attached_view、fl_center_view|v_preview_mask、v_status_mask、iv_error、iv_select / —|0|
|[ugc_video_load_more_view](02-xingye-ui-atlas.html#ugc_video_load_more_view)|ConstraintLayout |— / —|0|
|[ugc_video_model_select_dialog](02-xingye-ui-atlas.html#ugc_video_model_select_dialog)|ConstraintLayout  → container|— / —|0|
|[ugc_video_model_select_item](02-xingye-ui-atlas.html#ugc_video_model_select_item)|ConstraintLayout  → image、model_select_title、tag、model_select_sub_title、select_btn|— / —|2|
|[ugc_video_npc_tab_layout](02-xingye-ui-atlas.html#ugc_video_npc_tab_layout)|FrameLayout  → text1|— / —|0|
|[ugc_video_place_holder_layout](02-xingye-ui-atlas.html#ugc_video_place_holder_layout)|ShimmerLayout  → View|— / —|0|
|[ugc_video_template_detail_dialog](02-xingye-ui-atlas.html#ugc_video_template_detail_dialog)|FrameLayout  → ConstraintLayout|— / —|0|
|[ugc_video_template_item_layout](02-xingye-ui-atlas.html#ugc_video_template_item_layout)|FrameLayout  → selectedBg、content_container|gifIcon / —|4|
|[ugc_voice_clone_dialog_fragment](02-xingye-ui-atlas.html#ugc_voice_clone_dialog_fragment)|FrameLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[ugc_voice_clone_dialog_item](02-xingye-ui-atlas.html#ugc_voice_clone_dialog_item)|ConstraintLayout  → ugcUploadVideoTitleTv、ugcUploadVideoDescTv、ugcUploadVideoIv|— / —|3|
|[ugc_voice_generate_text_dialog](02-xingye-ui-atlas.html#ugc_voice_generate_text_dialog)|FrameLayout  → commonDialogDim、commonDialogContentLyt、loadingBgView、loading_view|loadingBgView、loading_view / —|11|
|[ugc_voice_item_compress](02-xingye-ui-atlas.html#ugc_voice_item_compress)|ConstraintLayout  → tone_icon、tone_remove、FrameLayout、tone_title、tone_percent_desc|— / —|0|
|[ugc_voice_item_custom_footer](02-xingye-ui-atlas.html#ugc_voice_item_custom_footer)|View |— / —|9|
|[ugc_voice_item_selection](02-xingye-ui-atlas.html#ugc_voice_item_selection)|ConstraintLayout  → tone_icon、tone_pop_view_entrance、tone_add、tone_title、tone_tags|— / —|9|
|[ugc_voice_item_selection_new](02-xingye-ui-atlas.html#ugc_voice_item_selection_new)|ConstraintLayout  → tone_icon、tone_add、tone_pop_view_entrance、tone_title、tone_create_time、tone_tags|— / —|6|
|[ugc_voice_material_container](02-xingye-ui-atlas.html#ugc_voice_material_container)|ConstraintLayout  → guideline、ImageView、containerTitleTv、guideIv、ugcFragmentContainer|guideIv / —|0|
|[ugc_voice_material_offical_fragment](02-xingye-ui-atlas.html#ugc_voice_material_offical_fragment)|NestedScrollView  → LinearLayout|— / —|0|
|[ugc_voice_material_personal_fragment](02-xingye-ui-atlas.html#ugc_voice_material_personal_fragment)|NestedScrollView  → LinearLayout|voice_clone_new_tip / —|2|
|[ugc_voice_synthesis_fragment](02-xingye-ui-atlas.html#ugc_voice_synthesis_fragment)|ConstraintLayout  → btn_back、btn_confirm、barrier、CoordinatorLayout|— / —|0|
|[ugc_voice_upload_dialog](02-xingye-ui-atlas.html#ugc_voice_upload_dialog)|FrameLayout  → commonDialogDim、commonDialogContentLyt|loadingBgView / —|19|
|[ugc_voice_user_custom_container_view](02-xingye-ui-atlas.html#ugc_voice_user_custom_container_view)|ConstraintLayout  → voice_clone_title、voice_clone_expand_collapse_btn、replication_list、text_generate_voice_btn、voice_clone_btn_container、WeaverTextView|— / —|0|
|[ugc_voice_view_compress](02-xingye-ui-atlas.html#ugc_voice_view_compress)|merge  → FrameLayout|compress_attends_container、compress_options_container、compress_content / compress_mask|13|
|[ugc_voice_view_mine](02-xingye-ui-atlas.html#ugc_voice_view_mine)|ConstraintLayout  → tone_mine_icon、tone_mine_text、container、tone_mine_reset、tone_mine_operation_icon|— / —|0|
|[ugc_voice_view_selections](02-xingye-ui-atlas.html#ugc_voice_view_selections)|merge  → voice_synthesis_selections_library|— / —|0|
|[ugc_voice_view_unset](02-xingye-ui-atlas.html#ugc_voice_view_unset)|ConstraintLayout  → tone_mine_icon、tone_mine_text|— / —|0|

### umeng

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[umeng_p_fi_layout](02-xingye-ui-atlas.html#umeng_p_fi_layout)|LinearLayout  → umeng_fi_close、umeng_fi_img、umeng_fi_mark|— / —|0|
|[umeng_p_interstitial_btm_layout](02-xingye-ui-atlas.html#umeng_p_interstitial_btm_layout)|RelativeLayout  → um_interstitial_btn_detail、LinearLayout|um_interstitial_iv_logo、um_interstitial_tv_title、um_interstitial_tv_content / —|0|
|[umeng_p_interstitial_layout](02-xingye-ui-atlas.html#umeng_p_interstitial_layout)|LinearLayout  → FrameLayout、um_interstitial_frame、um_interstitial_bottom|— / —|0|

### unregister

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[unregister_confirm_fragment](02-xingye-ui-atlas.html#unregister_confirm_fragment)|ConstraintLayout  → exitBtn、WeaverTextView、titleTv、subTitleTv、telephoneInputSectionBg、telephonePrefixTv|— / —|0|
|[unregister_give_up_dialog_fragment](02-xingye-ui-atlas.html#unregister_give_up_dialog_fragment)|FrameLayout  → commonDialogContainer|— / —|0|

### update

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[update_app_dialog](02-xingye-ui-atlas.html#update_app_dialog)|LinearLayout  → settingUpdateTitleTv、scrollView、settingUpdateOkLyt、settingUpdateCancelTv|settingUpdatePb / —|8|

### upush

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[upush_notification_banner_layout](02-xingye-ui-atlas.html#upush_notification_banner_layout)|FrameLayout  → upush_notification_banner|— / —|0|
|[upush_notification_shade_layout](02-xingye-ui-atlas.html#upush_notification_shade_layout)|RelativeLayout  → upush_notification_shade_iv、upush_notification_top_layout、upush_notification_large_iv、upush_notification_content_layout|— / —|0|

### user

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[user_assets_fragment](02-xingye-ui-atlas.html#user_assets_fragment)|LinearLayout  → list_tags、assetsVp|— / —|2|
|[user_assets_list_fragment](02-xingye-ui-atlas.html#user_assets_list_fragment)|CommonStatusView  → recyclerView、emptyScrollView|emptyScrollView / —|0|
|[user_blacklist_activity](02-xingye-ui-atlas.html#user_blacklist_activity)|FrameLayout |— / —|0|
|[user_blacklist_fragment](02-xingye-ui-atlas.html#user_blacklist_fragment)|ConstraintLayout  → closeIv、titleTv、recyclerView|— / —|0|
|[user_blacklist_item_layout](02-xingye-ui-atlas.html#user_blacklist_item_layout)|ConstraintLayout  → avatarIv、nameTv、blackTv|— / —|2|
|[user_creation_fragment](02-xingye-ui-atlas.html#user_creation_fragment)|ConstraintLayout  → test_title、list_tags、list_status_container|— / —|2|
|[user_custom_time_picker](02-xingye-ui-atlas.html#user_custom_time_picker)|LinearLayout  → np_datetime_month、np_datetime_day、np_datetime_year、np_datetime_hour、np_datetime_minute、np_datetime_second|— / —|1|
|[user_device_banned_layout](02-xingye-ui-atlas.html#user_device_banned_layout)|ConstraintLayout  → user_banned_imageview、user_banned_textview|— / —|0|
|[user_edit_common_title_bar](02-xingye-ui-atlas.html#user_edit_common_title_bar)|FrameLayout  → back_icon、title|— / —|0|
|[user_edit_profile_fragment](02-xingye-ui-atlas.html#user_edit_profile_fragment)|FrameLayout  → CoordinatorLayout|setting_group / —|5|
|[user_emergency_contact_edit_fragment](02-xingye-ui-atlas.html#user_emergency_contact_edit_fragment)|ConstraintLayout  → bg、phone_prefix、phone_prefix_divider、phone_editor、edit_hint|— / —|0|
|[user_fragment_h5_personal_center](02-xingye-ui-atlas.html#user_fragment_h5_personal_center)|FrameLayout  → user_h5_webView、user_h5_loadingView|— / —|1|
|[user_goods_list_card_grid_layout](02-xingye-ui-atlas.html#user_goods_list_card_grid_layout)|ConstraintLayout  → cardView、cardLiveIc、stickyIc、soldTv、LinearLayout、gemIv|— / —|0|
|[user_goods_list_fragment](02-xingye-ui-atlas.html#user_goods_list_fragment)|CommonStatusView  → recyclerView、loadingSkeletonView、emptyScrollView|emptyScrollView / —|1|
|[user_highlight_fragment](02-xingye-ui-atlas.html#user_highlight_fragment)|SmartRefreshLayout  → status_view|emptyScrollView / —|0|
|[user_highlight_item](02-xingye-ui-atlas.html#user_highlight_item)|LinearLayout  → ConstraintLayout、LinearLayout、LinearLayout|video_badge / —|2|
|[user_introduction_edit_layout](02-xingye-ui-atlas.html#user_introduction_edit_layout)|ConstraintLayout  → introEdit、limitHint|— / —|1|
|[user_invite_new_dialog_fragment](02-xingye-ui-atlas.html#user_invite_new_dialog_fragment)|LinearLayout  → ConstraintLayout、closeBtn|— / —|1|
|[user_limit_dialog_fragment](02-xingye-ui-atlas.html#user_limit_dialog_fragment)|FrameLayout  → LinearLayout|— / —|1|
|[user_market_fragment](02-xingye-ui-atlas.html#user_market_fragment)|ConstraintLayout  → tabLayout、shopVp|— / —|0|
|[user_market_tab_view](02-xingye-ui-atlas.html#user_market_tab_view)|FrameLayout  → tabTv|— / —|0|
|[user_master_detail_dialog_fragment](02-xingye-ui-atlas.html#user_master_detail_dialog_fragment)|ConstraintLayout  → background、content|loadingButton / —|9|
|[user_my_personal_activity](02-xingye-ui-atlas.html#user_my_personal_activity)|ConstraintLayout  → fragment_container|— / —|0|
|[user_note_book_center_page](02-xingye-ui-atlas.html#user_note_book_center_page)|FrameLayout  → bgIv、nestedScrollView、titleTv、backIv、createBtn|— / —|1|
|[user_notebook_create_page](02-xingye-ui-atlas.html#user_notebook_create_page)|FrameLayout  → contentLayout、unauthorizedLayout、errorLayout、closeIv、pageTitleTv|unauthorizedLayout、errorLayout / —|11|
|[user_notebook_material_entry_view](02-xingye-ui-atlas.html#user_notebook_material_entry_view)|merge  → View、coverIv、iconAddIv、coverImageIv、arrowIv、loadingView|iconAddIv / —|4|
|[user_npc_long_click_guide_view](02-xingye-ui-atlas.html#user_npc_long_click_guide_view)|ConstraintLayout  → View、textView、closeIc|— / —|0|
|[user_npc_moment_item_layout](02-xingye-ui-atlas.html#user_npc_moment_item_layout)|ConstraintLayout  → expand_iv、avatar_iv、name_tv、tag_tv、end_barrier、count_tv|moment_list_status_view / —|8|
|[user_npc_moment_item_view](02-xingye-ui-atlas.html#user_npc_moment_item_view)|ConstraintLayout  → moment_img、play_btn、moment_scene_name、shadow、view_more_tv|shadow、view_more_tv / —|4|
|[user_personal_assets_fragment](02-xingye-ui-atlas.html#user_personal_assets_fragment)|LinearLayout  → list_tags、assetsVp|— / —|4|
|[user_personal_layout](02-xingye-ui-atlas.html#user_personal_layout)|FrameLayout  → profile_bg_color、profile_bg、profile_bg_pag、profile_bg_dim、profile_bg_bottom_gradient、profile_blur_bg|profile_bg_color、profile_bg、profile_bg_pag、profile_bg_dim、profile_bg_bottom_gradient、profile_blur_bg、profile_top_mask、avatar_camera_overlay、vip_icon_layout、spend_level_ta|46|
|[user_personal_npc_item_layout](02-xingye-ui-atlas.html#user_personal_npc_item_layout)|ConstraintLayout  → avatar、name、verify_icon、topTag、chatted_tv、statistic_info|topTag / —|6|
|[user_profile_analyze_info_section](02-xingye-ui-atlas.html#user_profile_analyze_info_section)|LinearLayoutCompat  → num、title|— / —|0|
|[user_profile_banner_image_item](02-xingye-ui-atlas.html#user_profile_banner_image_item)|ConstraintLayout  → iv|— / —|0|
|[user_profile_banner_vip_item](02-xingye-ui-atlas.html#user_profile_banner_vip_item)|ConstraintLayout  → vipView|— / —|0|
|[user_profile_edit_column_item](02-xingye-ui-atlas.html#user_profile_edit_column_item)|merge  → arrow_icon、title、sub_title|— / —|1|
|[user_profile_fragment](02-xingye-ui-atlas.html#user_profile_fragment)|FrameLayout  → profile_bg_color、profile_bg、profile_bg_pag、profile_bg_dim、profile_bg_bottom_gradient、profile_blur_bg|profile_bg_color、profile_bg、profile_bg_pag、profile_bg_dim、profile_bg_bottom_gradient、profile_blur_bg、profile_top_mask、invite_btn、inviteBtnBadge、inviteBtnCount、discord_btn|87|
|[user_profile_function_cell_layout](02-xingye-ui-atlas.html#user_profile_function_cell_layout)|merge  → icon、text、badge|badge / —|1|
|[user_profile_gems_view](02-xingye-ui-atlas.html#user_profile_gems_view)|ConstraintLayout  → gem_icon、gem_title、gem_count、gem_dot、purchase_btn_bg、purchase_btn|— / —|0|
|[user_profile_list_create_btn_layout](02-xingye-ui-atlas.html#user_profile_list_create_btn_layout)|AlignHeightLinearLayout  → createNpc、createChatGroup|— / —|0|
|[user_profile_list_create_item](02-xingye-ui-atlas.html#user_profile_list_create_item)|ConstraintLayout  → background_img、create_title_tv、left_count_tv、beta_tag|beta_tag / —|0|
|[user_profile_list_draft_grid_layout](02-xingye-ui-atlas.html#user_profile_list_draft_grid_layout)|ConstraintLayout  → imageContent、mask_overlay、ai_mark、icon、text_description、bottomShadowView|— / —|3|
|[user_profile_list_group_layout](02-xingye-ui-atlas.html#user_profile_list_group_layout)|ConstraintLayout  → avatar、title、topTag、privateTag、desc、moreIv|topTag、privateTag、moreIv / —|5|
|[user_profile_list_header_banner_item](02-xingye-ui-atlas.html#user_profile_list_header_banner_item)|CardView  → bannerImage|— / —|0|
|[user_profile_list_header_layout](02-xingye-ui-atlas.html#user_profile_list_header_layout)|LinearLayoutCompat  → banner、LinearLayoutCompat、View|banner / —|0|
|[user_profile_list_npc_create_count](02-xingye-ui-atlas.html#user_profile_list_npc_create_count)|ConstraintLayout  → myTalkieTitle、draftBoxTitle|— / —|0|
|[user_profile_list_npc_grid_layout](02-xingye-ui-atlas.html#user_profile_list_npc_grid_layout)|ConstraintLayout  → npcFigureIv、topShadowView、bottomShadowView、topGuideLine、reviewTag、linkIconIv|reviewTag / —|5|
|[user_profile_list_npc_layout](02-xingye-ui-atlas.html#user_profile_list_npc_layout)|ConstraintLayout  → npc_create_count_container、avatar、avatarIv、title、topTag、reviewTag|topTag、privateTag、moreIv / —|12|
|[user_profile_list_status_layout](02-xingye-ui-atlas.html#user_profile_list_status_layout)|FrameLayout  → loadingIcon、loadingText|— / —|0|
|[user_profile_memory_item](02-xingye-ui-atlas.html#user_profile_memory_item)|ConstraintLayout  → memory_cover、title、topTag、more_action、user_avatar、npc_avatar|topTag / —|12|
|[user_profile_modify_fragment](02-xingye-ui-atlas.html#user_profile_modify_fragment)|ConstraintLayout  → title_bar、scroller|emergency_contact、gender_preference、background_card、background_thumbnail_pag / —|12|
|[user_profile_modify_item_activity](02-xingye-ui-atlas.html#user_profile_modify_item_activity)|ConstraintLayout  → title_bar、fragment_container|— / —|2|
|[user_profile_modify_name_fragment](02-xingye-ui-atlas.html#user_profile_modify_name_fragment)|ConstraintLayout  → bg、name_editor、limit_hint、edit_hint|— / —|1|
|[user_profile_operaion](02-xingye-ui-atlas.html#user_profile_operaion)|ConstraintLayout  → operation_icon、operation_title、operation_badge、extraContainer|operation_badge / —|87|
|[user_profile_page_banner](02-xingye-ui-atlas.html#user_profile_page_banner)|ConstraintLayout  → vp_event、indicator|— / —|6|
|[user_profile_plot_card_item](02-xingye-ui-atlas.html#user_profile_plot_card_item)|ConstraintLayout  → ImageView、card_cover、ConstraintLayout、prohibit_ic、plot_tag_view_stub|from_story、fromNovel / —|5|
|[user_profile_top_icon_item_layout](02-xingye-ui-atlas.html#user_profile_top_icon_item_layout)|DayNightImageView |— / —|0|
|[user_school_edit_fragment](02-xingye-ui-atlas.html#user_school_edit_fragment)|ConstraintLayout  → titleBar、editTipTv、editContainer、showTips、switchContainer|— / —|2|
|[user_school_info_item](02-xingye-ui-atlas.html#user_school_info_item)|ConstraintLayout  → schoolName|— / —|0|
|[user_school_year_dialog_fragment](02-xingye-ui-atlas.html#user_school_year_dialog_fragment)|ConstraintLayout  → commonDialogDim、commonDialogContentLyt|— / —|0|
|[user_self_setting_fragment](02-xingye-ui-atlas.html#user_self_setting_fragment)|ConstraintLayout  → scrollView|— / —|0|
|[user_shool_search_layout](02-xingye-ui-atlas.html#user_shool_search_layout)|LinearLayout  → titleBar、searchContainer、schoolList|cancelBtn / —|3|
|[user_subscribe_list_fragment](02-xingye-ui-atlas.html#user_subscribe_list_fragment)|ConstraintLayout  → back_icon、WeaverTextView、smartRefreshLyt|— / —|1|
|[user_subscribe_list_item_layout](02-xingye-ui-atlas.html#user_subscribe_list_item_layout)|ConstraintLayout  → avatar、name、subscriber_num_tv、subscribe_btn|— / —|7|
|[user_tag_flow_layout](02-xingye-ui-atlas.html#user_tag_flow_layout)|FlexboxLayout  → genderTagTv、schoolTagTv、appendTagTv、titleTagTv|schoolTagTv、titleTagTv / —|133|
|[user_title_count_text_view](02-xingye-ui-atlas.html#user_title_count_text_view)|WeaverTextView |— / —|0|
|[user_title_more_image_view](02-xingye-ui-atlas.html#user_title_more_image_view)|ImageView |— / —|87|
|[user_title_none_text_view](02-xingye-ui-atlas.html#user_title_none_text_view)|WeaverTextView |— / —|0|
|[user_voyage_guide_dialog_fragment](02-xingye-ui-atlas.html#user_voyage_guide_dialog_fragment)|ConstraintLayout  → contentContainer、close|videoContainer / —|4|

### verify

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[verify_telephone_fragment](02-xingye-ui-atlas.html#verify_telephone_fragment)|ConstraintLayout  → exitBtn、titleTv、subTitleTv、phoneNumberContainer、codeContainer、loginBtn|— / —|2|

### view

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[view_alipay_activity_badge](02-xingye-ui-atlas.html#view_alipay_activity_badge)|WeaverTextView |— / —|0|
|[view_alipay_promo_badge](02-xingye-ui-atlas.html#view_alipay_promo_badge)|LinearLayout  → iv_alipay_icon、tv_badge_text|— / —|0|

### vip

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[vip_ad_free_gate_dialog](02-xingye-ui-atlas.html#vip_ad_free_gate_dialog)|FrameLayout  → LinearLayout、close_btn|— / —|3|
|[vip_detail_explanation_item](02-xingye-ui-atlas.html#vip_detail_explanation_item)|ConstraintLayout  → explanation|— / —|0|
|[vip_detail_fragment_v3](02-xingye-ui-atlas.html#vip_detail_fragment_v3)|FrameLayout  → commonStatusView、vip_detail_subScribe_success_bg|not_vip_header_layout_0、sub_list、vip_header_layout_0、vip_identity_ic、alipay_badge_container、vip_detail_subScribe_success_bg / —|62|
|[vip_detail_item_claim_layout](02-xingye-ui-atlas.html#vip_detail_item_claim_layout)|FixedRatioView  → ConstraintLayout|— / —|0|
|[vip_detail_item_feature_layout](02-xingye-ui-atlas.html#vip_detail_item_feature_layout)|ConstraintLayout  → image、title、desc|— / —|0|
|[vip_detail_item_feature_title_with_deco](02-xingye-ui-atlas.html#vip_detail_item_feature_title_with_deco)|LinearLayoutCompat  → ImageView、titleTv、ImageView|— / —|0|
|[vip_detail_privilege_category_item](02-xingye-ui-atlas.html#vip_detail_privilege_category_item)|FrameLayout  → icon、name、divider、standard_bg、pro_bg|— / —|14|
|[vip_detail_privilege_detail_item](02-xingye-ui-atlas.html#vip_detail_privilege_detail_item)|ConstraintLayout  → ImageView、privilege_icon、title、desc、vip_type|— / —|0|
|[vip_detail_privilege_foot_item](02-xingye-ui-atlas.html#vip_detail_privilege_foot_item)|ConstraintLayout  → View、standard_title、pro_title|— / —|0|
|[vip_detail_privilege_item](02-xingye-ui-atlas.html#vip_detail_privilege_item)|LinearLayout  → name、new_tag、View、standard_bg、pro_bg|— / —|13|
|[vip_detail_privilege_page](02-xingye-ui-atlas.html#vip_detail_privilege_page)|ConstraintLayout  → shadow、index_container、vp2、indicator|indicator / —|2|
|[vip_detail_privilege_title_item](02-xingye-ui-atlas.html#vip_detail_privilege_title_item)|ConstraintLayout  → name、ImageView、View、standard_title、pro_title|— / —|0|
|[vip_detail_sub_item](02-xingye-ui-atlas.html#vip_detail_sub_item)|LinearLayout  → content_container、promo_container|top_tip、promo_container / —|19|
|[vip_detail_tab_layout](02-xingye-ui-atlas.html#vip_detail_tab_layout)|ConstraintLayout  → text1、badge|badge / —|0|
|[vip_dialog_about_expired](02-xingye-ui-atlas.html#vip_dialog_about_expired)|FrameLayout  → LinearLayout、close_btn|— / —|3|
|[vip_discount_dialog](02-xingye-ui-atlas.html#vip_discount_dialog)|LinearLayout  → title、desc_tv_for_review、desc、LinearLayout、count_down_tv、subscribe|— / —|4|
|[vip_gift_pack_widget](02-xingye-ui-atlas.html#vip_gift_pack_widget)|LinearLayout  → FrameLayout、gift_pack_widget_indicator|gift_pack_widget_root、gift_pack_widget_indicator / —|0|
|[vip_home_claim_notify_view](02-xingye-ui-atlas.html#vip_home_claim_notify_view)|merge  → diamondImage、title、desc|— / —|2|
|[vip_home_claimbtn_notify_view](02-xingye-ui-atlas.html#vip_home_claimbtn_notify_view)|merge  → diamondImage、title、desc、claimButton|— / —|1|
|[vip_introduction_header_binder](02-xingye-ui-atlas.html#vip_introduction_header_binder)|FrameLayout  → header_title|— / —|0|
|[vip_introduction_new_binder](02-xingye-ui-atlas.html#vip_introduction_new_binder)|FrameLayout  → ImageView、introduction_text|— / —|0|
|[vip_introduction_pro_binder](02-xingye-ui-atlas.html#vip_introduction_pro_binder)|FrameLayout  → icon_arrow、introduction_text、new_tag|— / —|1|
|[vip_subscribe_success](02-xingye-ui-atlas.html#vip_subscribe_success)|ConstraintLayout  → content、iconIv|— / —|0|
|[vip_subscription_item](02-xingye-ui-atlas.html#vip_subscription_item)|ConstraintLayout  → description、origin_price、countDown、selection、tag|— / —|0|
|[vip_subscription_view](02-xingye-ui-atlas.html#vip_subscription_view)|merge  → subscriptionList、subscribeBtn、expiredText、cancel_tips、subscribeGroup、termsOfService|expiredText、cancel_tips、subscribeGroup / —|0|
|[vip_view_rewards_action](02-xingye-ui-atlas.html#vip_view_rewards_action)|merge  → scaling、actionText|— / —|4|
|[vip_view_subscription_state](02-xingye-ui-atlas.html#vip_view_subscription_state)|merge  → subscription_action_container、subscription_action_deduction、subscription_title、subscription_state、subscription_benefits|subscription_action_red_dot、subscription_action_deduction / —|3|
|[vip_wallet_tab](02-xingye-ui-atlas.html#vip_wallet_tab)|FrameLayout  → text1|— / —|0|
|[vip_watch_ad_item_layout](02-xingye-ui-atlas.html#vip_watch_ad_item_layout)|ConstraintLayout  → image、title、desc|— / —|0|
|[vip_xingye_upgrade_dialog](02-xingye-ui-atlas.html#vip_xingye_upgrade_dialog)|FrameLayout  → ConstraintLayout|— / —|6|

### voyage

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[voyage_agree_link_dialog](02-xingye-ui-atlas.html#voyage_agree_link_dialog)|LinearLayout  → TextView、agreement_text、purchase_btn|— / —|1|
|[voyage_detail_payment_view](02-xingye-ui-atlas.html#voyage_detail_payment_view)|ConstraintLayout  → payment_products_container、line、payment_action_container|processing、loadingButton / —|19|
|[voyage_npc_personality_empty_item](02-xingye-ui-atlas.html#voyage_npc_personality_empty_item)|NpcInfoPersonalityListEmptyView |— / —|0|
|[voyage_npc_personality_item](02-xingye-ui-atlas.html#voyage_npc_personality_item)|ConstraintLayout  → personalityView、unlockBtn|unlockBtn / —|6|
|[voyage_npc_personality_private_entry_item](02-xingye-ui-atlas.html#voyage_npc_personality_private_entry_item)|FrameLayout  → new_badge、normal_empty、normal_add|new_badge / —|5|
|[voyage_payment_simple_view](02-xingye-ui-atlas.html#voyage_payment_simple_view)|ConstraintLayout  → payment_action_container|— / —|6|
|[voyage_switch_chat_dialog](02-xingye-ui-atlas.html#voyage_switch_chat_dialog)|ConstraintLayout  → drag_line、hintTv、View、switchHotZone、directHotZone、switchTv|— / —|0|
|[voyage_with_draw_channel_view](02-xingye-ui-atlas.html#voyage_with_draw_channel_view)|ConstraintLayout  → checked_tv、channel_iv、channel_tv、has_bind_ly、un_bind_ly|has_bind_ly、un_bind_ly / —|8|
|[voyage_with_draw_fragment](02-xingye-ui-atlas.html#voyage_with_draw_fragment)|ConstraintLayout  → status_view、container、header_lyt|tv_remove_all、btn_withdraw_default、signContainer / —|14|

### wallet

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[wallet_container_fragment](02-xingye-ui-atlas.html#wallet_container_fragment)|ConstraintLayout  → vp、back_iv、tabLayout|— / —|0|
|[wallet_fragment](02-xingye-ui-atlas.html#wallet_fragment)|ConstraintLayout  → info_iv、NestedScrollView|gift_pack_container、gift_pack_indicator、alipay_badge_container、activity_banner_iv、season_discount_subtitle、entrance_rv / —|20|

### weaver

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[weaver_alertable_edit_text_view](02-xingye-ui-atlas.html#weaver_alertable_edit_text_view)|merge  → contentContainer、alertTv|fixedScrollEditText、editText、additionalBtn、autoOptimize / —|6|

### web

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[web_fragment](02-xingye-ui-atlas.html#web_fragment)|ConstraintLayout  → statusView、errorCloseBtn、topBar|errorCloseBtn / —|2|
|[web_tencent_login_verify_fragment](02-xingye-ui-atlas.html#web_tencent_login_verify_fragment)|FrameLayout  → webView、debugHintTv|debugHintTv / —|0|

### widget

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[widget_pns_action_bar](02-xingye-ui-atlas.html#widget_pns_action_bar)|RelativeLayout  → pns_nav_return、pns_nav_title|— / —|0|
|[widget_pns_optional_viewgroup](02-xingye-ui-atlas.html#widget_pns_optional_viewgroup)|FrameLayout |— / —|0|
|[widget_pns_protocol](02-xingye-ui-atlas.html#widget_pns_protocol)|RelativeLayout  → pns_protocol_checkbox、pns_protocol_textview|— / —|0|

### xing

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[xing_ruo_chat_page_layout](02-xingye-ui-atlas.html#xing_ruo_chat_page_layout)|ChatBlockTouchConstraintLayout  → topView、scrollContainer|toNewMsgBtn / —|1|
|[xing_ruo_message_item](02-xingye-ui-atlas.html#xing_ruo_message_item)|ImpressionFrameLayout  → LinearLayout|selectView、search_view、multiImageView、emojiIv、rephraseLayout / —|39|

### 设备变体

|布局|根与首层|移除 / 占位|写入|
|---|---|---|---:|
|[layout-land/anythink_myoffer_half_screen_empty_info](02-xingye-ui-atlas.html#layout-land/anythink_myoffer_half_screen_empty_info)|RelativeLayout  → anythink_myoffer_rl_root、anythink_myoffer_include_invalid_button|anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_btn_close_shade_id、anythink_myoffer_ad_lable、anythink_myoffer_include_invalid_button / —|0|
|[layout-land/anythink_myoffer_half_screen_horizontal](02-xingye-ui-atlas.html#layout-land/anythink_myoffer_half_screen_horizontal)|RelativeLayout  → anythink_myoffer_rl_root、anythink_myoffer_include_invalid_button|anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_btn_close_shade_id、anythink_myoffer_ad_lable、anythink_myoffer_include_invalid_button / —|0|
|[layout-land/anythink_myoffer_half_screen_vertical](02-xingye-ui-atlas.html#layout-land/anythink_myoffer_half_screen_vertical)|RelativeLayout  → anythink_myoffer_rl_root、anythink_myoffer_include_invalid_button|anythink_myoffer_player_view_progress_bar_id、anythink_myoffer_ad_lable、anythink_myoffer_btn_close_shade_id、anythink_myoffer_include_invalid_button / —|0|
|[layout-land/anythink_myoffer_panel_view_bottom_banner](02-xingye-ui-atlas.html#layout-land/anythink_myoffer_panel_view_bottom_banner)|RelativeLayout  → anythink_myoffer_ll_title_desc_container、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_invalid_button|anythink_myoffer_include_invalid_button / —|0|
|[layout-land/anythink_myoffer_panel_view_bottom_banner_without_icon](02-xingye-ui-atlas.html#layout-land/anythink_myoffer_panel_view_bottom_banner_without_icon)|RelativeLayout  → LinearLayout、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_invalid_button|anythink_myoffer_include_invalid_button / —|0|
|[layout-land/anythink_myoffer_panel_view_empty_info](02-xingye-ui-atlas.html#layout-land/anythink_myoffer_panel_view_empty_info)|RelativeLayout  → anythink_myoffer_panel_cta_layout、anythink_myoffer_include_4_element|— / —|0|
|[layout-land/anythink_myoffer_panel_view_full_screen_empty_info](02-xingye-ui-atlas.html#layout-land/anythink_myoffer_panel_view_full_screen_empty_info)|RelativeLayout  → anythink_myoffer_ll_title_desc_container、anythink_myoffer_panel_cta_layout、anythink_myoffer_include_invalid_button|anythink_myoffer_include_invalid_button / —|0|
|[layout-land/anythink_privace_policy_layout](02-xingye-ui-atlas.html#layout-land/anythink_privace_policy_layout)|RelativeLayout  → anythink_policy_loading_view、anythink_policy_content_view|— / —|0|
|[layout-land/material_clock_period_toggle_land](02-xingye-ui-atlas.html#layout-land/material_clock_period_toggle_land)|MaterialButtonToggleGroup  → material_clock_period_am_button、material_clock_period_pm_button|material_clock_period_toggle / —|0|
|[layout-land/material_timepicker](02-xingye-ui-atlas.html#layout-land/material_timepicker)|merge  → guideline、material_clock_display、material_clock_period_toggle、material_clock_face|— / —|0|
|[layout-land/mtrl_picker_header_dialog](02-xingye-ui-atlas.html#layout-land/mtrl_picker_header_dialog)|merge  → mtrl_picker_header、View|— / —|0|
|[layout-land/sdm_myoffer_endcard_improve_second_endcard](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_endcard_improve_second_endcard)|RelativeLayout  → sdm_myoffer_second_ec_container|— / —|0|
|[layout-land/sdm_myoffer_feedback](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_feedback)|RelativeLayout  → sdm_myoffer_feedback_container、sdm_myoffer_feedback_iv_close|— / —|0|
|[layout-land/sdm_myoffer_full_screen](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_full_screen)|RelativeLayout  → sdm_myoffer_banner_view_id、sdm_myoffer_player_view_id、sdm_myoffer_include_guide2click_mask、sdm_myoffer_banner_view_for_anim_player_id、sdm_myoffer_player_view_progress_bar|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_header_panel_view_id、sdm_myoffer_include_invalid_button_full_screen、sdm_myoffer_tv_reward_tips_ll_id、sdm_myoffer_btn_c|0|
|[layout-land/sdm_myoffer_half_screen_empty_info](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_half_screen_empty_info)|RelativeLayout  → sdm_myoffer_rl_root、sdm_myoffer_include_invalid_button|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_shake_border_view、sdm_myoffer_include_invalid_button / —|0|
|[layout-land/sdm_myoffer_half_screen_horizontal](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_half_screen_horizontal)|RelativeLayout  → sdm_myoffer_rl_root、sdm_myoffer_include_invalid_button|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_include_invalid_button / —|0|
|[layout-land/sdm_myoffer_half_screen_vertical](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_half_screen_vertical)|RelativeLayout  → sdm_myoffer_rl_root、sdm_myoffer_include_invalid_button|sdm_myoffer_player_view_progress_bar_id、sdm_myoffer_ad_lable、sdm_myoffer_include_invalid_button / —|0|
|[layout-land/sdm_myoffer_inctask_count_down_skip](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_inctask_count_down_skip)|RelativeLayout  → sdm_myoffer_inctask_container、sdm_myoffer_inctask_close_view|sdm_myoffer_inctask_desc / —|0|
|[layout-land/sdm_myoffer_inctask_count_down_skip_double](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_inctask_count_down_skip_double)|RelativeLayout  → sdm_myoffer_inctask_container、sdm_myoffer_inctask_close_view|sdm_myoffer_inctask_desc、sdm_myoffer_inctask_double_second_reward_text / —|0|
|[layout-land/sdm_myoffer_inctask_qa](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_inctask_qa)|RelativeLayout  → sdm_myoffer_inctask_container、sdm_myoffer_inctask_close_view|sdm_myoffer_inctask_right_hint / —|0|
|[layout-land/sdm_myoffer_panel_view_bottom_banner](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_panel_view_bottom_banner)|RelativeLayout  → sdm_myoffer_ll_title_desc_container、sdm_myoffer_panel_cta_layout、sdm_myoffer_include_invalid_button|sdm_myoffer_include_invalid_button / —|0|
|[layout-land/sdm_myoffer_panel_view_bottom_banner_without_icon](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_panel_view_bottom_banner_without_icon)|RelativeLayout  → LinearLayout、sdm_myoffer_panel_cta_layout、sdm_myoffer_include_invalid_button|sdm_myoffer_include_invalid_button / —|0|
|[layout-land/sdm_myoffer_panel_view_empty_info](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_panel_view_empty_info)|RelativeLayout  → sdm_myoffer_panel_cta_layout、sdm_myoffer_include_4_element|— / —|0|
|[layout-land/sdm_myoffer_panel_view_full_screen_empty_info](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_panel_view_full_screen_empty_info)|RelativeLayout  → sdm_myoffer_ll_title_desc_container、sdm_myoffer_panel_cta_layout、sdm_myoffer_include_invalid_button|sdm_myoffer_include_invalid_button / —|0|
|[layout-land/sdm_myoffer_scale_first](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_scale_first)|RelativeLayout  → view_main、sdm_iv_left_top、sdm_iv_left_bottom、sdm_iv_right_top、sdm_iv_right_bottom|— / view_main|0|
|[layout-land/sdm_myoffer_scale_second](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_scale_second)|RelativeLayout  → view_main、sdm_iv_left、sdm_iv_right_top、sdm_iv_right_bottom|— / view_main|0|
|[layout-land/sdm_myoffer_scale_third](02-xingye-ui-atlas.html#layout-land/sdm_myoffer_scale_third)|RelativeLayout  → view_main、sdm_iv_left_01、sdm_iv_left_02、sdm_iv_left_03、sdm_iv_left_04、sdm_iv_right_01|— / view_main|0|
|[layout-ldrtl/material_textinput_timepicker](02-xingye-ui-atlas.html#layout-ldrtl/material_textinput_timepicker)|LinearLayout  → material_clock_period_toggle、material_timepicker_textinput_display|— / —|0|
|[layout-sw600dp/design_layout_snackbar](02-xingye-ui-atlas.html#layout-sw600dp/design_layout_snackbar)|view |— / —|0|
|[layout-sw600dp/mtrl_layout_snackbar](02-xingye-ui-atlas.html#layout-sw600dp/mtrl_layout_snackbar)|view |— / —|0|
|[layout-watch/abc_alert_dialog_button_bar_material](02-xingye-ui-atlas.html#layout-watch/abc_alert_dialog_button_bar_material)|ButtonBarLayout  → button3、button2、button1|— / —|0|
|[layout-watch/abc_alert_dialog_title_material](02-xingye-ui-atlas.html#layout-watch/abc_alert_dialog_title_material)|LinearLayout  → title_template、titleDividerNoCustom|titleDividerNoCustom / —|0|

## 复核定位

原始文件 [APK](apks/xingye-2.65.213.apk)，SHA-256 为 c01668d7184a1e46251af932f53f0365a5c4e87a674e71e4024de33409ca5f84。apktool 3.1.0 解资源，JADX 保留全限定名称。以下命令在本目录执行，输出路径应为空。图册可独立离线查看，无需解包。


```bash
apktool d -s apks/xingye-2.65.213.apk -o /tmp/xy-ui-review
jadx --no-res --no-imports -j 4 -d /tmp/xy-java-review apks/xingye-2.65.213.apk
```

布局位于 res/layout*，网页主表位于 assets/xingye_h5_next/assets/index-Bz0e9Rd_.js，RN 位于 assets/rn_main_xingye_android_*。代码索引中的点替换为斜杠后，加 sources/ 前缀和 .java 后缀。
