# Development Log

本文件用于记录跨对话、跨开发者的工作交接信息。它不属于用户文档，也不替代
`RELEASE_NOTES.md`。

## 2026-12-01 — Touch Bar support and CI hardening

### 当前状态

- Git 仓库根目录是 `Project/`，外层目录只是工作区，不是仓库。
- 主分支为 `main`，远程为 `origin`
  （`QUARTET-ITO-2000/TimeMachine_Boost`）。
- 提交 `3a812c0` 增加了主窗口 Touch Bar 支持。
- 发布版本 `0.6.3 (11)` 已通过标签 `v0.6.3` 正式发布；
  `RELEASE_NOTES.md` 已更新。
- 旧预览包 `TimeMachineBoost-0.6.2-touchbar-preview.zip` 未纳入 Git。

### Touch Bar 实现

- 使用窗口级 `NSWindow.touchBar`，而不是 SwiftUI 的 `.touchBar` 修饰器。
  SwiftUI 方案依赖当前焦点，挂在普通布局容器上可能不显示。
- 业务状态、授权和回读验证仍全部复用 `BoostViewModel`，Touch Bar 不保存自己的
  开关状态。
- 主按钮根据已验证状态显示“Boost / Restore / Read State”，忙时禁用；授权取消
  或失败不会产生乐观翻转。
- 刷新按钮必须在初始化
  `NSButtonTouchBarItem(identifier:title:image:target:action:)` 时同时传入标题和
  图片。先创建空标题、之后再设置标题会导致图标与文字重叠或按钮显示异常。
- Touch Bar 只在主窗口和带有 Touch Bar 的 MacBook Pro 上出现；日志窗口暂未增加
  Touch Bar。
- 最新布局修复尚未在 Touch Bar 真机上完成最终视觉确认。重点检查刷新按钮、
  西语长文案和授权框返回后的状态刷新。

### 构建与发布

- `App/build.sh` 支持 `TMB_ARCHS`：

  ```sh
  TMB_ARCHS="arm64 x86_64" sh App/build.sh /tmp/dist
  ```

- 默认仍只编译本机架构；CI 和正式预览包应显式构建 Universal。
- 已验证 Universal 二进制包含 `x86_64 arm64`，且 ad-hoc 签名校验通过。
- `scripts/check-localizations.sh` 会校验三个 `.strings` 文件可解析、无重复键、
  键集合一致。当前三种语言均为 76 个键。
- `.github/workflows/release.yml` 现在会：
  - 构建 Universal App；
  - 校验 `arm64` 与 `x86_64` 都存在；
  - 执行本地化检查；
  - 保留原有的签名、特权命令、打包、摘要和标签发布流程。
- 工作流增加了并发控制：分支和 PR 的新运行会取消旧运行，标签发布不会被取消。
- 2026-12-01 的两次推送（`3a812c0`、`ac031de`）都在启动约 1 秒后被取消，所有
  步骤均未开始。GitHub Actions 页面给出的真实原因是
  `The configuration 'macos-14-arm64-us-default' is not supported`；不是代码、
  签名或并发策略失败。
- 三个 job 已从 `macos-14` 升级到 `macos-15`。提交 `31002fd` 的运行
  `46476863253` 已成功：Universal 构建、架构检查、本地化检查、bundle 签名、
  特权命令检查和 release-assets 上传全部通过。该次运行大部分时间在等待 macOS
  runner，属于容量排队，不是工作流故障。
- `v0.6.3` 发布提交为 `a54032a`，Release：
  `https://github.com/QUARTET-ITO-2000/TimeMachine_Boost/releases/tag/v0.6.3`。
- 标签工作流 `46482952628` 的构建、验证和 Release 创建均成功。最后的
  `record-digests` 作业因 macOS arm64 runner 容量不足被取消，摘要已在本文件中
  手工补写。并发触发的 main 工作流 `46482952196` 也因同一容量问题未启动。
- 发布附件已下载复核：版本 `0.6.3 (11)`，架构 `x86_64 arm64`，签名有效；
  `TimeMachineBoost-0.6.3-macOS.zip` 的 SHA-256 为
  `fabf9c743dfc307e39e574c1fd6978b79691cb9f9eb1f56f495c26c8a43733ed`。
- `record-digests` 不依赖 macOS，现已迁至 `ubuntu-latest`，避免 Release 创建后
  再因 macOS runner 容量不足而失败。
- GitHub Actions 的 Node.js 20 弃用警告已跟进：`actions/checkout` 升级到 `v7`，
  `actions/upload-artifact` 升级到 `v7`，`actions/download-artifact` 升级到
  `v8`。这些版本使用 Node.js 24，避免继续依赖 GitHub 的临时兼容运行。

### 常用验证

```sh
cd Project
sh scripts/check-localizations.sh
TMB_ARCHS="arm64 x86_64" sh App/build.sh /tmp/dist
/usr/bin/lipo -archs /tmp/dist/TimeMachineBoost.app/Contents/MacOS/TimeMachineBoost
codesign --verify --deep --strict /tmp/dist/TimeMachineBoost.app
```

### 待办

- 在 Touch Bar 真机上确认刷新按钮布局和 VoiceOver 文案。
- 可选：把 CI 与 Release 拆成两个 workflow，减少 PR 运行中的发布逻辑；
  当前单 workflow 可以工作，不是阻塞项。
