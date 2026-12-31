# 预设回归

在仓库根目录运行 Rust 和 TS 命令。Flutter 命令在 apps/flutter_app 下运行。

- cargo test --manifest-path crates/Cargo.toml --workspace：检查作用域、前后查找、扩展往返和全局优先。
- cargo build --manifest-path crates/Cargo.toml -p luna-ffi --release：为 Flutter 准备宿主机库。
- flutter analyze 和 flutter test：检查会话恢复、档位覆盖与追加、320 像素宽面板、脚本开关与不支持提示。
- pnpm --filter @lunatavern/core test 和 pnpm --filter @lunatavern/core build：检查浏览器核心和类型。
- 可选：在 macOS 设置环境变量 HEMINI_PRESET 指向本地 Hemini-1.2.17.json 绝对路径，再运行 Rust 和 Flutter 测试。验证 34 条规则、扩展往返、历史清理和篇幅说明。附件不入库。
- 真机验收：切换两个会话并重启，核对字数档位互不影响；预览和发送采用相同指令。确认切换预设后旧规则不再作用。
