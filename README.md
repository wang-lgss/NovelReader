# 小说阅读器

基于 [Tauri v2](https://v2.tauri.app/) 的本地小说阅读器，支持 Windows。

## 免责声明

本项目为个人学习与技术研究项目，非番茄小说官方项目，与番茄小说及其关联公司无任何隶属、合作或授权关系。

本项目不提供、不托管、不传播任何小说正文、封面或版权内容。所有内容的版权归原作者、出版方或相应平台所有。

本项目使用的接口可能为非公开接口，可能随时变更、失效或受到限制。使用者应自行遵守所在地区法律法规以及相关平台的服务条款。

严禁将本项目用于商业用途、批量抓取、内容传播或其他侵犯版权的行为。通过本项目获取的内容请勿传播、转载或长期保存。

因使用本项目产生的任何法律责任和风险，由使用者自行承担。

## 功能

- 📖 **TXT 导入** — 自动检测编码（UTF-8 / GB18030 / UTF-16）
- 📑 **章节解析** — 识别「第X章」「楔子」「番外」等标题，超大章节自动拆分
- 🌙 **日间 / 夜间模式** — CSS 变量驱动的主题切换；Windows 11 原生标题栏通过 DWM 同步配色，Windows 10 跟随明暗模式
- 🔤 **字体 & 行距调节** — 下拉菜单 + 快捷按钮
- 📚 **书架管理** — 本地书重命名、删除、阅读进度记忆、本地/在线标签；在线书名称跟随书城标题
- ⬇️ **下载队列** — 在线章节离线缓存、暂停/继续、失败重试、历史记录和缓存清理
- ⚙️ **设置页面** — 阅读设置、下载缓存、数据目录、版本检查与关于信息
- 🔄 **版本检查** — 手动或自动检查 GitHub Release，仅提示新版本，不自动下载安装
- 🏬 **书城榜单** — 推荐榜、完本榜、巅峰榜、口碑榜
- 🔎 **番茄搜索** — 关键词搜索、书籍详情、评分、标签、简介、封面
- 👀 **详情试读** — 目录抽屉、前两章试读、章节数与连载状态
- 📡 **在线阅读** — 按需加载章节、后续 3 章内存预加载、阅读进度记忆
- ➕ **加入书架** — 在线书加入书架、书架内继续阅读、进度同步
- ⬇️ **导出 TXT** — Web 免签接口 + App 签名接口
- 🖼️ **HEIC 封面** — 内置 libheif / libde265 解码
- 📜 **自定义滚动条** — 原生滚动条隐藏，统一风格的滚动条
- 🖥️ **单实例锁** — 重复启动时激活已有窗口
- 🌐 **双模式运行** — Tauri 桌面端 / 本地 HTTP 浏览器端共用业务逻辑与书架数据

## 设置与更新

- 设置页面集中管理主题、字号、行距、下载缓存、数据目录和版本信息。
- 下载缓存可查看占用并一次性清除；下载历史支持单条删除。
- 版本检查会对比当前版本与 GitHub Release，只提示新版本，不会自动下载或安装。
- 应用设置和上次打开的书等基本信息保存在本地 `data/settings.json`；保存失败会提示，并限制重复弹窗频率。

## 更新日志

版本更新记录见 [CHANGELOG.md](CHANGELOG.md)。

## 快速开始

### 环境要求

- [Node.js](https://nodejs.org/) ≥ 18
- [Rust](https://www.rust-lang.org/) ≥ 1.77
- Windows 10+

### 安装依赖

```bash
npm install
```

### 开发模式

`start.bat` 提供两个模式：

```text
1. 桌面模式：Tauri invoke，不启动 HTTP API
2. 浏览器模式：启动 HTTP server，浏览器访问 127.0.0.1:2048
```

也可以直接运行：

```text
start-desktop.bat    # 桌面模式
start-browser.bat    # 浏览器模式
```

桌面模式不需要 2048 端口，API 直接走 Tauri invoke；浏览器模式才依赖 `server.exe`。
运行日志统一写在 `logs/`（已 gitignore）。

手动启动浏览器模式：

```bash
cargo run --manifest-path src-tauri/Cargo.toml --bin server
```

### 发布包 / 便携版浏览器模式

安装包和便携包都包含：

```text
NovelReader.exe              # 桌面窗口
server.exe                   # 本地 HTTP 服务
resources\frontend\          # 浏览器模式网页
resources\heif\*.dll         # HEIC 封面解码
```

便携版解压后的结构：

```text
NovelReader_2.0.3_x64-portable\
├── NovelReader.exe
├── server.exe
├── resources\
│   ├── frontend\
│   │   ├── index.html
│   │   ├── renderer.js
│   │   ├── styles.css
│   │   └── tauri-bridge.js
│   └── heif\
│       └── *.dll
└── data\                    # 首次运行后生成
```

浏览器模式：

1. 双击 `server.exe`；
2. 服务默认自动打开 `http://127.0.0.1:2048`；
3. 关闭 `server.exe` 控制台即可停止服务。

也可以先手动启动：

```powershell
server.exe --no-open
```

然后自己打开：

```text
http://127.0.0.1:2048
```

服务只监听本机回环地址，局域网中的其他设备无法访问。桌面端和网页端共用同一个数据目录。

### 构建

推荐使用本地构建脚本：

```bat
build.bat
```

脚本会：

1. 构建 `server.exe`
2. 同步 `frontend` 到 `src-tauri\resources\frontend`
3. 构建 Tauri 桌面程序
4. 在 `dist/` 生成完整便携 ZIP 和 NSIS 安装包

也可以手动执行：

```bash
cargo build --release --manifest-path src-tauri/Cargo.toml --bin server
npx tauri build
```

Tauri 原始产物在 `src-tauri/target/release/bundle/`，便携包需要在发布前补齐 `resources/frontend`、`resources/heif` 和 `server.exe`。

### 发布

发布由 `.github/workflows/release.yml` 在推送版本标签后远程构建并发布：

```bash
git tag v2.0.3
git push origin v2.0.3
```

推送前确认：

```text
package.json / package-lock.json / Cargo.toml / Cargo.lock / tauri.conf.json 版本一致
CHANGELOG.md 有对应版本条目
工作区已提交
```

远程构建会生成：

```text
NovelReader_2.0.3_x64-setup.exe
NovelReader_2.0.3_x64-portable.zip
```

## 项目结构

```
├── frontend/             # 前端（纯 HTML/CSS/JS）
│   ├── index.html
│   ├── styles.css
│   ├── renderer.js       # 阅读器逻辑、书架、书城、主题等
│   └── tauri-bridge.js   # Tauri / HTTP 双模式桥接
├── src-tauri/
│   ├── src/
│   │   ├── main.rs       # 程序入口
│   │   ├── lib.rs        # Tauri 命令、窗口管理、DWM 标题栏
│   │   ├── shared.rs     # 本地书架、章节解析、在线书数据持久化
│   │   ├── fanqie.rs     # 番茄书城、目录、正文、封面接口
│   │   ├── appsign.rs    # 阅读接口请求签名
│   │   ├── crypto.rs     # 签名辅助算法
│   │   ├── heif.rs       # HEIC 封面本地解码
│   │   └── bin/
│   │       └── server.rs # HTTP 服务（浏览器模式）
│   ├── resources/heif/   # HEIF 运行时 DLL
│   ├── resources/frontend/ # 浏览器模式前端资源（构建时生成）
│   ├── tests/            # 集成测试
│   ├── capabilities/     # Tauri 权限配置
│   ├── Cargo.toml
│   └── tauri.conf.json
├── .github/workflows/    # GitHub Actions 构建流程
├── start.bat             # 启动菜单：桌面 / 浏览器
├── start-desktop.bat     # 桌面模式（Tauri invoke）
├── start-browser.bat     # 浏览器模式（HTTP server）
├── start-desktop.ps1     # 桌面启动实现
├── start-browser.ps1     # 浏览器启动实现
├── start.ps1             # 兼容入口，默认桌面模式
├── build.bat             # 本地构建、资源同步和便携包打包
├── data/                 # 用户数据目录（已 gitignore）
│   ├── books/            # 本地书正文
│   ├── books.json        # 本地书架数据
│   ├── online-books.json # 在线书数据与进度
│   ├── settings.json     # 用户设置
│   └── device.json       # 每用户设备身份
└── exports/              # 导出的 TXT（已 gitignore）
```

## 数据位置

桌面端与网页端共用同一份书架、阅读进度和设置：

- **源码/开发布局**：从 exe 所在目录向上查找同时包含 `package.json` 与 `src-tauri` 的目录，也就是项目根目录；
- **便携版/安装版**：数据放在程序目录下的 `data/`；
- 旧版本散落在程序根目录的数据会自动迁移到 `data/`；
- 可用环境变量 `NOVELREADER_DATA_DIR` 强制指定数据目录。

数据文件职责：

```text
data/books/             本地书正文
data/books.json         本地书书架记录和本地进度
data/online-books.json  所有在线书、书架状态、阅读进度
data/settings.json      主题、字号、行距、自动检查更新、上次打开的书
data/device.json        每用户设备身份（device_id、install_id 等）
```

在线书不区分是否加入书架，统一保存在 `online-books.json`；  
`books.json` 只保存本地书。

## 待改进

- **主题切换上框同步**：Windows 原生标题栏只能通过 DWM 改颜色，无法和网页内容的 CSS 过渡同步；若要标题栏、内容区完全一致地渐变，需要改为无边框窗口并自绘标题栏。
- **跟随系统主题**：当前只支持日间/夜间，尚未加入“跟随系统”模式。
- **自绘标题栏**：可实现整窗统一主题、任意标题栏高度和自定义窗口按钮，但需要自行处理拖动、缩放、Snap Layout、圆角和阴影。

## 技术栈

| 层 | 技术 |
|---|---|
| 桌面框架 | Tauri v2 (Rust) |
| 前端 | 原生 HTML/CSS/JS，零框架 |
| WebView | WebView2 (Windows) |
| 浏览器模式 | Rust + tiny_http |
| 编码检测 | TextDecoder + 整本 fatal 解码验证 |
