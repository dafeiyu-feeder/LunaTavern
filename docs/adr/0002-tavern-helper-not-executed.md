# 不执行酒馆助手脚本与 HTML 显示脚本

Hemini 这类真实预设附带 TavernHelper JavaScript 设置面板（单文件可达 2.6 MB）以及产出 HTML/CSS 片段的显示正则脚本。LunaTavern 运行在 Flutter 原生界面上，没有酒馆的 DOM、扩展 API 与 JavaScript 运行时，因此不执行酒馆助手脚本，只将其原样保留并在预设界面提示无法运行；显示类内嵌正则只套用输出为纯文本的脚本，含 HTML 标签或样式的脚本跳过并标注暂不支持。若日后需要还原时间栏、思维链、选项面板等富样式，另立决策引入 HTML 渲染通道。
