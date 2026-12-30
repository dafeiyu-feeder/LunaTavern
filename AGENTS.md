# Repository Guidelines

## 项目概览

LunaTavern 是兼容 SillyTavern 数据格式的 AI 角色扮演客户端。Android 是主要发布平台，桌面端共享 Rust 核心。当前模式在本地保存数据，设备直连用户配置的模型服务。

**每次实现新功能，必须在同一变更中更新根 [README.md](README.md)。** 在对应章节写清用途、操作入口和适用平台。交付前核对步骤与链接，缺少更新视为未完成。

## 架构与数据流

- Android：`main.dart` 等待 `AppState.initialize()`，再通过 `ChangeNotifierProvider` 注入状态。界面调用 `AppState`，由它协调插件、存储与模型请求。
- 发送和预览共用 `_prepareInput`、`_assemblePrompt`。`RustBridge.buildPrompt` 通过 `luna_build_prompt` 调用 Rust，原生库不可用时走 Dart 实现。预览只读快照，不切换会话、不写盘、不请求模型。
- 发送时，`LlmProvider` 按连接协议生成请求，`AppState` 消费 `StreamChunk`，运行接收钩子后保存回复。`LocalDataRepository` 用临时文件加重命名写入 JSON，聊天按会话分文件。
- 桌面端由 React 和 Zustand 管理交互，通过 `tauriBridge.ts` 调用 Tauri 命令。浏览器预览使用 TypeScript 实现，不能替代原生验证。

## 关键目录

| 路径 | 修改范围 |
| --- | --- |
| `apps/flutter_app/lib/` | `screens/` 和 `widgets/` 放界面，`state/` 编排业务，`core/` 隔离外部依赖 |
| `crates/luna-core/` | 角色卡、世界书、宏、正则与提示词编排，不依赖 UI |
| `crates/luna-ffi/` | Android 的 C ABI、JSON 编解码和内存管理 |
| `apps/desktop/`、`packages/core/` | 桌面应用与 TypeScript 核心库 |
| `apps/server/` | 自托管与云端设计文档，尚无可运行服务 |

根 `server.js`、`src/`、`public/` 和 `tests/` 属于上游 SillyTavern。仅在任务明确涉及上游时修改；先读对应目录的开发指南。不要在真实用户目录启动测试服务。

## 开发命令

从仓库根目录执行，按改动选择命令。桌面端依赖 `@lunatavern/core` 的构建产物，先构建核心库。

```bash
# Android
(cd apps/flutter_app && flutter pub get --enforce-lockfile)
(cd apps/flutter_app && flutter analyze && flutter test test/preset_state_test.dart)
(cd apps/flutter_app && flutter run)

# Rust 核心与宿主机动态库
cargo test --manifest-path crates/Cargo.toml -p luna-core --test preset_engine
cargo test --manifest-path crates/Cargo.toml -p luna-ffi --test ffi_tests
cargo build --manifest-path crates/Cargo.toml -p luna-ffi --release

# TypeScript 与桌面端
pnpm install --filter @lunatavern/desktop...
pnpm --filter @lunatavern/core test
pnpm --filter @lunatavern/core build
pnpm --filter @lunatavern/desktop tauri:dev
pnpm --filter @lunatavern/desktop build
cargo check --manifest-path apps/desktop/src-tauri/Cargo.toml
```

## 代码约定与常用模式

- 保持文件现有格式，代码注释用英文，Luna 界面用中文。Dart 文件名用 `snake_case`，类型用 `UpperCamelCase`，私有成员用 `_lowerCamelCase`。用 `dart format` 格式化改动文件，沿用 `material_ui` 组件。
- 通过 `AppState` 构造器注入仓库、桥接层和生成服务。界面用 `context.watch` 订阅、`context.read` 执行动作，不直接读写文件。跨 `await` 使用界面上下文前检查 `mounted`。
- 用 `await for` 消费生成流，保留 `CancelToken` 取消路径，区分无响应与部分输出后失败。不要吞掉持久化错误或用空集合覆盖损坏的数据。
- Rust 函数用 `snake_case`，核心返回 `LunaResult<T>`。FFI 返回 `ok` 与 `data` 或 `error`，调用方在 `finally` 中用 `luna_free_string` 释放 Rust 返回的字符串。
- 改 JSON 字段时同步检查 Dart 的 `fromJson`、`toJson`、`copyWith` 和 Rust 的 serde 别名。保留旧数据与未知非敏感字段，预设不得携带连接密钥。

## 重要文件

- Android：`apps/flutter_app/lib/main.dart` 是入口；`lib/state/app_state.dart` 管理会话和生成；`lib/core/contracts/modes.dart` 定义接口；`lib/core/rust_bridge.dart` 绑定原生库。后三个路径相对 `apps/flutter_app/`。
- 共享逻辑：`crates/luna-core/src/prompt.rs` 负责编排，`crates/luna-ffi/src/lib.rs` 导出 `luna_*`。桌面命令在 `apps/desktop/src-tauri/src/lib.rs`，状态在 `apps/desktop/src/store/useLunaStore.ts`。
- Android 版本只改 `apps/flutter_app/pubspec.yaml` 的 `version`，同步递增构建号。签名与 SDK 配置在 `apps/flutter_app/android/app/build.gradle.kts`，构建步骤见 [架构与构建指南](LUNA_ARCHITECTURE.md)。

## 运行环境与工具

- Flutter ≥ 3.47，Dart ≥ 3.14 且低于 4。Android 使用 SDK 36、最低 API 24，构建可用 JDK 21。交叉编译需 Rustup、`cargo-ndk` 和 Flutter 指定的 NDK。
- Node.js 20+。`pnpm-workspace.yaml` 管理桌面端和 TypeScript 核心；根 npm 脚本及 `package-lock.json` 属于上游，勿混用锁文件。桌面 Rust 工程不在 `crates/Cargo.toml` 工作区内。

## 测试与验收

- 上游 PR 检查不覆盖 Luna。按影响范围运行 `flutter_test`、Cargo 集成测试和 Vitest。共享算法改动要对照 Rust、Dart 回退和 TypeScript 的对应行为；覆盖旧数据、失败路径和受影响的调用方。
- `test/luna_core_test.dart` 找不到宿主机动态库时会静默跳过原生用例。先编译 `luna-ffi` 并确认库存在，再报告 FFI 通过。界面改动要实际操作小屏页面，区分组件渲染和真机测试。
- 测试用临时目录和模拟请求，禁止读取 `secrets.json` 或提交真实聊天、密钥、签名文件及构建产物。仅改上游时使用 `npm run lint`、`npm run test:unit --prefix tests` 和隔离环境中的 Playwright。

### Android 发布

1. 新克隆或 Rust 改动后用 `./scripts/build-all.sh --with-ndk` 重建 JNI。省略该参数可能复用旧库。脚本只生成通用包；在 `apps/flutter_app/` 另跑 `flutter build apk --release --target-platform android-arm64 --split-per-abi` 生成 ARM64 包。
2. 沿用正式密钥，通过环境变量传入凭据。换证书会阻止覆盖安装。**不能只验 V2**：部分 vivo 和 iQOO 安装器会因缺少 V1 证书报错。每个包都运行 `bash scripts/verify-apk.sh 文件.apk`，检查 V1、V2、V3 和 16 KB 对齐，并比对上一版证书 SHA-256。
3. 确认每个目标 ABI 都含 `libluna_core.so`。通用包覆盖 `arm64-v8a`、`armeabi-v7a`、`x86_64`。发布两份 APK 和 `SHA256SUMS.txt` 后，核对 GitHub 附件哈希。签名验证通过不代表真机安装成功。
