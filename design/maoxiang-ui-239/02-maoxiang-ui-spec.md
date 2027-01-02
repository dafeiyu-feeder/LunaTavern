# 猫箱界面证据

[离线图册](index.html) · [简版](02-猫箱界面.md)

## 取证范围

输入为仓库 references/parallel-odyssey-2.39.0/apks/parallel-odyssey-2.39.0.apk，SHA-256 为 f2b96b15df48d5e26a57de7f868c80dbf98bd58421c25a3ef87e34a2c1f82805。使用 Apktool 3.1.0 分别执行 apktool d -s 与 apktool d -r，读取 Manifest、res/values/public.xml、layout*、默认 values 与 drawable、33 个 DEX 的 Smali。行号指本次反汇编文本，不是 Kotlin 源文件。没有启动应用、登录或操作付费。

图册包含 6,076 份默认布局和 62 份限定布局。804 个布局名由 com.story.ai 资源字段或直接代码引用取得，加上业务前缀、自定义控件与引用补查共 1,008 份候选。候选含依赖、组件、试验和调试资源；遗漏的混淆项仍可从全包查。477 个 Activity 中 84 个属于 com.story.ai，60 个有资源或绑定命中，24 个没有。另按 Activity、Fragment、Dialog 等后缀索引 405 个类，与入口重叠，含基类。未把这些数量相加当屏数。

图册节点按父子关系排版，不模拟 Android 测量。gone 不占位，invisible 留位，ViewStub 待装载；父层、主题、代码均可覆盖初态。0dp 可能由权重或约束确定。默认资源引用可展开，夜间覆盖、运行时网络内容、Compose 绘制、远端页面、灰度实验、软键盘和手势时序不能从这份图册直接确认。

扫描 47,294 个业务类文件，对命中布局、绑定或指定类后缀的类提取 13 类界面操作，共 643 个类、3,616 处调用。按 R 字段、Binding 引用回链。控件映射采用构造字段与查找顺序，常量取相邻指令，均是检索线索，不是完整控制流证明。类引用不代表可达，未命中不代表没有状态。

## 场景判读

### 启动与隐私

启动层用 100dp 动画承接等待；隐私宿主另有独立布局，不把启动动画当作同意按钮。协议内容及出现次数需运行确认。

