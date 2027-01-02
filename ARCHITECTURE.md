# Otherlane 跨平台架构与构建指南

**Otherlane** 是基于 SillyTavern 核心协议完全重设计的跨平台 AI 角色扮演客户端，采用 **Shared Rust Core + Flutter Android + Tauri v2 Desktop + pnpm Workspace** 架构，完整保留仓库根目录下的原始 SillyTavern 文件不变，所有新工程位于 `crates/`、`apps/`、`packages/` 与 `scripts/`。

---

## 1. Monorepo 目录结构

```text
Otherlane/
├── crates/
│   ├── Cargo.toml                  # Rust Workspace (opt-level="z", LTO, strip)
│   ├── luna-core/                  # 纯 Rust 核心引擎（零 GUI 依赖，共享给 Android / Desktop / 未来 Server）
│   │   ├── src/
│   │   │   ├── models.rs           # V2 角色卡、世界书、预设、正则、消息、主题、插件模型（双命名兼容）
│   │   │   ├── card.rs             # SillyTavern V1/V2/V3 JSON & PNG tEXt(chara/ccv3) CRC-32 编解码
│   │   │   ├── world_info.rs       # 世界书导入导出 & 递归/选择性逻辑/Token 预算激活引擎
│   │   │   ├── macros.rs           # {{char}}/{{user}}/{{random}}/{{roll}}/自定义插件宏引擎
│   │   │   ├── regex_engine.rs     # SillyTavern 正则脚本（展示/提示词双通道、捕获组、深度过滤）
│   │   │   ├── prompt.rs           # Prompt Order 编排、Author's Note 深度注入、上下文裁剪与预设兼容
│   │   │   └── plugins_helper.rs   # <think> 思考链提取、HTML 状态栏安全抽取与厂商预设
│   │   └── tests/core_tests.rs     # 10 项核心集成测试
│   └── luna-ffi/                   # C-ABI 动态库 (libluna_core.so)，供 Flutter Android dart:ffi 调用
│       ├── src/lib.rs              # 13 个 C-ABI 导出符号（JSON 信封协议 + luna_free_string）
│       └── tests/ffi_tests.rs      # FFI 契约全链路往返测试
├── apps/
│   ├── flutter_app/                # 旗舰 Android App（Flutter + Dart + dart:ffi -> libluna_core.so）
│   │   ├── lib/
│   │   │   ├── core/               # RustBridge (FFI + 纯 Dart 兜底)、LocalDataRepository、多厂商 SSE 客户端
│   │   │   ├── models/             # 与 luna-core 对齐的领域模型
│   │   │   ├── data/               # 6 位精选中文初始角色卡与配套世界书、原生立绘
│   │   │   ├── plugins/            # EventBus + 5 个内置插件 + 外部声明式 JSON 插件加载器
│   │   │   ├── screens/            # 发现(星野双列瀑布流 + 猫箱沉浸全屏刷)、消息、创建工坊、沉浸聊天、我的中心
│   │   │   ├── theme/              # 4 套高质感主题包（月夜星尘/柔光晨雾/樱雾微光/黑曜赛博）与毛玻璃组件
│   │   │   └── widgets/            # 聊天抽屉/气泡/安全 HTML 状态卡、工坊弹窗、个人中心 8 大设置页
│   │   ├── android/                # Android Gradle 工程（com.lunatavern.app，16KB 对齐 JNI，Release 签名配置）
│   │   ├── assets/                 # 角色立绘 (assets/characters/) 与品牌图标启动页 (assets/branding/)
│   │   └── test/                   # 单元测试 + FFI 实测 + Widget 冒烟测试
│   ├── desktop/                    # 跨平台桌面端（Tauri v2 + pnpm + React 19 + Vite + Tailwind + luna-core）
│   │   ├── src/                    # 桌面端三栏/沉浸 UI、tauriBridge（无 CORS 原生 HTTP/SSE）
│   │   └── src-tauri/              # Tauri v2 Rust 宿主，直接链接 crates/luna-core 与 reqwest (rustls)
│   └── server/                     # 未来 Rust 后端蓝图（Mode 2 自托管 / Mode 3 云端社区，共享 luna-core）
│       ├── README.md
│       └── API_CONTRACT.md
├── packages/
│   └── core/                       # @lunatavern/core TypeScript 核心库（pnpm workspace，Vitest 27 项测试）
├── scripts/
│   └── build-all.sh                # 一键测试、编译 Rust FFI/Desktop/Core 与签名 Android Release APK
├── pnpm-workspace.yaml             # pnpm Workspace 定义（packages/core + apps/desktop）
└── ARCHITECTURE.md            # 本文档
```

---

## 2. 三模式演进架构（Mode 1 / 2 / 3）

所有客户端均面向统一的三接口编程（`IDataRepository`、`IGenerationProvider`、`ISyncProvider`）：

| 模式 | 名称 | 数据存储 | LLM 调用方式 | 同步能力 |
| --- | --- | --- | --- | --- |
| **Mode 1** | `local`（v1.0.0 旗舰形态） | 本地加密/JSON 持久化 + Rust 核心 | 设备直连多厂商 API（OpenAI 兼容 / DeepSeek / Claude / Gemini / OpenRouter / 硅基流动 / Ollama 等），无 CORS 限制 | 离线完整备份导入/导出 |
| **Mode 2** | `self-hosted` | 本地缓存 + 自托管 Rust Server (SQLite) | 可选服务端安全代理转发 | 增量同步 (`ISyncProvider`) |
| **Mode 3** | `cloud` | 云端多端同步 (PostgreSQL + 对象存储) | 托管 / BYOK 网关 | 多端实时同步 + 社区角色/预设/插件市场 |

