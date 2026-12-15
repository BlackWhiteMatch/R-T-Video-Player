# R&T Video Player (Rough & Tumble Player)

基于 **Qt 6 + QML** 自研脚手架的现代化在线点播（VOD）桌面客户端，后端采用微服务架构。

> 本项目完整记录从 UI 设计到工程落地的全过程，聚焦现代 C++ / Qt 6 QML 客户端架构实践（组件解耦、响应式布局、语义化动态主题、高性能列表筛选与多媒体播放），可作为 Qt 6 QML 学习的参考项目。

## UI 设计预览

### 主页（Home）
![Home Page Design](docs/design/Home.png)

### 独立播放窗（PlayerWindow — 浅色 / 深色双主题）
| 浅色抽屉模式（Light） | 深色影院模式（Dark） |
| :---: | :---: |
| ![PlayerPage Light](docs/design/PlayerPage-Light.png) | ![PlayerPage Dark](docs/design/PlayerPage-Dark.png) |

## 技术栈
* **客户端**：C++17 / Qt 6 / QML (Qt Quick) / CMake
* **媒体播放**：libmpv（底层 FFmpeg，支持 HLS / 硬解，Stage 2 接入）
* **界面设计**：Figma（组件化 Design System）
* **后端服务**：微服务在线点播接口（规划中）

## 工程设计亮点（规划）
* **组件化脚手架**：严格遵循“属性输入 + 信号输出”解耦原则，纯 UI 组件支持 `qml` 独立预览
* **独立沉浸式播放窗**：支持主窗口与独立播放窗口联动、三层轨道进度条（已播 / 预缓冲 / 总轨）、窗口置顶与可折叠右侧抽屉
* **响应式桌面布局**：定高限宽 + `GridView` 动态列数适配，兼容 1080p ~ 4K 窗口缩放
* **个性化主题引擎**：基于 C++ `ThemeManager`（`QML_SINGLETON`）语义化 Token 引擎，支持浅色 / 深色 / 跟随系统与自定义主题色持久化
* **高性能列表筛选**：C++ `QAbstractListModel` + `QSortFilterProxyModel` 驱动多标签筛选与搜索
* **统一日志体系**：基于 `qSetMessagePattern` + `qInstallMessageHandler` 统一接管 C++ 与 QML 日志输出

## 开发进度（Roadmap）
- [x] **UI 设计（主页）**：完成基础组件库（TitleBar / SearchBar / NavItem / TagBar / VideoBox）与 Home 主页设计稿
- [x] **UI 设计（独立播放窗）**：完成 `PlayerPage` 浅色 / 深色双主题设计稿（纯黑影院播放区、三层进度条、底部播控与右侧详情/推荐抽屉）
- [ ] **UI 设计（弹窗）**：设置弹窗（浅色/深色/自定义主题色）与登录弹窗（按需迭代）
- [x] **客户端脚手架**：搭建 Qt 6 + CMake + QML 模块化工程与 `ThemeManager` 语义化主题引擎
- [x] **主页落地**：实现无边框圆角窗口、自定义标题栏、侧边导航、多标签筛选、关键词搜索与 4 列响应式视频网格
- [ ] **播放器核心**：实现独立播放窗口、悬浮播控条与流媒体播放测试
- [ ] **用户与后端**：接入登录鉴权、个性化主题持久化与真实后端微服务接口

## 项目文档
* 架构与技术选型决策：[docs/decisions.md](docs/decisions.md)
* 踩坑与排错记录：[docs/troubleshooting.md](docs/troubleshooting.md)
* UI 设计稿归档：[docs/design/](docs/design/)

## 目录结构（持续演进）
```text
R-T-Video-Player/
├── README.md
├── docs/
│   ├── decisions.md          # 架构设计与技术选型记录（ADR）
│   ├── troubleshooting.md    # Qt 6 / QML 实战踩坑与排错记录
│   └── design/               # Figma 导出的 UI 设计稿
├── assets/                   # 设计稿配套图标与图片归档
└── RTPlayer/                 # Qt 6 + CMake + QML 桌面客户端工程
    ├── CMakeLists.txt
    ├── main.cpp
    ├── core/                 # C++ 核心模块（ThemeManager 等）
    ├── assets/               # 客户端打包资源（SVG 图标 / Logo）
    └── qml/
        ├── Main.qml          # 无边框圆角主窗口骨架
        ├── components/       # 可复用 UI 组件（Icon / TitleBar / SearchBox / NavItem / TagBar / VideoCard）
        └── page/             # 业务页面（Home / Player）
```
