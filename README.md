# PondHeist CI & TestFlight (`CodeEagle/pondheist-releases`)

《锦池窃鱼记》(PondHeist · `Fun.SelfStudio.PondHeist`) 公开持续集成、全场景 TCA 单测门禁与 TestFlight 云端发布工作流仓库（私有源码存放于 `CodeEagle/PondHeist`；本仓库不再对外发布 GitHub Release 二进制包）。

## 自动化工作流

- **`.github/workflows/pondheist-source-ci.yml`**：按 `source-target.json` 锁定的 40 位提交哈希在 GitHub Actions `macos-15` Runner 上执行全链路门禁：
  - **`compliance-and-tca-tests`**：校验精确提交祖先链、零视图宏泄漏合规门禁与 Fastlane 配置/元数据校验，实跑 `KoiPondKitTests` 与 `PondHeistTests` 全量单测并运行 7 屏 `visual-verify` 视觉回归（截图同步至 `ci-ui-snapshots` 分支），完成后通过 `if: always()` 立即擦除私有源码目录。
  - **`apple-multiplatform-build-and-release`**：使用 XcodeGen 动态生成 `PondHeist.xcodeproj`，编译验证 **macOS arm64**、**iOS**、**tvOS** 与 **visionOS** 构建及签名完整性，擦除全部私有源码后将结构化构建报告同步至 `ci-status` 分支。
- **`.github/workflows/pondheist-testflight.yml`**：基于 Fastlane 在 `macos-26` Runner 上执行配置自检（`check_all`）、多语言商店元数据同步（`upload_metadata_only`）、TestFlight 内部测试组配置（`setup_testflight_internal`）与签名打包直传 App Store Connect TestFlight（`beta`）。
  - **自动上传**：`PondHeist Source CI` 在 `main` 上由 `source-target.json` 推送触发且全部通过、且 `source-target.json` 的 `branch` 为 `main` 时，自动将同一提交签名打包并上传 **iOS** TestFlight（`workflow_run`）。指向功能分支时自动跳过。`tf-v*` 标签不再触发上传（避免同一提交重复上传）；其他平台或补传请手动运行并选择 `platforms`。
  - **构建号**：自动取 `max(TestFlight 最新构建号 + 1, 本工作流运行序号)`；对外版本号默认取 `App/project.yml` 的 `MARKETING_VERSION`。
  - **签名**：App Store Connect API Key（Admin 角色）+ `xcodebuild -allowProvisioningUpdates` 云端自动签名；如配置 `IOS_BUILD_CERTIFICATE_BASE64` 等则改用手动签名。
  - **所需 Secrets**（本仓库 Settings → Secrets and variables → Actions）：`ASC_KEY_ID`、`ASC_ISSUER_ID`、`ASC_PRIVATE_KEY_BASE64`（`.p8` 文件的 base64）。缺失时自动上传会跳过并给出警告。
  - **测试员**：默认不同步/添加内部测试组成员；仅手动运行并勾选 `sync_internal_testers` 时才执行。从不提交外部测试审核或 App Store 审核。

## 常用脚本

- **初始化/同步云端 ASC Secrets**（自动读取环境变量或本机 `~/.config/nix-darwin`，绝不打印密钥）：
  ```bash
  bash scripts/setup-asc-secrets.sh
  ```
- **一键推送源码并触发云端 TestFlight**（在 `PondHeist` 仓库根目录执行，零本地编译）：
  ```bash
  # 云端真实签名归档核验（校验 .ipa / .pkg 与 Sandbox/GameCenter Entitlements，不上传）
  ./scripts/publish_testflight.sh --dry-run

  # 手动触发 iOS + macOS 双端 TestFlight 分发
  ./scripts/publish_testflight.sh --platforms both
  ```
