# 发布到 GitHub

本目录已按可直接推送的仓库形态整理（含 `.gitignore` 与 `LICENSE`），不含固件备份、校准数据或编译产物。

## 方式 A：一键脚本（Windows，需能访问 github.com）

在能访问 GitHub 的环境设置 token（classic `repo` 或 fine-grained `public_repo` 权限），然后运行：

```powershell
$env:GITHUB_USER = "YOUR_GITHUB_USER"
$env:GITHUB_TOKEN = "YOUR_GITHUB_TOKEN"
powershell -ExecutionPolicy Bypass -File .\push_to_github.ps1
```

脚本会自动：安装 git（缺失时）→ 创建远程仓库（已存在则复用）→ `git init` → `commit` → `push` → 从 remote URL 移除 token。
自定义仓库名：`-RepoName openwrt-rtl8198e-7dr6430 -Private`。

## 方式 B：手工命令（任意系统）

```sh
cd openwrt-rtl8198e
git init -b main
git add .
git commit -m "Add RTL8198E / TL-7DR6430 OpenWrt port skeleton with GPL DTS register map"
gh repo create openwrt-rtl8198e-7dr6430 --public --source=. --push
```

无 `gh` 时：

```sh
git remote add origin https://github.com/YOUR_GITHUB_USER/openwrt-rtl8198e-7dr6430.git
git push -u origin main
```

## 发布前注意

- 仓库内所有 `interrupts = <0 0 4>` 均为编译占位，README 与 `ref/elnath-registers.md` 已明确标注，不会误导为可直接烧录的固件。
- 不要把 `radio.bin`、`default-mac`、整片 NAND 备份或原厂固件提交进公开仓库（`.gitignore` 已屏蔽常见名称）。
- 若追踪上游 `alphaonex86/openwrt` 的 `realtek-elnath` target，建议本仓库定位为「板级 DTS + 寄存器资料 + 升级脚本」，驱动代码以 submodule 或 patch 形式引入，避免整棵 OpenWrt 树入库。
