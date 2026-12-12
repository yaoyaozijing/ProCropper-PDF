 [中文](README.md) | [English](README.en.md) | [日本語](README.ja.md)
 
 <a href="https://apps.microsoft.com/detail/9mtsvmhn3p7z?referrer=appbadge&mode=full" target="_blank"  rel="noopener noreferrer">
	<img src="https://get.microsoft.com/images/zh-cn%20light.svg" width="200"/>
</a>

# ProCropper PDF

一个基于 Flutter 的跨平台 PDF 裁边工具，致力于在移动端与桌面端提供更智能、更高效的 PDF 裁边体验，单应用独立运行，无需依赖额外运行环境。

本项目参考了 Briss 的叠加预览与分组裁切思路，并在此基础上进行了优化与改进。
系统能够根据页面内容（文字/墨迹分布）自动分析结构，将页面划分为不同裁切分组，并生成对应裁切区域，从而显著减少用户手动操作成本。

# 功能特性

- [x] PDF 叠加预览
- [x] 多种页面智能分组策略
- [x] 裁切框自动生成
- [x] 支持手动调整裁切框范围
- [x] 支持多页裁剪框复制粘贴
- [x] 支持为单一分组添加多裁剪框，实现割页效果
- [x] 支持手动过滤页面边缘区域
- [x] 支持锁定纵横比，为多种屏幕尺寸提供全屏体验
- [x] 支持向外扩展留白模式
- [x] 移动端支持分享导入、导出PDF
- [x] 桌面端支持参数和拖动导入
- [x] 主页支持拖动导入PDF
- [x] 编辑器页面支持响应式布局，同时适配大屏幕和小屏幕操作体验
- [x] 支持多种语言（汉语、英语、日语）
- [x] E-ink 显示优化
- [x] 处理加密的 PDF
- [x] 预览裁边效果
- [x] 全自动批量裁边
- [x] 逐页精准裁边
- [x] 命令行模式（Windows、Linux）
- [x] 性能优化与大文件支持增强

# 命令行模式

桌面端（Windows、Linux）支持无界面的命令行裁边，适合脚本和批处理。命令行使用与界面相同的分组、自动裁边流程，运行时不显示窗口，也不影响已打开的界面实例。

```
procropper_pdf_cli <输入> [<输入> ...] [选项]      # Windows
procropper_pdf --cli <输入> [<输入> ...] [选项]    # Linux（Windows 也可用）
```

`<输入>` 可以是 PDF 文件，也可以是包含 PDF 的文件夹。

| 选项 | 说明 |
|---|---|
| `-o, --output <路径>` | 输出文件（仅一个 PDF 输入时）或输出文件夹。默认在源文件旁生成 `<文件名>_cropped.pdf` |
| `--per-page` | 逐页精准模式：每页单独检测裁边 |
| `--level <强度>` | 分组强度：`balanced`（平衡，默认）或 `strict`（严格） |
| `--no-odd-even` | 不区分奇偶页 |
| `--exclude <页码>` | 不裁边的页面，如 `1-3,10` |
| `--edge-filter <左,上,右,下>` | 检测时忽略页面四边的百分比，如 `0,5,0,5` |
| `-r, --recursive` | 同时处理子文件夹中的 PDF（输出时保持目录结构） |
| `--password <密码>` | 加密 PDF 的密码 |
| `-f, --overwrite` | 覆盖已存在的输出文件（默认跳过） |
| `-h, --help` | 显示帮助 |

退出码：`0` 全部成功，`1` 部分文件失败，`2` 参数错误。

示例：

```powershell
# 裁一个文件，输出到 D:\out\book.pdf
procropper_pdf_cli book.pdf -o D:\out\book.pdf

# 逐页精准模式
procropper_pdf_cli scan.pdf --per-page

# 递归处理整个文件夹，严格分组，输出到另一个文件夹
procropper_pdf_cli D:\papers -r --level strict -o D:\papers_cropped
```

说明：

- Windows 上请使用与主程序同目录的 `procropper_pdf_cli.exe`：命令行会等待它完成，并能取得退出码。直接运行 `procropper_pdf.exe --cli` 也能工作，但终端不会等待它结束。
- Linux 下需要图形会话（X11 或 Wayland）才能启动。
- macOS 版运行在 App 沙盒中，无法读写任意路径，暂不支持命令行模式；移动端没有命令行模式。
- 运行时 stderr 首行可能出现一条 Flutter 引擎日志（Impeller），可忽略。

# 支持平台

- [x] Windows
- [x] macOS
- [x] Android
- [x] iOS
- [x] Linux（实验性）

# 截图

### 标准模式（平板、电脑）
![标准模式](assets/snapshots/snapshot.png)

### 紧凑模式（手机）
![紧凑模式](assets/snapshots/snapshot_compact.png)