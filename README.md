# LunaTavern

LunaTavern 是一款以 Android 为主的 AI 角色扮演客户端。你可以带着 SillyTavern 的角色卡、世界书和对话预设，在手机上直连自己的模型服务，无需部署酒馆服务器。

[![最新版本](https://img.shields.io/github/v/release/dafeiyu-feeder/LunaTavern)](https://github.com/dafeiyu-feeder/LunaTavern/releases/latest)
![Android 7.0+](https://img.shields.io/badge/Android-7.0%2B-3DDC84)
[![协议](https://img.shields.io/badge/license-AGPL--3.0-blue)](LICENSE)

**[下载 Android 安装包](https://github.com/dafeiyu-feeder/LunaTavern/releases/latest)** · [从源码构建](LUNA_ARCHITECTURE.md) · [桌面端开发](apps/desktop/README.md)

> [!WARNING]
> **从 v1.0.0 升级到 v1.1.x 时不能覆盖安装。** 签名证书已更换。先在「我的 → 数据备份与酒馆导入导出」中选择「导出整库备份 JSON」，将文件保存到应用目录外，另存重要图片和 API Key。确认备份可用后再卸载旧版，安装新版并从同一页面导入备份。

```mermaid
flowchart LR
    A[角色卡与世界书] --> P[手机端组装提示词]
    B[聊天记录与当前输入] --> P
    C[对话预设] --> P
    P -->|预览，不发请求| V[查看消息来源与裁剪结果]
    P -->|发送| M[你配置的模型服务]
```

## 功能亮点

- **角色与剧情**：从林汐、塞拉菲娜、苏小暖开始，或导入 V2 PNG 角色卡。想试试另一条剧情线，可以从已有消息创建聊天分支。
- **世界书与人设**：按关键词引入背景设定，为不同故事切换自己扮演的身份。
- **对话预设**：导入和导出 SillyTavern Chat Completion JSON。设置全局默认，也可以只为某个聊天指定预设。
- **提示词编排**：搜索、拖动、启用或停用提示词块，调整角色和注入深度。发送前可用未保存的修改和输入框草稿预览。
- **模型连接**：支持 OpenAI 兼容接口、Claude 和 Gemini。连接与预设分开管理，参数页会标出哪些设置对当前连接生效。
- **本地数据**：聊天和配置保存在设备上。可导出整库 JSON 备份，也可单独导出角色卡或聊天记录。

## 快速安装

在 Android 7.0 或更高版本的设备上打开 [GitHub Releases](https://github.com/dafeiyu-feeder/LunaTavern/releases/latest)，在 **Assets** 中选择一个 APK：

| 安装包 | 适用设备 |
| --- | --- |
| `arm64-release.apk` 结尾 | 大多数近年的 Android 手机，下载体积更小 |
| `universal-release.apk` 结尾 | 不确定架构，或需要 32 位 ARM、x86_64 支持的设备 |

打开下载的 APK，按系统提示安装。后续更新建议沿用同一种安装包。需要校验文件时，对照同一版本的 `SHA256SUMS.txt`。

如果 vivo 或 iQOO 安装 v1.1.0 时提示「缺少开发者证书」，请改用 v1.1.1 或更新版本。v1.1.1 沿用 v1.1.0 的签名密钥，无需卸载已装好的 v1.1.0。

## 第一次对话

1. 打开「我的 → 多 API 连接方案」，选择服务，填写 Base URL、模型和 API Key。点击「测试连接」，成功后选择「保存并设为当前启用方案」。
2. 在「发现」中选择一个角色，进入聊天并输入第一条消息。
3. 在 Android 输入框上方点「预设」可选 [hfeilong](apps/flutter_app/assets/presets/hfeilong.json)。它独立安装，不会替换你正在使用的预设。点「篇幅」可以跟随预设、选固定档或自定义范围。
4. 想先看模型会收到什么，点击输入框上方的「预设 → 预览提示词」。返回聊天后再发送消息。

### 篇幅与行动建议

Android 的「篇幅」会显示下一条回复的目标和来源。hfeilong 默认跟随中档，关闭「阅读感增强」后只控制字数。其他预设只覆盖字数，不追加专属写法。

| 篇幅 | 字数与目标 | hfeilong 的表达 |
| --- | --- | --- |
| 短 | 60～120，约 90 | 先回应，留给你接话 |
| 中 | 180～320，约 250 | 在动作和对白之间写出转折 |
| 长 | 500～800，约 650 | 展开环境与动机，停在决定前 |

- 自定义范围保留原值，旧档也按自定义显示。设置只影响当前聊天，不会调高模型输出上限。长按角色消息创建分支会继承篇幅、预设和行动开关，之后可独立修改。
- Android 点「预设 → 行动选项」，桌面端在输入区勾选「行动选项」。默认关闭，点击获取建议才额外请求一次模型。点建议只填草稿；已有内容时可确认在光标或选区末端插入，最后由你发送。
- 两端的官方开场使用普通叙述、（动作）、“对白”和 `**强调**`。升级后仍可从旧会话继续已下架角色的故事。个人角色和聊天原文保留。插件中心的「HTML 渲染 · 实验性」默认关闭，只预览固定样例，任何角色都不会调用它。

## 聊天阅读

Android 聊天页点顶部文字图标打开「月光」。先选全局或当前聊天，调整旁白、动作、对白和强调的字体、字号、粗斜体与明暗颜色。切换范围会保存当前设置。当前聊天只覆盖改过的项，点「恢复跟随全局」再保存即可清除覆盖。

- 点角色名看介绍，长按气泡操作消息。双击背景切换沉浸阅读，按住背景临时查看立绘。
- 点发送键左侧的「（）」插入括号、包裹选区或跳过右括号。长按更换符号，在阅读设置中编辑快捷列表，首行是默认值。
- 括号和单星号表示动作，引号表示对白，双星号表示强调。可添加成对标记，分别关闭「」和『』。显示样式不改变消息原文。
- 上滑读历史会暂停跟随，点「回到底部」继续。高刷设备优先申请最高约 120 Hz，持续掉帧时临时减弱模糊。

## 配置与文档

- **内嵌正则**：Android 在预设编辑器的「正则脚本」页逐条启停，保存后随预设生效、导出。全局规则先执行。提示词规则处理发给模型的历史，纯文本显示规则只改气泡显示。含 HTML 的显示替换会跳过，酒馆助手脚本只保留、不运行。
- **管理预设**：「我的 → Chat Completion 预设」。导入会创建新副本，不会自动启用或更改连接。聊天内另存副本会绑定当前聊天。
- **迁移数据**：「我的 → 数据备份与酒馆导入导出」。备份默认不含 API Key。请勿公开分享备份文件。
- **开发指南**：[项目架构与 Android 构建](LUNA_ARCHITECTURE.md) · [桌面端源码与启动命令](apps/desktop/README.md) · [共享 Rust 核心](crates/luna-core)

当前发布的是 Android APK。桌面端提供源码，[自托管与云端服务](apps/server/README.md)仍处于设计阶段。

## 贡献与许可

欢迎向 [`feat/luna-app`](https://github.com/dafeiyu-feeder/LunaTavern/tree/feat/luna-app) 提交 [Pull Request](https://github.com/dafeiyu-feeder/LunaTavern/pulls)。请说明改动、适用平台和验证步骤。新增功能时，同步更新本页的使用说明。

LunaTavern 基于 [SillyTavern](https://github.com/SillyTavern/SillyTavern) 开发，采用 [GNU AGPL-3.0](LICENSE) 许可。
