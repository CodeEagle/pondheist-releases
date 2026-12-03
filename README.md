# PondHeist Releases (`CodeEagle/pondheist-releases`)

《锦池窃鱼记》(PondHeist · `Fun.SelfStudio.PondHeist`) 公开持续集成、全场景 TCA 单测门禁与 Apple 多端构建发布仓库（私有源码存放于 `CodeEagle/PondHeist`）。

## 自动化验收与 Release 流水线

`.github/workflows/pondheist-source-ci.yml` 按 `source-target.json` 锁定的 40 位提交哈希在 GitHub Actions `macos-15` Runner 上执行全链路门禁：

- **`compliance-and-tca-tests`**：校验精确提交祖先链、零视图宏泄漏合规门禁，依次实跑 `KoiPondKitTests`（真 3D 荷池网格 + 二期清溪池动态挂载）与 `PondHeistTests` 全量 6 大 TCA 单测套件（覆盖养鱼孵卵、四档防偷、三竿张力博弈、双轨实时抓包幂等去重、乐观锁 Rebase 与极端对抗边界），完成后通过 `if: always()` 立即擦除私有源码目录。
- **`apple-multiplatform-build-and-release`**：使用 XcodeGen 动态生成 `PondHeist.xcodeproj`，编译验证 **macOS arm64 原生 `PondHeist.app`** 与 **iOS 17+ `PondHeist.app`**，擦除全部私有源码后自动创建 **GitHub Release** 并上传已签名的 macOS 原生应用包，同时将结构化构建报告同步至 `ci-status` 分支。
