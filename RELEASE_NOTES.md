<!--
Notes for the release being cut. The release workflow publishes this file as the
release body and appends the digests it just built, so it must mention the version
being tagged: the workflow fails the release when this file does not contain the
tag it is publishing. Replace the text below with the notes for the next version
before tagging, and keep the three translations in step.
-->

# Time Machine Boost v0.6.3

Touch Bar controls, Universal release builds, and CI hardening.

### English

- **Touch Bar controls.** On MacBook Pro models with a Touch Bar, the main window now provides a window-level bar with the verified status, a contextual Boost / Restore / Read State action, and Refresh. The controls reuse `BoostViewModel` and never keep an independent toggle state. Other windows and Macs without a Touch Bar are unchanged.
- **Refresh button layout.** The Refresh item now configures its title and icon together, preventing the icon and longer labels from overlapping.
- **Universal app.** `.github/workflows/release.yml` now builds both `arm64` and `x86_64`, merges them with `lipo`, and verifies both architectures before publishing. The same archive runs on Apple Silicon and Intel Macs.
- **Localization and CI.** The release workflow validates the English, Simplified Chinese, and Spanish localization files, including matching key sets and duplicate keys, and now runs on GitHub's supported `macos-15` runner.
- The kernel parameter, administrator authorization model, log predicate, and macOS 13 deployment target are unchanged. The app is still **ad-hoc signed only**; public distribution would need a Developer ID certificate and notarization.

Assets:
- `TimeMachineBoost-0.6.3-macOS.zip` — Universal GUI app (macOS 13+, Apple Silicon and Intel), built from this tag by the release workflow.
- `boost_time_machine_tui.sh` — dependency-free shell TUI/CLI.
- `SHA256SUMS` — digests for both files above.

---

### 简体中文

- **Touch Bar 控制**：在配备 Touch Bar 的 MacBook Pro 上，主窗口新增窗口级 Touch Bar，显示经过回读验证的状态，并提供随状态变化的 Boost / 恢复默认 / 读取状态主操作和刷新按钮。控制复用 `BoostViewModel`，不保存独立的开关状态。其他窗口和不带 Touch Bar 的 Mac 不受影响。
- **刷新按钮布局**：刷新项现在同时配置标题和图标，避免图标与较长文案重叠。
- **Universal App**：`.github/workflows/release.yml` 现在同时构建 `arm64` 与 `x86_64`，使用 `lipo` 合并并校验两种架构后再发布。同一个压缩包可在 Apple Silicon 与 Intel Mac 上运行。
- **本地化与 CI**：发布流程会校验 English、简体中文和 Español 三份本地化文件，包括键集合一致性和重复键；工作流已升级至 GitHub 支持的 `macos-15` runner。
- 内核参数、管理员授权模型、日志谓词与 macOS 13 部署目标均未改变。App 仍然**仅做 ad-hoc 签名**；若要公开发布，仍需 Developer ID 证书与公证。

附件：
- `TimeMachineBoost-0.6.3-macOS.zip` — Universal GUI App（macOS 13 及以上，支持 Apple Silicon 与 Intel），由发布工作流从该标签构建。
- `boost_time_machine_tui.sh` — 无依赖的 Shell TUI/CLI。
- `SHA256SUMS` — 上述两个文件的摘要。

---

### Español

- **Controles de Touch Bar.** En los MacBook Pro con Touch Bar, la ventana principal muestra ahora una barra de nivel de ventana con el estado verificado, una acción contextual Boost / Restaurar / Leer estado y Actualizar. Los controles reutilizan `BoostViewModel` y no guardan un estado de interruptor independiente. Las demás ventanas y los Mac sin Touch Bar no cambian.
- **Diseño del botón Actualizar.** El elemento Actualizar configura ahora su título e icono juntos, evitando que el icono y los textos largos se superpongan.
- **App universal.** `.github/workflows/release.yml` compila `arm64` y `x86_64`, los combina con `lipo` y verifica ambas arquitecturas antes de publicar. El mismo archivo funciona en Macs Apple Silicon e Intel.
- **Localización y CI.** El flujo de publicación valida los archivos de English, chino simplificado y Español, incluida la coincidencia de claves y los duplicados, y ahora se ejecuta en el runner compatible `macos-15` de GitHub.
- El parámetro del kernel, el modelo de autorización de administrador, el predicado de los registros y el objetivo de macOS 13 no cambian. La app sigue **solo con firma ad-hoc**; la distribución pública requeriría un certificado Developer ID y notarización.

Archivos:
- `TimeMachineBoost-0.6.3-macOS.zip` — app GUI universal (macOS 13+, Apple Silicon e Intel), compilada desde esta etiqueta por el flujo de publicación.
- `boost_time_machine_tui.sh` — TUI/CLI de shell sin dependencias.
- `SHA256SUMS` — resúmenes de los dos archivos anteriores.