[home_splash_layout](index.html#home_splash_layout) · [privacy_agreement](index.html#privacy_agreement)

### 登录选择

44dp 导航下是品牌图和渠道列表，底部把协议勾选与反馈并排。备用手机入口和顶部提示默认收起；一键登录改成号码、运营商和其他渠道。

[activity_login](index.html#activity_login) · [fragment_login_center](index.html#fragment_login_center) · [fragment_login_center_button_item](index.html#fragment_login_center_button_item) · [fragment_onekey_login](index.html#fragment_onekey_login)

### 手机号与验证

先在区号旁录入号码，再切到分格验证码。验证码页标题 22sp、输入 24sp，红色提示与重发倒计时分开。56dp 登录键初始禁用，32dp 动画隐身占位；重发文字禁用灰 #8A929C，启用黑。

[fragment_phone_number](index.html#fragment_phone_number) · [login_activity_account_country_picker](index.html#login_activity_account_country_picker) · [fragment_country_picker_item](index.html#fragment_country_picker_item) · [fragment_verification_code](index.html#fragment_verification_code)

### 首次偏好

性别选项装入横向或纵向容器，确认留在末端；兴趣项单独滚动，上下遮罩提示还有内容，52dp 确认键不随列表滚走。关闭或跳过默认不显示。

[home_dialog_gender_selection](index.html#home_dialog_gender_selection) · [home_dialog_interests_selection](index.html#home_dialog_interests_selection)

### 首页卡流

卡片内部承载独立页面；反馈态保留底图，立绘默认隐藏，选择区和上划提示分开。活动入口有展开、收起两份图片和独立关闭热区。

[fragment_feed_item_card](index.html#fragment_feed_item_card) · [home_fragment_feed_item_feedback](index.html#home_fragment_feed_item_feedback) · [home_layout_activity_entrance](index.html#home_layout_activity_entrance)

### 首页提醒

通知引导把标题、说明和双操作分区，猫图可隐藏；动态入口整体与两种红点分别受控。引导层另带动画和确认，不等同于列表未读。

[home_dialog_notification_guide_layout](index.html#home_dialog_notification_guide_layout) · [home_moments_layout](index.html#home_moments_layout) · [home_moments_guide_dialog_layout](index.html#home_moments_guide_dialog_layout) · [home_new_user_publish_pop](index.html#home_new_user_publish_pop) · [home_creator_tips_bubble_layout](index.html#home_creator_tips_bubble_layout)

### 最近与互动

顶栏、页签、动态入口在翻页区之前。会话内容包裹刷新和加载状态；互动行把红点、头像、人数、两行说明与封面拆开，右侧图和用户名可缺省。

[fragment_recent](index.html#fragment_recent) · [fragment_recent_chat](index.html#fragment_recent_chat) · [activity_interactive_msg](index.html#activity_interactive_msg) · [home_list_item_interactive_msg](index.html#home_list_item_interactive_msg)

### 搜索入口

输入行有返回、放大镜、清除；分隔、搜索、取消和两个发现容器默认隐藏。结果另有宿主，V2 为页签加分页。两个发现版本不能据此判定同时出现。

[search_main_activity](index.html#search_main_activity) · [search_main_fragment](index.html#search_main_fragment) · [search_main_layout_v2](index.html#search_main_layout_v2) · [search_discover_activity](index.html#search_discover_activity) · [search_discover_fragment](index.html#search_discover_fragment) · [search_history_fragment](index.html#search_history_fragment)

### 搜索结果

父层组织结果页，子层单独刷新并承接加载状态。普通故事、创作卡与标签横幅各有模板；榜单内容和空态文案由数据决定。

[search_result_fragment](index.html#search_result_fragment) · [search_result_child_fragment](index.html#search_result_child_fragment) · [search_normal_list_story_item](index.html#search_normal_list_story_item) · [search_creation_card_item](index.html#search_creation_card_item) · [search_label_banner_widget](index.html#search_label_banner_widget) · [search_discover_item](index.html#search_discover_item)

### 角色关联作品

头部与列表分离；另有创作者受限模板，不能把不可查看当成无作品。

[bot_related_story_list_layout](index.html#bot_related_story_list_layout) · [bot_related_story_list_header](index.html#bot_related_story_list_header) · [bot_related_story_ban_creator](index.html#bot_related_story_ban_creator)

### 沉浸聊天

底图铺满，底部两段遮罩分别高 72 和 96dp；手势、会话、信息条、前景逐层叠加。IM 底图、提示、展开状态、加载层初始收起。轻量流有同名槽位，不能据此断定动效相同。

[fragment_bot_game_view](index.html#fragment_bot_game_view) · [fragment_bot_game_view_feed_light](index.html#fragment_bot_game_view_feed_light) · [fragment_background](index.html#fragment_background) · [botchat_fragment_foreground](index.html#botchat_fragment_foreground)

### 对话表现

IM 是消息列表和可隐藏遮罩；AVG 在同一框内放介绍与气泡。介绍默认隐藏。背景单独管理全屏蒙层和 AI 风险提示，不能只换气泡样式。

[bot_fragment_im_bot](index.html#bot_fragment_im_bot) · [bot_widget_chat_list](index.html#bot_widget_chat_list) · [bot_chat_avg_fragment_layout](index.html#bot_chat_avg_fragment_layout) · [layout_introduction_v2](index.html#layout_introduction_v2) · [layout_narration](index.html#layout_narration) · [layout_player_saying](index.html#layout_player_saying) · [layout_player_saying_typing](index.html#layout_player_saying_typing)

### 浅色聊天

顶部 #EBEBEB 的 44dp 工具栏含名称和 AI 标志；消息容器按权重占余高，底部 #F5F5F5 输入层上留 12dp、主区两侧 12dp。MxChatActivity 第 1249–1290 行实例化并替换 ChatMxRootFragment。

[mxchat_activity_main](index.html#mxchat_activity_main) · [mxchat_layout_custom_toolbar](index.html#mxchat_layout_custom_toolbar) · [mxchat_layout_risk_tip](index.html#mxchat_layout_risk_tip) · [chat_max_root_fragment_layout](index.html#chat_max_root_fragment_layout) · [chat_mx_chat_list_layout](index.html#chat_mx_chat_list_layout)

### 消息与思考

角色名、正文、展开、状态分模块；思考区有提示、16dp 图标、竖线和独立正文。继续图标与按需加载的重试区分开，后者再分状态图和文案。

[game_common_role_play_new_style_chat_card_widget](index.html#game_common_role_play_new_style_chat_card_widget) · [game_common_role_play_new_style_chat_card_name_area](index.html#game_common_role_play_new_style_chat_card_name_area) · [game_common_role_play_new_style_chat_card_content_area](index.html#game_common_role_play_new_style_chat_card_content_area) · [game_common_role_play_new_style_chat_card_expand_area](index.html#game_common_role_play_new_style_chat_card_expand_area) · [game_common_layout_chat_chard_deep_think_area](index.html#game_common_layout_chat_chard_deep_think_area) · [game_common_role_play_new_style_chat_card_status_area](index.html#game_common_role_play_new_style_chat_card_status_area) · [game_common_role_play_new_style_chat_card_status_retry_area](index.html#game_common_role_play_new_style_chat_card_status_retry_area)

### 输入栏

主区按需载入编辑、语音识别或动态视图；下层预留键盘和贴纸、扩展面板。编辑态的 60dp 图片槽、通话、贴纸、括号、发送等默认隐藏；语音态把输入中心换成长按提示，识别态另有波形。

[new_input_common_biz_layout_new_input](index.html#new_input_common_biz_layout_new_input) · [new_input_common_biz_layout_new_input_main](index.html#new_input_common_biz_layout_new_input_main) · [new_input_common_biz_layout_new_input_bottom](index.html#new_input_common_biz_layout_new_input_bottom) · [new_input_common_biz_layout_new_input_edit_mode](index.html#new_input_common_biz_layout_new_input_edit_mode) · [new_input_common_biz_layout_new_input_voice_mode](index.html#new_input_common_biz_layout_new_input_voice_mode) · [new_input_common_biz_layout_asr_anim](index.html#new_input_common_biz_layout_asr_anim)

### 输入替代态

剧情播放提供图标和操作文字；选项打开时用提示和头像。不可用与不可操作分别有遮罩、说明布局，不能把它们等同于发送按钮置灰。

[new_input_common_biz_layout_content_input_view_conversation_layout](index.html#new_input_common_biz_layout_content_input_view_conversation_layout) · [new_input_common_biz_layout_content_input_view_options_open_layout](index.html#new_input_common_biz_layout_content_input_view_options_open_layout) · [new_input_common_biz_layout_content_input_view_unavailable_layout](index.html#new_input_common_biz_layout_content_input_view_unavailable_layout) · [new_input_common_biz_layout_content_input_view_unusable_layout](index.html#new_input_common_biz_layout_content_input_view_unusable_layout)

### 附件与贴纸

待发图把加载进度覆盖在图上，删除另设入口。贴纸面板有整页加载和整页重试；单张贴纸还有自己的加载和重试，翻页等待另用页脚。扩展项的点状、计数提示分开。

[new_input_common_biz_image_input_container](index.html#new_input_common_biz_image_input_container) · [new_input_common_biz_layout_new_input_sticker_panel](index.html#new_input_common_biz_layout_new_input_sticker_panel) · [new_input_common_biz_layout_new_input_sticker_panel_item](index.html#new_input_common_biz_layout_new_input_sticker_panel_item) · [new_input_common_biz_layout_sticker_panel_refresh_footer](index.html#new_input_common_biz_layout_sticker_panel_refresh_footer) · [new_input_common_biz_send_panel_item](index.html#new_input_common_biz_send_panel_item) · [new_input_common_biz_send_panel_root](index.html#new_input_common_biz_send_panel_root)

### 模型与结局

模型选择项与会员入口分开；玩家图文消息、摘要、结局各用独立单元，探索其他结局有独立文本入口。资源不证明每个模型均可切换。

[game_common_chatmodel_selected_dialog_layout](index.html#game_common_chatmodel_selected_dialog_layout) · [game_common_chatmodel_selected_item_layout](index.html#game_common_chatmodel_selected_item_layout) · [game_common_chatmodel_vip_entrance_item_layout](index.html#game_common_chatmodel_vip_entrance_item_layout) · [game_common_item_player_chat](index.html#game_common_item_player_chat) · [game_common_item_image_player_chat](index.html#game_common_item_image_player_chat) · [game_common_item_summary_chat](index.html#game_common_item_summary_chat) · [game_common_item_chat_ending](index.html#game_common_item_chat_ending) · [new_input_explore_other_endings](index.html#new_input_explore_other_endings)

### 记忆详情

肖像和阴影在折叠资料栏后，下面是事件标题、编辑与事件列表。BotMemoryActivity：3129/3140 与 3171/3182 互换编辑和完成；3403/3416 整页空容器替换正文；4020–4081 仅事件为空时隐藏列表、显示空提示，编辑透明度降至 0.5。

[game_common_memory_detail_layout](index.html#game_common_memory_detail_layout) · [game_common_memory_loading_view](index.html#game_common_memory_loading_view) · [game_common_memory_event_item_title](index.html#game_common_memory_event_item_title) · [game_common_memory_event_item_data](index.html#game_common_memory_event_item_data) · [game_common_memory_edit_item_layout](index.html#game_common_memory_edit_item_layout) · [game_common_memory_profile_title_bar](index.html#game_common_memory_profile_title_bar)

### 回看与删除

历史页时间区与刷新区分开，居中加载默认收起；玩法历史另有空容器。删除页保留底图，顶部展示已选数和取消，消息区之外另设删除、水印和等待层。两套 Replay 资源按角色和故事分开。

[activity_history](index.html#activity_history) · [fragment_history_list](index.html#fragment_history_list) · [game_common_play_mode_history](index.html#game_common_play_mode_history) · [botchat_activity_delete](index.html#botchat_activity_delete) · [bot_activity_reply](index.html#bot_activity_reply) · [game_activity_reply](index.html#game_activity_reply) · [botchat_item_replay_new_npc](index.html#botchat_item_replay_new_npc)

### 角色设置

背景头像覆顶遮罩，滚动区内普通设定和特殊设定各有容器，默认都隐藏。特殊设定分空、可编辑模板；角色详情另列名称、设定、开场、简介、对话与声音。

[botchat_activity_new_bot_setting](index.html#botchat_activity_new_bot_setting) · [botchat_layout_special_setting_container](index.html#botchat_layout_special_setting_container) · [botchat_layout_special_setting_stub_empty](index.html#botchat_layout_special_setting_stub_empty) · [botchat_layout_special_setting_stub_editable](index.html#botchat_layout_special_setting_stub_editable) · [botchat_layout_bot_setting_disable](index.html#botchat_layout_bot_setting_disable) · [activity_character_setting](index.html#activity_character_setting)

### 伙伴切换

预选列表和对话分开；更换页把重建、确认固定在同一操作区，加载状态层默认隐藏。聊天里用特殊行表现更换、设置更新、通话提示，审核未通过有单独组件。

[bot_partner_activity_bot_change](index.html#bot_partner_activity_bot_change) · [bot_partner_fragment_pre_selecting_partner_list](index.html#bot_partner_fragment_pre_selecting_partner_list) · [bot_partner_fragment_chat_im](index.html#bot_partner_fragment_chat_im) · [bot_partner_item_bot_change](index.html#bot_partner_item_bot_change) · [bot_partner_bot_item_setting_update](index.html#bot_partner_bot_item_setting_update) · [bot_partner_bot_item_call_tips](index.html#bot_partner_bot_item_call_tips) · [bot_partner_widget_review_not_passed](index.html#bot_partner_widget_review_not_passed)

### 演出与选段

背景、IM 底板、手势、会话、错误与加载层独立。旁白、角色、开场、目标和结局各有带选择的模板，选段不是整页覆盖一张截图。

[chat_perform_all_root_layout](index.html#chat_perform_all_root_layout) · [chat_perform_im_root_layout](index.html#chat_perform_im_root_layout) · [chat_perform_cell_narration](index.html#chat_perform_cell_narration) · [chat_perform_cell_narration_with_selection](index.html#chat_perform_cell_narration_with_selection) · [chat_perform_cell_npc](index.html#chat_perform_cell_npc) · [chat_perform_cell_npc_with_selection](index.html#chat_perform_cell_npc_with_selection) · [chat_perform_cell_openingremarks_with_selection](index.html#chat_perform_cell_openingremarks_with_selection) · [chat_perform_cell_chaptertarget_with_selection](index.html#chat_perform_cell_chaptertarget_with_selection) · [chat_perform_cell_ending_with_selection](index.html#chat_perform_cell_ending_with_selection)

### 导出与分享

选段页把消息与选择操作拆开；对话视频版有视频视图、底图和立绘，临时播放键及进度默认隐藏。开场白版是导航加合成容器，也有单独进度。长图和媒体选择另用弹层。

[layout_choose_dialog](index.html#layout_choose_dialog) · [chat_perform_layout_share_activity](index.html#chat_perform_layout_share_activity) · [chat_perform_layout_share_fragment](index.html#chat_perform_layout_share_fragment) · [chat_share_activity_dialogue_video_sharing](index.html#chat_share_activity_dialogue_video_sharing) · [chat_share_activity_opening_remark_video_sharing](index.html#chat_share_activity_opening_remark_video_sharing) · [chat_share_long_img_share_dialog](index.html#chat_share_long_img_share_dialog) · [chat_share_media_type_choose_dialog_layout](index.html#chat_share_media_type_choose_dialog_layout)

### 短剧与分支

播放底层接手势与媒体，底部控制和时间各有容器。选集弹窗有标题、关闭和列表；文本分支与视频分支分别列选项。视频结尾切到上下渐暗的图卡，另有接续选项。

[drama_fragment_container_play](index.html#drama_fragment_container_play) · [drama_layout_root_bottom_action_area](index.html#drama_layout_root_bottom_action_area) · [drama_layout_video_time_wrapper](index.html#drama_layout_video_time_wrapper) · [drama_dialog_drama_selection](index.html#drama_dialog_drama_selection) · [drama_dialog_drama_group_select_episode_item](index.html#drama_dialog_drama_group_select_episode_item) · [drama_layout_interactive_branch](index.html#drama_layout_interactive_branch) · [drama_layout_interactive_branch_video](index.html#drama_layout_interactive_branch_video) · [drama_layout_interactive_branch_video_end](index.html#drama_layout_interactive_branch_video_end) · [drama_item_interactive_relay_option](index.html#drama_item_interactive_relay_option)

### 创作入口

入口和模板详情是承载层；创作页内部用页签与分页切换。自动创作同时预留进行中、完成、加载三块，前两块默认收起；生成页另有标题、提示、加载和确认。

[ugc_common_create_entrance_activity](index.html#ugc_common_create_entrance_activity) · [ugc_common_template_list_detail_activity](index.html#ugc_common_template_list_detail_activity) · [ugc_entry_activity](index.html#ugc_entry_activity) · [ugc_creation_activity](index.html#ugc_creation_activity) · [ugc_creation_fragment](index.html#ugc_creation_fragment) · [ugc_main_activity](index.html#ugc_main_activity) · [ugc_edit_entry_activity](index.html#ugc_edit_entry_activity) · [ugc_auto_creator_fragment](index.html#ugc_auto_creator_fragment) · [ugc_auto_creator_done](index.html#ugc_auto_creator_done) · [ugc_activity_generating_page](index.html#ugc_activity_generating_page)

### 角色表单

滚动区从形象、名称、身份到设定、开场、简介和声音。同步提醒、高级选项、私密入口和水印默认隐藏；导航和底部操作独立。导入角色走列表，预览改用可滚动角色卡。

[ugc_common_role_form_fragment](index.html#ugc_common_role_form_fragment) · [ugc_edit_more_settings_layout](index.html#ugc_edit_more_settings_layout) · [ugc_import_role_list_activity](index.html#ugc_import_role_list_activity) · [ugc_common_import_role_list_fragment](index.html#ugc_common_import_role_list_fragment) · [ugc_role_preview](index.html#ugc_role_preview) · [ugc_fragment_simple_mode_dialog](index.html#ugc_fragment_simple_mode_dialog)

### 故事编辑

表单以列表承载章节内容，菜单初始隐藏；选项弹窗有页签与分页，音乐选择区按需显示。章节、选项、分镜缩略图分别用不同的预览行。

[ugc_fragment_plot_story_form](index.html#ugc_fragment_plot_story_form) · [ugc_fragment_plot_option_dialog](index.html#ugc_fragment_plot_option_dialog) · [ugc_fragment_plot_block](index.html#ugc_fragment_plot_block) · [ugc_fragment_plot_story_preview](index.html#ugc_fragment_plot_story_preview) · [ugc_fragment_plot_story_chapter_preview](index.html#ugc_fragment_plot_story_chapter_preview) · [ugc_item_plot_story_preview_chapter_title](index.html#ugc_item_plot_story_preview_chapter_title) · [ugc_item_plot_story_preview_chapter_option](index.html#ugc_item_plot_story_preview_chapter_option) · [ugc_item_plot_story_preview_storyboard_thumbnail](index.html#ugc_item_plot_story_preview_storyboard_thumbnail) · [ugc_activity_story_config_info](index.html#ugc_activity_story_config_info)

### 分镜与生图

生成页分背景、遮罩、前景和工具栏，收藏、图片、视频和等待提示各占独立区域。分镜把未填、生成中、其他状态拆成不同模板；详情层另有百分比、成图、水印、标题和解释。

[ugc_gen_image_root_fragment](index.html#ugc_gen_image_root_fragment) · [ugc_gen_image_background_fragment](index.html#ugc_gen_image_background_fragment) · [ugc_gen_image_bottom_op_fragment](index.html#ugc_gen_image_bottom_op_fragment) · [ugc_layout_storyboard_preview_view](index.html#ugc_layout_storyboard_preview_view) · [ugc_viewstub_storyboard_edit_view_empty](index.html#ugc_viewstub_storyboard_edit_view_empty) · [ugc_viewstub_storyboard_preview_view_generating](index.html#ugc_viewstub_storyboard_preview_view_generating) · [ugc_viewstub_storyboard_preview_view_other_status](index.html#ugc_viewstub_storyboard_preview_view_other_status) · [game_common_activity_image_generate_detail](index.html#game_common_activity_image_generate_detail)

### 媒体与合照

图库、看图、缩放编辑、选择本人照片和生成结果分别有宿主；合照 Activity 自身只给出片段容器，不能从宿主判断最终照片构图。

[ugc_gallery_main_fragment](index.html#ugc_gallery_main_fragment) · [ugc_gallery_list_fragment](index.html#ugc_gallery_list_fragment) · [ugc_picture_viewer_fragment](index.html#ugc_picture_viewer_fragment) · [ugc_fragment_pinch_image](index.html#ugc_fragment_pinch_image) · [ugc_parallel_media_select_activity](index.html#ugc_parallel_media_select_activity) · [layout_collaborate_choose_self_photo](index.html#layout_collaborate_choose_self_photo) · [collaborate_photo_gen_img_activity](index.html#collaborate_photo_gen_img_activity) · [assets_manager_memory_gen_img_activity](index.html#assets_manager_memory_gen_img_activity)

### 声音与配乐

语言页是工具栏加列表；普通选声、混音、背景音乐有各自子页。调音层用两根滑条分别调音高与语速，试听区有播放图标和动画，确认键单独放置。

[ugc_voice_language_pick](index.html#ugc_voice_language_pick) · [ugc_voice_edit_activity](index.html#ugc_voice_edit_activity) · [ugc_voice_tuning_fragment](index.html#ugc_voice_tuning_fragment) · [ugc_select_voice_fragment](index.html#ugc_select_voice_fragment) · [ugc_select_mix_voice_fragment](index.html#ugc_select_mix_voice_fragment) · [ugc_activity_select_mixin_voice](index.html#ugc_activity_select_mixin_voice) · [ugc_activity_music_selector](index.html#ugc_activity_music_selector) · [ugc_select_bg_music_fragment](index.html#ugc_select_bg_music_fragment) · [ugc_select_bg_music_child_fragment](index.html#ugc_select_bg_music_child_fragment)

### 创作助手

卡片内分背景与玩法容器，导航和输入是外层兄弟节点。助手有独立 IM、底图及通话提示模板，不能假定跟普通角色页共享全部状态。

[ugc_agent_main_activity_layout](index.html#ugc_agent_main_activity_layout) · [ugc_agent_main_fragment_layout](index.html#ugc_agent_main_fragment_layout) · [ugc_agent_fragment_bot_game_view](index.html#ugc_agent_fragment_bot_game_view) · [ugc_agent_bot_fragment_im_bot](index.html#ugc_agent_bot_fragment_im_bot) · [ugc_agent_fragment_background](index.html#ugc_agent_fragment_background) · [ugc_agent_bot_item_call_tips](index.html#ugc_agent_bot_item_call_tips)

### 个人主页

导航下预留隐藏会员条，下层是可刷新的作品区。本人头部包含审核、第三方链接、获赞、关注、粉丝、创作与编辑；访客头部另有模板。作品为空和已有作品的发布入口不同。

[user_profile_root_layout](index.html#user_profile_root_layout) · [user_profile_my_user_info_header_view](index.html#user_profile_my_user_info_header_view) · [user_profile_other_user_info_header_view](index.html#user_profile_other_user_info_header_view) · [user_profile_post_story_entry_no_works_layout](index.html#user_profile_post_story_entry_no_works_layout) · [user_profile_post_story_entry_with_works_layout](index.html#user_profile_post_story_entry_with_works_layout) · [user_profile_works_item_status_layout](index.html#user_profile_works_item_status_layout)

### 编辑与合集

昵称输入的清除、错误提示与用户名的可用、校验中图标分开。合集编辑另有头部、作品、导入行；草稿列表、草稿合并行和迁移通知分别承载不同信息。

[user_profile_edit_activity](index.html#user_profile_edit_activity) · [user_profile_edit_fragment](index.html#user_profile_edit_fragment) · [user_profile_collection_edit_activity](index.html#user_profile_collection_edit_activity) · [user_profile_collection_edit_fragment](index.html#user_profile_collection_edit_fragment) · [user_profile_edit_collection_header_view](index.html#user_profile_edit_collection_header_view) · [user_profile_collection_work_import_item](index.html#user_profile_collection_work_import_item) · [user_profile_drafts_list_root_layout](index.html#user_profile_drafts_list_root_layout) · [user_profile_work_draft_union_item_layout](index.html#user_profile_work_draft_union_item_layout) · [user_profile_draft_box_migration_notify_widget](index.html#user_profile_draft_box_migration_notify_widget)

### 设置

设置首页用导航和动态列表组织；隐私、关于、账号与创作者配置另有片段。箭头行和纯文本行分模板，不能仅凭首页 XML 确认开关顺序。

[activity_setting](index.html#activity_setting) · [fragment_setting_center](index.html#fragment_setting_center) · [fragment_setting_privacy](index.html#fragment_setting_privacy) · [fragment_setting_about](index.html#fragment_setting_about) · [setting_activity_account_manager](index.html#setting_activity_account_manager) · [fragment_setting_account](index.html#fragment_setting_account) · [setting_activity_setting_creator](index.html#setting_activity_setting_creator) · [setting_fragment_setting_creator](index.html#setting_fragment_setting_creator) · [setting_item_text_arrow_view](index.html#setting_item_text_arrow_view) · [setting_item_text_view](index.html#setting_item_text_view)

### 会员与签约

会员中心在导航下切内容和错误层，过期另有片段。商品卡、权益和确认分开；确认按钮动画默认隐藏，协议在同一组件。签约管理独立控制卡片、取消和错误。

[member_center_layout](index.html#member_center_layout) · [member_center_expire_fragment_layout](index.html#member_center_expire_fragment_layout) · [member_commodity_dialog_layout](index.html#member_commodity_dialog_layout) · [member_commodity_item_card_layout](index.html#member_commodity_item_card_layout) · [member_benifits_checker_layout](index.html#member_benifits_checker_layout) · [member_pay_confirm_view_layout](index.html#member_pay_confirm_view_layout) · [member_pay_agreement_layout](index.html#member_pay_agreement_layout) · [member_vip_card_manager_page_layout](index.html#member_vip_card_manager_page_layout)

### 支付与广告

订单与充值复用同一包装布局，不能由此推出金额或支付渠道；激励页用广告容器、默认隐藏的加载层、导航与底部操作区，聊天内另有锁定倒计时。

[payment_coin_order_dialog_wrapper](index.html#payment_coin_order_dialog_wrapper) · [ad_draw_reward_video_page_layout](index.html#ad_draw_reward_video_page_layout) · [botchat_ad_lock_countdown_layout](index.html#botchat_ad_lock_countdown_layout) · [botchat_fullscreen_ads_wrapper_layout](index.html#botchat_fullscreen_ads_wrapper_layout)

### 外部承载

网页、更新、直播和透明跳转只提供本地外框或容器。内容可能由运行时注入；这里不把空容器画成业务完成页。

[activity_web](index.html#activity_web) · [update_dialog_activity](index.html#update_dialog_activity) · [saas_sdk_live_container](index.html#saas_sdk_live_container) · [activity_transparent](index.html#activity_transparent)

### 来电与通话

来电横幅将头像、姓名和说明与接听、拒绝并列；通话层在肖像上叠顶遮罩、AI 提示和导航，对话文字下方是加载动画、音波、提示与挂断。打断提示默认隐藏，不能据此认定始终可打断。

[innerpush_audio_call_view_in_app_push_layout](index.html#innerpush_audio_call_view_in_app_push_layout) · [fragment_bot_real_time_call](index.html#fragment_bot_real_time_call) · [view_real_time_guide](index.html#view_real_time_guide) · [innerpush_view_in_app_push_layout](index.html#innerpush_view_in_app_push_layout)

### 心声卡与记忆资产

卡库在上下背景间放刷新区、空态和底部创建入口。封面可切占位、动画或失败标识；使用中、动态标签、标题分别控制，描述与到期信息另列。整页等待与追加加载使用不同模板。

[assets_memory_snapshot_dialog_layout_v2](index.html#assets_memory_snapshot_dialog_layout_v2) · [assets_memory_card_item_layout_v2](index.html#assets_memory_card_item_layout_v2) · [assets_memory_loading_view](index.html#assets_memory_loading_view) · [assets_memory_load_more_loading](index.html#assets_memory_load_more_loading) · [assets_manager_remember_noti](index.html#assets_manager_remember_noti)

### 对话快照

浮卡封面之外有等待、失败和成功星光；多项时另用叠放层、计数与展开尾部。媒体项的视频角标、时长底衬与生成状态分别隐藏，不能用一项失败推断整组失败。

[layout_dialogue_snapshot_float](index.html#layout_dialogue_snapshot_float) · [layout_dialogue_snapshot_media_group](index.html#layout_dialogue_snapshot_media_group) · [layout_dialogue_snapshot_media_item](index.html#layout_dialogue_snapshot_media_item) · [layout_dialogue_snapshot_media_host](index.html#layout_dialogue_snapshot_media_host) · [new_input_common_biz_dialogue_snapshot_revisit_tip](index.html#new_input_common_biz_dialogue_snapshot_revisit_tip)

### 视频预览

宿主只给片段容器；内容层上方是遮罩、标题和关闭，下方提供下载、重新生成和设为聊天背景。设置区域另有默认隐藏的进度控件。

[activity_video_preview_layout](index.html#activity_video_preview_layout) · [fragment_video_preview_layout](index.html#fragment_video_preview_layout)

### 灵感与额度

助手灵感区把角色发言和建议容器分开；创作模型列表每行有名称、描述和单选。额度弹窗则有单独故事头图、能量图标、关闭和上下两个按钮，故事头默认收起。

[ugc_agent_inspiration_layout](index.html#ugc_agent_inspiration_layout) · [ugc_llm_picker_dialog_layout](index.html#ugc_llm_picker_dialog_layout) · [ugc_llm_picker_item_layout](index.html#ugc_llm_picker_item_layout) · [llm_status_dialog_layout_ad_limit](index.html#llm_status_dialog_layout_ad_limit)

### 青少年保护

引导弹窗提供开启与知道了；介绍页分别预留开启、关闭标识。设密、宵禁、时间锁分别有密码输入与找回入口；后两者模板相似，触发时段不从布局推断。

[teen_protection_dialog_guide_normal](index.html#teen_protection_dialog_guide_normal) · [teen_protection_activity_introduce](index.html#teen_protection_activity_introduce) · [teen_protection_fragment_introduce](index.html#teen_protection_fragment_introduce) · [teen_protection_activity_set_password](index.html#teen_protection_activity_set_password) · [teen_protection_fragment_set_password](index.html#teen_protection_fragment_set_password) · [teen_protection_activity_time_lock](index.html#teen_protection_activity_time_lock) · [teen_protection_fragment_time_lock](index.html#teen_protection_fragment_time_lock) · [teen_protection_fragment_curfew](index.html#teen_protection_fragment_curfew) · [teen_protection_activity_webview](index.html#teen_protection_activity_webview)

## 注册入口

同名 ReplayActivity 按完整包名区分。引用列只列直接出现的类，不推测路由。

| Activity | 布局命中 | 相关类 |
|---|---|---|
| [com.story.ai.ad.drawvideo.activity.DrawRewardVideoActivity](index.html#com.story.ai.ad.drawvideo.activity.DrawRewardVideoActivity) | [ad_draw_reward_video_page_layout](index.html#ad_draw_reward_video_page_layout) | [ad/common/dialog/RetentionDialog](index.html#ad/common/dialog/RetentionDialog) |
| [com.story.ai.commercial.assets.memorysnapshot.generate.MemoryGenImgActivity](index.html#com.story.ai.commercial.assets.memorysnapshot.generate.MemoryGenImgActivity) | [assets_manager_memory_gen_img_activity](index.html#assets_manager_memory_gen_img_activity) |  |
| [com.story.ai.biz.botpartner.debug.DebugBotPartnerActivity](index.html#com.story.ai.biz.botpartner.debug.DebugBotPartnerActivity) | [bot_partner_layout_debug_activity](index.html#bot_partner_layout_debug_activity) |  |
| [com.story.ai.biz.botpartner.ui.BotPartnerChangeActivity](index.html#com.story.ai.biz.botpartner.ui.BotPartnerChangeActivity) | [bot_partner_activity_bot_change](index.html#bot_partner_activity_bot_change) |  |
| [com.story.ai.biz.botpartner.ui.BotPartnerActivity](index.html#com.story.ai.biz.botpartner.ui.BotPartnerActivity) | 未命中 | [biz/botpartner/ui/SinglePageBotPartnerContainerFragment](index.html#biz/botpartner/ui/SinglePageBotPartnerContainerFragment) |
| [com.story.ai.biz.botchat.delete.ui.DeleteChatActivity](index.html#com.story.ai.biz.botchat.delete.ui.DeleteChatActivity) | [botchat_activity_delete](index.html#botchat_activity_delete) |  |
| [com.story.ai.biz.botchat.replay.ReplayActivity](index.html#com.story.ai.biz.botchat.replay.ReplayActivity) | [bot_activity_reply](index.html#bot_activity_reply) |  |
| [com.story.ai.biz.botchat.detail.BotGameActivity](index.html#com.story.ai.biz.botchat.detail.BotGameActivity) | 未命中 | [biz/botchat/detail/BotGameFragment](index.html#biz/botchat/detail/BotGameFragment) |
| [com.story.ai.biz.botchat.setting.CharacterSettingActivity](index.html#com.story.ai.biz.botchat.setting.CharacterSettingActivity) | [activity_character_setting](index.html#activity_character_setting) |  |
| [com.story.ai.biz.botchat.setting.NewBotSettingActivity](index.html#com.story.ai.biz.botchat.setting.NewBotSettingActivity) | [botchat_activity_new_bot_setting](index.html#botchat_activity_new_bot_setting) |  |
| [com.story.ai.biz.botchat.detail.BotGameNewActivity](index.html#com.story.ai.biz.botchat.detail.BotGameNewActivity) | 未命中 | [biz/botchat/detail/BotGameNewFragment](index.html#biz/botchat/detail/BotGameNewFragment)、[biz/game_common/activity/BaseSwipeOtherProfileActivity](index.html#biz/game_common/activity/BaseSwipeOtherProfileActivity) |
| [com.story.ai.biz.chatperform.activity.PerformChatActivity](index.html#com.story.ai.biz.chatperform.activity.PerformChatActivity) | 未命中 | [biz/chatperform/activity/PerformChatContainerFragment](index.html#biz/chatperform/activity/PerformChatContainerFragment)、[biz/game_common/activity/BaseSwipeOtherProfileActivity](index.html#biz/game_common/activity/BaseSwipeOtherProfileActivity) |
| [com.story.ai.biz.chatshare.ShareChatActivity](index.html#com.story.ai.biz.chatshare.ShareChatActivity) | [chat_perform_layout_share_activity](index.html#chat_perform_layout_share_activity) | [biz/chatshare/ShareChatFragment](index.html#biz/chatshare/ShareChatFragment) |
| [com.story.ai.biz.chatshare.DialogueVideoSharingActivity](index.html#com.story.ai.biz.chatshare.DialogueVideoSharingActivity) | [chat_share_activity_dialogue_video_sharing](index.html#chat_share_activity_dialogue_video_sharing) |  |
| [com.story.ai.biz.chatshare.OpeningRemarkVideoSharingActivity](index.html#com.story.ai.biz.chatshare.OpeningRemarkVideoSharingActivity) | [chat_share_activity_opening_remark_video_sharing](index.html#chat_share_activity_opening_remark_video_sharing) |  |
| [com.story.ai.biz.deeplink.DeeplinkActivity](index.html#com.story.ai.biz.deeplink.DeeplinkActivity) | 未命中 |  |
| [com.story.ai.biz.drama.detail.DramaActivity](index.html#com.story.ai.biz.drama.detail.DramaActivity) | 未命中 | [biz/drama/detail/DramaFragment](index.html#biz/drama/detail/DramaFragment)、[biz/game_common/activity/BaseSwipeOtherProfileActivity](index.html#biz/game_common/activity/BaseSwipeOtherProfileActivity) |
| [com.story.ai.biz.drama.innerflow.DramaInnerFlowActivity](index.html#com.story.ai.biz.drama.innerflow.DramaInnerFlowActivity) | 未命中 | [biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity](index.html#biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity) |
| [com.story.ai.biz.game_bot.home.StoryGameActivity](index.html#com.story.ai.biz.game_bot.home.StoryGameActivity) | 未命中 | [biz/game_bot/home/StoryGameFragment](index.html#biz/game_bot/home/StoryGameFragment) |
| [com.story.ai.biz.game_bot.replay.ReplayActivity](index.html#com.story.ai.biz.game_bot.replay.ReplayActivity) | [game_activity_reply](index.html#game_activity_reply) |  |
| [com.story.ai.biz.game_bot.home.StoryGameNewActivity](index.html#com.story.ai.biz.game_bot.home.StoryGameNewActivity) | 未命中 | [biz/game_bot/home/StoryGameNewFragment](index.html#biz/game_bot/home/StoryGameNewFragment)、[biz/game_common/activity/BaseSwipeOtherProfileActivity](index.html#biz/game_common/activity/BaseSwipeOtherProfileActivity) |
| [com.story.ai.biz.history.ui.HistoryActivity](index.html#com.story.ai.biz.history.ui.HistoryActivity) | [activity_history](index.html#activity_history) | [biz/history/ui/HistoryFragment](index.html#biz/history/ui/HistoryFragment) |
| [com.story.ai.biz.home.ui.HomeActivity](index.html#com.story.ai.biz.home.ui.HomeActivity) | 未命中 | biz/home/ui/HomeActivityViewBinding |
| [com.story.ai.biz.login.ui.LoginActivity](index.html#com.story.ai.biz.login.ui.LoginActivity) | [activity_login](index.html#activity_login) | biz/login/ui/widget/AccountLoadingDialog |
| [com.story.ai.biz.login.ui.countrypicker.AccountCountryPickerActivity](index.html#com.story.ai.biz.login.ui.countrypicker.AccountCountryPickerActivity) | [login_activity_account_country_picker](index.html#login_activity_account_country_picker) |  |
| [com.story.ai.commercial.member.membercenter.view.MemberCenterActivity](index.html#com.story.ai.commercial.member.membercenter.view.MemberCenterActivity) | [member_center_layout](index.html#member_center_layout) | [commercial/member/membercenter/view/MemberCenterBaseFragment](index.html#commercial/member/membercenter/view/MemberCenterBaseFragment)、[commercial/member/membercenter/view/MemberDuringFragment](index.html#commercial/member/membercenter/view/MemberDuringFragment)、[commercial/member/membercenter/view/MemberExpireFragment](index.html#commercial/member/membercenter/view/MemberExpireFragment)、[commercial/member/widget/dialog/VipCouponDialog](index.html#commercial/member/widget/dialog/VipCouponDialog) |
| [com.story.ai.commercial.member.membercenter.view.MemberCardManagerActivity](index.html#com.story.ai.commercial.member.membercenter.view.MemberCardManagerActivity) | [member_vip_card_manager_page_layout](index.html#member_vip_card_manager_page_layout) |  |
| [com.story.ai.biz.mxchat.MxChatActivity](index.html#com.story.ai.biz.mxchat.MxChatActivity) | [mxchat_activity_main](index.html#mxchat_activity_main) | [commonbiz/chatmx/ui/ChatMxRootFragment](index.html#commonbiz/chatmx/ui/ChatMxRootFragment) |
| [com.story.ai.commercial.payment.coin.CoinOrderWrapperActivity](index.html#com.story.ai.commercial.payment.coin.CoinOrderWrapperActivity) | [payment_coin_order_dialog_wrapper](index.html#payment_coin_order_dialog_wrapper) | [commercial/payment/ui/CoinChargeDialogFragment](index.html#commercial/payment/ui/CoinChargeDialogFragment) |
| [com.story.ai.commercial.payment.coin.CoinChargeWrapperActivity](index.html#com.story.ai.commercial.payment.coin.CoinChargeWrapperActivity) | [payment_coin_order_dialog_wrapper](index.html#payment_coin_order_dialog_wrapper) | [commercial/payment/ui/CoinChargeDialogFragment](index.html#commercial/payment/ui/CoinChargeDialogFragment) |
| [com.story.ai.biz.playmode.history.PlayModeHistoryActivity](index.html#com.story.ai.biz.playmode.history.PlayModeHistoryActivity) | [game_common_play_mode_history](index.html#game_common_play_mode_history) | [biz/playmode/widget/BasePortraitBgActivity](index.html#biz/playmode/widget/BasePortraitBgActivity) |
| [com.story.ai.biz.probit.ProbitActivity](index.html#com.story.ai.biz.probit.ProbitActivity) | [activity_probit](index.html#activity_probit) |  |
| [com.story.ai.biz.profile.ui.OtherUserProfileActivity](index.html#com.story.ai.biz.profile.ui.OtherUserProfileActivity) | 未命中 | [biz/profile/ui/BaseUserProfileActivity](index.html#biz/profile/ui/BaseUserProfileActivity)、[biz/profile/ui/OtherUserProfileFragment](index.html#biz/profile/ui/OtherUserProfileFragment) |
| [com.story.ai.biz.profile.ui.MyUserProfileActivity](index.html#com.story.ai.biz.profile.ui.MyUserProfileActivity) | 未命中 | [biz/profile/ui/BaseUserProfileActivity](index.html#biz/profile/ui/BaseUserProfileActivity)、[biz/profile/ui/MyUserProfileFragment](index.html#biz/profile/ui/MyUserProfileFragment) |
| [com.story.ai.biz.profile.ui.MyDraftWorkActivity](index.html#com.story.ai.biz.profile.ui.MyDraftWorkActivity) | 未命中 | [biz/profile/ui/BaseUserProfileActivity](index.html#biz/profile/ui/BaseUserProfileActivity)、[biz/profile/ui/MyDraftWorksFragment](index.html#biz/profile/ui/MyDraftWorksFragment) |
| [com.story.ai.biz.edit.ui.EditProfileActivity](index.html#com.story.ai.biz.edit.ui.EditProfileActivity) | [user_profile_edit_activity](index.html#user_profile_edit_activity) |  |
| [com.story.ai.biz.profile.ui.CollectionEditActivity](index.html#com.story.ai.biz.profile.ui.CollectionEditActivity) | [user_profile_collection_edit_activity](index.html#user_profile_collection_edit_activity) |  |
| [com.story.ai.biz.recent.ui.interactive.InteractiveMsgActivity](index.html#com.story.ai.biz.recent.ui.interactive.InteractiveMsgActivity) | [activity_interactive_msg](index.html#activity_interactive_msg) |  |
| [com.story.ai.biz.recent.viewmodel.innerFlow.RecentChatListInnerFlowActivity](index.html#com.story.ai.biz.recent.viewmodel.innerFlow.RecentChatListInnerFlowActivity) | 未命中 | [biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity](index.html#biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity) |
| [com.story.ai.biz.related_story.BotRelatedStoryListActivity](index.html#com.story.ai.biz.related_story.BotRelatedStoryListActivity) | [bot_related_story_ban_creator](index.html#bot_related_story_ban_creator)、[bot_related_story_list_layout](index.html#bot_related_story_list_layout) |  |
| [com.story.ai.biz.search.ui.discover.SearchDiscoverActivity](index.html#com.story.ai.biz.search.ui.discover.SearchDiscoverActivity) | [search_discover_activity](index.html#search_discover_activity) | [biz/search/ui/discover/SearchTopicFragment](index.html#biz/search/ui/discover/SearchTopicFragment) |
| [com.story.ai.biz.search.ui.SearchMainActivity](index.html#com.story.ai.biz.search.ui.SearchMainActivity) | [search_main_activity](index.html#search_main_activity) | [biz/search/ui/IndependentSearchMainFragment](index.html#biz/search/ui/IndependentSearchMainFragment) |
| [com.story.ai.biz.search.innerflow.explore.ExploreInnerFlowActivity](index.html#com.story.ai.biz.search.innerflow.explore.ExploreInnerFlowActivity) | 未命中 | [biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity](index.html#biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity)、[biz/search/innerflow/SearchBaseInnerFlowActivity](index.html#biz/search/innerflow/SearchBaseInnerFlowActivity) |
| [com.story.ai.biz.search.innerflow.result.SearchResultInnerFlowActivity](index.html#com.story.ai.biz.search.innerflow.result.SearchResultInnerFlowActivity) | 未命中 | [biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity](index.html#biz/game_common/innerflow_base_biz/base/BaseInnerFlowActivity)、[biz/search/innerflow/SearchBaseInnerFlowActivity](index.html#biz/search/innerflow/SearchBaseInnerFlowActivity) |
| [com.story.ai.biz.setting.SettingActivity](index.html#com.story.ai.biz.setting.SettingActivity) | [activity_setting](index.html#activity_setting) |  |
| [com.story.ai.biz.setting.AccountManagerActivity](index.html#com.story.ai.biz.setting.AccountManagerActivity) | [setting_activity_account_manager](index.html#setting_activity_account_manager) | [biz/setting/AccountFragment](index.html#biz/setting/AccountFragment) |
| [com.story.ai.biz.setting.CreatorSettingsActivity](index.html#com.story.ai.biz.setting.CreatorSettingsActivity) | [setting_activity_setting_creator](index.html#setting_activity_setting_creator) | [biz/setting/CreatorSettingsFragment](index.html#biz/setting/CreatorSettingsFragment) |
| [com.story.ai.biz.template_card.debug.PLCardDebugActivity](index.html#com.story.ai.biz.template_card.debug.PLCardDebugActivity) | [parallel_card_debug_activity_layout](index.html#parallel_card_debug_activity_layout) |  |
| [com.story.ai.biz.ugc.ui.view.mix.SelectMixinVoiceActivity](index.html#com.story.ai.biz.ugc.ui.view.mix.SelectMixinVoiceActivity) | [ugc_activity_select_mixin_voice](index.html#ugc_activity_select_mixin_voice) | [biz/ugc/ui/view/mix/SelectMixinVoiceFragment](index.html#biz/ugc/ui/view/mix/SelectMixinVoiceFragment) |
| [com.story.ai.biz.ugc.ui.view.UGCMainActivity](index.html#com.story.ai.biz.ugc.ui.view.UGCMainActivity) | [ugc_main_activity](index.html#ugc_main_activity) | [biz/ugc/ui/UGCBizBaseActivity](index.html#biz/ugc/ui/UGCBizBaseActivity)、[biz/ugc/ui/view/UGCCreateEntryActivity](index.html#biz/ugc/ui/view/UGCCreateEntryActivity)、[biz/ugc/ui/view/UGCEditEntryActivity](index.html#biz/ugc/ui/view/UGCEditEntryActivity)、[biz/ugc/ui/view/UGCPublishBaseActivity](index.html#biz/ugc/ui/view/UGCPublishBaseActivity)、[biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.creation.ui.UGCCreationActivity](index.html#com.story.ai.biz.creation.ui.UGCCreationActivity) | [ugc_creation_activity](index.html#ugc_creation_activity) | [biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.ugc.skin.SkinPromptActivity](index.html#com.story.ai.biz.ugc.skin.SkinPromptActivity) | 未命中 | [biz/creation/ui/UGCCreationActivity](index.html#biz/creation/ui/UGCCreationActivity) |
| [com.story.ai.biz.ugc.genimage.openmedia.UGCParallelMediaSelectActivity](index.html#com.story.ai.biz.ugc.genimage.openmedia.UGCParallelMediaSelectActivity) | [ugc_parallel_media_select_activity](index.html#ugc_parallel_media_select_activity) | [biz/ugc/genimage/fragment/GenImageRootFragment](index.html#biz/ugc/genimage/fragment/GenImageRootFragment)、[biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.ugc.ui.view.UGCCreateEntryActivity](index.html#com.story.ai.biz.ugc.ui.view.UGCCreateEntryActivity) | [ugc_entry_activity](index.html#ugc_entry_activity) |  |
| [com.story.ai.biz.ugc.plotoption.activity.MusicSelectorActivity](index.html#com.story.ai.biz.ugc.plotoption.activity.MusicSelectorActivity) | [ugc_activity_music_selector](index.html#ugc_activity_music_selector) | [biz/ugc/ui/view/bgm/SelectTaggedBGMMusicFragment](index.html#biz/ugc/ui/view/bgm/SelectTaggedBGMMusicFragment) |
| [com.story.ai.biz.ugc.page.picture_viewer.PictureViewerActivity](index.html#com.story.ai.biz.ugc.page.picture_viewer.PictureViewerActivity) | [ugc_picture_viewer_fragment](index.html#ugc_picture_viewer_fragment) |  |
| [com.story.ai.biz.ugc.ui.view.UGCEditEntryActivity](index.html#com.story.ai.biz.ugc.ui.view.UGCEditEntryActivity) | [ugc_edit_entry_activity](index.html#ugc_edit_entry_activity) | [biz/ugc/page/auto_creator/AutoCreatorActivity](index.html#biz/ugc/page/auto_creator/AutoCreatorActivity)、[biz/ugc/ui/UGCBizBaseActivity](index.html#biz/ugc/ui/UGCBizBaseActivity)、biz/ugc/ui/contract/UGCEditEntryEffects$ShowIntelligentStoryMaxCountDialog、biz/ugc/ui/contract/UGCEditEntryEffects$ShowOverRoleMaxCountDialog、biz/ugc/ui/contract/UGCEditEntryEffects$ShowOverStoryMaxCountDialog、biz/ugc/ui/contract/UGCEditEntryEffects$ShowUserBanDialog、[biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.ugc.page.auto_creator.AutoCreatorActivity](index.html#com.story.ai.biz.ugc.page.auto_creator.AutoCreatorActivity) | [ugc_auto_creator_done](index.html#ugc_auto_creator_done)、[ugc_auto_creator_fragment](index.html#ugc_auto_creator_fragment) | [biz/ugc/ui/UGCBizBaseActivity](index.html#biz/ugc/ui/UGCBizBaseActivity)、[biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.ugc.page.storyconfig.StoryConfigInfoActivity](index.html#com.story.ai.biz.ugc.page.storyconfig.StoryConfigInfoActivity) | [ugc_activity_story_config_info](index.html#ugc_activity_story_config_info) | [biz/ugc/ui/UGCBizBaseActivity](index.html#biz/ugc/ui/UGCBizBaseActivity)、[biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.ugc.page.playground.UGCPlaygroundActivity](index.html#com.story.ai.biz.ugc.page.playground.UGCPlaygroundActivity) | [ugc_playground_activity](index.html#ugc_playground_activity) | [biz/ugc/ui/view/UGCPublishBaseActivity](index.html#biz/ugc/ui/view/UGCPublishBaseActivity)、[biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.ugc.ui.view.RolePreviewActivity](index.html#com.story.ai.biz.ugc.ui.view.RolePreviewActivity) | [ugc_common_text_edit_view](index.html#ugc_common_text_edit_view)、[ugc_image_edit_view](index.html#ugc_image_edit_view)、[ugc_role_preview](index.html#ugc_role_preview) | biz/ugc/databinding/UgcImageEditViewBinding、biz/ugc_common/databinding/UgcCommonTextEditViewBinding、[biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.ugc.page.edit.UGCVoiceEditActivity](index.html#com.story.ai.biz.ugc.page.edit.UGCVoiceEditActivity) | [ugc_voice_edit_activity](index.html#ugc_voice_edit_activity) | [biz/ugc/ui/view/VoicePublicDialogFragment](index.html#biz/ugc/ui/view/VoicePublicDialogFragment) |
| [com.story.ai.biz.ugc.page.language.UGCPickLanguageActivity](index.html#com.story.ai.biz.ugc.page.language.UGCPickLanguageActivity) | [ugc_voice_language_pick](index.html#ugc_voice_language_pick) |  |
| [com.story.ai.biz.ugc.ui.view.ImportRoleListActivity](index.html#com.story.ai.biz.ugc.ui.view.ImportRoleListActivity) | [ugc_import_role_list_activity](index.html#ugc_import_role_list_activity) | [biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.ugc.ui.card.common.BotMoreSettingsActivity](index.html#com.story.ai.biz.ugc.ui.card.common.BotMoreSettingsActivity) | [ugc_edit_more_settings_layout](index.html#ugc_edit_more_settings_layout) | [biz/ugc/ui/UGCBizBaseActivity](index.html#biz/ugc/ui/UGCBizBaseActivity)、[biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.ugc.dialoguechoose.DialogueChooseActivity](index.html#com.story.ai.biz.ugc.dialoguechoose.DialogueChooseActivity) | [layout_choose_dialog](index.html#layout_choose_dialog) |  |
| [com.story.ai.biz.ugc.collaboratephoto.generate.CollaboratePhotoGenImgActivity](index.html#com.story.ai.biz.ugc.collaboratephoto.generate.CollaboratePhotoGenImgActivity) | [collaborate_photo_gen_img_activity](index.html#collaborate_photo_gen_img_activity) | [biz/ugc/collaboratephoto/generate/CollaboratePhotoGenImageFragment](index.html#biz/ugc/collaboratephoto/generate/CollaboratePhotoGenImageFragment) |
| [com.story.ai.biz.ugc_agent.UGCAgentActivity](index.html#com.story.ai.biz.ugc_agent.UGCAgentActivity) | [ugc_agent_main_activity_layout](index.html#ugc_agent_main_activity_layout) | [biz/ugc_agent/container/UGCAgentContainerFragment](index.html#biz/ugc_agent/container/UGCAgentContainerFragment)、[biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.update.MainlandUpdateDialogActivity](index.html#com.story.ai.biz.update.MainlandUpdateDialogActivity) | [update_dialog_activity](index.html#update_dialog_activity) |  |
| [com.story.ai.biz.web.WebActivity](index.html#com.story.ai.biz.web.WebActivity) | [activity_web](index.html#activity_web) | [biz/web/WebFragment](index.html#biz/web/WebFragment) |
| [com.story.ai.biz.game_common.memory.BotMemoryActivity](index.html#com.story.ai.biz.game_common.memory.BotMemoryActivity) | [game_common_memory_detail_layout](index.html#game_common_memory_detail_layout)、[game_common_memory_loading_view](index.html#game_common_memory_loading_view) | biz/game_common/databinding/GameCommonMemoryLoadingViewBinding、[biz/game_common/memory/view/MemoryVipGuideDialog](index.html#biz/game_common/memory/view/MemoryVipGuideDialog) |
| [com.story.ai.biz.game_common.pagetransfer.GamePlayEntryActivity](index.html#com.story.ai.biz.game_common.pagetransfer.GamePlayEntryActivity) | 未命中 | [biz/game_common/pagetransfer/BaseEntryActivity](index.html#biz/game_common/pagetransfer/BaseEntryActivity)、biz/game_common/pagetransfer/EmptyActivityViewBinding |
| [com.story.ai.biz.game_common.pagetransfer.MxChatEntryActivity](index.html#com.story.ai.biz.game_common.pagetransfer.MxChatEntryActivity) | 未命中 | [biz/game_common/pagetransfer/BaseEntryActivity](index.html#biz/game_common/pagetransfer/BaseEntryActivity) |
| [com.story.ai.biz.game_common.pagetransfer.InnerFlowTransferActivity](index.html#com.story.ai.biz.game_common.pagetransfer.InnerFlowTransferActivity) | 未命中 | [biz/game_common/pagetransfer/BaseEntryActivity](index.html#biz/game_common/pagetransfer/BaseEntryActivity) |
| [com.story.ai.biz.game_common.widget.image_gen.detail.view.ImageGenerateDetailActivity](index.html#com.story.ai.biz.game_common.widget.image_gen.detail.view.ImageGenerateDetailActivity) | [game_common_activity_image_generate_detail](index.html#game_common_activity_image_generate_detail) |  |
| [com.story.ai.biz.components.activity.TransparentActivity](index.html#com.story.ai.biz.components.activity.TransparentActivity) | [activity_transparent](index.html#activity_transparent) |  |
| [com.story.ai.biz.components.picture_viewer.preview.PreviewPhotoHostActivity](index.html#com.story.ai.biz.components.picture_viewer.preview.PreviewPhotoHostActivity) | 未命中 | [biz/components/picture_viewer/preview/PreviewPhotoViewerDialog](index.html#biz/components/picture_viewer/preview/PreviewPhotoViewerDialog) |
| [com.story.ai.biz.components.videopreview.VideoPreviewActivity](index.html#com.story.ai.biz.components.videopreview.VideoPreviewActivity) | 未命中 |  |
| [com.story.ai.biz.ugccommon.entrance_v2.UGCCreateEntranceV2Activity](index.html#com.story.ai.biz.ugccommon.entrance_v2.UGCCreateEntranceV2Activity) | [ugc_common_create_entrance_activity](index.html#ugc_common_create_entrance_activity) | [biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.ugccommon.entrance_v2.detail.TemplateListDetailActivity](index.html#com.story.ai.biz.ugccommon.entrance_v2.detail.TemplateListDetailActivity) | [ugc_common_template_list_detail_activity](index.html#ugc_common_template_list_detail_activity) | [biz/ugccommon/activity/UGCBaseActivity](index.html#biz/ugccommon/activity/UGCBaseActivity) |
| [com.story.ai.biz.privacy.newplan.MainProcessPrivacyAgreeActivity](index.html#com.story.ai.biz.privacy.newplan.MainProcessPrivacyAgreeActivity) | [privacy_agreement](index.html#privacy_agreement) | [biz/privacy/newplan/SubProcessPrivacyTransferActivity](index.html#biz/privacy/newplan/SubProcessPrivacyTransferActivity) |
| [com.story.ai.biz.privacy.newplan.MainProcessPolicyPreviewActivity](index.html#com.story.ai.biz.privacy.newplan.MainProcessPolicyPreviewActivity) | 未命中 | [biz/privacy/base/BaseWebPolicyActivity](index.html#biz/privacy/base/BaseWebPolicyActivity) |
| [com.story.ai.biz.privacy.newplan.SubProcessPrivacyTransferActivity](index.html#com.story.ai.biz.privacy.newplan.SubProcessPrivacyTransferActivity) | 未命中 |  |
| [com.story.ai.saas.CatboxLiveContainerActivity](index.html#com.story.ai.saas.CatboxLiveContainerActivity) | [saas_sdk_live_container](index.html#saas_sdk_live_container) |  |

## 布局逐项核对

每行先列根和直接子项，再列整棵树中的显式状态。父子隐藏不重复推算。完整约束与操作行号点布局名。

### [activity_character_setting](index.html#activity_character_setting)

ConstraintLayout  · view_main_bg / new_navigation_bar / fl_container

状态：移除 character_mix_voice；移除 load_state_view

### [activity_debug_panel](index.html#activity_debug_panel)

ConstraintLayout  · new_navigation_bar / ll_buttons / fcv_debug_panel

状态：未见显式分支，见属性与代码

### [activity_history](index.html#activity_history)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [activity_interactive_msg](index.html#activity_interactive_msg)

LinearLayout vertical · new_navigation_bar / refreshlayout

状态：未见显式分支，见属性与代码

### [activity_login](index.html#activity_login)

ConstraintLayout  · fragmentContainerView

状态：未见显式分支，见属性与代码

### [activity_probit](index.html#activity_probit)

LinearLayout vertical · probit_icon / title

状态：未见显式分支，见属性与代码

### [activity_setting](index.html#activity_setting)

ConstraintLayout  · fragmentContainerView

状态：未见显式分支，见属性与代码

### [activity_transparent](index.html#activity_transparent)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [activity_ui_game_play](index.html#activity_ui_game_play)

TouchHookFrameLayout  · fragment_container_ui_game_play / new_navigation_bar / input_view / like_animation_layout

状态：未见显式分支，见属性与代码

### [activity_video_preview_layout](index.html#activity_video_preview_layout)

FragmentContainerView  · 

状态：未见显式分支，见属性与代码

### [activity_web](index.html#activity_web)

ConstraintLayout  · fragment_container_background

状态：未见显式分支，见属性与代码

### [ad_draw_bottom_btn_container](index.html#ad_draw_bottom_btn_container)

FrameLayout horizontal · LinearLayout / tv_origin_countdown

状态：移除 tv_origin_back_chat；移除 ll_watch_more_task_wrapper；移除 ll_video_wrapper；移除 tv_task_desc

### [ad_draw_dialog_retention_layout](index.html#ad_draw_dialog_retention_layout)

ConstraintLayout  · ll_main_container / img_cat

状态：未见显式分支，见属性与代码

### [ad_draw_reward_video_page_layout](index.html#ad_draw_reward_video_page_layout)

ConstraintLayout  · fl_ad_container / new_navigation_bar / ll_btn_container

状态：移除 ll_loading_wrapper

### [app_update_force_progress_dialog](index.html#app_update_force_progress_dialog)

CardView  · LinearLayout

状态：tvDialogCancel 状态表 @drawable/bg_update_bottom_button

### [assets_manager_memory_gen_img_activity](index.html#assets_manager_memory_gen_img_activity)

FragmentContainerView  · 

状态：未见显式分支，见属性与代码

### [assets_memory_card_item_layout_v2](index.html#assets_memory_card_item_layout_v2)

RoundConstraintLayout  · img_cover / cover_placeholder_container / tv_using_tag / ll_dynamic_tag / tv_title / tv_desc / tv_expire

状态：移除 cover_placeholder_container；移除 lottie_cover_loading；移除 iv_cover_fail；移除 tv_using_tag；移除 ll_dynamic_tag

### [assets_memory_load_more_loading](index.html#assets_memory_load_more_loading)

merge  · img_loading_icon

状态：未见显式分支，见属性与代码

### [assets_memory_loading_view](index.html#assets_memory_loading_view)

LinearLayout vertical · loading_view / tv_loading_content

状态：未见显式分支，见属性与代码

### [assets_memory_snapshot_dialog_layout_v2](index.html#assets_memory_snapshot_dialog_layout_v2)

RoundConstraintLayout vertical · view_top_background / view_bottom_background / new_navigation_bar / refresh_layout / empty_view / view_bottom_mask / tv_create_memory_card

状态：移除 empty_view

### [bg_uiloadingdialog](index.html#bg_uiloadingdialog)

LinearLayout vertical · loading_progress_bar / tip_text_view

状态：未见显式分支，见属性与代码

### [bot_activity_reply](index.html#bot_activity_reply)

ConstraintLayout  · sdv_background / View / bottom_mask / new_navigation_bar / content_root / load_state

状态：未见显式分支，见属性与代码

### [bot_chat_avg_fragment_layout](index.html#bot_chat_avg_fragment_layout)

FrameLayout  · LinearLayout

状态：移除 layout_introduction

### [bot_chat_story_heart_lazy](index.html#bot_chat_story_heart_lazy)

StoryHeartView  · 

状态：移除 story_heart_view

### [bot_fragment_im_bot](index.html#bot_fragment_im_bot)

ConstraintLayout  · chat_list / it_mask

状态：移除 it_mask

### [bot_game_load_view](index.html#bot_game_load_view)

RelativeLayout  · LinearLayout

状态：未见显式分支，见属性与代码

### [bot_login_engine_retry](index.html#bot_login_engine_retry)

AppCompatButton  · 

状态：未见显式分支，见属性与代码

### [bot_partner_activity_bot_change](index.html#bot_partner_activity_bot_change)

ConstraintLayout  · new_navigation_bar / tv_title / ImageView / tv_sec_title / refresh_layout / ll_btn_container / load_state_view

状态：移除 load_state_view

### [bot_partner_bot_item_call_tips](index.html#bot_partner_bot_item_call_tips)

ConstraintLayout  · tip_wrap / bottom_padding

状态：移除 bottom_padding

### [bot_partner_bot_item_llm_summary_chat](index.html#bot_partner_bot_item_llm_summary_chat)

ConstraintLayout vertical · iv_selected / rl_content / icon_like_lottie / icon_message_error / chat_bottom_action_bar / bubble_barrier / btn_to_publish

状态：移除 iv_selected；移除 expand_collapse_icon；移除 icon_like_lottie；移除 icon_message_error；移除 chat_bottom_action_bar；移除 btn_to_publish

### [bot_partner_bot_item_npc_chat](index.html#bot_partner_bot_item_npc_chat)

ConstraintLayout vertical · iv_selected / rl_content / icon_like_lottie / icon_message_error / chat_bottom_action_bar / bubble_barrier / btn_summary

状态：移除 iv_selected；移除 icon_like_lottie；移除 icon_message_error；移除 chat_bottom_action_bar；移除 btn_summary

### [bot_partner_bot_item_placeholder_chat](index.html#bot_partner_bot_item_placeholder_chat)

ConstraintLayout  · tip_wrap

状态：未见显式分支，见属性与代码

### [bot_partner_bot_item_player_chat](index.html#bot_partner_bot_item_player_chat)

ConstraintLayout  · fl_selected_content / ll_content

状态：移除 iv_selected；移除 icon_message_error

### [bot_partner_bot_item_setting_update](index.html#bot_partner_bot_item_setting_update)

ConstraintLayout  · tip_wrap

状态：未见显式分支，见属性与代码

### [bot_partner_bot_item_summary_chat](index.html#bot_partner_bot_item_summary_chat)

ConstraintLayout vertical · LinearLayout

状态：移除 iv_selected

### [bot_partner_bot_widget_chat_list](index.html#bot_partner_bot_widget_chat_list)

ConstraintLayout  · smart_refresh_layout

状态：未见显式分支，见属性与代码

### [bot_partner_fragment_chat_avg](index.html#bot_partner_fragment_chat_avg)

ConstraintLayout  · 

状态：未见显式分支，见属性与代码

### [bot_partner_fragment_chat_im](index.html#bot_partner_fragment_chat_im)

ConstraintLayout  · chat_list

状态：未见显式分支，见属性与代码

### [bot_partner_fragment_container](index.html#bot_partner_fragment_container)

TouchHookFrameLayout  · containerWrapper / title_bar / input_view

状态：移除 iv_right_btn；移除 tv_title；移除 iv_audio_switch；移除 iv_input_history；移除 iv_back_track

### [bot_partner_fragment_pre_selecting_partner_list](index.html#bot_partner_fragment_pre_selecting_partner_list)

ConstraintLayout  · tv_title / ImageView / tv_sec_title / btn_custom / refresh_layout / btn_confirm / load_state_view

状态：移除 load_state_view

### [bot_partner_item_bot_change](index.html#bot_partner_item_bot_change)

CardView  · img_view / iv_bcg / ll_flag_container / iv_select / ll_container

状态：iv_select 状态表 @drawable/bot_partner_selector_bot_select_status

### [bot_partner_item_npc_chat](index.html#bot_partner_item_npc_chat)

ConstraintLayout vertical · iv_selected / rl_content / icon_like_lottie / icon_message_error / icon_inspiration / bubble_barrier / fl_message_hint_area

状态：移除 iv_selected；移除 icon_like_lottie；移除 icon_message_error；移除 icon_inspiration；移除 fl_message_hint_area；移除 inspiration_view

### [bot_partner_item_placeholder_chat](index.html#bot_partner_item_placeholder_chat)

ConstraintLayout  · tip_wrap

状态：未见显式分支，见属性与代码

### [bot_partner_item_player_chat](index.html#bot_partner_item_player_chat)

ConstraintLayout  · fl_selected_content / ll_content

状态：移除 iv_selected；移除 icon_message_error

### [bot_partner_layout_avg_npc_saying](index.html#bot_partner_layout_avg_npc_saying)

merge vertical · tv_npc_saying / loaded_failure_view

状态：移除 loaded_failure_view

### [bot_partner_layout_avg_player_saying](index.html#bot_partner_layout_avg_player_saying)

merge vertical · tv_player_saying / iv_message_status

状态：移除 iv_message_status

### [bot_partner_layout_choice](index.html#bot_partner_layout_choice)

merge  · tv_bot_saying / loaded_failure_view / single_option_view / multi_option_view / skip_widget

状态：移除 loaded_failure_view；移除 single_option_view；移除 multi_option_view；移除 skip_widget

### [bot_partner_layout_creating_mode](index.html#bot_partner_layout_creating_mode)

merge  · bcg_view / background_lottie_view / tv_ai_risk_tips / fl_container

状态：移除 bcg_view

### [bot_partner_layout_debug_activity](index.html#bot_partner_layout_debug_activity)

LinearLayout vertical · scl_text_content / LinearLayout

状态：未见显式分支，见属性与代码

### [bot_partner_layout_player_saying](index.html#bot_partner_layout_player_saying)

merge vertical · tv_player_saying / iv_message_status

状态：移除 iv_message_status

### [bot_partner_widget_im_chat_list](index.html#bot_partner_widget_im_chat_list)

ConstraintLayout  · smart_refresh_layout

状态：未见显式分支，见属性与代码

### [bot_partner_widget_opening_remark](index.html#bot_partner_widget_opening_remark)

merge  · llm_opening_remark / lottie_view / failure_view

状态：移除 lottie_view；移除 failure_view

### [bot_partner_widget_review_not_passed](index.html#bot_partner_widget_review_not_passed)

merge  · card_image_container / iv_placeholder / tv_story_name / tv_title / tv_sec_title / tv_modify

状态：未见显式分支，见属性与代码

### [bot_related_story_ban_creator](index.html#bot_related_story_ban_creator)

LinearLayout vertical · removeTitle / blockUserLayout

状态：storyCheckBox 状态表 @drawable/ui_black_solid_checkbox

### [bot_related_story_list_header](index.html#bot_related_story_list_header)

ConstraintLayout  · gradientBg / ConstraintLayout

状态：移除 managerStoryBtn

### [bot_related_story_list_layout](index.html#bot_related_story_list_layout)

ConstraintLayout  · bgImgView / mainBgLayout / top_mask / relatedStoryListScrollView / createRelatedStoryBtn / deleteStoryWrapper / new_navigation_bar

状态：移除 deleteStoryWrapper；storyCheckBox 状态表 @drawable/ui_trans_solid_checkbox；delRelatedStoryBtn 状态表 @drawable/ui_components_yellow_button_drawable；移除 loading

### [bot_widget_chat_list](index.html#bot_widget_chat_list)

ConstraintLayout  · smart_refresh_layout

状态：未见显式分支，见属性与代码

### [bot_widget_im_top_mask](index.html#bot_widget_im_top_mask)

ConstraintLayout  · fl_mask

状态：未见显式分支，见属性与代码

### [botchat_activity_delete](index.html#botchat_activity_delete)

FrameLayout  · background_image / DeletePageScrimView / page_content / ai_watermark / loading

状态：delete 状态表 @color/botchat_delete_button_text_color；delete 状态表 @drawable/botchat_delete_button_background；移除 loading

### [botchat_activity_new_bot_setting](index.html#botchat_activity_new_bot_setting)

FrameLayout  · iv_character / main_bcg_view / top_mask / scroll_container / backup_statusbar_view / new_navigation_bar

状态：移除 bot_setting_container；移除 special_setting_container；移除 load_state_view

### [botchat_ad_lock_countdown_layout](index.html#botchat_ad_lock_countdown_layout)

LinearLayout horizontal · img_pre_icon / tv_ad_lock_countdown

状态：未见显式分支，见属性与代码

### [botchat_fragment_foreground](index.html#botchat_fragment_foreground)

ConstraintLayout  · creator_skin_area

状态：未见显式分支，见属性与代码

### [botchat_fullscreen_ads_wrapper_layout](index.html#botchat_fullscreen_ads_wrapper_layout)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [botchat_item_replay_new_npc](index.html#botchat_item_replay_new_npc)

LinearLayout horizontal · iv_selected / NPCSayingLayout

状态：移除 iv_selected

### [botchat_layout_avg_bottom_common_tips](index.html#botchat_layout_avg_bottom_common_tips)

FrameLayout  · ll_container

状态：未见显式分支，见属性与代码

### [botchat_layout_bot_setting_disable](index.html#botchat_layout_bot_setting_disable)

merge vertical · TextView / TextView

状态：未见显式分支，见属性与代码

### [botchat_layout_commercial_session_message_widget](index.html#botchat_layout_commercial_session_message_widget)

ConstraintLayout  · botchat_commercial_avatar_space / botchat_commercial_card_viewport / botchat_commercial_message_status_area

状态：移除 botchat_commercial_avatar_space；延迟 botchat_commercial_message_status_area

### [botchat_layout_foreground_creator_skin](index.html#botchat_layout_foreground_creator_skin)

FrameLayout  · common_video_view / tv_ai_risk_tips / textView / layout_skip

状态：未见显式分支，见属性与代码

### [botchat_layout_special_setting_container](index.html#botchat_layout_special_setting_container)

merge  · stub_editable_special_setting / stub_empty_special_setting

状态：延迟 stub_editable_special_setting；延迟 stub_empty_special_setting

### [botchat_layout_special_setting_stub_editable](index.html#botchat_layout_special_setting_stub_editable)

ConstraintLayout  · tv_title / btn_edit / btn_save / btn_cancel / input_container / tv_err_tips

状态：移除 btn_save；移除 btn_cancel

### [botchat_layout_special_setting_stub_empty](index.html#botchat_layout_special_setting_stub_empty)

LinearLayout vertical · TextView / TextView / btn_add

状态：未见显式分支，见属性与代码

### [botchat_list_item_bot_setting](index.html#botchat_list_item_bot_setting)

LinearLayout vertical · top_line / tv_title / tv_content

状态：未见显式分支，见属性与代码

### [caijing_sdk_weixin_float_view](index.html#caijing_sdk_weixin_float_view)

RelativeLayout vertical · iv_weixin_icon / tv_weixin_pay / iv_next

状态：未见显式分支，见属性与代码

### [chat_cell_card_header_footer_layout](index.html#chat_cell_card_header_footer_layout)

LinearLayout vertical · 

状态：未见显式分支，见属性与代码

### [chat_cell_card_root_layout](index.html#chat_cell_card_root_layout)

LinearLayout vertical · header_view / content_view / footer_view

状态：延迟 header_view；延迟 footer_view

### [chat_max_root_fragment_layout](index.html#chat_max_root_fragment_layout)

TouchHookFrameLayout  · bot_gesture_layout

状态：未见显式分支，见属性与代码

### [chat_mx_chat_list_layout](index.html#chat_mx_chat_list_layout)

ConstraintLayout  · smart_refresh_layout

状态：未见显式分支，见属性与代码

### [chat_perform_all_root_layout](index.html#chat_perform_all_root_layout)

TouchHookFrameLayout  · fragment_container_background / im_background / bot_gesture_layout / fragment_container_debug_panel / loading_view

状态：移除 im_background；移除 loading_view

### [chat_perform_avg_npc_item_layout](index.html#chat_perform_avg_npc_item_layout)

merge  · cv_message / chat_name / iv_name_tail / name_wrap_corner

状态：移除 ll_continue

### [chat_perform_avg_root_layout](index.html#chat_perform_avg_root_layout)

ConstraintLayout  · layout_conversation_title / ll_bubble_contain / tv_ending_title

状态：移除 layout_conversation_title；移除 tv_ending_title

### [chat_perform_brief_layout](index.html#chat_perform_brief_layout)

FrameLayout  · brief_txt

状态：未见显式分支，见属性与代码

### [chat_perform_cell_chaptertarget](index.html#chat_perform_cell_chaptertarget)

ConstraintLayout  · content_view

状态：未见显式分支，见属性与代码

### [chat_perform_cell_chaptertarget_with_selection](index.html#chat_perform_cell_chaptertarget_with_selection)

FrameLayout  · dsv_group_view / LinearLayout

状态：移除 iv_im_selected；移除 tv_tail_hint

### [chat_perform_cell_ending](index.html#chat_perform_cell_ending)

ConstraintLayout  · ll_im_bg / ending_content

状态：未见显式分支，见属性与代码

### [chat_perform_cell_ending_with_selection](index.html#chat_perform_cell_ending_with_selection)

FrameLayout  · dsv_group_view / LinearLayout

状态：移除 iv_im_selected；移除 tv_tail_hint

### [chat_perform_cell_narration](index.html#chat_perform_cell_narration)

ConstraintLayout  · avatar_view / content_view

状态：未见显式分支，见属性与代码

### [chat_perform_cell_narration_with_selection](index.html#chat_perform_cell_narration_with_selection)

FrameLayout  · dsv_group_view / dsv_group_view2 / LinearLayout

状态：移除 dsv_group_view2；移除 iv_im_selected；移除 tv_tail_hint

### [chat_perform_cell_npc](index.html#chat_perform_cell_npc)

ConstraintLayout  · avatar_view / content_view

状态：未见显式分支，见属性与代码

### [chat_perform_cell_npc_with_selection](index.html#chat_perform_cell_npc_with_selection)

FrameLayout  · dsv_group_view / dsv_group_view2 / LinearLayout

状态：移除 dsv_group_view2；移除 iv_im_selected；移除 tv_tail_hint

### [chat_perform_cell_openingremarks](index.html#chat_perform_cell_openingremarks)

ConstraintLayout  · avatar_view / content_view

状态：未见显式分支，见属性与代码

### [chat_perform_cell_openingremarks_with_selection](index.html#chat_perform_cell_openingremarks_with_selection)

FrameLayout  · dsv_group_view / dsv_group_view2 / LinearLayout

状态：移除 dsv_group_view2；移除 iv_im_selected；移除 tv_tail_hint

### [chat_perform_cell_player_image_with_selection](index.html#chat_perform_cell_player_image_with_selection)

FrameLayout  · dsv_group_view / LinearLayout

状态：移除 iv_im_selected；移除 tv_tail_hint

### [chat_perform_cell_player_saying](index.html#chat_perform_cell_player_saying)

ConstraintLayout  · content_view

状态：未见显式分支，见属性与代码

### [chat_perform_cell_player_saying_image](index.html#chat_perform_cell_player_saying_image)

ConstraintLayout  · input_send_img_container

状态：未见显式分支，见属性与代码

### [chat_perform_cell_player_with_selection](index.html#chat_perform_cell_player_with_selection)

FrameLayout  · dsv_group_view / LinearLayout

状态：移除 iv_im_selected；移除 tv_tail_hint

### [chat_perform_cell_summary](index.html#chat_perform_cell_summary)

RoundConstraintLayout  · layout_introduction_v2

状态：未见显式分支，见属性与代码

### [chat_perform_cell_summary_with_selection](index.html#chat_perform_cell_summary_with_selection)

FrameLayout  · dsv_group_view / LinearLayout

状态：移除 iv_im_selected；移除 tv_tail_hint

### [chat_perform_fragment_background_layout](index.html#chat_perform_fragment_background_layout)

ConstraintLayout  · view_bg / background_layout / iv_full_mask / top_mask / iv_ending_mask / iv_tachie / tv_ai_risk_tips / view_story_ending_card / ll_bottom_mask

状态：移除 iv_full_mask；移除 iv_ending_mask；移除 view_story_ending_card；移除 ll_bottom_mask

### [chat_perform_im_chat_ending_item_layout](index.html#chat_perform_im_chat_ending_item_layout)

ConstraintLayout  · ll_im_bg / ending_content

状态：未见显式分支，见属性与代码

### [chat_perform_im_chat_target_item_layout](index.html#chat_perform_im_chat_target_item_layout)

FrameLayout  · message_top / cv_message

状态：未见显式分支，见属性与代码

### [chat_perform_im_npc_item_layout](index.html#chat_perform_im_npc_item_layout)

ConstraintLayout  · avatar / message_top / chat_name / iv_name_tail / name_wrap_corner / cv_message

状态：未见显式分支，见属性与代码

### [chat_perform_im_placeholder_item_layout](index.html#chat_perform_im_placeholder_item_layout)

FrameLayout  · tip_wrap

状态：未见显式分支，见属性与代码

### [chat_perform_im_player_item_layout](index.html#chat_perform_im_player_item_layout)

ConstraintLayout  · top_placeholder / message_top / name_wrap / name_wrap_corner / msg_card_view

状态：未见显式分支，见属性与代码

### [chat_perform_im_root_layout](index.html#chat_perform_im_root_layout)

merge vertical · smart_refresh_layout

状态：未见显式分支，见属性与代码

### [chat_perform_im_summary_item_layout](index.html#chat_perform_im_summary_item_layout)

ConstraintLayout  · chat_perform_layout_conversation_title

状态：未见显式分支，见属性与代码

### [chat_perform_layout_conversation_title](index.html#chat_perform_layout_conversation_title)

merge  · GradientView / iv_conversation_title / tv_conversation_title / top_border / bottom_border

状态：未见显式分支，见属性与代码

### [chat_perform_layout_edit_title](index.html#chat_perform_layout_edit_title)

ConstraintLayout vertical · view_top / rl_edit_container

状态：未见显式分支，见属性与代码

### [chat_perform_layout_image_error](index.html#chat_perform_layout_image_error)

merge  · tv_error_tips / iv_error_tips

状态：未见显式分支，见属性与代码

### [chat_perform_layout_share_activity](index.html#chat_perform_layout_share_activity)

FrameLayout vertical · fcv_share_fragment

状态：未见显式分支，见属性与代码

### [chat_perform_layout_share_fragment](index.html#chat_perform_layout_share_fragment)

ConstraintLayout vertical · layout_background / ll_toolbar_with_anim / new_navigation_bar / im_list / story_info_bar / ll_btns / select_below_view

状态：移除 btn_share_cvs；移除 ll_btns_space；移除 btn_share_video

### [chat_perform_layout_share_info_bar](index.html#chat_perform_layout_share_info_bar)

LinearLayout vertical · title_bar / sec_view

状态：未见显式分支，见属性与代码

### [chat_perform_new_brief_layout](index.html#chat_perform_new_brief_layout)

merge  · line_left / line_right / mask_layer / brief_txt

状态：未见显式分支，见属性与代码

### [chat_perform_new_goal_layout](index.html#chat_perform_new_goal_layout)

merge  · space_top / bcg_middle / bcg_left / bcg_right / iv_icon / tv_goal

状态：未见显式分支，见属性与代码

### [chat_perform_share_im_list](index.html#chat_perform_share_im_list)

merge  · smart_refresh_layout

状态：未见显式分支，见属性与代码

### [chat_perform_widget_im_avatar](index.html#chat_perform_widget_im_avatar)

SimpleDraweeView  · 

状态：未见显式分支，见属性与代码

### [chat_perform_widget_im_list](index.html#chat_perform_widget_im_list)

PerformIMList  · 

状态：未见显式分支，见属性与代码

### [chat_perform_widget_im_receive_content](index.html#chat_perform_widget_im_receive_content)

LinearLayout vertical · name_wrap / ll_npc_bubble

状态：移除 name_wrap；移除 name_wrap_corner；移除 ll_modified_tips；移除 ll_continue

### [chat_perform_widget_im_send_content](index.html#chat_perform_widget_im_send_content)

LinearLayout vertical · tv_player_saying

状态：未见显式分支，见属性与代码

### [chat_perform_widget_select_below](index.html#chat_perform_widget_select_below)

FrameLayout  · DashedLine / cv_select_below

状态：未见显式分支，见属性与代码

### [chat_perform_widget_spannable_string_content](index.html#chat_perform_widget_spannable_string_content)

LinearLayout vertical · rl_bubble

状态：未见显式分支，见属性与代码

### [chat_share_activity_dialogue_video_sharing](index.html#chat_share_activity_dialogue_video_sharing)

ConstraintLayout  · fl_container / iv_back / progress_view

状态：移除 iv_tmp_video_play；移除 progress_view

### [chat_share_activity_opening_remark_video_sharing](index.html#chat_share_activity_opening_remark_video_sharing)

ConstraintLayout  · new_navigation_bar / fl_container / progress_view

状态：移除 progress_view

### [chat_share_choose_item_view](index.html#chat_share_choose_item_view)

merge  · img / tag / type_tag / title

状态：移除 tag

### [chat_share_long_img_share_dialog](index.html#chat_share_long_img_share_dialog)

ConstraintLayout  · share_img_preview / share_panel_container

状态：未见显式分支，见属性与代码

### [chat_share_media_type_choose_dialog_layout](index.html#chat_share_media_type_choose_dialog_layout)

RoundConstraintLayout  · title / close / choose_type_layout

状态：未见显式分支，见属性与代码

### [chat_share_view_video_task_progress](index.html#chat_share_view_video_task_progress)

merge  · progress_bar / tv_progress / tv_hint / iv_close

状态：未见显式分支，见属性与代码

### [collaborate_photo_gen_img_activity](index.html#collaborate_photo_gen_img_activity)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [comment_growth_tag_dialog](index.html#comment_growth_tag_dialog)

RoundConstraintLayout  · iv_close / iv_stage / tv_title / tv_content / ll_rules_wrapper

状态：未见显式分支，见属性与代码

### [comment_input_dialog](index.html#comment_input_dialog)

LinearLayout vertical · view_bottom_shadow / fl_input_wrapper / view_keyboard_placeholder

状态：移除 img_comment_send

### [comment_item_actions_dialog_layout](index.html#comment_item_actions_dialog_layout)

RoundConstraintLayout  · rv_action_list / btn_cancel / TextView

状态：未见显式分支，见属性与代码

### [comment_layout_comment_disable_view](index.html#comment_layout_comment_disable_view)

LinearLayout vertical · ImageView / TextView / TextView / btn_open_comment

状态：未见显式分支，见属性与代码

### [comment_list_child_item_layout](index.html#comment_list_child_item_layout)

ConstraintLayout  · img_header / tv_name / view_like_wapper / tv_content / tv_send_time / tv_location / tv_reply

状态：未见显式分支，见属性与代码

### [comment_list_expand_collapse_item_layout](index.html#comment_list_expand_collapse_item_layout)

ConstraintLayout  · space_start / ll_expand / ll_collapse / ll_loading

状态：移除 ll_expand；移除 ll_loading

### [comment_list_item_layout](index.html#comment_list_item_layout)

ConstraintLayout  · img_header / tv_name / view_like_wapper / tv_content / tv_send_time / tv_location / tv_reply

状态：未见显式分支，见属性与代码

### [comment_list_item_like_layout](index.html#comment_list_item_like_layout)

merge  · img_like_icon / lottie_like_anim / tv_like_size

状态：移除 lottie_like_anim

### [comment_list_refresh_footer](index.html#comment_list_refresh_footer)

merge  · err_view / loading_view

状态：未见显式分支，见属性与代码

### [comment_loading_layout](index.html#comment_loading_layout)

merge  · view_with_bg / view_without_bg

状态：移除 view_with_bg；移除 view_without_bg

### [comment_panel_layout](index.html#comment_panel_layout)

FrameLayout  · root_container

状态：移除 ll_empty_view；移除 comment_disable_view

### [commercial_common_biz_pay_error_noti_layout](index.html#commercial_common_biz_pay_error_noti_layout)

merge  · tv_limit_msg / ll_click_btn_wrapper

状态：移除 ll_click_btn_wrapper

### [commercial_common_biz_quota_available_button](index.html#commercial_common_biz_quota_available_button)

UIRoundCornerFrameLayout  · LinearLayout / tv_corner_tips

状态：未见显式分支，见属性与代码

### [commercial_common_biz_quota_available_dialog_layout](index.html#commercial_common_biz_quota_available_dialog_layout)

UIRoundCornerConstraintLayout  · svv_background_pic / LinearLayout / iv_close

状态：未见显式分支，见属性与代码

### [commercial_common_biz_quota_unavailable_button](index.html#commercial_common_biz_quota_unavailable_button)

UIRoundCornerFrameLayout  · LinearLayout / tv_corner_tips

状态：未见显式分支，见属性与代码

### [commercial_common_biz_quota_unavailable_dialog_layout](index.html#commercial_common_biz_quota_unavailable_dialog_layout)

UIRoundCornerConstraintLayout  · svv_background_pic / LinearLayout / iv_close

状态：未见显式分支，见属性与代码

### [common_loading_btn_layout](index.html#common_loading_btn_layout)

merge  · tv_text / loadingBtn

状态：未见显式分支，见属性与代码

### [common_recent_remove_pop_win](index.html#common_recent_remove_pop_win)

FrameLayout  · ll_content_wrapper

状态：未见显式分支，见属性与代码

### [components_common_biz_edit_photo_viewer_dialog_layout](index.html#components_common_biz_edit_photo_viewer_dialog_layout)

FrameLayout  · tv_ai_risk_tips / toolbar_mask / toolbar / FrameLayout / bottom_container_ly

状态：移除 tv_regen_photo；移除 tv_action；移除 rll_download；移除 iv_edt_img；移除 iv_more；btn_check_radio 状态表 @drawable/components_common_biz_bg_pic_style_radio_button；移除 tv_set_chat_layout；移除 loadingProcess

### [components_common_biz_gen_img_card](index.html#components_common_biz_gen_img_card)

UIRoundCornerConstraintLayout  · sd_picture / tv_risk_tips / fl_expand_layout / errTipsLayout / loadingPercentLayout

状态：移除 tv_risk_tips；移除 errTipsLayout；移除 loadingPercentLayout

### [components_common_biz_gen_img_fragment](index.html#components_common_biz_gen_img_fragment)

ConstraintLayout  · sdv_bg / View / st_toolbar / vp_switcher / load_state / ll_btns

状态：移除 ll_btns；移除 loading_progress

### [components_common_biz_image_view_item](index.html#components_common_biz_image_view_item)

FrameLayout  · big_image_photo_view / tv_risk_tips / big_image_loading / big_image_retry_view

状态：移除 tv_risk_tips；移除 big_image_retry_view

### [components_common_biz_view_growth_bubble](index.html#components_common_biz_view_growth_bubble)

merge  · ll_growth_bubble_container

状态：移除 view_growth_divider；移除 tv_growth_extend；移除 iv_growth_next

### [components_common_video_item](index.html#components_common_video_item)

FrameLayout  · video_view

状态：未见显式分支，见属性与代码

### [create_voice_agreement_fragment](index.html#create_voice_agreement_fragment)

FrameLayout  · close_icon_img / RelativeLayout

状态：占位 gradient_bg

### [create_voice_container](index.html#create_voice_container)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [create_voice_fragment](index.html#create_voice_fragment)

FrameLayout  · close_icon_img / RelativeLayout

状态：移除 loading

### [dialog_account_data_communication](index.html#dialog_account_data_communication)

MaxHeightLinearLayout vertical · LinearLayout

状态：未见显式分支，见属性与代码

### [dialog_account_login_loading](index.html#dialog_account_login_loading)

ConstraintLayout  · CommonLoadingView

状态：未见显式分支，见属性与代码

### [dialog_cert_age_gate](index.html#dialog_cert_age_gate)

RoundLinearLayout vertical · RelativeLayout / tv_title / tv_content / rtv_adult / rtv_not_adult

状态：占位 close_icon

### [dialog_common_detail_charactor_item](index.html#dialog_common_detail_charactor_item)

ConstraintLayout  · img_avartar / img_im_icon / tv_name

状态：移除 img_im_icon

### [dialog_common_detail_story_item](index.html#dialog_common_detail_story_item)

ConstraintLayout  · View / storyCheckBox / img_avartar / tv_name / tv_introduction / ConstraintLayout / img_placeholder / tv_tag

状态：移除 storyCheckBox；storyCheckBox 状态表 @drawable/ui_trans_solid_checkbox；移除 creatorName

### [dialog_custom_view_age_gate](index.html#dialog_custom_view_age_gate)

LinearLayout vertical · dialog_title / privacy_policy_text

状态：未见显式分支，见属性与代码

### [dialog_dialogue_dislike_reason](index.html#dialog_dialogue_dislike_reason)

ConstraintLayout  · common_content / ll_edit / tv_desc / line

状态：移除 iv_delete；移除 tv_input_length；移除 tv_desc

### [dialog_feedback](index.html#dialog_feedback)

LinearLayout vertical · FrameLayout / tv_feedback_hit / btn_feedback_submit / btn_feedback_cancel

状态：未见显式分支，见属性与代码

### [dialog_game_item](index.html#dialog_game_item)

LinearLayout vertical · tv_text / vw_line

状态：未见显式分支，见属性与代码

### [dialog_game_load_saving](index.html#dialog_game_load_saving)

LinearLayout vertical · CommonLoadingView / tv_loading_content

状态：未见显式分支，见属性与代码

### [dialog_game_reload](index.html#dialog_game_reload)

RoundLinearLayout vertical · ll_items / tv_cancel

状态：未见显式分支，见属性与代码

### [dialog_loading](index.html#dialog_loading)

LinearLayout vertical · ProgressBar / tv_msg

状态：未见显式分支，见属性与代码

### [dialog_loading_v2](index.html#dialog_loading_v2)

RoundLinearLayout vertical · ProgressBar / tv_msg

状态：移除 tv_msg

### [dialog_new_age_gate](index.html#dialog_new_age_gate)

RoundLinearLayout vertical · TextView / privacy_policy_text / LinearLayout

状态：未见显式分支，见属性与代码

### [dialog_personal_info_protection](index.html#dialog_personal_info_protection)

FrameLayout  · LinearLayout / gradient_bg

状态：gradient_bg 状态表 @drawable/personal_info_protection_gradient_bg

### [dialog_personal_info_protection_ly](index.html#dialog_personal_info_protection_ly)

FrameLayout  · LinearLayout / gradient_bg

状态：gradient_bg 状态表 @drawable/personal_info_protection_gradient_bg

### [drama_dialog_drama_group_select](index.html#drama_dialog_drama_group_select)

RoundConstraintLayout vertical · ll_title_wrapper / rv_index / crl_layout

状态：未见显式分支，见属性与代码

### [drama_dialog_drama_group_select_episode_item](index.html#drama_dialog_drama_group_select_episode_item)

ConstraintLayout  · cl_episode_number / tv_title / ll_meta

状态：移除 lav_playing

### [drama_dialog_drama_group_select_index_item](index.html#drama_dialog_drama_group_select_index_item)

TextView  · 

状态：tv_index 状态表 @drawable/drama_group_select_index_bg

### [drama_dialog_drama_group_select_interactive_episode_item](index.html#drama_dialog_drama_group_select_interactive_episode_item)

RoundConstraintLayout  · cl_cover / tv_episode_number / tv_title / tv_choose

状态：占位 iv_cover；占位 view_cover_mask；移除 iv_lock；移除 lav_playing；移除 tv_choose

### [drama_dialog_drama_selection](index.html#drama_dialog_drama_selection)

RoundConstraintLayout vertical · ll_title_wrapper / crl_layout

状态：未见显式分支，见属性与代码

### [drama_dialog_drama_selection_item_layout](index.html#drama_dialog_drama_selection_item_layout)

EpisodeSelectionItemLayout  · 

状态：未见显式分支，见属性与代码

### [drama_fragment_container_play](index.html#drama_fragment_container_play)

ConstraintLayout  · simple_media_view / video_bottom_corner_mask

状态：未见显式分支，见属性与代码

### [drama_fragment_container_root](index.html#drama_fragment_container_root)

FrameLayout  · video_container / interactive_container / load_state_view / bottom_action_area

状态：移除 interactive_container；移除 load_state_view

### [drama_fragment_single_page](index.html#drama_fragment_single_page)

FrameLayout  · new_navigation_bar / fragment_container / like_animation_layout

状态：未见显式分支，见属性与代码

### [drama_item_interactive_branch_video](index.html#drama_item_interactive_branch_video)

FrameLayout  · option_text

状态：未见显式分支，见属性与代码

### [drama_item_interactive_direction](index.html#drama_item_interactive_direction)

FrameLayout  · LinearLayout

状态：移除 lock_icon

### [drama_item_interactive_preview_direction](index.html#drama_item_interactive_preview_direction)

LinearLayout vertical · direction_label / direction_text

状态：未见显式分支，见属性与代码

### [drama_item_interactive_relay_option](index.html#drama_item_interactive_relay_option)

FrameLayout  · LinearLayout / relay_card_tag / relay_loading

状态：移除 relay_option_progress；移除 relay_edit_icon；移除 relay_card_tag；移除 relay_loading

### [drama_layout_go_chat](index.html#drama_layout_go_chat)

ConstraintLayout  · chat_background / chat_mask / iv_chat_icon / tv_chat_text

状态：移除 ConstraintLayout

### [drama_layout_interactive](index.html#drama_layout_interactive)

FrameLayout  · preview_branch_radial_overlay / relay_tail_overlay / preview_widget_container / relay_tail_widget_container / branch_widget_container / branch_video_widget_container / branch_video_end_widget_container

状态：移除 FrameLayout；移除 preview_branch_radial_overlay；移除 relay_tail_overlay；移除 preview_widget_container；移除 relay_tail_widget_container；移除 branch_widget_container；移除 branch_video_widget_container；移除 branch_video_end_widget_container

### [drama_layout_interactive_branch](index.html#drama_layout_interactive_branch)

ConstraintLayout  · LinearLayout

状态：未见显式分支，见属性与代码

### [drama_layout_interactive_branch_video](index.html#drama_layout_interactive_branch_video)

ConstraintLayout  · branch_video_title / branch_video_list

状态：未见显式分支，见属性与代码

### [drama_layout_interactive_branch_video_end](index.html#drama_layout_interactive_branch_video_end)

DramaEndingGestureLayout  · branch_video_end_top_light / branch_video_end_card / branch_video_end_decoration / branch_video_end_foreground

状态：透明度 View 0.5；透明度 View 0.5；透明度 View 0.5；透明度 View 0.5；移除 branch_video_end_mark_top；透明度 branch_video_end_description 0.55

### [drama_layout_interactive_preview](index.html#drama_layout_interactive_preview)

ConstraintLayout  · LinearLayout

状态：未见显式分支，见属性与代码

### [drama_layout_interactive_relay_tail](index.html#drama_layout_interactive_relay_tail)

DramaRelayTailLayout  · relay_content

状态：移除 relay_title；移除 relay_footer；移除 relay_footer_hint；移除 relay_footer_divider；移除 relay_footer_link；移除 relay_footer_link_text

### [drama_layout_root_bottom_action_area](index.html#drama_layout_root_bottom_action_area)

ConstraintLayout  · danmaku_content_bottom_anchor / story_info_bar / danmaku_bottom_input_container

状态：移除 danmaku_bottom_input_container

### [drama_layout_root_bottom_video_tool_bar_with_feed](index.html#drama_layout_root_bottom_video_tool_bar_with_feed)

merge  · video_too_bar

状态：延迟 ll_video_time_wrapper_stub；占位 tv_countdown；延迟 go_chat_entry_stub

### [drama_layout_root_bottom_video_tool_bar_with_secondary](index.html#drama_layout_root_bottom_video_tool_bar_with_secondary)

merge  · video_too_bar

状态：移除 ll_video_time_wrapper；占位 tv_countdown；移除 go_chat_entry

### [drama_layout_video_story_source_anchor](index.html#drama_layout_video_story_source_anchor)

ConstraintLayout  · fl_source_icon_container / tv_source

状态：移除 tv_source_emoji

### [drama_layout_video_time_wrapper](index.html#drama_layout_video_time_wrapper)

LinearLayout horizontal · current_time_tv / highlight_tag_dot / total_time_tv

状态：移除 LinearLayout

### [dynamic_card_common_biz_layout_container_receive](index.html#dynamic_card_common_biz_layout_container_receive)

ConstraintLayout  · avatar_view / message_status_area / card_container

状态：移除 avatar_view；延迟 message_status_area

### [dynamic_card_common_biz_layout_container_send](index.html#dynamic_card_common_biz_layout_container_send)

ConstraintLayout  · message_status_area / card_layout

状态：延迟 message_status_area

### [feed_component_layout_viewpager_container](index.html#feed_component_layout_viewpager_container)

merge  · viewstub_global_loading / viewstub_empty / viewstub_error / refresh_layout

状态：延迟 viewstub_global_loading；延迟 viewstub_empty；延迟 viewstub_error

### [fragment_ads_bot_chat_avg](index.html#fragment_ads_bot_chat_avg)

ConstraintLayout  · layout_introduction / ll_bubble_contain / ll_ad_card_container

状态：移除 layout_introduction；移除 fl_feed_wrapper

### [fragment_ads_bot_game_view](index.html#fragment_ads_bot_game_view)

TouchHookFrameLayout  · fragment_container_background / ll_bottom_mask / bot_gesture_layout / fragment_container_debug_panel / loading_view

状态：移除 layout_tips_state；移除 fragment_container_debug_panel；移除 loading_view

### [fragment_background](index.html#fragment_background)

ConstraintLayout  · background_layout / iv_full_mask / top_mask / tv_ai_risk_tips

状态：移除 iv_full_mask

### [fragment_bot_game_view](index.html#fragment_bot_game_view)

TouchHookFrameLayout  · fragment_container_background / shadow_view_container / im_background / ll_bottom_mask / bot_gesture_layout / story_heart_stub / fragment_container_foreground / fragment_container_debug_panel / loading_view / dialogue_snapshot_float_slot

状态：移除 shadow_view_container；移除 im_background；移除 layout_tips_state；移除 expanded_status_host；延迟 story_heart_stub；移除 fragment_container_debug_panel；移除 loading_view；移除 dialogue_snapshot_float_slot

### [fragment_bot_game_view_feed_light](index.html#fragment_bot_game_view_feed_light)

TouchHookFrameLayout  · fragment_container_background / shadow_view_container / im_background / ll_bottom_mask / bot_gesture_layout / story_heart_stub / fragment_container_foreground / fragment_container_debug_panel / loading_view / dialogue_snapshot_float_slot

状态：移除 shadow_view_container；移除 im_background；移除 layout_tips_state；移除 expanded_status_host；延迟 story_heart_stub；移除 fragment_container_debug_panel；移除 loading_view；移除 dialogue_snapshot_float_slot

### [fragment_bot_real_time_call](index.html#fragment_bot_real_time_call)

ConstraintLayout  · iv_pic / top_mask / tv_ai_risk_tips / new_navigation_bar / iv_bg / astv_chat / ll_audio_operation_wrapper

状态：占位 ave_realtime_audio_data；移除 tv_interrupt

### [fragment_bot_replay_dialog](index.html#fragment_bot_replay_dialog)

MaxHeightLinearLayout vertical · RoundLinearLayout / btn_cancel

状态：未见显式分支，见属性与代码

### [fragment_chat_replay_dialog](index.html#fragment_chat_replay_dialog)

MaxHeightLinearLayout vertical · RoundLinearLayout / btn_cancel

状态：移除 tv_back_to_prev_point

### [fragment_country_picker](index.html#fragment_country_picker)

ConstraintLayout  · new_navigation_bar / LinearLayout

状态：未见显式分支，见属性与代码

### [fragment_country_picker_header](index.html#fragment_country_picker_header)

ConstraintLayout  · 

状态：未见显式分支，见属性与代码

### [fragment_country_picker_item](index.html#fragment_country_picker_item)

ConstraintLayout  · country_name / country_code / divider

状态：ConstraintLayout 状态表 @drawable/bg_account_button_country_code

### [fragment_debug_chat](index.html#fragment_debug_chat)

ConstraintLayout  · content

状态：未见显式分支，见属性与代码

### [fragment_dislike_feedback_dialog](index.html#fragment_dislike_feedback_dialog)

RoundConstraintLayout  · tv_title / iv_close / scroll_view / tv_post / view_bottom_mask / view_top_mask

状态：未见显式分支，见属性与代码

### [fragment_feed_item_card](index.html#fragment_feed_item_card)

LinearLayout vertical · CardView / View

状态：未见显式分支，见属性与代码

### [fragment_fullscreen_ads_bot_game_view](index.html#fragment_fullscreen_ads_bot_game_view)

TouchHookFrameLayout  · full_screen_ads_wrapper / ad_lock_wrapper

状态：未见显式分支，见属性与代码

### [fragment_history](index.html#fragment_history)

ConstraintLayout  · fl_loading / new_navigation_bar / ConstraintLayout / ll_error

状态：移除 fl_loading；移除 ll_error

### [fragment_history_list](index.html#fragment_history_list)

FrameLayout  · ConstraintLayout / fl_center_loading

状态：移除 fl_center_loading

### [fragment_like_chat](index.html#fragment_like_chat)

ConstraintLayout  · refreshlayout / load_state_view

状态：未见显式分支，见属性与代码

### [fragment_login_center](index.html#fragment_login_center)

ConstraintLayout  · new_navigation_bar / LinearLayout / ll_login_button_container / other_phone_login_button / ll_policy_and_feedback

状态：移除 login_top_note；移除 other_phone_login_button；select_privacy_circle_view 状态表 @drawable/login_select_circle_view

### [fragment_login_center_button_item](index.html#fragment_login_center_button_item)

FrameLayout  · btn_login

状态：未见显式分支，见属性与代码

### [fragment_longpress_feedback_dialog](index.html#fragment_longpress_feedback_dialog)

RoundConstraintLayout  · tv_title / tv_sec_title / iv_close / list_view / tv_post / view_bottom_mask / view_top_mask

状态：未见显式分支，见属性与代码

### [fragment_main_bot_avg](index.html#fragment_main_bot_avg)

BottomScrollView  · scroll_content

状态：移除 tv_countdown_text；移除 tv_message_tips；移除 layout_introduction

### [fragment_main_bot_game_root](index.html#fragment_main_bot_game_root)

TouchHookFrameLayout  · fragment_container_background / im_background / ll_bottom_mask / bot_gesture_layout / fragment_container_debug_panel / loading_view

状态：移除 im_background；移除 layout_tips_state；移除 fragment_container_debug_panel；移除 loading_view

### [fragment_main_bot_im](index.html#fragment_main_bot_im)

ConstraintLayout  · chat_list / it_mask

状态：移除 it_mask

### [fragment_model_training_settings](index.html#fragment_model_training_settings)

LinearLayout vertical · new_navigation_bar / scroll_view

状态：移除 ust_model_training_content

### [fragment_onekey_login](index.html#fragment_onekey_login)

ConstraintLayout  · new_navigation_bar / tv_number_label / tv_number / tv_operator / rcv_login_button / ll_private_policy / ll_other_login_channel_wrapper

状态：select_privacy_circle_view 状态表 @drawable/login_select_circle_view

### [fragment_phone_number](index.html#fragment_phone_number)

ConstraintLayout  · new_navigation_bar / tv_title / tv_subtitle / ll_phone_number / iv_clear / tv_tips / button_send / recycler_view_third_party_login / lottie_view

状态：占位 iv_clear；禁用 button_send；占位 lottie_view

### [fragment_recent](index.html#fragment_recent)

ConstraintLayout vertical · layout_toolbar / view_pager / empty_creator_tips

状态：延迟 empty_creator_tips

### [fragment_recent_chat](index.html#fragment_recent_chat)

ConstraintLayout vertical · refreshlayout / load_state_view

状态：未见显式分支，见属性与代码

### [fragment_setting_about](index.html#fragment_setting_about)

LinearLayout vertical · new_navigation_bar / rv_about

状态：未见显式分支，见属性与代码

### [fragment_setting_account](index.html#fragment_setting_account)

LinearLayout vertical · new_navigation_bar / rv_settings

状态：未见显式分支，见属性与代码

### [fragment_setting_center](index.html#fragment_setting_center)

LinearLayout vertical · new_navigation_bar / rv_settings

状态：未见显式分支，见属性与代码

### [fragment_setting_privacy](index.html#fragment_setting_privacy)

LinearLayout vertical · new_navigation_bar / scroll_view

状态：tv_clipboard_title 状态表 @drawable/item_selector；移除 cv_personalization_switcher；itv_personalization_service 状态表 @drawable/item_selector；移除 ust_personalization_service_content；itv_model_training_settings 状态表 @drawable/item_selector；cv_blockList 状态表 @drawable/item_selector；cv_systemPermission 状态表 @drawable/item_selector

### [fragment_single_page_innerflow_item_card](index.html#fragment_single_page_innerflow_item_card)

FragmentContainerView  · 

状态：未见显式分支，见属性与代码

### [fragment_verification_code](index.html#fragment_verification_code)

ConstraintLayout  · new_navigation_bar / tv_title / tv_subtitle / edit_verification_code / tv_tips / tv_count_down / button_login / recycler_view_third_party_login / lottie_view

状态：tv_count_down 状态表 @drawable/resend_text_color；禁用 button_login；占位 lottie_view

### [fragment_video_preview_layout](index.html#fragment_video_preview_layout)

ConstraintLayout  · toolbar_mask / toolbar / LinearLayout / bottom_action_area

状态：移除 loadingProcess

### [fragment_web](index.html#fragment_web)

ConstraintLayout  · contentLayout / webLoadState / loadingView

状态：未见显式分支，见属性与代码

### [fragment_whole_story_intro](index.html#fragment_whole_story_intro)

RoundLinearLayout vertical · title / avatar_container / tv_content

状态：移除 title；移除 avatar_container

### [game_activity_reply](index.html#game_activity_reply)

ConstraintLayout  · sdv_background / new_navigation_bar / content_root / load_state

状态：未见显式分支，见属性与代码

### [game_anchor_common_biz_detail_card](index.html#game_anchor_common_biz_detail_card)

ConstraintLayout horizontal · fl_icon / tv_detail_card_content / ll_button

状态：未见显式分支，见属性与代码

### [game_anchor_common_biz_feed_card](index.html#game_anchor_common_biz_feed_card)

RoundLinearLayout  · fl_icon / tv_feed_card_prefix / diver_feed_card_prefix / tv_feed_card_content / diver_feed_card_suffix / tv_feed_card_suffix

状态：移除 diver_feed_card_suffix；移除 tv_feed_card_suffix

### [game_anchor_common_biz_old_template_card](index.html#game_anchor_common_biz_old_template_card)

RoundLinearLayout  · fl_icon / tv_feed_card_prefix / diver_feed_card_prefix / tv_feed_card_content

状态：未见显式分支，见属性与代码

### [game_anchor_common_biz_story_target](index.html#game_anchor_common_biz_story_target)

ConstraintLayout  · story_target_icon / story_target_desc_shrink / story_target_desc_expanded / story_target_countdown_divider / story_target_countdown / story_target_toggle_btn

状态：移除 story_target_desc_shrink；移除 story_target_desc_expanded；透明度 story_target_desc_expanded 0.0；移除 story_target_countdown_divider；移除 story_target_countdown；移除 story_target_toggle_btn

### [game_anchor_common_icon_one_text_card](index.html#game_anchor_common_icon_one_text_card)

RoundLinearLayout  · rl_main_icon / tv_main_content

状态：未见显式分支，见属性与代码

### [game_bot_options_layout](index.html#game_bot_options_layout)

OptionsListView  · 

状态：未见显式分支，见属性与代码

### [game_bot_view_game_avg_ending_card_layout](index.html#game_bot_view_game_avg_ending_card_layout)

ConstraintLayout  · fl_avg_bg

状态：移除 ll_content_wrapper

### [game_bot_view_game_im_ending_card_layout](index.html#game_bot_view_game_im_ending_card_layout)

ConstraintLayout  · ll_im_bg / ll_content_wrapper

状态：未见显式分支，见属性与代码

### [game_common_activity_base_inner_flow](index.html#game_common_activity_base_inner_flow)

FrameLayout  · slide_scroll_view_pager

状态：未见显式分支，见属性与代码

### [game_common_activity_image_generate_detail](index.html#game_common_activity_image_generate_detail)

ConstraintLayout  · new_navigation_bar / iv_loading / tv_loading_percent / sdv / ll_ai_watermark / tv_title / tv_detail

状态：占位 iv_loading；占位 tv_loading_percent；占位 sdv；占位 ll_ai_watermark；占位 tv_title；占位 tv_detail

### [game_common_album_dialog](index.html#game_common_album_dialog)

LinearLayout vertical · 

状态：未见显式分支，见属性与代码

### [game_common_avg_reused_conv_common_bubble_layout](index.html#game_common_avg_reused_conv_common_bubble_layout)

merge  · bubble_container / name_line_start / name_line_end / name / ll_continue

状态：移除 click_tips_mask_layer_text；移除 ll_continue

### [game_common_avg_reused_npc_item_layout](index.html#game_common_avg_reused_npc_item_layout)

merge  · chat_name / cv_message / iv_message_status / iv_name_tail / name_wrap_corner

状态：移除 click_tips_mask_layer_text；移除 ll_continue；移除 iv_message_status

### [game_common_base_panel_layout](index.html#game_common_base_panel_layout)

ConstraintLayout  · view_top_bg / img_bot_portrait / companion_space_video_player / view_top_shadow / tv_ai_risk_tips / view_bottom_shadow / view_below_shadow / top_bar_host / cl_content / fl_bottom_container / ai_generated_watermark_guest

状态：移除 companion_space_video_player；移除 tv_ai_risk_tips；移除 cl_companion_space_entry；移除 growth_character_state_layout；移除 fl_growth_bubble_host；移除 character_state_layout；移除 fl_bottom_container；占位 ai_generated_watermark_guest

### [game_common_base_portrait_bg_layout](index.html#game_common_base_portrait_bg_layout)

ConstraintLayout  · img_bot_portrait / top_shadow_black / ll_shadow_wrapper / new_navigation_bar / cl_memory_content

状态：未见显式分支，见属性与代码

### [game_common_bot_item_call_tips](index.html#game_common_bot_item_call_tips)

ConstraintLayout  · tip_wrap / bottom_padding

状态：移除 bottom_padding

### [game_common_bottom_action_item_view](index.html#game_common_bottom_action_item_view)

RelativeLayout vertical · img_icon / tv_title / red_dot_view

状态：移除 red_dot_view

### [game_common_character_item_layout](index.html#game_common_character_item_layout)

LinearLayout vertical · fl_avartar_wrapper / tv_name

状态：view_selelct_bg 状态表 @drawable/game_common_character_avartar_bg

### [game_common_character_list_dialog](index.html#game_common_character_list_dialog)

RoundConstraintLayout vertical · ll_title_wrapper / crl_layout

状态：未见显式分支，见属性与代码

### [game_common_character_list_item_layout](index.html#game_common_character_list_item_layout)

LinearLayout horizontal · iv_avatar / LinearLayout / btn_chat

状态：未见显式分支，见属性与代码

### [game_common_chat_item_bottombar](index.html#game_common_chat_item_bottombar)

RoundIconBarView horizontal · bar_regenerate_icon / bar_inspiration_icon

状态：移除 bar_regenerate_icon；移除 bar_inspiration_icon

### [game_common_chatmodel_selected_dialog_layout](index.html#game_common_chatmodel_selected_dialog_layout)

RoundLinearLayout vertical · new_navigation_bar / rv_model_list

状态：未见显式分支，见属性与代码

### [game_common_chatmodel_selected_item_layout](index.html#game_common_chatmodel_selected_item_layout)

RelativeLayout vertical · ll_title_wrapper / tv_sub_title / img_selected

状态：移除 tv_beta_tag；移除 tv_cost_tag；移除 ll_badge；移除 img_vip_before_badge；img_selected 状态表 @drawable/game_common_chat_model_choose_icon

### [game_common_chatmodel_vip_entrance_item_layout](index.html#game_common_chatmodel_vip_entrance_item_layout)

FrameLayout vertical · RelativeLayout

状态：未见显式分支，见属性与代码

### [game_common_conversation_list_dialog_footer](index.html#game_common_conversation_list_dialog_footer)

merge  · LinearLayout

状态：未见显式分支，见属性与代码

### [game_common_conversation_panel_content_layout](index.html#game_common_conversation_panel_content_layout)

LinearLayout vertical · original_story_area / view_bottom_margin

状态：未见显式分支，见属性与代码

### [game_common_custom_title_view_layout](index.html#game_common_custom_title_view_layout)

merge  · tv_title / img_arrow_next / tv_sub_title / tv_all / red_dot_view

状态：移除 tv_all；移除 red_dot_view

### [game_common_dialog_debug_chapter_panel](index.html#game_common_dialog_debug_chapter_panel)

RoundLinearLayout vertical · TextView / TextView / rv

状态：未见显式分支，见属性与代码

### [game_common_empty_loading_widget_layout](index.html#game_common_empty_loading_widget_layout)

FrameLayout  · RoundFrameLayout / sweep_light_view

状态：未见显式分支，见属性与代码

### [game_common_feed_ad_card](index.html#game_common_feed_ad_card)

FrameLayout  · fl_retry_container / fl_ad_container

状态：移除 fl_retry_container

### [game_common_form_story_card_view](index.html#game_common_form_story_card_view)

merge  · sdv_cover / tv_story_name / tv_introduction / tv_creator_name / tv_played

状态：未见显式分支，见属性与代码

### [game_common_fragment_base_inner_flow](index.html#game_common_fragment_base_inner_flow)

TouchHookFrameLayout  · inner_flow_view_pager / top_bar_host / input_view / like_animation_layout

状态：未见显式分支，见属性与代码

### [game_common_fragment_conversation_list_bottom_dialog](index.html#game_common_fragment_conversation_list_bottom_dialog)

RoundConstraintLayout  · view_top_background / view_bottom_background / tv_title / iv_close / common_refresh_layout / common_add

状态：未见显式分支，见属性与代码

### [game_common_fragment_dialog_style](index.html#game_common_fragment_dialog_style)

RoundConstraintLayout  · new_navigation_bar / lottie_loading / layout_error / layout_normal

状态：移除 lottie_loading；移除 layout_error；移除 layout_normal

### [game_common_game_container](index.html#game_common_game_container)

FrameLayout  · content

状态：未见显式分支，见属性与代码

### [game_common_header_item_placeholder_chat](index.html#game_common_header_item_placeholder_chat)

ConstraintLayout  · tip_wrap

状态：未见显式分支，见属性与代码

### [game_common_history_item_layout](index.html#game_common_history_item_layout)

FrameLayout  · ConstraintLayout

状态：移除 img_loading_view

### [game_common_im_item_new_npc](index.html#game_common_im_item_new_npc)

ConstraintLayout vertical · iv_selected / rl_content / icon_like_lottie / icon_message_error / icon_inspiration / bubble_barrier / bot_bottom_bar / fl_message_hint_area

状态：移除 iv_selected；移除 link_view；移除 markdown_saying_container；移除 icon_like_lottie；移除 icon_message_error；移除 icon_inspiration；移除 bot_bottom_bar；移除 fl_message_hint_area；移除 inspiration_view

### [game_common_image_input_container](index.html#game_common_image_input_container)

merge  · iv_image / pb_loading / iv_delete

状态：移除 pb_loading

### [game_common_image_msg_item](index.html#game_common_image_msg_item)

merge  · input_send_img / input_send_shim / input_send_content

状态：未见显式分支，见属性与代码

### [game_common_include_style_error](index.html#game_common_include_style_error)

LinearLayout vertical · iv_error_icon / tv_error_title / tv_error_subtitle / btn_retry

状态：未见显式分支，见属性与代码

### [game_common_include_style_normal](index.html#game_common_include_style_normal)

LinearLayout vertical · fl_option_list / fl_slider_widget / btn_done

状态：移除 fl_option_list

### [game_common_item_chat_ending](index.html#game_common_item_chat_ending)

LinearLayout vertical · View / game_card_view

状态：未见显式分支，见属性与代码

### [game_common_item_image_player_chat](index.html#game_common_item_image_player_chat)

ConstraintLayout  · iv_selected / ll_content

状态：移除 iv_selected；移除 icon_message_error；移除 send_img_loading

### [game_common_item_option_layout](index.html#game_common_item_option_layout)

merge  · option_layout_mask / tv_title

状态：未见显式分支，见属性与代码

### [game_common_item_player_chat](index.html#game_common_item_player_chat)

ConstraintLayout  · fl_selected_content / ll_content / dialogue_snapshot_media_slot

状态：移除 fl_selected_content；移除 iv_selected；移除 icon_message_error；延迟 dialogue_snapshot_media_slot

### [game_common_item_setting_update](index.html#game_common_item_setting_update)

ConstraintLayout  · tip_wrap

状态：未见显式分支，见属性与代码

### [game_common_item_simple_tips](index.html#game_common_item_simple_tips)

ConstraintLayout  · message_tips_container

状态：未见显式分支，见属性与代码

### [game_common_item_summary_chat](index.html#game_common_item_summary_chat)

ConstraintLayout vertical · LinearLayout

状态：移除 iv_selected

### [game_common_item_summary_with_avatar_chat](index.html#game_common_item_summary_with_avatar_chat)

ConstraintLayout vertical · view_item_bg / iv_im_selected / selected_placeholder / message_top / iv_selected / share_top_placeholder / ll_main_wrapper / share_bottom_placeholder

状态：移除 iv_im_selected；移除 selected_placeholder；移除 iv_selected；移除 share_top_placeholder；移除 share_bottom_placeholder

### [game_common_layout_asr_anim](index.html#game_common_layout_asr_anim)

merge vertical · tv_voice_hint / action_input_layout

状态：未见显式分支，见属性与代码

### [game_common_layout_audio_card_widget](index.html#game_common_layout_audio_card_widget)

ConstraintLayout  · avatar_view / audio_bar_layout / unread_dot / message_status_area / ll_bubble_content_container

状态：移除 avatar_view；移除 unread_dot；延迟 message_status_area；移除 ll_bubble_content_container

### [game_common_layout_author_area](index.html#game_common_layout_author_area)

ConstraintLayout  · sdv_author_avatar / tv_author_name / barrier_right / iv_arrow_action / button_follow

状态：未见显式分支，见属性与代码

### [game_common_layout_chat_chard_content_link_area](index.html#game_common_layout_chat_chard_content_link_area)

BubbleLinkView  · 

状态：未见显式分支，见属性与代码

### [game_common_layout_chat_chard_deep_think_area](index.html#game_common_layout_chat_chard_deep_think_area)

ConstraintLayout  · tips_area / side_bar / tv_deep_think

状态：未见显式分支，见属性与代码

### [game_common_layout_content_input_edit_view_v2](index.html#game_common_layout_content_input_edit_view_v2)

AppCompatEditText  · 

状态：未见显式分支，见属性与代码

### [game_common_layout_content_input_view_action_bar](index.html#game_common_layout_content_input_view_action_bar)

merge  · action_bar_recycler_view

状态：未见显式分支，见属性与代码

### [game_common_layout_content_input_view_action_item](index.html#game_common_layout_content_input_view_action_item)

FrameLayout  · theme_color_mask / white_mask / container

状态：未见显式分支，见属性与代码

### [game_common_layout_content_input_view_conversation_layout](index.html#game_common_layout_content_input_view_conversation_layout)

ConstraintLayout  · conversation_layout_background / conversation_layout_mask / iv_play_conversation / tv_play_conversation

状态：未见显式分支，见属性与代码

### [game_common_layout_content_input_view_input_layout_v2](index.html#game_common_layout_content_input_view_input_layout_v2)

ConstraintLayout  · input_layout_background / input_layout_mask / input_layout_content_wrapper

状态：移除 input_layout_img_container；占位 input_layout_send_img_loading；移除 fl_keyboard_realtime_switcher；透明度 iv_keyboard_prepare_to_listen 1.0；iv_keyboard_prepare_to_listen 状态表 @drawable/icon_prepare_to_listen_v2；透明度 iv_keyboard_listening 0.0；延迟 edit_view_stub；移除 input_open_attachment；移除 input_open_attachment_red_dot；移除 input_open_attachment_red_dot_with_count；移除 iv_action_send；移除 input_bracket；input_bracket 状态表 @drawable/game_common_bracket_v2

### [game_common_layout_content_input_view_options_open_layout](index.html#game_common_layout_content_input_view_options_open_layout)

ConstraintLayout  · options_open_layout_background / options_open_layout_mask / options_open_tips / options_open_avatar

状态：未见显式分支，见属性与代码

### [game_common_layout_content_input_view_rtc_layout](index.html#game_common_layout_content_input_view_rtc_layout)

FrameLayout  · ll_realtime_connecting / ll_realtime_speaking / tv_realtime_tap_to_interrupt

状态：移除 ll_realtime_connecting；移除 ll_realtime_speaking；移除 tv_realtime_tap_to_interrupt

### [game_common_layout_content_input_view_unavailable_layout](index.html#game_common_layout_content_input_view_unavailable_layout)

RoundFrameLayout  · common_unavailable_mask / tv_common_unavailable

状态：未见显式分支，见属性与代码

### [game_common_layout_content_input_view_unusable_layout](index.html#game_common_layout_content_input_view_unusable_layout)

RoundFrameLayout  · View / tv_unusable

状态：未见显式分支，见属性与代码

### [game_common_layout_content_input_view_voice_layout_v2](index.html#game_common_layout_content_input_view_voice_layout_v2)

ConstraintLayout  · voice_layout_background / voice_layout_mask / voice_layout_content_wrapper / voice_open_attachment / iv_switch_keyboard / voice_open_attachment_red_dot / voice_open_attachment_red_dot_with_count / fl_voice_realtime_switcher

状态：移除 voice_open_attachment；移除 voice_open_attachment_red_dot；移除 voice_open_attachment_red_dot_with_count；移除 fl_voice_realtime_switcher；透明度 iv_voice_prepare_to_listen 1.0；iv_voice_prepare_to_listen 状态表 @drawable/icon_prepare_to_listen_v2；透明度 iv_voice_listening 0.0

### [game_common_layout_conversation_detail_panel](index.html#game_common_layout_conversation_detail_panel)

ConversationDetailPanelContainerView vertical · top_action_area / scroll_area / bottom_action_area

状态：未见显式分支，见属性与代码

### [game_common_layout_conversation_detail_panel_author_area](index.html#game_common_layout_conversation_detail_panel_author_area)

ConstraintLayout  · sdv_author_avatar / tv_author_name / barrier_right / iv_arrow_action / button_follow

状态：未见显式分支，见属性与代码

### [game_common_layout_conversation_detail_panel_bottom_action_area](index.html#game_common_layout_conversation_detail_panel_bottom_action_area)

FrameLayout  · bottom_action_list

状态：未见显式分支，见属性与代码

### [game_common_layout_conversation_detail_panel_conversation_list_area](index.html#game_common_layout_conversation_detail_panel_conversation_list_area)

RoundConstraintLayout  · tv_label / iv_arrow_action / recycler_view

状态：未见显式分支，见属性与代码

### [game_common_layout_conversation_detail_panel_conversation_list_item](index.html#game_common_layout_conversation_detail_panel_conversation_list_item)

RoundConstraintLayout  · tv_conversation_title / tv_author / tv_conversation_count / tv_display_count / iv_display_count

状态：未见显式分支，见属性与代码

### [game_common_layout_conversation_detail_panel_original_story_area](index.html#game_common_layout_conversation_detail_panel_original_story_area)

RoundConstraintLayout  · tv_label / sdv_cover / tv_story_name / tv_introduction / tv_author_name / iv_played / tv_played_count

状态：未见显式分支，见属性与代码

### [game_common_layout_conversation_detail_panel_scroll_area](index.html#game_common_layout_conversation_detail_panel_scroll_area)

ConstraintLayout  · scroll_view / top_gradient_mask / bottom_gradient_mask

状态：移除 conversation_list_area

### [game_common_layout_conversation_detail_panel_title_area](index.html#game_common_layout_conversation_detail_panel_title_area)

LinearLayout horizontal · ImageView / tv_story_title / ImageView

状态：未见显式分支，见属性与代码

### [game_common_layout_conversation_detail_panel_top_action_area](index.html#game_common_layout_conversation_detail_panel_top_action_area)

ConstraintLayout  · top_background / title_area / author_area

状态：未见显式分支，见属性与代码

### [game_common_layout_conversation_list_item](index.html#game_common_layout_conversation_list_item)

RoundConstraintLayout  · iv_conversation_icon / tv_conversation_title / tv_first_dialogue / ConstraintLayout

状态：未见显式分支，见属性与代码

### [game_common_layout_conversation_new_detail_panel_original_story_area](index.html#game_common_layout_conversation_new_detail_panel_original_story_area)

RoundConstraintLayout  · tv_label / sdv_cover / tv_story_name / tv_introduction / tv_author_name / tv_played_count

状态：未见显式分支，见属性与代码

### [game_common_layout_detail_panel_conversation_list_entrance_card](index.html#game_common_layout_detail_panel_conversation_list_entrance_card)

RoundConstraintLayout  · iv_icon / tv_conversation_entrance / iv_right_arrow / tv_sub_title / barrier

状态：移除 tv_sub_title

### [game_common_layout_empty](index.html#game_common_layout_empty)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [game_common_layout_image_generate_card_widget](index.html#game_common_layout_image_generate_card_widget)

RoundConstraintLayout  · sdv / iv_icon / tv_text

状态：未见显式分支，见属性与代码

### [game_common_layout_image_generate_card_widget_with_avatar](index.html#game_common_layout_image_generate_card_widget_with_avatar)

ConstraintLayout  · avatar_view / image_generate_layout

状态：移除 avatar_view

### [game_common_layout_image_widget](index.html#game_common_layout_image_widget)

FrameLayout  · image

状态：未见显式分支，见属性与代码

### [game_common_layout_item_story_function](index.html#game_common_layout_item_story_function)

LinearLayout horizontal · img_icon / tv_title

状态：未见显式分支，见属性与代码

### [game_common_layout_item_story_function_danmaku_switch](index.html#game_common_layout_item_story_function_danmaku_switch)

RelativeLayout  · img_icon / tv_title / danmaku_switch

状态：未见显式分支，见属性与代码

### [game_common_layout_item_story_function_speed](index.html#game_common_layout_item_story_function_speed)

LinearLayout horizontal · img_icon / tv_title / speed_selector

状态：未见显式分支，见属性与代码

### [game_common_layout_light_story_push_session_message_widget](index.html#game_common_layout_light_story_push_session_message_widget)

RoundConstraintLayout  · ll_tips_wrapper / tv_start

状态：未见显式分支，见属性与代码

### [game_common_layout_mx_chat_card_widget](index.html#game_common_layout_mx_chat_card_widget)

ConstraintLayout  · avatar_view / name_wrap / ll_npc_bubble / message_status_area

状态：移除 avatar_view；移除 name_wrap；延迟 message_status_area

### [game_common_layout_narration_saying](index.html#game_common_layout_narration_saying)

merge vertical · ll_narration_bubble / icon_like_lottie / bot_bottom_bar / mtl_message_tips_layout / iv_message_status / ll_inspiration_icon

状态：延迟 icon_like_lottie；移除 bot_bottom_bar；延迟 mtl_message_tips_layout；移除 iv_message_status；移除 ll_inspiration_icon

### [game_common_layout_npc_image_card_widget](index.html#game_common_layout_npc_image_card_widget)

ConstraintLayout  · avatar_view / image_layout / message_status_area

状态：移除 avatar_view；延迟 message_status_area

### [game_common_layout_npc_response_choice](index.html#game_common_layout_npc_response_choice)

RoundConstraintLayout  · close / title / subtitle / LinearLayout

状态：未见显式分支，见属性与代码

### [game_common_layout_panel_action_item](index.html#game_common_layout_panel_action_item)

LinearLayout vertical · fl_item_bg / tv_item_name

状态：移除 img_red_icon

### [game_common_layout_receive_audio_style_widget](index.html#game_common_layout_receive_audio_style_widget)

RoundLinearLayout horizontal · audio_icon / time

状态：未见显式分支，见属性与代码

### [game_common_layout_send_audio_style_widget](index.html#game_common_layout_send_audio_style_widget)

RoundLinearLayout horizontal · time / audio_icon

状态：未见显式分支，见属性与代码

### [game_common_layout_send_image_card_widget](index.html#game_common_layout_send_image_card_widget)

ConstraintLayout  · message_status_area / image_layout

状态：延迟 message_status_area

### [game_common_layout_simple_tips](index.html#game_common_layout_simple_tips)

merge  · tv_message_main_tips / tv_message_sub_tips / iv_message_tips_arrow

状态：移除 tv_message_sub_tips；移除 iv_message_tips_arrow

### [game_common_layout_sticker_panel_refresh_footer](index.html#game_common_layout_sticker_panel_refresh_footer)

merge  · lottie_loading

状态：未见显式分支，见属性与代码

### [game_common_layout_story_function](index.html#game_common_layout_story_function)

RoundLinearLayout vertical · drag_handle / rv_action_list / bottom_safe_spacing

状态：未见显式分支，见属性与代码

### [game_common_layout_tips_divider_message_widget](index.html#game_common_layout_tips_divider_message_widget)

ConstraintLayout  · tv_message / bottom_padding

状态：移除 bottom_padding

### [game_common_layout_tips_divider_no_bg_message_widget](index.html#game_common_layout_tips_divider_no_bg_message_widget)

FrameLayout  · tv_message

状态：未见显式分支，见属性与代码

### [game_common_layout_tips_session_message_widget](index.html#game_common_layout_tips_session_message_widget)

FrameLayout  · tv_message

状态：未见显式分支，见属性与代码

### [game_common_light_story_dialog](index.html#game_common_light_story_dialog)

RoundConstraintLayout vertical · ll_title_wrapper / crl_layout

状态：未见显式分支，见属性与代码

### [game_common_light_story_entry](index.html#game_common_light_story_entry)

merge  · iv_feed_card_icon / tv_feed_card_emoji / iv_close_icon

状态：未见显式分支，见属性与代码

### [game_common_light_story_footer_layout](index.html#game_common_light_story_footer_layout)

ConstraintLayout  · iv_bg / pb_refresh / tv_refresh

状态：未见显式分支，见属性与代码

### [game_common_light_story_introduction](index.html#game_common_light_story_introduction)

UIRoundCornerConstraintLayout  · top_border / bottom_border / iv_bg / iv_title / tv_title

状态：未见显式分支，见属性与代码

### [game_common_light_story_item_layout](index.html#game_common_light_story_item_layout)

ConstraintLayout  · iv_bg / iv_tag / tv_content

状态：未见显式分支，见属性与代码

### [game_common_list_item_debug_chapter](index.html#game_common_list_item_debug_chapter)

LinearLayout horizontal · tv_chapter_index / iv_selected

状态：移除 iv_selected

### [game_common_main_bot_upgrade_dialog](index.html#game_common_main_bot_upgrade_dialog)

RoundConstraintLayout  · img_top / img_close / tv_title / tv_content / tv_confirm / view_bottom_margin

状态：未见显式分支，见属性与代码

### [game_common_memory_detail_layout](index.html#game_common_memory_detail_layout)

ConstraintLayout  · img_bot_portrait / view_top_shadow / ll_shadow_wrapper / new_navigation_bar / cl_memory_content / fl_empty_wrapper

状态：移除 tv_event_empty；移除 ai_generated_watermark_empty；移除 fl_empty_wrapper

### [game_common_memory_edit_item_layout](index.html#game_common_memory_edit_item_layout)

merge  · tv_show_content / ll_edit_wrapper

状态：移除 tv_limit

### [game_common_memory_event_item_data](index.html#game_common_memory_event_item_data)

RoundLinearLayout vertical · item_root / bottom_margin / fl_last_bottom_margin

状态：未见显式分支，见属性与代码

### [game_common_memory_event_item_title](index.html#game_common_memory_event_item_title)

LinearLayout vertical · LinearLayout / ll_vip_guide_wrapper / bottom_margin

状态：移除 ll_vip_guide_wrapper

### [game_common_memory_loading_view](index.html#game_common_memory_loading_view)

LinearLayout vertical · loading_view / tv_loading_content

状态：未见显式分支，见属性与代码

### [game_common_memory_profile_title_bar](index.html#game_common_memory_profile_title_bar)

merge  · tv_user_memory_title / tv_memory_modify_left_time / ll_memory_profile_modify_wrapper

状态：移除 tv_memory_modify_left_time

### [game_common_menu_actions_dialog](index.html#game_common_menu_actions_dialog)

RoundLinearLayout vertical · drag_handle / rv_action_list / bottom_safe_spacing

状态：未见显式分支，见属性与代码

### [game_common_menu_item_view](index.html#game_common_menu_item_view)

RelativeLayout  · img_icon / tv_title / red_dot_view

状态：移除 red_dot_view

### [game_common_mode_style_navigation_title](index.html#game_common_mode_style_navigation_title)

LinearLayout vertical · LinearLayout / tv_navigation_subtitle

状态：移除 tv_navigation_tag；移除 tv_navigation_subtitle

### [game_common_mode_style_option_item_layout](index.html#game_common_mode_style_option_item_layout)

FrameLayout  · LinearLayout / view_divider

状态：移除 ll_badge；移除 img_vip_tag；img_selected 状态表 @drawable/game_common_chat_model_choose_icon

### [game_common_mode_style_vip_guide_layout](index.html#game_common_mode_style_vip_guide_layout)

FrameLayout  · RelativeLayout

状态：未见显式分支，见属性与代码

### [game_common_more_characters_entry](index.html#game_common_more_characters_entry)

merge  · tv_title / ll_characters / rfl_wrapper

状态：未见显式分支，见属性与代码

### [game_common_narration_bubble_layout](index.html#game_common_narration_bubble_layout)

FrameLayout  · name_wrap_corner / ll_bubble_content_container

状态：移除 name_wrap_corner；移除 click_tips_mask_layer_text；移除 ll_modified_tips；移除 ll_continue

### [game_common_narration_like_lazy](index.html#game_common_narration_like_lazy)

LikeAndDisLikeLottieView  · 

状态：移除 LikeAndDisLikeLottieView

### [game_common_narration_message_tips_lazy](index.html#game_common_narration_message_tips_lazy)

MessageTipsLayout vertical · ll_inspiration_bubble_layout

状态：移除 MessageTipsLayout；移除 ll_inspiration_bubble_layout

### [game_common_new_play_mode_item](index.html#game_common_new_play_mode_item)

RoundFrameLayout  · img_icon_bg / ll_text_wrapper

状态：ll_text_wrapper 状态表 @drawable/game_common_new_play_mode_item_icon

### [game_common_new_play_mode_main_dialog_layout](index.html#game_common_new_play_mode_main_dialog_layout)

RoundConstraintLayout vertical · view_top_bg / title_bar / play_mode_list / rcv_charactor_list / consume_button_wrapper / load_state_view

状态：未见显式分支，见属性与代码

### [game_common_new_play_mode_titlebar](index.html#game_common_new_play_mode_titlebar)

ConstraintLayout  · lottie_title / history_entrance / history_entrance_red_dot / description / close

状态：移除 history_entrance；移除 description

### [game_common_option_view_layout](index.html#game_common_option_view_layout)

merge  · container

状态：未见显式分支，见属性与代码

### [game_common_panel_function_item](index.html#game_common_panel_function_item)

RoundConstraintLayout  · img_icon / tv_tag / tv_title / ll_sub_title_wrapper / red_dot

状态：移除 tv_tag；移除 img_sub_icon

### [game_common_panel_more_card](index.html#game_common_panel_more_card)

UIRoundCornerConstraintLayout  · iv_more / tv_more

状态：未见显式分支，见属性与代码

### [game_common_permission_setting_dialog_view](index.html#game_common_permission_setting_dialog_view)

MaxHeightLinearLayout vertical · list_wrapper / permission_setting_cancel

状态：移除 permission_setting_top_shadow

### [game_common_permission_setting_item_unified_view](index.html#game_common_permission_setting_item_unified_view)

LinearLayout horizontal · LinearLayout / permission_switch

状态：移除 permission_subtitle；permission_switch 状态表 @drawable/game_common_bg_switch_track

### [game_common_permission_setting_item_v2_view](index.html#game_common_permission_setting_item_v2_view)

LinearLayout horizontal · LinearLayout / permission_switch

状态：移除 permission_subtitle；permission_switch 状态表 @drawable/game_common_bg_switch_track

### [game_common_play_mode_consume_button](index.html#game_common_play_mode_consume_button)

RoundFrameLayout  · button_txt / cost_tips

状态：未见显式分支，见属性与代码

### [game_common_play_mode_history](index.html#game_common_play_mode_history)

FrameLayout  · rv_content / fl_empty_wrapper

状态：移除 fl_empty_wrapper

### [game_common_play_mode_item](index.html#game_common_play_mode_item)

LinearLayout vertical · play_mode_icon / play_mode_name

状态：未见显式分支，见属性与代码

### [game_common_play_mode_main_dialog_layout](index.html#game_common_play_mode_main_dialog_layout)

RoundConstraintLayout vertical · title_bar / play_mode_list / consume_button / load_state_view

状态：移除 consume_button

### [game_common_play_mode_titlebar](index.html#game_common_play_mode_titlebar)

ConstraintLayout  · history_entrance / history_entrance_red_dot / title / description / close

状态：移除 history_entrance；移除 history_entrance_red_dot

### [game_common_player_audio_card_widget](index.html#game_common_player_audio_card_widget)

ConstraintLayout  · message_status_area / audio_bar_layout / ll_bubble_content_container

状态：延迟 message_status_area；移除 ll_bubble_content_container

### [game_common_player_card_widget](index.html#game_common_player_card_widget)

ConstraintLayout  · message_status_area / bg

状态：延迟 message_status_area

### [game_common_playmode_load_more](index.html#game_common_playmode_load_more)

merge  · img_loading_icon

状态：未见显式分支，见属性与代码

### [game_common_plot_avg_ending_card](index.html#game_common_plot_avg_ending_card)

ConstraintLayout  · iv_ending_bg / iv_top_light / ctl_card_container / iv_plot_end_text

状态：移除 iv_arrow_right

### [game_common_plot_story_card_view](index.html#game_common_plot_story_card_view)

merge  · img_card_portrait / shadow_view / img_genre / tv_title / tv_heat

状态：未见显式分支，见属性与代码

### [game_common_regenerate_button_layout](index.html#game_common_regenerate_button_layout)

LinearLayout  · exchange / confirm

状态：禁用 exchange

### [game_common_regenerate_dialog_title_bar](index.html#game_common_regenerate_dialog_title_bar)

ConstraintLayout  · title / description / close

状态：未见显式分支，见属性与代码

### [game_common_regenerate_exchange_dialog](index.html#game_common_regenerate_exchange_dialog)

RoundLinearLayout vertical · title_bar / all_list / button_layout

状态：未见显式分支，见属性与代码

### [game_common_reminder_tips](index.html#game_common_reminder_tips)

ConstraintLayout  · tip_wrap

状态：未见显式分支，见属性与代码

### [game_common_role_play_character_desc](index.html#game_common_role_play_character_desc)

LinearLayout horizontal · name / divider / desc

状态：未见显式分支，见属性与代码

### [game_common_role_play_new_style_chat_card_content_area](index.html#game_common_role_play_new_style_chat_card_content_area)

MaxHeightScrollView  · FrameLayout

状态：未见显式分支，见属性与代码

### [game_common_role_play_new_style_chat_card_expand_area](index.html#game_common_role_play_new_style_chat_card_expand_area)

ConstraintLayout  · tv_expand / ImageView

状态：未见显式分支，见属性与代码

### [game_common_role_play_new_style_chat_card_name_area](index.html#game_common_role_play_new_style_chat_card_name_area)

ConstraintLayout  · name_wrapper / start_line / end_line

状态：未见显式分支，见属性与代码

### [game_common_role_play_new_style_chat_card_status_area](index.html#game_common_role_play_new_style_chat_card_status_area)

ConstraintLayout  · status_retry_stub / iv_continue_icon

状态：延迟 status_retry_stub

### [game_common_role_play_new_style_chat_card_status_retry_area](index.html#game_common_role_play_new_style_chat_card_status_retry_area)

LinearLayout horizontal · iv_status_icon / tv_status_text

状态：未见显式分支，见属性与代码

### [game_common_role_play_new_style_chat_card_widget](index.html#game_common_role_play_new_style_chat_card_widget)

ConstraintLayout  · name_area / expand_area / content_area / status_area

状态：延迟 expand_area

### [game_common_select_common_npc_layout](index.html#game_common_select_common_npc_layout)

ConstraintLayout horizontal · select_btn / main_content

状态：未见显式分支，见属性与代码

### [game_common_selection_button_widget_layout](index.html#game_common_selection_button_widget_layout)

AppCompatCheckBox  · 

状态：select_btn 状态表 @drawable/ui_components_checkbox_inverse

### [game_common_send_image_entrance](index.html#game_common_send_image_entrance)

RoundConstraintLayout  · album_open_layout

状态：未见显式分支，见属性与代码

### [game_common_send_panel_item](index.html#game_common_send_panel_item)

merge vertical · panel_icon_bg / panel_title

状态：移除 panel_red_dot；移除 panel_count_red_dot

### [game_common_send_panel_root](index.html#game_common_send_panel_root)

RoundFrameLayout  · input_function_panel / indicator_view

状态：移除 input_function_panel；移除 indicator_view

### [game_common_story_card_view](index.html#game_common_story_card_view)

merge  · img_card_portrait / shadow_view / ll_msg_wrapper

状态：未见显式分支，见属性与代码

### [game_common_story_list_more_view](index.html#game_common_story_list_more_view)

ConstraintLayout  · story_list_more_text / story_list_more_icon

状态：未见显式分支，见属性与代码

### [game_common_story_panel_bottom_layout](index.html#game_common_story_panel_bottom_layout)

LinearLayout vertical · ai_generated_watermark_owner / cv_card_wrapper

状态：移除 ai_generated_watermark_owner

### [game_common_story_panel_content_layout](index.html#game_common_story_panel_content_layout)

LinearLayout vertical · fl_summary_content / fl_functions_wrapper / fl_creator_skin / ll_extend_container / ai_generated_watermark / view_bottom_margin

状态：未见显式分支，见属性与代码

### [game_common_story_title_view](index.html#game_common_story_title_view)

merge horizontal · ImageView / tv_story_title / ImageView

状态：未见显式分支，见属性与代码

### [game_common_view_content_input_v2](index.html#game_common_view_content_input_v2)

merge  · FrameLayout / fl_container / input_send_panel / margin_view

状态：移除 action_bar_view；移除 tv_voice_hint；移除 image_send_panel_mask；移除 input_send_panel

### [game_common_vip_guide_dialog](index.html#game_common_vip_guide_dialog)

RoundConstraintLayout  · img_top / img_close / tv_title / tv_content / tv_skip / view_bottom_margin

状态：未见显式分支，见属性与代码

### [game_common_widget_ad_free_card](index.html#game_common_widget_ad_free_card)

FrameLayout  · iv_ad_free_card / iv_ad_free_card_close

状态：未见显式分支，见属性与代码

### [game_common_widget_companion_space_entry](index.html#game_common_widget_companion_space_entry)

ConstraintLayout  · img_companion_space_entry_icon

状态：未见显式分支，见属性与代码

### [game_common_widget_creator_skin](index.html#game_common_widget_creator_skin)

ConstraintLayout  · view_bg / view_guide_anim / cl_content_wrapper

状态：移除 ConstraintLayout；移除 view_guide_anim

### [game_common_widget_extend_item_layout](index.html#game_common_widget_extend_item_layout)

LinearLayout vertical · custom_title_view / ll_images_wrapper

状态：未见显式分支，见属性与代码

### [game_common_widget_functions](index.html#game_common_widget_functions)

FrameLayout  · rl_functions

状态：未见显式分支，见属性与代码

### [game_common_widget_story_summary](index.html#game_common_widget_story_summary)

LinearLayout vertical · fl_target_wrapper / view_divide / desc_wrapper

状态：未见显式分支，见属性与代码

### [game_fragment_avg](index.html#game_fragment_avg)

ConstraintLayout  · character_desc_stub / tips_container / layout_gameplay_introduction_v2 / layout_goal / ll_bubble_contain / tv_ending_title / tv_bubble_content / layout_pause_avg_stub

状态：延迟 character_desc_stub；移除 tv_countdown_text；移除 tv_message_tips；移除 layout_gameplay_introduction_v2；移除 layout_goal；移除 tv_ending_title；移除 tv_bubble_content；延迟 layout_pause_avg_stub

### [game_fragment_background](index.html#game_fragment_background)

ConstraintLayout  · view_bg / background_layout / iv_full_mask / top_mask / iv_ending_mask / tv_ai_risk_tips / view_story_ending_card_stub / ll_bottom_mask / ll_pause_bottom_mask

状态：移除 iv_full_mask；移除 iv_ending_mask；延迟 view_story_ending_card_stub；移除 ll_bottom_mask；移除 ll_pause_bottom_mask

### [game_fragment_im_bot](index.html#game_fragment_im_bot)

ConstraintLayout  · chat_list / pop_win_preview / layout_pause_im

状态：占位 pop_win_preview；移除 layout_pause_im

### [game_fragment_roleplay_background](index.html#game_fragment_roleplay_background)

ConstraintLayout  · background_layout / iv_full_mask / top_mask / iv_ending_mask / tv_ai_risk_tips / view_story_ending_card / ll_bottom_mask / ll_pause_bottom_mask

状态：移除 iv_full_mask；移除 iv_ending_mask；移除 view_story_ending_card；移除 ll_bottom_mask；移除 ll_pause_bottom_mask

### [game_fragment_root](index.html#game_fragment_root)

TouchHookFrameLayout  · bot_gesture_layout / fragment_container_debug_panel

状态：移除 shadow_view_container；移除 im_background；移除 layout_tips_state；延迟 options_layout；移除 cv_restart；移除 cv_continue_chat

### [game_fragment_root_feed_light](index.html#game_fragment_root_feed_light)

TouchHookFrameLayout  · bot_gesture_layout / fragment_container_debug_panel

状态：移除 shadow_view_container；移除 im_background；移除 layout_tips_state；延迟 options_layout；移除 cv_restart；移除 cv_continue_chat

### [game_item_chat_ending](index.html#game_item_chat_ending)

LinearLayout vertical · View / game_card_view

状态：未见显式分支，见属性与代码

### [game_item_npc_chat](index.html#game_item_npc_chat)

ConstraintLayout  · top_placeholder / view_item_bg / iv_im_selected / selected_placeholder / ll_main_wrapper

状态：移除 iv_im_selected；移除 selected_placeholder；移除 iv_selected；移除 share_top_placeholder；移除 ll_modified_tips；移除 ll_continue；移除 icon_like_lottie；移除 icon_message_error；移除 icon_inspiration；移除 bot_bottom_bar；移除 fl_message_hint_area；移除 inspiration_view；移除 share_bottom_placeholder

### [game_item_placeholder_chat](index.html#game_item_placeholder_chat)

ConstraintLayout  · tip_wrap

状态：未见显式分支，见属性与代码

### [game_item_player_chat](index.html#game_item_player_chat)

ConstraintLayout  · top_placeholder / view_item_bg / iv_im_selected / ll_main_wrapper

状态：移除 iv_im_selected；移除 share_top_placeholder；移除 icon_message_error；移除 ll_role_play_input；移除 share_bottom_placeholder

### [game_item_player_image_chat](index.html#game_item_player_image_chat)

ConstraintLayout  · top_placeholder / view_item_bg / iv_im_selected / ll_main_wrapper

状态：移除 iv_im_selected；移除 share_top_placeholder；移除 send_img_loading；移除 share_bottom_placeholder

### [game_item_summary_chat](index.html#game_item_summary_chat)

ConstraintLayout vertical · view_item_bg / iv_im_selected / selected_placeholder / message_top / iv_selected / share_top_placeholder / ll_main_wrapper / share_bottom_placeholder

状态：移除 iv_im_selected；移除 selected_placeholder；移除 iv_selected；移除 share_top_placeholder；移除 share_bottom_placeholder

### [game_item_target_chat](index.html#game_item_target_chat)

ConstraintLayout  · top_placeholder / view_item_bg / iv_im_selected / selected_placeholder / ll_main_wrapper

状态：移除 iv_im_selected；移除 selected_placeholder；移除 iv_selected；移除 share_top_placeholder；移除 ll_continue；移除 icon_like_lottie；移除 icon_message_error；移除 icon_inspiration；移除 chat_bottom_action_bar；移除 inspiration_view；移除 share_bottom_placeholder

### [game_role_play_fragment_im](index.html#game_role_play_fragment_im)

ConstraintLayout  · chat_list / btn_share / pop_win_preview / layout_pause_im

状态：移除 btn_share；移除 btn_share_mask；占位 pop_win_preview；移除 layout_pause_im

### [game_story_ending_card_lazy](index.html#game_story_ending_card_lazy)

GameAvgEndingCard  · 

状态：移除 GameAvgEndingCard

### [game_widget_chat_list](index.html#game_widget_chat_list)

ConstraintLayout  · smart_refresh_layout

状态：未见显式分支，见属性与代码

### [home_creator_tips_bubble_layout](index.html#home_creator_tips_bubble_layout)

LinearLayout vertical · RoundFrameLayout / balloon_arrow

状态：未见显式分支，见属性与代码

### [home_dialog_gender_selection](index.html#home_dialog_gender_selection)

RoundLinearLayout vertical · LinearLayout / tv_gender_title / ll_gender_container / Space / tv_tips / btn_confirm

状态：移除 iv_close

### [home_dialog_interests_selection](index.html#home_dialog_interests_selection)

RoundConstraintLayout vertical · tv_title / tv_skip_or_close / scroll_view / view_top_mask / btn_confirm / tv_tips / view_bottom_mask

状态：移除 tv_skip_or_close

### [home_dialog_notification_guide_layout](index.html#home_dialog_notification_guide_layout)

ConstraintLayout  · img_top / tv_title / tv_sub_title / img_cat_icon / ll_action_wrapper / view_bottom_margin

状态：移除 img_cat_icon

### [home_fragment_feed_item_feedback](index.html#home_fragment_feed_item_feedback)

ConstraintLayout  · fv_tl / fv_br / View / img_view / tv_tips / ll_choices / iv_swipeup_tips / tv_swipeup_tips

状态：移除 sdv_tachie

### [home_get_top_creator_benefits_dialog](index.html#home_get_top_creator_benefits_dialog)

ConstraintLayout  · UIRoundCornerImageView / iv_title / ll_benefit_1 / ll_benefit_2 / ll_benefit_3 / ll_benefit_4 / tv_action_btn / img_close_icon

状态：未见显式分支，见属性与代码

### [home_layout_activity_entrance](index.html#home_layout_activity_entrance)

merge  · guideline / sdv_expand_image / iv_close_click_area / sdv_collapse_image

状态：未见显式分支，见属性与代码

### [home_list_item_interactive_msg](index.html#home_list_item_interactive_msg)

ConstraintLayout  · view_reddot / ConstraintLayout / tv_user / tv_other_user_count / tv_sec_title_multiline / sdv_cover

状态：root 状态表 @drawable/selector_interactive_msg_item_bcg；移除 iv_icon_right

### [home_moments_guide_dialog_layout](index.html#home_moments_guide_dialog_layout)

merge  · view_bg / cl_content_wrapper

状态：未见显式分支，见属性与代码

### [home_moments_layout](index.html#home_moments_layout)

ConstraintLayout  · img_icon / small_red_dot_view / middle_red_dot_view

状态：移除 cl_root；移除 small_red_dot_view；移除 middle_red_dot_view

### [home_new_user_publish_pop](index.html#home_new_user_publish_pop)

RoundLinearLayout horizontal · pop_icon / pop_text

状态：未见显式分支，见属性与代码

### [home_splash_layout](index.html#home_splash_layout)

FrameLayout  · lottie_view

状态：未见显式分支，见属性与代码

### [image_view_item](index.html#image_view_item)

FrameLayout  · big_image_photo_view / big_image_loading / big_image_retry_view

状态：移除 big_image_retry_view

### [inappreview_layout_review_dialog](index.html#inappreview_layout_review_dialog)

ConstraintLayout  · iv_close / iv_banner / tv_title / tv_content

状态：移除 tv_content

### [innerpush_audio_call_view_in_app_push_layout](index.html#innerpush_audio_call_view_in_app_push_layout)

LinearLayout vertical · normal_content

状态：未见显式分支，见属性与代码

### [innerpush_view_banner_parent](index.html#innerpush_view_banner_parent)

RoundShadowLayout  · 

状态：未见显式分支，见属性与代码

### [innerpush_view_in_app_push_layout](index.html#innerpush_view_in_app_push_layout)

ConstraintLayout  · avatar_container / tv_title / tv_sub_title / right_area_layout / ll_btn_wrapper / view_bottom_margin

状态：移除 avatar_circle_bg；移除 avatar_circle_ring；移除 tv_red_dot；移除 ll_btn_wrapper

### [item_history_story_card](index.html#item_history_story_card)

ConstraintLayout  · iv_cover / v_gradient_mask / iv_type_badge_2 / iv_type_badge / tv_title / tv_intro / iv_exposure / tv_exposure_count / tv_author_name / tv_ai_risk_tips

状态：移除 iv_type_badge_2；移除 iv_type_badge

### [item_history_tab](index.html#item_history_tab)

RoundLinearLayout  · tv_tab

状态：未见显式分支，见属性与代码

### [item_view_third_party_login](index.html#item_view_third_party_login)

FrameLayout  · iv_icon

状态：未见显式分支，见属性与代码

### [keyboard_select_role_tools_item](index.html#keyboard_select_role_tools_item)

RoundLinearLayout horizontal · bg_avatar / roleName

状态：未见显式分支，见属性与代码

### [keyboard_select_role_tools_layout](index.html#keyboard_select_role_tools_layout)

LinearLayout horizontal · FrameLayout

状态：移除 quote_tools_gradient

### [layout_ads_bottom_button](index.html#layout_ads_bottom_button)

RoundConstraintLayout  · voice_layout_background / voice_layout_mask / lv_button_content / iv_switch_keyboard

状态：移除 iv_button_state

### [layout_bottom_tools_bar](index.html#layout_bottom_tools_bar)

LinearLayout horizontal · inspiration / image / video

状态：移除 inspiration；inspiration 状态表 @drawable/dialogue_snapshot_inspiration_selector

### [layout_chat_card_avatar](index.html#layout_chat_card_avatar)

SimpleDraweeView  · 

状态：未见显式分支，见属性与代码

### [layout_chat_card_content_area](index.html#layout_chat_card_content_area)

FrameLayout  · name_wrap_corner / ll_bubble_content_container / swipe_light

状态：移除 name_wrap_corner；移除 ll_continue；延迟 swipe_light

### [layout_chat_card_content_saying_area](index.html#layout_chat_card_content_saying_area)

FrameLayout  · LinearLayout / markdown_saying_container

状态：延迟 option1_stub；延迟 option2_stub；移除 markdown_saying_container

### [layout_chat_card_content_saying_option1_area](index.html#layout_chat_card_content_saying_option1_area)

RoundTextView  · 

状态：未见显式分支，见属性与代码

### [layout_chat_card_content_saying_option2_area](index.html#layout_chat_card_content_saying_option2_area)

LinearLayout vertical · option2 / tv_llm_saying2

状态：未见显式分支，见属性与代码

### [layout_chat_card_like_area](index.html#layout_chat_card_like_area)

LikeAndDisLikeLottieView  · 

状态：移除 icon_like_lottie

### [layout_chat_card_name_area](index.html#layout_chat_card_name_area)

LinearLayout  · tv_name / iv_name_tail

状态：未见显式分支，见属性与代码

### [layout_chat_card_player_name_area](index.html#layout_chat_card_player_name_area)

LinearLayout  · iv_name_tail / tv_name

状态：未见显式分支，见属性与代码

### [layout_chat_card_scroller_content_area](index.html#layout_chat_card_scroller_content_area)

FrameLayout  · name_wrap_corner / ll_bubble_content_container

状态：移除 name_wrap_corner；移除 click_tips_mask_layer_text；延迟 link_area_stub；延迟 deep_think_area_stub；移除 ll_modified_tips；移除 ll_continue；ic_continue_icon 状态表 @drawable/game_common_character_continue_icon_selector

### [layout_chat_card_selected_area](index.html#layout_chat_card_selected_area)

FrameLayout  · iv_selected

状态：移除 FrameLayout；移除 iv_selected

### [layout_chat_card_status_area](index.html#layout_chat_card_status_area)

FrameLayout  · loading_view / iv_message_status / ll_inspiration_icon

状态：移除 loading_view；移除 iv_message_status；移除 ll_inspiration_icon

### [layout_chat_card_tips_area](index.html#layout_chat_card_tips_area)

MessageTipsLayout  · ll_inspiration_bubble_layout

状态：移除 ll_inspiration_bubble_layout

### [layout_choose_dialog](index.html#layout_choose_dialog)

ConstraintLayout  · layout_background / toolbar / rv_chat_list / rll_choose_dialog

状态：未见显式分支，见属性与代码

### [layout_collaborate_choose_self_photo](index.html#layout_collaborate_choose_self_photo)

RoundFrameLayout  · sdv_self_photo / LinearLayout / rll_change_photo

状态：未见显式分支，见属性与代码

### [layout_collaborate_photo_dialog](index.html#layout_collaborate_photo_dialog)

CollaboratePhotoRootLayout  · iv_head_image / iv_close_icon / scroll_view / layout_generate_button

状态：未见显式分支，见属性与代码

### [layout_commercial_common_dialog](index.html#layout_commercial_common_dialog)

RoundConstraintLayout  · sdv_head_image / rl_content / rv_buttons / iv_close_icon

状态：移除 iv_close_icon

### [layout_commercial_common_dialog_button](index.html#layout_commercial_common_dialog_button)

RoundLinearLayout  · tv_button_content

状态：未见显式分支，见属性与代码

### [layout_common_im_list](index.html#layout_common_im_list)

merge  · smart_refresh_layout

状态：未见显式分支，见属性与代码

### [layout_dialogue_snapshot_float](index.html#layout_dialogue_snapshot_float)

FrameLayout  · card / success_stars

状态：移除 loading_placeholder；移除 loading；移除 failure_indicator；移除 success_stars

### [layout_dialogue_snapshot_media_group](index.html#layout_dialogue_snapshot_media_group)

LinearLayout vertical · media_row / expanded_tail

状态：透明度 stack_back 0.73；移除 expanded_tail

### [layout_dialogue_snapshot_media_host](index.html#layout_dialogue_snapshot_media_host)

DialogueSnapshotMediaView  · 

状态：未见显式分支，见属性与代码

### [layout_dialogue_snapshot_media_item](index.html#layout_dialogue_snapshot_media_item)

UIRoundCornerFrameLayout  · cover / loading_placeholder / duration_scrim / duration / video_indicator / status_group

状态：移除 loading_placeholder；移除 duration_scrim；移除 duration；移除 video_indicator；移除 status_group；移除 loading；移除 failure_indicator；移除 status

### [layout_face_recognize_dialog](index.html#layout_face_recognize_dialog)

UIRoundCornerConstraintLayout  · tv_face_recognize_dialog_title / iv_face_recognize_dialog_close / iv_face_recognize_dialog_hint / rl_face_recognize_dialog_confirm

状态：未见显式分支，见属性与代码

### [layout_feed_container](index.html#layout_feed_container)

merge  · header / FrameLayout / footer

状态：移除 tv_empty_tips

### [layout_im_refresh_footer](index.html#layout_im_refresh_footer)

merge  · ll_to_prev / loading_view

状态：未见显式分支，见属性与代码

### [layout_im_refresh_header](index.html#layout_im_refresh_header)

merge  · ll_to_prev / loading_view

状态：移除 ll_to_prev

### [layout_image_error](index.html#layout_image_error)

merge  · LinearLayout

状态：未见显式分支，见属性与代码

### [layout_introduction](index.html#layout_introduction)

merge  · tv_introduction / icon_load_more

状态：未见显式分支，见属性与代码

### [layout_introduction_v2](index.html#layout_introduction_v2)

merge  · title / avatar_layout / tv_introduction / icon_load_more

状态：未见显式分支，见属性与代码

### [layout_item_view_debug_chat_info](index.html#layout_item_view_debug_chat_info)

UIRoundCornerConstraintLayout  · tv_content / tv_index / tv_info

状态：未见显式分支，见属性与代码

### [layout_message_top_tips](index.html#layout_message_top_tips)

LinearLayout vertical · tip_wrap

状态：未见显式分支，见属性与代码

### [layout_narration](index.html#layout_narration)

merge  · fl_selected_content / avatar_view / name_wrap / ll_narration_bubble / message_status_area / icon_like_lottie / mtl_message_tips_layout

状态：延迟 fl_selected_content；移除 avatar_view；移除 name_wrap；延迟 message_status_area；延迟 icon_like_lottie；延迟 mtl_message_tips_layout

### [layout_npc_linkable](index.html#layout_npc_linkable)

merge  · dialogue_snapshot_message_column

状态：延迟 fl_selected_content；移除 avatar_view；移除 name_wrap；延迟 icon_like_lottie；移除 bot_bottom_bar；延迟 bottom_tools_bar_slot；延迟 dialogue_snapshot_media_slot；延迟 mtl_message_tips_layout

### [layout_npc_saying](index.html#layout_npc_saying)

merge vertical · name_wrap / ll_npc_bubble / icon_like_lottie / iv_message_status / ll_inspiration_icon / bubble_barrier / bot_bottom_bar / mtl_message_tips_layout

状态：移除 name_wrap；移除 name_wrap_corner；移除 ll_continue；移除 icon_like_lottie；移除 iv_message_status；移除 ll_inspiration_icon；移除 bot_bottom_bar；移除 mtl_message_tips_layout；移除 ll_inspiration_bubble_layout

### [layout_player_saying](index.html#layout_player_saying)

merge vertical · fl_selected_content / message_status_area / fl_player_saying_content / avatar_view

状态：移除 fl_selected_content；移除 iv_selected；移除 layout_player_name；移除 name_wrap_corner；移除 ll_role_play_input；移除 avatar_view

### [layout_player_saying_image](index.html#layout_player_saying_image)

merge  · avg_input_send_img_container / iv_message_status / avg_send_img_loading

状态：移除 iv_message_status

### [layout_player_saying_typing](index.html#layout_player_saying_typing)

merge  · name_wrap / ll_player_bubble_layout / name_wrap_corner / iv_message_status

状态：移除 name_wrap；移除 click_tips_mask_layer_text；移除 ll_continue；移除 name_wrap_corner；移除 iv_message_status

### [layout_plot_chapter_entry](index.html#layout_plot_chapter_entry)

LinearLayout vertical · rcl_plot_chapter_entry

状态：未见显式分支，见属性与代码

### [layout_rewrite_bubble](index.html#layout_rewrite_bubble)

RoundLinearLayout vertical · tv_rewrite_main_title / tv_rewrite_content

状态：未见显式分支，见属性与代码

### [layout_rewrite_dialog](index.html#layout_rewrite_dialog)

ConstraintLayout vertical · view_top / rl_edit_container / iv_close_icon

状态：移除 tv_content_hint；移除 ll_coin_tag

### [layout_role_play_im_ending](index.html#layout_role_play_im_ending)

FrameLayout vertical · ll_im_bg / LinearLayout

状态：未见显式分支，见属性与代码

### [layout_roleplay_pause_avg](index.html#layout_roleplay_pause_avg)

FrameLayout  · ImageView

状态：未见显式分支，见属性与代码

### [layout_roleplay_pause_im](index.html#layout_roleplay_pause_im)

FrameLayout  · ll_pause_im_btn / ll_im_pause_mask

状态：未见显式分支，见属性与代码

### [layout_ugc_hint_word](index.html#layout_ugc_hint_word)

LinearLayout vertical · rcv_hint_word

状态：未见显式分支，见属性与代码

### [layout_ugc_item_hint_word](index.html#layout_ugc_item_hint_word)

RoundLinearLayout  · tv_hint_word

状态：未见显式分支，见属性与代码

### [layout_widget_background](index.html#layout_widget_background)

ConstraintLayout  · sdv_background / View / ll_bottom_mask / iv_bg

状态：移除 ll_bottom_mask

### [list_item_feed_longpress_feedback](index.html#list_item_feed_longpress_feedback)

RoundLinearLayout horizontal · iv_selected / tv_content

状态：未见显式分支，见属性与代码

### [list_item_interests_selection_choose](index.html#list_item_interests_selection_choose)

RoundFrameLayout  · tv_icon / tv_name

状态：未见显式分支，见属性与代码

### [list_item_notify_guide](index.html#list_item_notify_guide)

ConstraintLayout  · RoundConstraintLayout

状态：未见显式分支，见属性与代码

### [list_item_recent_chat](index.html#list_item_recent_chat)

ConstraintLayout  · iv_icon / iv_small_icon / iv_asssitant_icon / ll_text_container / fl_prompt_container

状态：移除 iv_small_icon；移除 iv_asssitant_icon；移除 growth_bubble_view；移除 private_tag；移除 rtv_review_icon；移除 tv_time；移除 fl_badge_container；移除 v_story_badge；移除 tv_unread_dot；移除 fl_prompt_container；移除 iv_entrance；移除 tv_btn_def

### [llm_status_dialog_layout_ad_limit](index.html#llm_status_dialog_layout_ad_limit)

RoundConstraintLayout  · image_view / story_header / top_area_bottom / iv_close / tv_title / tv_content / btn_top / btn_bottom

状态：移除 story_header

### [login_activity_account_country_picker](index.html#login_activity_account_country_picker)

ConstraintLayout  · fragmentContainerView

状态：未见显式分支，见属性与代码

### [media_layer_play_error_layer_layout](index.html#media_layer_play_error_layer_layout)

LinearLayout vertical · iv_icon / tv_title / tv_desc / tv_retry

状态：未见显式分支，见属性与代码

### [member_benifits_card_view_layout](index.html#member_benifits_card_view_layout)

merge  · ll_benifits_title / rl_benifits_list

状态：移除 ll_benifits_title

### [member_benifits_checker_item_layout](index.html#member_benifits_checker_item_layout)

FrameLayout vertical · view_card_bg / view_bottom_bg / LinearLayout

状态：未见显式分支，见属性与代码

### [member_benifits_checker_layout](index.html#member_benifits_checker_layout)

merge  · view_bg_shadow / vp_switcher / ll_dot_wrapper

状态：未见显式分支，见属性与代码

### [member_benifits_item_layout](index.html#member_benifits_item_layout)

LinearLayout vertical · img_icon / tv_title / tv_sub_title

状态：未见显式分支，见属性与代码

### [member_center_during_fragment_layout](index.html#member_center_during_fragment_layout)

ConstraintLayout  · View / MemberNestedScrollView / ll_more_commodity

状态：未见显式分支，见属性与代码

### [member_center_expire_fragment_layout](index.html#member_center_expire_fragment_layout)

ConstraintLayout  · view_pay_confirm / ns_container

状态：未见显式分支，见属性与代码

### [member_center_layout](index.html#member_center_layout)

LinearLayout vertical · new_navigation_bar / FrameLayout

状态：移除 view_error

### [member_center_switchs_wrapper_layout](index.html#member_center_switchs_wrapper_layout)

merge vertical · ll_settings_title / rl_settings_list

状态：未见显式分支，见属性与代码

### [member_commodity_card_view_layout](index.html#member_commodity_card_view_layout)

merge  · img_card_shrink / error_noti_view / rl_commodity_list / tv_commodity_desc

状态：移除 error_noti_view

### [member_commodity_dialog_layout](index.html#member_commodity_dialog_layout)

LinearLayout vertical · view_goods_card / view_pay_confirm

状态：未见显式分支，见属性与代码

### [member_commodity_item_card_layout](index.html#member_commodity_item_card_layout)

FrameLayout  · fl_root_view / tv_corner_tag

状态：fl_root_view 状态表 @drawable/member_commodity_card_bg_wrapper；tv_commodity_name 状态表 @drawable/member_commodity_card_text_bg；tv_price_discount 状态表 @drawable/member_commodity_card_text_bg；移除 fl_remain_contrainer；tv_corner_tag 状态表 @drawable/member_commodity_card_corner_text_bg

### [member_new_user_benifit_layout](index.html#member_new_user_benifit_layout)

ConstraintLayout  · view_bg / img_logo / img_close_icon / ll_title_area / ll_bottom_aciton / RelativeLayout

状态：移除 img_close_icon；移除 view_agreement

### [member_pay_agreement_layout](index.html#member_pay_agreement_layout)

merge  · cb_agreement / tv_agreement

状态：cb_agreement 状态表 @drawable/member_select_circle_view

### [member_pay_confirm_view_layout](index.html#member_pay_confirm_view_layout)

merge  · view_confirmBtn_bg / btn_anim_view / tv_confirmBtn / member_pay_agreement_view

状态：移除 btn_anim_view

### [member_settings_muti_item_layout](index.html#member_settings_muti_item_layout)

ConstraintLayout  · btn_switch / tv_title / sub_title / View

状态：未见显式分支，见属性与代码

### [member_settings_single_item_layout](index.html#member_settings_single_item_layout)

ConstraintLayout  · tv_title / sub_title / btn_switch / View

状态：未见显式分支，见属性与代码

### [member_sign_card_view_layout](index.html#member_sign_card_view_layout)

merge  · ll_vip_title / tv_vip_status / v_middle_margin / tv_next_price / tv_next_time / tv_member_expire_time / tv_charge_noti / v_bottom_margin

状态：未见显式分支，见属性与代码

### [member_vip_benifits_item_muti_line](index.html#member_vip_benifits_item_muti_line)

LinearLayout horizontal · img_icon / LinearLayout

状态：未见显式分支，见属性与代码

### [member_vip_benifits_item_single_line](index.html#member_vip_benifits_item_single_line)

LinearLayout vertical · img_icon / tv_title / tv_sub_title

状态：未见显式分支，见属性与代码

### [member_vip_card_manager_page_layout](index.html#member_vip_card_manager_page_layout)

LinearLayout vertical · new_navigation_bar / FrameLayout

状态：移除 ll_sign_card_wrapper；移除 view_error

### [member_vip_card_view_layout](index.html#member_vip_card_view_layout)

merge  · View / lottie_bg_card / lottie_cat / img_vip_logo / tv_vip_expire / tv_vip_name

状态：未见显式分支，见属性与代码

### [member_vip_coupon_dialog](index.html#member_vip_coupon_dialog)

UIRoundCornerFrameLayout  · ConstraintLayout

状态：未见显式分支，见属性与代码

### [mxchat_activity_main](index.html#mxchat_activity_main)

TouchHookLinearLayout vertical · fl_toolbar_container / content_container / fl_input_container

状态：未见显式分支，见属性与代码

### [mxchat_layout_custom_toolbar](index.html#mxchat_layout_custom_toolbar)

FrameLayout  · new_name_area / new_navigation_bar

状态：未见显式分支，见属性与代码

### [mxchat_layout_risk_tip](index.html#mxchat_layout_risk_tip)

ConstraintLayout  · mxchat_risk_tip_surface

状态：未见显式分支，见属性与代码

### [new_input_common_biz_album_dialog](index.html#new_input_common_biz_album_dialog)

LinearLayout vertical · 

状态：未见显式分支，见属性与代码

### [new_input_common_biz_dialogue_snapshot_revisit_tip](index.html#new_input_common_biz_dialogue_snapshot_revisit_tip)

AppCompatTextView  · 

状态：未见显式分支，见属性与代码

### [new_input_common_biz_image_input_container](index.html#new_input_common_biz_image_input_container)

merge  · iv_image / pb_loading / iv_delete

状态：移除 pb_loading

### [new_input_common_biz_layout_asr_anim](index.html#new_input_common_biz_layout_asr_anim)

merge vertical · tv_voice_hint / action_input_layout

状态：未见显式分支，见属性与代码

### [new_input_common_biz_layout_content_input_view_conversation_layout](index.html#new_input_common_biz_layout_content_input_view_conversation_layout)

ConstraintLayout  · conversation_layout_background / conversation_layout_mask / iv_play_conversation / tv_play_conversation

状态：未见显式分支，见属性与代码

### [new_input_common_biz_layout_content_input_view_options_open_layout](index.html#new_input_common_biz_layout_content_input_view_options_open_layout)

ConstraintLayout  · options_open_layout_background / options_open_layout_mask / options_open_tips / options_open_avatar

状态：未见显式分支，见属性与代码

### [new_input_common_biz_layout_content_input_view_unavailable_layout](index.html#new_input_common_biz_layout_content_input_view_unavailable_layout)

RoundFrameLayout  · common_unavailable_mask / tv_common_unavailable

状态：未见显式分支，见属性与代码

### [new_input_common_biz_layout_content_input_view_unusable_layout](index.html#new_input_common_biz_layout_content_input_view_unusable_layout)

RoundFrameLayout  · View / tv_unusable

状态：未见显式分支，见属性与代码

### [new_input_common_biz_layout_new_input](index.html#new_input_common_biz_layout_new_input)

merge  · main_layout / bottom_layout

状态：未见显式分支，见属性与代码

### [new_input_common_biz_layout_new_input_bottom](index.html#new_input_common_biz_layout_new_input_bottom)

merge  · space_ime / viewstub_sticker_panel / viewstub_ext_panel

状态：延迟 viewstub_sticker_panel；延迟 viewstub_ext_panel

### [new_input_common_biz_layout_new_input_edit_mode](index.html#new_input_common_biz_layout_new_input_edit_mode)

merge  · input_layout_background / input_layout_mask / input_layout_content_wrapper

状态：延迟 viewstub_send_img；移除 entrance_realtime_call；移除 entrance_text_mode；移除 entrance_sticker；移除 entrance_brackets；entrance_brackets 状态表 @drawable/new_input_common_biz_bracket_v2；移除 entrance_ext_panel；移除 entrance_send

### [new_input_common_biz_layout_new_input_main](index.html#new_input_common_biz_layout_new_input_main)

merge  · viewstyb_edit_mode / viewstub_asr_mode / viewstub_dynamic_view

状态：延迟 viewstyb_edit_mode；延迟 viewstub_asr_mode；延迟 viewstub_dynamic_view

### [new_input_common_biz_layout_new_input_sticker_panel](index.html#new_input_common_biz_layout_new_input_sticker_panel)

ConstraintLayout  · common_refresh_layout / failure_layout / loading_layout

状态：移除 failure_layout；移除 loading_layout

### [new_input_common_biz_layout_new_input_sticker_panel_item](index.html#new_input_common_biz_layout_new_input_sticker_panel_item)

ConstraintLayout  · sdv_sticker / lottie_loading / iv_retry / tv_sticker_name

状态：未见显式分支，见属性与代码

### [new_input_common_biz_layout_new_input_voice_mode](index.html#new_input_common_biz_layout_new_input_voice_mode)

merge  · voice_layout_background / voice_layout_mask / tv_hold_hint / entrance_realtime_call / ll_entrance_layout

状态：占位 entrance_realtime_call；移除 entrance_ext_panel

### [new_input_common_biz_layout_sticker_panel_refresh_footer](index.html#new_input_common_biz_layout_sticker_panel_refresh_footer)

merge  · lottie_loading

状态：未见显式分支，见属性与代码

### [new_input_common_biz_send_panel_item](index.html#new_input_common_biz_send_panel_item)

merge vertical · panel_icon_bg / panel_title

状态：移除 panel_red_dot；移除 panel_count_red_dot

### [new_input_common_biz_send_panel_root](index.html#new_input_common_biz_send_panel_root)

RoundFrameLayout  · input_function_panel / indicator_view

状态：移除 input_function_panel；移除 indicator_view

### [new_input_explore_other_endings](index.html#new_input_explore_other_endings)

AppCompatTextView  · 

状态：未见显式分支，见属性与代码

### [notification_guide_dialog_layout](index.html#notification_guide_dialog_layout)

RoundLinearLayout vertical · ConstraintLayout / tv_title / tv_sub_title / LinearLayout

状态：未见显式分支，见属性与代码

### [notify_single_message](index.html#notify_single_message)

FrameLayout  · CardView

状态：移除 square_sdv_icon；移除 top_slot_view

### [parallel_card_container_layout](index.html#parallel_card_container_layout)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [parallel_card_debug_activity_layout](index.html#parallel_card_debug_activity_layout)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [parallel_card_error_view](index.html#parallel_card_error_view)

UIRoundCornerLinearLayout  · sd_avatar / TextView

状态：未见显式分支，见属性与代码

### [payment_charge_item_layout](index.html#payment_charge_item_layout)

LinearLayout vertical · LinearLayout / tv_charge_price

状态：未见显式分支，见属性与代码

### [payment_coin_charge_dialog_fragment](index.html#payment_coin_charge_dialog_fragment)

ConstraintLayout  · ll_header / error_noti_view / watch_ad / rv_charge_goods / tv_action_btn / ll_protocol

状态：移除 error_noti_view；cb_protocol 状态表 @drawable/ui_white_solid_checkbox_small

### [payment_coin_order_dialog_wrapper](index.html#payment_coin_order_dialog_wrapper)

LinearLayout vertical · 

状态：未见显式分支，见属性与代码

### [privacy_agreement](index.html#privacy_agreement)

ConstraintLayout  · 

状态：未见显式分支，见属性与代码

### [privacy_webview](index.html#privacy_webview)

ConstraintLayout  · new_navigation_bar / divider / progress_bar / web_privacy

状态：占位 progress_bar

### [record_audio_view](index.html#record_audio_view)

merge  · tv_voice_hint / RelativeLayout

状态：未见显式分支，见属性与代码

### [role_play_fragment_root](index.html#role_play_fragment_root)

TouchHookFrameLayout  · bot_gesture_layout / layout_plot_chapter_entry / fragment_container_debug_panel

状态：移除 shadow_view_container；移除 im_background；移除 layout_tips_state；移除 cv_restart；移除 cv_back_to_prev_interaction；延迟 options_layout

### [saas_sdk_live_container](index.html#saas_sdk_live_container)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [search_creation_card_item](index.html#search_creation_card_item)

ConstraintLayout  · rll_creation_btn / tv_content

状态：未见显式分支，见属性与代码

### [search_discover_activity](index.html#search_discover_activity)

LinearLayoutCompat vertical · new_navigation_bar / fragment_container

状态：未见显式分支，见属性与代码

### [search_discover_banner_item](index.html#search_discover_banner_item)

ConstraintLayout  · iv_banner

状态：未见显式分支，见属性与代码

### [search_discover_fragment](index.html#search_discover_fragment)

ConstraintLayout  · srl_layout / lsv_load_state

状态：未见显式分支，见属性与代码

### [search_discover_header_view](index.html#search_discover_header_view)

ConstraintLayout  · banner

状态：未见显式分支，见属性与代码

### [search_discover_item](index.html#search_discover_item)

LinearLayoutCompat vertical · ConstraintLayout / LinearLayoutCompat / tv_content / rv

状态：未见显式分支，见属性与代码

### [search_discover_item_story_item](index.html#search_discover_item_story_item)

UIRoundCornerConstraintLayout  · iv_img / iv_bg / tv_name / iv_like / iv_tag / tv_like

状态：未见显式分支，见属性与代码

### [search_discover_item_story_item_footer](index.html#search_discover_item_story_item_footer)

UIRoundCornerConstraintLayout  · ConstraintLayout

状态：未见显式分支，见属性与代码

### [search_history_fragment](index.html#search_history_fragment)

ConstraintLayout  · 

状态：未见显式分支，见属性与代码

### [search_label_banner_widget](index.html#search_label_banner_widget)

FrameLayout  · banner_placeholder / banner

状态：移除 banner

### [search_label_fragment](index.html#search_label_fragment)

FrameLayout  · empty / failure / srl_layout / sweep_light_view

状态：移除 empty；移除 failure；移除 sweep_light_view

### [search_main_activity](index.html#search_main_activity)

FrameLayout  · discover_fragment_container

状态：未见显式分支，见属性与代码

### [search_main_fragment](index.html#search_main_fragment)

ConstraintLayout  · ll_search_input / discover_fragment_container_v1 / discover_fragment_container_v2 / search_fragment_container

状态：移除 v_search_divider；移除 tv_search_action；移除 tv_search_cancel；移除 discover_fragment_container_v1；移除 discover_fragment_container_v2

### [search_main_layout_v2](index.html#search_main_layout_v2)

LinearLayout vertical · tablayout / search_vp

状态：未见显式分支，见属性与代码

### [search_normal_list_story_item](index.html#search_normal_list_story_item)

ConstraintLayout  · iv_img / iv_bg / iv_tag / iv_tag_new / tv_story_name / tv_introduction / iv_like / tv_like / tv_author_name / tv_ai_risk_tips

状态：移除 iv_tag；移除 iv_tag_new；移除 tv_introduction

### [search_result_child_fragment](index.html#search_result_child_fragment)

ConstraintLayout  · srl_layout / lsv_load_state

状态：未见显式分支，见属性与代码

### [search_result_fragment](index.html#search_result_fragment)

ConstraintLayout  · tablayout / vp / load_state

状态：未见显式分支，见属性与代码

### [server_push_ui_service_self_harm_care](index.html#server_push_ui_service_self_harm_care)

RoundFrameLayout  · NestedScrollView

状态：未见显式分支，见属性与代码

### [setting_activity_account_manager](index.html#setting_activity_account_manager)

FrameLayout  · account_manager_fragment_wrapper

状态：未见显式分支，见属性与代码

### [setting_activity_setting_creator](index.html#setting_activity_setting_creator)

FrameLayout  · creator_setting_fragment_wrapper

状态：未见显式分支，见属性与代码

### [setting_fragment_setting_creator](index.html#setting_fragment_setting_creator)

LinearLayout vertical · new_navigation_bar / ll_settings_wrapper / tv_desc

状态：移除 ll_settings_wrapper；移除 tv_desc

### [setting_item_text_arrow_view](index.html#setting_item_text_arrow_view)

FrameLayout  · item_view

状态：item_view 状态表 @drawable/item_selector

### [setting_item_text_view](index.html#setting_item_text_view)

FrameLayout  · item_view

状态：item_view 状态表 @drawable/item_selector

### [setting_layout_setting_center_footer](index.html#setting_layout_setting_center_footer)

LinearLayout vertical · tv_user_info / tv_workflow_info / tv_app_version / tv_icp / ll_text_link / tv_llm_tips

状态：移除 tv_user_info；移除 tv_workflow_info；移除 tv_llm_tips

### [share_common_share_layout_panel_dialog](index.html#share_common_share_layout_panel_dialog)

LinearLayout vertical · fl_dialog_header / rl_share_dialogue / rl_row_1 / rl_row_2

状态：移除 iv_close

### [share_common_share_layout_panel_item](index.html#share_common_share_layout_panel_item)

LinearLayout vertical · img_app_icon / tv_app_name

状态：未见显式分支，见属性与代码

### [share_common_share_layout_panel_view](index.html#share_common_share_layout_panel_view)

ConstraintLayout vertical · tv_dialog_title / iv_close / rl_row

状态：移除 iv_close

### [story_panel_common_biz_plot_story_creation_dialog](index.html#story_panel_common_biz_plot_story_creation_dialog)

RoundLinearLayout vertical · drag_handle / ll_actions

状态：未见显式分支，见属性与代码

### [tab_common_icon_style_story_tab_item](index.html#tab_common_icon_style_story_tab_item)

merge vertical · fl_icon_container / fl_red_dot / sdv_corner

状态：移除 iv_icon_mask；移除 lottie_view

### [tab_common_red_dot](index.html#tab_common_red_dot)

merge  · iv_red_dot / tv_red_dot

状态：移除 iv_red_dot；移除 tv_red_dot

### [tab_common_text_style_story_tab_item](index.html#tab_common_text_style_story_tab_item)

merge vertical · tv_tab_title / fl_red_dot

状态：未见显式分支，见属性与代码

### [teen_protection_activity_introduce](index.html#teen_protection_activity_introduce)

RelativeLayout  · teen_status_bar_space / titlebar / teen_title_back / fragment_container

状态：未见显式分支，见属性与代码

### [teen_protection_activity_set_password](index.html#teen_protection_activity_set_password)

ConstraintLayout  · teen_status_bar_space / teen_title / teen_title_back / fragment_container

状态：未见显式分支，见属性与代码

### [teen_protection_activity_time_lock](index.html#teen_protection_activity_time_lock)

ConstraintLayout vertical · teen_status_bar_space / teen_title / fragment_container

状态：未见显式分支，见属性与代码

### [teen_protection_activity_translucent](index.html#teen_protection_activity_translucent)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [teen_protection_activity_webview](index.html#teen_protection_activity_webview)

RelativeLayout  · teen_status_bar_space / teen_title / teen_title_back / teen_webview_container

状态：未见显式分支，见属性与代码

### [teen_protection_debug_activity](index.html#teen_protection_debug_activity)

ConstraintLayout  · teen_status_bar_space / teen_debug_back / teen_debug_dialog / teen_check_password / teen_time_limit_et_container / teen_time_limit_btn / teen_time_limit_switch / teen_time_curfew_tv / teen_time_curfew_start_btn / teen_time_curfew_end_btn / teen_time_curfew_btn / teen_time_curfew_switch / teen_debug_mode / teen_debug_mode_switch / teen_debug_skip_dialog / teen_debug_skip_dialog_switch / teen_debug_server_time / teen_debug_server_time_switch / teen_debug_monitor / teen_debug_monitor_switch / teen_debug_lock_restart / teen_debug_lock_restart_switch / teen_debug_default_ui / teen_debug_default_ui_switch / teen_token_loop_btn

状态：未见显式分支，见属性与代码

### [teen_protection_dialog_guide_normal](index.html#teen_protection_dialog_guide_normal)

ConstraintLayout  · teen_dialog_bg / teen_dialog_title / teen_dialog_content / teen_dialog_open / teen_dialog_open_arrow / teen_dialog_i_know

状态：未见显式分支，见属性与代码

### [teen_protection_fragment_curfew](index.html#teen_protection_fragment_curfew)

LinearLayout vertical · txt_title / edit_time_lock_password / txt_desc / btn_forget_password

状态：未见显式分支，见属性与代码

### [teen_protection_fragment_introduce](index.html#teen_protection_fragment_introduce)

ConstraintLayout  · status_image / ConstraintLayout / anti_addiction_test_scrollview / anti_addiction_test_scrollview_shadow / open_anti_addiction_button / close_anti_addiction_button / change_pwd_button

状态：移除 status_icon_enabled；移除 status_icon_disabled；移除 status_content_3；移除 anti_addiction_test_scrollview_shadow；移除 open_anti_addiction_button；移除 close_anti_addiction_button；移除 change_pwd_button

### [teen_protection_fragment_set_password](index.html#teen_protection_fragment_set_password)

LinearLayout vertical · title_hint / edit_time_lock_password / pwd_setting_description / forget_password

状态：未见显式分支，见属性与代码

### [teen_protection_fragment_time_lock](index.html#teen_protection_fragment_time_lock)

LinearLayout vertical · txt_title / edit_time_lock_password / txt_desc / btn_forget_password

状态：未见显式分支，见属性与代码

### [ugc_activity_generating_page](index.html#ugc_activity_generating_page)

ConstraintLayout  · okBtn / generatingContent

状态：未见显式分支，见属性与代码

### [ugc_activity_music_selector](index.html#ugc_activity_music_selector)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [ugc_activity_select_mixin_voice](index.html#ugc_activity_select_mixin_voice)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [ugc_activity_story_config_info](index.html#ugc_activity_story_config_info)

ConstraintLayout vertical · view_main_bg / toolbar / list / lsv_load_state

状态：未见显式分支，见属性与代码

### [ugc_agent_bot_fragment_im_bot](index.html#ugc_agent_bot_fragment_im_bot)

ConstraintLayout  · chat_list / it_mask

状态：移除 it_mask

### [ugc_agent_bot_game_load_view](index.html#ugc_agent_bot_game_load_view)

RelativeLayout  · LinearLayout

状态：未见显式分支，见属性与代码

### [ugc_agent_bot_item_call_tips](index.html#ugc_agent_bot_item_call_tips)

ConstraintLayout  · tip_wrap / bottom_padding

状态：移除 bottom_padding

### [ugc_agent_bot_item_llm_summary_chat](index.html#ugc_agent_bot_item_llm_summary_chat)

ConstraintLayout vertical · iv_selected / rl_content / icon_like_lottie / icon_message_error / chat_bottom_action_bar / bubble_barrier / btn_to_publish

状态：移除 iv_selected；移除 expand_collapse_icon；移除 icon_like_lottie；移除 icon_message_error；移除 chat_bottom_action_bar；移除 btn_to_publish

### [ugc_agent_bot_item_npc_chat](index.html#ugc_agent_bot_item_npc_chat)

ConstraintLayout vertical · iv_selected / rl_content / icon_like_lottie / icon_message_error / chat_bottom_action_bar / bubble_barrier / btn_summary

状态：移除 iv_selected；移除 icon_like_lottie；移除 icon_message_error；移除 chat_bottom_action_bar；移除 btn_summary

### [ugc_agent_bot_item_placeholder_chat](index.html#ugc_agent_bot_item_placeholder_chat)

ConstraintLayout  · tip_wrap

状态：未见显式分支，见属性与代码

### [ugc_agent_bot_item_player_chat](index.html#ugc_agent_bot_item_player_chat)

ConstraintLayout  · fl_selected_content / ll_content

状态：移除 iv_selected；移除 icon_message_error

### [ugc_agent_bot_item_setting_update](index.html#ugc_agent_bot_item_setting_update)

ConstraintLayout  · tip_wrap

状态：未见显式分支，见属性与代码

### [ugc_agent_bot_item_summary_chat](index.html#ugc_agent_bot_item_summary_chat)

ConstraintLayout vertical · LinearLayout

状态：移除 iv_selected

### [ugc_agent_bot_widget_chat_list](index.html#ugc_agent_bot_widget_chat_list)

ConstraintLayout  · smart_refresh_layout

状态：未见显式分支，见属性与代码

### [ugc_agent_bot_widget_im_top_mask](index.html#ugc_agent_bot_widget_im_top_mask)

ConstraintLayout  · fl_mask

状态：未见显式分支，见属性与代码

### [ugc_agent_fragment_background](index.html#ugc_agent_fragment_background)

FrameLayout  · background_image_view / background_lottie_view / tv_ai_risk_tips

状态：未见显式分支，见属性与代码

### [ugc_agent_fragment_bot_game_view](index.html#ugc_agent_fragment_bot_game_view)

FrameLayout  · im_background / bot_gesture_layout / fragment_container_debug_panel / container_agent_inspiration / loading_view

状态：移除 im_background；移除 fragment_container_debug_panel；移除 loading_view

### [ugc_agent_fragment_debug_chat](index.html#ugc_agent_fragment_debug_chat)

ConstraintLayout  · content

状态：未见显式分支，见属性与代码

### [ugc_agent_inspiration_layout](index.html#ugc_agent_inspiration_layout)

ConstraintLayout vertical · tv_npc_saying / inspiration_layout

状态：未见显式分支，见属性与代码

### [ugc_agent_layout_item_view_debug_chat_info](index.html#ugc_agent_layout_item_view_debug_chat_info)

UIRoundCornerConstraintLayout  · tv_content / tv_index / tv_info

状态：未见显式分支，见属性与代码

### [ugc_agent_main_activity_layout](index.html#ugc_agent_main_activity_layout)

UIRoundCornerLinearLayout vertical · ugc_agent_fragment_container

状态：未见显式分支，见属性与代码

### [ugc_agent_main_fragment_layout](index.html#ugc_agent_main_fragment_layout)

TouchHookLinearLayout vertical · card_view

状态：未见显式分支，见属性与代码

### [ugc_album_photo_item_layout](index.html#ugc_album_photo_item_layout)

ConstraintLayout  · fl_lottie / ll_not_success_status_cover_layout / ll_not_success_status_cover / sdv_main_image / tv_tag_left_top / fl_bottom_gradient / fl_tag_top_right / tv_tag_bottom_left / iv_tag_bottom_left

状态：移除 ll_not_success_status_cover_layout；移除 fl_tag_top_right

### [ugc_auth_guest_bot_dialog_layout](index.html#ugc_auth_guest_bot_dialog_layout)

ConstraintLayout  · close_icon / top_image / tv_title / tv_sub_title / btn_confirm / btn_cancel / View

状态：未见显式分支，见属性与代码

### [ugc_auth_guide_dialog_layout](index.html#ugc_auth_guide_dialog_layout)

ConstraintLayout  · img_top / tv_title / tv_sub_title / btn_confirm / btn_cancel / View

状态：未见显式分支，见属性与代码

### [ugc_auto_creator_doing](index.html#ugc_auto_creator_doing)

ConstraintLayout  · generating_content / cv_btn

状态：未见显式分支，见属性与代码

### [ugc_auto_creator_done](index.html#ugc_auto_creator_done)

ConstraintLayout  · LinearLayout / cv_btn

状态：未见显式分支，见属性与代码

### [ugc_auto_creator_fragment](index.html#ugc_auto_creator_fragment)

ConstraintLayout  · content_root / load_state

状态：移除 status_doing；移除 status_done

### [ugc_bgm_tagged_item](index.html#ugc_bgm_tagged_item)

RelativeLayout  · bgm_cover_ly / bgm_tv_title / bgm_tag_show / iv_bgm_select / line

状态：bgm_cover_ly 状态表 @drawable/ugc_bgm_cover_bg；移除 iv_bgm_select

### [ugc_bord_image_state_ly](index.html#ugc_bord_image_state_ly)

merge  · image_content / LinearLayout

状态：未见显式分支，见属性与代码

### [ugc_bottom_sheet_role_selection](index.html#ugc_bottom_sheet_role_selection)

ConstraintLayout  · title_container_ly / rvRoleList / btnConfirm

状态：未见显式分支，见属性与代码

### [ugc_bottom_sheet_role_selection_item](index.html#ugc_bottom_sheet_role_selection_item)

ConstraintLayout  · ivCheckbox / ivRoleAvatar / replace_holder / tvRoleName

状态：ivCheckbox 状态表 @drawable/ugc_multi_role_checkbox

### [ugc_character_ai_gen_tips](index.html#ugc_character_ai_gen_tips)

RelativeLayout  · aiPromptView / aiPromptIcon / TextView

状态：移除 aiPromptIcon

### [ugc_common_ai_generate](index.html#ugc_common_ai_generate)

RoundLinearLayout horizontal · aiGenerateIcon / aiGenerateText

状态：未见显式分支，见属性与代码

### [ugc_common_board_paragraph_editor_layout](index.html#ugc_common_board_paragraph_editor_layout)

FrameLayout  · ugc_text_edit_view

状态：未见显式分支，见属性与代码

### [ugc_common_create_entrance_activity](index.html#ugc_common_create_entrance_activity)

FragmentContainerView  · 

状态：未见显式分支，见属性与代码

### [ugc_common_import_create_role_item_view](index.html#ugc_common_import_create_role_item_view)

ConstraintLayout  · RoundFrameLayout

状态：未见显式分支，见属性与代码

### [ugc_common_import_role_item_avatar_view](index.html#ugc_common_import_role_item_avatar_view)

FrameLayout  · role_avatar_view

状态：未见显式分支，见属性与代码

### [ugc_common_import_role_item_view](index.html#ugc_common_import_role_item_view)

ConstraintLayout  · role_select_check_box / import_role_item_avatar_layout / enter_role_preview_icon / content_layout

状态：role_select_check_box 状态表 @drawable/ui_components_checkbox；移除 sub_title；移除 user_play_container

### [ugc_common_import_role_list_fragment](index.html#ugc_common_import_role_list_fragment)

ConstraintLayout  · toolbar / role_list_layout / complete_icon

状态：未见显式分支，见属性与代码

### [ugc_common_lottie_60_loading_wrapper_layout](index.html#ugc_common_lottie_60_loading_wrapper_layout)

merge vertical · lottie_loading_view / tv_tips

状态：未见显式分支，见属性与代码

### [ugc_common_more_config_view](index.html#ugc_common_more_config_view)

merge  · tv_title / iv_more

状态：未见显式分支，见属性与代码

### [ugc_common_paragraph_editor_layout](index.html#ugc_common_paragraph_editor_layout)

FrameLayout  · ugc_text_edit_view

状态：未见显式分支，见属性与代码

### [ugc_common_paragraph_select_role_tools_layout](index.html#ugc_common_paragraph_select_role_tools_layout)

LinearLayout horizontal · FrameLayout

状态：未见显式分支，见属性与代码

### [ugc_common_paragraph_tool_bar_add_segement_layout](index.html#ugc_common_paragraph_tool_bar_add_segement_layout)

RoundLinearLayout horizontal · ImageView / TextView

状态：未见显式分支，见属性与代码

### [ugc_common_paragraph_tool_bar_custom_layout](index.html#ugc_common_paragraph_tool_bar_custom_layout)

LinearLayout horizontal · rl_root

状态：未见显式分支，见属性与代码

### [ugc_common_paragraph_tool_bar_player_layout](index.html#ugc_common_paragraph_tool_bar_player_layout)

RoundLinearLayout horizontal · bg_avatar / roleName

状态：未见显式分支，见属性与代码

### [ugc_common_paragraph_tool_bar_separator_layout](index.html#ugc_common_paragraph_tool_bar_separator_layout)

FrameLayout  · View

状态：未见显式分支，见属性与代码

### [ugc_common_redraw_tips_btn_layout](index.html#ugc_common_redraw_tips_btn_layout)

UIRoundCornerLinearLayout horizontal · AppCompatImageView / TextView / iv_close

状态：未见显式分支，见属性与代码

### [ugc_common_role_form_fragment](index.html#ugc_common_role_form_fragment)

ConstraintLayout  · role_form_sv_container / role_form_nav_button / role_form_toolbar_shape_view / role_form_navigation_bar

状态：移除 botCharacterSyncTips；移除 advanced_settings_title；移除 advanced_settings_list；移除 private_visibility_entry；移除 advanced_settings_divider；移除 ai_generated_watermark；移除 shim_view；移除 role_form_toolbar_shape_view

### [ugc_common_role_image_view](index.html#ugc_common_role_image_view)

RoundConstraintLayout  · create_image_layout / loading_layout / role_image / image_library / image_expand_icon

状态：移除 create_image_layout；移除 loading_layout；移除 role_image；移除 image_library；移除 image_expand_icon

### [ugc_common_role_image_widget](index.html#ugc_common_role_image_widget)

LinearLayout vertical · role_image_container / error_tips

状态：移除 error_tips

### [ugc_common_role_item_avatar_view](index.html#ugc_common_role_item_avatar_view)

FrameLayout  · role_avatar_view

状态：未见显式分支，见属性与代码

### [ugc_common_role_item_base_avatar_view](index.html#ugc_common_role_item_base_avatar_view)

RoundFrameLayout  · role_avatar / role_empty_avatar / role_avatar_generating_percent / role_add_icon / user_card

状态：移除 role_avatar；移除 role_empty_avatar；移除 role_avatar_generating_percent；移除 role_add_icon；移除 user_card

### [ugc_common_role_item_view](index.html#ugc_common_role_item_view)

ConstraintLayout  · role_item_avatar_layout / role_name / role_edit_tag_container / user_tag

状态：移除 role_name；移除 role_edit_tag_container；移除 user_tag

### [ugc_common_role_list_layout](index.html#ugc_common_role_list_layout)

ConstraintLayout  · title_text / edit_icon_text / role_list / import_role_view

状态：移除 role_list；移除 import_role_view

### [ugc_common_role_list_recyclerview](index.html#ugc_common_role_list_recyclerview)

merge  · role_list_rv

状态：未见显式分支，见属性与代码

### [ugc_common_spokesman_span_layout](index.html#ugc_common_spokesman_span_layout)

LinearLayout horizontal · rl_bg / tv_colon

状态：未见显式分支，见属性与代码

### [ugc_common_template_list_detail_activity](index.html#ugc_common_template_list_detail_activity)

FragmentContainerView  · 

状态：未见显式分支，见属性与代码

### [ugc_common_template_list_detail_layout](index.html#ugc_common_template_list_detail_layout)

LinearLayout vertical · new_navigation_bar / template_list_detail_layout

状态：未见显式分支，见属性与代码

### [ugc_common_template_list_detail_normal_item](index.html#ugc_common_template_list_detail_normal_item)

FrameLayout  · detail_container

状态：移除 no_template_text

### [ugc_common_text_edit_view](index.html#ugc_common_text_edit_view)

merge  · topLayout / fl_edit

状态：移除 aiPromptView；移除 aiPromptIcon；移除 title_left_icon；移除 tv_debug_chapter；禁用 tv_debug_chapter；移除 tips_icon；移除 tv_input_length；移除 maxLengthTips；移除 tv_tips；移除 slotGroup；移除 customGroup；移除 icon_edit

### [ugc_creation_activity](index.html#ugc_creation_activity)

FragmentContainerView  · 

状态：未见显式分支，见属性与代码

### [ugc_creation_fragment](index.html#ugc_creation_fragment)

ConstraintLayout  · vp / entranceTabsLayout

状态：未见显式分支，见属性与代码

### [ugc_creation_video_fragement_layout](index.html#ugc_creation_video_fragement_layout)

ConstraintLayout  · applyBg / navigation_content_holder / newNavigationBar / container

状态：移除 applyBg；占位 navigation_content_holder

### [ugc_custom_image_upload_view_layout](index.html#ugc_custom_image_upload_view_layout)

UIRoundCornerFrameLayout  · fl_upload / sd_image / btn_replace_reference_image

状态：移除 ll_loading；移除 sd_image

### [ugc_dialog_custom_open_story_guide](index.html#ugc_dialog_custom_open_story_guide)

ConstraintLayout  · content_layout

状态：未见显式分支，见属性与代码

### [ugc_dialog_full_drawing_style_selecting](index.html#ugc_dialog_full_drawing_style_selecting)

RoundConstraintLayout  · new_navigation_bar / recycler_view

状态：未见显式分支，见属性与代码

### [ugc_dialog_gen_image_model_selecting](index.html#ugc_dialog_gen_image_model_selecting)

RoundConstraintLayout  · tv_title / iv_close / recycler_view

状态：未见显式分支，见属性与代码

### [ugc_dialog_half_drawing_style_selecting](index.html#ugc_dialog_half_drawing_style_selecting)

RoundConstraintLayout  · new_navigation_bar / recycler_view / btn_confirm

状态：未见显式分支，见属性与代码

### [ugc_drama_read_only_reference_item](index.html#ugc_drama_read_only_reference_item)

FrameLayout  · RoundConstraintLayout

状态：未见显式分支，见属性与代码

### [ugc_eap_picture_item](index.html#ugc_eap_picture_item)

ConstraintLayout  · selected_color_bg

状态：移除 errTipsLayout；移除 loadingPercentLayout

### [ugc_edit_auto_picture_preview](index.html#ugc_edit_auto_picture_preview)

CardView  · ConstraintLayout

状态：移除 cl_select；移除 tvAvatarReview；移除 imageGenerateTips

### [ugc_edit_auto_picture_prompt](index.html#ugc_edit_auto_picture_prompt)

CardView  · ConstraintLayout

状态：未见显式分支，见属性与代码

### [ugc_edit_auto_picture_submit](index.html#ugc_edit_auto_picture_submit)

ConstraintLayout  · cv_btn / cv_btn_next

状态：移除 cv_btn_next

### [ugc_edit_entry_activity](index.html#ugc_edit_entry_activity)

View  · 

状态：未见显式分支，见属性与代码

### [ugc_edit_game_icon_fragment](index.html#ugc_edit_game_icon_fragment)

ConstraintLayout  · toolbar / NestedScrollView

状态：未见显式分支，见属性与代码

### [ugc_edit_image_view_bottom_button](index.html#ugc_edit_image_view_bottom_button)

ConstraintLayout  · UIRoundCornerFrameLayout

状态：未见显式分支，见属性与代码

### [ugc_edit_more_settings_layout](index.html#ugc_edit_more_settings_layout)

LinearLayout vertical · toolbar / scrollContainer

状态：移除 botCharacterSyncTips；移除 more_settings_new_view；移除 story_permission_settings_title；移除 more_settings_view

### [ugc_edit_picture_view_pager](index.html#ugc_edit_picture_view_pager)

ConstraintLayout  · rv_content

状态：未见显式分支，见属性与代码

### [ugc_edit_story_role_icon_layout](index.html#ugc_edit_story_role_icon_layout)

FrameLayout  · container_layout

状态：未见显式分支，见属性与代码

### [ugc_entry_activity](index.html#ugc_entry_activity)

ConstraintLayout  · toolbar / tv_create_title / rll_custom_mode / rll_intelligent_mode / tv_tips

状态：未见显式分支，见属性与代码

### [ugc_fragment_edit_pic_prompt](index.html#ugc_fragment_edit_pic_prompt)

ConstraintLayout  · titleBar / imageGenerateWidget / bottomNavLayout

状态：未见显式分支，见属性与代码

### [ugc_fragment_edit_story_basic](index.html#ugc_fragment_edit_story_basic)

LinearLayout vertical · toolbar / ScrollView

状态：移除 story_introduction

### [ugc_fragment_generate_role](index.html#ugc_fragment_generate_role)

ConstraintLayout  · navigation_content_holder / newNavigationBar / bottomNavLayout / input_container / FrameLayout

状态：占位 navigation_content_holder；移除 bottomNavLayout；移除 fragment_container

### [ugc_fragment_pinch_image](index.html#ugc_fragment_pinch_image)

ConstraintLayout  · newNavigationBar / newGotoPhotoGroup / bottomNavLayout / imageGenerateWidget

状态：移除 newGotoPhotoGroup；移除 bottomNavLayout

### [ugc_fragment_plot_block](index.html#ugc_fragment_plot_block)

ConstraintLayout  · cardView

状态：未见显式分支，见属性与代码

### [ugc_fragment_plot_option](index.html#ugc_fragment_plot_option)

ConstraintLayout  · recycler_view

状态：未见显式分支，见属性与代码

### [ugc_fragment_plot_option_dialog](index.html#ugc_fragment_plot_option_dialog)

UIRoundCornerConstraintLayout vertical · plot_option_container / music_selector_container

状态：移除 music_selector_container

### [ugc_fragment_plot_story](index.html#ugc_fragment_plot_story)

ConstraintLayout vertical · toolbar / bottomNavLayout / slotView / roleListWrapper / imageGenerateWidget / blockViewStub / fragment_container

状态：移除 bottomNavLayout；延迟 blockViewStub；移除 fragment_container

### [ugc_fragment_plot_story_chapter_preview](index.html#ugc_fragment_plot_story_chapter_preview)

FragmentContainerView  · 

状态：未见显式分支，见属性与代码

### [ugc_fragment_plot_story_chapter_preview_x_mode](index.html#ugc_fragment_plot_story_chapter_preview_x_mode)

FrameLayout  · recycler_view / load_state

状态：移除 load_state

### [ugc_fragment_plot_story_form](index.html#ugc_fragment_plot_story_form)

ConstraintLayout  · story_form_content_container / navBottomBtn

状态：移除 fl_menu

### [ugc_fragment_plot_story_preview](index.html#ugc_fragment_plot_story_preview)

ConstraintLayout vertical · ll_toolbar / tab_layout / view_pager

状态：未见显式分支，见属性与代码

### [ugc_fragment_simple_mode_dialog](index.html#ugc_fragment_simple_mode_dialog)

UIRoundCornerConstraintLayout vertical · title_area / close / loadState / contentLayout

状态：未见显式分支，见属性与代码

### [ugc_fragment_simple_mode_dialog_loading_view](index.html#ugc_fragment_simple_mode_dialog_loading_view)

LinearLayout vertical · loadingView / stateTips

状态：未见显式分支，见属性与代码

### [ugc_fragment_simple_mode_role_name_item](index.html#ugc_fragment_simple_mode_role_name_item)

UIRoundCornerLinearLayout vertical · roleName

状态：未见显式分支，见属性与代码

### [ugc_fragment_story_combine](index.html#ugc_fragment_story_combine)

ConstraintLayout  · navigation_content_holder / newNavigationBar / vp

状态：占位 navigation_content_holder

### [ugc_gallery_item_layout](index.html#ugc_gallery_item_layout)

ConstraintLayout  · gallery_item_image / gallery_item_loading_image / gallery_item_image_count_tv / gallery_item_image_illegal_tv / gallery_item_select_check_box

状态：占位 gallery_item_image_count_tv；占位 gallery_item_image_illegal_tv；占位 gallery_item_select_check_box；gallery_item_select_check_box 状态表 @drawable/ugc_gallery_item_checkbox

### [ugc_gallery_list_fragment](index.html#ugc_gallery_list_fragment)

FrameLayout  · gallery_list_rfl_layout / gallery_list_load_state

状态：移除 gallery_list_load_state

### [ugc_gallery_main_fragment](index.html#ugc_gallery_main_fragment)

ConstraintLayout  · top_bar_host / gallery_vp / gallery_action_container

状态：占位 toolbar_manager_tv；移除 gallery_action_container；移除 delete_img_loading

### [ugc_gen_image_add_ly](index.html#ugc_gen_image_add_ly)

ConstraintLayout  · entry_theme_bg / entry_bg / entry_content

状态：移除 gen_image_list_item_container

### [ugc_gen_image_background_fragment](index.html#ugc_gen_image_background_fragment)

ConstraintLayout  · gen_image_view_pager

状态：未见显式分支，见属性与代码

### [ugc_gen_image_bottom_op_fragment](index.html#ugc_gen_image_bottom_op_fragment)

ConstraintLayout  · ugc_gen_image_notice_ly / ugc_gen_image_list_ly / ugc_gen_image_prompt_ly / ugc_gen_image_button_entry_ly

状态：未见显式分支，见属性与代码

### [ugc_gen_image_button_entry_ly](index.html#ugc_gen_image_button_entry_ly)

LinearLayoutWIthIntercept horizontal · iv_download / btn_right_container

状态：未见显式分支，见属性与代码

### [ugc_gen_image_edit_gen_style_bottom_fragment](index.html#ugc_gen_image_edit_gen_style_bottom_fragment)

ConstraintLayout  · navigation_bar_container / plot_board_text / gen_img_edit_content / btn_gen_img

状态：移除 plot_board_text；移除 need_redraw_tips；移除 gen_img_loading

### [ugc_gen_image_list_item_ly](index.html#ugc_gen_image_list_item_ly)

ConstraintLayout  · gen_image_list_item_ly

状态：移除 gen_image_sweep_light_container；移除 gen_image_list_selected_border；移除 gen_image_failed_content

### [ugc_gen_image_list_load_more_stub](index.html#ugc_gen_image_list_load_more_stub)

FrameLayout  · ugc_gen_image_list_load_more_stub

状态：未见显式分支，见属性与代码

### [ugc_gen_image_list_ly](index.html#ugc_gen_image_list_ly)

RelativeLayout  · gen_image_list / ugc_gen_image_add_ly

状态：未见显式分支，见属性与代码

### [ugc_gen_image_loading_tips](index.html#ugc_gen_image_loading_tips)

RelativeLayout  · loading_content

状态：移除 loading_component_ly；loading_retry 状态表 @color/ugc_gen_image_loading_retry_text

### [ugc_gen_image_notice_ly](index.html#ugc_gen_image_notice_ly)

RelativeLayout  · ugc_gen_image_notice_iv / ugc_gen_image_notice_tv

状态：移除 gen_image_list_container

### [ugc_gen_image_pager_item](index.html#ugc_gen_image_pager_item)

ConstraintLayout  · gen_image_background / gen_image_gradiant_bg / gen_image_solid_bg / tv_ai_risk_tips / gen_image_loading

状态：占位 gen_image_gradiant_bg；占位 gen_image_solid_bg；移除 tv_ai_risk_tips

### [ugc_gen_image_prompt_ly](index.html#ugc_gen_image_prompt_ly)

RelativeLayout  · prompt_desc_tv / prompt_error_iv / prompt_action_iv

状态：移除 prompt_error_iv；移除 prompt_action_iv

### [ugc_gen_image_root_fragment](index.html#ugc_gen_image_root_fragment)

ConstraintLayout  · CardView

状态：ugc_collection_img 状态表 @drawable/ugc_collection_icon

### [ugc_gen_image_turing_common_bottom_fragment](index.html#ugc_gen_image_turing_common_bottom_fragment)

ConstraintLayout  · title_container_ly / ll_content

状态：移除 customModeLayout；移除 gen_img_loading

### [ugc_gen_img_by_img_bottom_sheet](index.html#ugc_gen_img_by_img_bottom_sheet)

ConstraintLayout  · fl_transparent_bg / fl_hide_keyboard_area / img_close_icon / ll_content

状态：移除 gen_img_loading

### [ugc_gen_img_by_img_bottom_sheet_v2](index.html#ugc_gen_img_by_img_bottom_sheet_v2)

LinearLayout vertical · view_bottom_shadow / fl_input_wrapper / view_keyboard_placeholder

状态：移除 img_comment_send

### [ugc_gen_img_i2i_case](index.html#ugc_gen_img_i2i_case)

LinearLayout vertical · AppCompatTextView / ConstraintLayout

状态：未见显式分支，见属性与代码

### [ugc_gen_img_role_icon_layout](index.html#ugc_gen_img_role_icon_layout)

FrameLayout  · container_layout

状态：未见显式分支，见属性与代码

### [ugc_gen_prompt_display_bottom_fragment](index.html#ugc_gen_prompt_display_bottom_fragment)

ConstraintLayout  · new_navigation_bar / fl_edt_prompt / btn_gen_img

状态：占位 top_indicator；占位 bottom_indicator

### [ugc_gen_role_costum_mode](index.html#ugc_gen_role_costum_mode)

FrameLayout  · customMode

状态：未见显式分支，见属性与代码

### [ugc_generate_image_title](index.html#ugc_generate_image_title)

LinearLayout horizontal · desc_icon / desc_text

状态：未见显式分支，见属性与代码

### [ugc_goto_photo_group](index.html#ugc_goto_photo_group)

ConstraintLayout  · goto_photo_group_linear_layout / redDot

状态：移除 redDot

### [ugc_icon_edit_view](index.html#ugc_icon_edit_view)

merge  · tv_title / fl_image / arrow

状态：移除 tv_desc；移除 ivAdd；移除 errorSlotImage

### [ugc_image_edit_view](index.html#ugc_image_edit_view)

merge  · tv_fix / ll_title_area / ConstraintLayout

状态：移除 imageEditGoTop；移除 tipsLayout；移除 bottomReviewTips

### [ugc_image_upload_view_layout](index.html#ugc_image_upload_view_layout)

FrameLayout  · fl_upload / sd_image / refer_image_container

状态：移除 ll_loading；移除 sd_image；移除 refer_image_container

### [ugc_img_gen_video_bottom_fragment](index.html#ugc_img_gen_video_bottom_fragment)

ConstraintLayout  · title_container_ly / gen_img_edit_content / remain_gen_count / btn_gen_img

状态：btn_gen_img 状态表 @drawable/ugc_bg_img_gen_video_button；移除 gen_img_loading；tv_gen_img 状态表 @color/ugc_image_gen_video_button_text

### [ugc_import_role_header_view](index.html#ugc_import_role_header_view)

LinearLayout  · FrameLayout / title

状态：未见显式分支，见属性与代码

### [ugc_import_role_list_activity](index.html#ugc_import_role_list_activity)

LinearLayout vertical · fragment_container

状态：未见显式分支，见属性与代码

### [ugc_import_role_page](index.html#ugc_import_role_page)

ConstraintLayout  · importRoleTitle / srl_layout / nav_btn

状态：未见显式分支，见属性与代码

### [ugc_init_fragment](index.html#ugc_init_fragment)

ConstraintLayout  · 

状态：未见显式分支，见属性与代码

### [ugc_item_drawing_style](index.html#ugc_item_drawing_style)

ConstraintLayout  · img_layout / tv_title / bottom_space

状态：移除 sdv_corner

### [ugc_item_game_icon](index.html#ugc_item_game_icon)

UIRoundCornerFrameLayout  · iv_pic / iv_selected

状态：未见显式分支，见属性与代码

### [ugc_item_gen_img_model](index.html#ugc_item_gen_img_model)

LinearLayout horizontal · iv_image / LinearLayout

状态：未见显式分支，见属性与代码

### [ugc_item_horizontal_selector](index.html#ugc_item_horizontal_selector)

RoundConstraintLayout  · option_icon / tvItemName

状态：未见显式分支，见属性与代码

### [ugc_item_plot_story_preview_chapter_option](index.html#ugc_item_plot_story_preview_chapter_option)

LinearLayout horizontal · ImageView / tv_option

状态：未见显式分支，见属性与代码

### [ugc_item_plot_story_preview_chapter_title](index.html#ugc_item_plot_story_preview_chapter_title)

TextView  · 

状态：未见显式分支，见属性与代码

### [ugc_item_plot_story_preview_storyboard_thumbnail](index.html#ugc_item_plot_story_preview_storyboard_thumbnail)

StoryboardPreviewView  · 

状态：未见显式分支，见属性与代码

### [ugc_item_story_chapter](index.html#ugc_item_story_chapter)

ConstraintLayout  · cl_chapter / space_holder

状态：移除 line3

### [ugc_item_story_chapter_character_header](index.html#ugc_item_story_chapter_character_header)

ConstraintLayout  · characterTitle / storyCharacterEdit / storyCharacterRV / roleListGenerating

状态：移除 storyCharacterEdit；移除 roleListGenerating

### [ugc_item_story_chapter_character_item](index.html#ugc_item_story_chapter_character_item)

UGCStoryRoleImageView  · 

状态：未见显式分支，见属性与代码

### [ugc_item_story_chapter_character_view](index.html#ugc_item_story_chapter_character_view)

ConstraintLayout  · itemLayout / characterName / character_title / deleteRole / editRoleIcon

状态：移除 characterLogo；移除 imageEmptyView；移除 tvLoadingPercent；移除 addRole；移除 character_title；移除 deleteRole；移除 editRoleIcon

### [ugc_item_story_chapter_footer](index.html#ugc_item_story_chapter_footer)

FrameLayout  · UIRoundCornerFrameLayout

状态：未见显式分支，见属性与代码

### [ugc_item_story_chapter_header](index.html#ugc_item_story_chapter_header)

LinearLayout vertical · createTips / storyCharacterLayout / TextView / global_info_container

状态：移除 global_info_container

### [ugc_item_story_config_base_info](index.html#ugc_item_story_config_base_info)

RoundLinearLayout vertical · AppCompatTextView / view_name / line1 / view_intro / line2 / playerName / line3 / playerSetting

状态：未见显式分支，见属性与代码

### [ugc_item_story_config_base_info_new](index.html#ugc_item_story_config_base_info_new)

LinearLayout vertical · AppCompatTextView / view_name / line1 / view_intro / line2 / playerName / line3 / playerSetting

状态：未见显式分支，见属性与代码

### [ugc_item_story_config_chapter](index.html#ugc_item_story_config_chapter)

RoundLinearLayout vertical · tv_title / ll_prologue_wrapper / view_intro / divider3 / view_success_condition / divider4 / view_success_condition_info / divider5 / view_bgm_info

状态：未见显式分支，见属性与代码

### [ugc_item_story_config_chapter_new](index.html#ugc_item_story_config_chapter_new)

LinearLayout vertical · tv_title / ll_prologue_wrapper / view_intro / divider3 / view_success_condition / divider4 / view_success_condition_info / divider5 / view_bgm_info

状态：未见显式分支，见属性与代码

### [ugc_item_story_config_character](index.html#ugc_item_story_config_character)

RoundLinearLayout vertical · tv_character_index / view_name / View / view_config / View / view_style / divider3 / view_speaker / view_mix_speaker

状态：移除 view_mix_speaker

### [ugc_item_story_config_character_new](index.html#ugc_item_story_config_character_new)

LinearLayout vertical · tv_character_index / view_name / View / view_config / View / view_style / divider3 / view_speaker / view_mix_speaker

状态：移除 view_mix_speaker

### [ugc_item_story_config_narration](index.html#ugc_item_story_config_narration)

RoundLinearLayout vertical · tv_title / tv_voice / tv_mix_voice

状态：移除 tv_mix_voice

### [ugc_item_story_config_narration_new](index.html#ugc_item_story_config_narration_new)

LinearLayout vertical · tv_title / tv_voice / tv_mix_voice

状态：移除 tv_mix_voice

### [ugc_item_story_music](index.html#ugc_item_story_music)

ConstraintLayout  · lottie_animation / progress_animation / tv_title / iv_selected / line

状态：占位 progress_animation

### [ugc_item_story_node_img_item](index.html#ugc_item_story_node_img_item)

UGCStoryNodeImgView  · 

状态：未见显式分支，见属性与代码

### [ugc_item_story_opening_role_footer](index.html#ugc_item_story_opening_role_footer)

ConstraintLayout  · openingLayout / ugc_more_settings_view

状态：未见显式分支，见属性与代码

### [ugc_item_story_pic_style](index.html#ugc_item_story_pic_style)

ConstraintLayout  · image_container / tv_name

状态：移除 sdv_corner_mark

### [ugc_item_story_role](index.html#ugc_item_story_role)

UIRoundCornerConstraintLayout  · fl_header / image_edit_2 / cl_content / ugc_more_settings_view

状态：移除 pick_voice_pre；移除 privateVisibilityEntry；移除 advancedSettingsDivider

### [ugc_item_voice](index.html#ugc_item_voice)

ConstraintLayout  · iv_selected / tv_title / tag_show / desc_ly / iv_voice_setup_ly / line

状态：移除 iv_voice_setup_sub

### [ugc_language_item](index.html#ugc_language_item)

ConstraintLayout  · language_item_tv_title / language_item_iv_selected / language_item_line

状态：占位 language_item_iv_selected

### [ugc_layout_drawing_style_embedded_container](index.html#ugc_layout_drawing_style_embedded_container)

merge  · tv_title / tv_gen_model / recycler_view

状态：未见显式分支，见属性与代码

### [ugc_layout_storyboard_edit_view](index.html#ugc_layout_storyboard_edit_view)

merge  · img_view / stub_other_status / stub_empty / stub_generating

状态：延迟 stub_other_status；延迟 stub_empty；延迟 stub_generating

### [ugc_layout_storyboard_preview_view](index.html#ugc_layout_storyboard_preview_view)

merge  · img_view / stub_other_status / stub_generating

状态：延迟 stub_other_status；延迟 stub_generating

### [ugc_live_photo_creation_dialog_layout](index.html#ugc_live_photo_creation_dialog_layout)

LivePhotoCreationLayout  · iv_top_bg / iv_close_icon / scroll_view_wrapper / generate_wrapper

状态：未见显式分支，见属性与代码

### [ugc_live_photo_creation_generate_btn](index.html#ugc_live_photo_creation_generate_btn)

LinearLayout vertical · tv_error_tips / cl_button_wrapper

状态：移除 iv_loading_icon

### [ugc_live_photo_creation_input_edit](index.html#ugc_live_photo_creation_input_edit)

ConstraintLayout  · tabGroup / switch_view

状态：移除 et_text_video

### [ugc_live_photo_creation_input_edit_select_dialogue](index.html#ugc_live_photo_creation_input_edit_select_dialogue)

FrameLayout  · ll_change_img

状态：未见显式分支，见属性与代码

### [ugc_live_photo_creation_select_img](index.html#ugc_live_photo_creation_select_img)

FrameLayout  · iv_img / rtv_change_img

状态：未见显式分支，见属性与代码

### [ugc_llm_picker_dialog_layout](index.html#ugc_llm_picker_dialog_layout)

UIRoundCornerConstraintLayout vertical · title / rv_llm_pick_list

状态：未见显式分支，见属性与代码

### [ugc_llm_picker_item_layout](index.html#ugc_llm_picker_item_layout)

FrameLayout  · LinearLayout / view_divider

状态：rb_selected 状态表 @drawable/ugc_llm_pick_item_select_radio_btn_bg

### [ugc_main_activity](index.html#ugc_main_activity)

FragmentContainerView  · 

状态：未见显式分支，见属性与代码

### [ugc_mix_item_voice](index.html#ugc_mix_item_voice)

RelativeLayout  · iv_selected / lottie_animation / tv_title / tag_show / desc_ly / iv_voice_setup_ly / line

状态：占位 lottie_animation；移除 iv_voice_setup_sub

### [ugc_mix_tab_item_tv](index.html#ugc_mix_tab_item_tv)

TextView  · 

状态：tab_name 状态表 @color/ugc_voice_multi_tab_text_color

### [ugc_mix_turing_ll](index.html#ugc_mix_turing_ll)

ConstraintLayout  · turing_divide / low_tv / pleasant_tv / pitch_slider / pitch_divide / slow_tv / fast_tv / speed_slider / speed_divde / listing_lv

状态：占位 lottie_animation

### [ugc_more_settings_new_view](index.html#ugc_more_settings_new_view)

merge  · LinearLayout

状态：未见显式分支，见属性与代码

### [ugc_more_settings_view](index.html#ugc_more_settings_view)

merge  · LinearLayout

状态：移除 advanced_settings_title

### [ugc_multi_chapter_component](index.html#ugc_multi_chapter_component)

RecyclerView  · 

状态：未见显式分支，见属性与代码

### [ugc_multi_node_img_component](index.html#ugc_multi_node_img_component)

ConstraintLayout  · nodeTitle / nodeListRV

状态：未见显式分支，见属性与代码

### [ugc_nav_bottom_button](index.html#ugc_nav_bottom_button)

merge  · btn_left / btn_mid / btn_right

状态：移除 btn_mid；移除 midLoadingProcess；移除 rightLoadingProcess

### [ugc_navigation_custom_mode_action](index.html#ugc_navigation_custom_mode_action)

RelativeLayout  · AppCompatImageView

状态：未见显式分支，见属性与代码

### [ugc_navigation_story_tabs](index.html#ugc_navigation_story_tabs)

LinearLayout horizontal · plot_story_tab / open_story_tab

状态：未见显式分支，见属性与代码

### [ugc_navigation_video_quota_action](index.html#ugc_navigation_video_quota_action)

LinearLayout horizontal · AppCompatImageView / AppCompatTextView

状态：移除 LinearLayout

### [ugc_new_item_story_config_base_info](index.html#ugc_new_item_story_config_base_info)

RoundLinearLayout vertical · AppCompatTextView / view_name / line1 / view_intro

状态：未见显式分支，见属性与代码

### [ugc_new_item_story_config_base_info_new](index.html#ugc_new_item_story_config_base_info_new)

LinearLayout vertical · AppCompatTextView / view_name / line1 / view_intro / line2 / playerName / line3 / playerSetting

状态：未见显式分支，见属性与代码

### [ugc_new_item_story_config_chapter](index.html#ugc_new_item_story_config_chapter)

RoundLinearLayout vertical · tv_title / ll_prologue_wrapper / view_intro / divider3 / view_success_condition / divider4 / view_success_condition_info / divider5 / view_bgm_info

状态：未见显式分支，见属性与代码

### [ugc_new_item_story_config_chapter_new](index.html#ugc_new_item_story_config_chapter_new)

LinearLayout vertical · tv_title / ll_prologue_wrapper / view_intro / divider3 / view_success_condition / divider4 / view_success_condition_info / divider5 / view_bgm_info

状态：未见显式分支，见属性与代码

### [ugc_new_item_story_config_character](index.html#ugc_new_item_story_config_character)

RoundLinearLayout vertical · tv_character_index / view_name / View / view_config / View / view_style / divider3 / view_speaker / view_mix_speaker

状态：移除 view_mix_speaker

### [ugc_new_item_story_config_character_new](index.html#ugc_new_item_story_config_character_new)

LinearLayout vertical · tv_character_index / view_name / View / view_config / View / view_style / divider3 / view_speaker / view_mix_speaker

状态：移除 view_mix_speaker

### [ugc_new_item_story_config_narration](index.html#ugc_new_item_story_config_narration)

RoundLinearLayout vertical · tv_title / tv_voice / tv_mix_voice

状态：移除 tv_mix_voice

### [ugc_new_item_story_config_narration_new](index.html#ugc_new_item_story_config_narration_new)

LinearLayout vertical · tv_title / tv_voice / tv_mix_voice

状态：移除 tv_mix_voice

### [ugc_node_img_item_view](index.html#ugc_node_img_item_view)

ConstraintLayout  · nodeLayout / nodeName

状态：移除 tvLoadingPercent

### [ugc_npc_chat_view](index.html#ugc_npc_chat_view)

ConstraintLayout  · iv_tachie / ctl_game_content

状态：未见显式分支，见属性与代码

### [ugc_npc_chat_view_small](index.html#ugc_npc_chat_view_small)

ConstraintLayout  · iv_background / iv_tachie / ctl_game_content

状态：未见显式分支，见属性与代码

### [ugc_opening_remark_edit_view](index.html#ugc_opening_remark_edit_view)

merge  · tv_title / fl_edit / tv_tips

状态：移除 tv_input_length；移除 tv_tips

### [ugc_page_fragment](index.html#ugc_page_fragment)

ConstraintLayout  · toolbar / navBtn / contentScrollView

状态：移除 navBtn

### [ugc_parallel_media_select_activity](index.html#ugc_parallel_media_select_activity)

FrameLayout  · parallel_media_select_container

状态：未见显式分支，见属性与代码

### [ugc_pick_edit_view](index.html#ugc_pick_edit_view)

merge  · tv_title / tv_desc / iv_go

状态：未见显式分支，见属性与代码

### [ugc_pick_photo_album_layout](index.html#ugc_pick_photo_album_layout)

RoundConstraintLayout  · tv_title / iv_close_icon / srl_layout / rcl_add_btn

状态：移除 rcl_add_btn；移除 loadingProcess

### [ugc_picture_viewer_fragment](index.html#ugc_picture_viewer_fragment)

ConstraintLayout  · fixed_background / fixed_npc / CardView / toolbar

状态：未见显式分支，见属性与代码

### [ugc_playground_activity](index.html#ugc_playground_activity)

TouchHookLinearLayout vertical · CardView

状态：未见显式分支，见属性与代码

### [ugc_plot_and_open_story_guide](index.html#ugc_plot_and_open_story_guide)

RoundConstraintLayout  · ConstraintLayout

状态：未见显式分支，见属性与代码

### [ugc_plot_option_item_add_plot](index.html#ugc_plot_option_item_add_plot)

UIRoundCornerLinearLayout horizontal · tvTitle / LinearLayout

状态：未见显式分支，见属性与代码

### [ugc_plot_option_item_challenge](index.html#ugc_plot_option_item_challenge)

UIRoundCornerLinearLayout vertical · View / LinearLayout / lly_change_content / View / LinearLayout / seek_bar

状态：未见显式分支，见属性与代码

### [ugc_plot_option_item_delete](index.html#ugc_plot_option_item_delete)

UIRoundCornerLinearLayout vertical · btn_delete

状态：未见显式分支，见属性与代码

### [ugc_plot_option_item_description](index.html#ugc_plot_option_item_description)

UIRoundCornerLinearLayout vertical · ugc_plot_option_description

状态：未见显式分支，见属性与代码

### [ugc_plot_option_item_jump](index.html#ugc_plot_option_item_jump)

UIRoundCornerLinearLayout vertical · picker_jump / View / picker_ending_type / ending_config_layout

状态：未见显式分支，见属性与代码

### [ugc_plot_option_item_media](index.html#ugc_plot_option_item_media)

UIRoundCornerLinearLayout  · picker_bg_music

状态：未见显式分支，见属性与代码

### [ugc_plot_option_item_shim_view](index.html#ugc_plot_option_item_shim_view)

FrameLayout horizontal · 

状态：未见显式分支，见属性与代码

### [ugc_plot_option_item_speech](index.html#ugc_plot_option_item_speech)

RelativeLayout vertical · lly_editor

状态：未见显式分支，见属性与代码

### [ugc_preview_report_dialog](index.html#ugc_preview_report_dialog)

ConstraintLayout  · btn_report / btn_cancel

状态：未见显式分支，见属性与代码

### [ugc_private_visibility_bottom_sheet](index.html#ugc_private_visibility_bottom_sheet)

NestedScrollView  · ConstraintLayout

状态：public_selected 状态表 @drawable/ugc_private_visibility_radio；移除 quota_tips；private_selected 状态表 @drawable/ugc_private_visibility_radio

### [ugc_private_visibility_entry_view](index.html#ugc_private_visibility_entry_view)

merge  · visibility_value / visibility_arrow

状态：未见显式分支，见属性与代码

### [ugc_prompt_bottom_sheet_content](index.html#ugc_prompt_bottom_sheet_content)

ConstraintLayout  · navigationBarContainer / confirmContainer / editorCard / promptAtPanelContainer

状态：禁用 tvConfirm；tvConfirm 状态表 @drawable/ugc_video_prompt_button_bg；移除 tvQuotaBadge；移除 promptEmptyOverlay；移除 promptExtraContainer；移除 promptAtPanelContainer

### [ugc_prompt_submit_button](index.html#ugc_prompt_submit_button)

merge  · LinearLayout

状态：移除 confirmLoading；tvConfirmText 状态表 @color/ugc_video_prompt_button_text

### [ugc_pv_fixed_background_view](index.html#ugc_pv_fixed_background_view)

ConstraintLayout  · fixed_background / vp_multi_content

状态：未见显式分支，见属性与代码

### [ugc_pv_fixed_npc_view](index.html#ugc_pv_fixed_npc_view)

ConstraintLayout  · vp_multi_content / npc_content

状态：未见显式分支，见属性与代码

### [ugc_refer_image_select_item_view](index.html#ugc_refer_image_select_item_view)

UIRoundCornerConstraintLayout  · iv_icon / refer_text / refer_icon

状态：移除 refer_icon

### [ugc_refer_image_view](index.html#ugc_refer_image_view)

LinearLayout horizontal · sd_image_root_view / LinearLayout

状态：未见显式分支，见属性与代码

### [ugc_reference_image_upload_dialog_layout](index.html#ugc_reference_image_upload_dialog_layout)

UIRoundCornerConstraintLayout  · title / ScrollView / btn_confirm / iv_close_icon

状态：未见显式分支，见属性与代码

### [ugc_reference_image_upload_widget_layout](index.html#ugc_reference_image_upload_widget_layout)

FrameLayout  · image_upload_view

状态：未见显式分支，见属性与代码

### [ugc_review_result_popupwindow](index.html#ugc_review_result_popupwindow)

LinearLayout vertical · tipsContent / reasonArrow

状态：未见显式分支，见属性与代码

### [ugc_role_pic_re_gen_card](index.html#ugc_role_pic_re_gen_card)

ConstraintLayout  · view_stroke

状态：未见显式分支，见属性与代码

### [ugc_role_preview](index.html#ugc_role_preview)

ConstraintLayout  · toolbar / sv_container

状态：未见显式分支，见属性与代码

### [ugc_select_bg_music_child_fragment](index.html#ugc_select_bg_music_child_fragment)

ConstraintLayout  · rv

状态：未见显式分支，见属性与代码

### [ugc_select_bg_music_fragment](index.html#ugc_select_bg_music_fragment)

ConstraintLayout  · toolbar / tablayout / vp / load_state

状态：未见显式分支，见属性与代码

### [ugc_select_bg_tagged_music_fragment](index.html#ugc_select_bg_tagged_music_fragment)

ConstraintLayout  · toolbar / tablayout / vp / load_state

状态：未见显式分支，见属性与代码

### [ugc_select_bgm_tagged_child_fragment](index.html#ugc_select_bgm_tagged_child_fragment)

FrameLayout  · bgm_tagged_list / bgm_tagged_load_state

状态：未见显式分支，见属性与代码

### [ugc_select_mix_load_more](index.html#ugc_select_mix_load_more)

FrameLayout  · loading_view / other_loading_view

状态：未见显式分支，见属性与代码

### [ugc_select_mix_voice_child_fragment](index.html#ugc_select_mix_voice_child_fragment)

FrameLayout  · voice_list / voice_load_state_container

状态：未见显式分支，见属性与代码

### [ugc_select_mix_voice_fragment](index.html#ugc_select_mix_voice_fragment)

ConstraintLayout  · toolbar / CoordinatorLayout / load_state

状态：移除 mix_with_turing；移除 pop_layer

### [ugc_select_pic_style_fragment](index.html#ugc_select_pic_style_fragment)

ConstraintLayout  · toolbar / fragmentContainerView

状态：未见显式分支，见属性与代码

### [ugc_select_voice_child_fragment](index.html#ugc_select_voice_child_fragment)

FrameLayout  · voice_refresh_ly / voice_load_state

状态：未见显式分支，见属性与代码

### [ugc_select_voice_fragment](index.html#ugc_select_voice_fragment)

ConstraintLayout  · toolbar / tablayout / vp / create_voice_lv / load_state

状态：占位 create_voice_lv

### [ugc_simple_creation_template_fragement_layout](index.html#ugc_simple_creation_template_fragement_layout)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [ugc_single_bot_style_image](index.html#ugc_single_bot_style_image)

LinearLayout vertical · fl_background / imageStyleName

状态：移除 sdv_corner_mark

### [ugc_slide_tips_view](index.html#ugc_slide_tips_view)

RoundShadowLayout  · slide_tips_tv

状态：未见显式分支，见属性与代码

### [ugc_story_character_independent_bot_new](index.html#ugc_story_character_independent_bot_new)

LinearLayout vertical · roleCheckTitle / createStandaloneRoleLayout / botCharacterCantChangeTips

状态：roleCheckBox 状态表 @drawable/ugc_checkbox；移除 botCharacterCantChangeTips

### [ugc_story_example_child_fragment](index.html#ugc_story_example_child_fragment)

ConstraintLayout  · rv

状态：未见显式分支，见属性与代码

### [ugc_story_example_fragment](index.html#ugc_story_example_fragment)

RelativeLayout  · RoundLinearLayout / load_state

状态：未见显式分支，见属性与代码

### [ugc_story_import_role_item](index.html#ugc_story_import_role_item)

ConstraintLayout  · goRolePreview / selectRoleLayout

状态：roleCheckBox 状态表 @drawable/ui_white_solid_checkbox

### [ugc_story_toolbar_navigation_content](index.html#ugc_story_toolbar_navigation_content)

FrameLayout  · left_icon / title_area / right_container

状态：移除 jump_icon；移除 right_icon

### [ugc_switch_edit_view](index.html#ugc_switch_edit_view)

merge  · container / sc_btn

状态：sc_btn 状态表 @drawable/ugc_bg_switch_track

### [ugc_template](index.html#ugc_template)

ConstraintLayout  · ugc_toolbar / LinearLayout

状态：未见显式分支，见属性与代码

### [ugc_template_list_detail_layout](index.html#ugc_template_list_detail_layout)

FrameLayout  · card_view / new_navigation_bar

状态：未见显式分支，见属性与代码

### [ugc_text_input_dialog_view](index.html#ugc_text_input_dialog_view)

ConstraintLayout  · common_content / ll_edit / tv_desc / line

状态：移除 iv_delete；移除 tv_input_length；移除 tv_desc

### [ugc_timbre_category_layout](index.html#ugc_timbre_category_layout)

FrameLayout  · close_icon_img / LinearLayout

状态：占位 more_ly；占位 gradient_bg

### [ugc_toolbar](index.html#ugc_toolbar)

merge  · fl_wrapper / new_navigation_bar

状态：未见显式分支，见属性与代码

### [ugc_tpl_description_component_layout](index.html#ugc_tpl_description_component_layout)

UIRoundCornerLinearLayout vertical · LinearLayout / body_container

状态：未见显式分支，见属性与代码

### [ugc_two_lines_pick_edit_view](index.html#ugc_two_lines_pick_edit_view)

merge  · tv_title / ll_background

状态：未见显式分支，见属性与代码

### [ugc_userguide_page1](index.html#ugc_userguide_page1)

FrameLayout  · LinearLayout / ugc_userguide_content / ugc_userguide_btn_close

状态：未见显式分支，见属性与代码

### [ugc_userguide_page2](index.html#ugc_userguide_page2)

FrameLayout  · ugc_userguide_content

状态：未见显式分支，见属性与代码

### [ugc_userguide_page3](index.html#ugc_userguide_page3)

FrameLayout  · ugc_userguide_content

状态：未见显式分支，见属性与代码

### [ugc_userguide_page4](index.html#ugc_userguide_page4)

FrameLayout  · ConstraintLayout

状态：未见显式分支，见属性与代码

### [ugc_userguide_page5](index.html#ugc_userguide_page5)

FrameLayout  · ugc_userguide_content

状态：占位 ugc_userguide_title_sub2；占位 ugc_userguide_line2；占位 ugc_userguide_fill_btn

### [ugc_userguide_page6](index.html#ugc_userguide_page6)

FrameLayout  · ugc_userguide_content

状态：占位 ugc_userguide_title_sub2；占位 ugc_userguide_title_sub3；移除 ugc_userguide_next_btn；占位 ugc_userguide_add_chapter

### [ugc_userguide_page7](index.html#ugc_userguide_page7)

FrameLayout  · ugc_userguide_content

状态：未见显式分支，见属性与代码

### [ugc_userguide_page8](index.html#ugc_userguide_page8)

FrameLayout  · ugc_userguide_content

状态：未见显式分支，见属性与代码

### [ugc_userguide_page9](index.html#ugc_userguide_page9)

FrameLayout  · ugc_userguide_content

状态：移除 ugc_userguide_page9_link

### [ugc_userguide_role_icon_layout](index.html#ugc_userguide_role_icon_layout)

FrameLayout  · container_layout

状态：未见显式分支，见属性与代码

### [ugc_video_prompt_at_character_item](index.html#ugc_video_prompt_at_character_item)

LinearLayout vertical · characterCoverBackground / characterName

状态：未见显式分支，见属性与代码

### [ugc_video_prompt_at_panel](index.html#ugc_video_prompt_at_panel)

LinearLayout vertical · atPanelTitle / atCharacterScrollView

状态：移除 atPanel；移除 atPanelTitle

### [ugc_video_prompt_extra](index.html#ugc_video_prompt_extra)

FrameLayout  · editorBottomBar / optionLeftMask / optionRightMask

状态：移除 modelOptionChip；移除 optionLeftMask；移除 optionRightMask

### [ugc_video_prompt_scene_item](index.html#ugc_video_prompt_scene_item)

LinearLayout vertical · sceneImageContainer / sceneName

状态：移除 sceneSelectedGap；移除 sceneNoReferenceIcon

### [ugc_video_prompt_scene_picker_dialog](index.html#ugc_video_prompt_scene_picker_dialog)

ConstraintLayout  · tvTitle / ivClose / sceneScrollView

状态：未见显式分支，见属性与代码

### [ugc_viewstub_storyboard_edit_view_empty](index.html#ugc_viewstub_storyboard_edit_view_empty)

LinearLayout vertical · iv_icon / tv_status

状态：移除 iv_icon；移除 tv_status

### [ugc_viewstub_storyboard_preview_view_generating](index.html#ugc_viewstub_storyboard_preview_view_generating)

LinearLayout vertical · lottie_generating / tv_generating_progress

状态：未见显式分支，见属性与代码

### [ugc_viewstub_storyboard_preview_view_other_status](index.html#ugc_viewstub_storyboard_preview_view_other_status)

TextView  · 

状态：移除 tv_status

### [ugc_voice_category_item](index.html#ugc_voice_category_item)

LinearLayoutCompat vertical · category_name / category_tags

状态：未见显式分支，见属性与代码

### [ugc_voice_edit_activity](index.html#ugc_voice_edit_activity)

FrameLayout  · toolbar / NestedScrollView / btn_confirm

状态：移除 voice_name_text；移除 voice_name_del

### [ugc_voice_item_header](index.html#ugc_voice_item_header)

LinearLayoutCompat vertical · create_voice_rl

状态：未见显式分支，见属性与代码

### [ugc_voice_language_pick](index.html#ugc_voice_language_pick)

ConstraintLayout  · toolbar / rv_language

状态：未见显式分支，见属性与代码

### [ugc_voice_mix_single](index.html#ugc_voice_mix_single)

merge  · play_icon_img / lottie_animation / play_voice_name_tv / voice_seek_bar / seek_bar_percent_tv / voice_del_img

状态：占位 lottie_animation

### [ugc_voice_mix_stick_bar](index.html#ugc_voice_mix_stick_bar)

merge  · View / RelativeLayout / gradient_bg

状态：占位 lottie_animation

### [ugc_voice_mix_turing_ly](index.html#ugc_voice_mix_turing_ly)

merge vertical · mix_voice_components_view

状态：未见显式分支，见属性与代码

### [ugc_voice_single](index.html#ugc_voice_single)

merge  · voice_user_name / voice_del_img

状态：未见显式分支，见属性与代码

### [ugc_voice_tuning_fragment](index.html#ugc_voice_tuning_fragment)

MaxHeightLinearLayout vertical · title_ly / turing_ly / voice_confirm

状态：占位 lottie_animation

### [ugc_widget_animation_input_prompt](index.html#ugc_widget_animation_input_prompt)

UIRoundCornerFrameLayout  · LinearLayout

状态：透明度 inputEdit 0.0；移除 tipsContent；移除 referenceRolesSlot；移除 aiAgent；移除 template_list_btn

### [ugc_widget_display_prompt_image](index.html#ugc_widget_display_prompt_image)

merge  · display_image / illegal_tips / normal_tips_fl

状态：移除 illegal_tips

### [ugc_widget_external_character_select_item](index.html#ugc_widget_external_character_select_item)

RoundLinearLayout horizontal · bg_avatar / roleName

状态：未见显式分支，见属性与代码

### [ugc_widget_external_character_select_toolbar](index.html#ugc_widget_external_character_select_toolbar)

LinearLayout horizontal · FrameLayout

状态：移除 gradientView

### [ugc_widget_generate_image](index.html#ugc_widget_generate_image)

UIRoundCornerConstraintLayout  · slot_title_layout / inputWidget / inputBottomBarrier / bottom_slot_view / styleContainer / styleLine / bottom_slot

状态：移除 slot_title_layout；延迟 bottom_slot_view

### [ugc_widget_horizontal_scrollable_selector](index.html#ugc_widget_horizontal_scrollable_selector)

ConstraintLayout  · recyclerView

状态：未见显式分支，见属性与代码

### [ugc_widget_image_gen_video](index.html#ugc_widget_image_gen_video)

UIRoundCornerConstraintLayout  · slot_title_layout / UIRoundCornerConstraintLayout

状态：移除 slot_title_layout

### [ugc_widget_multi_role_picture](index.html#ugc_widget_multi_role_picture)

RoundConstraintLayout  · list_wrapper / roleArrow

状态：未见显式分支，见属性与代码

### [ugc_widget_multi_role_picture_empty_item](index.html#ugc_widget_multi_role_picture_empty_item)

LinearLayout horizontal · RoundConstraintLayout / emptyText

状态：未见显式分支，见属性与代码

### [ugc_widget_open_story_form_node_pic](index.html#ugc_widget_open_story_form_node_pic)

ConstraintLayout  · nodePicView / View

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_basic](index.html#ugc_widget_plot_story_form_basic)

ConstraintLayout  · storyNameLayout / role_list_layout / global_info_container / global_info / storyPrologue

状态：移除 previewStoryName；移除 global_info_container；移除 global_info

### [ugc_widget_plot_story_form_chapter_status](index.html#ugc_widget_plot_story_form_chapter_status)

RelativeLayout  · root

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_chapter_stuatus](index.html#ugc_widget_plot_story_form_chapter_stuatus)

UIRoundCornerLinearLayout horizontal · ivWarningIcon / tvRetryText / ivArrow

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_content_item](index.html#ugc_widget_plot_story_form_content_item)

RelativeLayout  · mainContentLayout / expand_area / mask_container

状态：移除 story_board_video_mask；移除 expand_area；移除 mask_container

### [ugc_widget_plot_story_form_content_item_loading](index.html#ugc_widget_plot_story_form_content_item_loading)

ShimmerLayout  · LinearLayout

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_footer](index.html#ugc_widget_plot_story_form_footer)

LinearLayout vertical · addNodeTV / advancedSettingsTitle / advancedSettingsEntry

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_footer_watermark](index.html#ugc_widget_plot_story_form_footer_watermark)

FrameLayout  · ai_generated_watermark

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_node](index.html#ugc_widget_plot_story_form_node)

ConstraintLayout  · titleLayout / rootNodeContentWrap / FrameLayout

状态：移除 combineTipsLayout；移除 redrawLayout；移除 plotNodePicLayout；移除 openNodePicLayout；移除 nodeTargetLayout；移除 nodeInteractiveOptionsLayout；移除 endingLayout

### [ugc_widget_plot_story_form_node_board_item](index.html#ugc_widget_plot_story_form_node_board_item)

StoryboardEditView  · 

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_node_ending](index.html#ugc_widget_plot_story_form_node_ending)

UIRoundCornerLinearLayout vertical · ending / endingContentLayout

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_node_interactive_options](index.html#ugc_widget_plot_story_form_node_interactive_options)

LinearLayout vertical · ViewPager / LinearLayout / optionsRv

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_node_interactive_options_footer](index.html#ugc_widget_plot_story_form_node_interactive_options_footer)

LinearLayout horizontal · UIRoundCornerFrameLayout / AppCompatTextView

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_node_interactive_options_header](index.html#ugc_widget_plot_story_form_node_interactive_options_header)

LinearLayout vertical · LinearLayout

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_node_interactive_options_item](index.html#ugc_widget_plot_story_form_node_interactive_options_item)

LinearLayout horizontal · fl_item_bg / optionTitle / lly_jump / AppCompatImageView

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_node_interactive_options_item_plot](index.html#ugc_widget_plot_story_form_node_interactive_options_item_plot)

LinearLayout horizontal · fl_item_bg / optionTitle / lly_jump / AppCompatImageView

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_node_pic](index.html#ugc_widget_plot_story_form_node_pic)

ConstraintLayout  · ll_retry_btn / picLayout / plotNodePicTips / allLayout / imageEditGo / View / View

状态：移除 ll_retry_btn；移除 nodePicRv；移除 nodePicView；移除 plotNodePicTips；移除 warnIcon；移除 imageEditGo

### [ugc_widget_plot_story_form_node_target](index.html#ugc_widget_plot_story_form_node_target)

LinearLayout vertical · View / LinearLayout / ending / View / LinearLayout

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_form_prologue](index.html#ugc_widget_plot_story_form_prologue)

ConstraintLayout  · title / moreIcon / bgmIcon / UIRoundCornerLinearLayout

状态：占位 bgmIcon；移除 redrawLayout；移除 prologuePicWidget

### [ugc_widget_plot_story_form_title](index.html#ugc_widget_plot_story_form_title)

RelativeLayout  · moreIcon / bgmIcon / LinearLayout

状态：占位 bgmIcon

### [ugc_widget_plot_story_form_violation_tip](index.html#ugc_widget_plot_story_form_violation_tip)

RelativeLayout  · violationTip

状态：未见显式分支，见属性与代码

### [ugc_widget_plot_story_text_board_info_item](index.html#ugc_widget_plot_story_text_board_info_item)

UIRoundCornerLinearLayout horizontal · infoIcon / infoText

状态：未见显式分支，见属性与代码

### [ugc_widget_reference_picture](index.html#ugc_widget_reference_picture)

RoundConstraintLayout  · addIcon / iconBarrier / warning_icon / referImg / title / clearBtn

状态：移除 addIcon；移除 warning_icon；移除 clearBtn

### [ugc_widget_reference_picture_role_item](index.html#ugc_widget_reference_picture_role_item)

LinearLayout horizontal · FrameLayout / roleName

状态：移除 place_holder_icon

### [ugc_widget_story_name_layout](index.html#ugc_widget_story_name_layout)

UIRoundCornerConstraintLayout  · storyArrow / storyLogo / storyName / previewStoryName

状态：移除 previewStoryName

### [ugc_widget_story_options_selection](index.html#ugc_widget_story_options_selection)

LinearLayout vertical · selectorButtons

状态：未见显式分支，见属性与代码

### [ugc_widget_story_role_list_layout](index.html#ugc_widget_story_role_list_layout)

FrameLayout  · role_list_layout

状态：未见显式分支，见属性与代码

### [ugc_widget_template_config](index.html#ugc_widget_template_config)

LinearLayout vertical · template_header_divider / template_list_widget / template_btn / template_btn_divider / option_divider / optionsSelectionWidget

状态：移除 templateConfigContainer；移除 template_btn；移除 template_btn_divider

### [ugc_widget_template_list_new](index.html#ugc_widget_template_list_new)

UIRoundCornerLinearLayout vertical · templateListFlexboxLayout / templateNote

状态：移除 templateNote

### [ugc_widget_video_model](index.html#ugc_widget_video_model)

RoundConstraintLayout  · addIcon / iconBarrier / referImg / warning_icon / title / clearBtn

状态：移除 addIcon

### [ui_common_dialog_layout](index.html#ui_common_dialog_layout)

RelativeLayout  · iv_dialog_bg / exit_button / content_container / button_layout

状态：移除 iv_dialog_bg；移除 exit_button；移除 extra_long_text_content；移除 custom_content；移除 button_layout_horizontal；移除 more_btn_divider_for_vertical；移除 more_btn_vertical；移除 divider_for_vertical_third；移除 third_btn_vertical

### [ui_components_button_for_story](index.html#ui_components_button_for_story)

FrameLayout  · iv_front_item_view / LinearLayout

状态：移除 iv_front_item_view

### [ui_components_im_pop_menu_item](index.html#ui_components_im_pop_menu_item)

merge vertical · icon_container / menu_text

状态：未见显式分支，见属性与代码

### [ui_components_layout_floating_menu_container](index.html#ui_components_layout_floating_menu_container)

FrameLayout  · list_view

状态：未见显式分支，见属性与代码

### [ui_components_layout_floating_menu_item](index.html#ui_components_layout_floating_menu_item)

LinearLayout  · iv_icon / tv_title

状态：未见显式分支，见属性与代码

### [ui_components_layout_new_loading_view](index.html#ui_components_layout_new_loading_view)

merge  · loading_view / tv_tips

状态：移除 tv_tips

### [ui_components_layout_tab](index.html#ui_components_layout_tab)

FrameLayout  · LinearLayout

状态：移除 iv_tab_icon

### [ui_components_load_empty_view](index.html#ui_components_load_empty_view)

LinearLayout vertical · iv_icon / tv_title / tv_desc

状态：未见显式分支，见属性与代码

### [ui_components_load_error_view](index.html#ui_components_load_error_view)

LinearLayout vertical · iv_icon / tv_title / tv_desc / tv_retry / cancelBtn

状态：移除 cancelBtn

### [ui_components_load_loading_view](index.html#ui_components_load_loading_view)

FrameLayout  · iv_loading

状态：未见显式分支，见属性与代码

### [ui_components_load_state_view](index.html#ui_components_load_state_view)

merge  · error_stub / empty_stub / loading_stub

状态：延迟 error_stub；延迟 empty_stub；延迟 loading_stub

### [ui_components_menu](index.html#ui_components_menu)

FrameLayout  · CardView

状态：未见显式分支，见属性与代码

### [ui_components_menu_item_icon](index.html#ui_components_menu_item_icon)

ConstraintLayout horizontal · left_image_view / text_view / right_image_view / divider

状态：移除 left_image_view

### [ui_components_menu_item_image](index.html#ui_components_menu_item_image)

ConstraintLayout horizontal · image_view / text_view / divider

状态：未见显式分支，见属性与代码

### [ui_components_menu_item_input](index.html#ui_components_menu_item_input)

ConstraintLayout horizontal · text_view / input_item / divider

状态：未见显式分支，见属性与代码

### [ui_components_menu_item_simple_text](index.html#ui_components_menu_item_simple_text)

ConstraintLayout horizontal · title_view / divider

状态：未见显式分支，见属性与代码

### [ui_components_menu_item_switch](index.html#ui_components_menu_item_switch)

ConstraintLayout horizontal · text_view / switch_item / divider

状态：未见显式分支，见属性与代码

### [ui_components_menu_item_text](index.html#ui_components_menu_item_text)

ConstraintLayout horizontal · title_view / content_view / divider

状态：未见显式分支，见属性与代码

### [ui_components_mix_pop_menu_item_horizontal](index.html#ui_components_mix_pop_menu_item_horizontal)

LinearLayout vertical · icon_container / menu_text

状态：未见显式分支，见属性与代码

### [ui_components_mix_pop_menu_item_vertical](index.html#ui_components_mix_pop_menu_item_vertical)

ConstraintLayout  · menu_icon / red_dot / menu_text

状态：未见显式分支，见属性与代码

### [ui_components_new_load_state_view](index.html#ui_components_new_load_state_view)

merge  · error_stub / empty_stub / loading_stub

状态：延迟 error_stub；延迟 empty_stub；延迟 loading_stub

### [ui_components_screen_menu_item_layout](index.html#ui_components_screen_menu_item_layout)

merge horizontal · icon_container / menu_text / menu_selected

状态：移除 icon_bg；移除 url_menu_icon；移除 slot_view

### [ui_components_toast_layout_iv](index.html#ui_components_toast_layout_iv)

ConstraintLayout  · toast_iv_image / toast_iv_text

状态：未见显式分支，见属性与代码

### [ui_components_toast_layout_lv](index.html#ui_components_toast_layout_lv)

ConstraintLayout  · toast_lv_animation / toast_lv_text

状态：未见显式分支，见属性与代码

### [ui_components_toast_layout_tv](index.html#ui_components_toast_layout_tv)

ConstraintLayout  · toast_tv_text

状态：未见显式分支，见属性与代码

### [ui_components_video_loading_view](index.html#ui_components_video_loading_view)

LinearLayout vertical · loading_progress_bar / tip_text_view

状态：未见显式分支，见属性与代码

### [ui_components_view_common_refresh_footer](index.html#ui_components_view_common_refresh_footer)

merge  · loading_view / err_view

状态：移除 err_view

### [ui_components_view_common_refresh_header](index.html#ui_components_view_common_refresh_header)

merge  · loading_view / tv_title

状态：移除 tv_title

### [ui_components_view_common_refresh_header_hor](index.html#ui_components_view_common_refresh_header_hor)

ConstraintLayout  · loading_view / tv_title

状态：移除 tv_title

### [ui_components_view_common_refresh_header_ver](index.html#ui_components_view_common_refresh_header_ver)

ConstraintLayout  · loading_view / tv_title

状态：移除 tv_title

### [ui_components_vip_icon_bar](index.html#ui_components_vip_icon_bar)

merge  · blur_view / img_icon / tv_before_vip / img_vip / tv_after_vip

状态：移除 tv_before_vip；移除 img_vip；移除 tv_after_vip

### [ui_precise_loading_dialog](index.html#ui_precise_loading_dialog)

ConstraintLayout  · btn_close / precise_loading_view / tip_text_view / loading_progress_bar

状态：移除 loading_progress_bar

### [ui_watch_ad_for_coin](index.html#ui_watch_ad_for_coin)

FrameLayout  · adCoinA / adCoinB

状态：移除 adCoinA；移除 adCoinB

### [ui_watch_ad_for_coin_1](index.html#ui_watch_ad_for_coin_1)

RoundRelativeLayout  · iv_coin / btn_watch_ad / LinearLayout

状态：未见显式分支，见属性与代码

### [ui_watch_ad_for_coin_2](index.html#ui_watch_ad_for_coin_2)

RoundConstraintLayout  · iv_coin / tv_title / arrow

状态：未见显式分支，见属性与代码

### [update_dialog_activity](index.html#update_dialog_activity)

View  · 

状态：未见显式分支，见属性与代码

### [user_profile_activity_item_view](index.html#user_profile_activity_item_view)

merge vertical · img_icon / tv_name

状态：未见显式分支，见属性与代码

### [user_profile_avatar](index.html#user_profile_avatar)

FrameLayout  · avatar_view / avatar_review / camera_container / right_icon

状态：移除 avatar_review；移除 right_icon

### [user_profile_avatar_viewer](index.html#user_profile_avatar_viewer)

ConstraintLayout  · new_navigation_bar / UIRoundCornerFrameLayout

状态：未见显式分支，见属性与代码

### [user_profile_collection_edit_activity](index.html#user_profile_collection_edit_activity)

FragmentContainerView  · 

状态：未见显式分支，见属性与代码

### [user_profile_collection_edit_fragment](index.html#user_profile_collection_edit_fragment)

ConstraintLayout  · new_navigation_bar / nrl_collection_content

状态：未见显式分支，见属性与代码

### [user_profile_collection_entry](index.html#user_profile_collection_entry)

FrameLayout  · nrl_collection

状态：未见显式分支，见属性与代码

### [user_profile_collection_entry_item](index.html#user_profile_collection_entry_item)

LinearLayout horizontal · AppCompatImageView / tv_collection_name / rll_status

状态：移除 rll_status

### [user_profile_collection_entry_item_add](index.html#user_profile_collection_entry_item_add)

LinearLayout horizontal · AppCompatImageView

状态：未见显式分支，见属性与代码

### [user_profile_collection_work_import_item](index.html#user_profile_collection_work_import_item)

ConstraintLayout  · cb_check / fl_img_area / tv_story_name

状态：cb_check 状态表 @drawable/ui_white_solid_checkbox_with_disable

### [user_profile_collection_work_item](index.html#user_profile_collection_work_item)

RoundConstraintLayout  · fl_img_area / LinearLayout / tail_icon

状态：移除 ll_review_status

### [user_profile_draft_box_migration_notify_widget](index.html#user_profile_draft_box_migration_notify_widget)

LinearLayout horizontal · notify_icon_container / notify_title / retry_text

状态：移除 notify_failed_icon；移除 retry_text

### [user_profile_drafts_list_root_layout](index.html#user_profile_drafts_list_root_layout)

ConstraintLayout  · new_navigation_bar / works_list_root_layout

状态：移除 draft_box_migration_notify_widget

### [user_profile_edit_activity](index.html#user_profile_edit_activity)

FragmentContainerView  · 

状态：未见显式分支，见属性与代码

### [user_profile_edit_collection_header_view](index.html#user_profile_edit_collection_header_view)

LinearLayout vertical · LinearLayout / rcv_add_story

状态：未见显式分支，见属性与代码

### [user_profile_edit_fragment](index.html#user_profile_edit_fragment)

ScrollView  · ConstraintLayout

状态：透明度 edit_profile_nickname_title 0.45；移除 edit_profile_clear_nickname；透明度 edit_profile_username_title 0.45；移除 edit_profile_username_available_icon；移除 edit_profile_username_loading_icon；移除 edit_profile_clear_username；透明度 edit_third_app_link_title 0.45；移除 edit_third_app_link_empty；移除 edit_third_app_link_flow；移除 edit_pronoun_title；透明度 edit_pronoun_title 0.45；移除 edit_pronoun_editor；移除 edit_pronoun_editor_arrow；移除 edit_interest_title；透明度 edit_interest_title 0.45；移除 edit_interest_editor_bg；移除 edit_interest_editor_arrow；移除 edit_interest_editor_empty；移除 edit_interest_editor

### [user_profile_header_banner_item_view](index.html#user_profile_header_banner_item_view)

ConstraintLayout  · profile_banner_item

状态：未见显式分支，见属性与代码

### [user_profile_header_banner_view](index.html#user_profile_header_banner_view)

FrameLayout  · profile_banner

状态：未见显式分支，见属性与代码

### [user_profile_import_story_dialog_fragment](index.html#user_profile_import_story_dialog_fragment)

RoundConstraintLayout  · tv_title / iv_close_icon / srl_layout / view_bottom_mask / cv_add_btn

状态：未见显式分支，见属性与代码

### [user_profile_item_jin_gang](index.html#user_profile_item_jin_gang)

merge  · iv_icon / tv_name / tips_view / barrier_left / barrier_right / click_area

状态：移除 tips_view

### [user_profile_main_activity](index.html#user_profile_main_activity)

FrameLayout  · 

状态：未见显式分支，见属性与代码

### [user_profile_mask_view](index.html#user_profile_mask_view)

ConstraintLayout  · mask_icon / mask_txt

状态：未见显式分支，见属性与代码

### [user_profile_member_view](index.html#user_profile_member_view)

merge  · img_member_icon / tv_member_state

状态：未见显式分支，见属性与代码

### [user_profile_my_user_info_header_view](index.html#user_profile_my_user_info_header_view)

ConstraintLayout  · avatar_container / tv_nick / review_tv / third_app_link_container / likes / view_following / view_follower / btn_create / btn_edit_profile

状态：移除 third_app_link_container

### [user_profile_other_user_info_header_view](index.html#user_profile_other_user_info_header_view)

ConstraintLayout  · avatar_container / tv_nick / third_app_link_container / likes / view_following / view_follower / view_follow_btn / tv_total_works

状态：移除 third_app_link_container

### [user_profile_post_entry_no_works_item_layout](index.html#user_profile_post_entry_no_works_item_layout)

FrameLayout  · RoundShadowLayout

状态：未见显式分支，见属性与代码

### [user_profile_post_story_entry_no_works_layout](index.html#user_profile_post_story_entry_no_works_layout)

RelativeLayout  · fl_slide_area / ll_indicator

状态：未见显式分支，见属性与代码

### [user_profile_post_story_entry_with_works_layout](index.html#user_profile_post_story_entry_with_works_layout)

FrameLayout  · ConstraintLayout

状态：未见显式分支，见属性与代码

### [user_profile_root_layout](index.html#user_profile_root_layout)

ConstraintLayout  · new_navigation_bar / view_vip_bar / works_list_root_layout / child_fragment_container

状态：移除 view_vip_bar

### [user_profile_third_app_link_edit_dialog](index.html#user_profile_third_app_link_edit_dialog)

RoundConstraintLayout  · third_app_title / third_app_close_icon / scroll_view / third_app_confirm_icon

状态：未见显式分支，见属性与代码

### [user_profile_third_app_link_select_fragment](index.html#user_profile_third_app_link_select_fragment)

LinearLayout vertical · new_navigation_bar / third_app_link_list / third_app_link_tips

状态：未见显式分支，见属性与代码

### [user_profile_third_app_link_select_item_view](index.html#user_profile_third_app_link_select_item_view)

FrameLayout  · third_app_container

状态：移除 third_app_more_icon

### [user_profile_vip_entrance_tag_view](index.html#user_profile_vip_entrance_tag_view)

merge vertical · img_light_anim / view_hole / tv_vip_tag

状态：移除 img_light_anim；移除 view_hole

### [user_profile_work_draft_item_layout](index.html#user_profile_work_draft_item_layout)

ConstraintLayout  · works_bg / works_des_bg / works_type_new / works_tags / works_des / LinearLayout / works_menu / works_create_time / tv_ai_risk_tips

状态：移除 works_type_new；移除 works_type

### [user_profile_work_draft_union_item_layout](index.html#user_profile_work_draft_union_item_layout)

ConstraintLayout  · works_bg / works_des_bg / works_type_new / works_tags / works_des / LinearLayout / works_draft_icon / tv_draft_union_num_tag / cv_red_dot / tv_ai_risk_tips

状态：移除 works_type_new；移除 works_type

### [user_profile_work_my_item_layout](index.html#user_profile_work_my_item_layout)

ConstraintLayout  · works_bg / works_des_bg / works_type_new / works_tags / works_des / LinearLayout / works_chat_icon / works_chat_num / tv_ai_risk_tips

状态：移除 works_type_new；移除 tv_set_top；移除 works_type

### [user_profile_work_other_item_layout](index.html#user_profile_work_other_item_layout)

ConstraintLayout  · works_bg / works_des_bg / works_type_new / tv_set_top / works_des / LinearLayout / works_info_icon / works_info_num / just_saw_mask / tv_ai_risk_tips

状态：移除 works_type_new；移除 tv_set_top；移除 works_type；延迟 just_saw_mask

### [user_profile_works_item_status_layout](index.html#user_profile_works_item_status_layout)

LinearLayout horizontal · works_icon / works_status_tv

状态：未见显式分支，见属性与代码

### [user_profile_works_title_widget](index.html#user_profile_works_title_widget)

RelativeLayout  · tv_total_works / ll_creator_skin_container / ll_first_add_collection

状态：移除 ll_creator_skin_container；移除 RedDotView；移除 ll_first_add_collection

### [view_character_state](index.html#view_character_state)

merge  · view_flipper / view_notice

状态：移除 view_notice

### [view_character_state_growth_item](index.html#view_character_state_growth_item)

FrameLayout  · tv_state_emoji

状态：未见显式分支，见属性与代码

### [view_character_state_item](index.html#view_character_state_item)

LinearLayout horizontal · tv_state_emoji / tv_state_desc / img_state_icon

状态：未见显式分支，见属性与代码

### [view_chat_bottom_action_bar](index.html#view_chat_bottom_action_bar)

merge  · iv_like / iv_dislike / iv_inspiration

状态：iv_like 状态表 @drawable/icon_like_selector；iv_dislike 状态表 @drawable/icon_dislike_selector；移除 iv_inspiration

### [view_conversation_im_guide](index.html#view_conversation_im_guide)

UIRoundCornerFrameLayout  · TextView

状态：未见显式分支，见属性与代码

### [view_feed_info](index.html#view_feed_info)

merge vertical · LinearLayout / sec_view

状态：未见显式分支，见属性与代码

### [view_first_like_guide](index.html#view_first_like_guide)

LinearLayout horizontal · LinearLayout

状态：未见显式分支，见属性与代码

### [view_game_audio_item](index.html#view_game_audio_item)

merge horizontal · iv_icon / tv_title / switch_btn

状态：未见显式分支，见属性与代码

### [view_gesture_guide](index.html#view_gesture_guide)

merge  · lottie_view / tv_prompt

状态：未见显式分支，见属性与代码

### [view_im_guide](index.html#view_im_guide)

UIRoundCornerFrameLayout  · TextView

状态：未见显式分支，见属性与代码

### [view_item_message_idea](index.html#view_item_message_idea)

merge  · tv_title / ll_error_msg / ll_retry_msg / fl_sweep_light

状态：移除 ll_retry_msg

### [view_message_idea](index.html#view_message_idea)

LinearLayout vertical · ll_inspiration_container / limit_text

状态：移除 limit_text

### [view_model_training_auth_switch_item](index.html#view_model_training_auth_switch_item)

LinearLayout horizontal · tv_title / btn_switch

状态：root 状态表 @drawable/item_selector

### [view_new_home_bar](index.html#view_new_home_bar)

merge vertical · iv_close_im / tab_layout / iv_audio_setting / iv_exit_teen_mode / iv_search / view_member_icon

状态：移除 iv_close_im；tab_layout 状态表 @drawable/selector_home_top_tab_background；iv_audio_setting 状态表 @drawable/ui_components_icon_new_audio_switch；iv_audio_setting 状态表 @drawable/ui_components_icon_new_audio_switch_black；移除 iv_exit_teen_mode；移除 view_member_icon

### [view_real_time_guide](index.html#view_real_time_guide)

LinearLayout vertical · RoundLinearLayout / ImageView

状态：未见显式分支，见属性与代码

### [view_story_info_bar_like_lottie_lazy](index.html#view_story_info_bar_like_lottie_lazy)

LottieAnimationView  · 

状态：移除 LottieAnimationView

### [view_story_info_bar_v3](index.html#view_story_info_bar_v3)

merge  · ll_danmaku_entry / fl_banner_wrapper / title_bar / sec_view / title_barrier / view_click_area / iv_like / iv_share / iv_comment / message_im_view

状态：移除 ll_danmaku_entry；移除 fl_banner_wrapper；移除 bannerCombineLayout；移除 storyBannerLayout；移除 ll_template_entrance；移除 ll_common_entry；移除 info_bar_status_host；延迟 icon_like_lottie

### [view_story_title_bar](index.html#view_story_title_bar)

ConstraintLayout  · iv_game_type / tv_title / ll_extra_container

状态：延迟 cv_recent_play_stub；移除 private_tag；延迟 rl_edit_stub；延迟 switch_view_stub；移除 iv_red_dot；移除 fl_growth_bubble_host

### [view_story_title_bar_edit](index.html#view_story_title_bar_edit)

LinearLayout horizontal · rsl_reviewing_state / img_edit_icon / iv_import_bot_red_dot_edit

状态：移除 rl_edit；移除 iv_import_bot_red_dot_edit

### [view_story_title_bar_played_tag](index.html#view_story_title_bar_played_tag)

CardView  · rtv_recent_play

状态：未见显式分支，见属性与代码

### [view_story_title_bar_switch_lazy](index.html#view_story_title_bar_switch_lazy)

SwitchView  · 

状态：未见显式分支，见属性与代码

### [voice_public_fragment](index.html#voice_public_fragment)

FrameLayout  · close_icon_img / RelativeLayout

状态：未见显式分支，见属性与代码

## 动画时间轴

来源是同版本 unpacked/lottie。以下是素材线性播放一遍的时长，不是页面停留时间；是否循环、变速或提前结束取决于调用方。

| 文件 | 帧率 | 起止帧 | 秒 |
|---|---:|---:|---:|
| Gesture_SlideUp.json | 60 | 0 → 120 | 2.000 |
| Gesture_SlideUp_Op.json | 30 | 60 → 246 | 6.200 |
| Gesture_SlideUp_Op_No_Fade_Out.json | 30 | 0 → 60 | 2.000 |
| agent_entrance/data.json | 50 | 0 → 649 | 12.980 |
| agent_mini/data.json | 50 | 0 → 649 | 12.980 |
| ai_agent_loading.json | 30 | 0 → 36 | 1.200 |
| audio_comment/comment_long.json | 20 | 0 → 20 | 1.000 |
| audio_comment/comment_mid.json | 20 | 0 → 20 | 1.000 |
| audio_comment/comment_short.json | 20 | 0 → 20 | 1.000 |
| audio_comment/countdown.json | 20 | 0 → 100 | 5.000 |
| auto_creation_lottie.json | 60 | 0 → 181 | 3.017 |
| common_loading/loading_dark_32.json | 60 | 0 → 240 | 4.000 |
| common_loading/loading_dark_48.json | 60 | 0 → 240 | 4.000 |
| common_loading/loading_light_32.json | 60 | 0 → 240 | 4.000 |
| common_loading/loading_light_48.json | 60 | 0 → 240 | 4.000 |
| connect_loading.json | 30 | 0 → 15 | 0.500 |
| creating_mode/data.json | 50 | 0 → 1480 | 29.600 |
| creationIconLottieDark/data.json | 30 | 0 → 150 | 5.000 |
| creationIconLottieLight/data.json | 30 | 0 → 150 | 5.000 |
| dialogue_snapshot/success_stars/animation.json | 60 | 0 → 216 | 3.600 |
| digg_heart/data.json | 20 | 0 → 32 | 1.600 |
| digg_heart_bubbles/data.json | 20 | 0 → 17 | 0.850 |
| drama_interactive_season_end/inner.json | 50 | 0 → 50 | 1.000 |
| drama_interactive_season_end/outer.json | 50 | 0 → 50 | 1.000 |
| dux_new_double_color_ball_animation.json | 30 | 0 → 42 | 1.400 |
| dux_r_loading_animation.json | 60 | 0 → 85 | 1.417 |
| ending_anim/inner.json | 50 | 0 → 50 | 1.000 |
| ending_anim/outer.json | 50 | 0 → 50 | 1.000 |
| fast_forward/play_rate.json | 20 | 0 → 24 | 1.200 |
| gesture/doubleTap.json | 30 | 0 → 46 | 1.533 |
| gesture/longPress.json | 30 | 0 → 61 | 2.033 |
| gesture/pointer.json | 30 | 0 → 60 | 2.000 |
| gesture/swipeDown.json | 30 | 0 → 60 | 2.000 |
| gesture/swipeLeft.json | 30 | 0 → 60 | 2.000 |
| gesture/swipeRight.json | 30 | 0 → 60 | 2.000 |
| gesture/swipeUp.json | 30 | 0 → 60 | 2.000 |
| gesture/tap.json | 30 | 0 → 46 | 1.533 |
| gesture_guide/doubleTap.json | 30 | 0 → 46 | 1.533 |
| gesture_guide/longPress.json | 30 | 0 → 61 | 2.033 |
| gesture_guide/swipeLeft.json | 30 | 0 → 60 | 2.000 |
| gesture_guide/swipeUp.json | 30 | 0 → 60 | 2.000 |
| home_swipe_up_lottie_android.json | 30 | 0 → 60 | 2.000 |
| launch/data.json | 60 | 0 → 180 | 3.000 |
| like/chat_bubble_dislike.json | 30 | 0 → 30 | 1.000 |
| like/chat_bubble_like.json | 30 | 0 → 30 | 1.000 |
| like/double_tap_like.json | 100 | 0 → 80 | 0.800 |
| like/interaction_lottie_like.json | 100 | 0 → 40 | 0.400 |
| like/interaction_lottie_like_big.json | 100 | 0 → 40 | 0.400 |
| like/interaction_lottie_unlike.json | 100 | 0 → 20 | 0.200 |
| like/interaction_lottie_unlike_big.json | 100 | 0 → 20 | 0.200 |
| like_new/data.json | 24 | 0 → 24 | 1.000 |
| loading.json | 60 | 0 → 152 | 2.533 |
| loading_a_light_32.json | 60 | 0 → 120 | 2.000 |
| loading_a_light_48.json | 60 | 0 → 120 | 2.000 |
| loading_a_light_60.json | 60 | 0 → 240 | 4.000 |
| media_speed/data.json | 50 | 0 → 50 | 1.000 |
| member_anim/vip_bottom_btn/data.json | 25 | 0 → 25 | 1.000 |
| member_anim/vip_cat/data.json | 60 | 0 → 90 | 1.500 |
| member_anim/vip_expire_cat/data.json | 60 | 0 → 200 | 3.333 |
| moments_guide/data.json | 60 | 0 → 61 | 1.017 |
| panel_loading/size1/data.json | 60 | 0 → 121 | 2.017 |
| panel_loading/size2/data.json | 60 | 0 → 121 | 2.017 |
| pin_reviewing.json | 30 | 0 → 36 | 1.200 |
| play_mode_title/data.json | 60 | 0 → 60 | 1.000 |
| profile_dynamic_sweep_anim_1.json | 60 | 0 → 84 | 1.400 |
| profile_dynamic_sweep_anim_2.json | 60 | 0 → 84 | 1.400 |
| raw/audio_wave.json | 25 | 0 → 125 | 5.000 |
| raw/drama_play_wave_lottie.json | 60 | 0 → 75 | 1.250 |
| raw/ugc_bgm_play_lottie.json | 30 | 0 → 32 | 1.067 |
| real_time_call_loading.json | 60 | 0 → 130 | 2.167 |
| realtime/connecting.json | 50 | 0 → 210 | 4.200 |
| swipe_leftRight/swipeLeftRight.json | 30 | 0 → 60 | 2.000 |
| swipe_next/data.json | 60 | 0 → 90 | 1.500 |
| swipe_upDown/swipeUpDown.json | 30 | 0 → 60 | 2.000 |
| ugc_image_loading_lottie_bg/ugc_image_loading_lottie_bg.json | 60 | 0 → 121 | 2.017 |
| ugc_photo_generating/data.json | 50 | 0 → 201 | 4.020 |
| unlike_new/data.json | 40 | 0 → 15 | 0.375 |
