# 发布记录与校验

安装包和源码包在 [GitHub Releases](https://github.com/vict1238/YingXia/releases)。[附件清单](release-assets.json) 按标签记录文件名、字节数、SHA-256 和版本说明。下载完成后，在 PowerShell 运行 `Get-FileHash -Algorithm SHA256 文件名`，与该版本的校验文件比对。

## 查找对应版本的源码

- 首批导入的 15 个标签都指向[归档提交](https://github.com/vict1238/YingXia/tree/20cb25d)。查找早期版本源码时，请使用对应 Release 附带的源码包。例如 [Windows 2.3.0 源码](https://github.com/vict1238/YingXia/releases/download/v2.3.0/YingXia_v2.3.0_Native_Windows_Source.zip)。
- Android [2.3.1 测试版](https://github.com/vict1238/YingXia/tree/v2.3.1) 和 [2.3.2 正式版](https://github.com/vict1238/YingXia/tree/v2.3.2) 各有独立提交。打开对应标签即可查看或下载整个仓库的源码。

## 维护附件清单

发布新版本时，在 `releases` 数组中添加标签、标题、链接、说明路径和附件，更新 `release_count`、`asset_count` 与 `asset_bytes`。测试版标记 `prerelease: true`，`latest` 始终指向 GitHub 选定的正式版。自动生成的仓库源码 ZIP 和 tar.gz 不计入附件。

`original_asset_count` 和 `original_asset_bytes` 保留首次导入的 89 个原文件统计。总数还包括为首批版本生成的 15 份校验清单以及后续发布的附件。`relative_path` 记录打包时的相对路径，下载请用该条目的 Release 链接。

在仓库根目录用 PowerShell 7.3 或更新版本运行以下命令。

```powershell
./tools/check-releases.ps1
./tools/check-releases.ps1 -Online
```

第一条检查本地清单、版本说明和首页下载链接。第二条通过 GitHub API 核对标签、标题、测试版状态、文件名、大小及摘要，不下载程序。也可在 [Checks](https://github.com/vict1238/YingXia/actions/workflows/checks.yml) 中手动运行在线核对。

## 首次归档范围

[交接记录](handoff/README.md) 保留了 2026 年 10 月的开发说明、旧清单和验证结果。旧文档中的相对路径沿用当时的目录结构。

公开目录排除本机工具链、编译缓存、临时测试二进制、重复解包目录、签名私钥与密码、本机账户和播放数据，以及原始 HTTP 抓取目录；保留必要的生产 AAR、Gradle wrapper、WebView loader、图标资源及带来源和许可证的上游源码归档。排除项不影响原始交付文件，原项目目录未修改。

发布前核对了全部现有校验文件，并检查公开源码与发布源码归档中的密钥、访问令牌和会话信息。原生组件、规则、字体与再发行运行库的许可证和来源沿用各项目的第三方说明。
