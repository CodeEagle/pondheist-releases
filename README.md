# PondHeist CI & TestFlight (`CodeEagle/pondheist-releases`)

《锦池窃鱼记》(PondHeist · `Fun.SelfStudio.PondHeist`) 公开持续集成、全场景 TCA 单测门禁与 TestFlight 云端发布工作流仓库（私有源码存放于 `CodeEagle/PondHeist`；本仓库不再对外发布 GitHub Release 二进制包）。

## 自动化工作流

- **`.github/workflows/pondheist-source-ci.yml`**：按 `source-target.json` 锁定的 40 位提交哈希在 GitHub Actions `macos-15` Runner 上执行全链路门禁：
  - **`compliance-and-tca-tests`**：校验精确提交祖先链、零视图宏泄漏合规门禁与 Fastlane 配置/元数据校验，实跑 `KoiPondKitTests` 与 `PondHeistTests` 全量单测并运行 7 屏 `visual-verify` 视觉回归（截图同步至 `ci-ui-snapshots` 分支），完成后通过 `if: always()` 立即擦除私有源码目录。
  - **`apple-multiplatform-build-and-release`**：使用 XcodeGen 动态生成 `PondHeist.xcodeproj`，编译验证 **macOS arm64**、**iOS**、**tvOS** 与 **visionOS** 构建及签名完整性，擦除全部私有源码后将结构化构建报告同步至 `ci-status` 分支。
- **`.github/workflows/pondheist-testflight.yml`**：基于 Fastlane 在 `macos-26` Runner 上执行配置自检（`check_all`）、多语言商店元数据同步（`upload_metadata_only`）、TestFlight 内部测试组配置（`setup_testflight_internal`）与签名打包直传 App Store Connect TestFlight（`beta`）。
