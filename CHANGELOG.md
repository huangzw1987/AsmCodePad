# Changelog / 更新日志

All notable changes to this project are documented here.  
本项目的重要变更记录于此。

## v43 — 2026-12-04

Public update / 公开发布更新.

### Added / 新增

- 注册 TXT 类型时保留 Windows 资源管理器「新建 → 文本文档」入口 / Preserve the Windows Explorer "New → Text Document" entry when registering the TXT group.
- 为 TXT / JSON / XML / CS / SQL / WEB 六类文件写入友好类型名与专属图标 / Write friendly type names and dedicated icons for TXT / JSON / XML / CS / SQL / WEB files.

### Changed / 变更

- 构建版本升级至 v43 / Build version bumped to v43.
- 文件关联注册改造为 32 字节分组表，支持类型名与 ShellNew / File association registration now uses a 32-byte group table with type names and ShellNew support.

## v42 — 2026-12-02

First public release / 首个公开版本.

### Added / 新增

- 纯 MASM64 x64 汇编实现的单文件源码查看器与记事本 / Single-file source viewer and notepad written in pure MASM64 x64 assembly.
- 极低内存占用：打开约 1.8 MB，加载 300 KB Markdown 约 2.4 MB；10 MB 文件秒开 / Ultra-low memory footprint: about 1.8 MB at launch, 2.4 MB with a 300 KB Markdown file; 10 MB files open instantly.
- 多语言语法高亮 / Multi-language syntax highlighting.
- Markdown 预览：标题目录、代码块复制、表格与合并单元格 / Markdown preview with TOC, code-block copy buttons and tables including merged cells.
- 行号栏、当前行高亮与信息状态栏 / Line-number gutter, current-line highlight and information status bar.
- 查找替换（含汇编正则引擎）、`F3` 查找下一个、全部替换 / Find & replace with an assembly regex engine, `F3` next match and replace all.
- 一键格式化：JSON / XML / HTML / Vue / C# / JS / TS / CSS / SQL / One-key formatting for JSON, XML, HTML, Vue, C#, JS, TS, CSS and SQL.
- UTF-16 LE / UTF-8 BOM / UTF-8 / GBK 编码识别、重新打开与转换保存 / Encoding detection, reopen and convert-and-save support.
- 六种界面语言与三种主题 / Six UI languages and three themes.
- 拖拽打开、命令行传参、`Ctrl+G` 跳行、自动换行与代码折叠 / Drag & drop, command-line open, `Ctrl+G`, word wrap and code folding.
- 当前用户级文件类型图标注册脚本 / Per-user file-type icon registration script.
- 中英文双语 README 与发布说明 / Bilingual Chinese-English README and release notes.

### Fixed / 修复

- 修复文本选择与 Markdown 目录滚动条冲突 / Fixed text selection conflicting with the Markdown TOC scrollbar.
- 修正表格中间行合并单元格的对齐 / Corrected alignment of mid-table merged cells.
