# CorpLinkSwitcher

`CorpLinkSwitcher` 是一个面向 macOS 的轻量工具，用于一键「开启飞连」或「关闭飞连」。

适用于希望快速切换 CorpLink/飞连运行状态的场景，提供简洁交互与标准安装包（DMG 拖拽安装）。

项目地址：`https://github.com/conscioustime/CorpLinkSwitcher`  
Release 页面：`https://github.com/conscioustime/CorpLinkSwitcher/releases`

## 核心特性

- 一键 `开启飞连` / `关闭飞连`
- 执行前先清理相关进程，减少残留状态干扰
- 开启后自动拉起 CorpLink 应用
- 仅反馈成功/失败，不展示复杂日志
- 后台代理模式运行，不在 Dock 常驻

## 安装（推荐）

1. 前往 Release 页面下载 `CorpLinkSwitcher-<version>-macos.dmg`
2. 打开 DMG
3. 将 `CorpLinkSwitcher.app` 拖动到 `Applications`
4. 首次运行时根据系统提示授予管理员权限

## 使用方式

打开 `CorpLinkSwitcher.app` 后，选择以下操作之一：

- `开启飞连`
- `关闭飞连`

执行结束后会弹窗提示是否成功。

## Release 产物

每次发布会生成以下文件：

- `CorpLinkSwitcher-<version>-macos.dmg`
- `CorpLinkSwitcher-<version>-macos.dmg.sha256`
- `CorpLinkSwitcher-<version>-macos.zip`
- `CorpLinkSwitcher-<version>-macos.zip.sha256`

说明：

- `dmg`：面向普通用户，支持拖拽安装
- `zip`：便于自动化分发或脚本处理
- `sha256`：用于校验下载文件完整性

## 校验示例

```bash
shasum -a 256 CorpLinkSwitcher-<version>-macos.dmg
shasum -a 256 CorpLinkSwitcher-<version>-macos.zip
```

将输出与对应 `.sha256` 文件内容对比即可。

## 从源码构建（维护者）

```bash
chmod +x scripts/build-app.sh scripts/package-release.sh src/corplink-toggle.sh
./scripts/build-app.sh
./scripts/package-release.sh v1.0.0
```

构建产物默认输出到 `dist/` 目录。

## 对外发布建议

1. 提交源码（不要提交 `dist/`）
2. 创建版本标签（如 `v1.0.0`）
3. 在 GitHub Release 上传 `dmg/zip` 与对应 `sha256`
4. 使用 `docs/RELEASE_NOTES_TEMPLATE.md` 填写发布说明

## 安全与权限说明

本工具会修改系统及用户层启动项（如 `/Library/LaunchDaemons`、`/Library/LaunchAgents` 等），并需要管理员权限。请仅在你有管理权限且合规授权的设备上使用。
