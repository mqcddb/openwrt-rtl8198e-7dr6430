# 只用浏览器发布到 GitHub（无需 git / gh / 命令行）

1. 打开 https://github.com → 右上角 `+` → **New repository**。
2. 填 Repository name，例如 `openwrt-rtl8198e-7dr6430`，选 **Public**，勾选 **Add a README file** 可跳过（本目录已有 README.md），点 **Create repository**。
3. 在新仓库页面点 **Add file → Upload files**。
4. 把整个 `openwrt-rtl8198e` 文件夹直接拖进上传框（Chrome / Edge 支持拖文件夹，会保留子目录结构）；若浏览器不支持拖文件夹，先解压 `openwrt-rtl8198e.zip`，再全选文件夹内所有文件与子目录拖入。
5. 底部 Commit changes 填 `Add TL-7DR6430 OpenWrt port skeleton + GPL RTL9607F register map`，点 **Commit changes**。
6. 完成。之后任何修改都可继续用 **Add file → Upload files** 或在网页上点铅笔图标编辑。

## 上传前检查

- `.gitignore`、`LICENSE`、`README.md`、`GITHUB_PUBLISH.md` 均在根目录。
- 目录内不含固件备份、校准数据或编译产物（`.gitignore` 已列出禁止提交的文件名）。
- `ref/gpl/` 是下载自 jameywine/GPL-for-GP3000（GPL-2.0）的原始设备树参考，可一并上传；不想附带原始源码可只上传 `ref/elnath-registers.md`。
- 若要改仓库名或转私有：仓库 **Settings → General → Danger Zone**。
