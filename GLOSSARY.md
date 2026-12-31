# LunaTavern 领域词表

统一 LunaTavern 对话预设与聊天阅读的用词。

## 语言

**预设（Preset）**:
一份 SillyTavern Chat Completion JSON，包含**提示词块**、**提示词顺序**与采样参数；导入后成为 LunaTavern 中的独立副本。
_Avoid_: 模板, 提示词包, 角色预设

**提示词块（Prompt Block）**:
预设中一条带名称与角色的提示词条目，可启用或停用，按**提示词顺序**参与组装。
_Avoid_: 提示词, prompt, 段落

**提示词顺序（Prompt Order）**:
决定启用的**提示词块**在组装结果中先后位置的列表，其中 `chatHistory` 标记聊天记录的插入位置。
_Avoid_: 排序表

**预设变体（Variant）**:
同一**预设**里互斥的多条**提示词块**（如抢话三选一、推进四选一），靠名称前缀区分，以平铺开关管理。
_Avoid_: 选项组, 挡位, 预设组

**篇幅块（Length Block）**:
**预设**中规定单轮回复字数的**提示词块**，以 `<length_target>` 内容或「篇幅」「字数」名称标识。
_Avoid_: 字数提示, 长度提示词

**字数档位（Word Tier）**:
用户在聊天中为**篇幅块**选择的输出字数范围：短、适中、长或自定义；缺省为跟随预设。
_Avoid_: 字数设置, 长度选项

**跟随预设（Follow Preset）**:
**字数档位**的缺省状态，不覆盖任何内容，按预设原样组装。
_Avoid_: 默认档

**全局正则脚本（Global Regex Script）**:
在正则脚本页面维护、对所有**预设**生效的 SillyTavern 正则脚本。
_Avoid_: 我的正则

**内嵌正则脚本（Preset Regex Script）**:
存放在预设 `extensions.regex_scripts` 中的 SillyTavern 正则脚本，只在所属**预设**生效，导出时写回原字段。
_Avoid_: 预设正则, 内置规则

**HTML 显示脚本（HTML Display Script）**:
替换结果含 HTML 标签或样式、面向 SillyTavern 界面渲染的显示类**内嵌正则脚本**；LunaTavern 不套用并标注暂不支持。
_Avoid_: 样式脚本

**酒馆助手脚本（TavernHelper Script）**:
预设 `extensions.tavern_helper` 中的 JavaScript 扩展脚本；LunaTavern 不执行，原样保留并提示。
_Avoid_: 插件脚本, 扩展面板

## 聊天阅读

**阅读标记（Reading Marker）**:
界定消息中动作、对白或强调片段的一对符号。没有标记的普通文字是旁白。
_Avoid_: 正则脚本

**阅读方案（Reading Theme）**:
决定各类文字外观的样式组合，与模型**预设**无关。「月光」是内置阅读方案。
_Avoid_: 模型主题, 阅读预设

**聊天样式覆盖（Chat Style Override）**:
仅在当前聊天中替代全局阅读设置的差异项。
_Avoid_: 方案副本

**沉浸阅读（Immersive Reading）**:
隐藏顶栏和输入框、仍能滚动查看消息的阅读状态。
_Avoid_: 纯立绘模式
