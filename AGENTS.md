# AGENTS.md — `CodeEagle/pondheist-releases`

- 本仓库仅承载《锦池窃鱼记》(PondHeist) 公开 GitHub Actions 持续构建、全场景 TCA 单元测试门禁、五端编译校验与 TestFlight 云端发布工作流（不再对外发布 GitHub Release），不存放任何私有业务源码或美术资源。
- **本地零编译铁律**：严禁在本地开发机执行任何编译、打包或单测命令；一律通过更新 `source-target.json` 触发本仓库 GitHub Actions 执行远程验收。
- **私有源码擦除红线**：所有针对私有仓 `CodeEagle/PondHeist` 的检出目录（`pondheist-source`）必须在每个 Job 末尾通过 `if: always()` 强制删除（`rm -rf -- pondheist-source`）。
