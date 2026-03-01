# 发布流程（手动）

## 1) 准备

- 确认 `src/` 与 `assets/` 变更已提交
- 更新版本号（建议使用 `vX.Y.Z`）

## 2) 构建与打包

```bash
cd <repo-dir>
./scripts/package-release.sh v1.0.0
```

会生成：

- `dist/release/CorpLinkSwitcher-v1.0.0-macos.zip`
- `dist/release/CorpLinkSwitcher-v1.0.0-macos.zip.sha256`
- `dist/release/CorpLinkSwitcher-v1.0.0-macos.dmg`
- `dist/release/CorpLinkSwitcher-v1.0.0-macos.dmg.sha256`

## 3) Git 标签

```bash
git tag v1.0.0
git push origin v1.0.0
```

## 4) GitHub Release

- 新建 Release（Tag: `v1.0.0`）
- 上传 dmg/zip 与对应 sha256
- 使用 `docs/RELEASE_NOTES_TEMPLATE.md` 填写发布说明
