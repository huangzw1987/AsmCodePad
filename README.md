# AsmCodePad

> **约 182 KB 的 MASM64 极速源码查看器与轻量记事本。**  
> **An approximately 182 KB MASM64 source viewer and lightweight notepad.**

![Platform](https://img.shields.io/badge/platform-Windows%20x64-0078D6?style=flat-square)



![Language](https://img.shields.io/badge/written%20in-MASM64-7B68EE?style=flat-square)

![Size](https://img.shields.io/badge/binary-%7E182%20KB-2EA44F?style=flat-square)

![Memory](https://img.shields.io/badge/RAM-1.8%20MB-2088C0?style=flat-square)

![Speed](https://img.shields.io/badge/10%20MB%20file-instant-brightgreen?style=flat-square)



![Build](https://img.shields.io/badge/build-MSVC%20ml64-orange?style=flat-square)

![License](https://img.shields.io/badge/license-MIT-blue?style=flat-square)

[中文](#中文) · [English](#english)

---

<a id="中文"></a>

## 中文说明

### 一句话介绍

AsmCodePad 是一个用纯 x64 汇编（MASM64）写成的 Windows 源码查看器与记事本：单文件约 **182 KB**（185,856 字节），秒开、不卡大文件，能高亮二十多种常见语言，还能直接把 Markdown 渲染成可阅读的预览。

### 为什么选择它

| 维度 | AsmCodePad                                                   |
| :- | :----------------------------------------------------------- |
| 体积 | 单个 EXE 约 **182 KB**（185,856 字节），拷到 U 盘就能用                 |
| 内存 | 打开后约 **1.8 MB**；加载 300 KB Markdown 文档约 **2.4 MB**            |
| 启动 | 冷启动毫秒级，即使 **10 MB** 文件也秒开；没有 .NET / Python / Electron 运行时负担  |
| 依赖 | 仅使用 Windows 系统自带的 `Msftedit.dll` / `RICHEDIT50W` 与 Win32 API |
| 高亮 | 多语言语法高亮，滚动流畅、大文件不卡顿                                          |
| 预览 | 内置轻量 Markdown 预览，带目录、代码块复制、表格支持                              |
| 界面 | 中 / 英 / 日 / 法 / 德 / 西 六种界面语言，浅色 / 深色 / 暖色主题                  |

### 核心特性

- **多语言语法高亮**  
  自动按扩展名识别语言，也可在「语言」菜单手动切换。支持 JSON / JSONC、XML / XAML / SVG / RESX / CSPROJ、HTML / Vue / Blazor / Razor、C#、Python、JavaScript / TypeScript / JSX / TSX、SQL、CSS / SCSS / LESS、Java、C / C++、Rust、Markdown 以及纯文本。
- **极速语法高亮**  
  轻量词法着色配合行号栏与当前行高亮，阅读大源码文件依然轻快。实测 **10 MB 文件秒开**，常驻内存约 **1.8 MB**。
- **Markdown 直接预览**  
  支持标题目录（可折叠、点击跳转）、代码块与复制按钮、表格（含合并单元格）、列表、链接等常见元素。无需切换其他软件，`.md` 文件打开即可看；加载 **300 KB Markdown** 文档内存仅约 **2.4 MB**。
- **编辑器级状态栏**  
  底部实时显示当前行 / 列、总行数、总字数、当前编码与当前语言。
- **查找与正则替换**  
  `Ctrl+F` / `Ctrl+H` 打开非模态查找替换框，支持区分大小写、纯汇编正则引擎（`^ $ . * + ? \d \D \w \W \s \S [a-z] [^...]`）、`F3` 查找下一个、单次替换和全部替换。
- **一键代码格式化**  
  `Shift+Alt+F` 格式化当前文档：JSON 美化 / 压缩为单行、XML / HTML / Vue / Blazor 标签缩进、C# / JS / TS / CSS 花括号缩进、SQL 格式化。
- **完整编码处理**  
  自动识别 UTF-16 LE BOM、UTF-8 BOM、UTF-8 无 BOM；非 UTF-8 自动回退 GBK（CP936）。可通过「编码」菜单以指定编码重新打开，或转换编码后保存 / 另存为。
- **个性化设置**  
  代码折叠、自动换行、缩进引导线、2 / 4 空格缩进、三种主题、自定义字体；设置保存在注册表。
- **文件关联与拖拽**  
  `register_file_icons.bat` 可在当前用户（HKCU，无需管理员）注册 TXT / JSON / XML / CS / SQL / WEB 六类文件图标与类型名，并保留 Windows 资源管理器「新建 → 文本文档」入口。支持把文件拖进窗口、命令行传参打开、`Ctrl+G` 跳行。

### 快速开始

1. 直接运行 `bin/AsmCodePad.exe`，无需安装。
2. 或从源码构建：安装 Visual Studio 2022 并勾选「使用 C++ 的桌面开发」，双击 `build.bat`，产物位于 `bin/AsmCodePad.exe`。
3. 可选：运行 `register_file_icons.bat` 注册常用源码类型的图标与打开方式。

### 快捷键

| 快捷键                       | 功能            |
| :------------------------ | :------------ |
| `Ctrl+N`                  | 新建            |
| `Ctrl+O`                  | 打开文件          |
| `Ctrl+S` / `Ctrl+Shift+S` | 保存 / 另存为      |
| `Ctrl+F` / `Ctrl+H`       | 查找 / 替换（支持正则） |
| `F3`                      | 查找下一个         |
| `Ctrl+G`                  | 跳转到指定行        |
| `Shift+Alt+F`             | 一键格式化当前文档     |

### 项目结构

```text
AsmCodePad/
├── bin/AsmCodePad.exe        # 可直接运行的单文件程序（约 182 KB）
├── build.bat                 # 一键编译脚本（ml64 + rc + link）
├── register_file_icons.bat   # 注册文件关联，无需管理员
├── resource.rc               # 对话框、图标与清单资源
├── include/                  # Win64 定义、字符串表、多语言表
├── src/                      # 主程序、高亮、格式化、正则、Markdown 预览、文件关联
├── obj/                      # 编译中间产物
└── icons/                    # 应用与文件类型图标
```

### 技术实现

- 语言：纯 MASM64 x64 汇编，手工 Win32 API 调用
- 编辑控件：系统 `RICHEDIT50W`（`Msftedit.dll`）
- 构建工具：`ml64.exe`、`rc.exe`、`link.exe`（Visual Studio 2022 C++ 工具链）
- 无可执行第三方依赖；不依赖 .NET、Python 或浏览器内核

### 许可

MIT License，详见 [LICENSE](LICENSE)。

---

<a id="english"></a>

## English

### Overview

AsmCodePad is a Windows source viewer and lightweight notepad written entirely in x64 assembly (MASM64). The executable is about **182 KB** (185,856 bytes), starts in milliseconds, handles large files without lag, highlights more than twenty common languages, and renders Markdown files directly in a built-in preview.

### Why AsmCodePad

| Aspect       | AsmCodePad                                                                                               |
| :----------- | :------------------------------------------------------------------------------------------------------- |
| Size         | A single **~182 KB** EXE (185,856 bytes) — copy it to a USB stick and go                                  |
| Memory       | About **1.8 MB** after opening; about **2.4 MB** with a 300 KB Markdown document loaded                  |
| Startup      | Millisecond cold start — even a **10 MB** file opens instantly; no .NET / Python / Electron runtime      |
| Dependencies | Only Windows built-in `Msftedit.dll` / `RICHEDIT50W` and Win32 API                                       |
| Highlighting | Multi-language syntax highlighting, smooth scrolling and no lag on large files                           |
| Preview      | Built-in lightweight Markdown preview with TOC, code-block copy buttons and tables                       |
| UI           | Six interface languages: Chinese, English, Japanese, French, German, Spanish; light / dark / warm themes |

### Key features

- **Multi-language syntax highlighting**  
  Language is detected from the file extension and can be changed from the Language menu. Supports JSON / JSONC, XML / XAML / SVG / RESX / CSPROJ, HTML / Vue / Blazor / Razor, C#, Python, JavaScript / TypeScript / JSX / TSX, SQL, CSS / SCSS / LESS, Java, C / C++, Rust, Markdown and plain text.
- **Fast syntax highlighting**  
  Lightweight lexical coloring with line numbers and current-line highlighting keeps large source files comfortable to read. Measured: a **10 MB** file opens instantly with a resident memory footprint of about **1.8 MB**.
- **Markdown preview out of the box**  
  Headings with a collapsible, clickable table of contents; fenced code blocks with copy buttons; tables including merged cells; lists and links. Open a `.md` file and read it right away — loading a **300 KB Markdown** document uses only about **2.4 MB** of memory.
- **Editor-grade status bar**  
  Live current line / column, total lines, character count, encoding and detected language.
- **Find and regex replace**  
  `Ctrl+F` / `Ctrl+H` open a non-modal find/replace box with case sensitivity, a hand-written assembly regex engine (`^ $ . * + ? \d \D \w \W \s \S [a-z] [^...]`), `F3` for next match, single replace and replace all.
- **One-key formatting**  
  `Shift+Alt+F` formats the current document: JSON pretty-print / minify, XML / HTML / Vue / Blazor tag indentation, C# / JS / TS / CSS brace indentation and SQL formatting.
- **Complete encoding support**  
  Automatic detection of UTF-16 LE BOM, UTF-8 BOM and UTF-8 without BOM, with GBK (CP936) fallback. Reopen with a chosen encoding or convert and save / save as from the Encoding menu.
- **Personalization**  
  Code folding, word wrap, indent guides, 2 / 4-space indentation, three themes and a configurable font. Preferences are stored in the registry.
- **File associations and drag & drop**  
  `register_file_icons.bat` registers icons and friendly type names for TXT / JSON / XML / CS / SQL / WEB under HKCU — no administrator rights required — while preserving the Windows Explorer "New → Text Document" entry. Drop files onto the window or pass a path on the command line; `Ctrl+G` jumps to a line.

### Quick start

1. Run `bin/AsmCodePad.exe` directly — no installation needed.
2. Or build from source: install Visual Studio 2022 with the **Desktop development with C++** workload, then run `build.bat`. Output: `bin/AsmCodePad.exe`.
3. Optional: run `register_file_icons.bat` to associate common source file types.

### Keyboard shortcuts

| Shortcut                  | Action                           |
| :------------------------ | :------------------------------- |
| `Ctrl+N`                  | New document                     |
| `Ctrl+O`                  | Open file                        |
| `Ctrl+S` / `Ctrl+Shift+S` | Save / Save as                   |
| `Ctrl+F` / `Ctrl+H`       | Find / Replace (regex supported) |
| `F3`                      | Find next                        |
| `Ctrl+G`                  | Go to line                       |
| `Shift+Alt+F`             | Format current document          |

### Project layout

```text
AsmCodePad/
├── bin/AsmCodePad.exe        # Ready-to-run single-file executable (~182 KB)
├── build.bat                 # One-click build script (ml64 + rc + link)
├── register_file_icons.bat   # Register file associations, no admin needed
├── resource.rc               # Dialogs, icons and manifest resources
├── include/                  # Win64 definitions, string tables, i18n tables
├── src/                      # Main, syntax HL, formatter, regex, Markdown preview, file association
├── obj/                      # Intermediate build artifacts
└── icons/                    # Application and file-type icons
```

### Technical notes

- Pure MASM64 x64 assembly with direct Win32 API calls
- Edit control: system `RICHEDIT50W` from `Msftedit.dll`
- Toolchain: `ml64.exe`, `rc.exe`, `link.exe` from Visual Studio 2022 C++ Build Tools
- No third-party runtime dependency; no .NET, Python or browser engine

### License

MIT License — see [LICENSE](LICENSE).
