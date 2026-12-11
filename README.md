# R&T Video Player (Rough & Tumble Player)

基于 **Qt 6 + QML** 自研脚手架的现代化在线点播（VOD）桌面客户端，后端采用微服务架构。

> 本项目完整记录从 UI 设计到工程落地的全过程，聚焦现代 C++ / Qt 6 QML 客户端架构实践（组件解耦、响应式布局、语义化动态主题、高性能列表筛选与多媒体播放），可作为 Qt 6 QML 学习的参考项目。

## UI 设计预览

### 主页（Home）
![Home Page Design](docs/design/Home.png)

## 技术栈
* **客户端**：C++17 / Qt 6 / QML (Qt Quick) / CMake
* **媒体播放**：Qt Multimedia (FFmpeg) / libmpv（规划中）
* **界面设计**：Figma（组件化 Design System）
* **后端服务**：微服务在线点播接口（规划中）

## 工程设计亮点（规划）
* **组件化脚手架**：严格遵循“属性输入 + 信号输出”解耦原则，纯 UI 组件支持 `qml` 独立预览
* **响应式桌面布局**：定高限宽 + `GridView` 动态列数适配，兼容 1080p ~ 4K 窗口缩放
* **个性化主题引擎**：基于 `Theme.qml` 语义化 Token 单例，支持浅色 / 深色 / 跟随系统与自定义主题色
* **高性能列表筛选**：C++ `QAbstractListModel` + `QSortFilterProxyModel` 驱动多标签筛选与搜索
* **统一日志体系**：基于 `qSetMessagePattern` + `qInstallMessageHandler` 统一接管 C++ 与 QML 日志输出

## 开发进度（Roadmap）
- [x] **UI 设计**：完成基础组件库（TitleBar / SearchBar / NavItem / TagBar / VideoBox）与 Home 主页设计稿
- [ ] **UI 设计**：完成播放页（PlayerPage）与设置 / 登录弹窗设计稿
- [ ] **客户端脚手架**：搭建 Qt 6 + CMake + QML 模块化工程与日志系统
- [ ] **主页落地**：实现主页响应式布局、多标签筛选与本地 Mock 数据驱动
- [ ] **播放器核心**：实现视频播放页、悬浮播控条与流媒体播放测试
- [ ] **用户与后端**：接入登录鉴权、个性化主题持久化与真实后端微服务接口

## 目录结构（持续演进）
```text
R-T-Video-Player/
├── README.md
├── docs/
│   └── design/           # Figma 导出的 UI 设计稿
└── assets/
    ├── icons/            # SVG 矢量图标（Lucide）
    └── images/           # 应用 Logo 等图片资源
```