---

## 3. 核心功能亮点

- **双模发现页**：默认「星野风双列错落瀑布流」，一键切换「猫箱风全屏沉浸上下滑刷角色」并支持页内直发开聊。
- **沉浸立绘聊天室**：全屏立绘背景、毛玻璃对话气泡、纯净立绘模式、思考链 `<think>` 折叠展示、安全沙箱渲染 HTML 状态栏卡片、Swipe 切换/重新生成/分支对话/上下文总结、角色与世界书侧边抽屉。
- **SillyTavern 生态全兼容**：原生导入/导出 V2 PNG 角色卡（含 `chara` / `ccv3` `tEXt` 块与内嵌世界书）、世界书 JSON、Chat Completion 预设、正则脚本、JSONL/TXT 聊天记录与全量备份。
- **内置插件与主题系统**：5 个内置插件（剧情记忆、回复灵感、状态栏渲染、氛围预设、快速指令）+ 声明式 JSON 外部插件包导入 + 4 套内置高质感主题包（支持自定义调色）。
- **高性能 Rust 共享内核**：通过 `crates/luna-ffi` 编译为 `arm64-v8a`（16KB 页对齐）与 `armeabi-v7a` 原生 `.so` 内置进 APK，同时直接静态链接入 Tauri v2 桌面端。

---

## 4. 环境依赖与一键构建命令

### 4.1 依赖工具
- **Rust** (`cargo`, `rustup`)；编译 Android JNI 需 `cargo-ndk` 与目标 `aarch64-linux-android`、`armv7-linux-androideabi`、`x86_64-linux-android` 及 Android NDK
- **Flutter SDK**（Dart 3.14+）与 **Android SDK**（Compile SDK 36 / Target SDK 35，Build Tools 35.0.0 / 36.0.0）
- **Node.js 20+** 与 **pnpm**

### 4.2 常用单独构建/测试命令

```bash
# 1. 运行 Rust 核心与 FFI 测试
cargo test --manifest-path crates/Cargo.toml

# 2. 编译宿主机 & Android JNI libluna_core.so（需安装 cargo-ndk 与 NDK）
cargo build --manifest-path crates/Cargo.toml -p luna-ffi --release
(cd crates && RUSTFLAGS="-C link-arg=-Wl,-z,max-page-size=16384" cargo ndk \
  -t arm64-v8a -t armeabi-v7a -t x86_64 --platform 24 \
  -o ../apps/flutter_app/android/app/src/main/jniLibs build -p luna-ffi --release)

# 3. 测试并构建 TypeScript 核心库 (@lunatavern/core)
pnpm --filter @lunatavern/core test
pnpm --filter @lunatavern/core build

# 4. 构建 Tauri v2 桌面端前端并检查 Rust 宿主
pnpm --filter @lunatavern/desktop build
cargo check --manifest-path apps/desktop/src-tauri/Cargo.toml

# 5. Flutter 静态分析与全部测试（核心 + FFI + Widget 冒烟测试）
(cd apps/flutter_app && flutter analyze && flutter test)

# 6. 编译签名 Android Release APK 并输出到 dist/
(cd apps/flutter_app && flutter build apk --release)
mkdir -p dist
cp apps/flutter_app/build/app/outputs/flutter-apk/app-release.apk dist/Otherlane-v1.7.1-universal-release.apk
bash scripts/verify-apk.sh dist/Otherlane-v1.7.1-universal-release.apk
```

### 4.3 一键全量构建与校验脚本

```bash
./scripts/build-all.sh           # 运行全部测试 + 构建桌面端 + 编译并校验 Android Release APK
./scripts/build-all.sh --with-ndk # 额外编译 arm64-v8a、armeabi-v7a 和 x86_64 的 libluna_core.so
```

### 4.4 Release 签名配置说明

构建前设置下方环境变量。发布前用 `bash scripts/verify-apk.sh 文件名.apk` 逐包核对 V1、V2、V3 签名及 16 KB 对齐，再与上一版核对签名证书的 SHA-256。部分 vivo 和 iQOO 安装器会检查 V1 证书，只有 V2 签名的包即使通过默认校验，也可能无法安装。

Release 构建必须使用正式签名。通过 `LUNA_KEYSTORE_PATH` 指定仓库外的密钥库，未指定时读取 `apps/flutter_app/android/luna-release.keystore`。设置 `LUNA_KEYSTORE_PASS`；私钥密码与密钥库相同时可省略 `LUNA_KEY_PASS`。

```bash
export LUNA_KEYSTORE_PATH="$HOME/.config/lunatavern/release.p12"
export LUNA_KEYSTORE_PASS="$(<"$HOME/.config/lunatavern/release.pass")"
export LUNA_KEY_ALIAS="lunatavern"
```


## 品牌与兼容性

门后街 · Otherlane 原名 LunaTavern。只更新新建内容的默认展示名，不改写已保存的角色、聊天、预设或主题。

| 标识 | 保留原因 |
| --- | --- |
| com.lunatavern.app、原签名与密钥别名、Kotlin 命名空间 | 覆盖升级、原生入口和桌面应用数据定位 |
| luna_tavern、lunatavern_desktop_v1、lunatavern_desktop_prefs_v1 | 沿用原数据目录、数据库和偏好设置 |
| luna.*、extensions.luna | 读取旧插件配置和角色卡扩展 |
| luna-core、luna-ffi、libluna_core、luna_*、@lunatavern/*、lunatavern_desktop_lib | 保持构建依赖、动态库加载、原生接口和包引用兼容 |
| LUNA_*、旧服务域名 | 沿用签名与构建环境，不将已有连接改向未经验证的新地址 |
