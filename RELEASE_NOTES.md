# AsmCodePad — Release Notes / 发布说明

**版本 Version:** v43 · Public update / 公开发布更新  
**日期 Date:** 2026-12-04  
**平台 Platform:** Windows x64  
**可执行文件 Executable:** `bin/AsmCodePad.exe` (~182 KB / 185,856 bytes)

---

## 中文

### 发布亮点

- **约 182 KB 单文件**：纯 MASM64 x64 汇编实现，无第三方运行时，拷贝即用。
- **桌面新建文本文档**：注册 TXT 类型时保留 Windows 资源管理器「新建 → 文本文档」入口。
- **多类型图标**：TXT / JSON / XML / CS / SQL / WEB 六类文件显示专属图标与友好类型名。
- **极低内存占用**：打开后约 **1.8 MB**；加载 300 KB Markdown 文档约 **2.4 MB**。
- **秒开大文件**：轻量语法着色，**10 MB 文件也能秒开**，滚动流畅不闪烁。
- **多语言高亮**：覆盖 JSON、XML、HTML、Vue、C#、Python、JS/TS、SQL、CSS、Java、C/C++、Rust、Markdown 等常见格式。
- **直接看 Markdown**：内置轻量预览，带可折叠目录、代码块复制按钮与表格（含合并单元格）支持。
- **编辑器级体验**：行号栏、当前行高亮、状态栏、查找替换（含正则）、一键格式化、多编码支持。
- **六种界面语言**：中文、英文、日文、法文、德文、西班牙文；浅色 / 深色 / 暖色主题。

### 本次包含

- 完整 MASM64 源码：`src/`、`include/`、`resource.rc`
- 可直接运行的 `bin/AsmCodePad.exe`
- 构建脚本 `build.bat` 与文件关联脚本 `register_file_icons.bat`
- 中英文双语 `README.md`

### 已知边界

- Markdown 预览是内置轻量渲染器，不是完整的 CommonMark / GitHub Flavored Markdown 实现。
- 正则表达式为纯汇编实现的常用语法子集，不等同于 PCRE 全量语法。
- 文件关联脚本只写入当前用户（HKCU），不会修改系统级关联。

### 获取与使用

下载并解压发布包，直接运行 `AsmCodePad.exe`。若要从源码构建，请使用 Visual Studio 2022 的 C++ 工具链运行 `build.bat`。

**SHA-256 (`AsmCodePad.exe`)**：`bc17e9ae63d44971155329e402d7ece2d5d003197b33da7ffe76a21bb7763048`

---

## English

### Highlights

- **Approximately 182 KB single file**: written in pure MASM64 x64 assembly, no third-party runtime, ready to run.
- **Desktop "New Text Document"**: preserves the Windows Explorer "New → Text Document" entry when the TXT group is registered.
- **Multi-type icons**: dedicated icons and friendly type names for TXT / JSON / XML / CS / SQL / WEB files.
- **Extremely low memory usage**: about **1.8 MB** after opening and about **2.4 MB** with a 300 KB Markdown document loaded.
- **Instant on large files**: lightweight syntax coloring; even a **10 MB** file opens instantly with smooth, flicker-free scrolling.
- **Multi-language highlighting**: JSON, XML, HTML, Vue, C#, Python, JS/TS, SQL, CSS, Java, C/C++, Rust, Markdown and more.
- **Markdown ready**: built-in lightweight preview with a collapsible table of contents, code-block copy buttons and table support including merged cells.
- **Editor-grade experience**: line numbers, current-line highlight, status bar, find & replace with regex, one-key formatting and full encoding support.
- **Six UI languages**: Chinese, English, Japanese, French, German and Spanish, with light / dark / warm themes.

### What is included

- Complete MASM64 source: `src/`, `include/`, `resource.rc`
- Ready-to-run `bin/AsmCodePad.exe`
- Build script `build.bat` and file-association script `register_file_icons.bat`
- Bilingual `README.md` in Chinese and English

### Known limitations

- The Markdown preview is a lightweight built-in renderer, not a complete CommonMark / GitHub Flavored Markdown implementation.
- The regex engine implements a practical subset in assembly, not the full PCRE syntax.
- The file-association script writes to HKCU only and does not change system-wide associations.

### Get started

Download and extract the release archive, then run `AsmCodePad.exe`. To build from source, run `build.bat` with the Visual Studio 2022 C++ toolchain installed.

**SHA-256 (`AsmCodePad.exe`)**: `bc17e9ae63d44971155329e402d7ece2d5d003197b33da7ffe76a21bb7763048`
