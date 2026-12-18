# 系统数据清除器

原生 macOS（SwiftUI）工具，用于清理系统设置 → 通用 → 储存空间中常被计入 **系统数据** 的可回收占用。

[English](README.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [한국어](README.ko.md) · [Español](README.es.md)

## 更新说明

详见 [CHANGELOG.zh-Hans.md](CHANGELOG.zh-Hans.md)。本次包括：模拟器 dyld 缓存扫描、Cursor/VS Code 膨胀数据库识别、更安全的残余匹配，以及更准确的已释放空间统计。

## 功能

- 扫描缓存、包管理器缓存、AI 模型、开发者文件、容器/虚拟机、Application Support、沙盒数据、本地快照、废纸篓等
- 风险标记：安全 / 谨慎 / 仅查看
- 应用程序卸载（移入废纸篓）与残余清理
- 识别已卸载应用留下的残余文件
- 界面语言：简体中文、英语、日语、德语、法语、韩语、西班牙语
- **默认跟随系统语言**，可在应用内切换

## 环境要求

- macOS 14+
- Xcode / Swift 5.9+

## 构建与运行

```bash
./scripts/build_app.sh
open dist/系统数据清除器.app
```

## 完全磁盘访问权限

若扫描结果明显偏少，请在 **系统设置 → 隐私与安全性 → 完全磁盘访问权限** 中添加本应用。

## 安全提示

- 优先勾选「安全」项
- 「谨慎」项可能删除聊天记录、模型、虚拟机镜像或应用数据
- 不会删除 macOS 系统本体
- 与系统设置中的「系统数据」数字通常不完全一致

## 许可证

**个人免费 · 商业受限许可（PFCR-1.0）** — 见 [LICENSE](LICENSE)

- 个人非商业使用：**免费**
- 商业使用 / 商业二次开发：**必须获得授权** — 见 [COMMERCIAL.md](COMMERCIAL.md)
